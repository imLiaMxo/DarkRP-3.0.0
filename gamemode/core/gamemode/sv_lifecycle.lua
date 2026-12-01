local Config = DarkRP.Config

local Net = DarkRP.Net
local Events = DarkRP.Events
local Database = DarkRP.Database
local Controller = DarkRP.Controller
local MILLISECONDS = 1000

local readyClients = setmetatable({}, {__mode = "k"})

Config:Bind("net.violationKickScore", "core/net-kick", function(score)
	Net.kickScore = score
end)

Config:Bind("database.flushInterval", "core/database-interval", function(seconds)
	Database:SetFlushInterval(seconds)
end)

Config:Bind("database.flushThreshold", "core/database-threshold", function(threshold)
	Database.flushThreshold = threshold
end)

Config:Bind("database.slowQueryMs", "core/database-slow", function(threshold)
	Database.slowQuery = threshold / MILLISECONDS
end)

Config:Bind("controller.budgetMs", "core/controller-budget", function(budget)
	Controller.budget = budget / MILLISECONDS
end)

Config:Bind("core.language", "core/language", function(language)
	DarkRP.Lang:SetActive(language)
end)

Net:Receive("core/ready", function(ply)
	if readyClients[ply] then return end

	readyClients[ply] = true
	Events:Emit("PlayerClientReady", ply)
end)

hook.Add("Initialize", "darkrp/core/connect-database", function()
	Database:Connect()
end)

hook.Add("ShutDown", "darkrp/core/announce-shutdown", function()
	Events:Emit("ServerShutdown")
end)
