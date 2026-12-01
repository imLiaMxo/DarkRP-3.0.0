local MODULE = DarkRP.Modules:Get("audit")

MODULE:Config("audit.retentionDays", {
	type = "integer",
	default = 90,
	min = 0,
	category = "audit",
	description = "Days audit entries are kept. Zero keeps them forever.",
})

MODULE:Config("audit.console", {
	type = "boolean",
	default = false,
	category = "audit",
	description = "Echo audit entries to the server console.",
})

MODULE:Config("audit.memoryEntries", {
	type = "integer",
	default = 500,
	min = 50,
	max = 5000,
	category = "audit",
	description = "Recent entries kept in memory for live viewers.",
})
