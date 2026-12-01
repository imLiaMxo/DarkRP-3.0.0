local MODULE = DarkRP.Modules:Get("playerdata")
local PlayerData = DarkRP.PlayerData

local Vars = DarkRP.Vars
local Util = DarkRP.Util
local Events = DarkRP.Events
local Commands = DarkRP.Commands
local MAX_PLAYTIME = 2 ^ 32 - 1

function PlayerData:PublishPlaytime(ply)
	local session = self.sessions[ply]
	if not session then return end

	Vars:Set(ply, "playtime", math.Clamp(math.floor(session.basePlaytime), 0, MAX_PLAYTIME))
	Vars:Set(ply, "sessionStart", CurTime() - (os.time() - session.joinedAt))
end

function PlayerData:SetPlaytime(ply, seconds)
	local session = self.sessions[ply]
	if not session or not session.loaded then return false end

	session.basePlaytime = math.Clamp(math.floor(seconds), 0, MAX_PLAYTIME) - (os.time() - session.joinedAt)
	self:SaveProfile(session)
	self:PublishPlaytime(ply)
	Events:Emit("PlayerPlaytimeChanged", ply, self:GetPlaytime(ply))

	return true
end

MODULE:On("PlayerDataLoaded", "publish-playtime", function(ply)
	PlayerData:PublishPlaytime(ply)
end)

MODULE:Command("playtime", {
	description = "Show how long you or another player has played.",
	args = {{name = "target", type = "player", optional = true}},
	run = function(ply, args)
		local target = args.target or ply

		if not IsValid(target) then
			Commands:Reply(ply, "error", "core.invalid_target")

			return
		end

		Commands:Reply(ply, "info", "players.playtime", target:Nick(), Util.FormatDuration(PlayerData:GetPlaytime(target)))
	end,
})
