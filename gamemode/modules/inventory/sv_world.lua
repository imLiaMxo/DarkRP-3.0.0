local Inventory = DarkRP.Inventory

local Events = DarkRP.Events
local Config = DarkRP.Config
local Items = DarkRP.Items
local Util = DarkRP.Util
local ITEM_CLASS = "darkrp_item"
local DROP_DISTANCE = 60
local DROP_HEIGHT = Vector(0, 0, 10)

Inventory.worldItems = Inventory.worldItems or {}

function Inventory:WorldItemCount()
	return table.Count(self.worldItems)
end

function Inventory:WorldItemsOf(steamId)
	local count = 0

	for entity in pairs(self.worldItems) do
		if IsValid(entity) and entity.dropper == steamId then
			count = count + 1
		end
	end

	return count
end

function Inventory:SpawnWorldItem(item, position, dropper)
	local entity = ents.Create(ITEM_CLASS)

	entity:SetPos(position)
	entity:SetItem(item)
	entity:Spawn()
	entity:Activate()
	entity.dropper = IsValid(dropper) and dropper:SteamID64() or nil
	self.worldItems[entity] = true

	return entity
end

function Inventory:DropPosition(ply)
	return Util.EyeTrace(ply, DROP_DISTANCE).HitPos + DROP_HEIGHT
end

function Inventory:DropToWorld(ply, item, amount, position)
	local dropped = item

	if amount < item.amount then
		dropped = self:Split(item, amount)
	else
		self:Detach(item)
	end

	self:SaveItem(dropped)

	return self:SpawnWorldItem(dropped, position or self:DropPosition(ply), ply), dropped
end

function Inventory:Drop(ply, item, amount)
	local definition = Items:Get(item.def)

	if not definition or not item.inventory then return false, "inventory.empty_slot" end

	amount = (amount == nil or amount == 0) and item.amount or amount

	if not self.IsValidAmount(amount) or amount > item.amount then return false, "inventory.invalid_amount" end
	if not definition.droppable then return false, "inventory.not_droppable" end
	if not ply:Alive() then return false, "core.must_be_alive" end
	if self:WorldItemCount() >= Config:Get("inventory.maxWorldItems") then return false, "inventory.world_limit" end
	if self:WorldItemsOf(ply:SteamID64()) >= Config:Get("inventory.maxWorldItemsPerPlayer") then return false, "inventory.world_limit" end

	local allowed, reason = Events:Query("CanPlayerDropItem", ply, item, amount)
	if allowed == false then return false, reason or "inventory.blocked" end

	local entity, dropped = self:DropToWorld(ply, item, amount)

	if definition.onDrop then
		definition.onDrop(ply, dropped, entity)
	end

	Events:Emit("PlayerDroppedItem", ply, dropped, entity)

	return true, nil, entity
end

function Inventory:PickUp(ply, entity)
	local item = entity.item
	local inventory = self:GetPlayerInventory(ply)

	if entity.claimed or not item or not inventory then return false end

	local definition = Items:Get(item.def)
	if not definition then return false, "inventory.unknown_item", item.def end

	local allowed, problem = self:CheckRestrictions(ply, inventory, definition)
	if not allowed then return false, problem end

	local foreign = entity.dropper ~= nil and entity.dropper ~= ply:SteamID64()

	if definition.tradeable == false and foreign then return false, "inventory.not_tradeable" end

	local permitted, reason = Events:Query("CanPlayerPickUpItem", ply, item, entity)
	if permitted == false then return false, reason or "inventory.blocked" end

	entity.claimed = true

	local before = item.amount
	local remaining = self:Insert(inventory, item)

	if remaining >= before then
		entity.claimed = false

		return false, "inventory.full"
	end

	Events:Emit("PlayerPickedUpItem", ply, definition, before - remaining, entity)

	if remaining > 0 then
		entity.claimed = false
		entity:SetItem(item)

		return true, nil, before - remaining
	end

	entity.item = nil
	entity:Remove()

	return true, nil, before
end

function Inventory:SpawnItem(itemId, amount, position, options)
	local definition = Items:Get(itemId)
	local spawned = {}
	local remaining = amount or 1

	if not definition or not self.IsValidAmount(remaining) then return spawned end

	while remaining > 0 do
		local item = self:CreateItem(definition, math.min(definition.stack, remaining), options)

		remaining = remaining - item.amount
		spawned[#spawned + 1] = self:SpawnWorldItem(item, position)
	end

	return spawned
end

function Inventory:GiveOrDrop(ply, itemId, amount, options)
	local ok, problem, items = self:Give(ply, itemId, amount, options)

	if ok then return true, nil, items, false end
	if problem ~= "inventory.full" and problem ~= "inventory.too_heavy" then return false, problem end

	local dropped = self:SpawnItem(itemId, amount, ply:GetPos() + DROP_HEIGHT, {
		meta = options and options.meta,
		durability = options and options.durability,
		owner = ply:SteamID64(),
	})

	return true, nil, dropped, true
end

function Inventory:ReleaseWorldItem(entity)
	self.worldItems[entity] = nil

	local item = entity.item
	if not item or item.inventory or item.destroyed then return end

	entity.item = nil
	self:Discard(item)
end

function Inventory:SpillItems(inventory, position)
	for _, item in ipairs(self:ItemList(inventory)) do
		local definition = Items:Get(item.def)

		if definition and definition.droppable then
			self:Detach(item)
			self:SaveItem(item)
			self:SpawnWorldItem(item, position + DROP_HEIGHT)
		end
	end
end
