local Market = DarkRP.Market

local Config = DarkRP.Config
local Events = DarkRP.Events
local Util = DarkRP.Util
local SPAWN_LIFT = Vector(0, 0, 16)
local SHIPMENT_CLASS = "darkrp_shipment"
local PURCHASE_KIND = "purchase"

local function spawnPosition(ply)
	return Util.EyeTrace(ply, Config:Get("market.spawnRange")).HitPos + SPAWN_LIFT
end

local function assignOwner(entity, ply)
	local ownership = DarkRP.Services:Get("Ownership")

	if ownership then
		ownership:SetOwner(entity, ply, PURCHASE_KIND)
	end

	if entity.SetBuyer then
		entity:SetBuyer(ply)
	end
end

local function spawnEntity(class, ply)
	local entity = ents.Create(class)
	if not IsValid(entity) then return nil end

	entity:SetPos(spawnPosition(ply))
	entity:Spawn()
	entity:Activate()
	assignOwner(entity, ply)

	return entity
end

function Market:ItemFor(entry)
	local items = DarkRP.Services:Get("Items")
	local inventory = DarkRP.Services:Get("Inventory")

	if not items or not inventory then return nil end

	local definition = entry.item and items:Get(entry.item) or (entry.weapon and items:ForWeapon(entry.weapon))
	if not definition then return nil end

	return definition.id, inventory
end

Market:RegisterDelivery("entity", {
	deliver = function(ply, entry)
		local entity = spawnEntity(entry.entity, ply)
		if not entity then return nil end

		Market:Track(ply, entry, entity)
		Events:Emit("PlayerBoughtEntity", ply, entry, entity)

		return entity
	end,
})

Market:RegisterDelivery("shipment", {
	deliver = function(ply, entry)
		local shipment = spawnEntity(SHIPMENT_CLASS, ply)
		if not shipment then return nil end

		shipment:SetContents(entry, entry.amount or 1)
		Events:Emit("PlayerBoughtShipment", ply, entry, shipment)

		return shipment
	end,
})

Market:RegisterDelivery("item", {
	check = function(ply, entry)
		local item, inventory = Market:ItemFor(entry)

		if item and not inventory:CanFit(ply, item, entry.amount or 1) then return false, "market.no_space" end
		if not item and not entry.weapon then return false, "core.failed" end

		return true
	end,
	deliver = function(ply, entry)
		local item, inventory = Market:ItemFor(entry)

		if item then
			local ok = inventory:Give(ply, item, entry.amount or 1, {reason = "market_purchase", actor = ply})
			if not ok then return nil end

			Events:Emit("PlayerBoughtItem", ply, entry, item)

			return item
		end

		local weapon = spawnEntity(entry.weapon, ply)
		if not weapon then return nil end

		Events:Emit("PlayerBoughtItem", ply, entry, weapon)

		return weapon
	end,
})

Market:RegisterDelivery("ammo", {
	deliver = function(ply, entry)
		ply:GiveAmmo(entry.amount or 1, entry.ammoType, false)
		Events:Emit("PlayerBoughtAmmo", ply, entry)

		return entry.ammoType
	end,
})

Market:RegisterDelivery("vehicle", {
	check = function(_, entry)
		if not list.Get("Vehicles")[entry.vehicle] then return false, "core.failed" end

		return true
	end,
	deliver = function(ply, entry)
		local data = list.Get("Vehicles")[entry.vehicle]
		local vehicle = ents.Create(data.Class)
		if not IsValid(vehicle) then return nil end

		vehicle:SetModel(data.Model)

		for key, value in pairs(data.KeyValues or {}) do
			vehicle:SetKeyValue(key, value)
		end

		vehicle:SetPos(spawnPosition(ply))
		vehicle:Spawn()
		vehicle:Activate()
		assignOwner(vehicle, ply)
		Market:Track(ply, entry, vehicle)

		local property = DarkRP.Services:Get("Property")

		if property then
			property:Assign(ply, vehicle)
		end

		Events:Emit("PlayerBoughtVehicle", ply, entry, vehicle)

		return vehicle
	end,
})
