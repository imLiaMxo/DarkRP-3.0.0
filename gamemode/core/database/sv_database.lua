local Database = DarkRP.Database or {}

DarkRP.Database = Database

local Events = DarkRP.Events
local Log = DarkRP.Log
local Util = DarkRP.Util
local Profiler = DarkRP.Profiler
local SysTime = SysTime
local NULL_VALUE = Database.NULL or {}
local MILLISECONDS = 1000
local RECONNECT_DELAY = 30
local QUERY_PREVIEW = 240
local ID_EPOCH = 1735689600
local SERVER_ID_BITS = 4
local SEQUENCE_BITS = 12
local MAX_SERVER_ID = 2 ^ SERVER_ID_BITS - 1
local MAX_SEQUENCE = 2 ^ SEQUENCE_BITS - 1
local TIME_SCALE = 2 ^ (SERVER_ID_BITS + SEQUENCE_BITS)
local SERVER_SCALE = 2 ^ SEQUENCE_BITS
local DEFAULT_SLOW_QUERY = 0.05

Database.NULL = NULL_VALUE
Database.drivers = Database.drivers or {}
Database.settings = Database.settings or {driver = "sqlite"}
Database.ready = Database.ready or false
Database.connected = Database.connected or false
Database.waiting = Database.waiting or {}
Database.serverId = Database.serverId or 0
Database.idTime = Database.idTime or 0
Database.idSequence = Database.idSequence or 0
Database.slowQuery = Database.slowQuery or DEFAULT_SLOW_QUERY
Database.stats = Database.stats or {queries = 0, errors = 0, slow = 0, time = 0, flushes = 0, written = 0}

function Database:RegisterDriver(name, driver)
	self.drivers[name] = driver
end

function Database:Configure(settings)
	self.settings = settings
	self.serverId = math.Clamp(math.floor(settings.serverId or 0), 0, MAX_SERVER_ID)
end

function Database:Dialect()
	return self.driver and self.driver.dialect or self.settings.driver
end

function Database:IsReady()
	return self.ready
end

function Database:OnReady(callback)
	if self.ready then
		callback()

		return
	end

	self.waiting[#self.waiting + 1] = callback
end

function Database:NextId()
	local now = os.time()

	if now > self.idTime then
		self.idTime = now
		self.idSequence = 0
	else
		self.idSequence = self.idSequence + 1
	end

	if self.idSequence > MAX_SEQUENCE then
		self.idTime = self.idTime + 1
		self.idSequence = 0
	end

	return (self.idTime - ID_EPOCH) * TIME_SCALE + self.serverId * SERVER_SCALE + self.idSequence
end

function Database:Literal(value)
	if value == nil or value == NULL_VALUE then return "NULL" end
	if isbool(value) then return value and "1" or "0" end

	if isnumber(value) then
		if not Util.IsFinite(value) then error("non-finite number passed to a query", 3) end
		if value % 1 == 0 then return string.format("%.0f", value) end

		return string.format("%.14g", value)
	end

	return "'" .. self.driver:Escape(tostring(value)) .. "'"
end

function Database:Format(query, params)
	if not params then return query end

	local index = 0

	local formatted = string.gsub(query, "%?", function()
		index = index + 1

		return self:Literal(params[index])
	end)

	return formatted
end

function Database:Track(statement, startedAt)
	local elapsed = SysTime() - startedAt
	local stats = self.stats

	stats.queries = stats.queries + 1
	stats.time = stats.time + elapsed

	if Profiler.active then
		Profiler:Record("database", string.match(statement, "^%s*(%S+%s+%S+%s+%S+)") or statement, elapsed)
	end

	if elapsed < self.slowQuery then return end

	stats.slow = stats.slow + 1
	Log:Warn("database", "slow query (%.1fms): %s", elapsed * MILLISECONDS, string.sub(statement, 1, QUERY_PREVIEW))
end

function Database:Fail(statement, message)
	self.stats.errors = self.stats.errors + 1
	Log:Error("database", "%s | %s", tostring(message), string.sub(statement, 1, QUERY_PREVIEW))
	Events:Emit("DatabaseError", message, statement)
end

function Database:Execute(statement, onSuccess, onError)
	local startedAt = SysTime()
	local readOnly = string.match(statement, "^%s*(%a+)") == "SELECT"

	self.driver:Query(statement, function(rows, lastInsert, affected)
		self:Track(statement, startedAt)
		if onSuccess then onSuccess(rows, lastInsert, affected) end
	end, function(message)
		self:Fail(statement, message)
		if onError then onError(message) end
	end, readOnly)
end

function Database:Query(query, params, onSuccess, onError)
	if not self.connected then
		error("the database is not connected yet; wait for the DatabaseReady event", 2)
	end

	self:Execute(self:Format(query, params), onSuccess, onError)
end

function Database:Transaction(statements, onSuccess, onError)
	local startedAt = SysTime()
	local compiled = {}

	for i = 1, #statements do
		local statement = statements[i]

		compiled[i] = isstring(statement) and statement or self:Format(statement[1], statement[2])
	end

	self.driver:Transaction(compiled, function()
		self:Track("TRANSACTION " .. #compiled .. " statements", startedAt)
		if onSuccess then onSuccess() end
	end, function(message, statement)
		self:Fail(statement or "TRANSACTION", message)
		if onError then onError(message) end
	end)
end

function Database:Wait()
	if self.driver and self.driver.Wait then
		self.driver:Wait()
	end
end

function Database:Connect()
	local settings = self.settings
	local driver = self.drivers[settings.driver]

	if not driver then
		Log:Error("database", "unknown driver '%s'", tostring(settings.driver))

		return
	end

	self.driver = driver

	driver:Connect(settings, function()
		self.connected = true
		Log:Info("database", "connected using %s", driver.dialect)
		self:Prepare()
	end, function(message)
		Log:Error("database", "connection failed: %s (retrying in %ds)", tostring(message), RECONNECT_DELAY)
		timer.Create("darkrp/core/database-reconnect", RECONNECT_DELAY, 1, function() self:Connect() end)
	end)
end

function Database:Prepare()
	Util.Series({
		function(advance) self:SyncTables(advance) end,
		function(advance) self:RunMigrations(advance) end,
	}, function()
		self.ready = true
		Log:Info("database", "schema is up to date")

		local waiting = self.waiting

		self.waiting = {}

		for i = 1, #waiting do
			waiting[i]()
		end

		Events:Emit("DatabaseReady")
	end)
end
