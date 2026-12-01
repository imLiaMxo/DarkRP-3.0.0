local Net = DarkRP.Net

local NAME_LENGTH = 32
local USAGE_LENGTH = 160
local DESCRIPTION_LENGTH = 200
local MAX_COMMANDS = 511
local REQUEST_COOLDOWN = 2

Net:Define("core/commands-request", {to = "server", cooldown = REQUEST_COOLDOWN})

Net:Define("core/commands", {
	fields = {
		Net.Array(Net.Struct({
			{"name", Net.String(NAME_LENGTH)},
			{"usage", Net.String(USAGE_LENGTH)},
			{"description", Net.String(DESCRIPTION_LENGTH)},
		}), MAX_COMMANDS),
	},
})
