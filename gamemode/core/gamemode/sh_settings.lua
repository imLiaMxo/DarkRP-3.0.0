local Config = DarkRP.Config

local Net = DarkRP.Net
local Log = DarkRP.Log
local Profiler = DarkRP.Profiler
local READY_COOLDOWN = 5
local MILLISECONDS = 1000

Net:Define("core/ready", {to = "server", requireReady = false, cooldown = READY_COOLDOWN})

Config:Define("core.language", {
	type = "string",
	default = "en",
	replicated = true,
	category = "core",
	description = "Language used for server generated text and as the client fallback.",
})

Config:Define("log.level", {
	type = "enum",
	options = {"debug", "info", "warn", "error"},
	default = "info",
	category = "core",
	description = "Minimum severity written to the console.",
})

Config:Define("profiler.spikeMs", {
	type = "number",
	default = 8,
	min = 0.1,
	category = "core",
	description = "Calls slower than this are reported while the profiler is running.",
})

Config:Define("net.violationKickScore", {
	type = "integer",
	default = 200,
	min = 0,
	category = "core",
	description = "Violation score at which a client is kicked. Zero disables kicking.",
})

Config:Define("database.flushInterval", {
	type = "number",
	default = 5,
	min = 1,
	max = 300,
	category = "core",
	description = "Seconds between batched database writes.",
})

Config:Define("database.flushThreshold", {
	type = "integer",
	default = 250,
	min = 1,
	category = "core",
	description = "Queued writes that trigger an immediate flush.",
})

Config:Define("database.slowQueryMs", {
	type = "number",
	default = 50,
	min = 1,
	category = "core",
	description = "Queries slower than this are logged.",
})

Config:Define("controller.budgetMs", {
	type = "number",
	default = 2,
	min = 0.1,
	category = "core",
	description = "Maximum time the entity controller may spend per tick.",
})

Config:Bind("log.level", "core/log-level", function(level)
	Log:SetLevel(level)
end)

Config:Bind("profiler.spikeMs", "core/profiler-spike", function(threshold)
	Profiler.spikeThreshold = threshold / MILLISECONDS
end)
