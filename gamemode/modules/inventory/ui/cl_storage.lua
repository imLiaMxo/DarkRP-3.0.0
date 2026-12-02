local Inventory = DarkRP.Inventory

local UI = DarkRP.Services:Get("UI")
if not UI then return end

local L = DarkRP.L
local TITLE_ICON = 18
local TITLE_GAP = 10
local DIVIDER_HEIGHT = 16
local CONTROL_GAP = 8
local LOCKABLE_TYPE = "container"

local STORAGE = {}

function STORAGE:Init()
	self.query = ""
	self.used = -1
	self.title = ""
	self.countText = ""

	local header = vgui.Create("Panel", self)

	header:Dock(TOP)
	header:SetTall(UI:Scale(Inventory.HEADER_HEIGHT))
	header:DockMargin(0, 0, 0, UI:Scale(Inventory.HEADER_GAP))
	header.Paint = function(_, _, height) self:PaintHeader(height) end

	local lock = UI:IconButton(header, "lock", function()
		if self.handle then
			Inventory:RequestLock(self.handle)
		end
	end)

	lock:Dock(RIGHT)
	lock:DockMargin(UI:Scale(CONTROL_GAP), 0, 0, 0)
	lock:SetWide(UI:Scale(Inventory.HEADER_HEIGHT))
	lock:SetVisible(false)

	local grid = vgui.Create("DarkRP.InventoryGrid", self)

	grid:Dock(FILL)
	grid:SetRoot(self)

	self.header = header
	self.lock = lock
	self.grid = grid
	Inventory.Drag:Register(self)
end

function STORAGE:SetView(view)
	self.handle = view.handle
	self.slots = view.slots
	self.title = Inventory:TypeName(view.type)
	self.used = -1
	self.grid:SetSource(view.handle, 1, view.slots, 0)
	self.lock:SetVisible(view.type == LOCKABLE_TYPE)
end

function STORAGE:Think()
	local view = self.handle and Inventory:GetView(self.handle)
	if not view then return end

	if view.slots ~= self.slots then
		self:SetView(view)
	end

	local used = Inventory:UsedSlots(view)

	if used ~= self.used then
		self.used = used
		self.countText = L("inventory.used", used, view.slots)
	end

	if view.locked ~= self.locked then
		self.locked = view.locked
		self.lock:SetIcon(view.locked and "lock" or "unlock")
		UI:Tooltip(self.lock, L(view.locked and "inventory.action_unlock" or "inventory.action_lock"))
	end
end

function STORAGE:Contains(x, y)
	local left, top = self:LocalToScreen(0, 0)

	return x >= left and y >= top and x < left + self:GetWide() and y < top + self:GetTall()
end

function STORAGE:GetDropTarget(x, y)
	local slot = self.grid:GetSlotAt(x, y)
	if slot then return "slot", slot end

	if self:Contains(x, y) then return "inside" end
end

function STORAGE:PaintHeader(height)
	local colors = UI.colors
	local middle = height / 2
	local iconSize = UI:Scale(TITLE_ICON)
	local gap = UI:Scale(TITLE_GAP)
	local dividerHeight = UI:Scale(DIVIDER_HEIGHT)
	local x = iconSize + gap

	UI:Icon("box", 0, middle, iconSize, colors.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	x = x + UI:Text(self.title, "Heading", x, middle, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + gap
	UI:Hairline(x, middle - dividerHeight / 2, dividerHeight, true)
	UI:Text(self.countText, "Small", x + gap, middle, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function STORAGE:Paint()
	return true
end

vgui.Register("DarkRP.InventoryStorage", STORAGE, "EditablePanel")

function Inventory:StorageSize(slotSize, slots)
	local gridWidth, gridHeight = self:GridSize(slotSize, slots)

	return gridWidth, gridHeight + UI:Scale(self.HEADER_HEIGHT + self.HEADER_GAP)
end
