local Inventory = DarkRP.Inventory

local Database = DarkRP.Database
local INVENTORIES_TABLE = Inventory.INVENTORIES_TABLE
local ITEMS_TABLE = Inventory.ITEMS_TABLE
local HELD_TYPE = "hands"

local function describeLoaded(inventory)
	local items = {}

	for _, item in ipairs(Inventory:ItemList(inventory)) do
		items[#items + 1] = {
			slot = item.slot,
			item = item.def,
			amount = item.amount,
			durability = item.durability,
			serial = item.serial,
		}
	end

	return {id = inventory.id, type = inventory.type, slots = inventory.slots, items = items}
end

local function describeHeld(ply)
	local held = ply and Inventory:HeldItems(ply) or {}
	local items = {}

	if #held == 0 then return nil end

	for index, item in ipairs(held) do
		items[index] = {slot = index, item = item.def, amount = item.amount, durability = item.durability, serial = item.serial}
	end

	return {id = 0, type = HELD_TYPE, slots = #items, items = items}
end

local function describeStored(rows, itemRows)
	local byId, list = {}, {}

	for _, row in ipairs(rows) do
		local entry = {id = row.id, type = row.type, slots = Inventory:TypeSlots(row.type), items = {}}

		byId[row.id] = entry
		list[#list + 1] = entry
	end

	for _, row in ipairs(itemRows) do
		local entry = byId[row.inventory_id]

		entry.items[#entry.items + 1] = {
			slot = row.slot,
			item = row.item_def,
			amount = row.amount,
			durability = row.durability,
			serial = row.serial_no,
		}
	end

	return list
end

function Inventory:InspectStored(steamId, callback)
	local empty = {inventories = {}}

	Database:Flush(function()
		Database:Select(INVENTORIES_TABLE, {where = {owner_type = "player", owner_id = steamId}}, function(rows)
			local ids = {}

			for i, row in ipairs(rows) do
				ids[i] = row.id
			end

			Database:Select(ITEMS_TABLE, {where = {inventory_id = ids}, order = "slot ASC"}, function(itemRows)
				callback({inventories = describeStored(rows, itemRows)})
			end, function() callback(empty) end)
		end, function() callback(empty) end)
	end)
end

function Inventory:Inspect(steamId, callback)
	if not self:IsOwnerLoaded("player", steamId) then
		self:InspectStored(steamId, callback)

		return
	end

	local inventories = {}

	for _, inventory in ipairs(self:GetOwnedList("player", steamId)) do
		inventories[#inventories + 1] = describeLoaded(inventory)
	end

	inventories[#inventories + 1] = describeHeld(DarkRP.PlayerData:GetOnline(steamId))
	callback({inventories = inventories})
end
