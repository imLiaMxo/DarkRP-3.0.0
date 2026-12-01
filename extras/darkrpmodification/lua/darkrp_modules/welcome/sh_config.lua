local MODULE = DarkRP.Modules:Get("welcome")

MODULE:Config("welcome.starterItems", {
	type = "map",
	default = {food = 2, health_kit = 1},
	category = "welcome",
	description = "Items given to a player the first time they join, keyed by item id.",
})

MODULE:Phrases("en", {
	["welcome.back"] = "Welcome back, %s.",
	["welcome.first"] = "Welcome to the city, %s. A starter kit is in your inventory.",
})
