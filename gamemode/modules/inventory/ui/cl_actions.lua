local Inventory = DarkRP.Inventory

local UI = DarkRP.Services:Get("UI")
if not UI then return end

local L = DarkRP.L
local Lang = DarkRP.Lang
local Items = DarkRP.Items
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local Services = DarkRP.Services
local Actions = Inventory.Actions or {}

Inventory.Actions = Actions

local TYPE_PHRASE_PREFIX = "inventory.type_"
local SORT_PHRASE_PREFIX = "inventory.sort_"
local LABEL_GAP = "   "
local EMPTY = {}

local SORT_ICONS = {rarity = "star", value = "coin", name = "list", type = "tag"}

local function preference(key)
	local preferences = Services:Get("Preferences")

	return not preferences or preferences:Get(key) ~= false
end

local function notify(kind, phrase, ...)
	local service = Services:Get("Notify")

	if service then
		service:Push({type = kind, phrase = phrase, args = {...}})
	end
end

local function whenStill(view, slot, record, callback, exact)
	return function(...)
		local current = Inventory:GetView(view.handle) == view and view.items[slot]
		local same = current and current.item == record.item and current.serial == record.serial

		if same and (not exact or current.amount == record.amount) then
			callback(current, ...)
		end
	end
end

local function describe(record)
	local name = Items:GetName(record.item)

	return record.amount > 1 and (name .. " x" .. record.amount) or name
end

function Inventory:TypeName(typeId)
	local definition = self.types[typeId]
	local phrase = definition and definition.name or (TYPE_PHRASE_PREFIX .. typeId)

	return Lang:Has(phrase) and L(phrase) or typeId
end

function Actions:Use(view, slot)
	local record = view.items[slot]

	if not record or not Items:UseLabel(Items:Get(record.item)) then return false end

	return Inventory:RequestUse(view.handle, slot)
end

function Actions:Take(view, slot)
	local own = Inventory:GetOwn()

	if not own or not view.writable then return false end

	return Inventory:RequestTransfer(view, slot, own)
end

function Actions:Stash(view, slot)
	local external = Inventory:GetExternal()

	if not external or not external.writable then return false end

	return Inventory:RequestTransfer(view, slot, external)
end

function Actions:Drop(view, slot, amount)
	return Inventory:RequestDrop(view.handle, slot, amount or 0)
end

function Actions:MoveTo(view, slot, target)
	if target.handle == view.handle and target.slot == slot then return false end

	return Inventory:RequestMove(view.handle, slot, target.handle, target.slot, 0)
end

function Actions:MoveToBag(view, slot, bag)
	local own = Inventory:GetOwn()
	if not own then return false end

	if view == own then return Inventory:RequestMoveToBag(slot, bag) end

	local destination = Inventory:FindFreeSlot(own, Inventory:BagRange(bag))
	if not destination then return false end

	return Inventory:RequestMove(view.handle, slot, own.handle, destination, 0)
end

function Actions:PromptSplit(view, slot, record)
	UI:Prompt({
		title = L("inventory.split_title"),
		label = L("inventory.split_label"),
		numeric = true,
		default = tostring(math.floor(record.amount / 2)),
		onSubmit = whenStill(view, slot, record, function(current, text)
			local amount = math.floor(tonumber(text) or 0)

			if amount >= 1 and amount < current.amount then
				Inventory:RequestSplit(view.handle, slot, amount)
			end
		end),
	})
end

function Actions:ConfirmSell(view, slot, record)
	local sell = whenStill(view, slot, record, function()
		Inventory:RequestSell(view.handle, slot, record.amount)
	end, true)

	if not preference("inventory.confirmSell") then
		sell()

		return
	end

	local price = Currency:FormatMajor(Items:SellPrice(Items:Get(record.item), record.amount))

	UI:Confirm({
		title = L("inventory.sell_title"),
		text = L("inventory.sell_text", describe(record), price),
		confirmLabel = L("inventory.action_sell"),
		onConfirm = sell,
	})
end

function Actions:ConfirmDestroy(view, slot, record)
	local destroy = whenStill(view, slot, record, function()
		Inventory:RequestDestroy(view.handle, slot)
	end, true)

	if not preference("inventory.confirmDestroy") then
		destroy()

		return
	end

	UI:Confirm({
		title = L("inventory.destroy_title"),
		text = L("inventory.destroy_text", describe(record)),
		confirmLabel = L("inventory.action_destroy"),
		danger = true,
		onConfirm = destroy,
	})
end

local function addOwnOptions(menu, view, slot, record, definition)
	local useLabel = Items:UseLabel(definition)
	local external = Inventory:GetExternal()

	if useLabel then
		menu:AddOption(L(useLabel), function() Actions:Use(view, slot) end, "check")
	end

	if external and external.writable then
		menu:AddOption(L("inventory.action_store_in", Inventory:TypeName(external.type)), function() Actions:Stash(view, slot) end, "arrow_right")
	end

	if record.amount > 1 then
		menu:AddOption(L("inventory.action_split"), function() Actions:PromptSplit(view, slot, record) end, "sliders")
	end

	if not definition or definition.droppable then
		menu:AddOption(L("inventory.action_drop"), function() Actions:Drop(view, slot, 0) end, "logout")
	end

	if record.amount > 1 and (not definition or definition.droppable) then
		menu:AddOption(L("inventory.action_drop_one"), function() Actions:Drop(view, slot, 1) end, "minus")
	end

	if Items:CanSell(definition) and not Inventory:IsBroken(record.durability, record.item) then
		local price = Currency:FormatMajor(Items:SellPrice(definition, record.amount))

		menu:AddOption(L("inventory.action_sell") .. LABEL_GAP .. price, function() Actions:ConfirmSell(view, slot, record) end, "coin")
	end

	menu:AddSpacer()
	menu:AddOption(L("inventory.action_destroy"), function() Actions:ConfirmDestroy(view, slot, record) end, "trash"):SetColor(UI.colors.danger)
end

function Actions:OpenItemMenu(panel)
	local view, record = panel:GetView(), panel:GetRecord()
	if not view or not record then return end

	local menu = UI:ContextMenu()
	local slot = panel.slot

	if Inventory:IsOwnView(view) then
		addOwnOptions(menu, view, slot, record, Items:Get(record.item))
	elseif view.writable then
		menu:AddOption(L("inventory.action_take"), function() Actions:Take(view, slot) end, "arrow_left")
	end

	Inventory.Tooltip:Hide()
	menu:Open()
end

function Actions:OpenSortMenu(button)
	local menu = UI:ContextMenu()
	local x, y = button:LocalToScreen(0, button:GetTall())

	for _, mode in ipairs(Inventory.SORT_MODES) do
		menu:AddOption(L(SORT_PHRASE_PREFIX .. mode), function() Inventory:RequestSort(mode) end, SORT_ICONS[mode])
	end

	menu:Open(x, y)
end

local function contains(list, value)
	for _, entry in ipairs(list or EMPTY) do
		if entry == value then return true end
	end

	return false
end

function Actions:StorableWeapons()
	local ply = LocalPlayer()
	local jobs = Services:Get("Jobs")
	local job = jobs and jobs:Of(ply)
	local blocked = Config:Get("inventory.unstorableWeapons")
	local choices = {}

	for _, weapon in ipairs(ply:GetWeapons()) do
		local class = weapon:GetClass()
		local definition = Items:ForWeapon(class)
		local free = Inventory:IsIssued(weapon) or contains(job and job.weapons, class)
		local allowed = definition and not contains(blocked, class) and not free

		if allowed then
			choices[#choices + 1] = {label = Items:GetName(definition), value = class, icon = "crosshair"}
		end
	end

	return choices
end

function Actions:PromptStore()
	local choices = self:StorableWeapons()

	if #choices == 0 then
		notify("info", "inventory.store_none")

		return
	end

	if #choices == 1 then
		Inventory:RequestStore(choices[1].value)

		return
	end

	UI:Choose({
		title = L("inventory.store_title"),
		choices = choices,
		onChoose = function(class) Inventory:RequestStore(class) end,
	})
end

function Actions:PromptRename(bag)
	UI:Prompt({
		title = L("inventory.bag_rename_title"),
		label = L("inventory.bag_rename_label", Inventory.BAG_NAME_LENGTH),
		default = Inventory:HasBagName(bag) and Inventory:GetBagName(bag) or "",
		allowEmpty = true,
		onSubmit = function(text) Inventory:RequestRenameBag(bag, text) end,
	})
end

function Actions:PromptBuyBag()
	if not Inventory:CanBuyBag() then return end

	local price = Inventory:NextBagPrice()
	local label = Currency:FormatMajor(price)
	local economy = Services:Get("Economy")

	if economy and not economy:CanAfford(LocalPlayer(), price) then
		notify("error", "inventory.bag_cannot_afford", label)

		return
	end

	UI:Confirm({
		title = L("inventory.bag_buy_title", Inventory:GetBagCount() + 1),
		text = L("inventory.bag_buy_text", Inventory:BagSlots(), label),
		onConfirm = function() Inventory:RequestBuyBag() end,
	})
end
