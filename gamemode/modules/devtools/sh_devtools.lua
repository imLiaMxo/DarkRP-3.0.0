local MODULE = DarkRP.Modules:Get("devtools")
local Dev = MODULE:Service("Dev")

local Net = DarkRP.Net
local LINE_LENGTH = 255
local CATEGORY_LENGTH = 32
local PRINT_CHUNK = 31
local LOG_CHUNK = 31
local TIME_BITS = 32
local LEVEL_BITS = 3
local SKIPPED_BITS = 16

Dev.LINE_LENGTH = LINE_LENGTH
Dev.PRINT_CHUNK = PRINT_CHUNK
Dev.LOG_CHUNK = LOG_CHUNK
Dev.MAX_SKIPPED = 2 ^ SKIPPED_BITS - 1

MODULE:Permission("dev.console", {
	description = "Read framework state, run inspection commands and watch the live server log.",
	default = "superadmin",
})

MODULE:Permission("dev.reload", {
	description = "Hot reload, enable and disable modules.",
	default = "superadmin",
})

MODULE:Permission("dev.config", {
	description = "Change configuration, log levels and tracing at runtime.",
	default = "superadmin",
})

MODULE:Permission("dev.profiler", {
	description = "Start, stop and read the profiler and reset diagnostic counters.",
	default = "superadmin",
})

MODULE:Config("dev.logStreamInterval", {
	type = "number",
	default = 0.5,
	min = 0.1,
	max = 10,
	category = "devtools",
	description = "Seconds between batches of log lines sent to developer consoles.",
})

MODULE:Config("dev.logBacklog", {
	type = "integer",
	default = 64,
	min = 0,
	max = 512,
	category = "devtools",
	description = "Recent log lines sent to a developer console when it starts watching.",
})

MODULE:Config("dev.logBuffer", {
	type = "integer",
	default = 256,
	min = 32,
	max = 4096,
	category = "devtools",
	description = "Log lines held between batches before the oldest are skipped.",
})

MODULE:Config("dev.maxOutputLines", {
	type = "integer",
	default = 400,
	min = 16,
	max = 2000,
	category = "devtools",
	description = "Most lines a single command may print to a player's console.",
})

MODULE:Config("dev.dumpRange", {
	type = "number",
	default = 2048,
	min = 64,
	category = "devtools",
	description = "Distance within which the entity dump looks for a target.",
})

local LogEntry = Net.Struct({
	{"time", Net.UInt(TIME_BITS)},
	{"level", Net.UInt(LEVEL_BITS)},
	{"category", Net.String(CATEGORY_LENGTH)},
	{"message", Net.String(LINE_LENGTH)},
})

Net:Define("dev/print", {fields = {Net.Array(Net.String(LINE_LENGTH), PRINT_CHUNK)}})
Net:Define("dev/log", {fields = {Net.UInt(SKIPPED_BITS), Net.Array(LogEntry, LOG_CHUNK)}})

Net:Define("dev/log-subscribe", {
	to = "server",
	permission = "dev.console",
	fields = {Net.Bool},
	burst = 4,
	refill = 2,
})
