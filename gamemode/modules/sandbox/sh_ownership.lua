local MODULE = DarkRP.Modules:Get("sandbox")
local Ownership = MODULE:Service("Ownership")

local Net = DarkRP.Net
local NAME_LENGTH = 64

Ownership.NAME_LENGTH = NAME_LENGTH

Net:Define("sandbox/owner-request", {to = "server", fields = {Net.EntityIndex}, burst = 4, refill = 4})
Net:Define("sandbox/owner", {fields = {Net.EntityIndex, Net.String(NAME_LENGTH)}})
