local MODULE = DarkRP.Modules:Get("playerdata")
local PlayerData = MODULE:Service("PlayerData")

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local SECONDS_BITS = 32

MODULE:Var("playtime", {codec = Net.UInt(SECONDS_BITS), default = 0})
MODULE:Var("sessionStart", {codec = Net.Double, default = 0})

if SERVER then return end

function PlayerData:GetPlaytime(ply)
	local base = Vars:Get(ply, "playtime") or 0
	local started = Vars:Get(ply, "sessionStart") or 0

	if started <= 0 then return base end

	return base + math.max(CurTime() - started, 0)
end
