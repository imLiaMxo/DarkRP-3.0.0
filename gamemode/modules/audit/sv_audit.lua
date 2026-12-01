local MODULE = DarkRP.Modules:Get("audit")
local Audit = MODULE:Service("Audit")

local Database = DarkRP.Database
local Events = DarkRP.Events
local Config = DarkRP.Config
local TABLE_NAME = "darkrp_audit"
local CONSOLE_ACTOR = "console"
local SECONDS_PER_DAY = 86400
local DEFAULT_LIMIT = 50
local MAX_LIMIT = 200
local EMPTY = {}

local FILTER_CLAUSES = {
	{field = "category", clause = "category = ?"},
	{field = "action", clause = "action = ?"},
	{field = "actor", clause = "actor = ?"},
	{field = "target", clause = "target = ?"},
	{field = "since", clause = "created_at >= ?"},
	{field = "before", clause = "created_at <= ?"},
}

Audit.recent = Audit.recent or {}

MODULE:Table(TABLE_NAME, {
	columns = {
		{"id", "id"},
		{"created_at", "time"},
		{"category", "string", length = 32},
		{"action", "string", length = 48},
		{"actor", "string", length = 32, nullable = true},
		{"target", "string", length = 64, nullable = true},
		{"data", "json"},
	},
	indexes = {{"category", "created_at"}, {"actor"}, {"target"}},
})

local function identify(subject)
	if subject == nil then return nil end
	if isstring(subject) then return subject end
	if not isentity(subject) then return tostring(subject) end
	if not IsValid(subject) then return CONSOLE_ACTOR end
	if subject:IsPlayer() then return subject:SteamID64() end

	return subject:GetClass()
end

function Audit:Log(category, action, details)
	details = details or EMPTY

	local entry = {
		created_at = os.time(),
		category = category,
		action = action,
		actor = identify(details.actor),
		target = identify(details.target),
		data = details.data,
	}

	local recent = self.recent

	recent[#recent + 1] = entry

	if #recent > Config:Get("audit.memoryEntries") then
		table.remove(recent, 1)
	end

	Database:QueueInsert(TABLE_NAME, entry)

	if Config:Get("audit.console") then
		MODULE:Info("%s/%s actor=%s target=%s", category, action, tostring(entry.actor), tostring(entry.target))
	end

	Events:Emit("AuditLogged", entry)

	return entry
end

function Audit:Recent(limit, category)
	local entries = {}
	local recent = self.recent

	for i = #recent, 1, -1 do
		if #entries >= (limit or DEFAULT_LIMIT) then break end

		if not category or recent[i].category == category then
			entries[#entries + 1] = recent[i]
		end
	end

	return entries
end

function Audit:Query(filter, callback)
	filter = filter or EMPTY

	local clauses, params = {}, {}

	for _, rule in ipairs(FILTER_CLAUSES) do
		local value = filter[rule.field]

		if value ~= nil then
			clauses[#clauses + 1] = rule.clause
			params[#params + 1] = value
		end
	end

	local where

	if #clauses > 0 then
		where = {table.concat(clauses, " AND "), unpack(params)}
	end

	Database:Select(TABLE_NAME, {
		where = where,
		order = "id DESC",
		limit = math.Clamp(filter.limit or DEFAULT_LIMIT, 1, MAX_LIMIT),
		offset = filter.offset,
	}, callback, function() callback({}) end)
end

function Audit:Prune()
	local days = Config:Get("audit.retentionDays")
	if days <= 0 then return end

	Database:Query("DELETE FROM " .. TABLE_NAME .. " WHERE created_at < ?", {os.time() - days * SECONDS_PER_DAY})
end

MODULE:On("Audit", "record", function(category, action, details)
	Audit:Log(category, action, details)
end)

MODULE:On("CommandRun", "record-command", function(ply, definition, _, raw)
	if not definition.audit then return end

	Audit:Log("command", definition.name, {actor = ply, data = {arguments = raw}})
end)

MODULE:On("NetViolationKick", "record-kick", function(ply, message, reason)
	Audit:Log("security", "net_violation_kick", {actor = ply, data = {message = message, reason = reason}})
end)

MODULE:On("ConfigChanged", "record-config", function(key, _, _, options)
	if not options.actor then return end

	Audit:Log("config", "changed", {actor = options.actor, target = key})
end)

MODULE:On("ModuleReloaded", "record-reload", function(id)
	Audit:Log("system", "module_reloaded", {target = id})
end)

MODULE:On("DatabaseReady", "prune", function()
	Audit:Prune()
end)
