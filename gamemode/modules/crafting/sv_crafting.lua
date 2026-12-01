local MODULE = DarkRP.Modules:Get("crafting")
local Crafting = DarkRP.Crafting

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Inventory = DarkRP.Inventory
local Items = DarkRP.Items
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local L = DarkRP.L
local WATCH_INTERVAL = 0.5
local DROP_HEIGHT = Vector(0, 0, 16)
local NO_STATION = 0

Crafting.jobs = Crafting.jobs or {}

local function timerName(ply)
	return "craft-" .. ply:SteamID64()
end

function Crafting:IsCrafting(ply)
	return self.jobs[ply] ~= nil
end

function Crafting:StationInRange(ply, entity)
	local range = Config:Get("crafting.stationRange")

	if not IsValid(entity) or ply:GetPos():DistToSqr(entity:GetPos()) > range * range then return false end

	return ply:IsLineOfSightClear(entity)
end

function Crafting:CheckStation(ply, recipe, station)
	if not recipe.station then return true end

	if self:StationOf(station) ~= recipe.station or not self:StationInRange(ply, station) then
		local definition = self.stations[recipe.station]

		return false, "crafting.need_station", L(definition and definition.name or recipe.station)
	end

	return true
end

function Crafting:CheckIngredients(ply, recipe)
	local inventory = Inventory:GetPlayerInventory(ply)

	for _, input in ipairs(recipe.inputs) do
		if Inventory:CountIn(inventory, input.item) < input.amount then
			return false, "crafting.missing_item", Items:GetName(input.item)
		end
	end

	for _, tool in ipairs(recipe.tools) do
		if Inventory:Count(ply, tool) < 1 then
			return false, "crafting.missing_tool", Items:GetName(tool)
		end
	end

	return true
end

local function removeFromModel(model, inventory, itemId, amount)
	local remaining = amount

	for slot = inventory.slots, 1, -1 do
		local item = inventory.items[slot]

		if item and item.def == itemId and remaining > 0 then
			local taken = math.min(item.amount, remaining)

			model:Remove(item, taken)
			remaining = remaining - taken
		end
	end

	return remaining == 0
end

function Crafting:CheckCapacity(ply, recipe)
	local inventory = Inventory:GetPlayerInventory(ply)
	local model = Inventory:Model(inventory)

	for _, input in ipairs(recipe.inputs) do
		if not removeFromModel(model, inventory, input.item, input.amount) then return false, "crafting.missing_item" end
	end

	for _, output in ipairs(recipe.outputs) do
		local definition = Items:Get(output.item)

		if not definition then return false, "inventory.unknown_item", output.item end

		local allowed, problem = Inventory:CheckRestrictions(ply, inventory, definition)
		if not allowed then return false, problem end
		if not model:Add(definition, output.amount, definition.defaultMeta) then return false, "crafting.no_room" end
	end

	return true
end

function Crafting:Check(ply, recipe, station)
	if not ply:Alive() then return false, "core.must_be_alive" end
	if not PlayerData:IsLoaded(ply) then return false, "core.not_ready" end
	if not self:IsAllowed(ply, recipe) then return false, "crafting.not_allowed" end
	if recipe.check and recipe.check(ply, recipe, station) == false then return false, "crafting.not_allowed" end

	local ok, problem, detail = self:CheckStation(ply, recipe, station)
	if not ok then return false, problem, detail end

	ok, problem, detail = self:CheckIngredients(ply, recipe)
	if not ok then return false, problem, detail end

	ok, problem, detail = self:CheckCapacity(ply, recipe)
	if not ok then return false, problem, detail end

	local allowed, reason = Events:Query("CanPlayerCraft", ply, recipe, station)
	if allowed == false then return false, reason or "crafting.not_allowed" end

	return true
end

function Crafting:SendProgress(ply, recipe, duration, active, completed)
	if not PlayerData:IsReady(ply) then return end

	Net:Send("crafting/progress", ply, recipe.id, duration, active, completed)
end

function Crafting:Craft(ply, recipeId, station)
	local recipe = self.recipes[recipeId]

	if not recipe then return false, "crafting.unknown_recipe" end
	if self.jobs[ply] then return false, "crafting.busy" end

	local ok, problem, detail = self:Check(ply, recipe, station)
	if not ok then return false, problem, detail end

	local duration = self:Duration(recipe)

	self.jobs[ply] = {
		recipe = recipe,
		station = recipe.station and station or nil,
		origin = ply:GetPos(),
		startedAt = CurTime(),
		duration = duration,
		timer = timerName(ply),
	}

	Events:Emit("PlayerStartedCrafting", ply, recipe, station)

	if duration <= 0 then return self:Finish(ply) end

	self:SendProgress(ply, recipe, duration, true, false)

	MODULE:Timer(self.jobs[ply].timer, duration, 1, function()
		if not IsValid(ply) then return end

		Crafting:Finish(ply)
	end)

	return true
end

function Crafting:Produce(ply, recipe)
	local produced = {}

	local inventory = Inventory:GetPlayerInventory(ply)

	for _, input in ipairs(recipe.inputs) do
		Inventory:Take(inventory, input.item, input.amount, {reason = "crafting"})
	end

	for _, output in ipairs(recipe.outputs) do
		local ok, _, items = Inventory:Give(ply, output.item, output.amount, {reason = "crafting"})

		if not ok then
			local definition = Items:Get(output.item)
			local item = Inventory:CreateItem(definition, math.min(output.amount, definition.stack), {owner = ply:SteamID64()})

			Inventory:SpawnWorldItem(item, ply:GetPos() + DROP_HEIGHT, ply)
			items = {item}
		end

		for _, item in ipairs(items) do
			produced[#produced + 1] = item
		end
	end

	return produced
end

function Crafting:Finish(ply)
	local job = self.jobs[ply]
	if not job then return false, "crafting.not_crafting" end

	local recipe = job.recipe

	self.jobs[ply] = nil
	MODULE:RemoveTimer(job.timer)

	local ok, problem, detail = self:Check(ply, recipe, job.station)

	if not ok then
		self:SendProgress(ply, recipe, 0, false, false)
		Commands:Reply(ply, "error", problem, detail)
		Events:Emit("PlayerCancelledCrafting", ply, recipe, problem)

		return false, problem, detail
	end

	local produced = self:Produce(ply, recipe)

	self:SendProgress(ply, recipe, 0, false, true)
	Commands:Reply(ply, "success", "crafting.finished", self:GetName(recipe))
	Events:Emit("PlayerCraftedItem", ply, recipe, produced)

	return true, nil, produced
end

function Crafting:Cancel(ply, phrase)
	local job = self.jobs[ply]
	if not job then return false, "crafting.not_crafting" end

	self.jobs[ply] = nil
	MODULE:RemoveTimer(job.timer)

	if IsValid(ply) then
		self:SendProgress(ply, job.recipe, 0, false, false)
		Commands:Reply(ply, "warning", phrase or "crafting.cancelled")
	end

	Events:Emit("PlayerCancelledCrafting", ply, job.recipe, phrase)

	return true
end

function Crafting:HasMoved(ply, job)
	if job.station then return not self:StationInRange(ply, job.station) end

	local tolerance = Config:Get("crafting.moveTolerance")

	return ply:GetPos():DistToSqr(job.origin) > tolerance * tolerance
end

function Crafting:Watch()
	for ply, job in pairs(self.jobs) do
		if not IsValid(ply) or not ply:Alive() then
			self:Cancel(ply)
		elseif self:HasMoved(ply, job) then
			self:Cancel(ply, "crafting.cancelled_moved")
		end
	end
end

function Crafting:Open(ply, station)
	local stationId = self:StationOf(station) or ""

	Net:Send("crafting/open", ply, stationId, stationId ~= "" and station:EntIndex() or NO_STATION)
end

MODULE:Receive("crafting/craft", function(ply, recipeId, stationIndex)
	local station = stationIndex ~= NO_STATION and Entity(stationIndex) or nil
	local ok, problem, detail = Crafting:Craft(ply, recipeId, station)

	if ok then
		local recipe = Crafting.recipes[recipeId]

		if Crafting:IsCrafting(ply) then
			Commands:Reply(ply, "info", "crafting.started", Crafting:GetName(recipe))
		end

		return
	end

	Commands:Reply(ply, "error", problem or "core.failed", detail)
end)

MODULE:Receive("crafting/cancel", function(ply)
	Crafting:Cancel(ply)
end)

MODULE:Timer("watch-jobs", WATCH_INTERVAL, 0, function()
	if next(Crafting.jobs) == nil then return end

	Crafting:Watch()
end)

MODULE:Hook("PlayerDeath", "cancel-on-death", function(victim)
	Crafting:Cancel(victim)
end)

MODULE:On("PlayerDataUnloading", "cancel-on-leave", function(ply)
	local job = Crafting.jobs[ply]
	if not job then return end

	Crafting.jobs[ply] = nil
	MODULE:RemoveTimer(job.timer)
end)

MODULE:On("Loaded", "register-workbench", function()
	local world = DarkRP.Services:Get("World")
	if not world then return end

	world:RegisterPlaceable("darkrp_workbench", {name = "crafting.workbench_label"})
end)

MODULE:Command("craft", {
	description = "Open the list of things you can craft by hand.",
	playerOnly = true,
	run = function(ply)
		Crafting:Open(ply, nil)
	end,
})
