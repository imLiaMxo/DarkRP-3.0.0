local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local UI = DarkRP.UI
local L = DarkRP.L
local Vars = DarkRP.Vars
local Permissions = DarkRP.Permissions
local TAB_ORDER = 800
local VIEW_BUTTON_WIDTH = 150
local SPECTATE_ORDER = 400
local SPECTATE_TOP = 40
local SPECTATE_LINE = 26

local function build(parent)
	local views = Admin:VisibleViews()
	local navigation = UI:Row(parent)
	local content = UI:Panel(parent, false)

	content:Dock(FILL)

	local function show(view)
		Admin.activeView = view.id
		content:Clear()
		view.build(content)
	end

	for _, view in ipairs(views) do
		local button = UI:Button(navigation, L(view.title), function() show(view) end)

		button:Dock(LEFT)
		button:SetWide(UI:Scale(VIEW_BUTTON_WIDTH))
		button:DockMargin(0, 0, UI:Metric("gap"), 0)
		button.Think = function(control)
			control:SetVariant(Admin.activeView == view.id and "primary" or "default")
		end
	end

	local initial = Admin.views[Admin.activeView]

	if initial and (not initial.permission or Permissions:Has(LocalPlayer(), initial.permission)) then
		show(initial)
	elseif views[1] then
		show(views[1])
	end
end

UI.Menu:RegisterTab("admin", {
	title = "admin.tab",
	icon = "shield",
	order = TAB_ORDER,
	canSee = function() return Permissions:Has(LocalPlayer(), "admin.menu") end,
	build = build,
})

MODULE:On("PermissionsChanged", "refresh-admin-tab", function()
	UI.Menu:Rebuild()
end)

local function drawSpectating(ply, width)
	local target = Vars:Get(ply, "spectating")
	local label = target ~= "" and L("admin.spectate_hud", target) or L("admin.spectate_hud_free")
	local top = UI:Scale(SPECTATE_TOP)

	UI:ShadowText(label, "Heading", width / 2, top, UI.colors.accentBright, TEXT_ALIGN_CENTER)
	UI:ShadowText(L("admin.spectate_hint"), "Small", width / 2, top + UI:Scale(SPECTATE_LINE), UI.colors.muted, TEXT_ALIGN_CENTER)
end

local hud = DarkRP.Services:Get("HUD")

if hud then
	hud:Register("admin-spectating", {
		order = SPECTATE_ORDER,
		shouldDraw = function(ply) return Vars:Get(ply, "spectating") ~= nil end,
		draw = drawSpectating,
	})
end
