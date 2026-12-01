local MODULE = DarkRP.Modules:Get("interaction")
local Interactions = DarkRP.Interactions

local Events = DarkRP.Events
local LocalPlayer = LocalPlayer
local IsValid = IsValid
local RealTime = RealTime
local FOCUS_INTERVAL = 0.1
local REFRESH_INTERVAL = 0.5
local EMPTY = {}

local traceInput = {}
local traceOutput = {}

Interactions.focus = Interactions.focus or {available = EMPTY, refreshAt = 0}

local function lookedAt(ply, range)
	local origin = ply:GetShootPos()

	traceInput.start = origin
	traceInput.endpos = origin + ply:GetAimVector() * range
	traceInput.filter = ply
	traceInput.output = traceOutput
	util.TraceLine(traceInput)

	local entity = traceOutput.Entity
	if not IsValid(entity) then return nil end

	return entity
end

function Interactions:GetFocus()
	local focus = self.focus

	if not IsValid(focus.target) then return nil, EMPTY end

	return focus.target, focus.available
end

function Interactions:SetFocus(target)
	local focus = self.focus
	local changed = target ~= focus.target

	focus.target = target
	focus.refreshAt = RealTime() + REFRESH_INTERVAL
	focus.available = target and self:GetAvailable(LocalPlayer(), target) or EMPTY
	Events:Emit("InteractionFocusRefreshed", target, focus.available)

	if changed then
		Events:Emit("InteractionFocusChanged", target, focus.available)
	end
end

function Interactions:InvalidateFocus()
	self.focus.refreshAt = 0
end

function Interactions:UpdateFocus()
	local ply = LocalPlayer()
	local focus = self.focus
	local target

	if IsValid(ply) and ply:Alive() then
		target = lookedAt(ply, self:MaxRange())
	end

	if target == focus.target and RealTime() < focus.refreshAt then return end
	if not target and not focus.target then return end

	self:SetFocus(target)
end

MODULE:Timer("update-focus", FOCUS_INTERVAL, 0, function()
	Interactions:UpdateFocus()
end)

MODULE:On("PermissionsChanged", "refresh-focus", function()
	Interactions:InvalidateFocus()
end)

MODULE:On("InteractionRegistered", "refresh-focus-on-register", function()
	Interactions:InvalidateFocus()
end)

MODULE:On("InteractionRemoved", "refresh-focus-on-remove", function()
	Interactions:InvalidateFocus()
end)
