local MODULE = DarkRP.Modules:Get("sandbox")
local Sandbox = DarkRP.Sandbox

local Config = DarkRP.Config
local Permissions = DarkRP.Permissions
local SAFE_FALL_SPEED = 526.5
local FATAL_FALL_SPEED = 922.5
local FULL_HEALTH = 100

function Sandbox:CanNoclip(ply)
	if not ply:Alive() or ply:InVehicle() then return false end

	return Permissions:Has(ply, "sandbox.noclip")
end

MODULE:Hook("PlayerNoClip", "gate-noclip", function(ply, desired)
	if not desired then return end
	if Sandbox:CanNoclip(ply) then return true end

	return Sandbox:Deny(ply, "sandbox.no_noclip")
end)

MODULE:Hook("CanPlayerSuicide", "gate-suicide", function(ply)
	if Config:Get("sandbox.allowSuicide") then return end

	return Sandbox:Deny(ply, "sandbox.no_suicide")
end)

MODULE:Hook("GetFallDamage", "realistic-fall-damage", function(_, speed)
	if not Config:Get("sandbox.realisticFallDamage") then return end

	local excess = math.max(speed - SAFE_FALL_SPEED, 0)

	return excess * FULL_HEALTH / (FATAL_FALL_SPEED - SAFE_FALL_SPEED)
end)

MODULE:Hook("PlayerLoadout", "replace-sandbox-loadout", function(ply)
	if DarkRP.Modules:IsLoaded("jobs") then return end

	for _, class in ipairs(Config:Get("sandbox.fallbackLoadout")) do
		ply:Give(class)
	end

	return true
end)
