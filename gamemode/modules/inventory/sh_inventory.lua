local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = MODULE:Service("Inventory")

local Net = DarkRP.Net
local Config = DarkRP.Config
local Items = DarkRP.Items
local DEFAULT_SLOTS = 20
local WEIGHT_EPSILON = 0.0001

Inventory.types = Inventory.types or {}
Inventory.WEIGHT_EPSILON = WEIGHT_EPSILON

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

function Inventory:EquipmentSlots()
	return Config:Get("inventory.equipmentSlots")
end

function Inventory:EquipmentSlotIndex(name)
	for index, slotName in ipairs(self:EquipmentSlots()) do
		if slotName == name then return index end
	end
end

function Inventory:EquipmentSlotName(index)
	return self:EquipmentSlots()[index]
end

function Inventory:TypeSlots(id)
	local definition = self.types[id]
	if not definition then return DEFAULT_SLOTS end
	if definition.equipment then return #self:EquipmentSlots() end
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

	return definition ~= nil and definition.maxDurability ~= nil and (durability or 0) <= 0
end

Inventory:RegisterType("player", {
	name = "inventory.type_player",
	slotsConfig = "inventory.playerSlots",
	weightConfig = "inventory.playerWeight",
})

Inventory:RegisterType("equipment", {
	name = "inventory.type_equipment",
	equipment = true,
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
