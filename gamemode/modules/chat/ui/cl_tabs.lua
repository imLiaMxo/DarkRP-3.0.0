local Chat = DarkRP.Chat
local Box = Chat.Box

if not Box then return end

local UI = DarkRP.UI
local Lang = DarkRP.Lang
local L = DarkRP.L
local EDGE_INSET = 6
local TAB_PADDING = 12
local INDICATOR_HEIGHT = 2
local INDICATOR_SPEED = 16
local DOT_SIZE = 5
local DOT_LIFT = 7
local GEAR_SIZE = 14
local GEAR_ZONE = 34
local PREFERENCES_TAB = "preferences"

local TABS = {}

function TABS:Init()
	self.rects = {}
	self.indicatorX = 0
	self.indicatorWidth = 0
	self:SetCursor("hand")
	self:Rebuild()
end

function TABS:Rebuild()
	local rects = {}
	local x = UI:Scale(EDGE_INSET)
	local selectedVisible = false

	for _, tab in ipairs(Box:GetTabs()) do
		local label = Lang:Has(tab.label) and L(tab.label) or tab.label
		local width = UI:TextSize(label, "Section") + UI:Scale(TAB_PADDING) * 2

		rects[#rects + 1] = {id = tab.id, label = label, x = x, width = width}
		selectedVisible = selectedVisible or tab.id == Box.selectedTab
		x = x + width
	end

	self.rects = rects

	if not selectedVisible then
		Box:SelectTab(Box.ALL_TAB)
	end
end

function TABS:RectAt(localX)
	for _, rect in ipairs(self.rects) do
		if localX >= rect.x and localX < rect.x + rect.width then return rect end
	end
end

function TABS:HasSettings()
	return UI.Menu ~= nil and UI.Menu.tabs ~= nil and UI.Menu.tabs[PREFERENCES_TAB] ~= nil
end

function TABS:OverSettings(localX)
	return self:HasSettings() and localX >= self:GetWide() - UI:Scale(GEAR_ZONE)
end

function TABS:PaintTab(rect, height)
	local colors = UI.colors
	local active = rect.id == Box.selectedTab or rect == self.hovered
	local middle = height / 2

	UI:Text(rect.label, "Section", rect.x + rect.width / 2, middle, active and colors.text or colors.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if Box.unread[rect.id] then
		UI:Circle(rect.x + rect.width - UI:Scale(TAB_PADDING) + UI:Scale(DOT_SIZE), middle - UI:Scale(DOT_LIFT), UI:Scale(DOT_SIZE), colors.accent)
	end

	if rect.id ~= Box.selectedTab then return end

	local inset = UI:Scale(TAB_PADDING)

	self.indicatorX = UI:Approach(self.indicatorX, rect.x + inset, INDICATOR_SPEED)
	self.indicatorWidth = UI:Approach(self.indicatorWidth, rect.width - inset * 2, INDICATOR_SPEED)
end

function TABS:Paint(width, height)
	local colors = UI.colors
	local thickness = UI:Scale(INDICATOR_HEIGHT)

	for _, rect in ipairs(self.rects) do
		self:PaintTab(rect, height)
	end

	UI:Hairline(0, height - 1, width)
	UI:Rect(self.indicatorX, height - thickness, self.indicatorWidth, thickness, colors.accent)

	if not self:HasSettings() then return end

	UI:Icon("gear", width - UI:Scale(GEAR_ZONE) / 2, height / 2, UI:Scale(GEAR_SIZE), self.overSettings and colors.text or colors.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function TABS:OnCursorMoved(localX)
	self.hovered = self:RectAt(localX)
	self.overSettings = self:OverSettings(localX)
end

function TABS:OnCursorExited()
	self.hovered = nil
	self.overSettings = false
end

function TABS:OnMousePressed()
	local localX = self:LocalCursorPos()
	local rect = self:RectAt(localX)

	if rect then
		Box:SelectTab(rect.id)

		return
	end

	if not self:OverSettings(localX) then return end

	Box:Close()
	UI.Menu:Open(PREFERENCES_TAB)
end

vgui.Register("DarkRP.ChatTabs", TABS, "Panel")
