local Database = DarkRP.Database

local NULL_VALUE = Database.NULL
local SQLITE_NULL = "NULL"
local EMPTY = {}

local DECODERS = {
	id = tonumber,
	bigint = tonumber,
	integer = tonumber,
	number = tonumber,
	time = tonumber,
	boolean = function(value) return value == 1 or value == "1" or value == true end,
	json = function(value) return util.JSONToTable(value) end,
}

local function placeholders(count)
	local marks = {}

	for i = 1, count do
		marks[i] = "?"
	end

	return table.concat(marks, ", ")
end

local function encode(column, value)
	if value == nil then return NULL_VALUE end
	if column and column.type == "json" and istable(value) then return util.TableToJSON(value) end

	return value
end

local function appendCondition(clauses, params, column, value)
	if value == NULL_VALUE then
		clauses[#clauses + 1] = column .. " IS NULL"

		return
	end

	if not istable(value) then
		clauses[#clauses + 1] = column .. " = ?"
		params[#params + 1] = value

		return
	end

	if #value == 0 then
		clauses[#clauses + 1] = "1 = 0"

		return
	end

	clauses[#clauses + 1] = column .. " IN (" .. placeholders(#value) .. ")"

	for i = 1, #value do
		params[#params + 1] = value[i]
	end
end

function Database:Where(where, params)
	if not where then return "" end

	if where[1] then
		for i = 2, #where do
			params[#params + 1] = where[i]
		end

		return " WHERE " .. where[1]
	end

	local clauses = {}

	for column, value in SortedPairs(where) do
		appendCondition(clauses, params, column, value)
	end

	if #clauses == 0 then return "" end

	return " WHERE " .. table.concat(clauses, " AND ")
end

function Database:Scoped(where, params)
	local clause = self:Where(where, params)

	if clause == "" then
		error("refusing to change every row: the condition is empty, usually because a value in it was nil", 3)
	end

	return clause
end

function Database:Decode(tableName, rows)
	local definition = self.tables[tableName]
	if not definition then return rows end

	for _, row in ipairs(rows) do
		for name, raw in pairs(row) do
			local column = definition.byName[name]
			local decoder = column and DECODERS[column.type]

			if raw == SQLITE_NULL and (not column or column.nullable) then
				row[name] = nil
			elseif decoder then
				row[name] = decoder(raw)
			end
		end
	end

	return rows
end

function Database:RowValues(definition, row)
	local values = {}

	for i, column in ipairs(definition.columns) do
		local value = row[column.name]

		if value == nil then
			value = column.default
		end

		values[i] = self:Literal(encode(column, value))
	end

	return "(" .. table.concat(values, ", ") .. ")"
end

function Database:ColumnList(definition)
	local names = {}

	for i, column in ipairs(definition.columns) do
		names[i] = column.name
	end

	return table.concat(names, ", ")
end

function Database:Select(tableName, options, onSuccess, onError)
	options = options or EMPTY

	local params = {}
	local columns = options.columns and table.concat(options.columns, ", ") or "*"
	local query = "SELECT " .. columns .. " FROM " .. tableName .. self:Where(options.where, params)

	if options.order then
		query = query .. " ORDER BY " .. options.order
	end

	if options.limit then
		query = query .. " LIMIT " .. math.floor(options.limit)
	end

	if options.offset then
		query = query .. " OFFSET " .. math.floor(options.offset)
	end

	self:Query(query, params, function(rows)
		if onSuccess then onSuccess(self:Decode(tableName, rows)) end
	end, onError)
end

function Database:First(tableName, options, onSuccess, onError)
	local single = table.Copy(options or EMPTY)

	single.limit = 1

	self:Select(tableName, single, function(rows)
		onSuccess(rows[1])
	end, onError)
end

function Database:Count(tableName, where, onSuccess, onError)
	local params = {}
	local query = "SELECT COUNT(*) AS total FROM " .. tableName .. self:Where(where, params)

	self:Query(query, params, function(rows)
		onSuccess(tonumber(rows[1] and rows[1].total) or 0)
	end, onError)
end

function Database:InsertSql(tableName, row)
	local definition = self:GetTable(tableName)
	local names, values = {}, {}

	for _, column in ipairs(definition.columns) do
		local value = row[column.name]

		if value ~= nil then
			names[#names + 1] = column.name
			values[#values + 1] = self:Literal(encode(column, value))
		end
	end

	return "INSERT INTO " .. tableName .. " (" .. table.concat(names, ", ") .. ") VALUES (" .. table.concat(values, ", ") .. ")"
end

function Database:Insert(tableName, row, onSuccess, onError)
	self:Execute(self:InsertSql(tableName, row), function(_, lastInsert)
		if onSuccess then onSuccess(lastInsert) end
	end, onError)
end

function Database:UpsertSql(tableName, rows)
	local definition = self:GetTable(tableName)
	local tuples = {}

	for i, row in ipairs(rows) do
		tuples[i] = self:RowValues(definition, row)
	end

	return "REPLACE INTO " .. tableName .. " (" .. self:ColumnList(definition) .. ") VALUES " .. table.concat(tuples, ", ")
end

function Database:Upsert(tableName, row, onSuccess, onError)
	self:Execute(self:UpsertSql(tableName, {row}), function()
		if onSuccess then onSuccess() end
	end, onError)
end

function Database:UpdateSql(tableName, values, where)
	local definition = self:GetTable(tableName)
	local assignments, params = {}, {}

	for name, value in SortedPairs(values) do
		assignments[#assignments + 1] = name .. " = ?"
		params[#params + 1] = encode(definition.byName[name], value)
	end

	local query = "UPDATE " .. tableName .. " SET " .. table.concat(assignments, ", ") .. self:Scoped(where, params)

	return self:Format(query, params)
end

function Database:Update(tableName, values, where, onSuccess, onError)
	self:Execute(self:UpdateSql(tableName, values, where), function(_, _, affected)
		if onSuccess then onSuccess(affected) end
	end, onError)
end

function Database:DeleteSql(tableName, where)
	local params = {}
	local query = "DELETE FROM " .. tableName .. self:Scoped(where, params)

	return self:Format(query, params)
end

function Database:Delete(tableName, where, onSuccess, onError)
	self:Execute(self:DeleteSql(tableName, where), function(_, _, affected)
		if onSuccess then onSuccess(affected) end
	end, onError)
end
