local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local Net = DarkRP.Net
local Events = DarkRP.Events
local Permissions = DarkRP.Permissions
local CONSOLE_COMMAND = "darkrp"
local DEFAULT_ORDER = 100
local WORD_PATTERN = "%S+"

Admin.views = Admin.views or {}
Admin.reports = Admin.reports or {}
Admin.searchResults = Admin.searchResults or {}
Admin.audit = Admin.audit or {page = 0, hasMore = false, lines = {}, filter = {category = "", actor = "", target = ""}}

local function reportFor(steamId)
	local report = Admin.reports[steamId]

	if not report then
		report = {steamId = steamId, loading = true}
		Admin.reports = {[steamId] = report}
	end

	return report
end

local function appendChunk(steamId, field, chunk, records)
	local report = reportFor(steamId)

	if chunk == 1 then
		report[field] = {}
	end

	local list = report[field] or {}

	for _, record in ipairs(records) do
		list[#list + 1] = record
	end

	report[field] = list
	Events:Emit("AdminReportUpdated", steamId, field)
end

local function setField(steamId, field, value)
	reportFor(steamId)[field] = value
	Events:Emit("AdminReportUpdated", steamId, field)
end

function Admin:RegisterView(id, view)
	view.id = id
	view.order = view.order or DEFAULT_ORDER
	self.views[id] = view
end

function Admin:VisibleViews()
	local visible = {}

	for _, view in pairs(self.views) do
		if not view.permission or Permissions:Has(LocalPlayer(), view.permission) then
			visible[#visible + 1] = view
		end
	end

	table.sort(visible, function(left, right) return left.order < right.order end)

	return visible
end

function Admin:Run(command, ...)
	local words = {}

	for index = 1, select("#", ...) do
		for word in string.gmatch(tostring((select(index, ...))), WORD_PATTERN) do
			words[#words + 1] = word
		end
	end

	RunConsoleCommand(CONSOLE_COMMAND, command, unpack(words))
end

function Admin:GetReport(steamId)
	return self.reports[steamId]
end

function Admin:RequestInvestigation(steamId)
	self.reports = {[steamId] = {steamId = steamId, loading = true}}
	self.investigating = steamId

	return Net:SendToServer("admin/investigate", steamId)
end

function Admin:RequestHistory(steamId)
	return Net:SendToServer("admin/history", steamId)
end

function Admin:RequestSearch(text)
	return Net:SendToServer("admin/search", text)
end

function Admin:RequestAudit(page)
	local filter = self.audit.filter

	return Net:SendToServer("admin/audit-request", filter.category, filter.actor, filter.target, math.max(page, 0))
end

function Admin:OpenInvestigation(steamId)
	self.activeView = "investigate"
	self:RequestInvestigation(steamId)
	DarkRP.UI.Menu:Open("admin")
end

MODULE:Receive("admin/inv-identity", function(steamId, online, name, rpName, firstSeen, lastSeen, playtime, job, group)
	setField(steamId, "identity", {
		online = online,
		name = name,
		rpName = rpName,
		firstSeen = firstSeen,
		lastSeen = lastSeen,
		playtime = playtime,
		job = job,
		group = group,
	})
end)

MODULE:Receive("admin/inv-access", function(steamId, groups, overrides)
	setField(steamId, "access", {groups = groups, overrides = overrides})
end)

MODULE:Receive("admin/inv-punishments", function(steamId, chunk, _, records)
	appendChunk(steamId, "punishments", chunk, records)
end)

MODULE:Receive("admin/inv-accounts", function(steamId, accounts)
	setField(steamId, "accounts", accounts)
end)

MODULE:Receive("admin/inv-ledger", function(steamId, chunk, _, records)
	appendChunk(steamId, "ledger", chunk, records)
end)

MODULE:Receive("admin/inv-items", function(steamId, chunk, _, records)
	appendChunk(steamId, "items", chunk, records)
end)

MODULE:Receive("admin/inv-entities", function(steamId, classes)
	setField(steamId, "entities", classes)
end)

MODULE:Receive("admin/inv-done", function(steamId)
	setField(steamId, "loading", false)
end)

MODULE:Receive("admin/search-results", function(results)
	Admin.searchResults = results
	Events:Emit("AdminSearchUpdated")
end)

MODULE:Receive("admin/audit-page", function(page, hasMore, lines)
	Admin.audit.page = page
	Admin.audit.hasMore = hasMore
	Admin.audit.lines = lines
	Events:Emit("AdminAuditUpdated")
end)

MODULE:Receive("admin/entity-info", function(index, class, model, position, owner, ownerId, persistId, health, mapId, data)
	Events:Emit("AdminEntityInfo", {
		index = index,
		class = class,
		model = model,
		position = position,
		owner = owner,
		ownerId = ownerId,
		persistId = persistId,
		health = health,
		mapId = mapId,
		data = data,
	})
end)
