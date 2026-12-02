return {
	id = "lottery",
	name = "Lottery",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Lotteries the mayor starts: players buy a ticket and one of them wins the pot.",
	dependencies = {economy = ">=1.0.0", voting = ">=1.0.0", permissions = ">=1.0.0", playerdata = ">=1.0.0"},
	optional = {jobs = ">=1.0.0", notifications = ">=1.0.0", audit = ">=1.0.0"},
	files = {"sh_lottery.lua", "sh_phrases.lua"},
}
