local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP
local Ownership = DarkRP.Ownership

local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local Vars = DarkRP.Vars
local SPAWN_NODES = DPP.SPAWN_NODES
local NOTICE_INTERVAL = 1
local WILDCARD = "*"

local listedModels = {}
local blockedEntities = {exact = {}, prefixes = {}}

DPP.spawnCooldowns = DPP.spawnCooldowns or Util.Cooldown(0)
DPP.notices = DPP.notices or Util.Cooldown(NOTICE_INTERVAL)

function DPP:NormalizeModel(model)
	local normalized = string.lower(string.gsub(model or "", "\\", "/"))

	return (string.gsub(normalized, "/+", "/"))
end

function DPP:IsModelBlocked(model)
	local listed = listedModels[self:NormalizeModel(model)] == true

	if Config:Get("dpp.modelWhitelist") then return not listed end

	return listed
end

function DPP:IsEntityBlocked(class)
	local lowered = string.lower(class)

	if blockedEntities.exact[lowered] then return true end

	for _, prefix in ipairs(blockedEntities.prefixes) do
		if string.sub(lowered, 1, #prefix) == prefix then return true end
	end

	return false
end

function DPP:GetPropLimit(ply)
	local override = Config:Get("dpp.groupPropLimits")[Permissions:GetPrimaryGroup(ply)]
	if isnumber(override) then return override end

	return Config:Get("dpp.propLimit")
end

function DPP:PublishLimit(ply)
	Vars:Set(ply, "propLimit", self:GetPropLimit(ply))
end

function DPP:PublishLimits()
	for _, ply in player.Iterator() do
		if PlayerData:IsLoaded(ply) then
			self:PublishLimit(ply)
		end
	end
end

function DPP:Deny(ply, problem, ...)
	if self.notices:Try(ply) then
		Commands:Reply(ply, "error", problem, ...)
	end

	return false
end

function DPP:Hint(ply, phrase, ...)
	if self.notices:Try(ply) then
		Commands:Reply(ply, "info", phrase, ...)
	end
end

function DPP:CanSpawn(ply, kind, identifier)
	if not PlayerData:IsLoaded(ply) then return false, "core.not_ready" end
	if not Permissions:Has(ply, SPAWN_NODES[kind]) then return false, "dpp.no_spawn_permission" end

	local allowed, reason = Events:Query("CanPlayerSpawn", ply, kind, identifier)
	if allowed == false then return false, reason or "dpp.no_spawn_permission" end

	return true
end

function DPP:ModelProblem(ply, kind, model)
	if self:IsModelBlocked(model) then return "dpp.model_blocked" end
	if kind ~= "props" or Permissions:Has(ply, "dpp.limits.bypass") then return nil end

	local limit = self:GetPropLimit(ply)

	if limit > 0 and Ownership:Count(ply, "props") >= limit then return "dpp.prop_limit", limit end
end

function DPP:EntityProblem(ply, class)
	if not self:IsEntityBlocked(class) or Permissions:Has(ply, "dpp.spawn.restricted") then return nil end

	return "dpp.entity_blocked"
end

function DPP:ConsumeCooldown(ply)
	if Permissions:Has(ply, "dpp.limits.bypass") then return true end

	return self.spawnCooldowns:Try(ply, Config:Get("dpp.spawnCooldown"))
end

function DPP:CheckSpawn(ply, kind, identifier, problemFor)
	local allowed, problem, detail = self:CanSpawn(ply, kind, identifier)

	if allowed and problemFor then
		problem, detail = problemFor(self, ply, kind, identifier)
		allowed = problem == nil
	end

	if not allowed then return self:Deny(ply, problem, detail) end
	if not self:ConsumeCooldown(ply) then return self:Deny(ply, "dpp.spawn_cooldown") end

	return true
end

function DPP:SetModelListed(model, listed)
	local normalized = self:NormalizeModel(model)
	local models = {}

	if normalized == "" then return false end

	for _, existing in ipairs(Config:Get("dpp.blockedModels")) do
		if self:NormalizeModel(existing) ~= normalized then
			models[#models + 1] = existing
		end
	end

	if listed then
		models[#models + 1] = normalized
	end

	table.sort(models)
	Config:Set("dpp.blockedModels", models, {persist = true})

	return true, normalized
end

local function entityProblem(self, ply, _, class)
	return self:EntityProblem(ply, class)
end

MODULE:Hook("PlayerSpawnProp", "restrict-props", function(ply, model)
	if not DPP:CheckSpawn(ply, "props", model, DPP.ModelProblem) then return false end
end)

MODULE:Hook("PlayerSpawnRagdoll", "restrict-ragdolls", function(ply, model)
	if not DPP:CheckSpawn(ply, "ragdolls", model, DPP.ModelProblem) then return false end
end)

MODULE:Hook("PlayerSpawnEffect", "restrict-effects", function(ply, model)
	if not DPP:CheckSpawn(ply, "effects", model, DPP.ModelProblem) then return false end
end)

MODULE:Hook("PlayerSpawnSENT", "restrict-entities", function(ply, class)
	if not DPP:CheckSpawn(ply, "entities", class, entityProblem) then return false end
end)

MODULE:Hook("PlayerSpawnSWEP", "restrict-weapons", function(ply, class)
	if not DPP:CheckSpawn(ply, "weapons", class, entityProblem) then return false end
end)

MODULE:Hook("PlayerGiveSWEP", "restrict-given-weapons", function(ply, class)
	if not DPP:CheckSpawn(ply, "weapons", class, entityProblem) then return false end
end)

MODULE:Hook("PlayerSpawnNPC", "restrict-npcs", function(ply, class)
	if not DPP:CheckSpawn(ply, "npcs", class) then return false end
end)

MODULE:Hook("PlayerSpawnVehicle", "restrict-vehicles", function(ply, model, name)
	if not DPP:CheckSpawn(ply, "vehicles", name or model) then return false end
end)

MODULE:On("PlayerReady", "publish-prop-limit", function(ply)
	DPP:PublishLimit(ply)
	Ownership:PublishCount(ply:SteamID64())
end)

MODULE:On("PlayerGroupChanged", "publish-prop-limit", function(ply)
	DPP:PublishLimit(ply)
end)

Config:Watch("dpp.propLimit", "dpp/prop-limit", function() DPP:PublishLimits() end)
Config:Watch("dpp.groupPropLimits", "dpp/group-prop-limits", function() DPP:PublishLimits() end)

Config:Bind("dpp.blockedModels", "dpp/blocked-models", function(models)
	listedModels = {}

	for _, model in ipairs(models) do
		listedModels[DPP:NormalizeModel(model)] = true
	end
end)

Config:Bind("dpp.blockedEntities", "dpp/blocked-entities", function(classes)
	blockedEntities = {exact = {}, prefixes = {}}

	for _, class in ipairs(classes) do
		local lowered = string.lower(class)

		if string.sub(lowered, -1) == WILDCARD then
			table.insert(blockedEntities.prefixes, string.sub(lowered, 1, -2))
		else
			blockedEntities.exact[lowered] = true
		end
	end
end)
