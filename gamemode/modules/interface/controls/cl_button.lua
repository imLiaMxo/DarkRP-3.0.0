local UI = DarkRP.UI

local Lerp = Lerp
local HOVER_SPEED = 14
local PRESS_SPEED = 28
local PRESS_DARKEN = 0.2
local DISABLED_ALPHA = 0.4
local SOLID_LIGHTEN = 0.12
local TINT_IDLE = 16
local TINT_HOVER = 40
local PRIMARY_IDLE = 60
local PRIMARY_HOVER = 110
local ALPHA_MAX = 255
local ICON_RATIO = 0.44
local ICON_GAP = 8
local LABEL_PADDING = 18

local WHITE = Color(255, 255, 255, 255)
local BLACK = Color(0, 0, 0, 255)

local fill = Color(0, 0, 0, 0)
local stroke = Color(0, 0, 0, 0)
local ink = Color(0, 0, 0, 0)
local ghostInk = Color(0, 0, 0, 0)

local TINTS = {
	success = "success",
	danger = "danger",
}

local VARIANTS = {}

function VARIANTS.default(_, hover)
	local colors = UI.colors

	UI:Blend(fill, hover, colors.raised, colors.hover)
	UI:Blend(stroke, hover, colors.border, colors.borderHover)

	return colors.text
end

local function tinted(button, hover)
	local color = button.color or UI.colors[TINTS[button.variant]]

	UI:Tint(fill, color, Lerp(hover, TINT_IDLE, TINT_HOVER))
	UI:Tint(stroke, color, ALPHA_MAX)

	return color
end

VARIANTS.success = tinted
VARIANTS.danger = tinted

function VARIANTS.primary(button, hover)
	local color = button.color or UI.colors.accent

	UI:Tint(fill, color, Lerp(hover, PRIMARY_IDLE, PRIMARY_HOVER))
	UI:Tint(stroke, color, ALPHA_MAX)

	return UI.colors.text
end

function VARIANTS.solid(button, hover)
	local color = button.color or UI.colors.accent

	UI:Blend(fill, hover * SOLID_LIGHTEN, color, WHITE)
	stroke.a = 0

	return UI:ContrastText(color)
end

function VARIANTS.ghost(button, hover)
	local colors = UI.colors

	UI:Tint(fill, button.hoverColor and colors[button.hoverColor] or colors.hover, (button.hoverColor and TINT_HOVER or ALPHA_MAX) * hover)
	stroke.a = 0

	return UI:Blend(ghostInk, hover, colors.muted, button.hoverColor and colors[button.hoverColor] or colors.text)
end

local function darken(color, fraction)
	local alpha = color.a

	UI:Blend(color, fraction, color, BLACK)
	color.a = alpha
end

local BUTTON = {}

function BUTTON:Init()
	self:SetText("")
	self:SetTall(UI:Metric("buttonHeight"))
	self.label = ""
	self.font = "Button"
	self.variant = "default"
	self.hover = 0
	self.press = 0
end

function BUTTON:SetLabel(text)
	self.label = text or ""
end

function BUTTON:GetLabel()
	return self.label
end

function BUTTON:SetVariant(variant)
	self.variant = VARIANTS[variant] and variant or "default"
end

function BUTTON:SetIcon(name)
	self.icon = name
end

function BUTTON:SetColor(color)
	self.color = color
end

function BUTTON:SetHoverColor(name)
	self.hoverColor = name
end

function BUTTON:SetLabelFont(font)
	self.font = font
end

function BUTTON:ContentWidth()
	local iconSize = self.icon and self:GetTall() * ICON_RATIO or 0
	local textWidth = self.label ~= "" and UI:TextSize(self.label, self.font) or 0
	local gap = (self.icon and self.label ~= "") and UI:Scale(ICON_GAP) or 0

	return iconSize + gap + textWidth, iconSize, gap
end

function BUTTON:SizeToLabel()
	self:SetWide(self:ContentWidth() + UI:Scale(LABEL_PADDING) * 2)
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

function BUTTON:Paint(width, height)
	local enabled = self:IsEnabled()
	local alpha = enabled and 1 or DISABLED_ALPHA

	self.hover = UI:Approach(self.hover, (enabled and self:IsHovered()) and 1 or 0, HOVER_SPEED)
	self.press = UI:Approach(self.press, self:IsDown() and 1 or 0, PRESS_SPEED)

	local source = VARIANTS[self.variant](self, self.hover)

	darken(fill, self.press * PRESS_DARKEN)
	fill.a = fill.a * alpha
	stroke.a = stroke.a * alpha

	if fill.a > 0 then
		UI:Box(0, 0, width, height, fill, self.radius)
	end

	if stroke.a > 0 then
		UI:Outline(0, 0, width, height, stroke, self.radius)
	end

	ink.r, ink.g, ink.b, ink.a = source.r, source.g, source.b, source.a * alpha
	self:PaintContent(width, height, ink)

	return true
end

vgui.Register("DarkRP.Button", BUTTON, "DButton")

local ICON_BUTTON = {}

function ICON_BUTTON:Init()
	self:SetSize(UI:Metric("buttonHeight"), UI:Metric("buttonHeight"))
	self.variant = "ghost"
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
