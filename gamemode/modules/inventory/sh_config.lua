local MODULE = DarkRP.Modules:Get("inventory")

local MAX_SLOTS = 120
local MAX_PERCENT = 100
local MAX_BAGS = 8
local MAX_BAG_SLOTS = 120
local BAG_COLUMNS = 12

local function define(key, definition)
	definition.category = "inventory"
	MODULE:Config("inventory." .. key, definition)
end

define("bagSlots", {
	type = "integer",
	default = 60,
	min = BAG_COLUMNS,
	max = MAX_BAG_SLOTS,
	replicated = true,
	restart = true,
	description = "Slots in one bag of a player's inventory.",
})

define("startingBags", {
	type = "integer",
	default = 1,
	min = 1,
	max = MAX_BAGS,
	replicated = true,
	description = "Bags every player has without buying any.",
})

define("maxBags", {
	type = "integer",
	default = 2,
	min = 1,
	max = MAX_BAGS,
	replicated = true,
	description = "Bags a player can own in total, counting the ones they start with.",
})

define("bagPrice", {
	type = "money",
	default = 25000,
	min = 0,
	replicated = true,
	description = "Price of the first extra bag. The second costs twice this, and so on.",
})

define("playerWeight", {
	type = "number",
	default = 0,
	min = 0,
	replicated = true,
	description = "Weight a player can carry. Zero is unlimited.",
})

define("sellRate", {
	type = "number",
	default = 50,
	min = 0,
	max = MAX_PERCENT,
	replicated = true,
	description = "Percent of an item's price paid when it is quick sold. Zero turns quick selling off.",
})

define("contextMenu", {
	type = "boolean",
	default = true,
	replicated = true,
	description = "Let players hold the context menu key to show their inventory along the bottom of the screen.",
})

define("deathKeepsWeapons", {
	type = "boolean",
	default = false,
	description = "Put the weapons a player took out of their inventory back when they die instead of losing them.",
})

define("unstorableWeapons", {
	type = "list",
	default = {"weapon_physgun", "weapon_physcannon", "gmod_tool", "gmod_camera", "weapon_fists", "darkrp_keys"},
	replicated = true,
	description = "Weapon classes that can never be put away in an inventory.",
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
	default = 0,
	min = 0,
	max = MAX_PERCENT,
	description = "Condition a weapon loses per shot. Zero turns wear off.",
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
