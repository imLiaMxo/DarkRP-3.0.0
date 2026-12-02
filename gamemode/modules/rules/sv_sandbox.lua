local MODULE = DarkRP.Modules:Get("rules")
local Rules = DarkRP.Rules

local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local Util = DarkRP.Util
local SAFE_FALL_SPEED = 526.5
local FATAL_FALL_SPEED = 922.5
local FULL_HEALTH = 100
local NOTICE_INTERVAL = 1

Rules.notices = Rules.notices or Util.Cooldown(NOTICE_INTERVAL)

function Rules:Deny(ply, problem, ...)
	if self.notices:Try(ply) then
		Commands:Reply(ply, "error", problem, ...)
	end

	return false
end

function Rules:CanNoclip(ply)
	if not ply:Alive() or ply:InVehicle() then return false end

	return Permissions:Has(ply, "rules.noclip")
end

MODULE:Hook("PlayerNoClip", "gate-noclip", function(ply, desired)
	if not desired then return end
	if Rules:CanNoclip(ply) then return true end

	return Rules:Deny(ply, "rules.no_noclip")
end)

MODULE:Hook("CanPlayerSuicide", "gate-suicide", function(ply)
	if Config:Get("rules.allowSuicide") then return end

	return Rules:Deny(ply, "rules.no_suicide")
end)

MODULE:Hook("PlayerSpray", "gate-sprays", function(ply)
	if Config:Get("rules.sprays") then return end

	Rules:Deny(ply, "rules.no_sprays")

	return true
end)

MODULE:Hook("GetFallDamage", "realistic-fall-damage", function(_, speed)
	if not Config:Get("rules.realisticFallDamage") then return end

	local excess = math.max(speed - SAFE_FALL_SPEED, 0)

	return excess * FULL_HEALTH / (FATAL_FALL_SPEED - SAFE_FALL_SPEED)
end)

MODULE:Hook("PlayerLoadout", "replace-sandbox-loadout", function(ply)
	if DarkRP.Modules:IsLoaded("jobs") then return end

	for _, class in ipairs(Config:Get("rules.fallbackLoadout")) do
		ply:Give(class)
	end

	return true
end)
