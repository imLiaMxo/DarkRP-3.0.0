local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local UI = DarkRP.UI
local L = DarkRP.L
local Util = DarkRP.Util
local Currency = DarkRP.Services:Get("Currency")
local VIEW_ORDER = 20
local SEARCH_BUTTON_WIDTH = 120
local RESULTS_HEIGHT = 140
local LIFT_BUTTON_WIDTH = 90
local DATE_FORMAT = "%Y-%m-%d %H:%M"
local NEVER = 0

local view = {}

local function when(timestamp)
	if timestamp == NEVER then return L("admin.field_never") end

	return os.date(DATE_FORMAT, timestamp)
end

local function money(minor)
	if Currency then return Currency:Format(minor) end

	return tostring(minor)
end

local function heading(parent, phrase)
	local label = UI:Label(parent, L(phrase), "Heading", UI.colors.accent)

	label:Dock(TOP)
	label:DockMargin(0, UI:Metric("gap"), 0, UI:Metric("gap"))
end

local function line(parent, text, color)
	local label = UI:Label(parent, text, "Body", color)

	label:Dock(TOP)

	return label
end

local function field(parent, phrase, value)
	line(parent, L(phrase) .. ": " .. tostring(value))
end

local function expiryText(expires)
	if expires == NEVER then return "" end

	return " (" .. L("admin.field_until", when(expires)) .. ")"
end

local function stateOf(punishment)
	if punishment.revokedAt ~= NEVER then return "admin.state_revoked", false end

	local active = punishment.expiresAt == NEVER or punishment.expiresAt > os.time()

	if punishment.kind == "kick" or not active then return "admin.state_expired", false end

	return "admin.state_active", true
end

local function addIdentity(parent, report)
	local identity = report.identity

	heading(parent, "admin.section_identity")
	field(parent, "admin.field_steamid", report.steamId)

	if not identity then return end

	field(parent, "admin.field_status", L(identity.online and "admin.field_online" or "admin.field_offline"))
	field(parent, "admin.field_name", identity.name)
	field(parent, "admin.field_rpname", identity.rpName)
	field(parent, "admin.field_first_seen", when(identity.firstSeen))
	field(parent, "admin.field_last_seen", when(identity.lastSeen))
	field(parent, "admin.field_playtime", Util.FormatDuration(identity.playtime))

	if identity.job ~= "" then
		field(parent, "admin.field_job", identity.job)
	end

	if identity.group ~= "" then
		field(parent, "admin.field_group", identity.group)
	end
end

local function addAccess(parent, report)
	local access = report.access
	if not access then return end

	heading(parent, "admin.section_access")

	for _, group in ipairs(access.groups) do
		line(parent, group.id .. expiryText(group.expires))
	end

	for _, override in ipairs(access.overrides) do
		local sign = override.allow and "+ " or "- "

		line(parent, sign .. override.node .. expiryText(override.expires), override.allow and UI.colors.success or UI.colors.danger)
	end
end

local function addPunishment(parent, punishment)
	local phrase, active = stateOf(punishment)
	local row = UI:Row(parent, nil, "surface")
	local text = string.format("[%s] %s  %s  (%s)", punishment.kind, when(punishment.createdAt), punishment.reason, L(phrase))

	if active and punishment.kind ~= "warn" then
		local lift = UI:Button(row, L("admin.action_lift"), function()
			Admin:Run("pardon", Util.FormatId(punishment.id))
		end)

		lift:Dock(RIGHT)
		lift:SetWide(UI:Scale(LIFT_BUTTON_WIDTH))
	end

	local label = UI:Label(row, text, "Body", active and UI.colors.warning or UI.colors.muted)

	label:Dock(FILL)
	label:DockMargin(UI:Metric("gap"), 0, 0, 0)
end

local function addPunishments(parent, report)
	if not report.punishments then return end

	heading(parent, "admin.section_punishments")

	if #report.punishments == 0 then
		line(parent, L("interface.none"), UI.colors.muted)
	end

	for _, punishment in ipairs(report.punishments) do
		addPunishment(parent, punishment)
	end
end

local function addEconomy(parent, report)
	if not report.accounts then return end

	heading(parent, "admin.section_economy")

	for _, account in ipairs(report.accounts) do
		line(parent, string.format("%s  [%s]  %s  %s", account.name, account.number, account.type, money(account.balance)))
	end

	for _, entry in ipairs(report.ledger or {}) do
		local text = string.format("%s  %s -> %s  %s  %s", when(entry.time), entry.from, entry.to, money(entry.amount), entry.reason)

		line(parent, text, UI.colors.muted)
	end
end

local function addItems(parent, report)
	if not report.items then return end

	heading(parent, "admin.section_items")

	if #report.items == 0 then
		line(parent, L("interface.none"), UI.colors.muted)
	end

	for _, item in ipairs(report.items) do
		line(parent, string.format("%s #%d  %s x%d  %s", item.inventory, item.slot, item.item, item.amount, item.serial))
	end
end

local function addEntities(parent, report)
	if not report.entities then return end

	heading(parent, "admin.section_entities")

	if #report.entities == 0 then
		line(parent, L("interface.none"), UI.colors.muted)
	end

	for _, entry in ipairs(report.entities) do
		line(parent, string.format("%s x%d", entry.class, entry.count))
	end
end

local function renderReport()
	if not IsValid(view.report) then return end

	view.report:Clear()

	local report = Admin:GetReport(Admin.investigating)

	if not report then
		line(view.report, L("admin.select_player"), UI.colors.muted)

		return
	end

	addIdentity(view.report, report)
	addAccess(view.report, report)
	addPunishments(view.report, report)
	addEconomy(view.report, report)
	addItems(view.report, report)
	addEntities(view.report, report)

	if report.loading then
		line(view.report, L("admin.loading"), UI.colors.muted)
	end
end

local function renderResults()
	if not IsValid(view.results) then return end

	view.results:Clear()

	for _, result in ipairs(Admin.searchResults) do
		local name = result.rpName ~= "" and result.rpName or result.name
		local status = L(result.online and "admin.field_online" or "admin.field_offline")
		local label = string.format("%s  (%s)  %s", name, result.steamId, status)
		local button = UI:Button(view.results, label, function() Admin:RequestInvestigation(result.steamId) end)

		button:Dock(TOP)
		button:DockMargin(0, 0, 0, UI:Metric("gap"))
	end
end

local function build(parent)
	local search = UI:Row(parent)
	local entry = UI:TextEntry(search, L("admin.prompt_search"))
	local submit = UI:Button(search, L("admin.search"), function() Admin:RequestSearch(entry:GetText()) end, "primary")

	submit:Dock(RIGHT)
	submit:SetWide(UI:Scale(SEARCH_BUTTON_WIDTH))
	entry:Dock(FILL)
	entry:DockMargin(0, 0, UI:Metric("gap"), 0)
	entry.OnEnter = function(control) Admin:RequestSearch(control:GetText()) end

	view.results = UI:Scroll(parent)
	view.results:Dock(TOP)
	view.results:SetTall(UI:Scale(RESULTS_HEIGHT))
	view.results:DockMargin(0, 0, 0, UI:Metric("gap"))
	view.report = UI:Scroll(parent)
	view.report:Dock(FILL)
	renderResults()
	renderReport()
end

Admin:RegisterView("investigate", {
	title = "admin.view_investigate",
	order = VIEW_ORDER,
	permission = "admin.investigate",
	build = build,
})

MODULE:On("AdminReportUpdated", "render-report", renderReport)
MODULE:On("AdminSearchUpdated", "render-search", renderResults)
