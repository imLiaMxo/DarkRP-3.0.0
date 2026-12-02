local Agendas = DarkRP.Agendas

Agendas:Register("police", {
	title = "agendas.police",
	managers = {"mayor", "chief"},
	listeners = {"police"},
})

Agendas:Register("gang", {
	title = "agendas.gang",
	managers = {"mobboss"},
	listeners = {"gangster"},
})
