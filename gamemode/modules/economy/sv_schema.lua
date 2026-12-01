local MODULE = DarkRP.Modules:Get("economy")
local Economy = DarkRP.Economy

Economy.ACCOUNTS_TABLE = "darkrp_accounts"
Economy.LEDGER_TABLE = "darkrp_ledger"
Economy.ORDERS_TABLE = "darkrp_standing_orders"

MODULE:Table(Economy.ACCOUNTS_TABLE, {
	columns = {
		{"id", "bigint"},
		{"owner_type", "string", length = 16},
		{"owner_id", "string", length = 32},
		{"type", "string", length = 32},
		{"name", "string", length = 48},
		{"balance", "bigint"},
		{"frozen", "boolean"},
		{"created_at", "time"},
	},
	primary = {"id"},
	indexes = {{"owner_type", "owner_id"}},
})

MODULE:Table(Economy.LEDGER_TABLE, {
	columns = {
		{"id", "id"},
		{"created_at", "time"},
		{"from_account", "bigint", nullable = true},
		{"to_account", "bigint", nullable = true},
		{"amount", "bigint"},
		{"reason", "string", length = 48},
		{"source", "string", length = 48},
		{"actor", "string", length = 32, nullable = true},
		{"from_balance", "bigint", nullable = true},
		{"to_balance", "bigint", nullable = true},
		{"idem_key", "string", length = 64, nullable = true},
		{"meta", "json"},
	},
	indexes = {{"from_account"}, {"to_account"}, {"idem_key"}, {"created_at"}},
})

MODULE:Table(Economy.ORDERS_TABLE, {
	columns = {
		{"id", "bigint"},
		{"from_account", "bigint"},
		{"to_account", "bigint"},
		{"amount", "bigint"},
		{"period", "integer"},
		{"next_run", "time"},
		{"reason", "string", length = 48},
		{"created_by", "steamid"},
		{"failures", "integer"},
		{"active", "boolean", default = true},
	},
	primary = {"id"},
	indexes = {{"from_account"}},
})
