local MODULE = DarkRP.Modules:Get("hitman")

local function hitman(key, definition)
	definition.category = "hitman"
	MODULE:Config("hitman." .. key, definition)
end

hitman("defaultPrice", {
	type = "money",
	default = 500,
	min = 0,
	replicated = true,
	description = "Fee a hitman charges until they set their own.",
})

hitman("minPrice", {
	type = "money",
	default = 100,
	min = 0,
	replicated = true,
	description = "Lowest fee a hitman may set.",
})

hitman("maxPrice", {
	type = "money",
	default = 10000,
	min = 0,
	replicated = true,
	description = "Highest fee a hitman may set.",
})

hitman("duration", {
	type = "duration",
	default = 600,
	min = 30,
	replicated = true,
	description = "Seconds a hitman has to carry out a contract before it is refunded.",
})

hitman("acceptTime", {
	type = "duration",
	default = 20,
	min = 5,
	description = "Seconds a hitman has to answer an offer.",
})

hitman("range", {
	type = "number",
	default = 200,
	min = 0,
	replicated = true,
	description = "Distance within which a customer must stand to hire a hitman. Zero removes the limit.",
})

hitman("customerCooldown", {
	type = "duration",
	default = 120,
	min = 0,
	description = "Seconds a customer must wait between contracts.",
})

hitman("targetCooldown", {
	type = "duration",
	default = 300,
	min = 0,
	description = "Seconds before the same player can be targeted again.",
})
