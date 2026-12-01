local Economy = DarkRP.Economy

local Net = DarkRP.Net
local NAME_LENGTH = 32
local REASON_LENGTH = 48
local PARTY_LENGTH = 48
local NOTE_LENGTH = 64
local NUMBER_LENGTH = Economy.ACCOUNT_NUMBER_LENGTH
local MAX_ACCOUNTS = 31
local MAX_STATEMENT = 50
local MAX_ORDERS = 31
local TIME_BITS = 32

Economy.NAME_LENGTH = NAME_LENGTH
Economy.MAX_STATEMENT = MAX_STATEMENT

local AccountRecord = Net.Struct({
	{"id", Net.Double},
	{"type", Net.Id},
	{"name", Net.String(NAME_LENGTH)},
	{"balance", Net.Money},
	{"frozen", Net.Bool},
})

local StatementLine = Net.Struct({
	{"time", Net.UInt(TIME_BITS)},
	{"amount", Net.Money},
	{"balance", Net.Money},
	{"reason", Net.String(REASON_LENGTH)},
	{"party", Net.String(PARTY_LENGTH)},
})

local OrderRecord = Net.Struct({
	{"id", Net.Double},
	{"from", Net.Double},
	{"to", Net.String(NUMBER_LENGTH)},
	{"amount", Net.Money},
	{"period", Net.UInt(TIME_BITS)},
	{"nextRun", Net.UInt(TIME_BITS)},
	{"reason", Net.String(REASON_LENGTH)},
})

Net:Define("economy/accounts", {fields = {Net.Array(AccountRecord, MAX_ACCOUNTS)}})
Net:Define("economy/balance", {fields = {Net.Double, Net.Money}})
Net:Define("economy/bank-open", {})
Net:Define("economy/statement-data", {fields = {Net.Double, Net.Array(StatementLine, MAX_STATEMENT)}})
Net:Define("economy/orders", {fields = {Net.Array(OrderRecord, MAX_ORDERS)}})

Net:Define("economy/deposit", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Double, Net.Money},
	burst = 4,
	refill = 1,
})

Net:Define("economy/withdraw", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Double, Net.Money},
	burst = 4,
	refill = 1,
})

Net:Define("economy/transfer", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Double, Net.String(NUMBER_LENGTH), Net.Optional(Net.Player), Net.Money, Net.String(NOTE_LENGTH)},
	burst = 3,
	refill = 0.5,
})

Net:Define("economy/open", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Id, Net.String(NAME_LENGTH)},
	cooldown = 2,
})

Net:Define("economy/close", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Double},
	cooldown = 2,
})

Net:Define("economy/statement", {
	to = "server",
	fields = {Net.Double},
	cooldown = 1,
})

Net:Define("economy/order-create", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Double, Net.String(NUMBER_LENGTH), Net.Money, Net.UInt(TIME_BITS), Net.String(REASON_LENGTH)},
	cooldown = 2,
})

Net:Define("economy/order-cancel", {
	to = "server",
	sequenced = true,
	fields = {Net.Double},
	cooldown = 1,
})
