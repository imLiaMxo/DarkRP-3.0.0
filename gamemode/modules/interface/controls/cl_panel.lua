local UI = DarkRP.UI

local SCROLLBAR_WIDTH = 12
local SCROLLBAR_TRACK = 5
local DIVIDER_HEIGHT = 1
local AVATAR_RESOLUTION = 184

local PANEL = {}

function PANEL:Init()
	self.fill = "surface"
end

function PANEL:SetFill(name)
	self.fill = name
end

function PANEL:SetRadius(radius)
	self.radius = radius
end

function PANEL:Paint(width, height)
	if not self.fill then return end

	UI:Box(0, 0, width, height, UI.colors[self.fill], self.radius)
end

vgui.Register("DarkRP.Panel", PANEL, "DPanel")

local SCROLL = {}

local function paintTrack(_, width, height)
	local track = UI:Scale(SCROLLBAR_TRACK)

	UI:Box(width - track, 0, track, height, UI.colors.sunken, track / 2)
end

local function paintGrip(grip, width, height)
	local track = UI:Scale(SCROLLBAR_TRACK)
	local active = grip:IsHovered() or grip.Depressed

	UI:Box(width - track, 0, track, height, active and UI.colors.muted or UI.colors.border, track / 2)
end

function SCROLL:Init()
	local bar = self:GetVBar()

	bar:SetWide(UI:Scale(SCROLLBAR_WIDTH))
	bar:SetHideButtons(true)
	bar.Paint = paintTrack
	bar.btnGrip.Paint = paintGrip
end

vgui.Register("DarkRP.Scroll", SCROLL, "DScrollPanel")

function UI:Panel(parent, fill)
	local panel = vgui.Create("DarkRP.Panel", parent)

	panel:SetFill(fill == nil and "surface" or fill)

	return panel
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

function UI:Row(parent, height, fill)
	local row = self:Panel(parent, fill or false)

	row:Dock(TOP)
	row:SetTall(height or self:Metric("rowHeight"))
	row:DockMargin(0, 0, 0, self:Metric("gap"))

	return row
end

function UI:Field(parent, text, control)
	local row = self:Row(parent)
	local label = self:Label(row, text)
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
	divider:SetTall(self:Scale(DIVIDER_HEIGHT))
	divider:SetRadius(0)
	divider:DockMargin(0, self:Metric("gap"), 0, self:Metric("gap"))

	return divider
end

function UI:Avatar(parent, ply, size)
	local avatar = vgui.Create("AvatarImage", parent)

	avatar:SetSize(size, size)
	avatar:SetPlayer(ply, AVATAR_RESOLUTION)

	return avatar
end
