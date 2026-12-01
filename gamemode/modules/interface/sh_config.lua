local MODULE = DarkRP.Modules:Get("interface")

MODULE:Config("interface.accent", {
	type = "color",
	default = Color(74, 222, 128),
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

MODULE:Config("interface.blur", {
	type = "boolean",
	default = true,
	replicated = true,
	category = "interface",
	description = "Blur the world behind windows.",
})

MODULE:Config("interface.downloadIcons", {
	type = "boolean",
	default = true,
	category = "interface",
	description = "Send the interface icons to clients. Turn off when they are shipped through the Workshop.",
})
