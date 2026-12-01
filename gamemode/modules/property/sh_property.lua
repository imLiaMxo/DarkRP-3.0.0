local MODULE = DarkRP.Modules:Get("property")
local Property = MODULE:Service("Property")

local Config = DarkRP.Config
local Permissions = DarkRP.Permissions
local Prices = DarkRP.Economy.Prices
local Currency = DarkRP.Currency

Property.classes = Property.classes or {
	prop_door_rotating = true,
	func_door = true,
	func_door_rotating = true,
}

Property.groups = Property.groups or {}
Property.doors = Property.doors or {}

function Property:RegisterClass(class)
	self.classes[class] = true
end

function Property:RegisterGroup(id, definition)
	definition.id = id
	self.groups[id] = definition
end

function Property:GetGroupDefinition(id)
	return self.groups[id]
end

function Property:IsDoor(entity)
	return self.classes[entity:GetClass()] == true
end

function Property:IsProperty(entity)
	if not IsValid(entity) then return false end
	if self:IsDoor(entity) then return true end

	return entity:IsVehicle() and Config:Get("property.vehicles")
end

function Property:GetRecord(entity)
	return self.doors[entity:EntIndex()]
end

function Property:IsUnownable(entity)
	local record = self:GetRecord(entity)

	return record ~= nil and record.unownable == true
end

function Property:GetGroup(entity)
	local record = self:GetRecord(entity)

	return record and record.group or nil
end

function Property:GetTitle(entity)
	local record = self:GetRecord(entity)

	return record and record.title or ""
end

function Property:IsOwned(entity)
	return IsValid(self:GetOwner(entity))
end

function Property:IsOwner(ply, entity)
	return self:GetOwner(entity) == ply
end

function Property:IsGroupMember(ply, entity)
	local definition = self.groups[self:GetGroup(entity)]

	return definition ~= nil and definition.isMember(ply) == true
end

function Property:HasKeys(ply, entity)
	if self:IsOwner(ply, entity) or self:IsCoOwner(ply, entity) then return true end
	if self:IsGroupMember(ply, entity) then return true end

	return Permissions:Has(ply, "property.keys.all")
end

function Property:IsForSale(entity)
	if not self:IsProperty(entity) then return false end

	return not self:IsOwned(entity) and not self:IsUnownable(entity) and not self:GetGroup(entity)
end

function Property:GetPriceMinor(entity, ply)
	local record = self:GetRecord(entity)

	if record and record.price then return record.price end

	local key = entity:IsVehicle() and "property:vehicle" or "property:door"

	return Currency:ToMinor(Prices:Get(key, ply, entity) or 0)
end

function Property:GetPrice(entity, ply)
	return Currency:ToMajor(self:GetPriceMinor(entity, ply))
end

function Property:InRange(ply, entity)
	local range = Config:Get("property.range")

	return ply:GetPos():DistToSqr(entity:GetPos()) <= range * range
end

local function registerJobGroups()
	local jobs = DarkRP.Services:Get("Jobs")
	if not jobs then return end

	Property:RegisterGroup("government", {
		name = "property.group_government",
		isMember = function(ply) return jobs:HasFlag(ply, "government") end,
	})

	Property:RegisterGroup("police", {
		name = "property.group_police",
		isMember = function(ply) return jobs:HasFlag(ply, "police") end,
	})
end

MODULE:On("ModulesLoaded", "register-job-groups", registerJobGroups)
