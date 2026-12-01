return {
	id = "jobs",
	name = "Jobs",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Job registry, job changes, loadouts, salaries, licences and demotion votes.",
	dependencies = {playerdata = ">=1.0.0", permissions = ">=1.0.0", economy = ">=1.0.0"},
	optional = {
		voting = ">=1.0.0",
		interface = ">=1.0.0",
		notifications = ">=1.0.0",
		hud = ">=1.0.0",
		inventory = ">=1.0.0",
	},
	files = {
		"sh_config.lua",
		"sh_jobs.lua",
		"sh_phrases.lua",
		"sh_default_jobs.lua",
		"sv_jobs.lua",
		"sv_bans.lua",
	},
}
