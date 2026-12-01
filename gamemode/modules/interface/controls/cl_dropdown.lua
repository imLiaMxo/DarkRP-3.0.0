local UI = DarkRP.UI

local TEXT_INSET = 10
local ICON_RATIO = 0.42
local ICON_GAP = 8
local CHEVRON_RATIO = 0.34
local MENU_GAP = 4
local HOVER_SPEED = 14

local stroke = Color(0, 0, 0, 0)

local DROPDOWN = {}

function DROPDOWN:Init()
	self:SetText("")
	self:SetTall(UI:Metric("buttonHeight"))
	self.choices = {}
	self.placeholder = ""
	self.hover = 0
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

		row:SetCheckable(true)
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
	local open = self:IsMenuOpen()
	local x = UI:Scale(TEXT_INSET)
	local middle = height / 2

	self.hover = UI:Approach(self.hover, self:IsHovered() and 1 or 0, HOVER_SPEED)
	UI:Blend(stroke, self.hover, colors.border, colors.borderHover)
	UI:Card(0, 0, width, height, colors.sunken, open and colors.accent or stroke)

	if choice and choice.icon then
		local size = height * ICON_RATIO

		UI:Icon(choice.icon, x, middle, size, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + size + UI:Scale(ICON_GAP)
	end

	UI:Text(choice and choice.label or self.placeholder, "Body", x, middle, choice and colors.text or colors.faint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI:Icon(open and "chevron_up" or "chevron_down", width - UI:Scale(TEXT_INSET), middle, height * CHEVRON_RATIO, colors.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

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
