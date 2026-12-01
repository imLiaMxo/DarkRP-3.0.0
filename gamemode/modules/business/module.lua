return {
	id = "business",
	name = "Business",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Player owned businesses with a bank account, staff, wages and stocked shop counters.",
	dependencies = {playerdata = ">=1.0.0", permissions = ">=1.0.0", economy = ">=1.0.0"},
	optional = {
		inventory = ">=1.0.0",
		jobs = ">=1.0.0",
		world = ">=1.0.0",
		interaction = ">=1.0.0",
		interface = ">=1.0.0",
		notifications = ">=1.0.0",
	},
	files = {"sh_business.lua", "sh_phrases.lua", "sv_business.lua", "sv_staff.lua", "sv_shop.lua"},
}
