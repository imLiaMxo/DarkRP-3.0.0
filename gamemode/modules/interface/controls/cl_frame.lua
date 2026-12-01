local UI = DarkRP.UI

local math = math
local OPEN_DURATION = 0.18
local CLOSE_DURATION = 0.12
local ALPHA_MAX = 255
local CLOSE_RATIO = 0.64
local ICON_RATIO = 0.38
local ICON_GAP = 10
local SUBTITLE_GAP = 12
local DIVIDER_HEIGHT = 16
local GLOW_SIZE = 4
local GLOW_ALPHA = 20
local ACTION_MIN_WIDTH = 88

local glowColor = Color(0, 0, 0, 0)

local FRAME = {}

function FRAME:Init()
	self.heading = ""
	self.subtitle = ""
	self.draggable = true
	self.closing = false
	self.closeButton = UI:IconButton(self, "close", function() self:Close() end)
	self.closeButton:SetHoverColor("danger")
	self:ApplyPadding()
	self:SetAlpha(0)
	self:AlphaTo(ALPHA_MAX, OPEN_DURATION)
end

function FRAME:ApplyPadding()
	local padding = UI:Metric("padding")
	local footer = IsValid(self.footer) and self.footer:GetTall() or 0

	self:DockPadding(padding, UI:Metric("headerHeight") + padding, padding, padding + footer)
end

function FRAME:SetHeading(text)
	self.heading = text or ""
end

function FRAME:GetHeading()
	return self.heading
end

function FRAME:SetSubtitle(text)
	self.subtitle = text or ""
end

function FRAME:SetIcon(name)
	self.icon = name
end

function FRAME:SetDraggable(draggable)
	self.draggable = draggable
end

function FRAME:GetDraggable()
	return self.draggable
end

function FRAME:IsClosing()
	return self.closing
end

function FRAME:Footer()
	if IsValid(self.footer) then return self.footer end

	local padding = UI:Metric("padding")
	local height = UI:Metric("footerHeight")
	local inset = (height - UI:Metric("buttonHeight")) / 2

	self.footer = vgui.Create("Panel", self)
	self.footer:SetTall(height)
	self.footer:DockPadding(padding, inset, padding, inset)
	self:ApplyPadding()
	self:InvalidateLayout()

	return self.footer
end

function FRAME:AddAction(label, onClick, variant, icon)
	local button = UI:Button(self:Footer(), label, onClick, variant, icon)

	button:Dock(RIGHT)
	button:DockMargin(UI:Metric("gap"), 0, 0, 0)
	button:SizeToLabel()
	button:SetWide(math.max(button:GetWide(), UI:Scale(ACTION_MIN_WIDTH)))

	return button
end

function FRAME:Close()
	if self.closing then return end

	self.closing = true

	if self.OnClose then
		self:OnClose()
	end

	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)
	self:AlphaTo(0, CLOSE_DURATION, 0, function()
		if not IsValid(self) then return end

		self:Remove()
	end)
end

function FRAME:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self.draggable then return end

	local cursorX, cursorY = self:CursorPos()
	if cursorY > UI:Metric("headerHeight") then return end

	self.dragX, self.dragY = cursorX, cursorY
	self:MouseCapture(true)
end

function FRAME:OnMouseReleased()
	self.dragX, self.dragY = nil, nil
	self:MouseCapture(false)
end

function FRAME:Think()
	if not self.dragX then return end

	if not input.IsMouseDown(MOUSE_LEFT) then
		self:OnMouseReleased()

		return
	end

	local mouseX, mouseY = input.GetCursorPos()
	local screenWidth, screenHeight = UI:ScreenSize()

	self:SetPos(math.Clamp(mouseX - self.dragX, 0, screenWidth - self:GetWide()), math.Clamp(mouseY - self.dragY, 0, screenHeight - self:GetTall()))
end

function FRAME:PerformLayout(width, height)
	local header = UI:Metric("headerHeight")
	local size = math.Round(header * CLOSE_RATIO)
	local inset = (header - size) / 2

	self.closeButton:SetSize(size, size)
	self.closeButton:SetPos(width - size - inset, inset)

	if not IsValid(self.footer) then return end

	self.footer:SetPos(0, height - self.footer:GetTall())
	self.footer:SetWide(width)
end

function FRAME:PaintTitle(x, middle)
	local colors = UI.colors
	local titleWidth = UI:Text(self.heading, "Heading", x, middle, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if self.subtitle == "" then return end

	local gap = UI:Scale(SUBTITLE_GAP)
	local dividerHeight = UI:Scale(DIVIDER_HEIGHT)

	UI:Hairline(x + titleWidth + gap, middle - dividerHeight / 2, dividerHeight, true)
	UI:Text(self.subtitle, "Body", x + titleWidth + gap * 2, middle, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function FRAME:PaintHeader(width, header)
	local colors = UI.colors
	local radius = UI:Metric("radiusLarge")
	local x = UI:Metric("padding")
	local middle = header / 2

	UI:BoxEx(0, 0, width, header, colors.header, radius, radius, 0, 0)
	UI:Hairline(0, header - 1, width)

	if self.icon then
		local size = math.Round(header * ICON_RATIO)
		local glow = header * GLOW_SIZE

		UI:Glow(x + size / 2 - glow / 2, middle - glow / 2, glow, glow, UI:Tint(glowColor, colors.accent, GLOW_ALPHA))
		UI:Icon(self.icon, x, middle, size, colors.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + size + UI:Scale(ICON_GAP)
	end

	self:PaintTitle(x, middle)
end

function FRAME:Paint(width, height)
	local colors = UI.colors
	local radius = UI:Metric("radiusLarge")

	UI:Shadow(0, 0, width, height, radius)
	UI:Blur(0, 0, width, height, radius)
	UI:Box(0, 0, width, height, colors.background, radius)
	self:PaintHeader(width, UI:Metric("headerHeight"))

	if IsValid(self.footer) then
		UI:Hairline(0, height - self.footer:GetTall(), width)
	end

	UI:Outline(0, 0, width, height, colors.border, radius)
end

vgui.Register("DarkRP.Frame", FRAME, "EditablePanel")

function UI:Frame(title, width, height, icon)
	local frame = vgui.Create("DarkRP.Frame")

	frame:SetSize(self:Scale(width), self:Scale(height))
	frame:Center()
	frame:SetHeading(title)
	frame:SetIcon(icon)
	frame:MakePopup()

	return frame
end
