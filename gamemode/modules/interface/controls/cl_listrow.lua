local UI = DarkRP.UI

local math = math
local HOVER_SPEED = 14
local SELECT_SPEED = 14
local SETTLED = 0.01
local ALPHA_MAX = 255
local SELECT_TINT = 24
local MARKER_LENGTH = 0.5
local ICON_RATIO = 0.42
local ICON_GAP = 12
local ARROW_RATIO = 0.3
local ARROW_TRAVEL = 4
local SUBTITLE_NUDGE = 1

local fill = Color(0, 0, 0, 0)
local stroke = Color(0, 0, 0, 0)
local ink = Color(0, 0, 0, 0)
local iconInk = Color(0, 0, 0, 0)

local ROW = {}

function ROW:Init()
	self:SetText("")
	self:SetTall(UI:Metric("rowHeight"))
	self.label = ""
	self.font = "Body"
	self.inset = UI:Scale(ICON_GAP)
	self.hover = 0
	self.select = 0
	self.active = false
	self.chevron = false
	self.card = false
end

function ROW:SetLabel(text)
	self.label = text or ""
end

function ROW:GetLabel()
	return self.label
end

function ROW:SetSubtitle(text)
	self.subtitle = text
end

function ROW:SetIcon(name)
	self.icon = name
end

function ROW:SetDetail(text)
	self.detail = text
end

function ROW:SetActive(active)
	self.active = active == true
end

function ROW:IsActive()
	return self.active
end

function ROW:SetChevron(chevron)
	self.chevron = chevron
end

function ROW:SetCard(card)
	self.card = card
end

function ROW:SetColor(color)
	self.color = color
end

function ROW:SetCheckable(checkable)
	self.checkable = checkable
end

function ROW:SetInset(inset)
	self.inset = inset
end

function ROW:SetLabelFont(font)
	self.font = font
end

function ROW:IconSize()
	return math.Round(self:GetTall() * ICON_RATIO)
end

function ROW:ContentWidth()
	local width = self.inset * 2 + UI:TextSize(self.label, self.font)

	if self.icon then
		width = width + self:IconSize() + UI:Scale(ICON_GAP)
	end

	if self.detail then
		width = width + UI:TextSize(self.detail, "Small") + UI:Scale(ICON_GAP)
	end

	if self.chevron or self.checkable then
		width = width + self:IconSize() + UI:Scale(ICON_GAP)
	end

	return width
end

function ROW:Accent()
	return self.color or UI.colors.accent
end

function ROW:PaintMarker(height)
	local thickness = UI:Metric("accentWidth")
	local length = height * MARKER_LENGTH

	UI:Box(0, (height - length) / 2, thickness, length, self:Accent(), thickness / 2)
end

function ROW:PaintBackground(width, height)
	local colors = UI.colors
	local hover = self.hover * (1 - self.select)

	if self.card then
		UI:Blend(fill, self.hover, colors.raised, colors.hover)
		UI:Blend(stroke, self.hover, colors.border, colors.borderHover)
		UI:Card(0, 0, width, height, fill, stroke)

		return
	end

	if hover > SETTLED then
		UI:Box(0, 0, width, height, UI:Tint(fill, colors.hover, ALPHA_MAX * hover))
	end

	if self.select <= SETTLED or self.indicated or self.checkable then return end

	UI:Box(0, 0, width, height, UI:Tint(fill, self:Accent(), SELECT_TINT * self.select))
	self:PaintMarker(height)
end

function ROW:PaintLabel(x, height)
	local colors = UI.colors
	local middle = height / 2

	if not self.subtitle then
		UI:Text(self.label, self.font, x, middle, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		return
	end

	local nudge = UI:Scale(SUBTITLE_NUDGE)

	UI:Text(self.label, "BodyBold", x, middle + nudge, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	UI:Text(self.subtitle, "Small", x, middle + nudge, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

function ROW:PaintTrailing(width, height)
	local colors = UI.colors
	local right = width - self.inset
	local middle = height / 2

	if self.checkable and self.active then
		UI:Icon("check", right, middle, self:IconSize(), self:Accent(), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		return
	end

	if self.chevron then
		local size = height * ARROW_RATIO

		UI:Icon("chevron_right", right + self.hover * UI:Scale(ARROW_TRAVEL), middle, size, self.card and self:Accent() or colors.faint, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		right = right - size - UI:Scale(ICON_GAP)
	end

	if self.detail then
		UI:Text(self.detail, "Small", right, middle, colors.faint, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

function ROW:Paint(width, height)
	local colors = UI.colors
	local x = self.inset

	self.hover = UI:Approach(self.hover, self:IsHovered() and 1 or 0, HOVER_SPEED)
	self.select = UI:Approach(self.select, self.active and 1 or 0, SELECT_SPEED)
	self:PaintBackground(width, height)

	UI:Blend(ink, self.card and 1 or math.max(self.hover, self.select), self.color or colors.muted, self.color or colors.text)
	UI:Blend(iconInk, self.checkable and 0 or self.select, ink, self:Accent())

	if self.icon then
		local size = self:IconSize()

		UI:Icon(self.icon, x, height / 2, size, iconInk, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + size + UI:Scale(ICON_GAP)
	end

	self:PaintLabel(x, height)
	self:PaintTrailing(width, height)

	return true
end

vgui.Register("DarkRP.ListRow", ROW, "DButton")

function UI:ListRow(parent, label, icon, onClick)
	local row = vgui.Create("DarkRP.ListRow", parent)

	row:Dock(TOP)
	row:SetLabel(label)
	row:SetIcon(icon)
	row.DoClick = onClick

	return row
end

function UI:ActionRow(parent, label, icon, onClick, subtitle)
	local row = self:ListRow(parent, label, icon, onClick)

	row:SetCard(true)
	row:SetChevron(true)
	row:SetSubtitle(subtitle)
	row:DockMargin(0, 0, 0, self:Metric("gap") / 2)

	return row
end
