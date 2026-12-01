local MODULE = DarkRP.Modules:Get("market")

local MAX_PERCENT = 100

local function setting(key, definition)
	definition.category = "market"
	MODULE:Config("market." .. key, definition)
end

setting("spawnRange", {type = "number", default = 90, min = 32, description = "Distance in front of the buyer at which purchases appear."})
setting("shipmentUseCooldown", {type = "number", default = 0.5, min = 0.1, description = "Seconds between taking items out of a shipment."})
setting("printerAmount", {type = "money", default = 25, min = 0, replicated = true, description = "Cash a money printer produces each cycle."})
setting("printerInterval", {type = "duration", default = 60, min = 5, description = "Seconds between money printer cycles."})
setting("printerCapacity", {type = "money", default = 500, min = 0, replicated = true, description = "Most cash a money printer can hold."})
setting("printerOverheatChance", {type = "number", default = 2, min = 0, max = MAX_PERCENT, description = "Percent chance each cycle that a money printer catches fire."})
setting("printerBurnTime", {type = "duration", default = 10, min = 1, description = "Seconds a burning money printer lasts before it is destroyed."})
setting("printerHealth", {type = "integer", default = 100, min = 1, description = "Damage a money printer can take."})
setting("printerSeizeReward", {type = "money", default = 100, min = 0, description = "Cash paid to an officer who destroys a money printer."})

MODULE:Permission("market.manage", {
	description = "Buy anything regardless of job restrictions and limits.",
	default = "superadmin",
})
