local Market = DarkRP.Market

local Defaults = DarkRP.Defaults
local SHIPMENT_SIZE = 10
local AMMO_ORDER = 50

local function register(kind, id, definition)
	if Defaults:IsDisabled(kind, id) then return end

	Market:Register(id, definition)
end

local function shipment(id, item, price, name)
	register("shipments", id, {
		kind = "shipment",
		name = name,
		item = item,
		weapon = item,
		amount = SHIPMENT_SIZE,
		price = price,
		category = "shipments",
		flags = {"dealer"},
	})
end

local function ammo(id, ammoType, amount, price, name)
	register("ammo", id, {
		kind = "ammo",
		name = name,
		ammoType = ammoType,
		amount = amount,
		price = price,
		category = "ammo",
		sortOrder = AMMO_ORDER,
	})
end

register("entities", "money_printer", {
	kind = "entity",
	name = "market.entry_printer",
	description = "market.entry_printer_desc",
	entity = "darkrp_money_printer",
	model = "models/props_c17/consolebox01a.mdl",
	price = 1000,
	max = 2,
	category = "equipment",
})

shipment("shipment_pistol", "weapon_pistol", 2400, "market.item_pistol")
shipment("shipment_smg", "weapon_smg1", 7200, "market.item_smg")
shipment("shipment_shotgun", "weapon_shotgun", 9600, "market.item_shotgun")
shipment("shipment_revolver", "weapon_357", 6400, "market.item_revolver")

ammo("ammo_pistol", "Pistol", 30, 30, "market.ammo_pistol")
ammo("ammo_smg", "SMG1", 45, 45, "market.ammo_smg")
ammo("ammo_buckshot", "Buckshot", 12, 50, "market.ammo_buckshot")
ammo("ammo_357", "357", 12, 60, "market.ammo_357")

register("items", "health_kit", {
	kind = "item",
	name = "market.item_health_kit",
	item = "health_kit",
	price = 150,
	category = "supplies",
})

register("items", "food", {
	kind = "item",
	name = "market.item_food",
	item = "food",
	price = 15,
	category = "supplies",
})

register("items", "armor", {
	kind = "item",
	name = "market.item_armor",
	item = "armor",
	price = 400,
	category = "equipment",
	flags = {"dealer"},
})

register("items", "lockpick", {
	kind = "item",
	name = "market.item_lockpick",
	item = "lockpick",
	weapon = "darkrp_lockpick",
	price = 150,
	category = "equipment",
	flags = {"criminal"},
})
