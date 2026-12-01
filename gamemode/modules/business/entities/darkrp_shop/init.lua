local Business = DarkRP.Business

local Config = DarkRP.Config
local Util = DarkRP.Util
local USE_COOLDOWN = 1

function ENT:Initialize()
	self:SetModel(Config:Get("business.shopModel"))
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)
	self.nextUse = 0
	Business:RegisterShop(self)

	local physics = self:GetPhysicsObject()

	if IsValid(physics) then
		physics:EnableMotion(false)
	end
end

function ENT:SetBusiness(business)
	self.businessId = business.id
	self:SetLabel(business.name)
end

function ENT:Use(activator)
	if not activator:IsPlayer() or self.nextUse > CurTime() then return end

	self.nextUse = CurTime() + USE_COOLDOWN
	Business:SendShop(activator, self)
end

function ENT:GetPersistData()
	return {business = self.businessId and Util.FormatId(self.businessId) or nil}
end

function ENT:ApplyPersistData(data)
	local id = tonumber(data.business)
	if not id then return end

	self.businessId = id

	Business:Load(id, function(business)
		if not IsValid(self) then return end

		if not business then
			self:Remove()

			return
		end

		self:SetLabel(business.name)
	end)
end

function ENT:OnRemove()
	Business:UnregisterShop(self)
end

function ENT:GetInspectData()
	return {business = self:GetLabel()}
end
