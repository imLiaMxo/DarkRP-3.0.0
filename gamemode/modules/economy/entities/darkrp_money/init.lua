local Economy = DarkRP.Economy

local Events = DarkRP.Events
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local REMOVE_DELAY = 0

function ENT:Initialize()
	self:SetModel(Config:Get("economy.moneyModel"))
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	self.amount = self.amount or 0
	Economy.looseCash[self] = true

	local physics = self:GetPhysicsObject()

	if IsValid(physics) then
		physics:Wake()
	end
end

function ENT:SetAmount(minor)
	self.amount = minor
	self:SetLabel(Currency:Format(minor))
end

function ENT:GetAmount()
	return self.amount
end

function ENT:Use(activator)
	if self.claimed or not activator:IsPlayer() then return end

	self.claimed = true

	local ok, problem = Economy:Post({
		to = Economy:GetWallet(activator),
		amount = self.amount,
		reason = "pickup",
		source = "economy",
		actor = activator,
	})

	if not ok then
		self.claimed = false
		Commands:Reply(activator, "error", problem)

		return
	end

	Events:Emit("PlayerPickedUpMoney", activator, Currency:ToMajor(self.amount), self)
	self:Remove()
end

function ENT:StartTouch(other)
	local mergeable = other:GetClass() == self:GetClass() and not self.claimed and not other.claimed

	if not mergeable or self:EntIndex() > other:EntIndex() then return end

	self:SetAmount(self.amount + other.amount)
	other.claimed = true
	other.amount = 0
	SafeRemoveEntityDelayed(other, REMOVE_DELAY)
end

function ENT:OnRemove()
	Economy.looseCash[self] = nil
end
