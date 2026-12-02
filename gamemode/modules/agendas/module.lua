return {
	id = "agendas",
	name = "Agendas",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Shared notes a leading job writes for the jobs that follow it, shown on their HUD.",
	dependencies = {jobs = ">=1.0.0", playerdata = ">=1.0.0"},
	optional = {
		interface = ">=1.0.0",
		hud = ">=1.0.0",
		notifications = ">=1.0.0",
		audit = ">=1.0.0",
	},
	files = {"sh_agendas.lua", "sh_phrases.lua", "sh_default_agendas.lua"},
}
