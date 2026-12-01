local Admin = DarkRP.Admin

local INSPECT_ORDER = 900
local INVESTIGATE_ORDER = 910

local function register(interactions)
	interactions:Register("admin.inspect", {
		label = "admin.interaction_inspect",
		target = "entity",
		order = INSPECT_ORDER,
		permission = "admin.inspect.entity",
		action = function(ply, target)
			Admin:SendEntityInfo(ply, target)
		end,
	})

	interactions:Register("admin.investigate", {
		label = "admin.interaction_investigate",
		target = "player",
		order = INVESTIGATE_ORDER,
		permission = "admin.investigate",
		clientAction = function(target)
			Admin:OpenInvestigation(target:SteamID64())
		end,
	})
end

local interactions = DarkRP.Services:Get("Interactions")

if interactions then
	register(interactions)
end
