local Inventory = DarkRP.Inventory

local UI = DarkRP.Services:Get("UI")
if not UI then return end

local GAP = 6
local WAVE_STEP = 0.018
local SWEEP_STEP = 0.022
local HALF = 0.5

local GRID = {}

function GRID:Init()
	self.slots = {}
	self.columns = Inventory.BAG_COLUMNS
	self.count = 0
	self.first = 1
end

function GRID:SetRoot(root)
	self.root = root

	for _, slot in ipairs(self.slots) do
		slot.root = root
	end
end

function GRID:SetCount(count)
	for index = #self.slots, count + 1, -1 do
		self.slots[index]:Remove()
		self.slots[index] = nil
	end

	for index = #self.slots + 1, count do
		local slot = vgui.Create("DarkRP.InventorySlot", self)

		slot.root = self.root
		self.slots[index] = slot
	end

	self.count = count
	self:InvalidateLayout()
end

function GRID:SetSource(handle, first, count, direction)
	self.handle = handle
	self.first = first

	if count ~= self.count then
		self:SetCount(count)
	end

	for index, slot in ipairs(self.slots) do
		slot:SetSource(handle, first + index - 1)
	end

	if direction then
		self:PlayWave(direction)
	end
end

function GRID:PlayWave(direction)
	local lastColumn = self.columns - 1

	for index, slot in ipairs(self.slots) do
		local column = (index - 1) % self.columns
		local row = math.floor((index - 1) / self.columns)
		local delay = (column + row) * WAVE_STEP

		if direction > 0 then
			delay = column * SWEEP_STEP + row * WAVE_STEP * HALF
		elseif direction < 0 then
			delay = (lastColumn - column) * SWEEP_STEP + row * WAVE_STEP * HALF
		end

		slot:PlayAppear(delay)
	end
end

function GRID:ApplyQuery()
	for _, slot in ipairs(self.slots) do
		slot:ApplyQuery()
	end
end

function GRID:Rows()
	return math.max(math.ceil(self.count / self.columns), 1)
end

function GRID:SizeFor(slotSize)
	local gap = UI:Scale(GAP)
	local rows = self:Rows()

	return self.columns * (slotSize + gap) - gap, rows * (slotSize + gap) - gap
end

function GRID:SlotSize(width, height)
	local gap = UI:Scale(GAP)
	local rows = self:Rows()
	local byWidth = (width - gap * (self.columns - 1)) / self.columns
	local byHeight = (height - gap * (rows - 1)) / rows

	return math.max(math.floor(math.min(byWidth, byHeight)), 1)
end

function GRID:PerformLayout(width, height)
	local gap = UI:Scale(GAP)
	local size = self:SlotSize(width, height)
	local offset = math.floor((width - self:SizeFor(size)) * HALF)

	for index, slot in ipairs(self.slots) do
		local column = (index - 1) % self.columns
		local row = math.floor((index - 1) / self.columns)

		slot:SetPos(offset + column * (size + gap), row * (size + gap))
		slot:SetSize(size, size)
	end
end

function GRID:GetSlotAt(x, y)
	for _, slot in ipairs(self.slots) do
		local slotX, slotY = slot:LocalToScreen(0, 0)
		local inside = x >= slotX and y >= slotY and x < slotX + slot:GetWide() and y < slotY + slot:GetTall()

		if inside then return slot end
	end
end

vgui.Register("DarkRP.InventoryGrid", GRID, "Panel")

function Inventory:GridSize(slotSize, count)
	local gap = UI:Scale(GAP)
	local columns = Inventory.BAG_COLUMNS
	local rows = math.max(math.ceil(count / columns), 1)

	return columns * (slotSize + gap) - gap, rows * (slotSize + gap) - gap
end
