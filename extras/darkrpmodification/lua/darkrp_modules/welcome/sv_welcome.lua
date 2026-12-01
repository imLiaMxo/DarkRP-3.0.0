local MODULE = DarkRP.Modules:Get("welcome")

local Config = DarkRP.Config
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local GREETED_KEY = "welcome_greeted"

local function giveStarterKit(ply)
	local inventory = DarkRP.Services:Get("Inventory")
	if not inventory then return end

	for itemId, amount in pairs(Config:Get("welcome.starterItems")) do
		inventory:Give(ply, itemId, amount, {reason = "starter_kit"})
	end
end

MODULE:On("PlayerReady", "greet", function(ply)
	if PlayerData:Get(ply, GREETED_KEY) then
		Commands:Reply(ply, "info", "welcome.back", ply:Nick())

		return
	end

	PlayerData:Set(ply, GREETED_KEY, true)
	giveStarterKit(ply)
	Commands:Reply(ply, "success", "welcome.first", ply:Nick())
end)
