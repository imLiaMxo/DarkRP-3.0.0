local MODULE = DarkRP.Modules:Get("example")

MODULE:Config("example.reward", {
	type = "money",
	default = 25,
	min = 0,
	replicated = true,
	category = "example",
	description = "Cash paid each time a player collects from an example crate.",
})

MODULE:Config("example.cooldown", {
	type = "duration",
	default = 60,
	min = 1,
	category = "example",
	description = "Seconds a player must wait between collections.",
})

MODULE:Permission("example.manage", {
	description = "Reset example crate cooldowns.",
	default = "admin",
})

MODULE:Phrases("en", {
	["example.collected"] = "You collected %s.",
	["example.wait"] = "Come back in %s.",
	["example.reset"] = "Reset the cooldown of %s.",
	["example.crate"] = "Example crate",
	["example.tab"] = "Example",
	["example.collect"] = "Collect",
	["example.total"] = "Collected so far: %d",
	["economy.reason.example_reward"] = "Example reward",
})
