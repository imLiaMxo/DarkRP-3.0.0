local UI = DarkRP.UI

local ICON_GAP = 12
local CLOSE_INSET = 6

local FRAME = {}

function FRAME:Init()
	local header = UI:Metric("headerHeight")
	local inset = UI:Scale(CLOSE_INSET)

	self:SetTitle("")
	self:ShowCloseButton(false)
	self.heading = ""
	self.closeButton = UI:IconButton(self, "close", function() self:Close() end)
	self.closeButton:SetSize(header - inset * 2, header - inset * 2)
	self:ApplyPadding()
end

function FRAME:ApplyPadding()
	local padding = UI:Metric("padding")
	local footer = IsValid(self.footer) and self.footer:GetTall() or 0

	self:DockPadding(padding, UI:Metric("headerHeight") + padding, padding, padding + footer)
end

function FRAME:SetHeading(text)
	self.heading = text
end

function FRAME:GetHeading()
	return self.heading
end

function FRAME:SetIcon(name)
	self.icon = name
end

function FRAME:Footer()
	if IsValid(self.footer) then return self.footer end

	local padding = UI:Metric("padding")
	local height = UI:Metric("footerHeight")
	local inset = (height - UI:Metric("buttonHeight")) / 2

	self.footer = UI:Panel(self, false)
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

	return button
end

function FRAME:OnMousePressed()
	local _, cursorY = self:LocalCursorPos()
	if cursorY > UI:Metric("headerHeight") or not self:GetDraggable() then return end

	self.Dragging = {gui.MouseX() - self.x, gui.MouseY() - self.y}
	self:MouseCapture(true)
end

function FRAME:PerformLayout(width, height)
	local inset = UI:Scale(CLOSE_INSET)

	self.closeButton:SetPos(width - self.closeButton:GetWide() - inset, inset)

	if not IsValid(self.footer) then return end

	self.footer:SetPos(0, height - self.footer:GetTall())
	self.footer:SetWide(width)
end

function FRAME:PaintHeader(width, header)
	local colors = UI.colors
	local radius = UI:Metric("radius")
	local padding = UI:Metric("padding")

	UI:BoxEx(0, 0, width, header, colors.surface, radius, radius, 0, 0)

	if not self.icon then
		UI:Heading(self.heading, padding, 0, header)

		return
	end

	local iconSize = UI:Metric("iconSize")

	UI:Rect(0, 0, UI:Metric("accentWidth"), header, colors.accentBright)
	UI:Icon(self.icon, padding, header / 2, iconSize, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI:Text(self.heading, "Heading", padding + iconSize + UI:Scale(ICON_GAP), header / 2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function FRAME:Paint(width, height)
	local colors = UI.colors
	local radius = UI:Metric("radius")

	UI:Surface(0, 0, width, height, colors.background, nil, true)
	self:PaintHeader(width, UI:Metric("headerHeight"))

	if not IsValid(self.footer) then return end

	local footer = self.footer:GetTall()

	UI:BoxEx(0, height - footer, width, footer, colors.surface, 0, 0, radius, radius)
end

vgui.Register("DarkRP.Frame", FRAME, "DFrame")

function UI:Frame(title, width, height, icon)
	local frame = vgui.Create("DarkRP.Frame")

	frame:SetSize(self:Scale(width), self:Scale(height))
	frame:Center()
	frame:SetHeading(title)
	frame:SetIcon(icon)
	frame:MakePopup()

	return frame
end
