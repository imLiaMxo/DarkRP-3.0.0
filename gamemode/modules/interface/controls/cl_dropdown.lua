local UI = DarkRP.UI

local TEXT_INSET = 12
local ICON_GAP = 10
local CHEVRON_SCALE = 0.7
local MENU_GAP = 4

local DROPDOWN = {}

function DROPDOWN:Init()
	self:SetText("")
	self:SetTall(UI:Metric("buttonHeight"))
	self.choices = {}
	self.placeholder = ""
end

function DROPDOWN:AddChoice(label, value, selected, icon)
	local index = #self.choices + 1

	self.choices[index] = {label = label, value = value, icon = icon}

	if selected then
		self:ChooseOptionID(index, true)
	end

	return index
end

function DROPDOWN:Clear()
	self.choices = {}
	self.selected = nil
end

function DROPDOWN:SetPlaceholder(text)
	self.placeholder = text
end

function DROPDOWN:SetValue(text)
	self.placeholder = text
	self.selected = nil
end

function DROPDOWN:GetSelectedID()
	return self.selected
end

function DROPDOWN:GetSelected()
	local choice = self.choices[self.selected]
	if not choice then return nil end

	return choice.label, choice.value
end

function DROPDOWN:ChooseOptionID(index, silent)
	local choice = self.choices[index]
	if not choice then return end

	self.selected = index

	if silent or not self.OnSelect then return end

	self:OnSelect(index, choice.label, choice.value)
end

function DROPDOWN:IsMenuOpen()
	return IsValid(self.menu)
end

function DROPDOWN:OpenMenu()
	local menu = UI:ContextMenu()
	local x, y = self:LocalToScreen(0, self:GetTall() + UI:Scale(MENU_GAP))

	for index, choice in ipairs(self.choices) do
		local row = menu:AddOption(choice.label, function() self:ChooseOptionID(index) end, choice.icon)

		row:SetActive(index == self.selected)
	end

	menu:SetMinWidth(self:GetWide())
	menu:Open(x, y)
	self.menu = menu
end

function DROPDOWN:DoClick()
	if self:IsMenuOpen() then
		self.menu:Close()

		return
	end

	self:OpenMenu()
end

function DROPDOWN:Paint(width, height)
	local colors = UI.colors
	local choice = self.choices[self.selected]
	local iconSize = UI:Metric("iconSize")
	local x = UI:Scale(TEXT_INSET)
	local middle = height / 2
	local lit = self:IsHovered() or self:IsMenuOpen()

	UI:Box(0, 0, width, height, lit and colors.hover or colors.raised)

	if choice and choice.icon then
		UI:Icon(choice.icon, x, middle, iconSize, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + iconSize + UI:Scale(ICON_GAP)
	end

	UI:Text(choice and choice.label or self.placeholder, "Body", x, middle, choice and colors.text or colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI:Icon("chevron_down", width - UI:Scale(TEXT_INSET), middle, iconSize * CHEVRON_SCALE, colors.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	return true
end

vgui.Register("DarkRP.Dropdown", DROPDOWN, "DButton")

function UI:Dropdown(parent, placeholder, onSelect)
	local dropdown = vgui.Create("DarkRP.Dropdown", parent)

	dropdown:SetPlaceholder(placeholder or "")

	if onSelect then
		dropdown.OnSelect = function(_, index, label, value) onSelect(value, label, index) end
	end

	return dropdown
end
