local MODULE = DarkRP.Modules:Get("police")
local Police = MODULE:Service("Police")

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Config = DarkRP.Config
local Permissions = DarkRP.Permissions
local REASON_LENGTH = 64

Police.REASON_LENGTH = REASON_LENGTH
Police.laws = Police.laws or {}
Police.lockdown = Police.lockdown or false

MODULE:Var("arrested", {codec = Net.Bool, default = false})
MODULE:Var("releaseTime", {codec = Net.Float, private = true})
MODULE:Var("wanted", {codec = Net.Bool, default = false})
MODULE:Var("wantedReason", {codec = Net.String(REASON_LENGTH)})
MODULE:Var("warranted", {codec = Net.Bool, default = false})

local function hasFlag(ply, flag)
	local jobs = DarkRP.Services:Get("Jobs")

	return jobs ~= nil and jobs:HasFlag(ply, flag)
end

function Police:IsOfficer(ply)
	return hasFlag(ply, "police") or Permissions:Has(ply, "police.officer")
end

function Police:CanRelease(ply)
	return self:IsOfficer(ply) or hasFlag(ply, "jailbreak")
end

function Police:IsMayor(ply)
	return hasFlag(ply, "mayor")
end

function Police:IsArrested(ply)
	return Vars:Get(ply, "arrested") == true
end

function Police:IsWanted(ply)
	return Vars:Get(ply, "wanted") == true
end

function Police:HasWarrant(ply)
	return Vars:Get(ply, "warranted") == true
end

function Police:GetWantedReason(ply)
	return Vars:Get(ply, "wantedReason") or ""
end

function Police:GetLaws()
	return self.laws
end

function Police:IsLockdown()
	return self.lockdown
end

function Police:InRange(officer, target)
	local range = Config:Get("police.arrestRange")

	return officer:GetPos():DistToSqr(target:GetPos()) <= range * range
end

function Police:MayArrest(officer, target)
	if not self:IsOfficer(officer) or officer == target or self:IsArrested(target) then return false end
	if self:IsOfficer(target) and not Config:Get("police.arrestOfficers") then return false end

	return self:IsWanted(target) or not Config:Get("police.arrestRequiresWanted")
end
