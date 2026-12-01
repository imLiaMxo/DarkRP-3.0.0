local UI = DarkRP.UI

local L = DarkRP.L
local Config = DarkRP.Config
local MENU_WIDTH = 1100
local MENU_HEIGHT = 680
local SIDEBAR_WIDTH = 200
local DEFAULT_ORDER = 100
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
	return IsValid(self.frame)
end

function Menu:Select(id)
	local definition = self.tabs[id]
	if not definition or not self:IsOpen() then return end

	self.selected = id
	self.content:Clear()
	definition.build(self.content)
end

function Menu:Refresh()
	if not self:IsOpen() or not self.selected then return end

	self:Select(self.selected)
end

function Menu:BuildSidebar(tabs)
	self.sidebar:Clear()

	for _, definition in ipairs(tabs) do
		local button = UI:Button(self.sidebar, L(definition.title), function() self:Select(definition.id) end)

		button:Dock(TOP)
		button:DockMargin(0, 0, 0, UI:Metric("gap"))
		button.Think = function(control)
			control:SetVariant(self.selected == definition.id and "primary" or "default")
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

function Menu:Open(id)
	if self:IsOpen() then
		self:Select(id or self.selected)

		return
	end

	self.frame = UI:Frame(Config:Get("interface.serverName"), MENU_WIDTH, MENU_HEIGHT)
	self.sidebar = UI:Scroll(self.frame)
	self.sidebar:Dock(LEFT)
	self.sidebar:SetWide(UI:Scale(SIDEBAR_WIDTH))
	self.sidebar:DockMargin(0, 0, UI:Metric("padding"), 0)
	self.content = UI:Panel(self.frame)
	self.content:Dock(FILL)
	self.content:DockPadding(UI:Metric("padding"), UI:Metric("padding"), UI:Metric("padding"), UI:Metric("padding"))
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
