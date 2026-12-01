return {
	id = "crafting",
	name = "Crafting",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Recipes that turn items into other items, by hand or at a workbench.",
	dependencies = {inventory = ">=1.0.0", playerdata = ">=1.0.0"},
	optional = {
		economy = ">=1.0.0",
		jobs = ">=1.0.0",
		world = ">=1.0.0",
		interface = ">=1.0.0",
		notifications = ">=1.0.0",
	},
	files = {"sh_crafting.lua", "sh_default_recipes.lua", "sv_crafting.lua", "cl_crafting.lua"},
}
