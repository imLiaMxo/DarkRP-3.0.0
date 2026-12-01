local MODULE = DarkRP.Modules:Get("police")

local MAX_LAWS = 32

local function setting(key, definition)
	definition.category = "police"
	MODULE:Config("police." .. key, definition)
end

setting("arrestTime", {type = "duration", default = 120, min = 10, replicated = true, description = "Seconds an arrest lasts by default."})
setting("maxArrestTime", {type = "duration", default = 600, min = 10, description = "Longest arrest an officer may hand out."})
setting("arrestRange", {type = "number", default = 110, min = 32, replicated = true, description = "Distance within which officers can arrest, search and fine."})
setting("arrestRequiresWanted", {type = "boolean", default = false, replicated = true, description = "Only wanted players can be arrested."})
setting("arrestOfficers", {type = "boolean", default = false, replicated = true, description = "Allow officers to arrest other officers."})
setting("wantedTime", {type = "duration", default = 300, min = 10, description = "Seconds before a wanted status expires."})
setting("warrantTime", {type = "duration", default = 300, min = 10, description = "Seconds a search warrant stays valid."})
setting("warrantNeedsMayor", {type = "boolean", default = true, description = "Warrants need the mayor's approval while a mayor is in office."})
setting("fineTimeout", {type = "duration", default = 30, min = 5, description = "Seconds a player has to answer a fine."})
setting("maxFine", {type = "money", default = 1000, min = 0, replicated = true, description = "Largest fine an officer may issue."})
setting("lockdownCooldown", {type = "duration", default = 300, min = 0, description = "Seconds between lockdowns."})
setting("maxLaws", {type = "integer", default = 12, min = 1, max = MAX_LAWS, replicated = true, description = "Laws that can be in force at once."})
setting("ramCooldown", {type = "number", default = 2, min = 0.1, description = "Seconds between battering ram swings."})
setting("ramNeedsWarrant", {type = "boolean", default = true, description = "Battering rams only open doors whose owner has a warrant or is wanted."})
setting("stripOnArrest", {type = "boolean", default = true, description = "Remove a player's weapons when they are arrested."})

setting("defaultLaws", {
	type = "list",
	default = {
		"Do not attack other citizens except in self-defence.",
		"Do not steal or break into the homes of others.",
		"Money printers are illegal.",
	},
	description = "Laws in force when the server starts or the laws are reset.",
})

MODULE:Permission("police.manage", {
	description = "Set jail positions and override police restrictions.",
	default = "admin",
})

MODULE:Permission("police.officer", {
	description = "Use police powers without holding a police job.",
	default = false,
})
