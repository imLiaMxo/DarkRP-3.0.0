local MODULE = DarkRP.Modules:Get("devtools")
local Dev = DarkRP.Dev

local Events = DarkRP.Events
local Services = DarkRP.Services
local Net = DarkRP.Net
local Database = DarkRP.Database
local Controller = DarkRP.Controller
local Config = DarkRP.Config
local Log = DarkRP.Log
local Compat = DarkRP.Compat
local Modules = DarkRP.Modules
local Version = DarkRP.Version
local Commands = DarkRP.Commands
local L = DarkRP.L
local EVENT_HEADER = "%-30s %9s %9s  %s"
local EVENT_ROW = "%-30s %9d %9d  %s"
local LISTENER_HEADER = "%8s  %-44s %s"
local LISTENER_ROW = "%8d  %-44s %s"
local SERVICE_HEADER = "%-20s %-9s %s"
local NET_HEADER = "%-32s %9s %9s %9s %12s"
local NET_ROW = "%-32s %9d %9d %9d %12d"
local COMPAT_ROW = "%5dx %s (%s)"
local API_HEADER = "%-18s %-9s %-16s %s"
local TASK_ROW = "%-32s %6d"
local TASK_HEADER = "%-32s %6s"
local MILLISECONDS = 1000
local MS_FORMAT = "%.2f"
local ANY_VERSION = "*"
local DEFAULT_NET_ROWS = 40
local MAX_NET_ROWS = 500
local STAT_FIELDS = {"sent", "received", "dropped", "bytes"}
local TRACE_SUBJECTS = {events = true, net = true}
local CORE_OWNER = "core"

local function eventNames()
	local names, seen = {}, {}

	for _, source in ipairs({Events.listeners, Events.descriptions, Events.counts}) do
		for name in pairs(source) do
			if not seen[name] then
				seen[name] = true
				names[#names + 1] = name
			end
		end
	end

	table.sort(names)

	return names
end

local function describeEvent(name)
	local description = Events.descriptions[name]

	if istable(description) then return description.description or "" end

	return description or ""
end

local function sortedKeys(source)
	local keys = {}

	for key in SortedPairs(source) do
		keys[#keys + 1] = key
	end

	return keys
end

function Dev:SetTracing(subject, enabled)
	if subject == "events" then
		Events.tracing = enabled
	end

	if enabled then
		Log:SetLevel("debug", subject)
	else
		Log.categoryLevels[subject] = nil
	end
end

function Dev:NetRows(limit)
	local rows = {}

	for name, stats in pairs(Net.stats) do
		rows[#rows + 1] = {name = name, stats = stats}
	end

	table.sort(rows, function(left, right)
		if left.stats.bytes ~= right.stats.bytes then return left.stats.bytes > right.stats.bytes end

		return left.name < right.name
	end)

	for index = #rows, limit + 1, -1 do
		rows[index] = nil
	end

	return rows
end

function Dev:ResetNetStats()
	for _, stats in pairs(Net.stats) do
		for _, field in ipairs(STAT_FIELDS) do
			stats[field] = 0
		end
	end
end

function Dev:ControllerLabels()
	local counts = {}

	for key in pairs(Controller.tasks) do
		local label = isentity(key) and IsValid(key) and key:GetClass() or tostring(key)

		counts[label] = (counts[label] or 0) + 1
	end

	return counts
end

MODULE:Command("events", {
	description = "List framework events with listener counts and descriptions.",
	permission = "dev.console",
	run = function(ply)
		local lines = {string.format(EVENT_HEADER, L("dev.col_event"), L("dev.col_listeners"), L("dev.col_emitted"), L("dev.col_description"))}

		for _, name in ipairs(eventNames()) do
			lines[#lines + 1] = string.format(EVENT_ROW, name, Events:Count(name), Events.counts[name] or 0, describeEvent(name))
		end

		Dev:Print(ply, lines)
	end,
})

MODULE:Command("listeners", {
	description = "List the listeners of one event in the order they run.",
	permission = "dev.console",
	args = {{name = "event", type = "string"}},
	run = function(ply, args)
		local listeners = Events.listeners[args.event]

		if not listeners then
			Commands:Reply(ply, "error", "dev.events_none", args.event)

			return
		end

		local lines = {string.format(LISTENER_HEADER, L("dev.col_priority"), L("dev.col_listener"), L("dev.col_owner"))}

		for _, listener in ipairs(listeners) do
			lines[#lines + 1] = string.format(LISTENER_ROW, listener.priority, listener.id, listener.owner or CORE_OWNER)
		end

		Dev:Print(ply, lines)
	end,
})

MODULE:Command("trace", {
	description = "Turn tracing of events or net traffic on or off.",
	permission = "dev.config",
	audit = true,
	args = {{name = "subject", type = "string"}, {name = "state", type = "boolean"}},
	run = function(ply, args)
		local subject = string.lower(args.subject)

		if not TRACE_SUBJECTS[subject] then
			Commands:Reply(ply, "error", "dev.trace_unknown", table.concat(sortedKeys(TRACE_SUBJECTS), ", "))

			return
		end

		Dev:SetTracing(subject, args.state)
		Commands:Reply(ply, "success", args.state and "dev.trace_on" or "dev.trace_off", subject)
	end,
})

MODULE:Command("services", {
	description = "List registered services with their version and owner.",
	permission = "dev.console",
	run = function(ply)
		local lines = {string.format(SERVICE_HEADER, L("dev.col_name"), L("dev.col_version"), L("dev.col_owner"))}

		for _, service in ipairs(Services:List()) do
			lines[#lines + 1] = string.format(SERVICE_HEADER, service.name, service.version, service.owner or CORE_OWNER)
		end

		Dev:Print(ply, lines)
	end,
})

MODULE:Command("netstats", {
	description = "Show per-message network counters ordered by bytes.",
	permission = "dev.console",
	args = {{name = "limit", type = "integer", optional = true, min = 1, max = MAX_NET_ROWS}},
	run = function(ply, args)
		local lines = {string.format(
			NET_HEADER,
			L("dev.col_message"),
			L("dev.col_sent"),
			L("dev.col_received"),
			L("dev.col_dropped"),
			L("dev.col_bytes")
		)}

		for _, row in ipairs(Dev:NetRows(args.limit or DEFAULT_NET_ROWS)) do
			local stats = row.stats

			lines[#lines + 1] = string.format(NET_ROW, row.name, stats.sent, stats.received, stats.dropped, stats.bytes)
		end

		Dev:Print(ply, lines)
	end,
})

MODULE:Command("netreset", {
	description = "Reset the network counters.",
	permission = "dev.profiler",
	run = function(ply)
		Dev:ResetNetStats()
		Commands:Reply(ply, "success", "dev.net_reset")
	end,
})

MODULE:Command("dbstats", {
	description = "Show database driver, query and write queue statistics.",
	permission = "dev.console",
	run = function(ply)
		local stats = Database.stats
		local driver = Database.driver
		local pool = driver and driver.PoolSize and driver:PoolSize() or 1
		local total = stats.time * MILLISECONDS
		local average = stats.queries > 0 and total / stats.queries or 0

		Dev:Print(ply, {
			L("dev.db_driver", Database:Dialect(), Dev:YesNo(Database:IsReady()), pool, Database.serverId),
			L("dev.db_queries", stats.queries, stats.errors, stats.slow, string.format(MS_FORMAT, total), string.format(MS_FORMAT, average)),
			L("dev.db_writes", Database:PendingWrites(), stats.flushes, stats.written),
			L("dev.db_tuning", Database.flushInterval, Database.flushThreshold, string.format(MS_FORMAT, Database.slowQuery * MILLISECONDS)),
		})
	end,
})

MODULE:Command("dbflush", {
	description = "Write every queued database change now.",
	permission = "dev.config",
	audit = true,
	run = function(ply)
		local console = not IsValid(ply)

		Database:Flush(function()
			if not console and not IsValid(ply) then return end

			Commands:Reply(ply, "success", "dev.db_flushed", Database:PendingWrites())
		end)
	end,
})

MODULE:Command("controller", {
	description = "Show the entity controller workload.",
	permission = "dev.console",
	run = function(ply)
		local budget = string.format(MS_FORMAT, Controller.budget * MILLISECONDS)

		local lines = {
			L("dev.controller_summary", Controller:Count(), #Controller.heap, Controller.executed, Controller.deferred, budget),
			string.format(TASK_HEADER, L("dev.col_name"), L("dev.col_tasks")),
		}

		for label, count in SortedPairs(Dev:ControllerLabels()) do
			lines[#lines + 1] = string.format(TASK_ROW, label, count)
		end

		Dev:Print(ply, lines)
	end,
})

MODULE:Command("loglevel", {
	description = "Set the minimum log level, optionally for one category.",
	permission = "dev.config",
	audit = true,
	args = {{name = "level", type = "string"}, {name = "category", type = "string", optional = true}},
	run = function(ply, args)
		local level = string.lower(args.level)

		if not Log.LEVELS[level] then
			Commands:Reply(ply, "error", "dev.loglevel_invalid", args.level, table.concat(Log.LEVEL_LABELS, ", "))

			return
		end

		if args.category then
			Log:SetLevel(level, args.category)
			Commands:Reply(ply, "success", "dev.loglevel_category", args.category, level)

			return
		end

		Config:Set("log.level", level, {source = "runtime", actor = ply})
		Commands:Reply(ply, "success", "dev.loglevel_set", level)
	end,
})

MODULE:Command("compat", {
	description = "List deprecated and unsupported API usage with call sites.",
	permission = "dev.console",
	run = function(ply)
		local report = Compat:Report()

		if #report == 0 then
			Dev:Print(ply, {L("dev.compat_none")})

			return
		end

		local lines = {L("dev.compat_header", #report)}

		for _, entry in ipairs(report) do
			lines[#lines + 1] = string.format(COMPAT_ROW, entry.count, entry.message, entry.site)
		end

		Dev:Print(ply, lines)
	end,
})

MODULE:Command("api", {
	description = "Show the framework API version and the range each module targets.",
	permission = "dev.console",
	run = function(ply)
		local api = DarkRP.API

		local lines = {
			L("dev.api_version", api.name, api.version),
			string.format(API_HEADER, L("dev.col_module"), L("dev.col_version"), L("dev.col_api"), L("dev.col_compatible")),
		}

		for _, module in ipairs(Modules:List()) do
			local range = module.manifest.api or ANY_VERSION
			local compatible = Dev:YesNo(Version.Satisfies(api.version, module.manifest.api))

			lines[#lines + 1] = string.format(API_HEADER, module.id, module.version, range, compatible)
		end

		Dev:Print(ply, lines)
	end,
})
