local Inventory = DarkRP.Inventory

local Config = DarkRP.Config
local PlayerData = DarkRP.PlayerData
local USE_COOLDOWN = 0.5

function ENT:Initialize()
	self:SetModel(Config:Get("inventory.stashModel"))
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)

	local physics = self:GetPhysicsObject()

	if IsValid(physics) then
		physics:EnableMotion(false)
	end
end

function ENT:Use(activator)
	if not activator:IsPlayer() or not PlayerData:IsReady(activator) then return end
	if (activator.darkrpNextContainerUse or 0) > CurTime() then return end

	activator.darkrpNextContainerUse = CurTime() + USE_COOLDOWN
	Inventory:OpenStash(activator, self)
end
