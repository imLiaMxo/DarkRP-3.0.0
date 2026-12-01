local MODULE = DarkRP.Modules:Get("interface")

MODULE:Config("interface.accent", {
	type = "color",
	default = Color(64, 148, 255),
	replicated = true,
	category = "interface",
	description = "Accent colour used across the interface.",
})

MODULE:Config("interface.serverName", {
	type = "string",
	default = "DarkRP",
	replicated = true,
	maxLength = 48,
	category = "interface",
	description = "Name shown at the top of the main menu.",
})
