local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local Net = DarkRP.Net
local Util = DarkRP.Util
local Services = DarkRP.Services
local Permissions = DarkRP.Permissions
local PlayerData = DarkRP.PlayerData
local team = team
local PERMANENT = 0

local SECTIONS = {
	identity = {node = "admin.investigate"},
	punishments = {node = "admin.investigate"},
	access = {node = "admin.inspect.access"},
	economy = {node = "admin.inspect.economy", service = "Economy"},
	inventory = {node = "admin.inspect.items", service = "Inventory"},
	entities = {node = "admin.inspect.entities", service = "Ownership"},
}

Admin.SECTIONS = SECTIONS

local function jobName(ply)
	local jobs = Services:Get("Jobs")
	local job = jobs and jobs:Of(ply)

	return job and job.name or team.GetName(ply:Team())
end

local function onlineIdentity(ply)
	local profile = PlayerData:GetProfile(ply)

	return {
		name = ply:SteamName(),
		rpName = ply:Nick(),
		firstSeen = profile.first_seen,
		lastSeen = os.time(),
		playtime = PlayerData:GetPlaytime(ply),
		job = jobName(ply),
		group = Permissions:GetPrimaryGroup(ply),
	}
end

local function storedIdentity(profile)
	if not profile then return nil end

	return {
		name = profile.name,
		rpName = profile.rp_name or "",
		firstSeen = profile.first_seen,
		lastSeen = profile.last_seen,
		playtime = profile.playtime,
		job = "",
		group = "",
	}
end

function SECTIONS.identity.gather(steamId, report, done)
	local ply = PlayerData:GetOnline(steamId)

	if ply and PlayerData:IsLoaded(ply) then
		report.online = true
		report.identity = onlineIdentity(ply)
		done()

		return
	end

	PlayerData:Lookup(steamId, function(profile)
		report.identity = storedIdentity(profile)
		done()
	end)
end

function SECTIONS.punishments.gather(steamId, report, done)
	Admin:History(steamId, function(punishments)
		report.punishments = punishments
		done()
	end)
end

function SECTIONS.access.gather(steamId, report, done)
	Permissions:Describe(steamId, function(record)
		local groups, overrides = {}, {}

		for groupId, expires in SortedPairs(record.groups) do
			groups[#groups + 1] = {id = groupId, expires = expires}
		end

		for node, override in SortedPairs(record.overrides) do
			overrides[#overrides + 1] = {node = node, allow = override.allow, expires = override.expires}
		end

		report.access = {groups = groups, overrides = overrides}
		done()
	end)
end

function SECTIONS.economy.gather(steamId, report, done)
	Services:Get("Economy"):Inspect(steamId, function(result)
		report.economy = result
		done()
	end)
end

function SECTIONS.inventory.gather(steamId, report, done)
	local inventory = Services:Get("Inventory")

	if not inventory.Inspect then
		done()

		return
	end

	inventory:Inspect(steamId, function(result)
		report.inventory = result
		done()
	end)
end

function SECTIONS.entities.gather(steamId, report, done)
	report.entities = Services:Get("Ownership"):Summary(steamId)
	done()
end

function Admin:AllowedSections(actor)
	local allowed = {}

	for name, section in pairs(SECTIONS) do
		allowed[name] = not IsValid(actor) or Permissions:Has(actor, section.node)
	end

	return allowed
end

function Admin:Investigate(target, callback, sections)
	local steamId = Util.SteamId64(target)

	if not steamId then
		callback(nil)

		return
	end

	local report = {steamId = steamId, online = false}
	local tasks = {}

	for name, section in SortedPairs(SECTIONS) do
		local wanted = not sections or sections[name]
		local available = not section.service or Services:Get(section.service) ~= nil

		if wanted and available then
			tasks[#tasks + 1] = function(finish) section.gather(steamId, report, finish) end
		end
	end

	Util.Parallel(tasks, function() callback(report) end)
end

local function sendChunked(message, actor, steamId, list, size)
	local total = math.max(math.ceil(#list / size), 1)

	for chunk = 1, total do
		local slice = {}

		for index = (chunk - 1) * size + 1, math.min(chunk * size, #list) do
			slice[#slice + 1] = list[index]
		end

		Net:Send(message, actor, steamId, chunk, chunk == total, slice)
	end
end

local function accountNumber(economy, id)
	if not id then return "" end

	return economy:AccountNumber(id)
end

local function punishmentRecords(punishments)
	local records = {}

	for i, punishment in ipairs(punishments) do
		records[i] = {
			id = punishment.id,
			kind = punishment.kind,
			reason = punishment.reason,
			actor = punishment.actor or "",
			createdAt = punishment.createdAt,
			expiresAt = punishment.expiresAt,
			revokedAt = punishment.revokedAt,
			revokedBy = punishment.revokedBy or "",
		}
	end

	return records
end

Admin.PunishmentRecords = punishmentRecords

local function sendEconomy(actor, steamId, result)
	local economy = Services:Get("Economy")
	local accounts, ledger = {}, {}

	for i, account in ipairs(result.accounts) do
		accounts[i] = {
			number = economy:AccountNumber(account.id),
			type = account.type,
			name = account.name,
			balance = account.balance,
			frozen = account.frozen == true,
		}
	end

	for i, row in ipairs(result.recent) do
		ledger[i] = {
			time = row.created_at,
			from = accountNumber(economy, row.from_account),
			to = accountNumber(economy, row.to_account),
			amount = row.amount,
			reason = row.reason,
		}
	end

	Net:Send("admin/inv-accounts", actor, steamId, accounts)
	sendChunked("admin/inv-ledger", actor, steamId, ledger, Admin.LEDGER_CHUNK)
end

local function sendInventory(actor, steamId, result)
	local items = {}

	for _, inventory in ipairs(result.inventories) do
		for _, item in ipairs(inventory.items) do
			items[#items + 1] = {
				inventory = inventory.type,
				slot = item.slot or 0,
				item = item.item,
				amount = item.amount or 1,
				durability = item.durability or 0,
				serial = item.serial or "",
			}
		end
	end

	sendChunked("admin/inv-items", actor, steamId, items, Admin.ITEM_CHUNK)
end

local function sendEntities(actor, steamId, summary)
	local classes = {}

	for index = 1, math.min(#summary, Admin.MAX_CLASSES) do
		classes[index] = summary[index]
	end

	Net:Send("admin/inv-entities", actor, steamId, classes)
end

local function sendAccess(actor, steamId, access)
	local overrides = {}

	for index = 1, math.min(#access.overrides, Admin.MAX_OVERRIDES) do
		overrides[index] = access.overrides[index]
	end

	Net:Send("admin/inv-access", actor, steamId, access.groups, overrides)
end

local function sendIdentity(actor, report)
	local identity = report.identity or {}

	Net:Send(
		"admin/inv-identity",
		actor,
		report.steamId,
		report.online,
		identity.name or "",
		identity.rpName or "",
		identity.firstSeen or PERMANENT,
		identity.lastSeen or PERMANENT,
		identity.playtime or PERMANENT,
		identity.job or "",
		identity.group or ""
	)
end

function Admin:SendReport(actor, report)
	local steamId = report.steamId

	sendIdentity(actor, report)

	if report.access then
		sendAccess(actor, steamId, report.access)
	end

	if report.punishments then
		sendChunked("admin/inv-punishments", actor, steamId, punishmentRecords(report.punishments), self.PUNISHMENT_CHUNK)
	end

	if report.economy then
		sendEconomy(actor, steamId, report.economy)
	end

	if report.inventory then
		sendInventory(actor, steamId, report.inventory)
	end

	if report.entities then
		sendEntities(actor, steamId, report.entities)
	end

	Net:Send("admin/inv-done", actor, steamId)
end

function Admin:SendInvestigation(actor, target)
	local steamId = Util.SteamId64(target)
	if not steamId then return false end

	self:Investigate(steamId, function(report)
		if not IsValid(actor) then return end

		self:Log("investigate", actor, steamId)
		self:SendReport(actor, report)
	end, self:AllowedSections(actor))

	return true
end

MODULE:Receive("admin/investigate", function(ply, steamId)
	Admin:SendInvestigation(ply, steamId)
end)

MODULE:Receive("admin/history", function(ply, steamId)
	if not Util.SteamId64(steamId) then return end

	Admin:History(steamId, function(punishments)
		if not IsValid(ply) then return end

		sendChunked("admin/inv-punishments", ply, steamId, punishmentRecords(punishments), Admin.PUNISHMENT_CHUNK)
	end)
end)

MODULE:Receive("admin/search", function(ply, text)
	local query = string.Trim(text)
	if query == "" then return end

	PlayerData:Search(query, function(rows)
		if not IsValid(ply) then return end

		local results = {}

		for index = 1, math.min(#rows, Admin.MAX_RESULTS) do
			local row = rows[index]

			results[index] = {
				steamId = row.steamid,
				name = row.name or "",
				rpName = row.rp_name or "",
				lastSeen = row.last_seen or PERMANENT,
				online = PlayerData:HasSession(row.steamid),
			}
		end

		Net:Send("admin/search-results", ply, results)
	end)
end)
