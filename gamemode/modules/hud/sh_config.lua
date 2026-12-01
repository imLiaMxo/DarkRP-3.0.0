local MODULE = DarkRP.Modules:Get("hud")

MODULE:Config("hud.overheadRange", {
	type = "number",
	default = 400,
	min = 0,
	max = 4000,
	replicated = true,
	category = "hud",
	description = "Distance at which names are drawn above other players. Zero disables them.",
})

MODULE:Phrases("en", {
	["hud.pref_enabled"] = "Show the HUD",
	["hud.pref_overhead"] = "Show names above players",
	["hud.pref_status"] = "Show the server status bar",
	["hud.health"] = "Health",
	["hud.armor"] = "Armour",
	["hud.salary"] = "Salary",
})

local preferences = DarkRP.Services:Get("Preferences")

if preferences then
	preferences:Define("hud.enabled", {
		type = "boolean",
		default = true,
		category = "hud",
		label = "hud.pref_enabled",
	})

	preferences:Define("hud.status", {
		type = "boolean",
		default = true,
		category = "hud",
		label = "hud.pref_status",
	})

	preferences:Define("hud.overhead", {
		type = "boolean",
		default = true,
		category = "hud",
		label = "hud.pref_overhead",
	})
end
