local UI = DarkRP.UI

local RAIL_WIDTH = 190
local DIVIDER_WIDTH = 1

local TABS = {}

function TABS:Init()
	local padding = UI:Metric("padding")

	self.tabs = {}
	self.rail = UI:Scroll(self)
	self.rail:Dock(LEFT)
	self.rail:SetWide(UI:Scale(RAIL_WIDTH))
	self.rail:DockMargin(0, 0, padding, 0)
	self.content = UI:Panel(self, false)
	self.content:Dock(FILL)
	self.content:DockPadding(padding, 0, 0, 0)
end

function TABS:SetRailWidth(width)
	self.rail:SetWide(width)
end

function TABS:AddTab(id, label, icon, build)
	local row = UI:ListRow(self.rail, label, icon, function() self:Select(id) end)

	row:DockMargin(0, 0, 0, UI:Scale(DIVIDER_WIDTH))
	row:SetFlush(true)
	row.labelColor = UI.colors.muted
	self.tabs[id] = {row = row, build = build}

	if not self.selected then
		self:Select(id)
	end

	return row
end

function TABS:GetSelected()
	return self.selected
end

function TABS:Select(id)
	local tab = self.tabs[id]
	if not tab then return end

	for otherId, other in pairs(self.tabs) do
		other.row:SetActive(otherId == id)
	end

	self.selected = id
	self.content:Clear()
	tab.build(self.content)

	if self.OnSelect then
		self:OnSelect(id)
	end
end

function TABS:Paint(_, height)
	local x = self.rail:GetWide() + UI:Metric("padding")

	UI:Rect(x, 0, UI:Scale(DIVIDER_WIDTH), height, UI.colors.border)
end

vgui.Register("DarkRP.Tabs", TABS, "Panel")

function UI:Tabs(parent)
	return vgui.Create("DarkRP.Tabs", parent)
end
