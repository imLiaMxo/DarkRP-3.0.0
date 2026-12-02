local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local UI = DarkRP.Services:Get("UI")
if not UI then return end

local L = DarkRP.L
local Items = DarkRP.Items
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local Tooltip = Inventory.Tooltip or {}

Inventory.Tooltip = Tooltip

local WIDTH = 320
local PADDING = 14
local STRIP_HEIGHT = 3
local CURSOR_OFFSET = 18
local LINE_GAP = 4
local SECTION_GAP = 10
local ROW_HEIGHT = 20
local SHADOW = 18
local SHOW_DELAY = 0.12
local FADE_SPEED = 16
local FULL_PERCENT = 100
local ALPHA_MAX = 255
local SEPARATOR = "  ·  "
local AMOUNT_PREFIX = "× "

local shadowColor = Color(0, 0, 0)

function Tooltip:Show(slot)
	if self.slot == slot then return end

	self.slot = slot
	self.since = SysTime()
	self.alpha = 0
	self.layout = nil
end

function Tooltip:Hide(slot)
	if slot and self.slot ~= slot then return end

	self.slot = nil
	self.layout = nil
end

local function addRow(rows, label, value, color)
	rows[#rows + 1] = {label = L(label), value = value, color = color}
end

local function subtitleOf(record, definition)
	local parts = {string.upper(definition and Items:GetCategoryName(definition) or L("inventory.category_misc"))}

	if record.amount > 1 then
		parts[#parts + 1] = AMOUNT_PREFIX .. string.Comma(record.amount)
	end

	return table.concat(parts, SEPARATOR)
end

local function addValueRows(rows, record, definition)
	local colors = UI.colors
	local worth = Items:GetValue(record.item) * record.amount

	if worth > 0 then
		addRow(rows, "inventory.tip_worth", Currency:FormatMajor(worth), colors.text)
	end

	if Items:CanSell(definition) and not Inventory:IsBroken(record.durability, record.item) then
		addRow(rows, "inventory.tip_sells", Currency:FormatMajor(Items:SellPrice(definition, record.amount)), colors.money)
	end
end

local function addStateRows(rows, record, definition, view)
	local colors = UI.colors

	if Inventory:IsWorn(record.durability, record.item) then
		local percent = math.Clamp(record.durability / definition.maxDurability * FULL_PERCENT, 0, FULL_PERCENT)

		addRow(rows, "inventory.tip_condition", L("inventory.tip_percent", percent), percent > 0 and colors.warning or colors.danger)
	end

	if isnumber(record.meta.clip) and record.meta.clip > 0 then
		addRow(rows, "inventory.tip_loaded", L("inventory.tip_rounds", record.meta.clip), colors.text)
	end

	if view and view.maxWeight > 0 and definition.weight > 0 then
		addRow(rows, "inventory.tip_weight", L("inventory.tip_kilograms", definition.weight * record.amount), colors.text)
	end

	if record.serial ~= "" then
		addRow(rows, "inventory.tip_serial", record.serial, colors.muted)
	end
end

function Tooltip:Build(slot)
	local record, definition = slot.record, slot.definition
	local rarity = Items:GetRarity(definition and definition.rarity)
	local width = UI:Scale(WIDTH) - UI:Scale(PADDING) * 2
	local description = Items:GetDescription(definition)
	local rows = {}

	addRow(rows, "inventory.tip_rarity", L(rarity.name), rarity.color)

	if definition then
		addValueRows(rows, record, definition)
		addStateRows(rows, record, definition, slot:GetView())
	end

	local _, nameHeight = UI:TextSize("Ag", "BodyBold")
	local _, smallHeight = UI:TextSize("Ag", "Small")
	local _, captionHeight = UI:TextSize("Ag", "Caption")
	local lines = description ~= "" and UI:Wrap(description, "Small", width) or {}
	local gap, section = UI:Scale(LINE_GAP), UI:Scale(SECTION_GAP)
	local height = UI:Scale(PADDING) * 2 + UI:Scale(STRIP_HEIGHT) + nameHeight + gap + captionHeight

	if #lines > 0 then
		height = height + section + #lines * smallHeight
	end

	return {
		record = record,
		amount = record.amount,
		name = Items:GetName(definition),
		subtitle = subtitleOf(record, definition),
		color = rarity.color,
		lines = lines,
		rows = rows,
		nameHeight = nameHeight,
		smallHeight = smallHeight,
		captionHeight = captionHeight,
		height = height + section + #rows * UI:Scale(ROW_HEIGHT),
	}
end

function Tooltip:Current()
	local slot = self.slot

	if not IsValid(slot) or not slot.record or Inventory.Drag:GetActive() then
		self.slot = nil

		return nil
	end

	local layout = self.layout

	if not layout or layout.record ~= slot.record or layout.amount ~= slot.record.amount then
		layout = self:Build(slot)
		self.layout = layout
	end

	return layout
end

local function paintRows(layout, x, y, width)
	local colors = UI.colors
	local rowHeight = UI:Scale(ROW_HEIGHT)

	for index, row in ipairs(layout.rows) do
		local rowY = y + (index - 1) * rowHeight + rowHeight / 2

		UI:Text(row.label, "Small", x, rowY, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI:Text(row.value, "Small", x + width, rowY, row.color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

function Tooltip:Paint(layout, x, y)
	local colors = UI.colors
	local width, height = UI:Scale(WIDTH), layout.height
	local padding, strip = UI:Scale(PADDING), UI:Scale(STRIP_HEIGHT)
	local gap, section = UI:Scale(LINE_GAP), UI:Scale(SECTION_GAP)
	local radius = UI:Metric("radiusLarge")
	local inner = width - padding * 2
	local cursor = y + strip + padding

	UI:Shadow(x, y, width, height, radius, UI:Scale(SHADOW), UI:Tint(shadowColor, colors.shadow, colors.shadow.a))
	UI:Card(x, y, width, height, colors.header, colors.borderHover, radius)
	UI:BoxEx(x, y, width, strip, layout.color, radius, radius, 0, 0)
	UI:Text(layout.name, "BodyBold", x + padding, cursor, layout.color)
	cursor = cursor + layout.nameHeight + gap
	UI:Text(layout.subtitle, "Caption", x + padding, cursor, colors.faint)
	cursor = cursor + layout.captionHeight

	if #layout.lines > 0 then
		cursor = cursor + section
	end

	for index, line in ipairs(layout.lines) do
		UI:Text(line, "Small", x + padding, cursor + (index - 1) * layout.smallHeight, colors.muted)
	end

	cursor = cursor + #layout.lines * layout.smallHeight + section / 2
	UI:Hairline(x + padding, cursor, inner)
	paintRows(layout, x + padding, cursor + section / 2, inner)
end

MODULE:Hook("DrawOverlay", "draw-item-tooltip", function()
	local layout = Tooltip:Current()
	if not layout or SysTime() - Tooltip.since < SHOW_DELAY then return end

	local screenWidth, screenHeight = UI:ScreenSize()
	local cursorX, cursorY = input.GetCursorPos()
	local offset = UI:Scale(CURSOR_OFFSET)
	local width, height = UI:Scale(WIDTH), layout.height
	local x, y = cursorX + offset, cursorY + offset

	if x + width > screenWidth then
		x = cursorX - offset - width
	end

	Tooltip.alpha = UI:Approach(Tooltip.alpha, 1, FADE_SPEED)

	local previous = surface.GetAlphaMultiplier()

	surface.SetAlphaMultiplier(previous * Tooltip.alpha)
	Tooltip:Paint(layout, math.max(x, 0), math.Clamp(y, 0, math.max(screenHeight - height, 0)))
	surface.SetAlphaMultiplier(previous)
end)
