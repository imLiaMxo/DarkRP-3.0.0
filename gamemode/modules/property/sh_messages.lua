local Property = DarkRP.Property

local Net = DarkRP.Net
local TITLE_LENGTH = 64
local GROUP_LENGTH = 32
local MAX_CO_OWNERS = 16
local SYNC_CHUNK = 255

Property.SYNC_CHUNK = SYNC_CHUNK
Property.GROUP_LENGTH = GROUP_LENGTH

local DoorRecord = Net.Struct({
	{"index", Net.EntityIndex},
	{"owner", Net.PlayerIndex},
	{"coOwners", Net.Array(Net.PlayerIndex, MAX_CO_OWNERS)},
	{"title", Net.String(TITLE_LENGTH)},
	{"group", Net.String(GROUP_LENGTH)},
	{"unownable", Net.Bool},
	{"price", Net.Optional(Net.Money)},
})

Net:Define("property/door", {fields = {DoorRecord}})
Net:Define("property/doors", {fields = {Net.Array(DoorRecord, SYNC_CHUNK)}})
Net:Define("property/clear", {fields = {Net.EntityIndex}})
