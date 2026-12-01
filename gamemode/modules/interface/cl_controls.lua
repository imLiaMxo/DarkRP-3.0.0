local UI = DarkRP.UI

local surface = surface
local HOVER_OVERLAY = 22
local DISABLED_ALPHA = 110
local SCROLLBAR_WIDTH = 6
local CLOSE_GLYPH = "✕"

local BUTTON_FILLS = {
	default = "raised",
	primary = "accent",
	success = "success",
	danger = "danger",
}

local FRAME = {}

function FRAME:Init()
	local header = UI:Metric("headerHeight")
	local padding = UI:Metric("padding")

	self:SetTitle("")
	self:ShowCloseButton(false)
	self:DockPadding(padding, header + padding, padding, padding)
	self.heading = ""
	self.closeButton = vgui.Create("DButton", self)
	self.closeButton:SetText("")
	self.closeButton:SetSize(header, header)
	self.closeButton.DoClick = function() self:Close() end
	self.closeButton.Paint = function(button, width, height)
		local color = button:IsHovered() and UI.colors.danger or UI.colors.muted

		UI:Text(CLOSE_GLYPH, "Heading", width / 2, height / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function FRAME:SetHeading(text)
	self.heading = text
end

function FRAME:PerformLayout(width, height)
	self.BaseClass.PerformLayout(self, width, height)
	self.closeButton:SetPos(width - self.closeButton:GetWide(), 0)
end

function FRAME:Paint(width, height)
	local header = UI:Metric("headerHeight")

	UI:Box(0, 0, width, height, UI.colors.background)
	UI:Box(0, 0, width, header, UI.colors.surface)
	UI:Text(self.heading, "Heading", UI:Metric("padding"), header / 2, UI.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

vgui.Register("DarkRP.Frame", FRAME, "DFrame")

local BUTTON = {}

function BUTTON:Init()
	self:SetText("")
	self:SetTall(UI:Metric("buttonHeight"))
	self.label = ""
	self.variant = "default"
end

function BUTTON:SetLabel(text)
	self.label = text
end

function BUTTON:SetVariant(variant)
	self.variant = BUTTON_FILLS[variant] and variant or "default"
end

function BUTTON:Paint(width, height)
	local enabled = self:IsEnabled()
	local fill = UI.colors[BUTTON_FILLS[self.variant]]

	UI:Box(0, 0, width, height, fill)

	if enabled and self:IsHovered() then
		surface.SetDrawColor(255, 255, 255, HOVER_OVERLAY)
		surface.DrawRect(0, 0, width, height)
	end

	if not enabled then
		surface.SetDrawColor(0, 0, 0, DISABLED_ALPHA)
		surface.DrawRect(0, 0, width, height)
	end

	UI:Text(self.label, "BodyBold", width / 2, height / 2, UI.colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return true
end

vgui.Register("DarkRP.Button", BUTTON, "DButton")

local PANEL = {}

function PANEL:Init()
	self.fill = "surface"
end

function PANEL:SetFill(name)
	self.fill = name
end

function PANEL:Paint(width, height)
	if not self.fill then return end

	UI:Box(0, 0, width, height, UI.colors[self.fill])
end

vgui.Register("DarkRP.Panel", PANEL, "DPanel")

local SCROLL = {}

function SCROLL:Init()
	local bar = self:GetVBar()

	bar:SetWide(UI:Scale(SCROLLBAR_WIDTH))
	bar:SetHideButtons(true)
	bar.Paint = function(_, width, height)
		UI:Box(0, 0, width, height, UI.colors.surface)
	end
	bar.btnGrip.Paint = function(_, width, height)
		UI:Box(0, 0, width, height, UI.colors.border)
	end
end

vgui.Register("DarkRP.Scroll", SCROLL, "DScrollPanel")

local ENTRY = {}

function ENTRY:Init()
	self:SetTall(UI:Metric("buttonHeight"))
	self:SetFont(UI:Font("Body"))
	self:SetDrawLanguageID(false)
	self:SetPaintBackground(false)
end

function ENTRY:Paint(width, height)
	local colors = UI.colors

	UI:Box(0, 0, width, height, colors.raised)

	if self:HasFocus() then
		UI:Outline(0, 0, width, height, colors.accent)
	end

	local placeholder = self:GetPlaceholderText()

	if placeholder and self:GetText() == "" then
		UI:Text(placeholder, "Body", UI:Metric("gap"), height / 2, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	self:DrawTextEntryText(colors.text, colors.accent, colors.text)
end

vgui.Register("DarkRP.TextEntry", ENTRY, "DTextEntry")

function UI:Frame(title, width, height)
	local frame = vgui.Create("DarkRP.Frame")

	frame:SetSize(self:Scale(width), self:Scale(height))
	frame:Center()
	frame:SetHeading(title)
	frame:MakePopup()

	return frame
end

function UI:Button(parent, label, onClick, variant)
	local button = vgui.Create("DarkRP.Button", parent)

	button:SetLabel(label)
	button:SetVariant(variant)
	button.DoClick = onClick

	return button
end

function UI:Label(parent, text, font, color)
	local label = vgui.Create("DLabel", parent)

	label:SetFont(self:Font(font or "Body"))
	label:SetTextColor(color or self.colors.text)
	label:SetText(text)
	label:SizeToContents()

	return label
end

function UI:Panel(parent, fill)
	local panel = vgui.Create("DarkRP.Panel", parent)

	panel:SetFill(fill == nil and "surface" or fill)

	return panel
end

function UI:Scroll(parent)
	return vgui.Create("DarkRP.Scroll", parent)
end

function UI:TextEntry(parent, placeholder)
	local entry = vgui.Create("DarkRP.TextEntry", parent)

	entry:SetPlaceholderText(placeholder or "")

	return entry
end

function UI:Row(parent, height, fill)
	local row = self:Panel(parent, fill or false)

	row:Dock(TOP)
	row:SetTall(height or self:Metric("rowHeight"))
	row:DockMargin(0, 0, 0, self:Metric("gap"))

	return row
end
