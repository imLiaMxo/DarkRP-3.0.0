local Crafting = DarkRP.Crafting

local Defaults = DarkRP.Defaults
local WORKBENCH = "workbench"

local function recipe(id, definition)
	if Defaults:IsDisabled("recipes", id) then return end

	Crafting:RegisterRecipe(id, definition)
end

recipe("lockpick", {
	name = "crafting.recipe_lockpick",
	inputs = {{"scrap_metal", 3}},
	outputs = {{"lockpick", 1}},
	time = 8,
})

recipe("health_kit", {
	name = "crafting.recipe_health_kit",
	inputs = {{"cloth", 4}},
	outputs = {{"health_kit", 1}},
	station = WORKBENCH,
	time = 10,
})

recipe("armor", {
	name = "crafting.recipe_armor",
	inputs = {{"cloth", 6}, {"scrap_metal", 4}},
	outputs = {{"armor", 1}},
	station = WORKBENCH,
	time = 20,
})

recipe("ammo_pistol", {
	name = "crafting.recipe_ammo_pistol",
	inputs = {{"scrap_metal", 1}, {"gunpowder", 1}},
	outputs = {{"ammo_pistol", 2}},
	station = WORKBENCH,
	time = 6,
})

recipe("ammo_smg", {
	name = "crafting.recipe_ammo_smg",
	inputs = {{"scrap_metal", 1}, {"gunpowder", 2}},
	outputs = {{"ammo_smg", 2}},
	station = WORKBENCH,
	time = 6,
})

recipe("ammo_shotgun", {
	name = "crafting.recipe_ammo_shotgun",
	inputs = {{"scrap_metal", 2}, {"gunpowder", 2}},
	outputs = {{"ammo_shotgun", 2}},
	station = WORKBENCH,
	time = 6,
})

recipe("ammo_revolver", {
	name = "crafting.recipe_ammo_revolver",
	inputs = {{"scrap_metal", 2}, {"gunpowder", 2}},
	outputs = {{"ammo_revolver", 2}},
	station = WORKBENCH,
	time = 6,
})

recipe("weapon_crowbar", {
	name = "crafting.recipe_crowbar",
	inputs = {{"scrap_metal", 4}, {"wood", 1}},
	outputs = {{"weapon_crowbar", 1}},
	station = WORKBENCH,
	time = 12,
})

recipe("weapon_pistol", {
	name = "crafting.recipe_pistol",
	inputs = {{"scrap_metal", 8}, {"electronics", 1}, {"wood", 2}},
	outputs = {{"weapon_pistol", 1}},
	station = WORKBENCH,
	flags = {"dealer"},
	time = 30,
})
