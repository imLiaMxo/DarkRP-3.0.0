local UI = DarkRP.UI

local math = math
local MENU_MIN_WIDTH = 190
local MENU_ROW_HEIGHT = 32
local MENU_PADDING = 4
local MENU_SHADOW = 18
local SPACER_HEIGHT = 9
local EDGE_MARGIN = 8
local OPEN_DURATION = 0.1
local ALPHA_MAX = 255

local LAYER = {}

function LAYER:Init()
	self:SetSize(ScrW(), ScrH())
	self:SetDrawOnTop(true)
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)
end

function LAYER:OnMousePressed()
	self:Remove()
end

vgui.Register("DarkRP.PopupLayer", LAYER, "EditablePanel")

local MENU = {}

local function paintSpacer(_, width, height)
	UI:Hairline(0, math.floor(height / 2), width)
end

function MENU:Init()
	local padding = UI:Scale(MENU_PADDING)

	self.rows = {}
	self.contentHeight = padding * 2
	self.minWidth = UI:Scale(MENU_MIN_WIDTH)
	self.opened = false
	self:DockPadding(padding, padding, padding, padding)
	self:SetVisible(false)
end

function MENU:AddOption(label, callback, icon)
	local row = UI:ListRow(self, label, icon, function()
		self:Close()

		if callback then
			callback()
		end
	end)

	row:SetTall(UI:Scale(MENU_ROW_HEIGHT))
	self.rows[#self.rows + 1] = row
	self.contentHeight = self.contentHeight + row:GetTall()

	return row
end

function MENU:AddSpacer()
	local spacer = vgui.Create("Panel", self)

	spacer:Dock(TOP)
	spacer:SetTall(UI:Scale(SPACER_HEIGHT))
	spacer.Paint = paintSpacer
	self.contentHeight = self.contentHeight + spacer:GetTall()

	return spacer
end

function MENU:SetMinWidth(width)
	self.minWidth = width
end

function MENU:Close()
	if self.pinned then return end

	local layer = self:GetParent()

	if self.opened and IsValid(layer) then
		layer:Remove()

		return
	end

	self:Remove()
end

function MENU:Fit()
	local width = self.minWidth

	for _, row in ipairs(self.rows) do
		width = math.max(width, row:ContentWidth() + UI:Scale(MENU_PADDING) * 2)
	end

	self:SetSize(width, self.contentHeight)

	return width, self.contentHeight
end

function MENU:Pin(parent, x, y)
	self.pinned = true
	self.opened = true
	self:SetParent(parent)
	self:Fit()
	self:SetPos(x, y)
	self:SetVisible(true)
end

function MENU:Open(x, y)
	if #self.rows == 0 then
		self:Close()

		return
	end

	local screenWidth, screenHeight = ScrW(), ScrH()
	local margin = UI:Scale(EDGE_MARGIN)

	if not x then
		x, y = input.GetCursorPos()
	end

	self.opened = true
	self:SetParent(vgui.Create("DarkRP.PopupLayer"))

	local width, height = self:Fit()

	self:SetPos(math.Clamp(x, margin, screenWidth - width - margin), math.Clamp(y, margin, screenHeight - height - margin))
	self:SetVisible(true)
	self:SetAlpha(0)
	self:AlphaTo(ALPHA_MAX, OPEN_DURATION)
end

function MENU:Paint(width, height)
	local colors = UI.colors

	UI:Shadow(0, 0, width, height, nil, UI:Scale(MENU_SHADOW))
	UI:Card(0, 0, width, height, colors.header, colors.borderHover)
end

vgui.Register("DarkRP.ContextMenu", MENU, "EditablePanel")

function UI:ContextMenu()
	local menu = vgui.Create("DarkRP.ContextMenu")

	timer.Simple(0, function()
		if IsValid(menu) and not menu.opened then
			menu:Remove()
		end
	end)

	return menu
end
