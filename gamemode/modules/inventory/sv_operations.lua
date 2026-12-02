local Inventory = DarkRP.Inventory

local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Items = DarkRP.Items
local Util = DarkRP.Util

Inventory.useCooldowns = Inventory.useCooldowns or Util.Cooldown(0)

local function isWholeAmount(amount)
	return isnumber(amount) and amount % 1 == 0
end

function Inventory:IsItemBroken(item)
	return self:IsBroken(item.durability, item.def)
end

function Inventory:CheckOwnership(ply, item, definition, destination)
	if definition.tradeable or not IsValid(ply) or self:IsOwn(ply, destination) then return true end

	return false, "inventory.not_tradeable"
end

function Inventory:CanReceive(ply, destination, item, amount, freedWeight)
	if item.inventory == destination then return true end

	local definition = Items:Get(item.def)
	local allowed, problem = self:CheckOwnership(ply, item, definition, destination)

	if not allowed then return false, problem end

	allowed, problem = self:CheckRestrictions(self:HolderOf(destination), destination, definition)
	if not allowed then return false, problem end

	local room = self:UnitsByWeight(destination.maxWeight, destination.weight - (freedWeight or 0), definition.weight)
	local limit = definition.restrictions and definition.restrictions.maxPerInventory

	if room < amount then return false, "inventory.too_heavy" end
	if limit and self:CountIn(destination, definition.id) + amount > limit then return false, "inventory.limit" end

	return true
end

function Inventory:MoveToEmpty(ply, item, destination, slot, amount)
	local allowed, problem = self:CanReceive(ply, destination, item, amount)
	if not allowed then return false, problem end

	local moving = item

	if amount < item.amount then
		moving = self:Split(item, amount)
	else
		self:Detach(item)
	end

	self:Place(destination, slot, moving)

	return true, nil, moving
end

function Inventory:MoveMerge(ply, item, occupant, amount)
	local definition = Items:Get(item.def)
	local destination = occupant.inventory
	local moved = math.min(amount, definition.stack - occupant.amount)

	if moved <= 0 then return false, "inventory.stack_full" end

	local allowed, problem = self:CanReceive(ply, destination, item, moved)
	if not allowed then return false, problem end

	self:SetAmount(occupant, occupant.amount + moved)
	self:SetAmount(item, item.amount - moved)

	return true, nil, occupant
end

function Inventory:MoveSwap(ply, item, occupant)
	local source, sourceSlot = item.inventory, item.slot
	local destination, destinationSlot = occupant.inventory, occupant.slot
	local allowed, problem = self:CanReceive(ply, destination, item, item.amount, self:WeightOf(occupant))

	if not allowed then return false, problem end

	allowed, problem = self:CanReceive(ply, source, occupant, occupant.amount, self:WeightOf(item))
	if not allowed then return false, problem end

	self:Detach(item)
	self:Detach(occupant)
	self:Place(destination, destinationSlot, item)
	self:Place(source, sourceSlot, occupant)

	return true, nil, item
end

function Inventory:Move(ply, source, sourceSlot, destination, destinationSlot, amount)
	local item = source.items[sourceSlot]

	if not item then return false, "inventory.empty_slot" end
	if not self:IsValidSlot(destination, destinationSlot) then return false, "inventory.invalid_slot" end
	if source == destination and sourceSlot == destinationSlot then return false, "inventory.invalid_slot" end

	if amount == nil or amount == 0 then
		amount = item.amount
	end

	if not isWholeAmount(amount) or amount < 1 or amount > item.amount then return false, "inventory.invalid_amount" end

	local allowed, reason = Events:Query("CanPlayerMoveItem", ply, item, source, destination, destinationSlot)
	if allowed == false then return false, reason or "inventory.blocked" end

	local occupant = destination.items[destinationSlot]
	local ok, problem, moved

	if not occupant then
		ok, problem, moved = self:MoveToEmpty(ply, item, destination, destinationSlot, amount)
	elseif self:CanStack(occupant, item) then
		ok, problem, moved = self:MoveMerge(ply, item, occupant, amount)
	elseif amount == item.amount then
		ok, problem, moved = self:MoveSwap(ply, item, occupant)
	else
		return false, "inventory.slot_occupied"
	end

	if not ok then return false, problem end

	Events:Emit("ItemMoved", ply, moved, source, destination)

	return true
end

function Inventory:FreeSlotIn(inventory, first, last)
	for slot = first, math.min(last, inventory.slots) do
		if not inventory.items[slot] then return slot end
	end
end

function Inventory:SplitStack(ply, item, amount)
	local inventory = item.inventory

	if not inventory then return false, "inventory.empty_slot" end
	if not isWholeAmount(amount) or amount < 1 or amount >= item.amount then return false, "inventory.invalid_amount" end

	local first, last = 1, inventory.slots

	if self.types[inventory.type].bags then
		first, last = self:BagRange(self:BagOf(item.slot))
	end

	local slot = self:FreeSlotIn(inventory, first, last) or self:FreeSlot(inventory)
	if not slot then return false, "inventory.split_no_room" end

	return self:Move(ply, inventory, item.slot, inventory, slot, amount)
end

function Inventory:CanUse(ply, item, definition)
	if not ply:Alive() then return false, "core.must_be_alive" end
	if self:IsItemBroken(item) then return false, "inventory.item_broken" end
	if not definition.onUse and not definition.weapon then return false, "inventory.not_usable" end
	if definition.canUse and definition.canUse(ply, item) == false then return false, "inventory.blocked" end

	local allowed, problem = self:CheckRestrictions(ply, item.inventory, definition)
	if not allowed then return false, problem end

	local permitted, reason = Events:Query("CanPlayerUseItem", ply, item, definition)
	if permitted == false then return false, reason or "inventory.blocked" end

	return true
end

function Inventory:Use(ply, item)
	local definition = Items:Get(item.def)

	if not definition or not item.inventory or not self:IsOwn(ply, item.inventory) then return false, "inventory.empty_slot" end

	local allowed, problem = self:CanUse(ply, item, definition)
	if not allowed then return false, problem end

	if not definition.onUse then return self:Equip(ply, item) end

	local cooldown = Config:Get("inventory.useCooldown")

	if cooldown > 0 and not self.useCooldowns:Try(ply, cooldown) then return false, "inventory.blocked" end

	local consumed = definition.onUse(ply, item)
	if consumed == false then return false end

	Events:Emit("PlayerUsedItem", ply, item, definition)

	if isnumber(consumed) and consumed > 0 and not item.destroyed then
		self:SetAmount(item, item.amount - math.floor(consumed))
	end

	return true
end

function Inventory:Sell(ply, item, amount)
	local definition = Items:Get(item.def)

	if not definition or not item.inventory then return false, "inventory.empty_slot" end

	amount = (amount == nil or amount == 0) and item.amount or amount

	if not self.IsValidAmount(amount) or amount > item.amount then return false, "inventory.invalid_amount" end
	if not Items:CanSell(definition) or self:IsItemBroken(item) then return false, "inventory.not_sellable" end

	local payout = Items:SellPrice(definition, amount)
	local allowed, reason = Events:Query("CanPlayerSellItem", ply, item, amount, payout)

	if allowed == false then return false, reason or "inventory.blocked" end

	local paid, problem = Economy:AddMoney(ply, payout, {reason = "item_sale", source = "inventory", actor = ply})
	if not paid then return false, problem end

	Events:Emit("Audit", "inventory", "item_sold", {
		actor = ply,
		data = {item = definition.id, amount = amount, payout = payout, serial = item.serial},
	})

	self:SetAmount(item, item.amount - amount)
	Events:Emit("PlayerSoldItem", ply, definition, amount, payout)

	return true, nil, payout
end

function Inventory:Trash(ply, item)
	if not item.inventory then return false, "inventory.empty_slot" end

	local allowed, reason = Events:Query("CanPlayerDestroyItem", ply, item)
	if allowed == false then return false, reason or "inventory.blocked" end

	Events:Emit("Audit", "inventory", "item_destroyed", {
		actor = ply,
		data = {item = item.def, amount = item.amount, serial = item.serial},
	})

	Events:Emit("PlayerDestroyedItem", ply, item)
	self:Destroy(item)

	return true
end

function Inventory:Damage(item, amount)
	if not item.durability or item.durability <= 0 or amount <= 0 then return end

	local previous = item.durability
	local inventory = item.inventory

	item.durability = math.max(previous - amount, 0)

	if inventory then
		self:SaveItem(item)
	end

	if inventory and math.floor(previous) ~= math.floor(item.durability) then
		self:SyncSlot(inventory, item.slot)
	end

	if item.durability > 0 then return end

	self:Break(item)
end

function Inventory:Repair(item, amount)
	local definition = Items:Get(item.def)
	if not definition or not definition.maxDurability then return false end

	item.durability = math.min((item.durability or 0) + (amount or definition.maxDurability), definition.maxDurability)
	self:Touch(item)

	return true
end

function Inventory:Break(item)
	local wielder = self:WielderOf(item)
	local holder = wielder or (item.inventory and self:HolderOf(item.inventory))

	Events:Emit("ItemBroke", item, holder)

	if holder then
		DarkRP.Commands:Reply(holder, "warning", "inventory.item_broke", Items:GetName(item.def))
	end

	if wielder then
		self:PutAway(wielder, item)
	end

	if Config:Get("inventory.breakRemoves") and not item.destroyed then
		self:Destroy(item)
	end
end
