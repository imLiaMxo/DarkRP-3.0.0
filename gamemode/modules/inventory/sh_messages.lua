local Inventory = DarkRP.Inventory

local Net = DarkRP.Net
local HANDLE_BITS = 12
local SLOT_BITS = 8
local AMOUNT_BITS = 16
local SERIAL_LENGTH = 16
local MAX_SLOTS = 2 ^ SLOT_BITS - 1

Inventory.MAX_HANDLE = 2 ^ HANDLE_BITS - 1
Inventory.MAX_SLOTS = MAX_SLOTS
Inventory.MAX_AMOUNT = 2 ^ AMOUNT_BITS - 1

local Handle = Net.UInt(HANDLE_BITS)
local Slot = Net.UInt(SLOT_BITS)
local Amount = Net.UInt(AMOUNT_BITS)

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

Net:Define("inventory/move", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Handle, Slot, Handle, Slot, Amount},
	burst = 12,
	refill = 6,
})

Net:Define("inventory/use", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Handle, Slot},
	burst = 4,
	refill = 2,
})

Net:Define("inventory/drop", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Handle, Slot, Amount},
	burst = 4,
	refill = 2,
})

Net:Define("inventory/equip", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Handle, Slot},
	burst = 4,
	refill = 2,
})

Net:Define("inventory/unequip", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Slot},
	burst = 4,
	refill = 2,
})

Net:Define("inventory/close-request", {
	to = "server",
	fields = {Handle},
	burst = 4,
	refill = 2,
})

Net:Define("inventory/lock", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Handle},
	cooldown = 1,
})

local preferences = DarkRP.Services:Get("Preferences")

if preferences then
	preferences:Define("inventory.key", {
		type = "key",
		default = KEY_I,
		category = "controls",
		label = "inventory.pref_key",
	})
end
