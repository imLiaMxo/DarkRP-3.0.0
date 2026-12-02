local Inventory = DarkRP.Inventory

local UI = DarkRP.Services:Get("UI")
if not UI then return end

local L = DarkRP.L
local HEADER_HEIGHT = 36
local HEADER_GAP = 12
local CONTROL_GAP = 8
local SEARCH_WIDTH = 210
local MIN_SEARCH = 120
local CHROME_PADDING = 14
local TITLE_ICON = 18
local TITLE_GAP = 10
local DIVIDER_HEIGHT = 16
local EDIT_ICON = 12
local UNDERLINE_OFFSET = 9
local BAR_WIDTH = 64
local BAR_HEIGHT = 4
local SHADOW_SPREAD = 30
local HOVER_SPEED = 14
local BAR_SPEED = 8
local SLIDE_SPEED = 11
local SLIDE_DISTANCE = 40
local SETTLED = 0.01
local FULL_WARNING = 0.9
local ALPHA_MAX = 255
local WEIGHT_DECIMALS = 1
local SEPARATOR = "  ·  "

local nameColor = Color(0, 0, 0)
local barColor = Color(0, 0, 0)
local lineColor = Color(0, 0, 0)

local ROOT = {}

local function easeOut(fraction)
	local inverse = 1 - fraction

	return 1 - inverse * inverse * inverse
end

local function addIconButton(parent, icon, tooltip, onClick)
	local button = UI:IconButton(parent, icon, onClick)

	button:Dock(RIGHT)
	button:DockMargin(UI:Scale(CONTROL_GAP), 0, 0, 0)
	button:SetWide(UI:Scale(HEADER_HEIGHT))
	UI:Tooltip(button, tooltip)

	return button
end

local function paintName(button, _, height)
	local root = button.root
	local colors = UI.colors
	local middle = height / 2
	local gap = UI:Scale(TITLE_GAP)
	local barWidth, barHeight = UI:Scale(BAR_WIDTH), UI:Scale(BAR_HEIGHT)
	local editSize = UI:Scale(EDIT_ICON)

	button.hover = UI:Approach(button.hover, button:IsHovered() and 1 or 0, HOVER_SPEED)
	UI:Blend(nameColor, button.hover, colors.text, colors.accentBright)

	local x = UI:Text(root.bagName, "BodyBold", 0, middle, nameColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	UI:Rect(0, middle + UI:Scale(UNDERLINE_OFFSET), x * button.hover, 1, UI:Tint(lineColor, nameColor, ALPHA_MAX * button.hover))
	x = x + UI:Text(root.countText, "Small", x, middle, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + gap

	if root.compact then return true end

	local warning = math.Clamp((root.bar - FULL_WARNING) / (1 - FULL_WARNING), 0, 1)

	UI:Bar(x, middle - barHeight / 2, barWidth, barHeight, root.bar, UI:Blend(barColor, warning, colors.accent, colors.warning), colors.sunken)
	UI:Icon("edit", x + barWidth + gap, middle, editSize, UI:Tint(lineColor, colors.accent, ALPHA_MAX * button.hover), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return true
end

function ROOT:Init()
	self.query = ""
	self.bag = 0
	self.used = -1
	self.bar = 0
	self.bagName = ""
	self.countText = ""
	self.showTitle = false
	self.slide = 1

	local header = vgui.Create("Panel", self)

	header:Dock(TOP)
	header:SetTall(UI:Scale(HEADER_HEIGHT))
	header:DockMargin(0, 0, 0, UI:Scale(HEADER_GAP))
	header.Paint = function(_, width, height) self:PaintHeader(width, height) end
	header.PerformLayout = function() self:LayoutHeader() end

	local nameButton = vgui.Create("DButton", header)

	nameButton:SetText("")
	nameButton.root = self
	nameButton.hover = 0
	nameButton.Paint = paintName
	nameButton.DoClick = function() Inventory.Actions:PromptRename(self.bag) end
	UI:Tooltip(nameButton, L("inventory.bag_rename_tip"))

	addIconButton(header, "crosshair", L("inventory.store_tip"), function() Inventory.Actions:PromptStore() end)

	local sort = addIconButton(header, "sliders", L("inventory.sort_tip"))

	sort.DoClick = function() Inventory.Actions:OpenSortMenu(sort) end

	local search = UI:TextEntry(header, L("inventory.search"), "search")

	search:Dock(RIGHT)
	search:DockMargin(UI:Scale(CONTROL_GAP), 0, 0, 0)
	search:SetWide(UI:Scale(SEARCH_WIDTH))
	search:SetUpdateOnType(true)
	search.OnChange = function(entry) self:SetQuery(entry:GetText()) end
	search.OnValueChange = function(_, text) self:SetQuery(text) end

	local tabs = vgui.Create("DarkRP.InventoryTabs", header)

	tabs:Dock(RIGHT)
	tabs:SetRoot(self)

	local grid = vgui.Create("DarkRP.InventoryGrid", self)

	grid:Dock(FILL)
	grid:SetRoot(self)

	self.header = header
	self.nameButton = nameButton
	self.search = search
	self.tabs = tabs
	self.grid = grid
	Inventory.Drag:Register(self)
	self:SetBag(Inventory.lastBag or 1)
end

function ROOT:SetChrome(chrome)
	local padding = chrome and UI:Scale(CHROME_PADDING) or 0

	self.chrome = chrome
	self:DockPadding(padding, padding, padding, padding)
end

function ROOT:SetShowTitle(show)
	self.showTitle = show
	self.header:InvalidateLayout()
end

function ROOT:SetQuery(text)
	self.query = string.lower(string.Trim(text or ""))
	self.grid:ApplyQuery()
end

function ROOT:Bind(direction)
	local own = Inventory:GetOwn()
	if not own then return end

	local first = Inventory:BagRange(self.bag)

	self.handle = own.handle
	self.slots = own.slots
	self.grid:SetSource(own.handle, first, Inventory:BagSlots(), direction)
end

function ROOT:SetBag(bag)
	local previous = self.bag

	bag = math.Clamp(bag, 1, Inventory:GetBagCount())
	self.bag = bag
	self.used = -1
	Inventory.lastBag = bag
	self:Bind(previous ~= 0 and bag ~= previous and bag - previous or nil)
end

function ROOT:PlayIntro()
	self.grid:PlayWave(0)
	self.bar = 0
end

function ROOT:UpdateCount(own)
	local first, last = Inventory:BagRange(self.bag)
	local used = Inventory:UsedSlots(own, first, last)
	local name = Inventory:GetBagName(self.bag)
	local weight = own.maxWeight > 0 and math.Round(Inventory:ViewWeight(own), WEIGHT_DECIMALS) or nil

	if used == self.used and name == self.bagName and weight == self.weight then return end

	self.used = used
	self.bagName = name
	self.weight = weight
	self.countText = SEPARATOR .. L("inventory.used", used, Inventory:BagSlots())

	if weight then
		self.countText = self.countText .. SEPARATOR .. L("inventory.weight", weight, own.maxWeight)
	end

	self.header:InvalidateLayout()
end

function ROOT:SetSlideHome(x, y)
	self.homeX, self.homeY = x, y
end

function ROOT:SlideIn()
	self.slideTarget = 1
	self:SetMouseInputEnabled(true)
	self:SetVisible(true)
end

function ROOT:SlideOut()
	self.slideTarget = 0
	self:SetMouseInputEnabled(false)
end

function ROOT:UpdateSlide()
	if not self.slideTarget or not self.homeY then return end

	self.slide = UI:Approach(self.slide, self.slideTarget, SLIDE_SPEED)

	local eased = easeOut(self.slide)

	self:SetPos(self.homeX, self.homeY + (1 - eased) * UI:Scale(SLIDE_DISTANCE))
	self:SetAlpha(ALPHA_MAX * eased)

	if self.slideTarget == 0 and self.slide < SETTLED then
		self.slide = 0
		self:SetVisible(false)
	end
end

function ROOT:Think()
	local own = Inventory:GetOwn()
	local shown = Inventory:IsShown(self)

	if own and (own.handle ~= self.handle or own.slots ~= self.slots) then
		self:Bind()
	end

	if self.bag > Inventory:GetBagCount() then
		self:SetBag(Inventory:GetBagCount())
	end

	if own then
		self:UpdateCount(own)
	end

	if shown and not self.wasShown then
		self:PlayIntro()
	end

	self.wasShown = shown
	self.bar = UI:Approach(self.bar, math.max(self.used, 0) / Inventory:BagSlots(), BAR_SPEED)
	self:UpdateSlide()
end

function ROOT:Contains(x, y)
	local left, top = self:LocalToScreen(0, 0)

	return x >= left and y >= top and x < left + self:GetWide() and y < top + self:GetTall()
end

function ROOT:GetDropTarget(x, y)
	local bag = self.tabs:GetBagAt(x, y)
	if bag then return "bag", bag end

	local slot = self.grid:GetSlotAt(x, y)
	if slot then return "slot", slot end

	if self:Contains(x, y) then return "inside" end
end

function ROOT:FullTitleWidth()
	if not self.showTitle then return 0 end

	local gap = UI:Scale(TITLE_GAP)

	return UI:Scale(TITLE_ICON) + gap + UI:TextSize(L("inventory.title"), "Heading") + gap * 2
end

function ROOT:TitleWidth()
	return self.hideTitle and 0 or self:FullTitleWidth()
end

function ROOT:NameWidth(compact)
	local width = UI:TextSize(self.bagName, "BodyBold") + UI:TextSize(self.countText, "Small")

	if compact then return width + UI:Scale(TITLE_GAP) end

	return width + UI:Scale(TITLE_GAP * 2 + EDIT_ICON + BAR_WIDTH)
end

function ROOT:LayoutHeader()
	local minimum = UI:Scale(MIN_SEARCH)
	local reserved = self.tabs:GetWide() + UI:Scale(CONTROL_GAP * 3 + HEADER_HEIGHT * 2)
	local room = self.header:GetWide() - reserved - self:FullTitleWidth() - self:NameWidth(false)

	self.compact = room < minimum

	if self.compact then
		room = room + self:NameWidth(false) - self:NameWidth(true)
	end

	self.hideTitle = room < minimum

	if self.hideTitle then
		room = room + self:FullTitleWidth()
	end

	local searchWidth = math.Clamp(math.floor(room), 0, UI:Scale(SEARCH_WIDTH))

	if self.search:GetWide() ~= searchWidth then
		self.search:SetWide(searchWidth)
	end

	self.nameButton:SetPos(self:TitleWidth(), 0)
	self.nameButton:SetSize(self:NameWidth(self.compact), self.header:GetTall())
end

function ROOT:PaintHeader(_, height)
	if not self.showTitle or self.hideTitle then return end

	local colors = UI.colors
	local middle = height / 2
	local iconSize = UI:Scale(TITLE_ICON)
	local gap = UI:Scale(TITLE_GAP)
	local dividerHeight = UI:Scale(DIVIDER_HEIGHT)
	local x = iconSize + gap

	UI:Icon("bag", 0, middle, iconSize, colors.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	x = x + UI:Text(L("inventory.title"), "Heading", x, middle, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + gap
	UI:Hairline(x, middle - dividerHeight / 2, dividerHeight, true)
end

function ROOT:Paint(width, height)
	if not self.chrome then return true end

	local colors = UI.colors
	local radius = UI:Metric("radiusLarge")

	UI:Shadow(0, 0, width, height, radius, UI:Scale(SHADOW_SPREAD))
	UI:Blur(0, 0, width, height, radius)
	UI:Card(0, 0, width, height, colors.background, colors.border, radius)

	return true
end

vgui.Register("DarkRP.InventoryPanel", ROOT, "EditablePanel")

function Inventory:PanelSize(slotSize, chrome)
	local gridWidth, gridHeight = self:GridSize(slotSize, self:BagSlots())
	local padding = chrome and UI:Scale(CHROME_PADDING) * 2 or 0

	return gridWidth + padding, gridHeight + UI:Scale(HEADER_HEIGHT + HEADER_GAP) + padding
end

Inventory.HEADER_HEIGHT = HEADER_HEIGHT
Inventory.HEADER_GAP = HEADER_GAP
