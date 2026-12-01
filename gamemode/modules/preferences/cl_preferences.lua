local MODULE = DarkRP.Modules:Get("preferences")
local Preferences = DarkRP.Preferences

local Net = DarkRP.Net
local Lang = DarkRP.Lang
local Config = DarkRP.Config
local DATA_FOLDER = "darkrp"
local DATA_FILE = "darkrp/preferences.json"
local SAVE_DELAY = 1
local LANGUAGE_KEY = "general.language"
local LANGUAGE_CONVAR = "gmod_language"
local BLUR_KEY = "interface.blur"

Preferences.values = Preferences.values or util.JSONToTable(file.Read(DATA_FILE, "DATA") or "") or {}

local function scheduleSave()
	MODULE:Timer("save", SAVE_DELAY, 1, function()
		file.CreateDir(DATA_FOLDER)
		file.Write(DATA_FILE, util.TableToJSON(Preferences.values))
	end)
end

local function applyLanguage()
	local chosen = Preferences:Get(LANGUAGE_KEY)

	if chosen and chosen ~= "auto" then
		Lang:SetActive(chosen)

		return
	end

	local native = GetConVar(LANGUAGE_CONVAR):GetString()

	Lang:SetActive(Lang.phrases[native] and native or Config:Get("core.language"))
end

function Preferences:Get(key)
	local definition = self.definitions[key]
	if not definition then return nil end

	local ok, normalized = Config.Normalize(definition, self.values[key])
	if ok then return normalized end

	return definition.default
end

function Preferences:Apply(key, value)
	self.values[key] = value
	scheduleSave()
	self:Announce(key, value)
end

function Preferences:Set(key, value)
	local ok, normalized = self:Normalize(key, value)
	if not ok then return false end

	self:Apply(key, normalized)
	Net:SendToServer("preferences/set", {key = key, value = normalized})

	return true
end

function Preferences:Reset(key)
	local definition = self.definitions[key]
	if not definition then return false end

	return self:Set(key, definition.default)
end

MODULE:Receive("preferences/sync", function(entries)
	for _, entry in ipairs(entries) do
		Preferences:Apply(entry.key, entry.value)
	end
end)

MODULE:On("Loaded", "apply-language", applyLanguage, -10)
Preferences:Watch(LANGUAGE_KEY, "preferences/language", applyLanguage)

local function applyBlur()
	DarkRP.UI:SetBlur(Preferences:Get(BLUR_KEY))
end

MODULE:On("Loaded", "apply-blur", applyBlur)
Preferences:Watch(BLUR_KEY, "preferences/blur", applyBlur)
