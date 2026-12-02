local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP
local Ownership = DarkRP.Ownership

local Events = DarkRP.Events
local Util = DarkRP.Util
local PlayerData = DarkRP.PlayerData
local Vars = DarkRP.Vars
local DEFAULT_KIND = "other"
local COUNTED_KIND = "props"
local EMPTY = {}

local SPAWNED_HOOKS = {
	{event = "PlayerSpawnedProp", kind = "props", entityIndex = 3},
	{event = "PlayerSpawnedRagdoll", kind = "ragdolls", entityIndex = 3},
	{event = "PlayerSpawnedEffect", kind = "effects", entityIndex = 3},
	{event = "PlayerSpawnedSENT", kind = "entities", entityIndex = 2},
	{event = "PlayerSpawnedSWEP", kind = "weapons", entityIndex = 2},
	{event = "PlayerSpawnedNPC", kind = "npcs", entityIndex = 2},
	{event = "PlayerSpawnedVehicle", kind = "vehicles", entityIndex = 2},
}

Ownership.owners = Ownership.owners or {}
Ownership.entities = Ownership.entities or {}
Ownership.names = Ownership.names or {}

function Ownership:PublishCount(steamId)
	local ply = PlayerData:GetOnline(steamId)

	if ply then
		Vars:Set(ply, "propCount", self:Count(steamId, COUNTED_KIND))
	end
end

function Ownership:ClearOwner(entity)
	local steamId = self.owners[entity]
	if not steamId then return false end

	local owned = self.entities[steamId]
	local counted = owned and owned[entity] == COUNTED_KIND

	self.owners[entity] = nil

	if owned then
		owned[entity] = nil
	end

	if counted then
		self:PublishCount(steamId)
	end

	return true
end

function Ownership:SetOwner(entity, owner, kind)
	local steamId = Util.SteamId64(owner)
	if not IsValid(entity) or not steamId then return false end

	local previousKind = self:GetKind(entity)

	self:ClearOwner(entity)
	self.owners[entity] = steamId
	self.entities[steamId] = self.entities[steamId] or {}
	self.entities[steamId][entity] = kind or previousKind or DEFAULT_KIND

	if isentity(owner) then
		self.names[steamId] = owner:Nick()
	end

	if self.entities[steamId][entity] == COUNTED_KIND then
		self:PublishCount(steamId)
	end

	Events:Emit("EntityOwnerChanged", entity, steamId)
	hook.Run("CPPIAssignOwnership", isentity(owner) and owner or PlayerData:GetOnline(steamId), entity, steamId)

	return true
end

function Ownership:GetOwner(entity)
	local steamId = self.owners[entity]
	if not steamId then return nil end

	return steamId, PlayerData:GetOnline(steamId)
end

function Ownership:GetKind(entity)
	local steamId = self.owners[entity]
	local owned = steamId and self.entities[steamId]

	return owned and owned[entity]
end

function Ownership:GetOwnerName(entity)
	local steamId, ply = self:GetOwner(entity)
	if not steamId then return nil end
	if ply then return ply:Nick() end

	return self.names[steamId] or steamId
end

function Ownership:NameOf(steamId)
	local ply = PlayerData:GetOnline(steamId)

	return ply and ply:Nick() or self.names[steamId] or steamId
end

function Ownership:IsOwner(ply, entity)
	return self.owners[entity] == ply:SteamID64()
end

function Ownership:GetEntities(identity, kind)
	local steamId = Util.SteamId64(identity)
	local list = {}

	for entity, entityKind in pairs(steamId and self.entities[steamId] or EMPTY) do
		if IsValid(entity) and (not kind or entityKind == kind) then
			list[#list + 1] = entity
		end
	end

	table.sort(list, function(left, right) return left:EntIndex() < right:EntIndex() end)

	return list
end

function Ownership:Count(identity, kind)
	return #self:GetEntities(identity, kind)
end

function Ownership:Summary(identity)
	local counts, summary = {}, {}

	for _, entity in ipairs(self:GetEntities(identity)) do
		local class = entity:GetClass()

		counts[class] = (counts[class] or 0) + 1
	end

	for class, count in SortedPairs(counts) do
		summary[#summary + 1] = {class = class, count = count}
	end

	return summary
end

function Ownership:Owners()
	local owners = {}

	for steamId, owned in pairs(self.entities) do
		if next(owned) ~= nil then
			owners[#owners + 1] = steamId
		end
	end

	table.sort(owners)

	return owners
end

for _, spawned in ipairs(SPAWNED_HOOKS) do
	MODULE:Hook(spawned.event, "claim-" .. spawned.kind, function(ply, ...)
		local entity = select(spawned.entityIndex - 1, ...)

		Ownership:SetOwner(entity, ply, spawned.kind)
		DPP:RegisterSpawn(ply, entity, spawned.kind)
	end)
end

MODULE:Hook("EntityRemoved", "forget-owner", function(entity)
	Ownership:ClearOwner(entity)
end)

Ownership.cleanupAdd = Ownership.cleanupAdd or cleanup.Add

function cleanup.Add(ply, kind, entity)
	if IsValid(ply) and IsValid(entity) and not Ownership.owners[entity] then
		Ownership:SetOwner(entity, ply, kind)
	end

	return Ownership.cleanupAdd(ply, kind, entity)
end

MODULE:OnUnload(function()
	cleanup.Add = Ownership.cleanupAdd
end)
