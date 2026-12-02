local MODULE = DarkRP.Modules:Get("lottery")

MODULE:Service("Lottery")

local MAX_PERCENT = 100
local MIN_DURATION = 5
local MAX_DURATION = 120

local function lottery(key, definition)
	definition.category = "lottery"
	MODULE:Config("lottery." .. key, definition)
end

MODULE:Permission("lottery.start", {
	description = "Start a lottery without being the mayor, and ignore the wait between lotteries.",
	default = "admin",
})

lottery("enabled", {
	type = "boolean",
	default = true,
	description = "Allow lotteries.",
})

lottery("minCost", {
	type = "money",
	default = 30,
	min = 0,
	description = "Cheapest ticket a lottery can have.",
})

lottery("maxCost", {
	type = "money",
	default = 250,
	min = 0,
	description = "Most expensive ticket a lottery can have.",
})

lottery("duration", {
	type = "duration",
	default = 30,
	min = MIN_DURATION,
	max = MAX_DURATION,
	description = "Seconds players have to buy a ticket.",
})

lottery("cooldown", {
	type = "duration",
	default = 300,
	min = 0,
	description = "Seconds between lotteries.",
})

lottery("treasuryCut", {
	type = "number",
	default = 0,
	min = 0,
	max = MAX_PERCENT,
	description = "Percent of the pot the treasury keeps.",
})
