local Interactions = DarkRP.Interactions

local Net = DarkRP.Net

Net:Define("interaction/run", {
	to = "server",
	sequenced = true,
	fields = {Net.Id, Net.EntityIndex, Net.Optional(Net.String(Interactions.MAX_INPUT))},
	burst = 4,
	refill = 2,
})
