local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Net = DarkRP.Net
local Events = DarkRP.Events
local Items = DarkRP.Items

Inventory.views = Inventory.views or {}

function Inventory:GetView(handle)
	return self.views[handle]
end

function Inventory:FindView(typeId, mine)
	for _, view in pairs(self.views) do
		if view.type == typeId and view.mine == mine then return view end
	end
end

function Inventory:GetOwn()
	return self:FindView("player", true)
end

function Inventory:GetEquipmentView()
	return self:FindView("equipment", true)
end

function Inventory:GetExternal()
	for _, view in pairs(self.views) do
		local own = view.mine and (view.type == "player" or view.type == "equipment")

		if not own then return view end
	end
end

function Inventory:ViewWeight(view)
	local weight = 0

	for _, record in pairs(view.items) do
		local definition = Items:Get(record.item)

		weight = weight + (definition and definition.weight or 0) * record.amount
	end

	return weight
end

function Inventory:CountOwn(itemId)
	local view = self:GetOwn()
	if not view then return 0 end

	local total = 0

	for _, record in pairs(view.items) do
		if record.item == itemId then
			total = total + record.amount
		end
	end

	return total
end

function Inventory:RequestMove(sourceHandle, sourceSlot, destinationHandle, destinationSlot, amount)
	return Net:SendToServer("inventory/move", sourceHandle, sourceSlot, destinationHandle, destinationSlot, amount or 0)
end

function Inventory:RequestUse(handle, slot)
	return Net:SendToServer("inventory/use", handle, slot)
end

function Inventory:RequestDrop(handle, slot, amount)
	return Net:SendToServer("inventory/drop", handle, slot, amount or 0)
end

function Inventory:RequestEquip(handle, slot)
	return Net:SendToServer("inventory/equip", handle, slot)
end

function Inventory:RequestUnequip(slot)
	return Net:SendToServer("inventory/unequip", slot)
end

function Inventory:RequestClose(handle)
	return Net:SendToServer("inventory/close-request", handle)
end

function Inventory:RequestLock(handle)
	return Net:SendToServer("inventory/lock", handle)
end

MODULE:Receive("inventory/open", function(handle, typeId, slots, maxWeight, mine, writable, locked, entries)
	local view = {
		handle = handle,
		type = typeId or "container",
		slots = slots,
		maxWeight = maxWeight,
		mine = mine,
		writable = writable,
		locked = locked,
		items = {},
	}

	for _, entry in ipairs(entries) do
		view.items[entry.slot] = entry.record
	end

	Inventory.views[handle] = view
	Events:Emit("InventoryViewOpened", view)
end)

MODULE:Receive("inventory/slot", function(handle, slot, record)
	local view = Inventory.views[handle]
	if not view then return end

	view.items[slot] = record
	Events:Emit("InventoryViewChanged", view, slot)
end)

MODULE:Receive("inventory/close", function(handle)
	local view = Inventory.views[handle]
	if not view then return end

	Inventory.views[handle] = nil
	Events:Emit("InventoryViewClosed", view)
end)

MODULE:Receive("inventory/locked", function(handle, locked)
	local view = Inventory.views[handle]
	if not view then return end

	view.locked = locked
	Events:Emit("InventoryViewChanged", view)
end)

MODULE:Receive("inventory/show", function()
	Events:Emit("InventoryMenuRequested")
end)
