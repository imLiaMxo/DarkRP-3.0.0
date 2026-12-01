local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local UI = DarkRP.UI
local L = DarkRP.L
local Lang = DarkRP.Lang
local Items = DarkRP.Items
local DRAG_NAME = "darkrp_inventory_item"
local MENU_COMMAND = "darkrp_inventory"
local KEY_PREFERENCE = "inventory.key"
local SLOT_SIZE = 76
local GRID_COLUMNS = 6
local EQUIPMENT_WIDTH = 150
local FRAME_HEIGHT = 560
local WEIGHT_BAR_HEIGHT = 18
local RARITY_BAR_HEIGHT = 3
local DURABILITY_BAR_HEIGHT = 4
local FULL_PERCENT = 100
local SLOT_PADDING = 4
local WEIGHT_DECIMALS = 1
local SINGLE_PANE = 1
local DOUBLE_PANE = 2
local SLOT_PHRASE_PREFIX = "inventory.slot_"
local TYPE_PHRASE_PREFIX = "inventory.type_"

local menu = {}

local function typeTitle(typeId)
	local phrase = TYPE_PHRASE_PREFIX .. typeId

	return Lang:Has(phrase) and L(phrase) or typeId
end

local function slotTitle(index)
	local name = Inventory:EquipmentSlotName(index) or ""
	local phrase = SLOT_PHRASE_PREFIX .. name

	return Lang:Has(phrase) and L(phrase) or name
end

local function recordOf(panel)
	local view = Inventory:GetView(panel.handle)

	return view and view.items[panel.slot], view
end

local function promptAmount(title, record, onAmount)
	UI:Prompt({
		title = title,
		label = L("interface.amount"),
		numeric = true,
		default = "1",
		onSubmit = function(text)
			local amount = math.floor(tonumber(text) or 0)
			if amount < 1 or amount >= record.amount then return end

			onAmount(amount)
		end,
	})
end

local function addStackOptions(options, panel, record)
	if record.amount <= 1 then return end

	options:AddOption(L("inventory.action_split"), function()
		promptAmount(L("inventory.split_title"), record, function(amount)
			local view = Inventory:GetView(panel.handle)
			if not view then return end

			for slot = 1, view.slots do
				if not view.items[slot] then
					Inventory:RequestMove(panel.handle, panel.slot, panel.handle, slot, amount)

					return
				end
			end
		end)
	end)

	options:AddOption(L("inventory.action_drop_some"), function()
		promptAmount(L("inventory.drop_title"), record, function(amount)
			Inventory:RequestDrop(panel.handle, panel.slot, amount)
		end)
	end)
end

local function openContextMenu(panel)
	local record, view = recordOf(panel)
	if not record or not view or not view.mine then return end

	local definition = Items:Get(record.item)
	local options = DermaMenu()

	if view.type == "equipment" then
		options:AddOption(L("inventory.action_unequip"), function() Inventory:RequestUnequip(panel.slot) end)
	elseif definition and definition.equipSlot then
		options:AddOption(L("inventory.action_equip"), function() Inventory:RequestEquip(panel.handle, panel.slot) end)
	end

	if definition and definition.onUse then
		options:AddOption(L("inventory.action_use"), function() Inventory:RequestUse(panel.handle, panel.slot) end)
	end

	options:AddOption(L("inventory.action_drop"), function() Inventory:RequestDrop(panel.handle, panel.slot, 0) end)
	addStackOptions(options, panel, record)
	options:Open()
end

local function paintSlot(panel, width, height)
	local colors = UI.colors
	local record = recordOf(panel)

	UI:Box(0, 0, width, height, panel:IsHovered() and colors.hover or colors.raised)

	if panel.caption and not record then
		UI:Text(panel.caption, "Small", width / 2, height / 2, colors.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if not record then return end

	local definition = Items:Get(record.item)
	local rarity = Items:GetRarity(definition and definition.rarity)
	local padding = UI:Scale(SLOT_PADDING)

	UI:Box(0, 0, width, UI:Scale(RARITY_BAR_HEIGHT), rarity.color, 0)
	UI:Text(Items:GetName(definition), "Small", padding, padding + UI:Scale(RARITY_BAR_HEIGHT), colors.text)

	if record.amount > 1 then
		UI:Text("x" .. record.amount, "BodyBold", width - padding, height - padding, colors.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	end

	if not record.durability or not definition or not definition.maxDurability then return end

	local barHeight = UI:Scale(DURABILITY_BAR_HEIGHT)
	local fraction = record.durability / definition.maxDurability

	UI:Bar(0, height - barHeight, width, barHeight, fraction, fraction > 0 and colors.success or colors.danger, colors.surface)
end

local function describe(panel)
	local record = recordOf(panel)
	if not record then return nil end

	local definition = Items:Get(record.item)
	local lines = {Items:GetName(definition), Items:GetDescription(definition)}

	if record.serial ~= "" then
		lines[#lines + 1] = L("inventory.serial", record.serial)
	end

	if record.durability and definition and definition.maxDurability then
		lines[#lines + 1] = L("inventory.durability", record.durability / definition.maxDurability * FULL_PERCENT)
	end

	return table.concat(lines, "\n")
end

local function createSlot(parent, handle, slot, caption)
	local panel = vgui.Create("DPanel", parent)

	panel.handle = handle
	panel.slot = slot
	panel.caption = caption
	panel:SetSize(UI:Scale(SLOT_SIZE), UI:Scale(SLOT_SIZE))
	panel:Droppable(DRAG_NAME)
	panel.Paint = paintSlot

	panel:Receiver(DRAG_NAME, function(target, dropped, released)
		local source = dropped[1]
		if not released or not source or source == target then return end

		Inventory:RequestMove(source.handle, source.slot, target.handle, target.slot, 0)
	end)

	panel.OnMousePressed = function(target, code)
		if code == MOUSE_RIGHT then
			openContextMenu(target)

			return
		end

		target:DragMousePress(code)
	end

	panel.OnMouseReleased = function(target, code)
		target:DragMouseRelease(code)
	end

	panel.Think = function(target)
		target:SetTooltip(describe(target))
	end

	return panel
end

local function buildGrid(parent, view)
	local layout = vgui.Create("DIconLayout", parent)

	layout:Dock(FILL)
	layout:SetSpaceX(UI:Metric("gap"))
	layout:SetSpaceY(UI:Metric("gap"))

	for slot = 1, view.slots do
		layout:Add(createSlot(layout, view.handle, slot))
	end

	return layout
end

local function buildWeightBar(parent, view)
	local bar = UI:Panel(parent, false)

	bar:Dock(BOTTOM)
	bar:SetTall(UI:Scale(WEIGHT_BAR_HEIGHT))
	bar:DockMargin(0, UI:Metric("gap"), 0, 0)

	bar.Paint = function(_, width, height)
		local current = Inventory:GetView(view.handle)
		if not current then return end

		local weight = math.Round(Inventory:ViewWeight(current), WEIGHT_DECIMALS)
		local limited = current.maxWeight > 0
		local label = limited and L("inventory.weight", weight, current.maxWeight) or L("inventory.weight_unlimited", weight)

		UI:Bar(0, 0, width, height, limited and weight / current.maxWeight or 0, UI.colors.accent)
		UI:Text(label, "Small", width / 2, height / 2, UI.colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function buildPane(parent, view, dock, title)
	local pane = UI:Panel(parent, "surface")
	local padding = UI:Metric("padding")
	local columnWidth = UI:Scale(SLOT_SIZE) + UI:Metric("gap")

	pane:Dock(dock)
	pane:SetWide(columnWidth * GRID_COLUMNS + padding * 2)
	pane:DockPadding(padding, padding, padding, padding)
	pane:DockMargin(0, 0, UI:Metric("gap"), 0)

	local heading = UI:Label(pane, title, "Heading")

	heading:Dock(TOP)
	heading:DockMargin(0, 0, 0, UI:Metric("gap"))
	buildWeightBar(pane, view)

	local scroll = UI:Scroll(pane)

	scroll:Dock(FILL)
	buildGrid(scroll, view)

	return pane
end

local function buildExternalActions(pane, view)
	local close = UI:Button(pane, L("inventory.action_close"), function()
		Inventory:RequestClose(view.handle)
	end)

	close:Dock(BOTTOM)
	close:DockMargin(0, UI:Metric("gap"), 0, 0)

	if view.type ~= "container" then return end

	local lock = UI:Button(pane, "", function() Inventory:RequestLock(view.handle) end)

	lock:Dock(BOTTOM)
	lock:DockMargin(0, UI:Metric("gap"), 0, 0)
	lock.Think = function(button)
		local current = Inventory:GetView(view.handle)

		button:SetLabel(L(current and current.locked and "inventory.action_unlock" or "inventory.action_lock"))
	end
end

local function buildEquipment(parent, view)
	local pane = UI:Panel(parent, "surface")
	local padding = UI:Metric("padding")

	pane:Dock(RIGHT)
	pane:SetWide(UI:Scale(EQUIPMENT_WIDTH))
	pane:DockPadding(padding, padding, padding, padding)

	local heading = UI:Label(pane, L("inventory.equipment"), "Heading")

	heading:Dock(TOP)
	heading:DockMargin(0, 0, 0, UI:Metric("gap"))

	for slot = 1, view.slots do
		local panel = createSlot(pane, view.handle, slot, slotTitle(slot))

		panel:Dock(TOP)
		panel:DockMargin(0, 0, 0, UI:Metric("gap"))
	end
end

local function frameWidth(external)
	local columnWidth = UI:Scale(SLOT_SIZE) + UI:Metric("gap")
	local paneWidth = columnWidth * GRID_COLUMNS + UI:Metric("padding") * 2 + UI:Metric("gap")
	local panes = external and DOUBLE_PANE or SINGLE_PANE

	return paneWidth * panes + UI:Scale(EQUIPMENT_WIDTH) + UI:Metric("padding") * 2
end

function menu.Close(rebuilding)
	if not IsValid(menu.frame) then return end

	menu.rebuilding = rebuilding == true
	menu.frame:Close()
	menu.rebuilding = false
end

function menu.Open()
	local own, equipment = Inventory:GetOwn(), Inventory:GetEquipmentView()
	if not own or not equipment then return end

	menu.Close(true)

	local external = Inventory:GetExternal()
	local frame = UI:Frame(L("inventory.title"), 0, FRAME_HEIGHT)

	frame:SetWide(frameWidth(external ~= nil))
	frame:Center()
	menu.frame = frame

	frame.OnClose = function()
		local open = Inventory:GetExternal()

		if open and not menu.rebuilding then
			Inventory:RequestClose(open.handle)
		end
	end

	if external then
		buildExternalActions(buildPane(frame, external, LEFT, typeTitle(external.type)), external)
	end

	buildEquipment(frame, equipment)
	buildPane(frame, own, FILL, typeTitle(own.type))
end

function menu.Toggle()
	if IsValid(menu.frame) then
		menu.Close(false)
	else
		menu.Open()
	end
end

function Inventory:OpenMenu()
	menu.Open()
end

function Inventory:ToggleMenu()
	menu.Toggle()
end

MODULE:On("InventoryMenuRequested", "open-menu", menu.Open)

MODULE:On("InventoryViewOpened", "show-external", function(view)
	local own = view.mine and (view.type == "player" or view.type == "equipment")

	if own and not IsValid(menu.frame) then return end

	menu.Open()
end)

MODULE:On("InventoryViewClosed", "hide-external", function()
	if not IsValid(menu.frame) then return end

	menu.Open()
end)

concommand.Add(MENU_COMMAND, menu.Toggle)

UI:OnKey("inventory", function()
	local preferences = DarkRP.Services:Get("Preferences")

	return preferences and preferences:Get(KEY_PREFERENCE) or KEY_I
end, menu.Toggle)
