return {
	id = "sandbox",
	name = "Sandbox",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Spawn permissions, entity ownership, touch protection and cleanup for the Sandbox base.",
	dependencies = {playerdata = ">=1.0.0", permissions = ">=1.0.0"},
	optional = {
		economy = ">=1.0.0",
		notifications = ">=1.0.0",
		interface = ">=1.0.0",
		hud = ">=1.0.0",
		world = ">=1.0.0",
	},
	files = {"sh_sandbox.lua", "sh_phrases.lua", "sh_ownership.lua", "sv_ownership.lua", "sv_spawning.lua"},
}
