local Net = DarkRP.Net

local LAW_LENGTH = 160
local MAX_LAWS = 32
local NAME_LENGTH = 64
local MAX_ENTRIES = 48
local AMOUNT_BITS = 16

Net:Define("police/laws", {fields = {Net.Array(Net.String(LAW_LENGTH), MAX_LAWS)}})
Net:Define("police/lockdown", {fields = {Net.Bool}})

DarkRP.Police.LAW_LENGTH = LAW_LENGTH
DarkRP.Police.MAX_SEARCH_AMOUNT = 2 ^ AMOUNT_BITS - 1

Net:Define("police/search", {
	fields = {
		Net.PlayerIndex,
		Net.Bool,
		Net.Array(Net.String(NAME_LENGTH), MAX_ENTRIES),
		Net.Array(Net.Struct({
			{"name", Net.String(NAME_LENGTH)},
			{"amount", Net.UInt(AMOUNT_BITS)},
		}), MAX_ENTRIES),
	},
})
