local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Commands = DarkRP.Commands
local Items = DarkRP.Items

local function fail(ply, problem, detail)
	if not problem then return end

	Commands:Reply(ply, "error", problem, detail)
end

local function ownItem(ply, handle, slot)
	local inventory = Inventory:GetByHandle(handle)

	if not inventory or not Inventory:IsOwn(ply, inventory) or not Inventory:CanAccess(ply, inventory, true) then return nil end

	return inventory.items[slot], inventory
end

MODULE:Receive("inventory/move", function(ply, sourceHandle, sourceSlot, destinationHandle, destinationSlot, amount)
	local source, destination = Inventory:GetByHandle(sourceHandle), Inventory:GetByHandle(destinationHandle)

	if not source or not destination then return end
	if not Inventory:CanAccess(ply, source, true) or not Inventory:CanAccess(ply, destination, true) then return end

	local ok, problem = Inventory:Move(ply, source, sourceSlot, destination, destinationSlot, amount)

	if not ok then
		fail(ply, problem)
	end
end)

MODULE:Receive("inventory/use", function(ply, handle, slot)
	local item = ownItem(ply, handle, slot)
	if not item then return end

	local ok, problem = Inventory:Use(ply, item)

	if not ok then
		fail(ply, problem)
	end
end)

MODULE:Receive("inventory/drop", function(ply, handle, slot, amount)
	local item = ownItem(ply, handle, slot)
	if not item then return end

	local name = Items:GetName(item.def)
	local count = (amount == 0 or amount > item.amount) and item.amount or amount
	local ok, problem = Inventory:Drop(ply, item, amount)

	if not ok then
		fail(ply, problem)

		return
	end

	Commands:Reply(ply, "info", "inventory.dropped", name, count)
end)

MODULE:Receive("inventory/equip", function(ply, handle, slot)
	local item = ownItem(ply, handle, slot)
	if not item then return end

	local ok, problem = Inventory:Equip(ply, item)

	if not ok then
		fail(ply, problem)
	end
end)

MODULE:Receive("inventory/unequip", function(ply, slot)
	local equipment = Inventory:GetEquipment(ply)
	local item = equipment and equipment.items[slot]
	if not item then return end

	local ok, problem = Inventory:Unequip(ply, item)

	if not ok then
		fail(ply, problem)
	end
end)

MODULE:Receive("inventory/close-request", function(ply, handle)
	local inventory = Inventory:GetByHandle(handle)
	local viewer = inventory and inventory.viewers[ply]

	if not viewer or not viewer.anchor then return end

	Inventory:RemoveViewer(ply, inventory)
end)

MODULE:Receive("inventory/lock", function(ply, handle)
	local inventory = Inventory:GetByHandle(handle)

	if not inventory or not Inventory:CanAccess(ply, inventory) then return end

	local ok, problem, locked = Inventory:ToggleContainerLock(ply, inventory)

	if not ok then
		fail(ply, problem)

		return
	end

	Commands:Reply(ply, "info", locked and "inventory.container_locked_now" or "inventory.container_unlocked_now")
end)
