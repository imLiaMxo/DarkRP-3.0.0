local UI = DarkRP.UI

local math = math
local SCROLLBAR_WIDTH = 8
local SCROLLBAR_GRIP = 4
local SCROLL_STEP = 90
local SCROLL_DURATION = 0.25
local SCROLL_EASE = 0.3
local DIVIDER_HEIGHT = 1
local AVATAR_RESOLUTION = 184
local SECTION_HEADER = 40
local SECTION_PADDING = 14
local SECTION_ICON_SCALE = 0.9

local PANEL = {}

function PANEL:Init()
	self.fill = "surface"
	self.border = "border"
end

function PANEL:SetFill(name)
	self.fill = name
end

function PANEL:SetBorder(name)
	self.border = name
end

function PANEL:SetRadius(radius)
	self.radius = radius
end

function PANEL:Paint(width, height)
	if not self.fill then return end

	UI:Card(0, 0, width, height, UI.colors[self.fill], self.border and UI.colors[self.border], self.radius)
end

vgui.Register("DarkRP.Panel", PANEL, "DPanel")

local SECTION = {}

function SECTION:Init()
	self.title = ""
	self.info = ""
	self:ApplyPadding()
end

function SECTION:ApplyPadding()
	local padding = UI:Scale(SECTION_PADDING)
	local top = self.title == "" and padding or UI:Scale(SECTION_HEADER)

	self:DockPadding(padding, top, padding, padding)
end

function SECTION:SetTitle(text)
	self.title = string.upper(text or "")
	self:ApplyPadding()
end

function SECTION:FitRows(count, rowHeight)
	local padding = UI:Scale(SECTION_PADDING)
	local top = self.title == "" and padding or UI:Scale(SECTION_HEADER)
	local gap = UI:Metric("gap")

	self:SetTall(top + count * ((rowHeight or UI:Metric("rowHeight")) + gap) - gap + padding)
end

function SECTION:SetInfo(text)
	self.info = text or ""
end

function SECTION:SetIcon(name)
	self.icon = name
end

function SECTION:Paint(width, height)
	local colors = UI.colors

	UI:Card(0, 0, width, height, colors.surface, colors.border, UI:Metric("radiusLarge"))

	if self.title == "" then return end

	local padding = UI:Scale(SECTION_PADDING)
	local middle = UI:Scale(SECTION_HEADER) / 2
	local x = padding

	if self.icon then
		local size = UI:Metric("iconSize") * SECTION_ICON_SCALE

		UI:Icon(self.icon, x, middle, size, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + size + UI:Metric("gap")
	end

	UI:Text(self.title, "Section", x, middle, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI:Text(self.info, "Small", width - padding, middle, colors.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

vgui.Register("DarkRP.Section", SECTION, "DPanel")

local SCROLL = {}

local function paintTrack()
	return true
end

local function paintGrip(grip, width, height)
	local size = UI:Scale(SCROLLBAR_GRIP)
	local active = grip:IsHovered() or grip.Depressed

	UI:Box(width - size, 0, size, height, active and UI.colors.borderHover or UI.colors.border, size / 2)

	return true
end

function SCROLL:Init()
	local bar = self:GetVBar()

	bar:SetWide(UI:Scale(SCROLLBAR_WIDTH))
	bar:SetHideButtons(true)
	bar.Paint = paintTrack
	bar.btnGrip.Paint = paintGrip
	self.scrollTarget = 0
	self.lastWheel = 0
end

function SCROLL:OnMouseWheeled(delta)
	local bar = self:GetVBar()
	local now = SysTime()
	local base = now - self.lastWheel < SCROLL_DURATION and self.scrollTarget or bar:GetScroll()

	self.scrollTarget = math.Clamp(base - delta * UI:Scale(SCROLL_STEP), 0, bar.CanvasSize or 0)
	self.lastWheel = now
	bar:AnimateTo(self.scrollTarget, SCROLL_DURATION, 0, SCROLL_EASE)

	return true
end

vgui.Register("DarkRP.Scroll", SCROLL, "DScrollPanel")

function UI:Panel(parent, fill)
	local panel = vgui.Create("DarkRP.Panel", parent)

	panel:SetFill(fill == nil and "surface" or fill)

	return panel
end

function UI:Section(parent, title, icon)
	local section = vgui.Create("DarkRP.Section", parent)

	section:SetTitle(title)
	section:SetIcon(icon)

	return section
end

function UI:Scroll(parent)
	return vgui.Create("DarkRP.Scroll", parent)
end

function UI:Label(parent, text, font, color)
	local label = vgui.Create("DLabel", parent)

	label:SetFont(self:Font(font or "Body"))
	label:SetTextColor(color or self.colors.text)
	label:SetText(text)
	label:SizeToContents()

	return label
end

function UI:CaptionLabel(parent, text, color)
	local label = self:Label(parent, string.upper(text), "Caption", color or self.colors.faint)

	label:Dock(TOP)
	label:DockMargin(0, self:Metric("gap"), 0, self:Metric("gap"))

	return label
end

function UI:Row(parent, height, fill)
	local row = self:Panel(parent, fill or false)

	row:Dock(TOP)
	row:SetTall(height or self:Metric("rowHeight"))
	row:DockMargin(0, 0, 0, self:Metric("gap"))

	return row
end

function UI:Field(parent, text, control)
	local row = self:Row(parent)
	local label = self:Label(row, text, "Body", self.colors.text)
	local inset = math.max((row:GetTall() - control:GetTall()) / 2, 0)

	label:Dock(FILL)
	control:SetParent(row)
	control:Dock(RIGHT)
	control:DockMargin(self:Metric("gap"), inset, 0, inset)

	return row, label
end

function UI:Divider(parent)
	local divider = self:Panel(parent, "border")

	divider:Dock(TOP)
	divider:SetTall(DIVIDER_HEIGHT)
	divider:SetRadius(0)
	divider:SetBorder(false)
	divider:DockMargin(0, self:Metric("gap"), 0, self:Metric("gap"))

	return divider
end

function UI:Avatar(parent, ply, size)
	local avatar = vgui.Create("AvatarImage", parent)

	avatar:SetSize(size, size)
	avatar:SetPlayer(ply, AVATAR_RESOLUTION)

	return avatar
end
