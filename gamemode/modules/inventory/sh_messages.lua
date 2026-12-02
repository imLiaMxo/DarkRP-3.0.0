local Inventory = DarkRP.Inventory

local Net = DarkRP.Net
local HANDLE_BITS = 12
local SLOT_BITS = 10
local AMOUNT_BITS = 16
local BAG_BITS = 4
local SERIAL_LENGTH = 16
local CLASS_LENGTH = 64
local NAME_BYTES = 96
local MAX_SLOTS = 2 ^ SLOT_BITS - 1
local MOVE_BURST = 16
local MOVE_REFILL = 8
local ACTION_BURST = 4
local ACTION_REFILL = 2
local SORT_COOLDOWN = 1
local RENAME_COOLDOWN = 0.5

Inventory.MAX_HANDLE = 2 ^ HANDLE_BITS - 1
Inventory.MAX_SLOTS = MAX_SLOTS
Inventory.MAX_AMOUNT = 2 ^ AMOUNT_BITS - 1

local Handle = Net.UInt(HANDLE_BITS)
local Slot = Net.UInt(SLOT_BITS)
local Amount = Net.UInt(AMOUNT_BITS)
local Bag = Net.UInt(BAG_BITS)

local ItemRecord = Net.Struct({
	{"item", Net.LooseId},
	{"amount", Amount},
	{"durability", Net.Optional(Net.Float)},
	{"serial", Net.String(SERIAL_LENGTH)},
	{"meta", Net.Map},
})

local SlotEntry = Net.Struct({
	{"slot", Slot},
	{"record", ItemRecord},
})

local function action(fields, burst, refill)
	return {
		to = "server",
		sequenced = true,
		alive = true,
		fields = fields,
		burst = burst or ACTION_BURST,
		refill = refill or ACTION_REFILL,
	}
end

Net:Define("inventory/open", {
	fields = {
		Handle,
		Net.LooseId,
		Slot,
		Net.Float,
		Net.Bool,
		Net.Bool,
		Net.Bool,
		Net.Array(SlotEntry, MAX_SLOTS),
	},
})

Net:Define("inventory/slot", {fields = {Handle, Slot, Net.Optional(ItemRecord)}})
Net:Define("inventory/close", {fields = {Handle}})
Net:Define("inventory/locked", {fields = {Handle, Net.Bool}})
Net:Define("inventory/show", {})
Net:Define("inventory/bags", {fields = {Bag, Net.Array(Net.String(NAME_BYTES), Inventory.MAX_BAGS)}})

Net:Define("inventory/move", action({Handle, Slot, Handle, Slot, Amount}, MOVE_BURST, MOVE_REFILL))
Net:Define("inventory/use", action({Handle, Slot}))
Net:Define("inventory/drop", action({Handle, Slot, Amount}))
Net:Define("inventory/split", action({Handle, Slot, Amount}))
Net:Define("inventory/sell", action({Handle, Slot, Amount}))
Net:Define("inventory/destroy", action({Handle, Slot}))
Net:Define("inventory/holster", action({Net.String(CLASS_LENGTH)}))

Net:Define("inventory/sort", {
	to = "server",
	sequenced = true,
	fields = {Net.Enum(Inventory.SORT_MODES)},
	cooldown = SORT_COOLDOWN,
})

Net:Define("inventory/buy-bag", {
	to = "server",
	sequenced = true,
	cooldown = SORT_COOLDOWN,
})

Net:Define("inventory/rename-bag", {
	to = "server",
	sequenced = true,
	fields = {Bag, Net.String(NAME_BYTES)},
	cooldown = RENAME_COOLDOWN,
})

Net:Define("inventory/close-request", {
	to = "server",
	fields = {Handle},
	burst = ACTION_BURST,
	refill = ACTION_REFILL,
})

Net:Define("inventory/lock", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Handle},
	cooldown = SORT_COOLDOWN,
})

local preferences = DarkRP.Services:Get("Preferences")

if preferences then
	preferences:Define("inventory.key", {
		type = "key",
		default = KEY_I,
		category = "controls",
		label = "inventory.pref_key",
	})

	preferences:Define("inventory.contextMenu", {
		type = "boolean",
		default = true,
		category = "inventory",
		label = "inventory.pref_context",
	})

	preferences:Define("inventory.dragToDrop", {
		type = "boolean",
		default = true,
		category = "inventory",
		label = "inventory.pref_drag_drop",
	})

	preferences:Define("inventory.confirmDestroy", {
		type = "boolean",
		default = true,
		category = "inventory",
		label = "inventory.pref_confirm_destroy",
	})

	preferences:Define("inventory.confirmSell", {
		type = "boolean",
		default = true,
		category = "inventory",
		label = "inventory.pref_confirm_sell",
	})
end
