local Admin = DarkRP.Admin

local Net = DarkRP.Net
local STEAMID_LENGTH = 20
local NAME_LENGTH = 64
local ACTOR_LENGTH = 32
local REASON_LENGTH = 255
local GROUP_LENGTH = 32
local NODE_LENGTH = 96
local CLASS_LENGTH = 64
local MODEL_LENGTH = 128
local ACCOUNT_LENGTH = 16
local LABEL_LENGTH = 48
local SEARCH_LENGTH = 48
local CATEGORY_LENGTH = 32
local ACTION_LENGTH = 48
local TARGET_LENGTH = 64
local PREVIEW_LENGTH = 255
local TIME_BITS = 32
local CHUNK_BITS = 8
local PAGE_BITS = 16
local COUNT_BITS = 16
local SLOT_BITS = 16
local AMOUNT_BITS = 32
local HEALTH_BITS = 32
local MAX_GROUPS = 31
local MAX_OVERRIDES = 127
local MAX_ACCOUNTS = 31
local MAX_CLASSES = 127
local MAX_RESULTS = 25
local PUNISHMENT_CHUNK = 20
local LEDGER_CHUNK = 25
local ITEM_CHUNK = 40
local AUDIT_PAGE = 25

Admin.REASON_LENGTH = REASON_LENGTH
Admin.PUNISHMENT_CHUNK = PUNISHMENT_CHUNK
Admin.LEDGER_CHUNK = LEDGER_CHUNK
Admin.ITEM_CHUNK = ITEM_CHUNK
Admin.AUDIT_PAGE = AUDIT_PAGE
Admin.MAX_RESULTS = MAX_RESULTS
Admin.MAX_OVERRIDES = MAX_OVERRIDES
Admin.MAX_CLASSES = MAX_CLASSES
Admin.PREVIEW_LENGTH = PREVIEW_LENGTH

local SteamId = Net.String(STEAMID_LENGTH)
local Time = Net.UInt(TIME_BITS)
local Chunk = Net.UInt(CHUNK_BITS)

local PunishmentRecord = Net.Struct({
	{"id", Net.Double},
	{"kind", Net.Enum(Admin.KINDS)},
	{"reason", Net.String(REASON_LENGTH)},
	{"actor", Net.String(ACTOR_LENGTH)},
	{"createdAt", Time},
	{"expiresAt", Time},
	{"revokedAt", Time},
	{"revokedBy", Net.String(ACTOR_LENGTH)},
})

local GroupRecord = Net.Struct({
	{"id", Net.String(GROUP_LENGTH)},
	{"expires", Time},
})

local OverrideRecord = Net.Struct({
	{"node", Net.String(NODE_LENGTH)},
	{"allow", Net.Bool},
	{"expires", Time},
})

local AccountRecord = Net.Struct({
	{"number", Net.String(ACCOUNT_LENGTH)},
	{"type", Net.String(LABEL_LENGTH)},
	{"name", Net.String(LABEL_LENGTH)},
	{"balance", Net.Money},
	{"frozen", Net.Bool},
})

local LedgerRecord = Net.Struct({
	{"time", Time},
	{"from", Net.String(ACCOUNT_LENGTH)},
	{"to", Net.String(ACCOUNT_LENGTH)},
	{"amount", Net.Money},
	{"reason", Net.String(LABEL_LENGTH)},
})

local ItemRecord = Net.Struct({
	{"inventory", Net.String(LABEL_LENGTH)},
	{"slot", Net.UInt(SLOT_BITS)},
	{"item", Net.String(CLASS_LENGTH)},
	{"amount", Net.UInt(AMOUNT_BITS)},
	{"durability", Net.Float},
	{"serial", Net.String(LABEL_LENGTH)},
})

local ClassRecord = Net.Struct({
	{"class", Net.String(CLASS_LENGTH)},
	{"count", Net.UInt(COUNT_BITS)},
})

local SearchRecord = Net.Struct({
	{"steamId", SteamId},
	{"name", Net.String(NAME_LENGTH)},
	{"rpName", Net.String(NAME_LENGTH)},
	{"lastSeen", Time},
	{"online", Net.Bool},
})

local AuditRecord = Net.Struct({
	{"time", Time},
	{"category", Net.String(CATEGORY_LENGTH)},
	{"action", Net.String(ACTION_LENGTH)},
	{"actor", Net.String(NAME_LENGTH)},
	{"target", Net.String(TARGET_LENGTH)},
	{"data", Net.String(PREVIEW_LENGTH)},
})

Net:Define("admin/investigate", {
	to = "server",
	fields = {SteamId},
	cooldown = 1,
	permission = "admin.investigate",
})

Net:Define("admin/search", {
	to = "server",
	fields = {Net.String(SEARCH_LENGTH)},
	cooldown = 1,
	permission = "admin.investigate",
})

Net:Define("admin/history", {
	to = "server",
	fields = {SteamId},
	cooldown = 1,
	permission = "admin.history",
})

Net:Define("admin/audit-request", {
	to = "server",
	fields = {
		Net.String(CATEGORY_LENGTH),
		Net.String(NAME_LENGTH),
		Net.String(TARGET_LENGTH),
		Net.UInt(PAGE_BITS),
	},
	cooldown = 0.5,
	permission = "admin.audit.view",
})

Net:Define("admin/inv-identity", {
	fields = {
		SteamId,
		Net.Bool,
		Net.String(NAME_LENGTH),
		Net.String(NAME_LENGTH),
		Time,
		Time,
		Time,
		Net.String(LABEL_LENGTH),
		Net.String(GROUP_LENGTH),
	},
})

Net:Define("admin/inv-access", {
	fields = {SteamId, Net.Array(GroupRecord, MAX_GROUPS), Net.Array(OverrideRecord, MAX_OVERRIDES)},
})

Net:Define("admin/inv-punishments", {
	fields = {SteamId, Chunk, Net.Bool, Net.Array(PunishmentRecord, PUNISHMENT_CHUNK)},
})

Net:Define("admin/inv-accounts", {fields = {SteamId, Net.Array(AccountRecord, MAX_ACCOUNTS)}})
Net:Define("admin/inv-ledger", {fields = {SteamId, Chunk, Net.Bool, Net.Array(LedgerRecord, LEDGER_CHUNK)}})
Net:Define("admin/inv-items", {fields = {SteamId, Chunk, Net.Bool, Net.Array(ItemRecord, ITEM_CHUNK)}})
Net:Define("admin/inv-entities", {fields = {SteamId, Net.Array(ClassRecord, MAX_CLASSES)}})
Net:Define("admin/inv-done", {fields = {SteamId}})
Net:Define("admin/search-results", {fields = {Net.Array(SearchRecord, MAX_RESULTS)}})

Net:Define("admin/audit-page", {
	fields = {Net.UInt(PAGE_BITS), Net.Bool, Net.Array(AuditRecord, AUDIT_PAGE)},
})

Net:Define("admin/entity-info", {
	fields = {
		Net.EntityIndex,
		Net.String(CLASS_LENGTH),
		Net.String(MODEL_LENGTH),
		Net.Vector,
		Net.String(NAME_LENGTH),
		SteamId,
		Net.String(STEAMID_LENGTH),
		Net.Int(HEALTH_BITS),
		Net.Int(HEALTH_BITS),
		Net.Map,
	},
})
