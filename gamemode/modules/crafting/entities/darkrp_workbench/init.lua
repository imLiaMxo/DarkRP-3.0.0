local Crafting = DarkRP.Crafting

local Config = DarkRP.Config
local PlayerData = DarkRP.PlayerData
local USE_COOLDOWN = 0.5

function ENT:Initialize()
	self:SetModel(Config:Get("crafting.workbenchModel"))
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
	if (activator.darkrpNextWorkbenchUse or 0) > CurTime() then return end

	activator.darkrpNextWorkbenchUse = CurTime() + USE_COOLDOWN
	Crafting:Open(activator, self)
end
