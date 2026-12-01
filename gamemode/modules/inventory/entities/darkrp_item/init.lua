local Inventory = DarkRP.Inventory

local Config = DarkRP.Config
local Controller = DarkRP.Controller
local Commands = DarkRP.Commands
local Items = DarkRP.Items
local LIFETIME_CHECK_INTERVAL = 5

function ENT:SetItem(item)
	self.item = item
	self:SetItemId(item.def)
	self:SetAmount(item.amount)
end

function ENT:Initialize()
	local definition = self.item and Items:Get(self.item.def)

	self:SetModel(definition and definition.model or Config:Get("inventory.itemModel"))
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	self.spawnedAt = CurTime()
	Inventory.worldItems[self] = true
	Controller:Register(self, LIFETIME_CHECK_INTERVAL, self.CheckLifetime)

	local physics = self:GetPhysicsObject()

	if IsValid(physics) then
		physics:Wake()
	end
end

function ENT:CheckLifetime(now)
	local lifetime = Config:Get("inventory.worldItemLifetime")

	if lifetime <= 0 or now - self.spawnedAt < lifetime or self.claimed then return end

	self:Remove()
end

function ENT:Use(activator)
	if not activator:IsPlayer() then return end

	local name = self.item and Items:GetName(self.item.def)
	local ok, problem, amount = Inventory:PickUp(activator, self)

	if not ok then
		Inventory:ReplyOpenFailure(activator, problem)

		return
	end

	Commands:Reply(activator, "info", "inventory.picked_up", name, amount)
end

function ENT:OnRemove()
	Inventory:ReleaseWorldItem(self)
end
