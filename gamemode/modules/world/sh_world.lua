local MODULE = DarkRP.Modules:Get("world")

MODULE:Permission("world.manage", {
	description = "Place and remove persistent map entities.",
	default = "superadmin",
})

MODULE:Config("world.placeRange", {
	type = "number",
	default = 300,
	min = 32,
	category = "world",
	description = "Furthest distance at which a persistent entity can be placed.",
})

MODULE:Phrases("en", {
	["world.unknown_class"] = "\"%s\" cannot be placed. Use /placeables for a list.",
	["world.placed"] = "Placed %s. It will be restored on every restart.",
	["world.removed"] = "Removed %s.",
	["world.not_persistent"] = "You are not looking at a placed entity.",
	["world.too_far"] = "Look at a surface that is closer.",
	["world.placeable_line"] = "%s - %s",
	["world.saved"] = "Saved the position of %s.",
})
