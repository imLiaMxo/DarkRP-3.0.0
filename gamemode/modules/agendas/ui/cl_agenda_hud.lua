local MODULE = DarkRP.Modules:Get("agendas")
local Agendas = DarkRP.Agendas

local Vars = DarkRP.Vars
local Lang = DarkRP.Lang
local L = DarkRP.L
local HUD_ELEMENT = "agenda"
local HUD_ORDER = 15
local CARD_WIDTH = 300
local CARD_PADDING = 14
local TITLE_HEIGHT = 30
local LINE_HEIGHT = 20
local ICON_SIZE = 12
local ICON_GAP = 8
local NEWLINE = "\n"

local hud = DarkRP.Services:Get("HUD")
local interface = DarkRP.Services:Get("UI")

local shown = {agenda = false, text = false, title = "", lines = {}, muted = false}

local function titleOf(agenda)
	return string.upper(Lang:Has(agenda.title) and L(agenda.title) or agenda.title)
end

local function wrap(text, width)
	local lines = {}

	for _, paragraph in ipairs(string.Explode(NEWLINE, text, false)) do
		for _, line in ipairs(interface:Wrap(paragraph, "Small", width)) do
			lines[#lines + 1] = line
		end
	end

	return lines
end

local function refresh(ply, agenda, text)
	local hint = Agendas:IsManager(ply, agenda) and "agendas.hint" or "agendas.empty"

	shown.agenda = agenda
	shown.text = text
	shown.title = titleOf(agenda)
	shown.muted = text == ""
	shown.lines = wrap(text ~= "" and text or L(hint), interface:Scale(CARD_WIDTH) - interface:Scale(CARD_PADDING) * 2)
end

local function drawAgenda(ply)
	local agenda = Agendas:Of(ply)
	local text = Vars:Get(ply, "agenda") or ""

	if shown.agenda ~= agenda or shown.text ~= text then
		refresh(ply, agenda, text)
	end

	local colors = interface.colors
	local margin, padding = interface:Metric("padding"), interface:Scale(CARD_PADDING)
	local width, lineHeight = interface:Scale(CARD_WIDTH), interface:Scale(LINE_HEIGHT)
	local titleHeight, iconSize = interface:Scale(TITLE_HEIGHT), interface:Scale(ICON_SIZE)
	local height = titleHeight + #shown.lines * lineHeight + padding
	local x, y = margin, margin

	interface:Surface(x, y, width, height, colors.background)
	interface:Icon("clipboard_check", x + padding, y + titleHeight / 2, iconSize, colors.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	interface:Caption(shown.title, x + padding + iconSize + interface:Scale(ICON_GAP), y + titleHeight / 2, colors.accentBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	interface:Hairline(x, y + titleHeight, width)

	for index, line in ipairs(shown.lines) do
		interface:Text(line, "Small", x + padding, y + titleHeight + padding / 2 + (index - 1) * lineHeight, shown.muted and colors.faint or colors.text)
	end
end

if hud and interface then
	hud:Register(HUD_ELEMENT, {
		order = HUD_ORDER,
		shouldDraw = function(ply) return ply:Alive() and Agendas:Of(ply) ~= nil end,
		draw = drawAgenda,
	})

	MODULE:OnUnload(function()
		hud:Remove(HUD_ELEMENT)
	end)
end
