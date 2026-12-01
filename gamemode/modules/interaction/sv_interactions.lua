local MODULE = DarkRP.Modules:Get("interaction")
local Interactions = DarkRP.Interactions

local Config = DarkRP.Config
local Events = DarkRP.Events
local Commands = DarkRP.Commands
local Util = DarkRP.Util
local IsValid = IsValid
local CurTime = CurTime
local MAX_INPUT = Interactions.MAX_INPUT

local traceInput = {mask = MASK_SOLID}
local traceOutput = {}

local PARSERS = {}

Interactions.cooldowns = Interactions.cooldowns or setmetatable({}, {__mode = "k"})

local function parsePositive(input)
	local value = tonumber(input)
	if not value or not Util.IsFinite(value) or value <= 0 then return nil end

	return value
end

function PARSERS.money(input)
	local currency = DarkRP.Services:Get("Currency")
	if not currency then return parsePositive(input) end

	local minor = currency:Parse(input)
	if not minor or not currency:IsValidAmount(minor) then return nil end

	return currency:ToMajor(minor)
end

function PARSERS.number(input, prompt)
	local value = tonumber(input)

	if not value or not Util.IsFinite(value) then return nil end
	if prompt.min and value < prompt.min then return nil end
	if prompt.max and value > prompt.max then return nil end

	return value
end

function PARSERS.text(input)
	if not isstring(input) then return nil end

	local text = string.Trim(string.sub(string.Trim(input), 1, MAX_INPUT))
	if text == "" then return nil end

	return text
end

function Interactions:ParseInput(prompt, input)
	if input == nil then return nil end

	return PARSERS[prompt.type](input, prompt)
end

function Interactions:HasLineOfSight(ply, target)
	if not Config:Get("interaction.requireSight") then return true end

	local origin = ply:GetShootPos()

	traceInput.start = origin
	traceInput.endpos = target:NearestPoint(origin)
	traceInput.filter = ply
	traceInput.output = traceOutput
	util.TraceLine(traceInput)

	return not traceOutput.Hit or traceOutput.Entity == target
end

function Interactions:CooldownRemaining(ply, definition)
	local readyAt = self.cooldowns[ply] and self.cooldowns[ply][definition.id]
	if not readyAt then return 0 end

	return readyAt - CurTime()
end

function Interactions:StartCooldown(ply, definition)
	local cooldown = definition.cooldown
	if not cooldown or cooldown <= 0 then return end

	local times = self.cooldowns[ply] or {}

	times[definition.id] = CurTime() + cooldown
	self.cooldowns[ply] = times
end

function Interactions:Check(ply, definition, target)
	if not IsValid(ply) or not ply:Alive() then return "core.must_be_alive" end
	if not IsValid(target) or target == ply then return "core.invalid_target" end
	if target:IsPlayer() and (not target:Alive() or target:GetObserverMode() ~= OBS_MODE_NONE) then return "core.invalid_target" end
	if not self:IsEnabled(definition) or not self:MatchesTarget(definition, target) then return "interaction.unavailable" end

	local reach = self:RangeOf(definition) + Config:Get("interaction.rangeTolerance")

	if not self:IsWithinRange(ply, target, reach) then return "core.too_far" end
	if not self:HasLineOfSight(ply, target) then return "interaction.blocked" end
	if not self:IsAllowed(ply, definition) then return "core.no_permission" end
	if definition.filter and not definition.filter(ply, target) then return "interaction.unavailable" end
end

function Interactions:Authorize(ply, definition, target)
	local remaining = self:CooldownRemaining(ply, definition)

	if remaining > 0 then
		return false, "core.cooldown", Util.FormatDuration(math.ceil(remaining))
	end

	if definition.canUse then
		local usable, reason = definition.canUse(ply, target)
		if not usable then return false, reason or "interaction.unavailable" end
	end

	local allowed, reason = Events:Query("CanPlayerInteract", ply, definition, target)
	if allowed == false then return false, reason or "interaction.unavailable" end

	return true
end

function Interactions:Run(ply, id, target, input)
	local definition = self.registry[id]

	if not definition then return false, "interaction.unknown" end
	if not definition.action then return false, "interaction.unavailable" end

	local problem = self:Check(ply, definition, target)
	if problem then return false, problem end

	local authorized, reason, detail = self:Authorize(ply, definition, target)
	if not authorized then return false, reason, detail end

	local value

	if definition.prompt then
		value = self:ParseInput(definition.prompt, input)
		if value == nil then return false, "interaction.invalid_input" end
	end

	self:StartCooldown(ply, definition)
	definition.action(ply, target, value)
	Events:Emit("PlayerInteracted", ply, definition, target, value)

	return true
end

MODULE:Receive("interaction/run", function(ply, id, index, input)
	local ok, problem, detail = Interactions:Run(ply, id, Entity(index), input)
	if ok then return end

	Commands:Reply(ply, "error", problem, detail)
end)

MODULE:Hook("PlayerDisconnected", "forget-cooldowns", function(ply)
	Interactions.cooldowns[ply] = nil
end)
