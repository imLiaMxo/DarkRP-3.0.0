local MODULE = DarkRP.Modules:Get("property")

local Prices = DarkRP.Economy.Prices
local MAX_TITLE_LENGTH = 64

local function setting(key, definition)
	definition.category = "property"
	MODULE:Config("property." .. key, definition)
end

setting("maxDoors", {type = "integer", default = 20, min = 0, replicated = true, description = "Doors and vehicles a player may own at once."})
setting("maxCoOwners", {type = "integer", default = 8, min = 0, max = 16, replicated = true, description = "Co-owners allowed on one property."})
setting("refundRatio", {type = "number", default = 0.66, min = 0, max = 1, replicated = true, description = "Share of the purchase price returned when selling."})
setting("range", {type = "number", default = 160, min = 32, replicated = true, description = "Distance within which properties can be bought, sold and locked."})
setting("titleLength", {type = "integer", default = 32, min = 1, max = MAX_TITLE_LENGTH, replicated = true, description = "Longest title a property can be given."})
setting("vehicles", {type = "boolean", default = true, replicated = true, description = "Allow vehicles to be owned like doors."})
setting("taxInterval", {type = "duration", default = 900, min = 0, description = "Seconds between property tax collections. Zero disables them."})
setting("knockCooldown", {type = "number", default = 1, min = 0.1, description = "Seconds between knocks or key uses."})
setting("lockpickTime", {type = "number", default = 12, min = 1, max = 120, replicated = true, description = "Seconds it takes to pick a lock."})
setting("lockpickChance", {type = "number", default = 60, min = 0, max = 100, description = "Percent chance that picking a lock succeeds."})
setting("unlockOnRelease", {type = "boolean", default = true, description = "Unlock a property when it stops being owned."})

MODULE:Permission("property.manage", {
	description = "Change which doors can be owned, their groups and prices, and force sales.",
	default = "superadmin",
})

MODULE:Permission("property.keys.all", {
	description = "Lock and unlock any door.",
	default = "admin",
})

Prices:Define("property:door", 30, {category = "property"})
Prices:Define("property:vehicle", 40, {category = "property"})
