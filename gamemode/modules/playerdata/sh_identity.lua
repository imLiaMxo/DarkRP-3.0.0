local MODULE = DarkRP.Modules:Get("playerdata")

local Vars = DarkRP.Vars
local Net = DarkRP.Net
local NAME_LENGTH = 48
local PLAYER = FindMetaTable("Player")

MODULE:Var("name", {codec = Net.String(NAME_LENGTH)})

MODULE:Config("players.customNames", {
	type = "boolean",
	default = true,
	replicated = true,
	category = "players",
	description = "Allow players to choose a roleplay name.",
})

MODULE:Config("players.uniqueNames", {
	type = "boolean",
	default = true,
	category = "players",
	description = "Reject roleplay names already used by another player.",
})

MODULE:Config("players.nameMinLength", {
	type = "integer",
	default = 3,
	min = 1,
	max = NAME_LENGTH,
	category = "players",
	description = "Shortest roleplay name allowed.",
})

MODULE:Config("players.nameMaxLength", {
	type = "integer",
	default = 32,
	min = 1,
	max = NAME_LENGTH,
	category = "players",
	description = "Longest roleplay name allowed.",
})

MODULE:Config("players.nameCooldown", {
	type = "duration",
	default = 300,
	min = 0,
	category = "players",
	description = "Seconds a player must wait between name changes.",
})

MODULE:Config("players.loadTimeout", {
	type = "duration",
	default = 30,
	min = 5,
	category = "players",
	description = "Seconds before a player whose data has not loaded is kicked.",
})

MODULE:Config("players.saveInterval", {
	type = "duration",
	default = 300,
	min = 30,
	category = "players",
	description = "Seconds between periodic profile saves.",
})

PLAYER.SteamName = PLAYER.SteamName or PLAYER.Nick

function PLAYER:Nick()
	return Vars:Get(self, "name") or self:SteamName()
end

PLAYER.Name = PLAYER.Nick
PLAYER.GetName = PLAYER.Nick
