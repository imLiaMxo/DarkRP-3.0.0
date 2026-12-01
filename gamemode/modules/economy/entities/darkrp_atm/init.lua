local Economy = DarkRP.Economy

local Config = DarkRP.Config
local PlayerData = DarkRP.PlayerData
local USE_COOLDOWN = 1

function ENT:Initialize()
	self:SetModel(Config:Get("economy.atmModel"))
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)
	Economy:RegisterAtm(self)

	local physics = self:GetPhysicsObject()

	if IsValid(physics) then
		physics:EnableMotion(false)
	end
end

function ENT:Use(activator)
	if not activator:IsPlayer() or not PlayerData:IsReady(activator) then return end
	if (activator.darkrpNextAtmUse or 0) > CurTime() then return end

	activator.darkrpNextAtmUse = CurTime() + USE_COOLDOWN
	Economy:OpenBank(activator)
end

function ENT:OnRemove()
	Economy:UnregisterAtm(self)
end
