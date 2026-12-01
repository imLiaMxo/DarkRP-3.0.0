local MODULE = DarkRP.Modules:Get("inventory")
local Items = MODULE:Service("Items")

local Net = DarkRP.Net
local Lang = DarkRP.Lang
local Events = DarkRP.Events
local MAX_STACK = 9999
local DEFAULT_RARITY = "common"
local DEFAULT_CATEGORY = "misc"
local DEFAULT_ORDER = 100
local PRICE_PREFIX = "item:"

Items.definitions = Items.definitions or {}
Items.order = Items.order or {}
Items.rarities = Items.rarities or {}
Items.PRICE_PREFIX = PRICE_PREFIX

function Items:RegisterRarity(id, definition)
	definition.id = id
	definition.order = definition.order or DEFAULT_ORDER
	self.rarities[id] = definition
end

function Items:GetRarity(id)
	return self.rarities[id] or self.rarities[DEFAULT_RARITY]
end

function Items:Register(id, definition)
	local serialized = definition.serialized == true or definition.unique == true
	local single = serialized or definition.maxDurability ~= nil or definition.equipSlot ~= nil

	definition.id = id
	definition.name = definition.name or id
	definition.weight = math.max(definition.weight or 0, 0)
	definition.stack = single and 1 or math.Clamp(math.floor(definition.stack or 1), 1, MAX_STACK)
	definition.rarity = definition.rarity or DEFAULT_RARITY
	definition.category = definition.category or DEFAULT_CATEGORY
	definition.tradeable = definition.tradeable ~= false
	definition.droppable = definition.droppable ~= false
	definition.serialized = serialized

	if not self.definitions[id] then
		self.order[#self.order + 1] = id
	end

	self.definitions[id] = definition
	Net:Intern(id)

	if definition.price then
		DarkRP.Economy.Prices:Define(PRICE_PREFIX .. id, definition.price, {category = definition.category})
	end

	Events:Emit("ItemRegistered", definition)

	return definition
end

function Items:Remove(id)
	if not self.definitions[id] then return end

	self.definitions[id] = nil

	for index, known in ipairs(self.order) do
		if known == id then
			table.remove(self.order, index)

			return
		end
	end
end

function Items:Get(id)
	return self.definitions[id]
end

function Items:GetAll()
	local list = {}

	for _, id in ipairs(self.order) do
		list[#list + 1] = self.definitions[id]
	end

	return list
end

function Items:GetName(item)
	local definition = isstring(item) and self.definitions[item] or item
	if not definition then return Lang:Get("inventory.unknown_item_name") end

	return Lang:Has(definition.name) and Lang:Get(definition.name) or definition.name
end

function Items:GetDescription(item)
	local definition = isstring(item) and self.definitions[item] or item
	if not definition or not definition.description then return "" end

	return Lang:Has(definition.description) and Lang:Get(definition.description) or definition.description
end

function Items:GetPrice(id, ply, context)
	return DarkRP.Economy.Prices:Get(PRICE_PREFIX .. id, ply, context)
end

Items:RegisterRarity("common", {name = "inventory.rarity_common", color = Color(190, 195, 205), order = 10})
Items:RegisterRarity("uncommon", {name = "inventory.rarity_uncommon", color = Color(110, 200, 130), order = 20})
Items:RegisterRarity("rare", {name = "inventory.rarity_rare", color = Color(90, 150, 240), order = 30})
