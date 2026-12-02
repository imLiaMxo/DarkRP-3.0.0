local MODULE = DarkRP.Modules:Get("dpp")
local DPP = MODULE:Service("DPP")

MODULE:Service("Ownership")

local Net = DarkRP.Net
local Config = DarkRP.Config
local STEAMID_LENGTH = 20
local NAME_LENGTH = 64
local FLAG_BITS = 5
local COUNT_BITS = 16
local MAX_BUDDIES = 64
local MAX_OWNERS = 128
local REQUEST_BURST = 4
local EDIT_BURST = 8
local OVERVIEW_COOLDOWN = 1
local CLEANUP_COOLDOWN = 2

DPP.ACTIONS = {"physgun", "gravgun", "tool", "use", "damage"}
DPP.FLAGS = {physgun = 1, gravgun = 2, tool = 4, use = 8, damage = 16}
DPP.ALL_FLAGS = 31
DPP.MAX_BUDDIES = MAX_BUDDIES
DPP.NAME_LENGTH = NAME_LENGTH
DPP.CPPI_DEFER = 100100
DPP.CPPI_NOT_IMPLEMENTED = 7080
DPP.CPPI_INTERFACE_VERSION = 1.3

DPP.CPPI_CHECKS = {
	CPPICanTool = "tool",
	CPPICanPhysgun = "physgun",
	CPPICanPickup = "gravgun",
	CPPICanPunt = "gravgun",
	CPPICanUse = "use",
	CPPICanDamage = "damage",
	CPPICanDrive = "drive",
	CPPICanProperty = "property",
	CPPICanEditVariable = "property",
}

DPP.SPAWN_NODES = {
	props = "dpp.spawn.props",
	ragdolls = "dpp.spawn.ragdolls",
	effects = "dpp.spawn.effects",
	entities = "dpp.spawn.entities",
	weapons = "dpp.spawn.weapons",
	npcs = "dpp.spawn.npcs",
	vehicles = "dpp.spawn.vehicles",
}

MODULE:Var("propCount", {codec = Net.UInt(COUNT_BITS), private = true, default = 0})
MODULE:Var("propLimit", {codec = Net.UInt(COUNT_BITS), private = true, default = 0})

function DPP:HasFlag(flags, action)
	return bit.band(flags or 0, self.FLAGS[action] or 0) ~= 0
end

function DPP:IsEnabled()
	return Config:Get("dpp.enabled") == true
end

Net:Define("dpp/owner-request", {to = "server", fields = {Net.EntityIndex}, burst = REQUEST_BURST, refill = REQUEST_BURST})
Net:Define("dpp/owner", {fields = {Net.EntityIndex, Net.String(NAME_LENGTH), Net.UInt(FLAG_BITS)}})

Net:Define("dpp/buddy-set", {
	to = "server",
	burst = EDIT_BURST,
	refill = EDIT_BURST,
	fields = {Net.String(STEAMID_LENGTH), Net.UInt(FLAG_BITS)},
})

Net:Define("dpp/buddies", {
	fields = {
		Net.Array(Net.Struct({
			{"steamId", Net.String(STEAMID_LENGTH)},
			{"name", Net.String(NAME_LENGTH)},
			{"flags", Net.UInt(FLAG_BITS)},
		}), MAX_BUDDIES),
	},
})

Net:Define("dpp/overview-request", {to = "server", cooldown = OVERVIEW_COOLDOWN})

Net:Define("dpp/overview", {
	fields = {
		Net.Array(Net.Struct({
			{"steamId", Net.String(STEAMID_LENGTH)},
			{"name", Net.String(NAME_LENGTH)},
			{"count", Net.UInt(COUNT_BITS)},
			{"online", Net.Bool},
		}), MAX_OWNERS),
	},
})

Net:Define("dpp/cleanup-own", {to = "server", cooldown = CLEANUP_COOLDOWN})
