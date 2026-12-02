local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local PlayerData = DarkRP.PlayerData

function Inventory:EnsurePlayerInventories(steamId)
	if not self:GetOwned("player", steamId, "player") then
		self:Create("player", "player", steamId)
	end
end

function Inventory:OpenOwn(ply)
	local inventory = self:GetPlayerInventory(ply)
	if not inventory then return end

	self:AddViewer(ply, inventory)
	self:SyncBags(ply)

	if #inventory.waiting > 0 then
		DarkRP.Commands:Reply(ply, "warning", "inventory.waiting", #inventory.waiting)
	end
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
	Inventory:PutAwayAll(ply, true)
	Inventory:CloseAll(ply)
end)

MODULE:On("PlayerDataUnloaded", "unload-inventories", function(steamId)
	if PlayerData:HasSession(steamId) then return end

	Inventory:UnloadOwner("player", steamId)
end)
