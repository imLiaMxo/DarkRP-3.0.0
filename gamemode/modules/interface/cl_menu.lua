local UI = DarkRP.UI

local L = DarkRP.L
local Config = DarkRP.Config
local MENU_WIDTH = 1180
local MENU_HEIGHT = 720
local SIDEBAR_WIDTH = 250
local BRAND_HEIGHT = 110
local BRAND_BAR_WIDTH = 44
local BRAND_BAR_HEIGHT = 4
local BRAND_BAR_OFFSET = 26
local NAV_ROW_HEIGHT = 56
local NAV_INSET = 26
local CREDIT_HEIGHT = 70
local CREDIT_BAR_WIDTH = 8
local CREDIT_BAR_HEIGHT = 3
local CREDIT_BAR_GAP = 3
local CREDIT_BARS = 3
local CREDIT_LINE = 1
local CLOSE_INSET = 6
local DEFAULT_ORDER = 100
local DEFAULT_ICON = "dot"
local MENU_COMMAND = "darkrp_menu"

local Menu = UI.Menu or {tabs = {}}

UI.Menu = Menu

local SHELL = {}

function SHELL:Close()
	self:Remove()
end

function SHELL:Paint(width, height)
	local colors = UI.colors
	local radius = UI:Metric("radius")
	local sidebar = UI:Scale(SIDEBAR_WIDTH)
	local header = UI:Metric("headerHeight")

	UI:Surface(0, 0, width, height, colors.background, nil, true)
	UI:BoxEx(0, 0, sidebar, height, colors.sunken, radius, 0, radius, 0)
	UI:BoxEx(sidebar, 0, width - sidebar, header, colors.surface, 0, radius, 0, 0)
	UI:Heading(self.heading or "", sidebar + UI:Metric("padding"), 0, header)
end

vgui.Register("DarkRP.MenuShell", SHELL, "EditablePanel")

local function byOrder(left, right)
	if left.order ~= right.order then return left.order < right.order end

	return left.id < right.id
end

function Menu.PaintBrand(_, width, height)
	local colors = UI.colors
	local barWidth, barHeight = UI:Scale(BRAND_BAR_WIDTH), UI:Scale(BRAND_BAR_HEIGHT)

	UI:Text(Config:Get("interface.serverName"), "Title", width / 2, height / 2, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	UI:Box((width - barWidth) / 2, height / 2 + UI:Scale(BRAND_BAR_OFFSET), barWidth, barHeight, colors.accentBright, barHeight / 2)
end

function Menu.PaintCredit(_, width, height)
	local colors = UI.colors
	local inset = UI:Scale(NAV_INSET)
	local barWidth, barHeight, barGap = UI:Scale(CREDIT_BAR_WIDTH), UI:Scale(CREDIT_BAR_HEIGHT), UI:Scale(CREDIT_BAR_GAP)
	local stack = CREDIT_BARS * barHeight + (CREDIT_BARS - 1) * barGap
	local top = (height - stack) / 2

	UI:Rect(inset, 0, width - inset * 2, UI:Scale(CREDIT_LINE), colors.border)

	for index = 0, CREDIT_BARS - 1 do
		UI:Rect(inset, top + index * (barHeight + barGap), barWidth, barHeight, colors.accent)
	end

	UI:Text(Config:Get("interface.serverName"), "Small", inset + barWidth * 2, height / 2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	UI:Text(L("interface.powered_by"), "Caption", inset + barWidth * 2, height / 2, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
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
	return IsValid(self.frame)
end

function Menu:Select(id)
	local definition = self.tabs[id]
	if not definition or not self:IsOpen() then return end

	self.selected = id
	self.frame.heading = L(definition.title)
	self.content:Clear()
	definition.build(self.content)
end

function Menu:Refresh()
	if not self:IsOpen() or not self.selected then return end

	self:Select(self.selected)
end

function Menu:BuildSidebar(tabs)
	self.nav:Clear()

	for _, definition in ipairs(tabs) do
		local row = UI:ListRow(self.nav, L(definition.title), definition.icon or DEFAULT_ICON, function() self:Select(definition.id) end)

		row:SetTall(UI:Scale(NAV_ROW_HEIGHT))
		row:SetFlush(true)
		row:SetInset(UI:Scale(NAV_INSET))
		row.labelColor = UI.colors.muted
		row.Think = function(control)
			control:SetActive(self.selected == definition.id)
		end
	end
end

function Menu:Rebuild()
	if not self:IsOpen() then return end

	local tabs = self:VisibleTabs()

	self:BuildSidebar(tabs)

	if self.tabs[self.selected] then
		self:Select(self.selected)
	elseif tabs[1] then
		self:Select(tabs[1].id)
	end
end

function Menu:BuildShell()
	local frame = vgui.Create("DarkRP.MenuShell")
	local padding = UI:Metric("padding")
	local header = UI:Metric("headerHeight")
	local inset = UI:Scale(CLOSE_INSET)

	frame:SetSize(UI:Scale(MENU_WIDTH), UI:Scale(MENU_HEIGHT))
	frame:Center()
	frame:MakePopup()

	local sidebar = UI:Panel(frame, false)

	sidebar:Dock(LEFT)
	sidebar:SetWide(UI:Scale(SIDEBAR_WIDTH))

	local brand = UI:Panel(sidebar, false)

	brand:Dock(TOP)
	brand:SetTall(UI:Scale(BRAND_HEIGHT))
	brand.Paint = self.PaintBrand

	local credit = UI:Panel(sidebar, false)

	credit:Dock(BOTTOM)
	credit:SetTall(UI:Scale(CREDIT_HEIGHT))
	credit.Paint = self.PaintCredit

	local bar = UI:Panel(frame, false)

	bar:Dock(TOP)
	bar:SetTall(header)
	bar:DockPadding(0, inset, inset, inset)

	local close = UI:IconButton(bar, "close", function() frame:Close() end)

	close:Dock(RIGHT)
	close:SetWide(header - inset * 2)

	self.frame = frame
	self.nav = UI:Scroll(sidebar)
	self.nav:Dock(FILL)
	self.content = UI:Panel(frame, false)
	self.content:Dock(FILL)
	self.content:DockPadding(padding, padding, padding, padding)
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
