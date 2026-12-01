local Net = DarkRP.Net

local COUNT_BITS = 16
local REQUEST_COOLDOWN = 1

Net:Define("example/collect", {
	to = "server",
	sequenced = true,
	alive = true,
	cooldown = REQUEST_COOLDOWN,
	fields = {Net.Entity},
})

Net:Define("example/total", {fields = {Net.UInt(COUNT_BITS)}})
