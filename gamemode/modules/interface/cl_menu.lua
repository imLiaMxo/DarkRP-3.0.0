local UI = DarkRP.UI

local L = DarkRP.L
local Config = DarkRP.Config
local MENU_WIDTH = 1180
local MENU_HEIGHT = 720
local NAV_WIDTH = 230
local NAV_PADDING = 8
local PROFILE_HEIGHT = 56
local PROFILE_AVATAR = 32
local PROFILE_NUDGE = 1
local DEFAULT_ORDER = 100
local DEFAULT_ICON = "dot"
local DEFAULT_CATEGORY = "interface.menu_title"
local MENU_ICON = "grid"
local MENU_COMMAND = "darkrp_menu"

local Menu = UI.Menu or {tabs = {}}

UI.Menu = Menu

local function byOrder(left, right)
	if left.order ~= right.order then return left.order < right.order end

	return left.id < right.id
end

function Menu:RegisterTab(id, definition)
	definition.id = id
	definition.order = definition.order or DEFAULT_ORDER
	self.tabs[id] = definition
	self:Rebuild()
end

function Menu:RemoveTab(id)
	self.tabs[id] = nil
	self:Rebuild()
end

function Menu:VisibleTabs()
	local visible = {}

	for _, definition in pairs(self.tabs) do
		if not definition.canSee or definition.canSee() then
			visible[#visible + 1] = definition
		end
	end

	table.sort(visible, byOrder)

	return visible
end

function Menu:IsOpen()
	return IsValid(self.frame) and not self.frame:IsClosing()
end

function Menu:Show(id)
	local definition = self.tabs[id]
	if not definition or not self:IsOpen() then return end

	self.selected = id
	self.frame:SetSubtitle(L(definition.title))
	self.content:Clear()
	definition.build(self.content)
end

function Menu:Select(id)
	if not self.tabs[id] or not self:IsOpen() then return end

	self.nav:Select(id, true)
	self:Show(id)
end

function Menu:Refresh()
	if not self:IsOpen() or not self.selected then return end

	self:Show(self.selected)
end

function Menu:BuildNavigation(tabs)
	local category

	self.nav:Reset()

	for _, definition in ipairs(tabs) do
		local wanted = definition.category or DEFAULT_CATEGORY

		if wanted ~= category then
			category = wanted
			self.nav:AddCategory(L(category))
		end

		self.nav:AddItem(definition.id, L(definition.title), definition.icon or DEFAULT_ICON, function(id) self:Show(id) end)
	end
end

function Menu:Rebuild()
	if not self:IsOpen() then return end

	local tabs = self:VisibleTabs()

	self:BuildNavigation(tabs)

	if self.tabs[self.selected] then
		self:Select(self.selected)
	elseif tabs[1] then
		self:Select(tabs[1].id)
	end
end

local function buildProfile(parent)
	local ply = LocalPlayer()
	local profile = vgui.Create("Panel", parent)
	local size = UI:Scale(PROFILE_AVATAR)
	local height = UI:Scale(PROFILE_HEIGHT)
	local inset = (height - size) / 2
	local avatar = UI:Avatar(profile, ply, size)

	profile:Dock(BOTTOM)
	profile:SetTall(height)
	avatar:SetPos(UI:Scale(NAV_PADDING), inset)
	profile.Paint = function(_, width)
		local colors = UI.colors
		local x = UI:Scale(NAV_PADDING) * 2 + size
		local middle = height / 2 + UI:Scale(PROFILE_NUDGE)

		UI:Hairline(0, 0, width)
		UI:Text(ply:Nick(), "BodyBold", x, middle, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		UI:Text(team.GetName(ply:Team()), "Small", x, middle, team.GetColor(ply:Team()), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

function Menu:BuildShell()
	local frame = UI:Frame(Config:Get("interface.serverName"), MENU_WIDTH, MENU_HEIGHT, MENU_ICON)
	local inset = UI:Scale(NAV_PADDING)
	local rail = UI:Panel(frame, "surface")

	rail:Dock(LEFT)
	rail:SetWide(UI:Scale(NAV_WIDTH))
	rail:DockMargin(0, 0, UI:Metric("padding"), 0)
	rail:DockPadding(inset, 0, inset, 0)
	rail:SetRadius(UI:Metric("radiusLarge"))
	buildProfile(rail)

	self.frame = frame
	self.nav = UI:Nav(rail)
	self.nav:Dock(FILL)
	self.nav:DockMargin(0, 0, 0, inset)
	self.content = UI:Panel(frame, false)
	self.content:Dock(FILL)
end

function Menu:Open(id)
	if self:IsOpen() then
		self:Select(id or self.selected)

		return
	end

	self:BuildShell()
	self.selected = id or self.selected
	self:Rebuild()
end

function Menu:Close()
	if not self:IsOpen() then return end

	self.frame:Close()
end

function Menu:Toggle()
	if self:IsOpen() then
		self:Close()
	else
		self:Open()
	end
end

UI:OnBind("gm_showspare2", "toggle-menu", function()
	Menu:Toggle()
end)

concommand.Add(MENU_COMMAND, function(_, _, arguments)
	Menu:Open(arguments[1])
end)
