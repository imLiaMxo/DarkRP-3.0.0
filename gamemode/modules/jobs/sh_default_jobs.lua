local Jobs = DarkRP.Jobs

local CITIZEN_MODELS = {
	"models/player/group01/male_01.mdl",
	"models/player/group01/male_02.mdl",
	"models/player/group01/male_03.mdl",
	"models/player/group01/male_04.mdl",
	"models/player/group01/male_05.mdl",
	"models/player/group01/male_06.mdl",
	"models/player/group01/male_07.mdl",
	"models/player/group01/male_08.mdl",
	"models/player/group01/male_09.mdl",
	"models/player/group01/female_01.mdl",
	"models/player/group01/female_02.mdl",
	"models/player/group01/female_03.mdl",
	"models/player/group01/female_04.mdl",
	"models/player/group01/female_05.mdl",
	"models/player/group01/female_06.mdl",
}

local GANG_MODELS = {
	"models/player/group03/male_01.mdl",
	"models/player/group03/male_02.mdl",
	"models/player/group03/male_03.mdl",
	"models/player/group03/male_04.mdl",
	"models/player/group03/female_01.mdl",
	"models/player/group03/female_02.mdl",
}

local POLICE_WEAPONS = {
	"darkrp_arrest_baton",
	"darkrp_unarrest_baton",
	"darkrp_battering_ram",
	"weapon_stunstick",
	"weapon_pistol",
}

local CHIEF_WEAPONS = {
	"darkrp_arrest_baton",
	"darkrp_unarrest_baton",
	"darkrp_battering_ram",
	"weapon_stunstick",
	"weapon_357",
}

Jobs:RegisterCategory("citizens", {name = "jobs.category.citizens", color = Color(90, 180, 110), sortOrder = 10})
Jobs:RegisterCategory("government", {name = "jobs.category.government", color = Color(70, 130, 230), sortOrder = 20})
Jobs:RegisterCategory("services", {name = "jobs.category.services", color = Color(230, 170, 70), sortOrder = 30})
Jobs:RegisterCategory("criminals", {name = "jobs.category.criminals", color = Color(150, 150, 150), sortOrder = 40})

Jobs:Register("citizen", {
	name = "Citizen",
	description = "An ordinary member of society. Find work, rent a home and make your own way.",
	color = Color(80, 190, 110),
	models = CITIZEN_MODELS,
	command = "citizen",
	salary = 45,
	category = "citizens",
	sortOrder = 10,
})

Jobs:Register("hobo", {
	name = "Hobo",
	description = "Down on your luck. Beg, busk and build a shelter out of whatever you can find.",
	color = Color(130, 100, 70),
	models = {"models/player/corpse1.mdl"},
	weapons = {"weapon_bugbait"},
	command = "hobo",
	salary = 0,
	category = "citizens",
	sortOrder = 20,
	flags = {hobo = true},
})

Jobs:Register("police", {
	name = "Police Officer",
	description = "Protect the city, enforce the law and arrest those who break it.",
	color = Color(60, 110, 220),
	models = {"models/player/police.mdl", "models/player/police_fem.mdl"},
	weapons = POLICE_WEAPONS,
	ammo = {Pistol = 60},
	command = "police",
	aliases = {"cp"},
	max = 4,
	salary = 65,
	category = "government",
	sortOrder = 10,
	license = true,
	flags = {police = true, government = true},
	radio = {"police"},
})

Jobs:Register("chief", {
	name = "Police Chief",
	description = "Lead the police force and coordinate its officers.",
	color = Color(40, 70, 200),
	models = {"models/player/combine_soldier_prisonguard.mdl"},
	weapons = CHIEF_WEAPONS,
	ammo = {["357"] = 24},
	command = "chief",
	max = 1,
	salary = 75,
	category = "government",
	sortOrder = 20,
	license = true,
	flags = {chief = true, police = true, government = true},
	radio = {"police"},
})

Jobs:Register("mayor", {
	name = "Mayor",
	description = "Run the city. Set the laws and taxes and keep the peace.",
	color = Color(200, 60, 60),
	models = {"models/player/breen.mdl"},
	command = "mayor",
	max = 1,
	salary = 85,
	category = "government",
	sortOrder = 30,
	vote = true,
	resetOnDeath = true,
	flags = {mayor = true, government = true},
	radio = {"police"},
})

Jobs:Register("gundealer", {
	name = "Gun Dealer",
	description = "The only legal source of firearms. Buy shipments and sell them on.",
	color = Color(230, 150, 50),
	models = {"models/player/monk.mdl"},
	command = "gundealer",
	max = 2,
	salary = 45,
	category = "services",
	sortOrder = 10,
	flags = {dealer = true},
})

Jobs:Register("medic", {
	name = "Medic",
	description = "Heal the injured. Charge a fee or work for free, it is up to you.",
	color = Color(70, 200, 190),
	models = {"models/player/kleiner.mdl"},
	weapons = {"weapon_medkit"},
	command = "medic",
	max = 3,
	salary = 45,
	category = "services",
	sortOrder = 20,
	flags = {medic = true},
})

Jobs:Register("gangster", {
	name = "Gangster",
	description = "The lowest rung of organised crime. Work for the mob boss or strike out alone.",
	color = Color(120, 120, 120),
	models = GANG_MODELS,
	command = "gangster",
	max = 4,
	salary = 45,
	category = "criminals",
	sortOrder = 10,
	flags = {criminal = true},
	radio = {"gang"},
})

Jobs:Register("mobboss", {
	name = "Mob Boss",
	description = "Head of the city's organised crime. Direct your gangsters and stay out of jail.",
	color = Color(60, 60, 60),
	models = {"models/player/gman_high.mdl"},
	weapons = {"darkrp_unarrest_baton"},
	command = "mobboss",
	max = 1,
	salary = 60,
	category = "criminals",
	sortOrder = 20,
	flags = {criminal = true, hitman = true, jailbreak = true},
	radio = {"gang"},
})
