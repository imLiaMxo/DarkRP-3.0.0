local MODULE = DarkRP.Modules:Get("sandbox")
local Sandbox = DarkRP.Sandbox

local Ownership = DarkRP.Ownership
local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local TIMER_PREFIX = "cleanup-"

local function freeze(entity)
	local physics = entity:GetPhysicsObject()

	if IsValid(physics) then
		physics:EnableMotion(false)
	end
end

function Sandbox:ShouldCleanup(entity, steamId)
	if entity.darkrpPersistId then return false end

	return Events:Query("ShouldCleanupEntity", entity, steamId) ~= false
end

function Sandbox:Cleanup(identity, mode)
	local steamId = DarkRP.Util.SteamId64(identity)
	local affected = 0

	for _, entity in ipairs(Ownership:GetEntities(steamId)) do
		if self:ShouldCleanup(entity, steamId) then
			affected = affected + 1

			if mode == "freeze" then
				freeze(entity)
			else
				entity:Remove()
			end
		end
	end

	Events:Emit("PlayerEntitiesCleaned", steamId, affected, mode)

	return affected
end

function Sandbox:CleanupDisconnected()
	local affected = 0

	for _, steamId in ipairs(Ownership:Owners()) do
		if not PlayerData:HasSession(steamId) then
			affected = affected + self:Cleanup(steamId, "remove")
		end
	end

	return affected
end

function Sandbox:ScheduleCleanup(steamId)
	local delay = Config:Get("sandbox.cleanupDelay")
	if delay <= 0 or Ownership:Count(steamId) == 0 then return false end

	MODULE:Timer(TIMER_PREFIX .. steamId, delay, 1, function()
		if PlayerData:HasSession(steamId) then return end

		self:Cleanup(steamId, Config:Get("sandbox.cleanupMode"))
	end)

	return true
end

function Sandbox:CancelCleanup(steamId)
	MODULE:RemoveTimer(TIMER_PREFIX .. steamId)
end

MODULE:Hook("PlayerDisconnected", "schedule-cleanup", function(ply)
	Sandbox:ScheduleCleanup(ply:SteamID64())
end)

MODULE:Hook("PlayerInitialSpawn", "cancel-cleanup", function(ply)
	Sandbox:CancelCleanup(ply:SteamID64())
end)

MODULE:Command("cleanup", {
	description = "Remove every entity owned by a player.",
	permission = "sandbox.cleanup",
	args = {{name = "target", type = "steamid"}},
	run = function(actor, args)
		local owner = PlayerData:GetOnline(args.target)
		local affected = Sandbox:Cleanup(args.target, "remove")

		Events:Emit("Audit", "sandbox", "cleanup", {actor = actor, target = args.target, data = {entities = affected}})
		Commands:Reply(actor, "success", "sandbox.cleaned", affected, owner and owner:Nick() or args.target)
	end,
})

MODULE:Command("cleanupdisconnected", {
	description = "Remove the entities of every player who has left.",
	permission = "sandbox.cleanup",
	run = function(actor)
		local affected = Sandbox:CleanupDisconnected()

		Events:Emit("Audit", "sandbox", "cleanup_disconnected", {actor = actor, data = {entities = affected}})
		Commands:Reply(actor, "success", "sandbox.cleaned_disconnected", affected)
	end,
})
