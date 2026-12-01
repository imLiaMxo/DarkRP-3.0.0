local COLLECT_ORDER = 10

local function register(interactions)
	interactions:Register("example.collect", {
		label = "example.collect",
		classes = {"example_crate"},
		order = COLLECT_ORDER,
		action = function(ply, target) DarkRP.Example:Request(ply, target) end,
	})
end

local interactions = DarkRP.Services:Get("Interactions")

if interactions then
	register(interactions)
end
