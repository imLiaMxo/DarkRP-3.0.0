local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Config = DarkRP.Config
local Events = DarkRP.Events
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local Util = DarkRP.Util
local Database = DarkRP.Database
local CONTAINER_CLASS = "darkrp_container"
local STASH_CLASS = "darkrp_stash"
local WORLD_OWNER = "world"
local ENTITY_OWNER = "entity"

function Inventory:ReplyOpenFailure(ply, problem)
	if not problem then return end

	Commands:Reply(ply, "error", problem)
end

function Inventory:CreateContainerInventory(entity)
	local inventory = self:Create("container", ENTITY_OWNER, Util.FormatId(entity:EntIndex()), {
		persistent = false,
		entity = entity,
	})

	entity.inventory = inventory

	return inventory
end

function Inventory:AdoptPersistentContainer(entity)
	local ownerId = Util.FormatId(entity.darkrpPersistId)

	Database:Flush(function()
		self:LoadPersistentContainer(entity, ownerId)
	end)
end

function Inventory:LoadPersistentContainer(entity, ownerId)
	self:LoadOwner(WORLD_OWNER, ownerId, function(inventories)
		if not IsValid(entity) or not inventories then return end

		local stored = inventories[1]
		local current = entity.inventory

		if not stored then
			self:Rehome(current, WORLD_OWNER, ownerId, true)

			return
		end

		if current and current ~= stored then
			self:Delete(current)
		end

		stored.entity = entity
		entity.inventory = stored
	end)
end

function Inventory:ReleaseContainer(entity)
	local inventory = entity.inventory
	if not inventory or inventory.unloaded then return end

	entity.inventory = nil

	if inventory.persistent and entity.darkrpPersistId then
		self:Unload(inventory)

		return
	end

	if Config:Get("inventory.containerSpill") then
		self:SpillItems(inventory, entity:GetPos())
	end

	self:Delete(inventory)
end

function Inventory:CanOpenContainer(ply, entity)
	if not entity:GetLocked() then return true end
	if entity.ownerId == ply:SteamID64() or Permissions:Has(ply, "inventory.manage") then return true end

	return false
end

function Inventory:OpenContainer(ply, entity)
	local inventory = entity.inventory

	if not inventory or inventory.unloaded then return false, "inventory.not_found" end
	if not self:CanOpenContainer(ply, entity) then return false, "inventory.container_locked" end

	local allowed, reason = Events:Query("CanPlayerOpenContainer", ply, entity, inventory)
	if allowed == false then return false, reason or "inventory.blocked" end

	if self:IsViewer(ply, inventory) then
		self:SendSnapshot(ply, inventory)

		return true
	end

	self:AddViewer(ply, inventory, {anchor = entity})

	return true
end

function Inventory:SetContainerLocked(entity, locked)
	local inventory = entity.inventory

	entity:SetLocked(locked)

	if not inventory then return end

	for ply in pairs(inventory.viewers) do
		if IsValid(ply) and not self:CanOpenContainer(ply, entity) then
			self:RemoveViewer(ply, inventory)
		end
	end

	self:SyncLock(inventory)
end

function Inventory:ToggleContainerLock(ply, inventory)
	local entity = inventory.entity

	if not IsValid(entity) or entity:GetClass() ~= CONTAINER_CLASS then return false, "inventory.not_found" end

	local trusted = entity.ownerId == ply:SteamID64() or Permissions:Has(ply, "inventory.manage")

	if not trusted then return false, "inventory.container_not_owner" end

	self:SetContainerLocked(entity, not entity:GetLocked())

	return true, nil, entity:GetLocked()
end

function Inventory:GetStash(ply)
	return self:GetOwned("player", ply:SteamID64(), "stash")
end

function Inventory:OpenStash(ply, entity)
	local stash = self:GetStash(ply) or self:Create("stash", "player", ply:SteamID64())

	if self:IsViewer(ply, stash) then
		self:RemoveViewer(ply, stash)
	end

	self:AddViewer(ply, stash, {anchor = entity})

	return true
end

MODULE:On("WorldEntityPersisted", "persist-container", function(entity)
	if entity:GetClass() ~= CONTAINER_CLASS or not entity.inventory then return end

	Inventory:Rehome(entity.inventory, WORLD_OWNER, Util.FormatId(entity.darkrpPersistId), true)
end)

MODULE:On("WorldEntityRestored", "restore-container", function(entity)
	if entity:GetClass() ~= CONTAINER_CLASS then return end

	Inventory:AdoptPersistentContainer(entity)
end)

MODULE:On("Loaded", "register-placeables", function()
	local world = DarkRP.Services:Get("World")
	if not world then return end

	world:RegisterPlaceable(CONTAINER_CLASS, {name = "inventory.container_label"})
	world:RegisterPlaceable(STASH_CLASS, {name = "inventory.stash_label"})
end)
