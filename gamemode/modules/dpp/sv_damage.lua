local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP
local Ownership = DarkRP.Ownership

local Config = DarkRP.Config
local PlayerData = DarkRP.PlayerData
local PROP_PREFIX = "prop_"

local propDamage = false

local function isProp(entity)
	if not IsValid(entity) or entity:IsPlayer() or entity:IsNPC() then return false end

	return Ownership.owners[entity] ~= nil or string.sub(entity:GetClass(), 1, #PROP_PREFIX) == PROP_PREFIX
end

function DPP:IsPropDamage(damage)
	if not damage:IsDamageType(DMG_CRUSH) then return false end

	return isProp(damage:GetInflictor()) or isProp(damage:GetAttacker())
end

function DPP:DamageSource(damage)
	local attacker = damage:GetAttacker()

	if not IsValid(attacker) then return nil end
	if attacker:IsPlayer() then return attacker end

	local steamId = Ownership.owners[attacker]

	return steamId and PlayerData:GetOnline(steamId) or nil
end

MODULE:Hook("EntityTakeDamage", "protect-from-damage", function(target, damage)
	if target:IsPlayer() then
		if not propDamage and DPP:IsPropDamage(damage) then return true end

		return
	end

	if not Ownership.owners[target] or not DPP:IsProtected("damage") then return end

	local source = DPP:DamageSource(damage)

	if source and not DPP:CanTouch(source, target, "damage") then return true end
end)

Config:Bind("dpp.propDamage", "dpp/prop-damage", function(value)
	propDamage = value == true
end)
