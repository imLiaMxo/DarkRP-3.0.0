local MODULE = DarkRP.Modules:Get("playerdata")
local PlayerData = DarkRP.PlayerData

local Util = DarkRP.Util
local PROFILE_ORDER = 40

MODULE:On("Loaded", "add-playtime-profile-field", function()
	local interactions = DarkRP.Services:Get("Interactions")
	if not interactions then return end

	interactions:RegisterProfileField("playtime", {
		label = "players.playtime_label",
		order = PROFILE_ORDER,
		value = function(target) return Util.FormatDuration(PlayerData:GetPlaytime(target)) end,
	})
end)
