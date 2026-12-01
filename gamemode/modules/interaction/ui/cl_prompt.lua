local MODULE = DarkRP.Modules:Get("interaction")
local Interactions = DarkRP.Interactions

local UI = DarkRP.UI
local L = DarkRP.L
local LocalPlayer = LocalPlayer
local MAX_LINES = 4
local CROSSHAIR_OFFSET = 28
local HEADLINE_HEIGHT = 24
local LINE_HEIGHT = 20
local PROMPT_ORDER = 60
local PROMPT_PREFERENCE = "interaction.prompt"
local HUD_ELEMENT = "interaction-prompt"
local UNKNOWN_KEY = "?"

local display = {visible = false, headline = "", lines = {}, width = 0}

local function keyLabel()
	local name = input.GetKeyName(Interactions:GetKey())

	return name and string.upper(name) or UNKNOWN_KEY
end

local function describe(available)
	local lines = {}

	if #available == 1 then return Interactions:LabelOf(available[1]), lines end

	for i = 1, math.min(#available, MAX_LINES) do
		lines[i] = Interactions:LabelOf(available[i])
	end

	if #available > MAX_LINES then
		lines[#lines + 1] = L("interaction.prompt_more", #available - MAX_LINES)
	end

	return L("interaction.menu_title"), lines
end

local function rebuild(target, available)
	display.visible = target ~= nil and #available > 0

	if not display.visible then return end

	local title, lines = describe(available)
	local headline = L("interaction.prompt_hint", keyLabel(), title)
	local width = UI:TextSize(headline, "BodyBold")

	for i = 1, #lines do
		width = math.max(width, (UI:TextSize(lines[i], "Small")))
	end

	display.headline = headline
	display.lines = lines
	display.width = width
end

local function shouldDraw()
	if not display.visible or Interactions:IsMenuOpen() then return false end

	return Interactions:Preference(PROMPT_PREFERENCE, true)
end

local function draw(_, screenWidth, screenHeight)
	local colors = UI.colors
	local padding = UI:Metric("gap")
	local headlineHeight, lineHeight = UI:Scale(HEADLINE_HEIGHT), UI:Scale(LINE_HEIGHT)
	local lines = display.lines
	local x = screenWidth / 2 + UI:Scale(CROSSHAIR_OFFSET)
	local y = screenHeight / 2 + UI:Scale(CROSSHAIR_OFFSET)
	local height = padding * 2 + headlineHeight + #lines * lineHeight
	local textY = y + padding + headlineHeight

	UI:Card(x, y, display.width + padding * 2, height, colors.background, colors.border)
	UI:Text(display.headline, "BodyBold", x + padding, y + padding, colors.text)

	for i = 1, #lines do
		UI:Text(lines[i], "Small", x + padding, textY + (i - 1) * lineHeight, colors.muted)
	end
end

local hud = DarkRP.Services:Get("HUD")

if hud then
	hud:Register(HUD_ELEMENT, {order = PROMPT_ORDER, shouldDraw = shouldDraw, draw = draw})

	MODULE:OnUnload(function()
		hud:Remove(HUD_ELEMENT)
	end)
else
	MODULE:Hook("HUDPaint", "draw-prompt", function()
		if not shouldDraw() then return end

		local width, height = UI:ScreenSize()

		draw(LocalPlayer(), width, height)
	end)
end

MODULE:On("InteractionFocusRefreshed", "cache-prompt", rebuild)
