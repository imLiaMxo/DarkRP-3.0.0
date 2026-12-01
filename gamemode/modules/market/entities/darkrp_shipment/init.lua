local Market = DarkRP.Market

local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local CRATE_MODEL = "models/Items/item_item_crate.mdl"
local DISPENSE_LIFT = Vector(0, 0, 40)

function ENT:Initialize()
	self:SetModel(CRATE_MODEL)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)
	self.nextUse = 0

	local physics = self:GetPhysicsObject()

	if IsValid(physics) then
		physics:Wake()
	end
end

function ENT:SetContents(entry, amount)
	self.entry = entry
	self:SetLabel(Market:GetName(entry))
	self:SetRemaining(amount)
end

function ENT:SetBuyer(ply)
	self.buyer = ply:SteamID64()
end

function ENT:DispenseItem(activator, item, inventory)
	if not inventory:CanFit(activator, item, 1) then
		Commands:Reply(activator, "error", "market.no_space")

		return false
	end

	return inventory:Give(activator, item, 1, {reason = "shipment", actor = activator}) == true
end

function ENT:DispenseWeapon(class)
	local weapon = ents.Create(class)
	if not IsValid(weapon) then return false end

	weapon:SetPos(self:GetPos() + DISPENSE_LIFT)
	weapon:Spawn()

	return true
end

function ENT:Dispense(activator)
	local item, inventory = Market:ItemFor(self.entry)

	if item then return self:DispenseItem(activator, item, inventory) end
	if not self.entry.weapon then return false end

	return self:DispenseWeapon(self.entry.weapon)
end

function ENT:Use(activator)
	if not activator:IsPlayer() or self.nextUse > CurTime() or not self.entry then return end

	self.nextUse = CurTime() + Config:Get("market.shipmentUseCooldown")

	if self:GetRemaining() <= 0 or not self:Dispense(activator) then return end

	self:SetRemaining(self:GetRemaining() - 1)
	Events:Emit("PlayerOpenedShipment", activator, self, self.entry)

	if self:GetRemaining() > 0 then return end

	self:Remove()
end

function ENT:GetInspectData()
	return {
		contents = self.entry and self.entry.id or "",
		remaining = tostring(self:GetRemaining()),
		buyer = self.buyer or "",
	}
end
