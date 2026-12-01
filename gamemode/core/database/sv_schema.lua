local Database = DarkRP.Database

local Log = DarkRP.Log
local Util = DarkRP.Util
local MAX_IDENTIFIER = 64
local DEFAULT_STRING_LENGTH = 128
local MIGRATIONS_TABLE = "darkrp_migrations"

local COLUMN_TYPES = {
	id = {sqlite = "INTEGER PRIMARY KEY AUTOINCREMENT", mysql = "BIGINT NOT NULL AUTO_INCREMENT", bare = true},
	bigint = {sqlite = "INTEGER", mysql = "BIGINT", fallback = 0},
	integer = {sqlite = "INTEGER", mysql = "INT", fallback = 0},
	number = {sqlite = "REAL", mysql = "DOUBLE", fallback = 0},
	time = {sqlite = "INTEGER", mysql = "BIGINT", fallback = 0},
	boolean = {sqlite = "INTEGER", mysql = "TINYINT(1)", fallback = false},
	string = {sqlite = "TEXT", mysql = "VARCHAR(%d)", fallback = ""},
	steamid = {sqlite = "TEXT", mysql = "VARCHAR(20)", fallback = ""},
	text = {sqlite = "TEXT", mysql = "TEXT", bare = true},
	json = {sqlite = "TEXT", mysql = "MEDIUMTEXT", bare = true},
}

Database.tables = Database.tables or {}
Database.tableOrder = Database.tableOrder or {}
Database.migrations = Database.migrations or {}

local function normalizeColumn(spec)
	local kind = COLUMN_TYPES[spec[2]]

	if not kind then
		error(string.format("column '%s' uses unknown type '%s'", tostring(spec[1]), tostring(spec[2])), 3)
	end

	return {
		name = spec[1],
		type = spec[2],
		length = spec.length or DEFAULT_STRING_LENGTH,
		nullable = spec.nullable == true or kind.bare == true,
		default = spec.default,
	}
end

local function indexName(prefix, tableName, columns)
	local name = prefix .. "_" .. string.gsub(tableName, "^darkrp_", "") .. "_" .. table.concat(columns, "_")
	if #name <= MAX_IDENTIFIER then return name end

	return prefix .. "_" .. util.CRC(name)
end

function Database:DefineTable(name, definition)
	local columns, byName, autoId = {}, {}, nil

	for i, spec in ipairs(definition.columns) do
		local column = normalizeColumn(spec)

		columns[i] = column
		byName[column.name] = column

		if column.type == "id" then
			autoId = column.name
		end
	end

	local known = self.tables[name] ~= nil

	self.tables[name] = {
		name = name,
		columns = columns,
		byName = byName,
		autoId = autoId,
		primary = definition.primary or (autoId and {autoId}) or {},
		indexes = definition.indexes or {},
		unique = definition.unique or {},
	}

	if not known then
		self.tableOrder[#self.tableOrder + 1] = name
	end

	if self.ready then
		self:SyncTable(self.tables[name])
	end
end

function Database:GetTable(name)
	local definition = self.tables[name]

	if not definition then
		error(string.format("table '%s' has not been defined", tostring(name)), 3)
	end

	return definition
end

function Database:ColumnSql(column)
	local dialect = self:Dialect()
	local kind = COLUMN_TYPES[column.type]
	local sqlType = string.format(kind[dialect], column.length)

	if kind.bare then return column.name .. " " .. sqlType end
	if column.nullable then return column.name .. " " .. sqlType .. " NULL" end

	local default = column.default

	if default == nil then
		default = kind.fallback
	end

	return column.name .. " " .. sqlType .. " NOT NULL DEFAULT " .. self:Literal(default)
end

function Database:CreateTableSql(definition)
	local parts = {}

	for i, column in ipairs(definition.columns) do
		parts[i] = self:ColumnSql(column)
	end

	local needsPrimary = self:Dialect() == "mysql" or not definition.autoId

	if needsPrimary and #definition.primary > 0 then
		parts[#parts + 1] = "PRIMARY KEY (" .. table.concat(definition.primary, ", ") .. ")"
	end

	local suffix = self:Dialect() == "mysql" and " ENGINE=InnoDB DEFAULT CHARSET=utf8mb4" or ""

	return "CREATE TABLE IF NOT EXISTS " .. definition.name .. " (" .. table.concat(parts, ", ") .. ")" .. suffix
end

function Database:ExistingColumns(tableName, callback)
	local mysql = self:Dialect() == "mysql"
	local query = mysql and ("SHOW COLUMNS FROM " .. tableName) or ("PRAGMA table_info(" .. tableName .. ")")

	self:Execute(query, function(rows)
		local existing = {}

		for _, row in ipairs(rows) do
			existing[row.Field or row.name] = true
		end

		callback(existing)
	end, function() callback({}) end)
end

function Database:ExistingIndexes(tableName, callback)
	local mysql = self:Dialect() == "mysql"
	local query = mysql and ("SHOW INDEX FROM " .. tableName) or ("PRAGMA index_list(" .. tableName .. ")")

	self:Execute(query, function(rows)
		local existing = {}

		for _, row in ipairs(rows) do
			existing[row.Key_name or row.name] = true
		end

		callback(existing)
	end, function() callback({}) end)
end

local function wantedIndexes(definition)
	local wanted = {}

	for _, columns in ipairs(definition.indexes) do
		wanted[#wanted + 1] = {name = indexName("idx", definition.name, columns), columns = columns, unique = false}
	end

	for _, columns in ipairs(definition.unique) do
		wanted[#wanted + 1] = {name = indexName("uq", definition.name, columns), columns = columns, unique = true}
	end

	return wanted
end

function Database:SyncColumns(definition, done)
	self:ExistingColumns(definition.name, function(existing)
		local steps = {}

		for _, column in ipairs(definition.columns) do
			if not existing[column.name] then
				local statement = "ALTER TABLE " .. definition.name .. " ADD COLUMN " .. self:ColumnSql(column)

				steps[#steps + 1] = function(advance) self:Execute(statement, advance, advance) end
			end
		end

		Util.Series(steps, done)
	end)
end

function Database:SyncIndexes(definition, done)
	self:ExistingIndexes(definition.name, function(existing)
		local steps = {}

		for _, index in ipairs(wantedIndexes(definition)) do
			if not existing[index.name] then
				local kind = index.unique and "CREATE UNIQUE INDEX " or "CREATE INDEX "
				local columns = table.concat(index.columns, ", ")
				local statement = kind .. index.name .. " ON " .. definition.name .. " (" .. columns .. ")"

				steps[#steps + 1] = function(advance) self:Execute(statement, advance, advance) end
			end
		end

		Util.Series(steps, done)
	end)
end

function Database:SyncTable(definition, done)
	Util.Series({
		function(advance) self:Execute(self:CreateTableSql(definition), advance, advance) end,
		function(advance) self:SyncColumns(definition, advance) end,
		function(advance) self:SyncIndexes(definition, advance) end,
	}, function()
		if done then done() end
	end)
end

function Database:SyncTables(done)
	local steps = {}

	for _, name in ipairs(self.tableOrder) do
		steps[#steps + 1] = function(advance) self:SyncTable(self.tables[name], advance) end
	end

	Util.Series(steps, done)
end

function Database:Migration(owner, version, run)
	local migration = {owner = owner, version = version, run = run}
	local list = self.migrations

	for i = 1, #list do
		if list[i].owner == owner and list[i].version == version then
			list[i] = migration

			return
		end
	end

	list[#list + 1] = migration

	if self.ready then
		self:RunMigrations()
	end
end

local function migrationOrder(left, right)
	if left.owner ~= right.owner then return left.owner < right.owner end

	return left.version < right.version
end

function Database:RunMigrations(done)
	self:Select(MIGRATIONS_TABLE, nil, function(rows)
		local applied = {}

		for _, row in ipairs(rows) do
			applied[row.owner .. "#" .. row.version] = true
		end

		local pending, steps = {}, {}

		for _, migration in ipairs(self.migrations) do
			if not applied[migration.owner .. "#" .. migration.version] then
				pending[#pending + 1] = migration
			end
		end

		table.sort(pending, migrationOrder)

		for _, migration in ipairs(pending) do
			steps[#steps + 1] = function(advance) self:ApplyMigration(migration, advance) end
		end

		Util.Series(steps, function()
			if done then done() end
		end)
	end)
end

function Database:ApplyMigration(migration, done)
	Log:Info("database", "applying migration %s #%d", migration.owner, migration.version)

	migration.run(self, function()
		self:Insert(MIGRATIONS_TABLE, {
			owner = migration.owner,
			version = migration.version,
			applied_at = os.time(),
		}, function() done() end, function() done() end)
	end)
end

Database:DefineTable(MIGRATIONS_TABLE, {
	columns = {
		{"owner", "string", length = 64},
		{"version", "integer"},
		{"applied_at", "time"},
	},
	primary = {"owner", "version"},
})

Database:DefineTable("darkrp_config", {
	columns = {
		{"config_key", "string", length = 128},
		{"value", "text"},
	},
	primary = {"config_key"},
})
