local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Commands = DarkRP.Commands
local Currency = DarkRP.Currency
local Items = DarkRP.Items

local function fail(ply, problem, detail)
	if not problem then return end

	Commands:Reply(ply, "error", problem, detail)
end

local function resend(inventory, slot)
	if inventory and Inventory:IsValidSlot(inventory, slot) then
		Inventory:SyncSlot(inventory, slot)
	end
end

local function ownItem(ply, handle, slot)
	local inventory = Inventory:GetByHandle(handle)

	if not inventory or not Inventory:IsOwn(ply, inventory) or not Inventory:CanAccess(ply, inventory, true) then return nil end

	resend(inventory, slot)

	return inventory.items[slot], inventory
end

local function countOf(item, amount)
	return (amount == 0 or amount > item.amount) and item.amount or amount
end

MODULE:Receive("inventory/move", function(ply, sourceHandle, sourceSlot, destinationHandle, destinationSlot, amount)
	local source, destination = Inventory:GetByHandle(sourceHandle), Inventory:GetByHandle(destinationHandle)

	if not source or not destination then return end
	if not Inventory:CanAccess(ply, source, true) or not Inventory:CanAccess(ply, destination, true) then return end

	local ok, problem = Inventory:Move(ply, source, sourceSlot, destination, destinationSlot, amount)

	if ok then return end

	resend(source, sourceSlot)
	resend(destination, destinationSlot)
	fail(ply, problem)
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
	local count = countOf(item, amount)
	local ok, problem = Inventory:Drop(ply, item, amount)

	if not ok then
		fail(ply, problem)

		return
	end

	Commands:Reply(ply, "info", "inventory.dropped", name, count)
end)

MODULE:Receive("inventory/split", function(ply, handle, slot, amount)
	local item = ownItem(ply, handle, slot)
	if not item then return end

	local ok, problem = Inventory:SplitStack(ply, item, amount)

	if not ok then
		fail(ply, problem)
	end
end)

MODULE:Receive("inventory/sell", function(ply, handle, slot, amount)
	local item = ownItem(ply, handle, slot)
	if not item then return end

	local name = Items:GetName(item.def)
	local count = countOf(item, amount)
	local ok, problem, payout = Inventory:Sell(ply, item, amount)

	if not ok then
		fail(ply, problem)

		return
	end

	Commands:Reply(ply, "success", "inventory.sold", name, count, Currency:FormatMajor(payout))
end)

MODULE:Receive("inventory/destroy", function(ply, handle, slot)
	local item = ownItem(ply, handle, slot)
	if not item then return end

	local name, count = Items:GetName(item.def), item.amount
	local ok, problem = Inventory:Trash(ply, item)

	if not ok then
		fail(ply, problem)

		return
	end

	Commands:Reply(ply, "info", "inventory.destroyed", name, count)
end)

function Inventory:StoreByClass(ply, class)
	local weapon = class ~= "" and ply:GetWeapon(class) or ply:GetActiveWeapon()
	local ok, problem, item = self:Store(ply, weapon)

	if not ok then
		fail(ply, problem)

		return false
	end

	Commands:Reply(ply, "info", "inventory.stored", Items:GetName(item.def))

	return true
end

MODULE:Receive("inventory/holster", function(ply, class)
	Inventory:StoreByClass(ply, class)
end)

MODULE:Receive("inventory/sort", function(ply, mode)
	local inventory = Inventory:GetPlayerInventory(ply)
	if not inventory or not Inventory:CanAccess(ply, inventory, true) then return end

	local ok, problem = Inventory:Sort(inventory, mode)

	if not ok then
		fail(ply, problem)
	end
end)

MODULE:Receive("inventory/buy-bag", function(ply)
	local ok, problem, bag, price = Inventory:BuyBag(ply)

	if not ok then
		fail(ply, problem)

		return
	end

	Commands:Reply(ply, "success", "inventory.bag_bought", bag, Currency:FormatMajor(price))
end)

MODULE:Receive("inventory/rename-bag", function(ply, bag, name)
	local ok, problem = Inventory:RenameBag(ply, bag, name)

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
