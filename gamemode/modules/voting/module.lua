return {
	id = "voting",
	name = "Voting",
	version = "1.1.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Reusable yes or no votes with server side validation, and polls any player can start.",
	dependencies = {playerdata = ">=1.0.0", permissions = ">=1.0.0"},
	optional = {interface = ">=1.0.0", notifications = ">=1.0.0", preferences = ">=1.0.0", chat = ">=1.0.0", audit = ">=1.0.0"},
	files = {"sh_voting.lua"},
}
