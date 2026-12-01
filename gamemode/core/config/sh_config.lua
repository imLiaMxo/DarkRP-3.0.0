local Config = DarkRP.Config or {}

DarkRP.Config = Config

local Net = DarkRP.Net
local Events = DarkRP.Events
local Log = DarkRP.Log
local Util = DarkRP.Util
local INVALID = Net.INVALID
local EMPTY = {}
local STRING_LENGTH = 1024
local ENUM_LENGTH = 128
local LIST_ITEM_LENGTH = 256
local LIST_MAX_ITEMS = 1023
local SYNC_MAX_ENTRIES = 2047
local INTEGER_BITS = 32
local COLOR_MAX = 255

Config.definitions = Config.definitions or {}
Config.values = Config.values or {}
Config.sources = Config.sources or {}
Config.pending = Config.pending or {}
Config.watchers = Config.watchers or {}

local NORMALIZERS = {}

local VALUE_CODECS = {
	boolean = Net.Bool,
	number = Net.Double,
	money = Net.Double,
	duration = Net.Double,
	integer = Net.Int(INTEGER_BITS),
	string = Net.String(STRING_LENGTH),
	enum = Net.String(ENUM_LENGTH),
	color = Net.Color,
	list = Net.Array(Net.String(LIST_ITEM_LENGTH), LIST_MAX_ITEMS),
	map = Net.Json,
}

local function normalizeNumber(definition, value)
	value = tonumber(value)

	if not value or not Util.IsFinite(value) then return false end
	if definition.min and value < definition.min then return false end
	if definition.max and value > definition.max then return false end

	return true, value
end

NORMALIZERS.number = normalizeNumber
NORMALIZERS.money = normalizeNumber

function NORMALIZERS.integer(definition, value)
	local ok, number = normalizeNumber(definition, value)
	if not ok or number % 1 ~= 0 then return false end

	return true, number
end

function NORMALIZERS.duration(definition, value)
	return normalizeNumber(definition, Util.ParseDuration(value))
end

function NORMALIZERS.boolean(_, value)
	if isbool(value) then return true, value end
	if value == "true" or value == "1" or value == 1 then return true, true end
	if value == "false" or value == "0" or value == 0 then return true, false end

	return false
end

function NORMALIZERS.string(definition, value)
	if not isstring(value) then return false end
	if #value > (definition.maxLength or STRING_LENGTH) then return false end

	return true, value
end

function NORMALIZERS.enum(definition, value)
	for _, option in ipairs(definition.options) do
		if option == value then return true, value end
	end

	return false
end

function NORMALIZERS.color(_, value)
	if not istable(value) then return false end
	if not isnumber(value.r) or not isnumber(value.g) or not isnumber(value.b) then return false end

	return true, Color(value.r, value.g, value.b, value.a or COLOR_MAX)
end

function NORMALIZERS.list(_, value)
	if not istable(value) then return false end

	return true, value
end

NORMALIZERS.map = NORMALIZERS.list

Config.Entry = Net.Custom(
	function(key)
		Net.Id.Write(key)
		VALUE_CODECS[Config.definitions[key].type].Write(Config.values[key])
	end,
	function()
		local key = Net.Id.Read()
		local definition = Config.definitions[key]
		if not definition then return INVALID end

		local value = VALUE_CODECS[definition.type].Read()
		if value == INVALID then return INVALID end

		return {key = key, value = value}
	end
)

Net:Define("core/config-sync", {fields = {Net.Array(Config.Entry, SYNC_MAX_ENTRIES)}})
Net:Define("core/config-set", {fields = {Config.Entry}})

local function reportWatcherError(err)
	ErrorNoHaltWithStack(err)
end

local function normalize(definition, value)
	local ok, normalized = NORMALIZERS[definition.type](definition, value)
	if not ok then return false end
	if definition.validate and definition.validate(normalized) == false then return false end

	return true, normalized
end

function Config.Normalize(definition, value)
	return normalize(definition, value)
end

function Config.CodecFor(kind)
	return VALUE_CODECS[kind]
end

function Config.IsType(kind)
	return NORMALIZERS[kind] ~= nil
end

function Config:Announce(key, value, previous, options)
	for _, callback in pairs(self.watchers[key] or EMPTY) do
		xpcall(callback, reportWatcherError, value, previous)
	end

	Events:Emit("ConfigChanged", key, value, previous, options)
end

function Config:Define(key, definition)
	definition.key = key
	definition.type = definition.type or "string"

	if not NORMALIZERS[definition.type] then
		error(string.format("config '%s' uses unknown type '%s'", key, definition.type), 2)
	end

	local ok, default = normalize(definition, definition.default)

	if not ok then
		error(string.format("config '%s' has an invalid default", key), 2)
	end

	local redefined = self.definitions[key] ~= nil

	definition.default = default
	self.definitions[key] = definition
	Net:Intern(key)

	if redefined and normalize(definition, self.values[key]) then return end

	self.values[key] = default
	self.sources[key] = "default"

	local pending = self.pending[key]
	if not pending then return end

	self.pending[key] = nil
	self:Set(key, pending.value, pending.options)
end

function Config:Get(key)
	return self.values[key]
end

function Config:GetDefinition(key)
	return self.definitions[key]
end

function Config:Set(key, value, options)
	options = options or EMPTY

	local definition = self.definitions[key]

	if not definition then
		self.pending[key] = {value = value, options = options}

		return true
	end

	local ok, normalized = normalize(definition, value)

	if not ok then
		Log:Warn("config", "rejected value for '%s'", key)

		return false, "invalid"
	end

	local previous = self.values[key]
	local unchanged = previous == normalized and not istable(normalized)

	self.sources[key] = options.source or "file"

	if unchanged then return true end

	self.values[key] = normalized
	self:Announce(key, normalized, previous, options)

	return true
end

function Config:SetMany(values, options)
	for key, value in pairs(values) do
		self:Set(key, value, options)
	end
end

function Config:Reset(key, options)
	local definition = self.definitions[key]
	if not definition then return false end

	local previous = self.values[key]

	self.values[key] = definition.default
	self.sources[key] = "default"
	self:Announce(key, definition.default, previous, options or EMPTY)

	return true
end

function Config:Parse(key, text)
	local definition = self.definitions[key]
	if not definition then return nil end

	local kind = definition.type

	if kind == "list" or kind == "map" or kind == "color" then
		return util.JSONToTable(text)
	end

	return text
end

function Config:Watch(key, id, callback)
	self.watchers[key] = self.watchers[key] or {}
	self.watchers[key][id] = callback
end

function Config:Unwatch(key, id)
	local watchers = self.watchers[key]
	if not watchers then return end

	watchers[id] = nil
end

function Config:Bind(key, id, callback)
	self:Watch(key, id, callback)
	callback(self.values[key])
end

function Config:Keys()
	local keys = {}

	for key in SortedPairs(self.definitions) do
		keys[#keys + 1] = key
	end

	return keys
end

function Config:ReportPending()
	for key in SortedPairs(self.pending) do
		Log:Warn("config", "'%s' was set but no loaded module defines it", key)
	end
end
