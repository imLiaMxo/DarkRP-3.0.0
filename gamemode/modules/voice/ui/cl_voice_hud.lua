local MODULE = DarkRP.Modules:Get("voice")
local Voice = DarkRP.Voice

local Config = DarkRP.Config
local Lang = DarkRP.Lang
local L = DarkRP.L
local HUD_ELEMENT = "voice"
local HUD_ORDER = 60
local LINE_HEIGHT = 22

local hud = DarkRP.Services:Get("HUD")
local interface = DarkRP.Services:Get("UI")

local labels = {}

local function labelFor(index)
	local language = Lang.active
	local cached = labels[language]

	if not cached then
		cached = {}
		labels[language] = cached
	end

	if not cached[index] then
		cached[index] = L("voice.hud_mode", L(Voice.MODES[index].name))
	end

	return cached[index]
end

local function drawVoice(ply)
	local colors = interface.colors
	local label = labelFor(Voice:GetModeIndex(ply))
	local x, y, width, height = hud:VitalsBounds()
	local left = x + width + interface:Metric("padding")
	local bottom = y + height

	interface:ShadowText(label, "Small", left, bottom, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	if not Voice:IsOnRadio(ply) then return end

	interface:ShadowText(L("voice.hud_radio"), "BodyBold", left, bottom - interface:Scale(LINE_HEIGHT), colors.accentBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

if hud and interface then
	hud:Register(HUD_ELEMENT, {
		order = HUD_ORDER,
		shouldDraw = function(ply) return Config:Get("voice.enabled") and ply:Alive() end,
		draw = drawVoice,
	})

	MODULE:OnUnload(function()
		hud:Remove(HUD_ELEMENT)
	end)
end
