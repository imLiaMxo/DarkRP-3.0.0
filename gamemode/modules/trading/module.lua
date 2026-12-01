return {
	id = "trading",
	name = "Trading",
	version = "1.0.0",
	api = ">=3.0.0",
	author = "DarkRP",
	description = "Secure item and money trades between two nearby players.",
	dependencies = {inventory = ">=1.0.0", economy = ">=1.0.0", playerdata = ">=1.0.0"},
	optional = {interface = ">=1.0.0", interaction = ">=1.0.0", notifications = ">=1.0.0", audit = ">=1.0.0"},
	files = {"sh_trading.lua", "sv_trading.lua", "sv_requests.lua", "cl_trading.lua"},
}
