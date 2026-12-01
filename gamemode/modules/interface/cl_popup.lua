local UI = DarkRP.UI

local math = math
local MENU_MIN_WIDTH = 200
local MENU_ROW_HEIGHT = 38
local SPACER_HEIGHT = 11
local SPACER_LINE = 1
local EDGE_MARGIN = 8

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
	local inset = UI:Metric("padding")

	UI:Rect(inset, math.floor(height / 2), width - inset * 2, UI:Scale(SPACER_LINE), UI.colors.border)
end

function MENU:Init()
	self.rows = {}
	self.contentHeight = 0
	self.minWidth = UI:Scale(MENU_MIN_WIDTH)
	self.opened = false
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
	row.labelColor = UI.colors.muted
	row:SetHoverAccent(true)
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
		width = math.max(width, row:ContentWidth())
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
end

function MENU:Paint(width, height)
	UI:Surface(0, 0, width, height, UI.colors.background)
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
