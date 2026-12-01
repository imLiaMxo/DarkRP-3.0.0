local Items = DarkRP.Items

local Defaults = DarkRP.Defaults
local WEAPON_DURABILITY = 100
local HEALTH_KIT_HEAL = 50
local FOOD_HEAL = 10
local FULL_ARMOR = 100

local function register(id, definition)
	if Defaults:IsDisabled("items", id) then return end

	Items:Register(id, definition)
end

local function heal(amount)
	return function(ply)
		local maximum = ply:GetMaxHealth()

		if ply:Health() >= maximum then
			DarkRP.Commands:Reply(ply, "error", "inventory.health_full")

			return false
		end

		ply:SetHealth(math.min(ply:Health() + amount, maximum))

		return 1
	end
end

local function loadAmmo(kind, rounds)
	return function(ply)
		ply:GiveAmmo(rounds, kind)

		return 1
	end
end

local function wearArmor(ply)
	if ply:Armor() >= FULL_ARMOR then
		DarkRP.Commands:Reply(ply, "error", "inventory.armor_full")

		return false
	end

	ply:SetArmor(FULL_ARMOR)

	return 1
end

local function weapon(id, definition)
	definition.category = "weapons"
	definition.description = definition.description or "inventory.desc_weapon"
	definition.maxDurability = WEAPON_DURABILITY
	register(id, definition)
end

local function ammo(id, definition)
	definition.category = "ammo"
	definition.description = "inventory.desc_ammo"
	definition.onUse = loadAmmo(definition.ammoType, definition.rounds)
	register(id, definition)
end

local function material(id, definition)
	definition.category = "materials"
	definition.description = "inventory.desc_material"
	register(id, definition)
end

weapon("weapon_pistol", {
	name = "inventory.item_pistol",
	model = "models/weapons/w_pistol.mdl",
	weapon = "weapon_pistol",
	equipSlot = "secondary",
	serialized = true,
	weight = 1.5,
	price = 300,
})

weapon("weapon_357", {
	name = "inventory.item_revolver",
	model = "models/weapons/w_357.mdl",
	weapon = "weapon_357",
	equipSlot = "secondary",
	serialized = true,
	rarity = "uncommon",
	weight = 2,
	price = 800,
})

weapon("weapon_smg1", {
	name = "inventory.item_smg",
	model = "models/weapons/w_smg1.mdl",
	weapon = "weapon_smg1",
	equipSlot = "primary",
	serialized = true,
	rarity = "uncommon",
	weight = 3,
	price = 900,
})

weapon("weapon_shotgun", {
	name = "inventory.item_shotgun",
	model = "models/weapons/w_shotgun.mdl",
	weapon = "weapon_shotgun",
	equipSlot = "primary",
	serialized = true,
	rarity = "rare",
	weight = 3.5,
	price = 1200,
})

weapon("weapon_crowbar", {
	name = "inventory.item_crowbar",
	model = "models/weapons/w_crowbar.mdl",
	weapon = "weapon_crowbar",
	equipSlot = "melee",
	weight = 2,
	price = 100,
})

weapon("weapon_stunstick", {
	name = "inventory.item_stunstick",
	model = "models/weapons/w_stunbaton.mdl",
	weapon = "weapon_stunstick",
	equipSlot = "melee",
	weight = 1.5,
	price = 250,
})

register("lockpick", {
	name = "inventory.item_lockpick",
	description = "inventory.desc_lockpick",
	model = "models/weapons/w_crowbar.mdl",
	category = "tools",
	weapon = "darkrp_lockpick",
	equipSlot = "accessory",
	illegal = true,
	weight = 0.5,
	price = 150,
})

ammo("ammo_pistol", {
	name = "inventory.item_ammo_pistol",
	model = "models/items/boxsrounds.mdl",
	ammoType = "Pistol",
	rounds = 30,
	stack = 10,
	weight = 0.3,
	price = 30,
})

ammo("ammo_smg", {
	name = "inventory.item_ammo_smg",
	model = "models/items/boxmrounds.mdl",
	ammoType = "SMG1",
	rounds = 45,
	stack = 10,
	weight = 0.4,
	price = 45,
})

ammo("ammo_shotgun", {
	name = "inventory.item_ammo_shotgun",
	model = "models/items/boxbuckshot.mdl",
	ammoType = "Buckshot",
	rounds = 12,
	stack = 10,
	weight = 0.4,
	price = 50,
})

ammo("ammo_revolver", {
	name = "inventory.item_ammo_revolver",
	model = "models/items/357ammo.mdl",
	ammoType = "357",
	rounds = 12,
	stack = 10,
	weight = 0.3,
	price = 60,
})

register("health_kit", {
	name = "inventory.item_health_kit",
	description = "inventory.desc_health_kit",
	model = "models/items/healthkit.mdl",
	category = "medical",
	stack = 5,
	weight = 0.5,
	price = 150,
	onUse = heal(HEALTH_KIT_HEAL),
})

register("armor", {
	name = "inventory.item_armor",
	description = "inventory.desc_armor",
	model = "models/items/battery.mdl",
	category = "medical",
	stack = 2,
	weight = 3,
	price = 400,
	onUse = wearArmor,
})

register("food", {
	name = "inventory.item_food",
	description = "inventory.desc_food",
	model = "models/props_junk/garbage_metalcan001a.mdl",
	category = "food",
	stack = 10,
	weight = 0.3,
	price = 15,
	onUse = heal(FOOD_HEAL),
})

material("scrap_metal", {
	name = "inventory.item_scrap_metal",
	model = "models/props_junk/garbage_metalcan002a.mdl",
	stack = 50,
	weight = 0.5,
	price = 10,
})

material("wood", {
	name = "inventory.item_wood",
	model = "models/props_debris/wood_board04a.mdl",
	stack = 50,
	weight = 0.5,
	price = 5,
})

material("cloth", {
	name = "inventory.item_cloth",
	model = "models/props_junk/garbage_newspaper001a.mdl",
	stack = 50,
	weight = 0.1,
	price = 4,
})

material("electronics", {
	name = "inventory.item_electronics",
	model = "models/props_lab/reciever01d.mdl",
	stack = 20,
	weight = 0.3,
	price = 40,
})

material("gunpowder", {
	name = "inventory.item_gunpowder",
	model = "models/props_lab/jar01b.mdl",
	stack = 20,
	weight = 0.2,
	price = 25,
})
