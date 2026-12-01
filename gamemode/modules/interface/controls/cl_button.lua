local UI = DarkRP.UI

local math = math
local HOVER_SPEED = 10
local HOVER_ALPHA = 22
local PRESS_ALPHA = 40
local ICON_GAP = 10
local LABEL_PADDING = 20

local VARIANTS = {
	default = "raised",
	primary = "accent",
	success = "success",
	danger = "danger",
	ghost = false,
}

local BUTTON = {}

function BUTTON:Init()
	self:SetText("")
	self:SetTall(UI:Metric("buttonHeight"))
	self.label = ""
	self.font = "BodyBold"
	self.variant = "default"
	self.hover = 0
	self.overlay = Color(255, 255, 255, 0)
end

function BUTTON:SetLabel(text)
	self.label = text
end

function BUTTON:GetLabel()
	return self.label
end

function BUTTON:SetVariant(variant)
	self.variant = VARIANTS[variant] ~= nil and variant or "default"
end

function BUTTON:SetIcon(name)
	self.icon = name
end

function BUTTON:SetLabelFont(font)
	self.font = font
end

function BUTTON:ContentWidth()
	local iconSize = self.icon and UI:Metric("iconSize") or 0
	local textWidth = self.label ~= "" and UI:TextSize(self.label, self.font) or 0
	local gap = (self.icon and self.label ~= "") and UI:Scale(ICON_GAP) or 0

	return iconSize + gap + textWidth, iconSize, gap
end

function BUTTON:SizeToLabel()
	self:SetWide(self:ContentWidth() + UI:Scale(LABEL_PADDING) * 2)
end

function BUTTON:ContentColor(enabled)
	return enabled and UI.colors.text or UI.colors.muted
end

function BUTTON:PaintContent(width, height, color)
	local contentWidth, iconSize, gap = self:ContentWidth()
	local x = (width - contentWidth) / 2

	if self.icon then
		UI:Icon(self.icon, x, height / 2, iconSize, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if self.label == "" then return end

	UI:Text(self.label, self.font, x + iconSize + gap, height / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function BUTTON:PaintHover(width, height, enabled)
	local target = (enabled and self:IsHovered()) and 1 or 0

	self.hover = math.Approach(self.hover, target, FrameTime() * HOVER_SPEED)

	if self.hover <= 0 then return end

	self.overlay.a = self.hover * (self:IsDown() and PRESS_ALPHA or HOVER_ALPHA)
	UI:Box(0, 0, width, height, self.overlay, self.radius)
end

function BUTTON:Paint(width, height)
	local enabled = self:IsEnabled()
	local fill = VARIANTS[self.variant]

	if fill then
		UI:Box(0, 0, width, height, UI.colors[fill], self.radius)
	end

	self:PaintHover(width, height, enabled)
	self:PaintContent(width, height, self:ContentColor(enabled))

	if not enabled and fill then
		UI:Box(0, 0, width, height, UI.colors.scrim, self.radius)
	end

	return true
end

vgui.Register("DarkRP.Button", BUTTON, "DButton")

local ICON_BUTTON = {}

function ICON_BUTTON:Init()
	self:SetSize(UI:Metric("buttonHeight"), UI:Metric("buttonHeight"))
	self.variant = "ghost"
end

function ICON_BUTTON:ContentColor(enabled)
	if self.variant ~= "ghost" then return UI.colors.text end

	return (enabled and self:IsHovered()) and UI.colors.text or UI.colors.muted
end

vgui.Register("DarkRP.IconButton", ICON_BUTTON, "DarkRP.Button")

function UI:Button(parent, label, onClick, variant, icon)
	local button = vgui.Create("DarkRP.Button", parent)

	button:SetLabel(label)
	button:SetVariant(variant)
	button:SetIcon(icon)
	button.DoClick = onClick

	return button
end

function UI:IconButton(parent, icon, onClick, variant)
	local button = vgui.Create("DarkRP.IconButton", parent)

	button:SetIcon(icon)
	button:SetVariant(variant or "ghost")
	button.DoClick = onClick

	return button
end
