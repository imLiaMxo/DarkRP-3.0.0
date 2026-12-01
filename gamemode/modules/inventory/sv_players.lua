local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local PlayerData = DarkRP.PlayerData

function Inventory:EnsurePlayerInventories(steamId)
	if not self:GetOwned("player", steamId, "player") then
		self:Create("player", "player", steamId)
	end

	if not self:GetOwned("player", steamId, "equipment") then
		self:Create("equipment", "player", steamId)
	end
end

function Inventory:OpenOwn(ply)
	local inventory, equipment = self:GetPlayerInventory(ply), self:GetEquipment(ply)

	if not inventory or not equipment then return end

	self:AddViewer(ply, inventory)
	self:AddViewer(ply, equipment)
end

PlayerData:RegisterLoader("inventory", function(ply, steamId, done)
	Inventory:LoadOwner("player", steamId, function(inventories)
		if not inventories or not IsValid(ply) then
			done(false)

			return
		end

		Inventory:EnsurePlayerInventories(steamId)
		done(true)
	end)
end)

MODULE:On("PlayerReady", "open-own-inventories", function(ply)
	Inventory:OpenOwn(ply)
end)

MODULE:On("PlayerDataUnloading", "close-inventories", function(ply)
	Inventory:CaptureClips(ply)

	for _, item in ipairs(Inventory:EquippedItems(ply)) do
		item.givenWeapon = nil
	end

	Inventory:CloseAll(ply)
end)

MODULE:On("PlayerDataUnloaded", "unload-inventories", function(steamId)
	if PlayerData:HasSession(steamId) then return end

	Inventory:UnloadOwner("player", steamId)
end)
