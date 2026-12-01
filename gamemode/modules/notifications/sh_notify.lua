local MODULE = DarkRP.Modules:Get("notifications")
local Notify = MODULE:Service("Notify")

local Net = DarkRP.Net
local TEXT_LENGTH = 384
local ARGUMENT_LENGTH = 128
local MAX_ARGUMENTS = 8
local KEY_LENGTH = 64
local DURATION_BITS = 10

Notify.TYPES = {"info", "success", "warning", "error", "money"}
Notify.MAX_ARGUMENTS = MAX_ARGUMENTS
Notify.MAX_DURATION = 2 ^ DURATION_BITS - 1

MODULE:Config("notifications.duration", {
	type = "number",
	default = 5,
	min = 1,
	max = 60,
	replicated = true,
	category = "notifications",
	description = "Seconds a notification stays on screen by default.",
})

MODULE:Config("notifications.maxVisible", {
	type = "integer",
	default = 5,
	min = 1,
	max = 12,
	replicated = true,
	category = "notifications",
	description = "Notifications shown at once before the rest are queued.",
})

Net:Define("notify/push", {
	fields = {
		Net.Enum(Notify.TYPES),
		Net.Bool,
		Net.String(TEXT_LENGTH),
		Net.Array(Net.String(ARGUMENT_LENGTH), MAX_ARGUMENTS),
		Net.UInt(DURATION_BITS),
		Net.String(KEY_LENGTH),
		Net.Optional(Net.Money),
	},
})

MODULE:Phrases("en", {
	["notifications.repeat"] = "×%d",
	["notifications.title_info"] = "Information",
	["notifications.title_success"] = "Success",
	["notifications.title_warning"] = "Warning",
	["notifications.title_error"] = "Error",
	["notifications.title_money"] = "Money",
	["notifications.pref_sound"] = "Notification sounds",
	["notifications.pref_console"] = "Copy notifications to the console",
})

local preferences = DarkRP.Services:Get("Preferences")

if preferences then
	preferences:Define("notifications.sound", {
		type = "boolean",
		default = true,
		category = "notifications",
		label = "notifications.pref_sound",
	})

	preferences:Define("notifications.console", {
		type = "boolean",
		default = true,
		category = "notifications",
		label = "notifications.pref_console",
	})
end
