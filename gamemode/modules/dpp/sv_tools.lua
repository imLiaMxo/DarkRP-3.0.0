local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP

local Events = DarkRP.Events
local Config = DarkRP.Config
local Permissions = DarkRP.Permissions
local DUPLICATORS = {duplicator = true, adv_duplicator = true, advdupe2 = true}
local WEAPON_PREFIX = "weapon_"
local EMPTY = {}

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

local function isWeapon(class)
	return string.sub(class, 1, #WEAPON_PREFIX) == WEAPON_PREFIX or weapons.GetStored(class) ~= nil
end

function DPP:IsToolRestricted(tool)
	local lowered = string.lower(tool or "")

	if blockedTools[lowered] then return true end

	return allowlistActive and not allowedTools[lowered]
end

function DPP:CanUseTool(ply, tool)
	if not Permissions:Has(ply, "dpp.tools") then return false, "dpp.no_tool_permission" end

	if self:IsToolRestricted(tool) and not Permissions:Has(ply, "dpp.tools.restricted") then
		return false, "dpp.tool_restricted", tool
	end

	local allowed, reason = Events:Query("CanPlayerUseTool", ply, tool)
	if allowed == false then return false, reason or "dpp.no_tool_permission" end

	return true
end

function DPP:PendingDupe(ply)
	local stock = ply.CurrentDupe and ply.CurrentDupe.Entities
	local advanced = ply.AdvDupe2 and ply.AdvDupe2.Entities

	return stock or advanced or EMPTY
end

function DPP:DupeEntryProblem(ply, entry)
	local class = isstring(entry.Class) and string.lower(entry.Class) or ""

	if self:IsEntityBlocked(class) and not Permissions:Has(ply, "dpp.spawn.restricted") then return "dpp.dupe_blocked", class end
	if isstring(entry.Model) and self:IsModelBlocked(entry.Model) then return "dpp.dupe_blocked", entry.Model end
	if not Config:Get("dpp.dupeWeapons") and isWeapon(class) then return "dpp.dupe_weapons" end
end

function DPP:DupeProblem(ply, tool)
	if not DUPLICATORS[string.lower(tool or "")] then return nil end

	for _, entry in pairs(self:PendingDupe(ply)) do
		local problem, detail = self:DupeEntryProblem(ply, istable(entry) and entry or EMPTY)

		if problem then return problem, detail end
	end
end

MODULE:Hook("CanTool", "restrict-tools", function(ply, trace, tool)
	local allowed, problem, detail = DPP:CanUseTool(ply, tool)

	if not allowed then return DPP:Deny(ply, problem, detail) end

	problem, detail = DPP:DupeProblem(ply, tool)

	if problem then return DPP:Deny(ply, problem, detail) end

	local entity = trace.Entity

	if not DPP:CanTouch(ply, entity, "tool") or not DPP:CanTouchContraption(ply, entity, "tool") then
		return DPP:Deny(ply, "dpp.not_yours")
	end

	DPP:Unghost(entity)
end)

Config:Bind("dpp.blockedTools", "dpp/blocked-tools", function(tools)
	blockedTools = toSet(tools)
end)

Config:Bind("dpp.allowedTools", "dpp/allowed-tools", function(tools)
	allowedTools = toSet(tools)
	allowlistActive = #tools > 0
end)
