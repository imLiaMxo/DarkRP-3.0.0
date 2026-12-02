local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local UI = DarkRP.UI
local L = DarkRP.L
local VIEW_ORDER = 30
local APPLY_WIDTH = 140
local PAGE_BUTTON_WIDTH = 110
local DATE_FORMAT = "%m-%d %H:%M:%S"
local TIME_COLUMN = 0.02
local ACTION_COLUMN = 0.17
local ACTOR_COLUMN = 0.42
local DATA_COLUMN = 0.7

local FILTERS = {
	{field = "category", label = "admin.audit_category"},
	{field = "actor", label = "admin.audit_actor"},
	{field = "target", label = "admin.audit_target"},
}

local view = {}

local function addLine(parent, entry)
	local row = UI:Row(parent, nil, "surface")
	local subject = entry.target ~= "" and (entry.actor .. " -> " .. entry.target) or entry.actor
	local stamp = os.date(DATE_FORMAT, entry.time)
	local action = entry.category .. " / " .. entry.action

	row.Paint = function(_, width, height)
		local middle = height / 2

		UI:Card(0, 0, width, height, UI.colors.raised, UI.colors.border)
		UI:Text(stamp, "Small", width * TIME_COLUMN, middle, UI.colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI:Text(action, "Small", width * ACTION_COLUMN, middle, UI.colors.accentBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI:Text(subject, "Small", width * ACTOR_COLUMN, middle, UI.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI:Text(entry.data, "Small", width * DATA_COLUMN, middle, UI.colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function renderLines()
	if not IsValid(view.list) then return end

	view.list:Clear()

	if #Admin.audit.lines == 0 then
		UI:Label(view.list, L("interface.none"), "Body", UI.colors.muted):Dock(TOP)
	end

	for _, entry in ipairs(Admin.audit.lines) do
		addLine(view.list, entry)
	end
end

local function buildFilters(parent)
	local row = UI:Row(parent)
	local apply = UI:Button(row, L("admin.audit_apply"), function() Admin:RequestAudit(0) end, "primary")

	apply:Dock(RIGHT)
	apply:SetWide(UI:Scale(APPLY_WIDTH))

	for _, filter in ipairs(FILTERS) do
		local entry = UI:TextEntry(row, L(filter.label))

		entry:Dock(LEFT)
		entry:SetWide(UI:Scale(APPLY_WIDTH + PAGE_BUTTON_WIDTH))
		entry:DockMargin(0, 0, UI:Metric("gap"), 0)
		entry:SetText(Admin.audit.filter[filter.field])
		entry.OnChange = function(control) Admin.audit.filter[filter.field] = control:GetText() end
		entry.OnEnter = function() Admin:RequestAudit(0) end
	end
end

local function buildPaging(parent)
	local row = UI:Row(parent)
	local older = UI:Button(row, L("admin.audit_next"), function()
		if Admin.audit.hasMore then Admin:RequestAudit(Admin.audit.page + 1) end
	end)
	local newer = UI:Button(row, L("admin.audit_previous"), function()
		if Admin.audit.page > 0 then Admin:RequestAudit(Admin.audit.page - 1) end
	end)
	local label = UI:Label(row, "", "Body", UI.colors.muted)

	row:Dock(BOTTOM)
	older:Dock(RIGHT)
	older:SetWide(UI:Scale(PAGE_BUTTON_WIDTH))
	newer:Dock(RIGHT)
	newer:SetWide(UI:Scale(PAGE_BUTTON_WIDTH))
	newer:DockMargin(0, 0, UI:Metric("gap"), 0)
	label:Dock(FILL)
	label.Think = function(control) control:SetText(L("admin.audit_page", Admin.audit.page + 1)) end
end

local function build(parent)
	buildFilters(parent)
	buildPaging(parent)
	view.list = UI:Scroll(parent)
	view.list:Dock(FILL)
	renderLines()
	Admin:RequestAudit(Admin.audit.page)
end

Admin:RegisterView("audit", {
	title = "admin.view_audit",
	order = VIEW_ORDER,
	permission = "admin.audit.view",
	build = build,
})

MODULE:On("AdminAuditUpdated", "render-audit", renderLines)
