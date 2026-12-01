local Driver = {dialect = "mysql", connections = {}, cursor = 1}

local Log = DarkRP.Log
local DEFAULT_PORT = 3306
local DEFAULT_POOL = 4
local MIN_POOL = 1
local MAX_POOL = 16
local PRIMARY = 1
local CHARSET = "utf8mb4"

local function loadLibrary()
	if mysqloo then return true end

	local ok, message = pcall(require, "mysqloo")

	if not ok then
		Log:Error("database", "the mysqloo module could not be loaded: %s", tostring(message))
	end

	return ok and mysqloo ~= nil
end

function Driver:Connect(settings, onConnected, onFailed)
	if not loadLibrary() then
		onFailed("mysqloo is not installed")

		return
	end

	local size = math.Clamp(settings.pool or DEFAULT_POOL, MIN_POOL, MAX_POOL)
	local remaining, failed = size, false

	self.connections = {}
	self.cursor = PRIMARY

	for i = 1, size do
		local connection = mysqloo.connect(
			settings.host,
			settings.username,
			settings.password,
			settings.database,
			settings.port or DEFAULT_PORT,
			settings.socket or ""
		)

		connection:setAutoReconnect(true)
		connection:setMultiStatements(false)

		connection.onConnected = function(link)
			link:setCharacterSet(CHARSET)
			remaining = remaining - 1
			if remaining == 0 and not failed then onConnected() end
		end

		connection.onConnectionFailed = function(_, message)
			if failed then return end

			failed = true
			onFailed(message)
		end

		connection:connect()
		self.connections[i] = connection
	end
end

function Driver:Escape(text)
	return self.connections[PRIMARY]:escape(text)
end

function Driver:Reader()
	local count = #self.connections
	if count == PRIMARY then return self.connections[PRIMARY] end

	self.cursor = self.cursor + 1

	if self.cursor > count then
		self.cursor = PRIMARY + 1
	end

	return self.connections[self.cursor]
end

function Driver:Query(statement, onSuccess, onError, readOnly)
	local connection = readOnly and self:Reader() or self.connections[PRIMARY]
	local request = connection:query(statement)

	request.onSuccess = function(finished, rows)
		onSuccess(rows or {}, finished:lastInsert(), finished:affectedRows())
	end

	request.onError = function(_, message)
		onError(message)
	end

	request:start()
end

function Driver:Transaction(statements, onSuccess, onError)
	local connection = self.connections[PRIMARY]
	local transaction = connection:createTransaction()

	for i = 1, #statements do
		transaction:addQuery(connection:query(statements[i]))
	end

	transaction.onSuccess = function()
		onSuccess()
	end

	transaction.onError = function(_, message)
		onError(message)
	end

	transaction:start()
end

function Driver:Wait()
	for i = 1, #self.connections do
		self.connections[i]:wait()
	end
end

function Driver:PoolSize()
	return #self.connections
end

DarkRP.Database:RegisterDriver("mysql", Driver)
