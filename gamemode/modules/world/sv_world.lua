local MODULE = DarkRP.Modules:Get("world")
local World = MODULE:Service("World")

local Database = DarkRP.Database
local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Util = DarkRP.Util
local L = DarkRP.L
local TABLE_NAME = "darkrp_world_entities"
local HALF_TURN = 180

World.placeables = World.placeables or {}
World.entities = World.entities or {}
World.loaded = World.loaded or false
World.entitiesReady = World.entitiesReady or false

MODULE:Table(TABLE_NAME, {
	columns = {
		{"id", "bigint"},
		{"map", "string", length = 64},
		{"class", "string", length = 64},
		{"pos_x", "number"},
		{"pos_y", "number"},
		{"pos_z", "number"},
		{"ang_p", "number"},
		{"ang_y", "number"},
		{"ang_r", "number"},
		{"data", "json"},
	},
	primary = {"id"},
	indexes = {{"map"}},
})

function World:RegisterPlaceable(class, definition)
	definition.class = class
	self.placeables[class] = definition
end

function World:IsPersistent(entity)
	return entity.darkrpPersistId ~= nil
end

function World:Save(entity)
	local id = entity.darkrpPersistId
	if not id then return false end

	local position, angles = entity:GetPos(), entity:GetAngles()

	Database:QueueUpsert(TABLE_NAME, {
		id = id,
		map = game.GetMap(),
		class = entity:GetClass(),
		pos_x = position.x,
		pos_y = position.y,
		pos_z = position.z,
		ang_p = angles.p,
		ang_y = angles.y,
		ang_r = angles.r,
		data = entity.GetPersistData and entity:GetPersistData() or {},
	})

	return true
end

function World:Persist(entity)
	entity.darkrpPersistId = entity.darkrpPersistId or Database:NextId()
	self.entities[entity.darkrpPersistId] = entity
	self:Save(entity)
	Events:Emit("WorldEntityPersisted", entity)

	return entity.darkrpPersistId
end

function World:Forget(entity)
	local id = entity.darkrpPersistId
	if not id then return false end

	entity.darkrpPersistId = nil
	self.entities[id] = nil
	Database:QueueDelete(TABLE_NAME, {id = id})

	return true
end

local function freeze(entity)
	local physics = entity:GetPhysicsObject()

	if IsValid(physics) then
		physics:EnableMotion(false)
	end
end

function World:Create(class, position, angles)
	local entity = ents.Create(class)
	if not IsValid(entity) then return nil end

	entity:SetPos(position)
	entity:SetAngles(angles)
	entity:Spawn()
	entity:Activate()
	freeze(entity)

	return entity
end

function World:Restore(row)
	local entity = self:Create(row.class, Vector(row.pos_x, row.pos_y, row.pos_z), Angle(row.ang_p, row.ang_y, row.ang_r))

	if not entity then
		MODULE:Warn("could not restore '%s' (%s)", row.class, tostring(row.id))

		return
	end

	entity.darkrpPersistId = row.id
	self.entities[row.id] = entity

	if entity.ApplyPersistData then
		entity:ApplyPersistData(row.data or {})
	end

	Events:Emit("WorldEntityRestored", entity)
end

function World:Load()
	if not self.entitiesReady or not Database:IsReady() then return end

	for id, entity in pairs(self.entities) do
		if IsValid(entity) then
			entity:Remove()
		end

		self.entities[id] = nil
	end

	Database:Select(TABLE_NAME, {where = {map = game.GetMap()}}, function(rows)
		for _, row in ipairs(rows) do
			self:Restore(row)
		end

		self.loaded = true
		MODULE:Info("restored %d placed entit%s", #rows, #rows == 1 and "y" or "ies")
		Events:Emit("WorldLoaded")
	end)
end

function World:Place(ply, class)
	if not self.placeables[class] then return nil, "world.unknown_class", class end

	local trace = Util.EyeTrace(ply, Config:Get("world.placeRange"))
	if not trace.Hit then return nil, "world.too_far" end

	local angles = Angle(0, ply:EyeAngles().y + HALF_TURN, 0)
	local entity = self:Create(class, trace.HitPos, angles)
	if not entity then return nil, "core.failed" end

	self:Persist(entity)
	Events:Emit("Audit", "world", "placed", {actor = ply, target = class})

	return entity
end

MODULE:Command("place", {
	description = "Place a persistent entity where you are looking.",
	permission = "world.manage",
	playerOnly = true,
	audit = true,
	args = {{name = "class", type = "string"}},
	run = function(ply, args)
		local entity, problem, detail = World:Place(ply, string.lower(args.class))

		if not entity then
			Commands:Reply(ply, "error", problem, detail)

			return
		end

		Commands:Reply(ply, "success", "world.placed", args.class)
	end,
})

MODULE:Command("unplace", {
	description = "Remove the persistent entity you are looking at.",
	permission = "world.manage",
	playerOnly = true,
	audit = true,
	run = function(ply)
		local entity = Util.EyeTrace(ply, Config:Get("world.placeRange")).Entity

		if not IsValid(entity) or not World:IsPersistent(entity) then
			Commands:Reply(ply, "error", "world.not_persistent")

			return
		end

		local class = entity:GetClass()

		World:Forget(entity)
		entity:Remove()
		Commands:Reply(ply, "success", "world.removed", class)
	end,
})

MODULE:Command("saveplaced", {
	description = "Save the current position of the persistent entity you are looking at.",
	permission = "world.manage",
	playerOnly = true,
	run = function(ply)
		local entity = Util.EyeTrace(ply, Config:Get("world.placeRange")).Entity

		if not IsValid(entity) or not World:Save(entity) then
			Commands:Reply(ply, "error", "world.not_persistent")

			return
		end

		Commands:Reply(ply, "success", "world.saved", entity:GetClass())
	end,
})

MODULE:Command("placeables", {
	description = "List the entities that can be placed.",
	permission = "world.manage",
	run = function(ply)
		for class, definition in SortedPairs(World.placeables) do
			Commands:Reply(ply, "info", "world.placeable_line", class, L(definition.name or class))
		end
	end,
})

MODULE:On("DatabaseReady", "restore-entities", function()
	World:Load()
end)

MODULE:Hook("InitPostEntity", "restore-entities", function()
	World.entitiesReady = true
	World:Load()
end)

MODULE:Hook("PostCleanupMap", "restore-after-cleanup", function()
	World.entities = {}
	World:Load()
end)
