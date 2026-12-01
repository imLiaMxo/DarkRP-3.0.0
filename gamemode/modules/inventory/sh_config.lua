local MODULE = DarkRP.Modules:Get("inventory")

local MAX_SLOTS = 120
local MAX_PERCENT = 100

local function define(key, definition)
	definition.category = "inventory"
	MODULE:Config("inventory." .. key, definition)
end

define("playerSlots", {
	type = "integer",
	default = 30,
	min = 1,
	max = MAX_SLOTS,
	replicated = true,
	description = "Slots in a player's inventory.",
})

define("playerWeight", {
	type = "number",
	default = 40,
	min = 0,
	replicated = true,
	description = "Weight a player can carry. Zero is unlimited.",
})

define("containerSlots", {
	type = "integer",
	default = 20,
	min = 1,
	max = MAX_SLOTS,
	description = "Slots in a storage container.",
})

define("containerWeight", {
	type = "number",
	default = 100,
	min = 0,
	description = "Weight a storage container can hold. Zero is unlimited.",
})

define("stashSlots", {
	type = "integer",
	default = 40,
	min = 1,
	max = MAX_SLOTS,
	description = "Slots in a personal stash.",
})

define("stashWeight", {
	type = "number",
	default = 200,
	min = 0,
	description = "Weight a personal stash can hold. Zero is unlimited.",
})

define("equipmentSlots", {
	type = "list",
	default = {"primary", "secondary", "melee", "armor", "accessory"},
	replicated = true,
	restart = true,
	description = "Named equipment slots every player has.",
})

define("containerRange", {
	type = "number",
	default = 160,
	min = 32,
	replicated = true,
	description = "Distance at which a container or stash stays open.",
})

define("useCooldown", {
	type = "number",
	default = 0.5,
	min = 0,
	description = "Seconds between item uses.",
})

define("maxWorldItems", {
	type = "integer",
	default = 300,
	min = 1,
	description = "Dropped items allowed in the world at once.",
})

define("maxWorldItemsPerPlayer", {
	type = "integer",
	default = 30,
	min = 1,
	description = "Dropped items one player may have lying in the world at once.",
})

define("worldItemLifetime", {
	type = "duration",
	default = 600,
	min = 0,
	description = "Seconds before a dropped item disappears. Zero keeps it forever.",
})

define("weaponWear", {
	type = "number",
	default = 0.05,
	min = 0,
	max = MAX_PERCENT,
	description = "Durability a weapon item loses per shot.",
})

define("breakRemoves", {
	type = "boolean",
	default = false,
	description = "Destroy items that reach zero durability instead of leaving them broken.",
})

define("containerSpill", {
	type = "boolean",
	default = true,
	description = "Drop the contents of a container when it is removed.",
})

define("blockedItems", {
	type = "list",
	default = {},
	description = "Item ids nobody may hold.",
})

define("containerModel", {
	type = "string",
	default = "models/props_junk/wood_crate001a.mdl",
	description = "Model used by storage containers.",
})

define("stashModel", {
	type = "string",
	default = "models/props_c17/lockers001a.mdl",
	description = "Model used by personal stashes.",
})

define("itemModel", {
	type = "string",
	default = "models/props_junk/cardboard_box004a.mdl",
	description = "Model used by dropped items that do not define one.",
})
