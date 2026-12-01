return {
	id = "hitman",
	name = "Hitman",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Contract killings: players pay a hitman to kill someone, with the fee held until the job is done.",
	dependencies = {jobs = ">=1.0.0", economy = ">=1.0.0", playerdata = ">=1.0.0", permissions = ">=1.0.0"},
	optional = {
		interaction = ">=1.0.0",
		interface = ">=1.0.0",
		hud = ">=1.0.0",
		voting = ">=1.0.0",
		police = ">=1.0.0",
		notifications = ">=1.0.0",
		audit = ">=1.0.0",
	},
	files = {"sh_config.lua", "sh_hitman.lua", "sh_phrases.lua", "sv_hitman.lua"},
}
