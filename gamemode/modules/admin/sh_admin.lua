local MODULE = DarkRP.Modules:Get("admin")
local Admin = MODULE:Service("Admin")

local Net = DarkRP.Net
local SPECTATE_LABEL_LENGTH = 64
local SECONDS_PER_DAY = 86400
local DEFAULT_WARN_DAYS = 30
local DEFAULT_BAN_LIMIT_DAYS = 7

Admin.KINDS = {"warn", "kick", "ban", "mute", "gag"}
Admin.KIND_SET = {}
Admin.RESTRICTIONS = {mute = true, gag = true}

for _, kind in ipairs(Admin.KINDS) do
	Admin.KIND_SET[kind] = true
end

local NODES = {
	{"admin.menu", "Open the administration menu.", "moderator"},
	{"admin.notify", "Receive staff announcements.", "moderator"},
	{"admin.warn", "Warn players.", "moderator"},
	{"admin.kick", "Kick players.", "moderator"},
	{"admin.mute", "Mute and unmute text chat.", "moderator"},
	{"admin.gag", "Gag and ungag voice chat.", "moderator"},
	{"admin.ban", "Ban players for a limited time.", "admin"},
	{"admin.ban.permanent", "Ban players permanently or beyond the temporary limit.", "admin"},
	{"admin.unban", "Lift bans.", "admin"},
	{"admin.history", "View the punishment history of a player.", "moderator"},
	{"admin.freeze", "Freeze and unfreeze players.", "moderator"},
	{"admin.slay", "Kill players.", "admin"},
	{"admin.teleport", "Teleport to, bring and return players.", "moderator"},
	{"admin.spectate", "Spectate players.", "moderator"},
	{"admin.noclip", "Toggle noclip for yourself or others.", "moderator"},
	{"admin.god", "Toggle god mode.", "admin"},
	{"admin.cloak", "Toggle invisibility.", "admin"},
	{"admin.setname", "Force a roleplay name on a player.", "admin"},
	{"admin.playtime", "Change the recorded playtime of a player.", "superadmin"},
	{"admin.investigate", "View the identity and punishments of any player.", "moderator"},
	{"admin.inspect.access", "Inspect the job, groups and permissions of a player.", "admin"},
	{"admin.inspect.economy", "Inspect the accounts and transactions of a player.", "admin"},
	{"admin.inspect.items", "Inspect the inventories of a player.", "admin"},
	{"admin.inspect.entities", "Inspect the entities a player owns.", "moderator"},
	{"admin.inspect.entity", "Inspect the entity you are looking at.", "moderator"},
	{"admin.audit.view", "Read the audit and staff activity logs.", "admin"},
}

for _, node in ipairs(NODES) do
	MODULE:Permission(node[1], {description = node[2], default = node[3]})
end

local function admin(key, definition)
	definition.category = "admin"
	MODULE:Config("admin." .. key, definition)
end

admin("requireReason", {
	type = "boolean",
	default = false,
	replicated = true,
	description = "Refuse punishments that are issued without a reason.",
})

admin("warnLifetime", {
	type = "duration",
	default = DEFAULT_WARN_DAYS * SECONDS_PER_DAY,
	min = 0,
	description = "Seconds a warning counts as active. Zero never expires.",
})

admin("warnKickThreshold", {
	type = "integer",
	default = 0,
	min = 0,
	description = "Active warnings at which a player is kicked automatically. Zero disables it.",
})

admin("warnBanThreshold", {
	type = "integer",
	default = 0,
	min = 0,
	description = "Active warnings at which a player is banned automatically. Zero disables it.",
})

admin("warnBanDuration", {
	type = "duration",
	default = SECONDS_PER_DAY,
	min = 0,
	description = "Length of the automatic ban issued at the warning threshold. Zero is permanent.",
})

admin("maxTemporaryBan", {
	type = "duration",
	default = DEFAULT_BAN_LIMIT_DAYS * SECONDS_PER_DAY,
	min = 60,
	replicated = true,
	description = "Longest ban staff without admin.ban.permanent may issue.",
})

admin("announce", {
	type = "enum",
	options = {"none", "staff", "everyone"},
	default = "staff",
	description = "Who is told when a punishment is issued.",
})

admin("inspectRange", {
	type = "number",
	default = 4000,
	min = 64,
	description = "Furthest distance at which an entity can be inspected.",
})

admin("sweepInterval", {
	type = "duration",
	default = 30,
	min = 5,
	description = "Seconds between checks for expired bans, mutes and gags.",
})

MODULE:Var("spectating", {codec = Net.String(SPECTATE_LABEL_LENGTH), private = true})
