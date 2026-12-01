local MODULE = DarkRP.Modules:Get("hitman")
local Hitman = MODULE:Service("Hitman")

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local Jobs = DarkRP.Jobs
local HITMAN_FLAG = "hitman"
local REQUEST_COOLDOWN = 1

MODULE:Var("hitPrice", {codec = Net.Money, default = 0})
MODULE:Var("hitTarget", {codec = Net.PlayerIndex, private = true, default = 0})
MODULE:Var("hitExpires", {codec = Net.Float, private = true, default = 0})
MODULE:Var("hitReward", {codec = Net.Money, private = true, default = 0})

MODULE:Permission("hitman.manage", {
	description = "Cancel the contract of any hitman.",
	default = "admin",
})

Net:Define("hitman/request", {
	to = "server",
	sequenced = true,
	alive = true,
	cooldown = REQUEST_COOLDOWN,
	fields = {Net.Player, Net.Player, Net.Money},
})

function Hitman:IsHitman(ply)
	return Jobs:HasFlag(ply, HITMAN_FLAG)
end

function Hitman:GetPrice(ply)
	local stored = Vars:Get(ply, "hitPrice") or 0

	if stored > 0 then return Currency:ToMajor(stored) end

	return Config:Get("hitman.defaultPrice")
end

function Hitman:HasContract(ply)
	return (Vars:Get(ply, "hitTarget") or 0) ~= 0
end

function Hitman:GetTarget(ply)
	local index = Vars:Get(ply, "hitTarget") or 0
	if index == 0 then return nil end

	local target = Entity(index)

	return IsValid(target) and target or nil
end

function Hitman:GetReward(ply)
	return Currency:ToMajor(Vars:Get(ply, "hitReward") or 0)
end

function Hitman:TimeLeft(ply)
	return math.max((Vars:Get(ply, "hitExpires") or 0) - CurTime(), 0)
end
