local Database = DarkRP.Database

local Log = DarkRP.Log
local Events = DarkRP.Events
local FLUSH_TIMER = "darkrp/core/database-flush"
local UPSERT_CHUNK = 100
local MAX_RETRIES = 3
local DEFAULT_INTERVAL = 5
local DEFAULT_THRESHOLD = 250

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

function Database:Enqueue(op, key)
	local queue = self.queue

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

	local statements = self:Compile(ops)
	local stats = self.stats

	if #statements == 0 then
		self:AfterFlush()

		return
	end

	self:Transaction(statements, function()
		stats.flushes = stats.flushes + 1
		stats.written = stats.written + #statements
		self.flushFailures = 0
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

function Database:FlushFailed(ops, message)
	self.flushFailures = (self.flushFailures or 0) + 1

	if self.flushFailures > MAX_RETRIES then
		Log:Error("database", "dropping %d queued write(s) after repeated failures: %s", #ops, tostring(message))
		Events:Emit("DatabaseWritesLost", ops, message)
		self.flushFailures = 0
	else
		Log:Warn("database", "write batch failed and will be retried: %s", tostring(message))
		self:Requeue(ops)
	end

	self.flushAgain = false
	finishFlush(self)
end

function Database:SetFlushInterval(seconds)
	self.flushInterval = seconds
	timer.Create(FLUSH_TIMER, math.max(seconds, 1), 0, function() self:Flush() end)
end

Database:SetFlushInterval(Database.flushInterval)

Events:On("ServerShutdown", "core/flush-database", function()
	Database:Flush()
	Database:Wait()
end, {priority = -100})
