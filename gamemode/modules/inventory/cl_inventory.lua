local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Items = DarkRP.Items
local L = DarkRP.L

Inventory.views = Inventory.views or {}
Inventory.bags = Inventory.bags or {count = 0, names = {}}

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

function Inventory:IsOwnView(view)
	return view.mine and view.type == "player"
end

function Inventory:GetExternal()
	local found

	for _, view in pairs(self.views) do
		if not self:IsOwnView(view) and (not found or view.openedAt > found.openedAt) then
			found = view
		end
	end

	return found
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

function Inventory:UsedSlots(view, first, last)
	local used = 0

	for slot = first or 1, math.min(last or view.slots, view.slots) do
		if view.items[slot] then
			used = used + 1
		end
	end

	return used
end

function Inventory:FindFreeSlot(view, first, last)
	for slot = first or 1, math.min(last or view.slots, view.slots) do
		if not view.items[slot] then return slot end
	end
end

function Inventory:FindStackSlot(view, record)
	local definition = Items:Get(record.item)
	if not definition or definition.stack <= 1 then return nil end

	for slot = 1, view.slots do
		local occupant = view.items[slot]
		local matches = occupant and occupant.item == record.item and self:MetaEquals(occupant.meta, record.meta)

		if matches and occupant.amount < definition.stack then return slot end
	end
end

function Inventory:GetBagCount()
	local own = self:GetOwn()
	local fromView = own and math.ceil(own.slots / self:BagSlots()) or 0

	return math.max(self.bags.count, fromView, 1)
end

function Inventory:HasBagName(bag)
	local name = self.bags.names[bag]

	return name ~= nil and name ~= ""
end

function Inventory:GetBagName(bag)
	if self:HasBagName(bag) then return self.bags.names[bag] end

	return L("inventory.bag_default", bag)
end

function Inventory:CanBuyBag()
	return self:GetBagCount() < self:BagLimit()
end

function Inventory:NextBagPrice()
	return self:BagPrice(self:GetBagCount())
end

function Inventory:ContextEnabled()
	local preferences = DarkRP.Services:Get("Preferences")

	if not Config:Get("inventory.contextMenu") then return false end

	return not preferences or preferences:Get("inventory.contextMenu") ~= false
end

local function canMerge(moving, occupant)
	if not occupant or occupant.item ~= moving.item then return false end

	local definition = Items:Get(moving.item)

	return definition ~= nil and definition.stack > 1
end

function Inventory:PredictMove(source, sourceSlot, destination, destinationSlot, amount)
	local moving, occupant = source.items[sourceSlot], destination.items[destinationSlot]
	local whole = moving and (amount == nil or amount == 0 or amount >= moving.amount)

	if not whole or canMerge(moving, occupant) then return end

	source.items[sourceSlot] = occupant
	destination.items[destinationSlot] = moving
	Events:Emit("InventoryViewChanged", source, sourceSlot)
	Events:Emit("InventoryViewChanged", destination, destinationSlot)
end

function Inventory:RequestMove(sourceHandle, sourceSlot, destinationHandle, destinationSlot, amount)
	local source, destination = self.views[sourceHandle], self.views[destinationHandle]

	if not Net:SendToServer("inventory/move", sourceHandle, sourceSlot, destinationHandle, destinationSlot, amount or 0) then
		return false
	end

	if source and destination then
		self:PredictMove(source, sourceSlot, destination, destinationSlot, amount)
	end

	return true
end

function Inventory:RequestTransfer(view, slot, target)
	local record = view.items[slot]
	local destination = record and (self:FindStackSlot(target, record) or self:FindFreeSlot(target))

	if not destination then return false end

	return self:RequestMove(view.handle, slot, target.handle, destination, 0)
end

function Inventory:RequestMoveToBag(slot, bag)
	local own = self:GetOwn()
	if not own or self:BagOf(slot) == bag then return false end

	local destination = self:FindFreeSlot(own, self:BagRange(bag))
	if not destination then return false end

	return self:RequestMove(own.handle, slot, own.handle, destination, 0)
end

function Inventory:RequestUse(handle, slot)
	return Net:SendToServer("inventory/use", handle, slot)
end

function Inventory:RequestDrop(handle, slot, amount)
	return Net:SendToServer("inventory/drop", handle, slot, amount or 0)
end

function Inventory:RequestSplit(handle, slot, amount)
	return Net:SendToServer("inventory/split", handle, slot, amount)
end

function Inventory:RequestSell(handle, slot, amount)
	return Net:SendToServer("inventory/sell", handle, slot, amount or 0)
end

function Inventory:RequestDestroy(handle, slot)
	return Net:SendToServer("inventory/destroy", handle, slot)
end

function Inventory:RequestStore(class)
	return Net:SendToServer("inventory/holster", class or "")
end

function Inventory:RequestSort(mode)
	return Net:SendToServer("inventory/sort", mode)
end

function Inventory:RequestBuyBag()
	return Net:SendToServer("inventory/buy-bag")
end

function Inventory:RequestRenameBag(bag, name)
	return Net:SendToServer("inventory/rename-bag", bag, name or "")
end

function Inventory:RequestClose(handle)
	return Net:SendToServer("inventory/close-request", handle)
end

function Inventory:RequestLock(handle)
	return Net:SendToServer("inventory/lock", handle)
end

MODULE:Receive("inventory/open", function(handle, typeId, slots, maxWeight, mine, writable, locked, entries)
	local view = Inventory.views[handle]
	local known = view ~= nil

	if not known then
		view = {handle = handle, openedAt = SysTime()}
		Inventory.views[handle] = view
	end

	view.type = typeId or "container"
	view.slots = slots
	view.maxWeight = maxWeight
	view.mine = mine
	view.writable = writable
	view.locked = locked
	view.items = {}

	for _, entry in ipairs(entries) do
		view.items[entry.slot] = entry.record
	end

	Events:Emit(known and "InventoryViewRefreshed" or "InventoryViewOpened", view)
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

MODULE:Receive("inventory/bags", function(count, names)
	Inventory.bags = {count = count, names = names}
	Events:Emit("InventoryBagsChanged", count, names)
end)

MODULE:Receive("inventory/show", function()
	Events:Emit("InventoryMenuRequested")
end)
