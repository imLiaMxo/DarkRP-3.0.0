local Legacy = DarkRP.Legacy

local ENTRY_PREFIX = "legacy_"
local SINGLE_SUFFIX = "_single"

local function market()
	return DarkRP.Services:Get("Market")
end

local function restrictions(definition)
	return Legacy:JobIdsFromTeams(definition.allowed), definition.customCheck
end

local function register(kind, id, entry, source)
	local service = market()

	if not service then
		Legacy:Unsupported("DarkRP.create" .. kind, "the market module is not loaded")

		return nil
	end

	entry.legacy = source
	Legacy.entries[id] = source

	return service:Register(id, entry)
end

function Legacy:PriceWeaponItem(class, price)
	local items = self:Service("Items")
	if not items or not isstring(class) or price <= 0 then return end

	local generated = items.WEAPON_PREFIX .. class
	local key = items.PRICE_PREFIX .. generated
	local known = items.byWeapon[class]

	if (known and known ~= generated) or DarkRP.Economy.Prices:IsDefined(key) then return end

	DarkRP.Economy.Prices:Define(key, price, {category = "weapons"})
end

function Legacy:CreateShipment(name, definition)
	local id = ENTRY_PREFIX .. self:Slug(name)
	local jobs, customCheck = restrictions(definition)
	local amount = math.max(definition.amount or 1, 1)

	local unit = (definition.price or 0) / amount

	definition.name = name
	self:PriceWeaponItem(definition.entity, definition.noship and definition.pricesep or math.max(definition.pricesep or 0, unit))

	if not definition.noship then
		register("Shipment", id, {
			kind = "shipment",
			name = name,
			item = definition.entity,
			weapon = definition.entity,
			amount = definition.amount or 1,
			price = definition.price or 0,
			category = definition.category or "shipments",
			jobs = jobs,
			customCheck = customCheck,
			sortOrder = definition.sortOrder,
		}, definition)
	end

	if definition.separate or definition.noship then
		register("Shipment", id .. SINGLE_SUFFIX, {
			kind = "item",
			name = name,
			item = definition.entity,
			weapon = definition.entity,
			price = definition.pricesep or definition.price or 0,
			category = definition.category or "weapons",
			jobs = jobs,
			customCheck = customCheck,
			sortOrder = definition.sortOrder,
		}, definition)
	end

	CustomShipments[#CustomShipments + 1] = definition

	return #CustomShipments
end

function Legacy:CreateEntity(name, definition)
	local jobs, customCheck = restrictions(definition)

	definition.name = name

	register("Entity", ENTRY_PREFIX .. self:Slug(name), {
		kind = "entity",
		name = name,
		entity = definition.ent,
		model = definition.model,
		price = definition.price or 0,
		max = definition.max,
		command = definition.cmd,
		category = definition.category or "general",
		jobs = jobs,
		customCheck = customCheck,
		sortOrder = definition.sortOrder,
	}, definition)

	DarkRPEntities[#DarkRPEntities + 1] = definition

	return #DarkRPEntities
end

function Legacy:CreateAmmo(ammoType, definition)
	definition.ammoType = ammoType

	register("AmmoType", ENTRY_PREFIX .. "ammo_" .. self:Slug(ammoType), {
		kind = "ammo",
		name = definition.name or ammoType,
		ammoType = ammoType,
		amount = definition.amountGiven or 1,
		price = definition.price or 0,
		category = definition.category or "ammo",
		customCheck = definition.customCheck,
		sortOrder = definition.sortOrder,
	}, definition)
end

function Legacy:CreateVehicle(definition)
	local jobs, customCheck = restrictions(definition)

	register("Vehicle", ENTRY_PREFIX .. "vehicle_" .. self:Slug(definition.name), {
		kind = "vehicle",
		name = definition.label or definition.name,
		vehicle = definition.name,
		model = definition.model,
		price = definition.price or 0,
		category = definition.category or "vehicles",
		jobs = jobs,
		customCheck = customCheck,
		sortOrder = definition.sortOrder,
	}, definition)

	CustomVehicles[#CustomVehicles + 1] = definition

	return #CustomVehicles
end

function DarkRP.createShipment(name, definition)
	Legacy:Deprecated("DarkRP.createShipment", "DarkRP.Market:Register")

	return Legacy:CreateShipment(name, definition)
end

function DarkRP.createEntity(name, definition)
	Legacy:Deprecated("DarkRP.createEntity", "DarkRP.Market:Register")

	return Legacy:CreateEntity(name, definition)
end

function DarkRP.createAmmoType(ammoType, definition)
	Legacy:Deprecated("DarkRP.createAmmoType", "DarkRP.Market:Register")

	return Legacy:CreateAmmo(ammoType, definition)
end

function DarkRP.createVehicle(definition)
	Legacy:Deprecated("DarkRP.createVehicle", "DarkRP.Market:Register")

	return Legacy:CreateVehicle(definition)
end

function AddCustomShipment(name, definition)
	Legacy:Deprecated("AddCustomShipment", "DarkRP.Market:Register")

	return Legacy:CreateShipment(name, definition)
end

function AddEntity(name, definition)
	Legacy:Deprecated("AddEntity", "DarkRP.Market:Register")

	return Legacy:CreateEntity(name, definition)
end

function AddCustomVehicle(definition)
	Legacy:Deprecated("AddCustomVehicle", "DarkRP.Market:Register")

	return Legacy:CreateVehicle(definition)
end

function DarkRP.getAvailableVehicles()
	return list.Get("Vehicles")
end

Legacy:Stub("createFood", "the hunger mod is not part of this gamemode")
Legacy:Stub("removeShipment", "remove the entry with DarkRP.Market:Remove")
Legacy:Stub("removeEntity", "remove the entry with DarkRP.Market:Remove")
Legacy:Stub("removeAmmoType", "remove the entry with DarkRP.Market:Remove")
