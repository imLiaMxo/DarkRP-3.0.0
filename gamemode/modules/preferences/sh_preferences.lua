local MODULE = DarkRP.Modules:Get("preferences")
local Preferences = MODULE:Service("Preferences")

local Net = DarkRP.Net
local Config = DarkRP.Config
local INVALID = Net.INVALID
local MAX_ENTRIES = 255
local DEFAULT_CATEGORY = "general"
local EMPTY = {}

local TYPE_ALIASES = {key = "integer"}

Preferences.definitions = Preferences.definitions or {}
Preferences.order = Preferences.order or {}
Preferences.watchers = Preferences.watchers or {}

Preferences.Entry = Net.Custom(
	function(entry)
		Net.Id.Write(entry.key)
		Config.CodecFor(Preferences.definitions[entry.key].type).Write(entry.value)
	end,
	function()
		local key = Net.Id.Read()
		local definition = Preferences.definitions[key]
		if not definition then return INVALID end

		local value = Config.CodecFor(definition.type).Read()
		if value == INVALID then return INVALID end

		return {key = key, value = value}
	end
)

Net:Define("preferences/sync", {fields = {Net.Array(Preferences.Entry, MAX_ENTRIES)}})
Net:Define("preferences/set", {to = "server", fields = {Preferences.Entry}, burst = 12, refill = 2})

local function reportWatcherError(err)
	ErrorNoHaltWithStack(err)
end

function Preferences:Define(key, definition)
	definition.key = key
	definition.control = definition.type
	definition.type = TYPE_ALIASES[definition.type] or definition.type or "boolean"
	definition.category = definition.category or DEFAULT_CATEGORY

	if not Config.IsType(definition.type) then
		error(string.format("preference '%s' uses unknown type '%s'", key, tostring(definition.type)), 2)
	end

	local ok, default = Config.Normalize(definition, definition.default)

	if not ok then
		error(string.format("preference '%s' has an invalid default", key), 2)
	end

	if not self.definitions[key] then
		self.order[#self.order + 1] = key
	end

	definition.default = default
	self.definitions[key] = definition
	Net:Intern(key)
end

function Preferences:GetDefinition(key)
	return self.definitions[key]
end

function Preferences:Normalize(key, value)
	local definition = self.definitions[key]
	if not definition then return false end

	return Config.Normalize(definition, value)
end

function Preferences:Categories()
	local categories, byName = {}, {}

	for _, key in ipairs(self.order) do
		local definition = self.definitions[key]
		local category = byName[definition.category]

		if not category then
			category = {name = definition.category, definitions = {}}
			byName[definition.category] = category
			categories[#categories + 1] = category
		end

		category.definitions[#category.definitions + 1] = definition
	end

	return categories
end

function Preferences:Watch(key, id, callback)
	self.watchers[key] = self.watchers[key] or {}
	self.watchers[key][id] = callback
end

function Preferences:Unwatch(key, id)
	local watchers = self.watchers[key]
	if not watchers then return end

	watchers[id] = nil
end

function Preferences:Announce(key, value, ply)
	for _, callback in pairs(self.watchers[key] or EMPTY) do
		xpcall(callback, reportWatcherError, value, ply)
	end
end

MODULE:Phrases("en", {
	["preferences.tab"] = "Preferences",
	["preferences.category.general"] = "General",
	["preferences.category.notifications"] = "Notifications",
	["preferences.category.interface"] = "Interface",
	["preferences.category.hud"] = "HUD",
	["preferences.category.chat"] = "Chat",
	["preferences.category.voice"] = "Voice",
	["preferences.category.inventory"] = "Inventory",
	["preferences.category.controls"] = "Controls",
	["preferences.language"] = "Language",
	["preferences.blur"] = "Blur the world behind windows",
	["preferences.reset"] = "Reset to defaults",
	["preferences.on"] = "On",
	["preferences.off"] = "Off",
})

MODULE:On("Loaded", "define-language", function()
	local languages = DarkRP.Lang:Languages()

	table.insert(languages, 1, "auto")

	Preferences:Define("general.language", {
		type = "enum",
		options = languages,
		default = "auto",
		category = "general",
		label = "preferences.language",
	})
end)

Preferences:Define("interface.blur", {
	type = "boolean",
	default = true,
	category = "interface",
	label = "preferences.blur",
})
