local MODULE = DarkRP.Modules:Get("hud")
local HUD = DarkRP.HUD

local UI = DarkRP.UI
local Config = DarkRP.Config
local LocalPlayer = LocalPlayer
local IsValid = IsValid
local team = team
local HEAD_OFFSET = Vector(0, 0, 78)
local LINE_HEIGHT = 20
local DEFAULT_ORDER = 100
local OVERHEAD_PREFERENCE = "hud.overhead"

local traceInput = {mask = MASK_VISIBLE}
local traceOutput = {}
local range = 0

HUD.overheadLines = HUD.overheadLines or {}
HUD.overheadSorted = HUD.overheadSorted or {}

function HUD:RegisterOverhead(id, line)
	line.id = id
	line.order = line.order or DEFAULT_ORDER
	self.overheadLines[id] = line

	local sorted = {}

	for _, entry in pairs(self.overheadLines) do
		sorted[#sorted + 1] = entry
	end

	table.sort(sorted, function(left, right) return left.order < right.order end)
	self.overheadSorted = sorted
end

local function isVisible(viewer, target)
	traceInput.start = viewer:EyePos()
	traceInput.endpos = target:EyePos()
	traceInput.filter = viewer
	traceInput.output = traceOutput
	util.TraceLine(traceInput)

	return not traceOutput.Hit or traceOutput.Entity == target
end

local function drawLines(target, viewer)
	local screen = (target:GetPos() + HEAD_OFFSET):ToScreen()
	if not screen.visible then return end

	local lines = HUD.overheadSorted
	local lineHeight = UI:Scale(LINE_HEIGHT)
	local y = screen.y - #lines * lineHeight

	for i = 1, #lines do
		local text, color = lines[i].text(target, viewer)

		if text then
			UI:ShadowText(text, "BodyBold", screen.x, y, color or UI.colors.text, TEXT_ALIGN_CENTER)
			y = y + lineHeight
		end
	end
end

local function overheadEnabled()
	local preferences = DarkRP.Services:Get("Preferences")
	if not preferences then return true end

	return preferences:Get(OVERHEAD_PREFERENCE) ~= false
end

MODULE:Hook("HUDPaint", "draw-overhead", function()
	local viewer = LocalPlayer()
	if range <= 0 or not IsValid(viewer) or not overheadEnabled() then return end

	local origin = viewer:GetPos()
	local rangeSquared = range * range

	for _, target in player.Iterator() do
		local eligible = target ~= viewer and target:Alive() and not target:IsDormant() and not target:GetNoDraw()

		if eligible and origin:DistToSqr(target:GetPos()) <= rangeSquared and isVisible(viewer, target) then
			drawLines(target, viewer)
		end
	end
end)

Config:Bind("hud.overheadRange", "hud/overhead-range", function(value)
	range = value
end)

HUD:RegisterOverhead("name", {
	order = 10,
	text = function(target) return target:Nick() end,
})

HUD:RegisterOverhead("job", {
	order = 20,
	text = function(target) return team.GetName(target:Team()), team.GetColor(target:Team()) end,
})
