local Database = DarkRP.Database

local Log = DarkRP.Log
local Events = DarkRP.Events
local Util = DarkRP.Util
local FLUSH_TIMER = "darkrp/core/database-flush"
local UPSERT_CHUNK = 100
local MAX_RETRIES = 3
local DEFAULT_INTERVAL = 5
local DEFAULT_THRESHOLD = 250
local OUTAGE_STREAK = 5
local MAX_BACKLOG = 20000
local MAX_DRAIN_PASSES = 50
local VALUE_FIELDS = {"row", "values", "where", "params"}

Database.queue = Database.queue or {ops = {}, index = {}, live = 0}
Database.flushing = Database.flushing or false
Database.flushCallbacks = Database.flushCallbacks or {}
Database.flushInterval = Database.flushInterval or DEFAULT_INTERVAL
Database.flushThreshold = Database.flushThreshold or DEFAULT_THRESHOLD

local function keyPart(value)
	if isnumber(value) and value % 1 == 0 then return string.format("%.0f", value) end

	return tostring(value)
end

local function primaryKey(definition, row)
	local primary = definition.primary
	if #primary == 0 then return end

	local parts = {definition.name}

	for i = 1, #primary do
		local value = row[primary[i]]
		if value == nil then return end

		parts[i + 1] = keyPart(value)
	end

	return table.concat(parts, "|")
end

local function coversPrimary(definition, where)
	local count = 0

	for _ in pairs(where) do
		count = count + 1
	end

	return count == #definition.primary
end

local function assertStorable(values)
	for column, value in pairs(values) do
		if isnumber(value) and not Util.IsFinite(value) then
			error(string.format("a non-finite number was queued for '%s'", tostring(column)), 0)
		end
	end
end

local function validate(op)
	for _, field in ipairs(VALUE_FIELDS) do
		if istable(op[field]) then
			assertStorable(op[field])
		end
	end
end

function Database:Enqueue(op, key)
	local queue = self.queue

	validate(op)

	if key then
		local previous = queue.index[key]

		if previous then
			previous.dead = true
			queue.live = queue.live - 1
		end

		queue.index[key] = op
		op.key = key
	end

	queue.ops[#queue.ops + 1] = op
	queue.live = queue.live + 1

	if queue.live >= self.flushThreshold and self.ready then
		self:Flush()
	end
end

function Database:QueueUpsert(tableName, row)
	local definition = self:GetTable(tableName)

	self:Enqueue({kind = "upsert", table = tableName, row = row}, primaryKey(definition, row))
end

function Database:QueueInsert(tableName, row)
	self:Enqueue({kind = "insert", table = tableName, row = row})
end

function Database:QueueDelete(tableName, where)
	local definition = self:GetTable(tableName)
	local key = coversPrimary(definition, where) and primaryKey(definition, where) or nil

	self:Enqueue({kind = "delete", table = tableName, where = where}, key)
end

function Database:QueueUpdate(tableName, values, where)
	self:Enqueue({kind = "update", table = tableName, values = values, where = where})
end

function Database:QueueQuery(query, params)
	self:Enqueue({kind = "raw", query = query, params = params})
end

function Database:PendingWrites()
	return self.queue.live
end

local function compileOp(self, op)
	if op.kind == "insert" then return self:InsertSql(op.table, op.row) end
	if op.kind == "delete" then return self:DeleteSql(op.table, op.where) end
	if op.kind == "update" then return self:UpdateSql(op.table, op.values, op.where) end

	return self:Format(op.query, op.params)
end

local function compileSingle(self, op)
	if op.kind == "upsert" then return self:UpsertSql(op.table, {op.row}) end

	return compileOp(self, op)
end

local function liveOps(ops)
	local live = {}

	for i = 1, #ops do
		if not ops[i].dead then
			live[#live + 1] = ops[i]
		end
	end

	return live
end

function Database:Compile(ops)
	local statements, run = {}, nil

	local function closeRun()
		if not run then return end

		statements[#statements + 1] = self:UpsertSql(run.table, run.rows)
		run = nil
	end

	local function append(op)
		local extendsRun = run and op.kind == "upsert" and op.table == run.table and #run.rows < UPSERT_CHUNK

		if extendsRun then
			run.rows[#run.rows + 1] = op.row

			return
		end

		closeRun()

		if op.kind == "upsert" then
			run = {table = op.table, rows = {op.row}}
		else
			statements[#statements + 1] = compileOp(self, op)
		end
	end

	for i = 1, #ops do
		if not ops[i].dead then
			append(ops[i])
		end
	end

	closeRun()

	return statements
end

function Database:Requeue(ops)
	local queue = self.queue
	local merged = {}

	for i = 1, #ops do
		local op = ops[i]
		local superseded = op.dead or (op.key and queue.index[op.key] ~= nil)

		if not superseded then
			merged[#merged + 1] = op

			if op.key then
				queue.index[op.key] = op
			end
		end
	end

	local restored = #merged

	for i = 1, #queue.ops do
		merged[#merged + 1] = queue.ops[i]
	end

	queue.ops = merged
	queue.live = queue.live + restored
end

local function finishFlush(self)
	local callbacks = self.flushCallbacks

	self.flushing = false
	self.flushCallbacks = {}

	for i = 1, #callbacks do
		callbacks[i]()
	end
end

function Database:Flush(done)
	if done then
		self.flushCallbacks[#self.flushCallbacks + 1] = done
	end

	if self.flushing then
		self.flushAgain = true

		return
	end

	local queue = self.queue
	local ops = queue.ops

	if #ops == 0 or not self.ready then
		finishFlush(self)

		return
	end

	self.queue = {ops = {}, index = {}, live = 0}
	self.flushing = true

	local built, statements = pcall(self.Compile, self, ops)
	local stats = self.stats

	if not built then
		Log:Error("database", "a write batch could not be built and is being saved one write at a time: %s", tostring(statements))
		self:Salvage(ops)

		return
	end

	if #statements == 0 then
		self:AfterFlush()

		return
	end

	self:Transaction(statements, function()
		stats.flushes = stats.flushes + 1
		stats.written = stats.written + #statements
		self:AfterFlush()
	end, function(message)
		self:FlushFailed(ops, message)
	end)
end

function Database:AfterFlush()
	local again = self.flushAgain

	self.flushAgain = false

	if again and #self.queue.ops > 0 then
		self.flushing = false
		self:Flush()

		return
	end

	finishFlush(self)
end

function Database:DropWrite(op, message)
	Log:Error("database", "dropping a queued %s on %s: %s", op.kind, tostring(op.table or "a raw query"), tostring(message))
	Events:Emit("DatabaseWritesLost", {op}, message)
end

function Database:KeepForRetry(retry, streak)
	for i = 1, #streak do
		streak[i].attempts = streak[i].attempts - 1
	end

	local overflow = math.min(#retry + self.queue.live - MAX_BACKLOG, #retry)

	if overflow <= 0 then
		self:Requeue(retry)

		return
	end

	local lost, kept = {}, {}

	for i = 1, #retry do
		local bucket = i <= overflow and lost or kept

		bucket[#bucket + 1] = retry[i]
	end

	Log:Error("database", "the write backlog is full; dropping the %d oldest queued write(s)", overflow)
	Events:Emit("DatabaseWritesLost", lost, "backlog full")
	self:Requeue(kept)
end

function Database:Salvage(ops)
	local pending, retry, streak = liveOps(ops), {}, {}
	local index = 0
	local advance

	local function failed(op, message)
		op.attempts = (op.attempts or 0) + 1
		streak[#streak + 1] = op

		if op.attempts > MAX_RETRIES then
			self:DropWrite(op, message)
		else
			retry[#retry + 1] = op
		end
	end

	local function attempt(op)
		local built, statement = pcall(compileSingle, self, op)

		if not built then
			self:DropWrite(op, statement)

			return true
		end

		local settled, inline = false, true

		local function resume()
			settled = true

			if not inline then
				advance()
			end
		end

		self:Execute(statement, function()
			streak = {}
			resume()
		end, function(message)
			failed(op, message)
			resume()
		end)

		inline = false

		return settled
	end

	advance = function()
		while index < #pending and #streak < OUTAGE_STREAK do
			index = index + 1

			if not attempt(pending[index]) then return end
		end

		for i = index + 1, #pending do
			retry[#retry + 1] = pending[i]
		end

		self:KeepForRetry(retry, #streak >= OUTAGE_STREAK and streak or {})
		self.flushAgain = false
		finishFlush(self)
	end

	advance()
end

function Database:FlushFailed(ops, message)
	Log:Warn("database", "a write batch failed and is being saved one write at a time: %s", tostring(message))
	self:Salvage(ops)
end

function Database:SetFlushInterval(seconds)
	self.flushInterval = seconds
	timer.Create(FLUSH_TIMER, math.max(seconds, 1), 0, function() self:Flush() end)
end

Database:SetFlushInterval(Database.flushInterval)

Events:On("ServerShutdown", "core/flush-database", function()
	for _ = 1, MAX_DRAIN_PASSES do
		if Database:PendingWrites() == 0 and not Database.flushing then break end

		Database:Flush()
		Database:Wait()
	end
end, {priority = -100})
