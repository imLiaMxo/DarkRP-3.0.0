local MODULE = DarkRP.Modules:Get("scoreboard")

MODULE:Config("scoreboard.showGroups", {
	type = "boolean",
	default = true,
	replicated = true,
	category = "scoreboard",
	description = "Show the staff group of each player on the scoreboard.",
})

MODULE:Phrases("en", {
	["scoreboard.players"] = "%d / %d players",
	["scoreboard.ping"] = "%d ms",
	["scoreboard.copy_steamid"] = "Copy SteamID",
	["scoreboard.open_profile"] = "Open Steam profile",
	["scoreboard.copied"] = "Copied to the clipboard.",
})
