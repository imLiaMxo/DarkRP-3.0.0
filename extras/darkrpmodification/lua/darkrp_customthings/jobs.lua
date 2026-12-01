local Jobs = DarkRP.Jobs

Jobs:RegisterCategory("transport", {
	name = "Transport",
	color = Color(240, 200, 40),
	sortOrder = 35,
})

Jobs:Register("taxi", {
	name = "Taxi Driver",
	description = "Drive people around the city and agree a fare before you set off.",
	color = Color(240, 200, 40),
	models = {"models/player/group01/male_07.mdl", "models/player/group01/female_02.mdl"},
	weapons = {},
	command = "taxi",
	max = 4,
	salary = 55,
	category = "transport",
	radio = {"taxi"},
	flags = {driver = true},
})
