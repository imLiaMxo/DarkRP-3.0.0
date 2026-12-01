local UI = DarkRP.UI

local RAIL_WIDTH = 200
local RAIL_PADDING = 8

local TABS = {}

function TABS:Init()
	local padding = UI:Metric("padding")
	local inset = UI:Scale(RAIL_PADDING)

	self.builders = {}
	self.rail = UI:Panel(self, "surface")
	self.rail:Dock(LEFT)
	self.rail:SetWide(UI:Scale(RAIL_WIDTH))
	self.rail:DockMargin(0, 0, padding, 0)
	self.rail:DockPadding(inset, inset, inset, inset)
	self.nav = UI:Nav(self.rail)
	self.nav:Dock(FILL)
	self.content = UI:Panel(self, false)
	self.content:Dock(FILL)
end

function TABS:SetRailWidth(width)
	self.rail:SetWide(width)
end

function TABS:AddCategory(text)
	return self.nav:AddCategory(text)
end

function TABS:AddTab(id, label, icon, build)
	local row = self.nav:AddItem(id, label, icon, function() self:Show(id) end)

	self.builders[id] = build

	if not self.selected then
		self:Select(id)
	end

	return row
end

function TABS:GetSelected()
	return self.selected
end

function TABS:Show(id)
	local build = self.builders[id]
	if not build then return end

	self.selected = id
	self.content:Clear()
	build(self.content)

	if self.OnSelect then
		self:OnSelect(id)
	end
end

function TABS:Select(id)
	if not self.builders[id] then return end

	self.nav:Select(id, true)
	self:Show(id)
end

vgui.Register("DarkRP.Tabs", TABS, "Panel")

function UI:Tabs(parent)
	return vgui.Create("DarkRP.Tabs", parent)
end
