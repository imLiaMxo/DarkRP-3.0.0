local MODULE = DarkRP.Modules:Get("rules")
local Rules = DarkRP.Rules

local Config = DarkRP.Config
local Services = DarkRP.Services
local SPEED_KEYS = {"rules.walkSpeed", "rules.runSpeed", "rules.arrestedSpeed"}

function Rules:SpeedsFor(ply)
	local police = Services:Get("Police")
	local jobs = Services:Get("Jobs")
	local job = jobs and jobs:Of(ply)

	if police and police:IsArrested(ply) then
		local slow = Config:Get("rules.arrestedSpeed")

		return slow, slow
	end

	local walk = job and job.walkSpeed or Config:Get("rules.walkSpeed")
	local run = job and job.runSpeed or Config:Get("rules.runSpeed")

	return walk, run
end

function Rules:ApplySpeeds(ply)
	if not IsValid(ply) then return end

	local walk, run = self:SpeedsFor(ply)

	ply:SetWalkSpeed(walk)
	ply:SetRunSpeed(run)
end

function Rules:ApplyAllSpeeds()
	for _, ply in player.Iterator() do
		self:ApplySpeeds(ply)
	end
end

local function apply(ply)
	Rules:ApplySpeeds(ply)
end

MODULE:Hook("PlayerSpawn", "apply-speeds", function(ply)
	timer.Simple(0, function() Rules:ApplySpeeds(ply) end)
end)

MODULE:On("PlayerArrested", "apply-speeds", apply)
MODULE:On("PlayerReleased", "apply-speeds", apply)
MODULE:On("PlayerChangedJob", "apply-speeds", apply)

for _, key in ipairs(SPEED_KEYS) do
	Config:Watch(key, "rules/speeds", function() Rules:ApplyAllSpeeds() end)
end

MODULE:OnUnload(function()
	for _, key in ipairs(SPEED_KEYS) do
		Config:Unwatch(key, "rules/speeds")
	end
end)
