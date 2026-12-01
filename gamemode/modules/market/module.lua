return {
	id = "market",
	name = "Market",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "The shop catalogue: entities, shipments, items, ammunition and vehicles, plus money printers.",
	dependencies = {playerdata = ">=1.0.0", permissions = ">=1.0.0", economy = ">=1.0.0"},
	optional = {
		jobs = ">=1.0.0",
		inventory = ">=1.0.0",
		property = ">=1.0.0",
		sandbox = ">=1.0.0",
		interface = ">=1.0.0",
		notifications = ">=1.0.0",
	},
	files = {"sh_config.lua", "sh_phrases.lua", "sh_market.lua", "sh_catalog.lua", "sv_market.lua", "sv_delivery.lua"},
}
