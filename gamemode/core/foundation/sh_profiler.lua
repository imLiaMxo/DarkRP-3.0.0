local Profiler = DarkRP.Profiler or {}

DarkRP.Profiler = Profiler

local SysTime = SysTime
local MILLISECONDS = 1000
local DEFAULT_LIMIT = 25
local DEFAULT_SPIKE = 0.008
local SORT_KEYS = {total = true, calls = true, peak = true, average = true}

Profiler.active = Profiler.active or false
Profiler.records = Profiler.records or {}
Profiler.spikeThreshold = Profiler.spikeThreshold or DEFAULT_SPIKE
Profiler.startedAt = Profiler.startedAt or 0
Profiler.stoppedAt = Profiler.stoppedAt or 0

function Profiler:Record(category, name, elapsed)
	local key = category .. "|" .. name
	local record = self.records[key]

	if not record then
		record = {category = category, name = name, calls = 0, total = 0, peak = 0}
		self.records[key] = record
	end

	record.calls = record.calls + 1
	record.total = record.total + elapsed

	if elapsed > record.peak then
		record.peak = elapsed
	end

	if elapsed < self.spikeThreshold then return end

	DarkRP.Log:Warn("profiler", "spike %.2fms in %s '%s'", elapsed * MILLISECONDS, category, name)
end

local function finish(category, name, startedAt, ...)
	Profiler:Record(category, name, SysTime() - startedAt)

	return ...
end

function Profiler:Wrap(category, name, callback)
	return function(...)
		if not Profiler.active then return callback(...) end

		return finish(category, name, SysTime(), callback(...))
	end
end

function Profiler:Measure(category, name, callback, ...)
	if not self.active then return callback(...) end

	return finish(category, name, SysTime(), callback(...))
end

function Profiler:Reset()
	self.records = {}
	self.startedAt = SysTime()
	self.stoppedAt = 0
end

function Profiler:Start()
	self:Reset()
	self.active = true
end

function Profiler:Stop()
	if not self.active then return end

	self.active = false
	self.stoppedAt = SysTime()
end

function Profiler:Elapsed()
	local finishedAt = self.active and SysTime() or self.stoppedAt

	return math.max(finishedAt - self.startedAt, 0)
end

function Profiler:IsActive()
	return self.active
end

function Profiler:Report(options)
	options = options or {}

	local sortKey = SORT_KEYS[options.sort] and options.sort or "total"
	local rows = {}

	for _, record in pairs(self.records) do
		if not options.category or record.category == options.category then
			rows[#rows + 1] = {
				category = record.category,
				name = record.name,
				calls = record.calls,
				total = record.total * MILLISECONDS,
				peak = record.peak * MILLISECONDS,
				average = record.total / record.calls * MILLISECONDS,
			}
		end
	end

	table.sort(rows, function(left, right) return left[sortKey] > right[sortKey] end)

	for i = #rows, (options.limit or DEFAULT_LIMIT) + 1, -1 do
		rows[i] = nil
	end

	return rows
end

function Profiler:Print(options)
	local rows = self:Report(options)

	MsgN(string.format("%-10s %8s %10s %10s %10s  %s", "category", "calls", "total ms", "avg ms", "peak ms", "name"))

	for _, row in ipairs(rows) do
		MsgN(string.format("%-10s %8d %10.3f %10.4f %10.3f  %s", row.category, row.calls, row.total, row.average, row.peak, row.name))
	end
end
