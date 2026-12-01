local UI = DarkRP.UI

local math = math
local TRACK_HEIGHT = 5
local KNOB_SIZE = 18
local VALUE_WIDTH = 64
local VALUE_GAP = 14
local VALUE_FORMAT = "%s%s"

local SLIDER = {}

function SLIDER:Init()
	self:SetTall(UI:Metric("buttonHeight"))
	self:SetCursor("hand")
	self.min = 0
	self.max = 1
	self.decimals = 0
	self.value = 0
	self.suffix = ""
	self.label = "0"
	self.dragging = false
end

function SLIDER:SetRange(minimum, maximum)
	self.min = minimum
	self.max = math.max(maximum, minimum)
	self:SetValue(self.value, true)
end

function SLIDER:SetDecimals(decimals)
	self.decimals = decimals
end

function SLIDER:SetSuffix(suffix)
	self.suffix = suffix
	self:UpdateLabel()
end

function SLIDER:UpdateLabel()
	self.label = string.format(VALUE_FORMAT, self.value, self.suffix)
end

function SLIDER:GetValue()
	return self.value
end

function SLIDER:GetFraction()
	local span = self.max - self.min
	if span <= 0 then return 0 end

	return (self.value - self.min) / span
end

function SLIDER:SetValue(value, silent)
	value = math.Round(math.Clamp(value, self.min, self.max), self.decimals)

	if value == self.value then return end

	self.value = value
	self:UpdateLabel()

	if silent or not self.OnValueChanged then return end

	self:OnValueChanged(value)
end

function SLIDER:TrackBounds(width)
	local knob = UI:Scale(KNOB_SIZE)
	local start = knob / 2
	local length = width - UI:Scale(VALUE_WIDTH) - UI:Scale(VALUE_GAP) - knob

	return start, math.max(length, 1)
end

function SLIDER:Drag()
	local cursorX = self:LocalCursorPos()
	local start, length = self:TrackBounds(self:GetWide())
	local fraction = math.Clamp((cursorX - start) / length, 0, 1)

	self:SetValue(self.min + (self.max - self.min) * fraction)
end

function SLIDER:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self:IsEnabled() then return end

	self.dragging = true
	self:MouseCapture(true)
	self:Drag()
end

function SLIDER:OnMouseReleased()
	if not self.dragging then return end

	self.dragging = false
	self:MouseCapture(false)

	if self.OnRelease then
		self:OnRelease(self.value)
	end
end

function SLIDER:Think()
	if not self.dragging then return end

	self:Drag()
end

function SLIDER:Paint(width, height)
	local colors = UI.colors
	local start, length = self:TrackBounds(width)
	local track = UI:Scale(TRACK_HEIGHT)
	local knob = UI:Scale(KNOB_SIZE)
	local middle = height / 2
	local filled = length * self:GetFraction()
	local valueWidth = UI:Scale(VALUE_WIDTH)
	local valueHeight = math.min(height, UI:Metric("buttonHeight"))

	UI:Box(start, middle - track / 2, length, track, colors.raised, track / 2)
	UI:Box(start, middle - track / 2, filled, track, colors.accent, track / 2)
	UI:Circle(start + filled, middle, knob, self.dragging and colors.accentBright or colors.accent)
	UI:Box(width - valueWidth, middle - valueHeight / 2, valueWidth, valueHeight, colors.raised)
	UI:Text(self.label, "Body", width - valueWidth / 2, middle, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("DarkRP.Slider", SLIDER, "Panel")

function UI:Slider(parent, minimum, maximum, value, decimals)
	local slider = vgui.Create("DarkRP.Slider", parent)

	slider:SetDecimals(decimals or 0)
	slider:SetRange(minimum, maximum)
	slider:SetValue(value or minimum, true)

	return slider
end
