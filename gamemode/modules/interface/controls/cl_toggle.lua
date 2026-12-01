local UI = DarkRP.UI

local math = math
local TOGGLE_WIDTH = 48
local TOGGLE_HEIGHT = 24
local KNOB_INSET = 4
local SLIDE_SPEED = 9
local ALPHA_MAX = 255

local TOGGLE = {}

function TOGGLE:Init()
	self:SetText("")
	self:SetSize(UI:Scale(TOGGLE_WIDTH), UI:Scale(TOGGLE_HEIGHT))
	self.checked = false
	self.position = 0
	self.fillColor = Color(0, 0, 0, 0)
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
	local accent, fill = colors.accent, self.fillColor
	local inset = UI:Scale(KNOB_INSET)
	local knob = height - inset * 2
	local travel = width - knob - inset * 2

	self.position = math.Approach(self.position, self.checked and 1 or 0, FrameTime() * SLIDE_SPEED)
	fill.r, fill.g, fill.b, fill.a = accent.r, accent.g, accent.b, self.position * ALPHA_MAX

	UI:Box(0, 0, width, height, colors.raised, height / 2)
	UI:Box(0, 0, width, height, fill, height / 2)
	UI:Circle(inset + knob / 2 + travel * self.position, height / 2, knob, self.checked and colors.text or colors.muted)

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
