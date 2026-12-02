return {
	id = "rules",
	name = "Player Rules",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Spawn protection, movement speeds, respawning, sprays, death view, weapon dropping, noclip, suicide and fall damage.",
	dependencies = {playerdata = ">=1.0.0", permissions = ">=1.0.0"},
	optional = {
		jobs = ">=1.0.0",
		police = ">=1.0.0",
		interface = ">=1.0.0",
		hud = ">=1.0.0",
		notifications = ">=1.0.0",
	},
	files = {"sh_rules.lua", "sh_phrases.lua"},
}
