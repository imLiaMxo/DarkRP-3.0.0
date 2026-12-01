local MODULE = DarkRP.Modules:Get("sandbox")
local Sandbox = DarkRP.Sandbox

local Ownership = DarkRP.Ownership
local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local SPAWN_NODES = Sandbox.SPAWN_NODES
local DENIAL_NOTICE_INTERVAL = 1
local WILDCARD = "*"

local blockedModels = {}
local blockedEntities = {exact = {}, prefixes = {}}

Sandbox.spawnCooldowns = Sandbox.spawnCooldowns or Util.Cooldown(0)
Sandbox.denialNotices = Sandbox.denialNotices or Util.Cooldown(DENIAL_NOTICE_INTERVAL)

function Sandbox:NormalizeModel(model)
	local normalized = string.lower(string.gsub(model or "", "\\", "/"))

	return (string.gsub(normalized, "/+", "/"))
end

function Sandbox:IsModelBlocked(model)
	return blockedModels[self:NormalizeModel(model)] == true
end

function Sandbox:IsEntityBlocked(class)
	local lowered = string.lower(class)

	if blockedEntities.exact[lowered] then return true end

	for _, prefix in ipairs(blockedEntities.prefixes) do
		if string.sub(lowered, 1, #prefix) == prefix then return true end
	end

	return false
end

function Sandbox:GetPropLimit(ply)
	local override = Config:Get("sandbox.groupPropLimits")[Permissions:GetPrimaryGroup(ply)]
	if isnumber(override) then return override end

	return Config:Get("sandbox.propLimit")
end

function Sandbox:Deny(ply, problem, ...)
	if self.denialNotices:Try(ply) then
		Commands:Reply(ply, "error", problem, ...)
	end

	return false
end

function Sandbox:CanSpawn(ply, kind, identifier)
	if not PlayerData:IsLoaded(ply) then return false, "core.not_ready" end
	if not Permissions:Has(ply, SPAWN_NODES[kind]) then return false, "sandbox.no_spawn_permission" end

	local allowed, reason = Events:Query("CanPlayerSpawn", ply, kind, identifier)
	if allowed == false then return false, reason or "sandbox.no_spawn_permission" end

	return true
end

function Sandbox:ModelProblem(ply, kind, model)
	if self:IsModelBlocked(model) then return "sandbox.model_blocked" end
	if kind ~= "props" or Permissions:Has(ply, "sandbox.limits.bypass") then return nil end

	local limit = self:GetPropLimit(ply)

	if limit > 0 and Ownership:Count(ply, "props") >= limit then return "sandbox.prop_limit", limit end
end

function Sandbox:EntityProblem(ply, class)
	if not self:IsEntityBlocked(class) or Permissions:Has(ply, "sandbox.spawn.restricted") then return nil end

	return "sandbox.entity_blocked"
end

function Sandbox:ConsumeCooldown(ply)
	if Permissions:Has(ply, "sandbox.limits.bypass") then return true end

	return self.spawnCooldowns:Try(ply, Config:Get("sandbox.spawnCooldown"))
end

function Sandbox:CheckSpawn(ply, kind, identifier, problemFor)
	local allowed, problem, detail = self:CanSpawn(ply, kind, identifier)

	if allowed and problemFor then
		problem, detail = problemFor(self, ply, kind, identifier)
		allowed = problem == nil
	end

	if not allowed then return self:Deny(ply, problem, detail) end
	if not self:ConsumeCooldown(ply) then return self:Deny(ply, "sandbox.spawn_cooldown") end

	return true
end

local function entityProblem(self, ply, _, class)
	return self:EntityProblem(ply, class)
end

MODULE:Hook("PlayerSpawnProp", "restrict-props", function(ply, model)
	if not Sandbox:CheckSpawn(ply, "props", model, Sandbox.ModelProblem) then return false end
end)

MODULE:Hook("PlayerSpawnRagdoll", "restrict-ragdolls", function(ply, model)
	if not Sandbox:CheckSpawn(ply, "ragdolls", model, Sandbox.ModelProblem) then return false end
end)

MODULE:Hook("PlayerSpawnEffect", "restrict-effects", function(ply, model)
	if not Sandbox:CheckSpawn(ply, "effects", model, Sandbox.ModelProblem) then return false end
end)

MODULE:Hook("PlayerSpawnSENT", "restrict-entities", function(ply, class)
	if not Sandbox:CheckSpawn(ply, "entities", class, entityProblem) then return false end
end)

MODULE:Hook("PlayerSpawnSWEP", "restrict-weapons", function(ply, class)
	if not Sandbox:CheckSpawn(ply, "weapons", class, entityProblem) then return false end
end)

MODULE:Hook("PlayerGiveSWEP", "restrict-given-weapons", function(ply, class)
	if not Sandbox:CheckSpawn(ply, "weapons", class, entityProblem) then return false end
end)

MODULE:Hook("PlayerSpawnNPC", "restrict-npcs", function(ply, class)
	if not Sandbox:CheckSpawn(ply, "npcs", class) then return false end
end)

MODULE:Hook("PlayerSpawnVehicle", "restrict-vehicles", function(ply, model, name)
	if not Sandbox:CheckSpawn(ply, "vehicles", name or model) then return false end
end)

Config:Bind("sandbox.blockedModels", "sandbox/blocked-models", function(models)
	blockedModels = {}

	for _, model in ipairs(models) do
		blockedModels[Sandbox:NormalizeModel(model)] = true
	end
end)

Config:Bind("sandbox.blockedEntities", "sandbox/blocked-entities", function(classes)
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
