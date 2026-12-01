local UI = DarkRP.UI

local INDICATOR_SPEED = 16
local INDICATOR_TINT = 24
local MARKER_LENGTH = 0.5
local ITEM_GAP = 3
local CATEGORY_HEIGHT = 30
local CATEGORY_INSET = 12
local CATEGORY_BASELINE = 7

local indicatorFill = Color(0, 0, 0, 0)

local NAV = {}

local function paintCategory(label, _, height)
	UI:Caption(label.caption, UI:Scale(CATEGORY_INSET), height - UI:Scale(CATEGORY_BASELINE), UI.colors.faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

function NAV:Init()
	self.items = {}
	self.indicator = {y = 0, height = 0, snap = true}
	self.list = UI:Scroll(self)
	self.list:Dock(FILL)
	self.list:GetCanvas().Paint = function(_, width)
		self:PaintIndicator(width)
	end
end

function NAV:AddCategory(text)
	local label = vgui.Create("Panel", self.list)

	label:Dock(TOP)
	label:SetTall(UI:Scale(CATEGORY_HEIGHT))
	label.caption = string.upper(text)
	label.Paint = paintCategory

	return label
end

function NAV:AddItem(id, label, icon, onSelect)
	local row = UI:ListRow(self.list, label, icon, function() self:Select(id) end)

	row:DockMargin(0, 0, 0, UI:Scale(ITEM_GAP))
	row.indicated = true
	row.onSelect = onSelect
	self.items[id] = row

	return row
end

function NAV:GetSelected()
	return self.selected
end

function NAV:Select(id, silent)
	local row = self.items[id]
	if not row then return end

	for otherId, other in pairs(self.items) do
		other:SetActive(otherId == id)
	end

	self.selected = id

	if silent then return end

	if row.onSelect then
		row.onSelect(id)
	end

	if self.OnSelect then
		self:OnSelect(id)
	end
end

function NAV:Reset()
	self.list:Clear()
	self.items = {}
	self.selected = nil
	self.indicator.snap = true
end

function NAV:PaintIndicator(width)
	local row = self.items[self.selected]
	if not IsValid(row) then return end

	local indicator = self.indicator
	local _, targetY = row:GetPos()
	local targetHeight = row:GetTall()
	local thickness = UI:Metric("accentWidth")
	local color = row:Accent()

	if indicator.snap then
		indicator.y, indicator.height, indicator.snap = targetY, targetHeight, false
	else
		indicator.y = UI:Approach(indicator.y, targetY, INDICATOR_SPEED)
		indicator.height = UI:Approach(indicator.height, targetHeight, INDICATOR_SPEED)
	end

	local markerLength = indicator.height * MARKER_LENGTH

	UI:Box(0, indicator.y, width, indicator.height, UI:Tint(indicatorFill, color, INDICATOR_TINT))
	UI:Box(0, indicator.y + (indicator.height - markerLength) / 2, thickness, markerLength, color, thickness / 2)
end

vgui.Register("DarkRP.Nav", NAV, "EditablePanel")

function UI:Nav(parent)
	return vgui.Create("DarkRP.Nav", parent)
end
