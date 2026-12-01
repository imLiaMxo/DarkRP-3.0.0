local Driver = {dialect = "sqlite"}

local WRITE_VERBS = {UPDATE = true, DELETE = true}
local INSERT_VERBS = {INSERT = true, REPLACE = true}

function Driver:Connect(_, onConnected)
	onConnected()
end

function Driver:Escape(text)
	return sql.SQLStr(text, true)
end

function Driver:Query(statement, onSuccess, onError)
	local result = sql.Query(statement)

	if result == false then
		onError(sql.LastError())

		return
	end

	local verb = string.match(statement, "^%s*(%a+)")
	local lastInsert, affected

	if INSERT_VERBS[verb] then
		lastInsert = tonumber(sql.QueryValue("SELECT last_insert_rowid()"))
	elseif WRITE_VERBS[verb] then
		affected = tonumber(sql.QueryValue("SELECT changes()"))
	end

	onSuccess(result or {}, lastInsert, affected)
end

function Driver:Transaction(statements, onSuccess, onError)
	sql.Begin()

	for i = 1, #statements do
		if sql.Query(statements[i]) == false then
			local message = sql.LastError()

			sql.Query("ROLLBACK")
			onError(message, statements[i])

			return
		end
	end

	sql.Commit()
	onSuccess()
end

DarkRP.Database:RegisterDriver("sqlite", Driver)
