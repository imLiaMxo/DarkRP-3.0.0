local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Net = DarkRP.Net
local Config = DarkRP.Config
local Events = DarkRP.Events
local RANGE_CHECK_INTERVAL = 1
local EMPTY = {}

Inventory.viewing = Inventory.viewing or {}

function Inventory:RecordOf(item)
	return {
		item = item.def,
		amount = item.amount,
		durability = item.durability,
		serial = item.serial or "",
		meta = item.meta,
	}
end

function Inventory:Snapshot(inventory)
	local entries = {}

	for slot = 1, inventory.slots do
		local item = inventory.items[slot]

		if item then
			entries[#entries + 1] = {slot = slot, record = self:RecordOf(item)}
		end
	end

	return entries
end

function Inventory:IsLocked(inventory)
	local entity = inventory.entity

	return IsValid(entity) and entity.GetLocked ~= nil and entity:GetLocked() == true
end

function Inventory:SendSnapshot(ply, inventory)
	local viewer = inventory.viewers[ply]

	Net:Send(
		"inventory/open",
		ply,
		inventory.handle,
		inventory.type,
		inventory.slots,
		inventory.maxWeight,
		self:IsOwn(ply, inventory),
		not viewer.readOnly,
		self:IsLocked(inventory),
		self:Snapshot(inventory)
	)
end

function Inventory:AddViewer(ply, inventory, options)
	options = options or EMPTY
	inventory.viewers[ply] = {readOnly = options.readOnly == true, anchor = options.anchor}
	self.viewing[ply] = self.viewing[ply] or {}
	self.viewing[ply][inventory] = true
	self:SendSnapshot(ply, inventory)
	Events:Emit("InventoryOpened", ply, inventory)
end

function Inventory:RemoveViewer(ply, inventory)
	if not inventory.viewers[ply] then return false end

	inventory.viewers[ply] = nil

	if self.viewing[ply] then
		self.viewing[ply][inventory] = nil
	end

	if IsValid(ply) then
		Net:Send("inventory/close", ply, inventory.handle)
	end

	Events:Emit("InventoryClosed", ply, inventory)

	return true
end

function Inventory:IsViewer(ply, inventory)
	return inventory.viewers[ply] ~= nil
end

function Inventory:CloseViewers(inventory)
	for ply in pairs(inventory.viewers) do
		self:RemoveViewer(ply, inventory)
	end
end

function Inventory:CloseAll(ply)
	for inventory in pairs(self.viewing[ply] or EMPTY) do
		inventory.viewers[ply] = nil
	end

	self.viewing[ply] = nil
end

function Inventory:InRange(ply, anchor)
	if not IsValid(anchor) then return false end

	local range = Config:Get("inventory.containerRange")

	return ply:GetPos():DistToSqr(anchor:GetPos()) <= range * range
end

function Inventory:CanAccess(ply, inventory, write)
	local viewer = inventory.viewers[ply]

	if not viewer or inventory.unloaded then return false end
	if write and viewer.readOnly then return false end
	if viewer.anchor and not self:InRange(ply, viewer.anchor) then return false end

	return true
end

function Inventory:Recipients(inventory)
	local recipients = {}

	for ply in pairs(inventory.viewers) do
		if IsValid(ply) then
			recipients[#recipients + 1] = ply
		end
	end

	return recipients
end

function Inventory:SyncSlot(inventory, slot)
	local recipients = self:Recipients(inventory)
	if #recipients == 0 then return end

	local item = inventory.items[slot]

	Net:Send("inventory/slot", recipients, inventory.handle, slot, item and self:RecordOf(item) or nil)
end

function Inventory:SyncLock(inventory)
	local recipients = self:Recipients(inventory)
	if #recipients == 0 then return end

	Net:Send("inventory/locked", recipients, inventory.handle, self:IsLocked(inventory))
end

function Inventory:CloseOutOfRange(ply, viewed)
	for inventory in pairs(viewed) do
		local viewer = inventory.viewers[ply]

		if viewer and viewer.anchor and not self:InRange(ply, viewer.anchor) then
			self:RemoveViewer(ply, inventory)
		end
	end
end

MODULE:Timer("close-out-of-range", RANGE_CHECK_INTERVAL, 0, function()
	for ply, viewed in pairs(Inventory.viewing) do
		if IsValid(ply) then
			Inventory:CloseOutOfRange(ply, viewed)
		else
			Inventory:CloseAll(ply)
		end
	end
end)
