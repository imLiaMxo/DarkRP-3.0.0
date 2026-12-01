local MODULE = DarkRP.Modules:Get("playerdata")
local PlayerData = DarkRP.PlayerData

local Database = DarkRP.Database
local Events = DarkRP.Events
local Vars = DarkRP.Vars
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Util = DarkRP.Util
local NAME_PATTERN = "^[%w '%.%-]+$"
local REPEATED_SPACE = "  "
local SPACE = " "
local CHANGED_AT_KEY = "name_changed_at"
local RESET_WORDS = {reset = true, clear = true, none = true}

local function isTakenOnline(ply, name)
	local wanted = string.lower(name)

	for _, other in player.Iterator() do
		local clash = string.lower(other:Nick()) == wanted or string.lower(other:SteamName()) == wanted

		if other ~= ply and clash then return true end
	end

	return false
end

function PlayerData:ValidateName(ply, name)
	if not Config:Get("players.customNames") then return false, "players.names_disabled" end

	local minimum, maximum = Config:Get("players.nameMinLength"), Config:Get("players.nameMaxLength")

	if #name < minimum or #name > maximum then return false, "players.name_length", minimum, maximum end
	if not string.match(name, NAME_PATTERN) or string.find(name, REPEATED_SPACE, 1, true) then return false, "players.name_characters" end
	if string.sub(name, 1, 1) == SPACE or string.sub(name, -1) == SPACE then return false, "players.name_characters" end
	if isTakenOnline(ply, name) then return false, "players.name_taken" end

	local allowed, reason = Events:Query("CanPlayerChangeName", ply, name)
	if allowed == false then return false, reason or "core.failed" end

	return true
end

function PlayerData:ApplyName(ply, name)
	local session = self.sessions[ply]
	if not session or not session.loaded then return false end

	local previous = ply:Nick()

	session.profile.rp_name = name
	Vars:Set(ply, "name", name)
	self:SaveProfile(session)
	Events:Emit("PlayerNameChanged", ply, previous, ply:Nick())

	return true
end

function PlayerData:SetName(ply, name, callback)
	callback = callback or function() end

	local ok, problem, first, second = self:ValidateName(ply, name)

	if not ok then
		callback(false, problem, first, second)

		return
	end

	if not Config:Get("players.uniqueNames") then
		callback(self:ApplyName(ply, name))

		return
	end

	local steamId = ply:SteamID64()

	Database:First("darkrp_players", {where = {"(rp_name = ? OR name = ?) AND steamid <> ?", name, name, steamId}}, function(row)
		if not IsValid(ply) then return end

		if row then
			callback(false, "players.name_taken")

			return
		end

		callback(self:ApplyName(ply, name))
	end, function() callback(false, "core.failed") end)
end

MODULE:Command("name", {
	aliases = {"rpname", "nick"},
	description = "Change your roleplay name.",
	playerOnly = true,
	args = {{name = "name", type = "text"}},
	run = function(ply, args)
		if RESET_WORDS[string.lower(args.name)] then
			PlayerData:ApplyName(ply, nil)
			Commands:Reply(ply, "success", "players.name_reset")

			return
		end

		local changedAt = PlayerData:Get(ply, CHANGED_AT_KEY, 0)
		local remaining = changedAt + Config:Get("players.nameCooldown") - os.time()

		if remaining > 0 then
			Commands:Reply(ply, "error", "players.name_cooldown", Util.FormatDuration(remaining))

			return
		end

		PlayerData:SetName(ply, args.name, function(ok, problem, first, second)
			if not ok then
				Commands:Reply(ply, "error", problem or "core.failed", first, second)

				return
			end

			PlayerData:Set(ply, CHANGED_AT_KEY, os.time())
			Commands:Reply(ply, "success", "players.name_changed", args.name)
		end)
	end,
})
