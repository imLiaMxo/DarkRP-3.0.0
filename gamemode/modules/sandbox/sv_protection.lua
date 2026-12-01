local MODULE = DarkRP.Modules:Get("sandbox")
local Sandbox = DarkRP.Sandbox

local Ownership = DarkRP.Ownership
local Events = DarkRP.Events
local Config = DarkRP.Config
local Permissions = DarkRP.Permissions

local blockedTools = {}
local allowedTools = {}
local allowlistActive = false

local function toSet(list)
	local set = {}

	for _, name in ipairs(list) do
		set[string.lower(name)] = true
	end

	return set
end

function Sandbox:IsProtectionEnabled()
	return Config:Get("sandbox.protection")
end

function Sandbox:IsToolRestricted(tool)
	local lowered = string.lower(tool or "")

	if blockedTools[lowered] then return true end

	return allowlistActive and not allowedTools[lowered]
end

function Sandbox:CanUseTool(ply, tool)
	if not Permissions:Has(ply, "sandbox.tools") then return false, "sandbox.no_tool_permission" end

	if self:IsToolRestricted(tool) and not Permissions:Has(ply, "sandbox.tools.restricted") then
		return false, "sandbox.tool_restricted", tool
	end

	local allowed, reason = Events:Query("CanPlayerUseTool", ply, tool)
	if allowed == false then return false, reason or "sandbox.no_tool_permission" end

	return true
end

function Sandbox:CanTouchPlayer(ply, target)
	return Permissions:Has(ply, "sandbox.touch.players") and Permissions:CanTarget(ply, target)
end

function Sandbox:CanTouchUnowned(ply, entity, action)
	if entity:CreatedByMap() then
		if not Config:Get("sandbox.protectMapEntities") then return true end

		return Permissions:Has(ply, "sandbox.touch.world")
	end

	if action == "gravgun" then return true end

	return Permissions:Has(ply, "sandbox.touch.others")
end

function Sandbox:CanTouch(ply, entity, action)
	if not IsValid(entity) then return true end

	local verdict = Events:Query("CanPlayerTouch", ply, entity, action)
	if verdict ~= nil then return verdict end

	if entity:IsPlayer() then return self:CanTouchPlayer(ply, entity) end

	local steamId = Ownership.owners[entity]

	if not steamId then return self:CanTouchUnowned(ply, entity, action) end
	if steamId == ply:SteamID64() then return true end

	return Permissions:Has(ply, "sandbox.touch.others")
end

local function guard(action)
	return function(ply, entity)
		if not Sandbox:IsProtectionEnabled() then return end
		if not Sandbox:CanTouch(ply, entity, action) then return false end
	end
end

MODULE:Hook("PhysgunPickup", "protect-physgun", function(ply, entity)
	if not Sandbox:IsProtectionEnabled() then return end
	if entity:IsPlayer() then return Sandbox:CanTouchPlayer(ply, entity) end
	if not Sandbox:CanTouch(ply, entity, "physgun") then return false end
end)

MODULE:Hook("GravGunPunt", "protect-gravgun-punt", guard("gravgun"))
MODULE:Hook("GravGunPickupAllowed", "protect-gravgun-pickup", guard("gravgun"))
MODULE:Hook("CanPlayerUnfreeze", "protect-unfreeze", guard("unfreeze"))
MODULE:Hook("AllowPlayerPickup", "protect-carrying", guard("gravgun"))

MODULE:Hook("CanDrive", "protect-drive", function(ply, entity)
	if not Permissions:Has(ply, "sandbox.drive") then return false end
	if Sandbox:IsProtectionEnabled() and not Sandbox:CanTouch(ply, entity, "drive") then return false end
end)

local function propertyAllowed(ply, property)
	if Permissions:Has(ply, "sandbox.properties.restricted") then return true end

	for _, allowed in ipairs(Config:Get("sandbox.allowedProperties")) do
		if allowed == property then return true end
	end

	return false
end

MODULE:Hook("CanProperty", "protect-properties", function(ply, property, entity)
	if not propertyAllowed(ply, property) then return false end
	if not Sandbox:IsProtectionEnabled() then return end
	if not Sandbox:CanTouch(ply, entity, "property") then return false end
end)

MODULE:Hook("CanEditVariable", "protect-variables", function(entity, ply)
	if not Sandbox:IsProtectionEnabled() then return end
	if not Sandbox:CanTouch(ply, entity, "property") then return false end
end)

MODULE:Hook("OnPhysgunReload", "protect-physgun-reload", function(_, ply)
	if not Sandbox:IsProtectionEnabled() then return end
	if not Sandbox:CanTouch(ply, ply:GetEyeTrace().Entity, "unfreeze") then return false end
end)

MODULE:Hook("CanTool", "restrict-tools", function(ply, trace, tool)
	local allowed, problem, detail = Sandbox:CanUseTool(ply, tool)

	if not allowed then return Sandbox:Deny(ply, problem, detail) end
	if not Sandbox:IsProtectionEnabled() then return end
	if not Sandbox:CanTouch(ply, trace.Entity, "tool") then return Sandbox:Deny(ply, "sandbox.not_yours") end
end)

Config:Bind("sandbox.blockedTools", "sandbox/blocked-tools", function(tools)
	blockedTools = toSet(tools)
end)

Config:Bind("sandbox.allowedTools", "sandbox/allowed-tools", function(tools)
	allowedTools = toSet(tools)
	allowlistActive = #tools > 0
end)
