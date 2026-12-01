local MODULE = DarkRP.Modules:Get("voice")

local MIN_RANGE = 16
local MIN_INTERVAL = 0.05
local MAX_INTERVAL = 5
local MAX_LISTENERS = 128
local NO_KEY = 0

local function define(key, definition)
	definition.category = "voice"
	MODULE:Config("voice." .. key, definition)
end

local function range(key, default, description)
	define("range." .. key, {
		type = "number",
		default = default,
		min = MIN_RANGE,
		replicated = true,
		description = description,
	})
end

define("enabled", {type = "boolean", default = true, replicated = true, description = "Allow voice chat at all."})

define("proximity", {
	type = "boolean",
	default = true,
	replicated = true,
	description = "Limit voice to nearby players. When off the engine default applies.",
})

range("whisper", 150, "Distance at which a whispering voice is heard.")
range("talk", 500, "Distance at which a normal voice is heard.")
range("shout", 1000, "Distance at which a shouting voice is heard.")

define("refreshInterval", {
	type = "number",
	default = 0.3,
	min = MIN_INTERVAL,
	max = MAX_INTERVAL,
	description = "Seconds between hearing updates.",
})

define("listenersPerTick", {
	type = "integer",
	default = 16,
	min = 1,
	max = MAX_LISTENERS,
	description = "Players whose hearing is recalculated on each update.",
})

define("deadCanTalk", {type = "boolean", default = false, description = "Let dead players talk to the living."})
define("deadHearDead", {type = "boolean", default = false, description = "Let dead players talk to each other."})
define("radio", {type = "boolean", default = true, replicated = true, description = "Allow radio voice between members of a radio channel."})

MODULE:Phrases("en", {
	["voice.mode.whisper"] = "Whisper",
	["voice.mode.talk"] = "Talk",
	["voice.mode.shout"] = "Shout",
	["voice.mode_changed"] = "Voice range: %s.",
	["voice.unknown_mode"] = "Use whisper, talk or shout.",
	["voice.no_radio"] = "You do not have a radio.",
	["voice.radio_disabled"] = "Radio voice is disabled.",
	["voice.radio_on"] = "Radio voice on.",
	["voice.radio_off"] = "Radio voice off.",
	["voice.hud_mode"] = "Voice: %s",
	["voice.hud_radio"] = "Radio on",
	["voice.pref_mode_key"] = "Cycle voice range",
	["voice.pref_radio_key"] = "Toggle radio voice",
	["voice.pref_volume"] = "Proximity voice volume",
	["voice.command.mode"] = "Change how far your voice carries.",
	["voice.command.radio"] = "Toggle talking over your radio.",
})

local preferences = DarkRP.Services:Get("Preferences")

if preferences then
	preferences:Define("voice.modeKey", {
		type = "key",
		default = NO_KEY,
		category = "voice",
		label = "voice.pref_mode_key",
	})

	preferences:Define("voice.radioKey", {
		type = "key",
		default = NO_KEY,
		category = "voice",
		label = "voice.pref_radio_key",
	})

	preferences:Define("voice.volume", {
		type = "number",
		default = 1,
		min = 0,
		max = 1,
		category = "voice",
		label = "voice.pref_volume",
	})
end
