local Crafting = DarkRP.Crafting

Crafting:RegisterRecipe("toolkit", {
	name = "custom.recipe_toolkit",
	inputs = {{"scrap_metal", 4}, {"electronics", 1}},
	outputs = {{"toolkit", 1}},
	station = "workbench",
	time = 12,
})
