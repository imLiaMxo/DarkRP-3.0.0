local MODULE = DarkRP.Modules:Get("devtools")
local Dev = DarkRP.Dev

local Profiler = DarkRP.Profiler
local Modules = DarkRP.Modules
local Commands = DarkRP.Commands
local L = DarkRP.L
local SysTime = SysTime
local REPORT_HEADER = "%-11s %8s %11s %10s %10s  %s"
local REPORT_ROW = "%-11s %8d %11.3f %10.4f %10.3f  %s"
local MODULE_HEADER = "%-20s %8s %11s %10s"
local MODULE_ROW = "%-20s %8d %11.3f %10.3f"
local SECONDS_FORMAT = "%.1f"
local MILLISECONDS = 1000
local DEFAULT_LIMIT = 25
local MAX_LIMIT = 200
local CORE_OWNER = "core"
local UNKNOWN_OWNER = "unknown"

local OWNER_PATTERNS = {
	hook = "darkrp/([^/]+)/",
	timer = "darkrp/([^/]+)/",
	event = "> ([^/]+)/",
	net = "^([^/]+)/",
}

local ACTIONS = {}

local function ownershipIndex()
	local scripted, receivers = {}, {}

	for _, module in ipairs(Modules:List()) do
		for _, class in ipairs(module.scripted or {}) do
			scripted[class] = module.id
		end

		for name in pairs(module.receivers) do
			receivers[name] = module.id
		end
	end

	return {scripted = scripted, receivers = receivers}
end

function Dev:OwnerOf(record, index)
	local category, name = record.category, record.name

	if category == "command" then
		local definition = Commands.registry[name]

		return definition and definition.owner or CORE_OWNER
	end

	if category == "controller" then return index.scripted[name] or UNKNOWN_OWNER end
	if category == "net" and index.receivers[name] then return index.receivers[name] end

	local pattern = OWNER_PATTERNS[category]

	return pattern and string.match(name, pattern) or category
end

function Dev:ProfileByModule()
	local index = ownershipIndex()
	local totals, rows = {}, {}

	for _, record in pairs(Profiler.records) do
		local owner = self:OwnerOf(record, index)
		local total = totals[owner]

		if not total then
			total = {owner = owner, calls = 0, total = 0, peak = 0}
			totals[owner] = total
			rows[#rows + 1] = total
		end

		total.calls = total.calls + record.calls
		total.total = total.total + record.total * MILLISECONDS
		total.peak = math.max(total.peak, record.peak * MILLISECONDS)
	end

	table.sort(rows, function(left, right)
		if left.total ~= right.total then return left.total > right.total end

		return left.owner < right.owner
	end)

	return rows
end

function Dev:ProfilerElapsed()
	if Profiler.startedAt <= 0 then return 0 end

	local finishedAt = not Profiler:IsActive() and self.profilerStoppedAt or SysTime()

	return math.max(finishedAt - Profiler.startedAt, 0)
end

function Dev:ProfilerLines(category, limit)
	local rows = Profiler:Report({category = category, limit = limit})
	local state = L(Profiler:IsActive() and "dev.active" or "dev.inactive")
	local elapsed = string.format(SECONDS_FORMAT, self:ProfilerElapsed())
	local lines = {L("dev.profiler_state", state, table.Count(Profiler.records), elapsed)}

	if #rows == 0 then
		lines[#lines + 1] = L("dev.profiler_empty")

		return lines
	end

	lines[#lines + 1] = string.format(
		REPORT_HEADER,
		L("dev.col_category"),
		L("dev.col_calls"),
		L("dev.col_total"),
		L("dev.col_average"),
		L("dev.col_peak"),
		L("dev.col_name")
	)

	for _, row in ipairs(rows) do
		lines[#lines + 1] = string.format(REPORT_ROW, row.category, row.calls, row.total, row.average, row.peak, row.name)
	end

	lines[#lines + 1] = L("dev.profiler_by_module")
	lines[#lines + 1] = string.format(MODULE_HEADER, L("dev.col_module"), L("dev.col_calls"), L("dev.col_total"), L("dev.col_peak"))

	for _, row in ipairs(self:ProfileByModule()) do
		lines[#lines + 1] = string.format(MODULE_ROW, row.owner, row.calls, row.total, row.peak)
	end

	return lines
end

function ACTIONS.start(ply)
	Profiler:Start()
	Dev.profilerStoppedAt = nil
	Commands:Reply(ply, "success", "dev.profiler_started")
end

function ACTIONS.stop(ply)
	if Profiler:IsActive() then
		Dev.profilerStoppedAt = SysTime()
	end

	Profiler:Stop()
	Commands:Reply(ply, "success", "dev.profiler_stopped", string.format(SECONDS_FORMAT, Dev:ProfilerElapsed()))
end

function ACTIONS.reset(ply)
	local wasActive = Profiler:IsActive()

	Profiler:Start()

	if not wasActive then
		Profiler:Stop()
		Dev.profilerStoppedAt = SysTime()
	end

	Commands:Reply(ply, "success", "dev.profiler_reset")
end

function ACTIONS.report(ply, args)
	local category = args.category
	local limit = args.limit or tonumber(category)

	if tonumber(category) then
		category = nil
	end

	Dev:Print(ply, Dev:ProfilerLines(category, math.Clamp(math.floor(limit or DEFAULT_LIMIT), 1, MAX_LIMIT)))
end

MODULE:Command("profiler", {
	description = "Control the profiler: start, stop, reset or report [category] [limit].",
	permission = "dev.profiler",
	args = {
		{name = "action", type = "string"},
		{name = "category", type = "string", optional = true},
		{name = "limit", type = "integer", optional = true},
	},
	run = function(ply, args)
		Dev:Dispatch(ply, ACTIONS, args.action, args)
	end,
})
