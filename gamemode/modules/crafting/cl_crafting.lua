local MODULE = DarkRP.Modules:Get("crafting")
local Crafting = DarkRP.Crafting

local Net = DarkRP.Net
local Events = DarkRP.Events
local Inventory = DarkRP.Inventory
local NO_STATION = 0

function Crafting:GetActive()
	return self.active
end

function Crafting:Progress()
	local active = self.active
	if not active or active.duration <= 0 then return 0 end

	return math.Clamp((CurTime() - active.startedAt) / active.duration, 0, 1)
end

function Crafting:HasIngredients(recipe)
	for _, input in ipairs(recipe.inputs) do
		if Inventory:CountOwn(input.item) < input.amount then return false end
	end

	for _, tool in ipairs(recipe.tools) do
		if Inventory:CountOwn(tool) < 1 then return false end
	end

	return true
end

function Crafting:RequestCraft(recipeId, station)
	return Net:SendToServer("crafting/craft", recipeId, IsValid(station) and station:EntIndex() or NO_STATION)
end

function Crafting:RequestCancel()
	return Net:SendToServer("crafting/cancel")
end

MODULE:Receive("crafting/open", function(stationId, stationIndex)
	local station = stationIndex ~= NO_STATION and Entity(stationIndex) or nil

	Events:Emit("CraftingMenuRequested", stationId ~= "" and stationId or nil, station)
end)

MODULE:Receive("crafting/progress", function(recipeId, duration, active, completed)
	if active then
		Crafting.active = {recipe = recipeId, duration = duration, startedAt = CurTime()}
	else
		Crafting.active = nil
	end

	Events:Emit("CraftingProgressChanged", Crafting.active, completed)
end)
