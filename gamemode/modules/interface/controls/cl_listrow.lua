local UI = DarkRP.UI

local math = math
local HOVER_SPEED = 10
local HOVER_ALPHA = 14
local COLOR_MAX = 255
local ICON_GAP = 14
local CHEVRON_SCALE = 0.7

local ROW = {}

function ROW:Init()
	self:SetText("")
	self:SetTall(UI:Metric("rowHeight"))
	self.label = ""
	self.font = "Body"
	self.inset = UI:Metric("padding")
	self.hover = 0
	self.overlay = Color(255, 255, 255, 0)
	self.active = false
	self.flush = false
	self.chevron = false
end

function ROW:SetLabel(text)
	self.label = text
end

function ROW:GetLabel()
	return self.label
end

function ROW:SetIcon(name)
	self.icon = name
end

function ROW:SetDetail(text)
	self.detail = text
end

function ROW:SetActive(active)
	self.active = active
end

function ROW:IsActive()
	return self.active
end

function ROW:SetFlush(flush)
	self.flush = flush
end

function ROW:SetChevron(chevron)
	self.chevron = chevron
end

function ROW:SetInset(inset)
	self.inset = inset
end

function ROW:SetLabelFont(font)
	self.font = font
end

function ROW:SetHoverAccent(enabled)
	self.hoverAccent = enabled
end

function ROW:TintOverlay(accent)
	local overlay = self.overlay

	if not self.hoverAccent then
		overlay.r, overlay.g, overlay.b, overlay.a = COLOR_MAX, COLOR_MAX, COLOR_MAX, self.hover * HOVER_ALPHA

		return
	end

	overlay.r, overlay.g, overlay.b, overlay.a = accent.r, accent.g, accent.b, self.hover * COLOR_MAX
end

function ROW:ContentWidth()
	local iconSize = UI:Metric("iconSize")
	local width = self.inset * 2 + UI:TextSize(self.label, self.font)

	if self.icon then
		width = width + iconSize + UI:Scale(ICON_GAP)
	end

	if self.detail then
		width = width + UI:TextSize(self.detail, "Small") + UI:Metric("padding")
	end

	if self.chevron then
		width = width + iconSize
	end

	return width
end

function ROW:PaintBackground(width, height)
	local colors = UI.colors
	local radius = self.flush and 0 or nil
	local target = self:IsHovered() and 1 or 0

	self.hover = math.Approach(self.hover, target, FrameTime() * HOVER_SPEED)

	if self.active then
		UI:Box(0, 0, width, height, colors.accent, radius)
	end

	if self.hover > 0 then
		self:TintOverlay(colors.accent)
		UI:Box(0, 0, width, height, self.overlay, radius)
	end

	if self.active and self.flush then
		UI:Rect(0, 0, UI:Metric("accentWidth"), height, colors.accentBright)
	end
end

function ROW:Paint(width, height)
	local colors = UI.colors
	local iconSize = UI:Metric("iconSize")
	local lit = self.active or self:IsHovered()
	local color = lit and colors.text or colors.muted
	local middle = height / 2
	local x = self.inset
	local right = width - self.inset

	self:PaintBackground(width, height)

	if self.icon then
		UI:Icon(self.icon, x, middle, iconSize, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + iconSize + UI:Scale(ICON_GAP)
	end

	UI:Text(self.label, self.font, x, middle, lit and colors.text or self.labelColor or colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if self.chevron then
		local size = iconSize * CHEVRON_SCALE

		UI:Icon("chevron_right", right, middle, size, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		right = right - size - UI:Metric("gap")
	end

	if self.detail then
		UI:Text(self.detail, "Small", right, middle, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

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
