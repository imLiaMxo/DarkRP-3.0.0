local UI = DarkRP.UI

local TOGGLE_WIDTH = 44
local TOGGLE_HEIGHT = 24
local KNOB_INSET = 3
local SLIDE_SPEED = 14
local HOVER_SPEED = 14
local HOVER_LIGHTEN = 0.5
local DISABLED_ALPHA = 0.4
local ALPHA_MAX = 255

local WHITE = Color(255, 255, 255, 255)

local track = Color(0, 0, 0, 0)
local knob = Color(0, 0, 0, 0)

local TOGGLE = {}

function TOGGLE:Init()
	self:SetText("")
	self:SetSize(UI:Scale(TOGGLE_WIDTH), UI:Scale(TOGGLE_HEIGHT))
	self.checked = false
	self.position = 0
	self.hover = 0
end

function TOGGLE:SetChecked(checked, silent)
	checked = checked == true

	if self.checked == checked then return end

	self.checked = checked

	if silent then
		self.position = checked and 1 or 0

		return
	end

	if self.OnChange then
		self:OnChange(checked)
	end
end

function TOGGLE:GetChecked()
	return self.checked
end

function TOGGLE:DoClick()
	self:SetChecked(not self.checked)
end

function TOGGLE:Paint(width, height)
	local colors = UI.colors
	local alpha = ALPHA_MAX * (self:IsEnabled() and 1 or DISABLED_ALPHA)
	local inset = UI:Scale(KNOB_INSET)
	local size = height - inset * 2
	local travel = width - size - inset * 2

	self.position = UI:Approach(self.position, self.checked and 1 or 0, SLIDE_SPEED)
	self.hover = UI:Approach(self.hover, self:IsHovered() and 1 or 0, HOVER_SPEED)

	UI:Blend(track, self.position, colors.border, colors.accent)
	track.a = alpha
	UI:Box(0, 0, width, height, track, height / 2)

	UI:Blend(knob, self.hover * HOVER_LIGHTEN, colors.text, WHITE)
	knob.a = alpha
	UI:Circle(inset + size / 2 + travel * self.position, height / 2, size, knob)

	return true
end

vgui.Register("DarkRP.Toggle", TOGGLE, "DButton")

function UI:Toggle(parent, checked, onChange)
	local toggle = vgui.Create("DarkRP.Toggle", parent)

	toggle:SetChecked(checked, true)

	if onChange then
		toggle.OnChange = function(_, value) onChange(value) end
	end

	return toggle
end
