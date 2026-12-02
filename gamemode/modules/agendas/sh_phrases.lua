local MODULE = DarkRP.Modules:Get("agendas")

MODULE:Phrases("en", {
	["agendas.police"] = "Police agenda",
	["agendas.gang"] = "Gang agenda",
	["agendas.none"] = "Your job has no agenda.",
	["agendas.not_manager"] = "Only the job in charge can change the agenda.",
	["agendas.too_many_lines"] = "The agenda can have at most %s lines.",
	["agendas.blocked"] = "The agenda cannot be changed right now.",
	["agendas.updated"] = "%s was updated.",
	["agendas.cleared"] = "%s was cleared.",
	["agendas.hint"] = "Nothing yet. Write it with /agenda and add lines with /addagenda.",
	["agendas.empty"] = "Nothing yet.",
})
