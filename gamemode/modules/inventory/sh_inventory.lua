local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = MODULE:Service("Inventory")

local Net = DarkRP.Net
local Config = DarkRP.Config
local Items = DarkRP.Items
local DEFAULT_SLOTS = 20
local WEIGHT_EPSILON = 0.0001
local MAX_BAGS = 8
local BAG_COLUMNS = 12
local BAG_NAME_LENGTH = 24
local ISSUED_FLAG = "DarkRPIssued"

Inventory.types = Inventory.types or {}
Inventory.WEIGHT_EPSILON = WEIGHT_EPSILON
Inventory.MAX_BAGS = MAX_BAGS
Inventory.BAG_COLUMNS = BAG_COLUMNS
Inventory.BAG_NAME_LENGTH = BAG_NAME_LENGTH
Inventory.SORT_MODES = {"rarity", "value", "name", "type"}
Inventory.ISSUED_FLAG = ISSUED_FLAG

MODULE:Permission("inventory.manage", {
	description = "Give and take items, clear inventories and open locked containers.",
	default = "superadmin",
})

MODULE:Permission("inventory.inspect", {
	description = "View the items other players are holding.",
	default = "admin",
})

function Inventory:RegisterType(id, definition)
	definition.id = id
	definition.persistent = definition.persistent ~= false
	self.types[id] = definition
	Net:Intern(id)
end

function Inventory:GetType(id)
	return self.types[id]
end

function Inventory:BagSlots()
	return Config:Get("inventory.bagSlots")
end

function Inventory:BagLimit()
	return math.Clamp(math.max(Config:Get("inventory.maxBags"), Config:Get("inventory.startingBags")), 1, MAX_BAGS)
end

function Inventory:BagCount(meta)
	local stored = meta and tonumber(meta.bags) or 0

	return math.Clamp(math.floor(math.max(stored, Config:Get("inventory.startingBags"))), 1, MAX_BAGS)
end

function Inventory:BagOf(slot)
	return math.floor((slot - 1) / self:BagSlots()) + 1
end

function Inventory:BagRange(bag)
	local size = self:BagSlots()

	return (bag - 1) * size + 1, bag * size
end

function Inventory:BagPrice(owned)
	return Config:Get("inventory.bagPrice") * math.max(owned - Config:Get("inventory.startingBags") + 1, 1)
end

function Inventory:TypeSlots(id, meta)
	local definition = self.types[id]
	if not definition then return DEFAULT_SLOTS end
	if definition.bags then return self:BagCount(meta) * self:BagSlots() end
	if definition.slotsConfig then return Config:Get(definition.slotsConfig) end

	return definition.slots or DEFAULT_SLOTS
end

function Inventory:TypeWeight(id)
	local definition = self.types[id]
	if not definition then return 0 end
	if definition.weightConfig then return Config:Get(definition.weightConfig) end

	return definition.maxWeight or 0
end

function Inventory:MetaEquals(left, right)
	left, right = left or {}, right or {}

	for key, value in pairs(left) do
		if right[key] ~= value then return false end
	end

	for key in pairs(right) do
		if left[key] == nil then return false end
	end

	return true
end

function Inventory:UnitsByWeight(maxWeight, weight, unitWeight)
	if maxWeight <= 0 or unitWeight <= 0 then return math.huge end

	return math.max(math.floor((maxWeight - weight) / unitWeight + WEIGHT_EPSILON), 0)
end

function Inventory:IsBroken(durability, itemId)
	local definition = Items:Get(itemId)

	return definition ~= nil and definition.maxDurability ~= nil and durability ~= nil and durability <= 0
end

function Inventory:IsWorn(durability, itemId)
	local definition = Items:Get(itemId)

	return definition ~= nil and definition.maxDurability ~= nil and durability ~= nil and durability < definition.maxDurability
end

function Inventory:IsIssued(weapon)
	return IsValid(weapon) and weapon:GetNWBool(ISSUED_FLAG, false)
end

Inventory:RegisterType("player", {
	name = "inventory.type_player",
	bags = true,
	weightConfig = "inventory.playerWeight",
})

Inventory:RegisterType("container", {
	name = "inventory.type_container",
	slotsConfig = "inventory.containerSlots",
	weightConfig = "inventory.containerWeight",
})

Inventory:RegisterType("stash", {
	name = "inventory.type_stash",
	slotsConfig = "inventory.stashSlots",
	weightConfig = "inventory.stashWeight",
})
