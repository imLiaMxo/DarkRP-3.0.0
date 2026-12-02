local MODULE = DarkRP.Modules:Get("inventory")
local Items = MODULE:Service("Items")

local Net = DarkRP.Net
local Lang = DarkRP.Lang
local Events = DarkRP.Events
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local MAX_STACK = 9999
local PERCENT = 100
local DEFAULT_RARITY = "common"
local DEFAULT_CATEGORY = "misc"
local DEFAULT_ORDER = 100
local PRICE_PREFIX = "item:"
local WEAPON_PREFIX = "weapon:"
local CATEGORY_PHRASE_PREFIX = "inventory.category_"
local UNNAMED_WEAPON = "Scripted Weapon"
local USE_LABELS = {ammo = "inventory.action_load", food = "inventory.action_eat"}

local ENGINE_WEAPONS = {
	weapon_ar2 = {name = "inventory.item_ar2", model = "models/weapons/w_irifle.mdl"},
	weapon_crossbow = {name = "inventory.item_crossbow", model = "models/weapons/w_crossbow.mdl"},
	weapon_rpg = {name = "inventory.item_rpg", model = "models/weapons/w_rocket_launcher.mdl"},
	weapon_frag = {name = "inventory.item_frag", model = "models/weapons/w_grenade.mdl"},
}

Items.definitions = Items.definitions or {}
Items.order = Items.order or {}
Items.rarities = Items.rarities or {}
Items.byWeapon = Items.byWeapon or {}
Items.PRICE_PREFIX = PRICE_PREFIX
Items.WEAPON_PREFIX = WEAPON_PREFIX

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
	local weaponOnly = definition.weapon ~= nil and definition.stack == nil
	local single = serialized or definition.maxDurability ~= nil or weaponOnly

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

	if definition.weapon and (not definition.generated or not self.byWeapon[definition.weapon]) then
		self.byWeapon[definition.weapon] = id
	end

	if definition.price then
		DarkRP.Economy.Prices:Define(PRICE_PREFIX .. id, definition.price, {category = definition.category})
	end

	Events:Emit("ItemRegistered", definition)

	return definition
end

function Items:Remove(id)
	local definition = self.definitions[id]
	if not definition then return end

	self.definitions[id] = nil

	if definition.weapon and self.byWeapon[definition.weapon] == id then
		self.byWeapon[definition.weapon] = nil
	end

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

local function weaponDetails(class)
	local engine = ENGINE_WEAPONS[class]
	if engine then return engine.name, engine.model end

	local stored = weapons.GetStored(class)
	if not stored then return nil end

	local name = stored.PrintName
	local model = stored.WorldModel

	if not isstring(name) or name == "" or name == UNNAMED_WEAPON then
		name = class
	end

	return name, isstring(model) and model ~= "" and model or nil
end

function Items:GenerateWeapon(class)
	local name, model = weaponDetails(class)
	if not name then return nil end

	return self:Register(WEAPON_PREFIX .. class, {
		name = name,
		description = "inventory.desc_weapon",
		model = model,
		category = "weapons",
		weapon = class,
		generated = true,
	})
end

function Items:GenerateWeapons()
	for class in pairs(ENGINE_WEAPONS) do
		self:ForWeapon(class)
	end

	for _, stored in ipairs(weapons.GetList()) do
		if isstring(stored.ClassName) then
			self:ForWeapon(stored.ClassName)
		end
	end

	self.weaponsGenerated = true
end

function Items:ForWeapon(class)
	local id = self.byWeapon[class]
	if id then return self.definitions[id] end

	return self:GenerateWeapon(class)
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

function Items:GetCategoryName(definition)
	local phrase = CATEGORY_PHRASE_PREFIX .. definition.category

	return Lang:Has(phrase) and Lang:Get(phrase) or definition.category
end

function Items:GetPrice(id, ply, context)
	return DarkRP.Economy.Prices:Get(PRICE_PREFIX .. id, ply, context)
end

function Items:GetValue(id)
	return DarkRP.Economy.Prices:GetBase(PRICE_PREFIX .. id) or 0
end

function Items:GetSellValue(id)
	local market = DarkRP.Services:Get("Market")
	local cheapest = market and market:CheapestUnitPrice(id)
	local value = self:GetValue(id)

	return cheapest and math.min(value, cheapest) or value
end

function Items:SellPrice(definition, amount)
	local unit = Currency:ToMinor(self:GetSellValue(definition.id)) or 0

	return Currency:ToMajor(math.floor(unit * Config:Get("inventory.sellRate") / PERCENT) * (amount or 1))
end

function Items:CanSell(definition)
	if not definition or definition.sellable == false or not definition.tradeable then return false end

	return self:SellPrice(definition, 1) > 0
end

function Items:UseLabel(definition)
	if not definition then return nil end
	if definition.useLabel then return definition.useLabel end
	if definition.onUse then return USE_LABELS[definition.category] or "inventory.action_use" end
	if definition.weapon then return "inventory.action_equip" end

	return nil
end

Items:RegisterRarity("common", {name = "inventory.rarity_common", color = Color(163, 163, 172), order = 10})
Items:RegisterRarity("uncommon", {name = "inventory.rarity_uncommon", color = Color(74, 222, 128), order = 20})
Items:RegisterRarity("rare", {name = "inventory.rarity_rare", color = Color(96, 165, 250), order = 30})
Items:RegisterRarity("epic", {name = "inventory.rarity_epic", color = Color(192, 132, 252), order = 40})
Items:RegisterRarity("legendary", {name = "inventory.rarity_legendary", color = Color(250, 204, 21), order = 50})

MODULE:Hook("InitPostEntity", "generate-weapon-items", function()
	Items:GenerateWeapons()
end)

MODULE:On("Loaded", "generate-weapon-items", function()
	if Items.weaponsGenerated then
		Items:GenerateWeapons()
	end
end)
