local Inventory = DarkRP.Inventory

local Config = DarkRP.Config
local PlayerData = DarkRP.PlayerData
local USE_COOLDOWN = 0.5

function ENT:Initialize()
	self:SetModel(Config:Get("inventory.containerModel"))
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)
	Inventory:CreateContainerInventory(self)

	local physics = self:GetPhysicsObject()

	if IsValid(physics) then
		physics:Wake()
	end
end

function ENT:SetContainerOwner(ply)
	self.ownerId = IsValid(ply) and ply:SteamID64() or nil
end

function ENT:GetContainerOwner()
	return self.ownerId
end

function ENT:GetInventory()
	return self.inventory
end

function ENT:Use(activator)
	if not activator:IsPlayer() or not PlayerData:IsReady(activator) then return end
	if (activator.darkrpNextContainerUse or 0) > CurTime() then return end

	activator.darkrpNextContainerUse = CurTime() + USE_COOLDOWN

	local ok, problem = Inventory:OpenContainer(activator, self)

	if not ok then
		Inventory:ReplyOpenFailure(activator, problem)
	end
end

function ENT:OnRemove()
	Inventory:ReleaseContainer(self)
end
