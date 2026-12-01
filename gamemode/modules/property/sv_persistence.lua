local MODULE = DarkRP.Modules:Get("property")
local Property = DarkRP.Property

local Database = DarkRP.Database
local Events = DarkRP.Events
local Currency = DarkRP.Currency
local TABLE_NAME = "darkrp_doors"
local NOT_MAP_ENTITY = -1

Property.entitiesReady = Property.entitiesReady or false

MODULE:Table(TABLE_NAME, {
	columns = {
		{"map", "string", length = 64},
		{"door_id", "integer"},
		{"unownable", "boolean"},
		{"door_group", "string", length = 32, nullable = true},
		{"title", "string", length = 64, nullable = true},
		{"price", "bigint", nullable = true},
	},
	primary = {"map", "door_id"},
})

function Property:SaveSettings(entity)
	local doorId = entity:MapCreationID()
	if doorId == NOT_MAP_ENTITY then return false end

	local record = self:GetRecord(entity)
	local configured = record and (record.unownable or record.group or record.price or record.fixedTitle)

	if not configured then
		Database:QueueDelete(TABLE_NAME, {map = game.GetMap(), door_id = doorId})

		return true
	end

	Database:QueueUpsert(TABLE_NAME, {
		map = game.GetMap(),
		door_id = doorId,
		unownable = record.unownable == true,
		door_group = record.group,
		title = record.fixedTitle,
		price = record.price,
	})

	return true
end

function Property:ApplySettings(row)
	local entity = ents.GetMapCreatedEntity(row.door_id)
	if not IsValid(entity) then return end

	local record = self:Record(entity)

	record.unownable = row.unownable
	record.group = row.door_group
	record.price = row.price
	record.fixedTitle = row.title
	record.title = row.title or record.title
	self:Publish(entity)
end

function Property:LoadSettings()
	if not self.entitiesReady or not Database:IsReady() then return end

	Database:Select(TABLE_NAME, {where = {map = game.GetMap()}}, function(rows)
		for _, row in ipairs(rows) do
			self:ApplySettings(row)
		end

		Events:Emit("PropertySettingsLoaded", #rows)
	end)
end

function Property:SetUnownable(entity, unownable, actor)
	local record = self:Record(entity)

	record.unownable = unownable or nil

	if unownable then
		self:Release(entity)
	end

	self:Publish(entity)
	self:SaveSettings(entity)
	Events:Emit("Audit", "property", "set_unownable", {actor = actor, data = {door = entity:MapCreationID(), unownable = unownable}})
end

function Property:SetGroup(entity, groupId, actor)
	if groupId and not self.groups[groupId] then return false, "property.group_unknown", groupId end

	local record = self:Record(entity)

	record.group = groupId

	if groupId then
		self:Release(entity)
	end

	self:Publish(entity)
	self:SaveSettings(entity)
	Events:Emit("Audit", "property", "set_group", {actor = actor, data = {door = entity:MapCreationID(), group = groupId}})

	return true
end

function Property:SetPriceOverride(entity, price, actor)
	local record = self:Record(entity)

	record.price = price and Currency:ToMinor(price) or nil
	self:Publish(entity)
	self:SaveSettings(entity)
	Events:Emit("Audit", "property", "set_price", {actor = actor, data = {door = entity:MapCreationID(), price = price}})
end

function Property:SetFixedTitle(entity, title)
	local record = self:Record(entity)

	record.fixedTitle = title ~= "" and title or nil
	record.title = title
	self:Publish(entity)
	self:SaveSettings(entity)
end

MODULE:Hook("InitPostEntity", "load-door-settings", function()
	Property.entitiesReady = true
	Property:LoadSettings()
end)

MODULE:On("DatabaseReady", "load-door-settings", function()
	Property:LoadSettings()
end)

MODULE:Hook("PostCleanupMap", "reload-door-settings", function()
	Property.doors = {}
	Property:LoadSettings()
end)
