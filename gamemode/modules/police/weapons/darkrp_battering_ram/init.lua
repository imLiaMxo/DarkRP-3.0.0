local Police = DarkRP.Police

local Config = DarkRP.Config
local Events = DarkRP.Events
local Commands = DarkRP.Commands
local Util = DarkRP.Util
local RAM_SOUND = "physics/wood/wood_box_impact_hard3.wav"

local function mayBreach(officer, door, property)
	if not Config:Get("police.ramNeedsWarrant") then return true end

	local owner = property:GetOwner(door)

	if not IsValid(owner) then return true end

	return Police:HasWarrant(owner) or Police:IsWanted(owner) or owner == officer
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	local property = DarkRP.Services:Get("Property")

	self:SetNextPrimaryFire(CurTime() + Config:Get("police.ramCooldown"))

	if not property or not Police:IsOfficer(owner) then return end

	local door = Util.EyeTrace(owner, Config:Get("police.arrestRange")).Entity

	if not property:IsProperty(door) then return end

	if not mayBreach(owner, door, property) then
		Commands:Reply(owner, "error", "police.ram_denied")

		return
	end

	owner:EmitSound(RAM_SOUND)
	property:Open(door)
	Events:Emit("PlayerRammedDoor", owner, door)
	Events:Emit("Audit", "police", "door_rammed", {actor = owner, target = door:GetClass()})
end
