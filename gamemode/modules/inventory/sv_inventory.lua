local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Database = DarkRP.Database
local Events = DarkRP.Events
local Items = DarkRP.Items
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local INVENTORIES_TABLE = Inventory.INVENTORIES_TABLE
local ITEMS_TABLE = Inventory.ITEMS_TABLE
local EMPTY = {}

Inventory.inventories = Inventory.inventories or {}
Inventory.owners = Inventory.owners or {}
Inventory.handles = Inventory.handles or {}
Inventory.lastHandle = Inventory.lastHandle or 0

local function ownerKey(ownerType, ownerId)
	return ownerType .. ":" .. ownerId
end

local function isPlayer(value)
	return isentity(value) and IsValid(value) and value:IsPlayer()
end

local function isValidAmount(amount)
	return isnumber(amount) and amount % 1 == 0 and amount >= 1 and amount <= Inventory.MAX_AMOUNT
end

Inventory.IsValidAmount = isValidAmount

function Inventory:AllocateHandle()
	for _ = 1, self.MAX_HANDLE do
		self.lastHandle = self.lastHandle % self.MAX_HANDLE + 1

		if not self.handles[self.lastHandle] then return self.lastHandle end
	end

	error("no inventory handles are available", 2)
end

function Inventory:Create(typeId, ownerType, ownerId, options)
	options = options or EMPTY

	local definition = self.types[typeId]

	if not definition then
		error(string.format("inventory type '%s' is not registered", tostring(typeId)), 2)
	end

	local persistent = definition.persistent

	if options.persistent ~= nil then
		persistent = options.persistent
	end

	local inventory = {
		id = options.id or Database:NextId(),
		type = typeId,
		ownerType = ownerType,
		ownerId = ownerId,
		slots = options.slots or self:TypeSlots(typeId),
		maxWeight = options.maxWeight or self:TypeWeight(typeId),
		items = {},
		weight = 0,
		viewers = {},
		persistent = persistent,
		entity = options.entity,
		handle = self:AllocateHandle(),
		createdAt = os.time(),
	}

	local key = ownerKey(ownerType, ownerId)

	self.inventories[inventory.id] = inventory
	self.handles[inventory.handle] = inventory
	self.owners[key] = self.owners[key] or {}
	self.owners[key][inventory.id] = inventory

	if persistent and not options.loaded then
		self:SaveInventory(inventory)
	end

	return inventory
end

function Inventory:SaveInventory(inventory)
	Database:QueueUpsert(INVENTORIES_TABLE, {
		id = inventory.id,
		owner_type = inventory.ownerType,
		owner_id = inventory.ownerId,
		type = inventory.type,
		created_at = inventory.createdAt,
	})
end

function Inventory:Forget(inventory)
	local owned = self.owners[ownerKey(inventory.ownerType, inventory.ownerId)]

	self:CloseViewers(inventory)
	self.inventories[inventory.id] = nil
	self.handles[inventory.handle] = nil

	if owned then
		owned[inventory.id] = nil
	end
end

function Inventory:Unload(inventory)
	for _, item in pairs(inventory.items) do
		self:Untrack(item)
		item.inventory = nil
		item.slot = nil
		item.unloaded = true
	end

	inventory.items = {}
	inventory.unloaded = true
	self:Forget(inventory)
end

function Inventory:Delete(inventory)
	for _, item in ipairs(self:ItemList(inventory)) do
		self:Destroy(item)
	end

	if inventory.persistent then
		Database:QueueDelete(INVENTORIES_TABLE, {id = inventory.id})
	end

	inventory.unloaded = true
	self:Forget(inventory)
end

function Inventory:Rehome(inventory, ownerType, ownerId, persistent)
	local previous = self.owners[ownerKey(inventory.ownerType, inventory.ownerId)]
	local key = ownerKey(ownerType, ownerId)

	if previous then
		previous[inventory.id] = nil
	end

	inventory.ownerType = ownerType
	inventory.ownerId = ownerId
	inventory.persistent = persistent
	self.owners[key] = self.owners[key] or {}
	self.owners[key][inventory.id] = inventory

	if persistent then
		self:SaveInventory(inventory)
	end

	for _, item in pairs(inventory.items) do
		self:SaveItem(item)
	end
end

function Inventory:Get(id)
	return self.inventories[id]
end

function Inventory:GetByHandle(handle)
	return self.handles[handle]
end

function Inventory:IsLoaded(inventory)
	return self.inventories[inventory.id] == inventory
end

function Inventory:GetOwnedList(ownerType, ownerId)
	local list = {}

	for _, inventory in pairs(self.owners[ownerKey(ownerType, ownerId)] or EMPTY) do
		list[#list + 1] = inventory
	end

	table.sort(list, function(left, right) return left.id < right.id end)

	return list
end

function Inventory:GetOwned(ownerType, ownerId, typeId)
	for _, inventory in ipairs(self:GetOwnedList(ownerType, ownerId)) do
		if inventory.type == typeId then return inventory end
	end
end

function Inventory:IsOwnerLoaded(ownerType, ownerId)
	return self.owners[ownerKey(ownerType, ownerId)] ~= nil
end

function Inventory:GetPlayerInventory(ply)
	return self:GetOwned("player", ply:SteamID64(), "player")
end

function Inventory:GetEquipment(ply)
	return self:GetOwned("player", ply:SteamID64(), "equipment")
end

function Inventory:HolderOf(inventory)
	if inventory.ownerType ~= "player" then return nil end

	local ply = PlayerData:GetOnline(inventory.ownerId)
	if not ply or not PlayerData:IsLoaded(ply) then return nil end

	return ply
end

function Inventory:IsOwn(ply, inventory)
	return inventory.ownerType == "player" and inventory.ownerId == ply:SteamID64()
end

function Inventory:Resolve(target)
	if isPlayer(target) then return self:GetPlayerInventory(target) end
	if istable(target) and target.items and self:IsLoaded(target) then return target end

	return nil
end

function Inventory:IsValidSlot(inventory, slot)
	return isnumber(slot) and slot % 1 == 0 and slot >= 1 and slot <= inventory.slots
end

function Inventory:FreeSlot(inventory)
	for slot = 1, inventory.slots do
		if not inventory.items[slot] then return slot end
	end
end

function Inventory:ItemList(inventory)
	local list = {}

	for slot = 1, inventory.slots do
		if inventory.items[slot] then
			list[#list + 1] = inventory.items[slot]
		end
	end

	return list
end

function Inventory:UpdateWeight(inventory)
	local weight = 0

	for _, item in pairs(inventory.items) do
		weight = weight + self:WeightOf(item)
	end

	inventory.weight = weight
end

function Inventory:CanStack(occupant, item)
	if occupant.def ~= item.def then return false end

	local definition = Items:Get(item.def)

	return definition ~= nil and definition.stack > 1 and self:MetaEquals(occupant.meta, item.meta)
end

function Inventory:Place(inventory, slot, item, options)
	options = options or EMPTY

	if inventory.items[slot] or item.inventory or item.destroyed or item.unloaded then
		error("only a live, detached item can be placed into an empty slot", 2)
	end

	inventory.items[slot] = item
	item.inventory = inventory
	item.slot = slot
	self:UpdateWeight(inventory)

	if options.silent then return end

	self:SaveItem(item)
	self:SyncSlot(inventory, slot)
	Events:Emit("ItemAdded", inventory, item)
	self:AfterPlaced(inventory, item)
end

function Inventory:Detach(item)
	local inventory, slot = item.inventory, item.slot
	if not inventory then return false end

	inventory.items[slot] = nil
	item.inventory = nil
	item.slot = nil
	self:UpdateWeight(inventory)
	self:SyncSlot(inventory, slot)
	Events:Emit("ItemRemoved", inventory, item, slot)
	self:AfterDetached(inventory, item)

	return true
end

function Inventory:Destroy(item)
	self:Detach(item)
	self:Discard(item)
end

function Inventory:SetAmount(item, amount)
	if amount <= 0 then
		self:Destroy(item)

		return
	end

	item.amount = amount

	local inventory = item.inventory
	if not inventory then return end

	self:UpdateWeight(inventory)
	self:SaveItem(item)
	self:SyncSlot(inventory, item.slot)
	Events:Emit("ItemChanged", inventory, item)
end

function Inventory:Touch(item)
	local inventory = item.inventory
	if not inventory then return end

	self:SaveItem(item)
	self:SyncSlot(inventory, item.slot)
	Events:Emit("ItemChanged", inventory, item)
end

function Inventory:SetMeta(item, key, value)
	item.meta[key] = value
	self:Touch(item)
end

function Inventory:Split(item, amount)
	local clone = self:CloneItem(item, amount)

	self:SetAmount(item, item.amount - amount)

	return clone
end

function Inventory:CountIn(inventory, itemId)
	if not inventory then return 0 end

	local total = 0

	for _, item in pairs(inventory.items) do
		if item.def == itemId then
			total = total + item.amount
		end
	end

	return total
end

function Inventory:Holdings(target)
	local holdings = {}

	if not isPlayer(target) then
		holdings[1] = self:Resolve(target)

		return holdings
	end

	holdings[#holdings + 1] = self:GetPlayerInventory(target)
	holdings[#holdings + 1] = self:GetEquipment(target)

	return holdings
end

function Inventory:Count(target, itemId)
	local total = 0

	for _, inventory in ipairs(self:Holdings(target)) do
		total = total + self:CountIn(inventory, itemId)
	end

	return total
end

function Inventory:Has(target, itemId, amount)
	return self:Count(target, itemId) >= (amount or 1)
end

function Inventory:CanFit(target, itemId, amount)
	local inventory = self:Resolve(target)
	local definition = Items:Get(itemId)

	if not inventory or not definition or not isValidAmount(amount or 1) then return false end

	return self:Model(inventory):Add(definition, amount or 1, definition.defaultMeta)
end

function Inventory:Fill(inventory, definition, amount, options)
	local remaining = amount
	local touched = {}

	for slot = 1, inventory.slots do
		local occupant = inventory.items[slot]
		local stackable = occupant and occupant.def == definition.id and definition.stack > 1
		local room = stackable and definition.stack - occupant.amount or 0

		if room > 0 and remaining > 0 and self:MetaEquals(occupant.meta, options.meta or definition.defaultMeta) then
			local moved = math.min(room, remaining)

			self:SetAmount(occupant, occupant.amount + moved)
			remaining = remaining - moved
			touched[#touched + 1] = occupant
		end
	end

	for slot = 1, inventory.slots do
		if remaining == 0 then break end

		if not inventory.items[slot] then
			local item = self:CreateItem(definition, math.min(definition.stack, remaining), options)

			self:Place(inventory, slot, item)
			remaining = remaining - item.amount
			touched[#touched + 1] = item
		end
	end

	return touched
end

function Inventory:Give(target, itemId, amount, options)
	options = options or EMPTY
	amount = amount or 1

	local inventory = self:Resolve(target)
	local definition = Items:Get(itemId)

	if not inventory then return false, "inventory.not_found" end
	if not definition then return false, "inventory.unknown_item", itemId end
	if not isValidAmount(amount) then return false, "inventory.invalid_amount" end

	local holder = self:HolderOf(inventory)

	if not options.force then
		local allowed, reason = self:CheckRestrictions(holder, inventory, definition)
		if not allowed then return false, reason end
	end

	local model = self:Model(inventory)

	if not model:Add(definition, amount, options.meta or definition.defaultMeta) then return false, model.problem end

	local items = self:Fill(inventory, definition, amount, {
		meta = options.meta,
		durability = options.durability,
		owner = options.owner or (holder and holder:SteamID64()) or nil,
	})

	Events:Emit("ItemsGiven", inventory, definition, amount, options)

	return true, nil, items
end

function Inventory:TakeFrom(inventory, itemId, remaining)
	for slot = inventory.slots, 1, -1 do
		local item = inventory.items[slot]

		if item and item.def == itemId and remaining > 0 then
			local taken = math.min(item.amount, remaining)

			remaining = remaining - taken
			self:SetAmount(item, item.amount - taken)
		end
	end

	return remaining
end

function Inventory:Take(target, itemId, amount, options)
	amount = amount or 1

	local holdings = self:Holdings(target)

	if #holdings == 0 then return false, "inventory.not_found" end
	if not isValidAmount(amount) then return false, "inventory.invalid_amount" end
	if self:Count(target, itemId) < amount then return false, "inventory.not_enough" end

	local remaining = amount

	for _, inventory in ipairs(holdings) do
		remaining = self:TakeFrom(inventory, itemId, remaining)
	end

	Events:Emit("ItemsTaken", target, itemId, amount, options or EMPTY)

	return true
end

function Inventory:Room(inventory, definition)
	local byWeight = self:UnitsByWeight(inventory.maxWeight, inventory.weight, definition.weight)
	local limit = definition.restrictions and definition.restrictions.maxPerInventory
	if not limit then return byWeight end

	return math.min(byWeight, math.max(limit - self:CountIn(inventory, definition.id), 0))
end

function Inventory:MergeInto(inventory, item, definition)
	if definition.stack <= 1 then return end

	for slot = 1, inventory.slots do
		local occupant = inventory.items[slot]
		local moved = 0

		if occupant and self:CanStack(occupant, item) then
			moved = math.min(definition.stack - occupant.amount, item.amount, self:Room(inventory, definition))
		end

		if moved > 0 then
			item.amount = item.amount - moved
			self:SetAmount(occupant, occupant.amount + moved)
		end

		if item.amount == 0 then return end
	end
end

function Inventory:Insert(target, item)
	local inventory = self:Resolve(target)
	local definition = Items:Get(item.def)

	if not inventory or not definition or item.inventory or item.destroyed or item.unloaded then return item.amount end

	self:MergeInto(inventory, item, definition)

	if item.amount == 0 then
		self:Discard(item)

		return 0
	end

	local slot = self:FreeSlot(inventory)
	if not slot or self:Room(inventory, definition) < item.amount then return item.amount end

	self:Place(inventory, slot, item)

	return 0
end

function Inventory:LoadItems(pending, ids, callback)
	Database:Select(ITEMS_TABLE, {where = {inventory_id = ids}, order = "slot ASC"}, function(rows)
		for _, row in ipairs(rows) do
			self:Restore(pending[row.inventory_id], row)
		end

		for _, inventory in pairs(pending) do
			self:UpdateWeight(inventory)
		end

		callback(true)
	end, function()
		for _, inventory in pairs(pending) do
			self:Unload(inventory)
		end

		callback(false)
	end)
end

function Inventory:LoadOwner(ownerType, ownerId, callback)
	Database:Select(INVENTORIES_TABLE, {where = {owner_type = ownerType, owner_id = ownerId}}, function(rows)
		local key = ownerKey(ownerType, ownerId)
		local pending, ids = {}, {}

		self.owners[key] = self.owners[key] or {}

		for _, row in ipairs(rows) do
			if not self.inventories[row.id] and self.types[row.type] then
				pending[row.id] = self:Create(row.type, ownerType, ownerId, {id = row.id, loaded = true})
				ids[#ids + 1] = row.id
			end
		end

		if #ids == 0 then
			callback(self:GetOwnedList(ownerType, ownerId))

			return
		end

		self:LoadItems(pending, ids, function(ok)
			callback(ok and self:GetOwnedList(ownerType, ownerId) or nil)
		end)
	end, function() callback(nil) end)
end

function Inventory:UnloadOwner(ownerType, ownerId)
	local key = ownerKey(ownerType, ownerId)

	for _, inventory in ipairs(self:GetOwnedList(ownerType, ownerId)) do
		self:Unload(inventory)
	end

	self.owners[key] = nil
end

local function quarantine(row, reason)
	Database:QueueUpdate(ITEMS_TABLE, {inventory_id = Inventory.QUARANTINE_ID}, {id = row.id})
	MODULE:Warn("quarantined item %s (%s): %s", Util.FormatId(row.id), tostring(row.item_def), reason)

	Events:Emit("Audit", "inventory", "item_quarantined", {
		target = row.first_owner,
		data = {item = Util.FormatId(row.id), def = row.item_def, serial = row.serial_no, reason = reason},
	})
end

function Inventory:RestoreSlot(inventory, row)
	local wanted = row.slot

	if self:IsValidSlot(inventory, wanted) and not inventory.items[wanted] then return wanted end

	local free = self:FreeSlot(inventory)
	if free then return free end

	if not inventory.items[wanted] and wanted >= 1 and wanted <= self.MAX_SLOTS then
		inventory.slots = wanted

		return wanted
	end
end

function Inventory:Restore(inventory, row)
	local definition = Items:Get(row.item_def)
	if not inventory or not definition then return end

	if self.instances[row.id] then
		quarantine(row, "already loaded elsewhere")

		return
	end

	if row.serial_no and self.serials[row.serial_no] then
		quarantine(row, "duplicate serial number")

		return
	end

	local slot = self:RestoreSlot(inventory, row)

	if not slot then
		MODULE:Warn("no room to restore item %s into inventory %s", Util.FormatId(row.id), Util.FormatId(inventory.id))

		return
	end

	local item = {
		id = row.id,
		def = row.item_def,
		amount = math.Clamp(row.amount or 1, 1, self.MAX_AMOUNT),
		durability = row.durability,
		meta = row.meta or {},
		serial = row.serial_no,
		owner = row.first_owner,
		createdAt = row.created_at,
	}

	self:Track(item)
	self:Place(inventory, slot, item, {silent = true})

	if slot ~= row.slot then
		self:SaveItem(item)
	end
end
