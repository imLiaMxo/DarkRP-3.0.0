local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

Inventory.INVENTORIES_TABLE = "darkrp_inventories"
Inventory.ITEMS_TABLE = "darkrp_items"
Inventory.QUARANTINE_ID = -1

MODULE:Table(Inventory.INVENTORIES_TABLE, {
	columns = {
		{"id", "bigint"},
		{"owner_type", "string", length = 16},
		{"owner_id", "string", length = 32},
		{"type", "string", length = 32},
		{"meta", "json", nullable = true},
		{"created_at", "time"},
	},
	primary = {"id"},
	indexes = {{"owner_type", "owner_id"}},
})

MODULE:Table(Inventory.ITEMS_TABLE, {
	columns = {
		{"id", "bigint"},
		{"inventory_id", "bigint"},
		{"slot", "integer"},
		{"item_def", "string", length = 64},
		{"amount", "integer"},
		{"durability", "number", nullable = true},
		{"serial_no", "string", length = 32, nullable = true},
		{"first_owner", "string", length = 32, nullable = true},
		{"meta", "json"},
		{"created_at", "time"},
	},
	primary = {"id"},
	indexes = {{"inventory_id"}, {"serial_no"}},
})
