local Hitman = DarkRP.Hitman

local REQUEST_ORDER = 60

local function canHire(ply, target)
	return ply ~= target and Hitman:IsHitman(target) and not Hitman:IsHitman(ply)
end

local function register(interactions)
	interactions:Register("hitman.request", {
		label = "hitman.interact_request",
		target = "player",
		order = REQUEST_ORDER,
		filter = canHire,
		clientAction = function(target) Hitman:OpenRequest(target) end,
	})
end

local interactions = DarkRP.Services:Get("Interactions")

if interactions then
	register(interactions)
end
