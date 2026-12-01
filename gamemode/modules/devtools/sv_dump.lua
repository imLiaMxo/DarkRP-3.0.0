local MODULE = DarkRP.Modules:Get("devtools")
local Dev = DarkRP.Dev

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Config = DarkRP.Config
local Controller = DarkRP.Controller
local Permissions = DarkRP.Permissions
local Services = DarkRP.Services
local Commands = DarkRP.Commands
local Util = DarkRP.Util
local L = DarkRP.L
local VAR_ROW = "  %-18s %-11s %s"
local VAR_HEADER = "%-20s %-11s %-18s %s"
local ACCOUNT_ROW = "  %-10s %-22s %-13s %s%s"
local PAIR_ROW = "  %-22s %s"
local SCORE_FORMAT = "%.1f"
local FROZEN_SUFFIX = " (frozen)"
local PERMANENT = 0

local SUBJECTS = {}

local function describeSubject(subject)
	if subject == nil then return L("dev.none") end
	if not isentity(subject) then return tostring(subject) end
	if not IsValid(subject) then return L("dev.none") end
	if subject:IsPlayer() then return subject:Nick() .. " (" .. subject:SteamID64() .. ")" end

	return subject:GetClass()
end

local function visibility(definition)
	return L(definition.private and "dev.private" or "dev.public")
end

local function appendSession(lines, target)
	local playerData = Services:Get("PlayerData")
	local session = playerData and playerData:GetSession(target)

	if not session then
		lines[#lines + 1] = L("dev.dump_no_session")

		return
	end

	lines[#lines + 1] = L(
		"dev.dump_session",
		Dev:YesNo(session.loaded),
		Dev:YesNo(session.ready == true),
		Dev:YesNo(session.isNew == true),
		Util.FormatDuration(playerData:GetPlaytime(target))
	)
end

local function appendNet(lines, target)
	local state = Net.players[target]
	if not state then return end

	lines[#lines + 1] = L("dev.dump_net", Dev:YesNo(state.ready), string.format(SCORE_FORMAT, state.score))
end

local function appendAccess(lines, target)
	local record = Permissions:GetRecord(target)

	lines[#lines + 1] = L("dev.dump_group", Permissions:GetPrimaryGroup(target), Permissions:GetWeight(target))

	if not record then return end

	local groups, overrides = {}, {}
	local now = os.time()

	for groupId, expires in SortedPairs(record.groups) do
		local remaining = expires ~= PERMANENT and (" " .. Util.FormatDuration(expires - now)) or ""

		groups[#groups + 1] = groupId .. remaining
	end

	for node, override in SortedPairs(record.overrides) do
		overrides[#overrides + 1] = (override.allow and "+" or "-") .. node
	end

	lines[#lines + 1] = L("dev.dump_groups", Dev:JoinOrNone(groups))
	lines[#lines + 1] = L("dev.dump_overrides", Dev:JoinOrNone(overrides))
end

local function appendJob(lines, target)
	local jobs = Services:Get("Jobs")
	local job = jobs and jobs.Of and jobs:Of(target)
	if not job then return end

	lines[#lines + 1] = L("dev.dump_job", job.name, job.id)
end

local function appendVars(lines, target)
	local store = Vars.values[target:EntIndex()] or {}

	lines[#lines + 1] = L("dev.dump_vars")

	for name, definition in SortedPairs(Vars.definitions) do
		local value = store[name]

		if value == nil then
			value = definition.default
		end

		lines[#lines + 1] = string.format(VAR_ROW, name, visibility(definition), Dev:FormatValue(value))
	end
end

local function appendAccounts(lines, target)
	local economy, currency = Services:Get("Economy"), Services:Get("Currency")
	if not economy or not currency then return end

	lines[#lines + 1] = L("dev.dump_accounts")

	for _, account in ipairs(economy:GetAccounts(target)) do
		lines[#lines + 1] = string.format(
			ACCOUNT_ROW,
			account.type,
			account.name,
			economy:AccountNumber(account.id),
			currency:Format(account.balance),
			account.frozen and FROZEN_SUFFIX or ""
		)
	end
end

local function appendPairs(lines, phrase, values)
	if not values or next(values) == nil then return end

	lines[#lines + 1] = L(phrase)

	for name, value in SortedPairs(values) do
		lines[#lines + 1] = string.format(PAIR_ROW, tostring(name), Dev:FormatValue(value))
	end
end

local function ownerLabel(entity)
	local ownership = Services:Get("Ownership")
	if not ownership or not ownership.GetOwner then return L("dev.none") end

	return describeSubject(ownership:GetOwner(entity))
end

local function controllerLabel(entity)
	local task = Controller.tasks[entity]
	if not task then return L("dev.none") end

	return L("dev.dump_controller_task", task.interval)
end

function Dev:DumpPlayer(target)
	local steamName = target.SteamName and target:SteamName() or target:Nick()
	local teamIndex = target:Team()

	local lines = {
		L("dev.dump_player", target:Nick(), steamName, target:SteamID64(), target:UserID(), target:EntIndex()),
		L("dev.dump_state", self:YesNo(target:Alive()), target:Health(), target:Armor(), teamIndex, team.GetName(teamIndex)),
	}

	appendSession(lines, target)
	appendNet(lines, target)
	appendAccess(lines, target)
	appendJob(lines, target)
	appendVars(lines, target)
	appendAccounts(lines, target)

	return lines
end

function Dev:DumpEntity(entity)
	local lines = {
		L("dev.dump_entity", entity:GetClass(), entity:EntIndex(), entity:GetModel() or ""),
		L("dev.dump_position", tostring(entity:GetPos()), tostring(entity:GetAngles())),
		L("dev.dump_health", entity:Health(), entity:MapCreationID(), self:YesNo(entity.darkrpPersistId ~= nil)),
		L("dev.dump_owner", ownerLabel(entity), describeSubject(entity:GetOwner())),
		L("dev.dump_controller", controllerLabel(entity)),
	}

	appendPairs(lines, "dev.dump_datatable", entity.GetNetworkVars and entity:GetNetworkVars())
	appendPairs(lines, "dev.dump_networked", entity:GetNWVarTable())

	return lines
end

function Dev:DumpVars()
	local lines = {string.format(VAR_HEADER, L("dev.col_var"), L("dev.col_visibility"), L("dev.col_default"), L("dev.col_players"))}

	for name, definition in SortedPairs(Vars.definitions) do
		local holders = 0

		for _, store in pairs(Vars.values) do
			holders = holders + (store[name] ~= nil and 1 or 0)
		end

		lines[#lines + 1] = string.format(VAR_HEADER, name, visibility(definition), self:FormatValue(definition.default), holders)
	end

	return lines
end

function SUBJECTS.player(ply, args)
	local target = args.target or (IsValid(ply) and ply or nil)

	if not target then
		Commands:Reply(ply, "error", "dev.dump_target")

		return
	end

	Dev:Print(ply, Dev:DumpPlayer(target))
end

function SUBJECTS.entity(ply)
	if not IsValid(ply) then
		Commands:Reply(ply, "error", "commands.player_only")

		return
	end

	local entity = Util.EyeTrace(ply, Config:Get("dev.dumpRange")).Entity

	if not IsValid(entity) then
		Commands:Reply(ply, "error", "dev.dump_no_entity")

		return
	end

	Dev:Print(ply, Dev:DumpEntity(entity))
end

function SUBJECTS.vars(ply)
	Dev:Print(ply, Dev:DumpVars())
end

MODULE:Command("dump", {
	description = "Dump framework state: player [target], entity (the one you look at) or vars.",
	permission = "dev.console",
	args = {{name = "subject", type = "string"}, {name = "target", type = "player", optional = true}},
	run = function(ply, args)
		Dev:Dispatch(ply, SUBJECTS, args.subject, args)
	end,
})
