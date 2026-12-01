local MODULE = DarkRP.Modules:Get("admin")

local Events = DarkRP.Events
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util

MODULE:Command("setplaytime", {
	description = "Set how long a player has played.",
	permission = "admin.playtime",
	audit = true,
	args = {{name = "target", type = "player"}, {name = "duration", type = "duration"}},
	run = function(actor, args)
		if not PlayerData:SetPlaytime(args.target, args.duration) then
			Commands:Reply(actor, "error", "core.not_ready")

			return
		end

		Events:Emit("Audit", "admin", "playtime_set", {actor = actor, target = args.target, data = {seconds = args.duration}})
		Commands:Reply(actor, "success", "admin.playtime_set", args.target:Nick(), Util.FormatDuration(args.duration))
	end,
})
