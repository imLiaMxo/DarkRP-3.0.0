local Inventory = DarkRP.Inventory

local Database = DarkRP.Database
local Events = DarkRP.Events
local Items = DarkRP.Items
local ITEMS_TABLE = Inventory.ITEMS_TABLE
local SERIAL_BASE = 36
local SERIAL_DIGITS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local SERIAL_LENGTH = 10
local SERIAL_GROUP = 5
local HELD_SLOT = 0
local EMPTY = {}

Inventory.instances = Inventory.instances or {}
Inventory.serials = Inventory.serials or {}
Inventory.HELD_SLOT = HELD_SLOT

function Inventory:SerialFor(id)
	local remaining = id
	local digits = {}

	repeat
		local digit = remaining % SERIAL_BASE

		table.insert(digits, 1, string.sub(SERIAL_DIGITS, digit + 1, digit + 1))
		remaining = (remaining - digit) / SERIAL_BASE
	until remaining == 0

	local padded = string.rep("0", math.max(SERIAL_LENGTH - #digits, 0)) .. table.concat(digits)

	return string.sub(padded, 1, SERIAL_GROUP) .. "-" .. string.sub(padded, SERIAL_GROUP + 1)
end

function Inventory:Track(item)
	self.instances[item.id] = item

	if item.serial then
		self.serials[item.serial] = item
	end
end

function Inventory:Untrack(item)
	if self.instances[item.id] == item then
		self.instances[item.id] = nil
	end

	if item.serial and self.serials[item.serial] == item then
		self.serials[item.serial] = nil
	end
end

function Inventory:GetItem(id)
	return self.instances[id]
end

function Inventory:FindBySerial(serial)
	return self.serials[serial]
end

function Inventory:CreateItem(definition, amount, options)
	options = options or EMPTY

	local id = Database:NextId()

	local item = {
		id = id,
		def = definition.id,
		amount = amount,
		durability = options.durability or definition.maxDurability,
		meta = table.Copy(options.meta or definition.defaultMeta or {}),
		serial = definition.serialized and self:SerialFor(id) or nil,
		owner = options.owner,
		createdAt = os.time(),
	}

	self:Track(item)

	return item
end

function Inventory:CloneItem(item, amount)
	local definition = Items:Get(item.def)

	return self:CreateItem(definition, amount, {
		durability = item.durability,
		meta = item.meta,
		owner = item.owner,
	})
end

function Inventory:HomeOf(item)
	if item.inventory then return item.inventory end

	local wielder = self:WielderOf(item)

	return wielder and self:GetPlayerInventory(wielder) or nil
end

function Inventory:WriteItem(item, inventory, slot)
	Database:QueueUpsert(ITEMS_TABLE, {
		id = item.id,
		inventory_id = inventory.id,
		slot = slot,
		item_def = item.def,
		amount = item.amount,
		durability = item.durability,
		serial_no = item.serial,
		first_owner = item.owner,
		meta = item.meta,
		created_at = item.createdAt,
	})
end

function Inventory:SaveItem(item)
	local home = self:HomeOf(item)

	if not home or not home.persistent then
		Database:QueueDelete(ITEMS_TABLE, {id = item.id})

		return
	end

	self:WriteItem(item, home, item.slot or HELD_SLOT)
end

function Inventory:Park(inventory, item)
	if not inventory.persistent then return false end

	self:WriteItem(item, inventory, HELD_SLOT)
	self:Untrack(item)
	item.unloaded = true

	return true
end

function Inventory:Discard(item)
	Database:QueueDelete(ITEMS_TABLE, {id = item.id})
	self:Untrack(item)
	item.destroyed = true
	Events:Emit("ItemDestroyed", item)
end

function Inventory:WeightOf(item)
	local definition = Items:Get(item.def)

	return definition and definition.weight * item.amount or 0
end
