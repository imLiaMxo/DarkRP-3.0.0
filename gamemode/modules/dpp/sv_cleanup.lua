local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP
local Ownership = DarkRP.Ownership

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local TIMER_PREFIX = "cleanup-"
local OWN_KINDS = {props = true, ragdolls = true, effects = true}

local function freeze(entity)
	local physics = entity:GetPhysicsObject()

	if IsValid(physics) then
		physics:EnableMotion(false)
	end
end

function DPP:ShouldCleanup(entity, steamId)
	if entity.darkrpPersistId then return false end

	return Events:Query("ShouldCleanupEntity", entity, steamId) ~= false
end

function DPP:Cleanup(identity, mode, kinds)
	local steamId = Util.SteamId64(identity)
	local affected = 0

	for _, entity in ipairs(Ownership:GetEntities(steamId)) do
		local wanted = not kinds or kinds[Ownership:GetKind(entity)]

		if wanted and self:ShouldCleanup(entity, steamId) then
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

function DPP:CleanupDisconnected()
	local affected = 0

	for _, steamId in ipairs(Ownership:Owners()) do
		if not PlayerData:HasSession(steamId) then
			affected = affected + self:Cleanup(steamId, "remove")
		end
	end

	return affected
end

function DPP:ScheduleCleanup(ply)
	local steamId = ply:SteamID64()
	local delay = Config:Get("dpp.cleanupDelay")
	local exempt = not Config:Get("dpp.cleanupStaff") and Permissions:Has(ply, "dpp.cleanup")

	if delay <= 0 or exempt or Ownership:Count(steamId) == 0 then return false end

	MODULE:Timer(TIMER_PREFIX .. steamId, delay, 1, function()
		if PlayerData:HasSession(steamId) then return end

		self:Cleanup(steamId, Config:Get("dpp.cleanupMode"))
	end)

	return true
end

function DPP:CancelCleanup(steamId)
	MODULE:RemoveTimer(TIMER_PREFIX .. steamId)
end

function DPP:Overview()
	local owners = {}

	for _, steamId in ipairs(Ownership:Owners()) do
		owners[#owners + 1] = {
			steamId = steamId,
			name = Ownership:NameOf(steamId),
			count = Ownership:Count(steamId),
			online = PlayerData:HasSession(steamId),
		}
	end

	return owners
end

MODULE:Hook("PlayerDisconnected", "schedule-cleanup", function(ply)
	DPP:ScheduleCleanup(ply)
end)

MODULE:Hook("PlayerInitialSpawn", "cancel-cleanup", function(ply)
	DPP:CancelCleanup(ply:SteamID64())
end)

MODULE:Receive("dpp/overview-request", function(ply)
	if not Permissions:Has(ply, "dpp.cleanup") then return end

	Net:Send("dpp/overview", ply, DPP:Overview())
end)

MODULE:Receive("dpp/cleanup-own", function(ply)
	Commands:Reply(ply, "success", "dpp.cleaned_own", DPP:Cleanup(ply, "remove", OWN_KINDS))
end)

MODULE:Command("cleanup", {
	description = "Remove every entity owned by a player.",
	permission = "dpp.cleanup",
	args = {{name = "target", type = "steamid"}},
	run = function(actor, args)
		local affected = DPP:Cleanup(args.target, "remove")

		Events:Emit("Audit", "dpp", "cleanup", {actor = actor, target = args.target, data = {entities = affected}})
		Commands:Reply(actor, "success", "dpp.cleaned", affected, Ownership:NameOf(args.target))
	end,
})

MODULE:Command("cleanupdisconnected", {
	description = "Remove the entities of every player who has left.",
	permission = "dpp.cleanup",
	run = function(actor)
		local affected = DPP:CleanupDisconnected()

		Events:Emit("Audit", "dpp", "cleanup_disconnected", {actor = actor, data = {entities = affected}})
		Commands:Reply(actor, "success", "dpp.cleaned_disconnected", affected)
	end,
})

MODULE:Command("blockmodel", {
	description = "Add a model to the model list. Without a model, uses the entity you are looking at.",
	permission = "dpp.manage",
	audit = true,
	args = {{name = "model", type = "string", optional = true}},
	run = function(actor, args)
		local aimed = IsValid(actor) and actor:GetEyeTrace().Entity
		local model = args.model or (IsValid(aimed) and aimed:GetModel())
		local ok, normalized = DPP:SetModelListed(model, true)

		Commands:Reply(actor, ok and "success" or "error", ok and "dpp.model_listed" or "dpp.no_model", normalized)
	end,
})

MODULE:Command("unblockmodel", {
	description = "Remove a model from the model list.",
	permission = "dpp.manage",
	audit = true,
	args = {{name = "model", type = "string"}},
	run = function(actor, args)
		local ok, normalized = DPP:SetModelListed(args.model, false)

		Commands:Reply(actor, ok and "success" or "error", ok and "dpp.model_unlisted" or "dpp.no_model", normalized)
	end,
})
