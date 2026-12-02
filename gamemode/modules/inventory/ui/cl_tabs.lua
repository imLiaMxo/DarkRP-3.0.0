local Inventory = DarkRP.Inventory

local UI = DarkRP.Services:Get("UI")
if not UI then return end

local L = DarkRP.L
local Currency = DarkRP.Currency
local TAB_SIZE = 36
local TAB_GAP = 4
local HOVER_SPEED = 14
local UNDERLINE_SPEED = 16
local UNDERLINE_HEIGHT = 2
local UNDERLINE_INSET = 8
local HOVER_SWITCH = 0.35
local ICON_RATIO = 0.4
local FULL_FRACTION = 1

local fillColor = Color(0, 0, 0)
local textColor = Color(0, 0, 0)

local TABS = {}

function TABS:Init()
	self.hovers = {}
	self.labels = {}
	self.underline = 0
	self.bags = 0
	self.count = 0
	self:SetCursor("hand")

	UI:Tooltip(self, function(panel) return panel:Describe() end)
end

function TABS:SetRoot(root)
	self.root = root
end

function TABS:Stride()
	return UI:Scale(TAB_SIZE) + UI:Scale(TAB_GAP)
end

function TABS:FitWidth()
	return math.max(self.count * self:Stride() - UI:Scale(TAB_GAP), 0)
end

function TABS:TabAt(x)
	local stride = self:Stride()
	local index = math.floor(x / stride) + 1

	if x < 0 or index > self.count or x - (index - 1) * stride > UI:Scale(TAB_SIZE) then return nil end

	return index
end

function TABS:HoveredTab()
	if not self:IsHovered() then return nil end

	return self:TabAt((self:CursorPos()))
end

function TABS:Describe()
	local index = self:HoveredTab()
	local own = Inventory:GetOwn()

	if not index or not own then return nil end
	if index > self.bags then return L("inventory.bag_buy_tip", Currency:FormatMajor(Inventory:NextBagPrice())), "" end

	local first, last = Inventory:BagRange(index)

	return Inventory:GetBagName(index), L("inventory.used", Inventory:UsedSlots(own, first, last), Inventory:BagSlots())
end

function TABS:Refresh()
	local bags = Inventory:GetBagCount()
	local count = bags + (Inventory:CanBuyBag() and 1 or 0)

	if bags == self.bags and count == self.count then return end

	self.bags = bags
	self.count = count
	self.labels = {}

	for index = 1, bags do
		self.labels[index] = tostring(index)
	end

	self:SetWide(self:FitWidth())

	if IsValid(self:GetParent()) then
		self:GetParent():InvalidateLayout()
	end
end

function TABS:WatchDrag(hovered)
	local root = self.root
	local waiting = Inventory.Drag:GetActive() and hovered and hovered <= self.bags and hovered ~= root.bag

	if not waiting then
		self.dragTab = nil

		return
	end

	if self.dragTab ~= hovered then
		self.dragTab = hovered
		self.dragSince = SysTime()
	elseif SysTime() - self.dragSince >= HOVER_SWITCH then
		root:SetBag(hovered)
	end
end

function TABS:Think()
	local hovered = self:HoveredTab()
	local active = self.root and self.root.bag or 1

	if hovered ~= self.lastHovered then
		self.lastHovered = hovered
		UI:RefreshTooltip(self)
	end

	self:Refresh()
	self:WatchDrag(hovered)
	self.underline = UI:Approach(self.underline, (active - 1) * self:Stride(), UNDERLINE_SPEED)

	for index = 1, self.count do
		self.hovers[index] = UI:Approach(self.hovers[index] or 0, hovered == index and 1 or 0, HOVER_SPEED)
	end
end

function TABS:OnMousePressed(code)
	local index = self:TabAt((self:CursorPos()))
	if not index or not self.root then return end

	if index > self.bags then
		Inventory.Actions:PromptBuyBag()
	elseif code == MOUSE_RIGHT then
		Inventory.Actions:PromptRename(index)
	elseif code == MOUSE_LEFT then
		self.root:SetBag(index)
	end
end

function TABS:GetBagAt(x, y)
	local localX, localY = self:ScreenToLocal(x, y)

	if localY < 0 or localY >= self:GetTall() then return nil end

	local index = self:TabAt(localX)

	return index and index <= self.bags and index or nil
end

function TABS:PaintTab(index, x, size, active)
	local colors = UI.colors
	local hover = self.hovers[index] or 0
	local radius = UI:Metric("radius")
	local y = (self:GetTall() - size) / 2
	local emphasis = active and FULL_FRACTION or hover

	UI:Card(x, y, size, size, UI:Blend(fillColor, hover, active and colors.raised or colors.surface, colors.hover), colors.border, radius)
	UI:Blend(textColor, emphasis, colors.muted, active and colors.accentBright or colors.text)

	if index > self.bags then
		UI:Icon("plus", x + size / 2, y + size / 2, size * ICON_RATIO, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	UI:Text(self.labels[index], "BodyBold", x + size / 2, y + size / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function TABS:Paint(_, height)
	local size = UI:Scale(TAB_SIZE)
	local stride = self:Stride()
	local active = self.root and self.root.bag or 1
	local inset = UI:Scale(UNDERLINE_INSET)
	local thickness = UI:Scale(UNDERLINE_HEIGHT)

	for index = 1, self.count do
		self:PaintTab(index, (index - 1) * stride, size, index == active)
	end

	UI:Box(self.underline + inset, (height + size) / 2 - thickness, size - inset * 2, thickness, UI.colors.accent, thickness / 2)

	return true
end

vgui.Register("DarkRP.InventoryTabs", TABS, "Panel")
