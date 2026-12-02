local MODULE = DarkRP.Modules:Get("rules")

local Vars = DarkRP.Vars
local L = DarkRP.L
local HUD_ORDER = 40
local PROTECTED_ANCHOR = 0.14
local RESPAWN_ANCHOR = 0.62
local PILL_HEIGHT = 30
local PILL_PADDING = 14
local ICON_SIZE = 14
local ICON_GAP = 8

local hud = DarkRP.Services:Get("HUD")
local interface = DarkRP.Services:Get("UI")

local cache = {}

local function remaining(ply, name)
	return math.ceil((Vars:Get(ply, name) or 0) - CurTime())
end

local function label(id, phrase, seconds)
	local entry = cache[id]

	if not entry or entry.seconds ~= seconds then
		entry = {seconds = seconds, text = L(phrase, seconds)}
		entry.width = interface:TextSize(entry.text, "Section")
		cache[id] = entry
	end

	return entry.text, entry.width
end

local function drawPill(icon, text, textWidth, centerX, y, tint)
	local colors = interface.colors
	local padding, iconSize = interface:Scale(PILL_PADDING), interface:Scale(ICON_SIZE)
	local width = padding * 2 + iconSize + interface:Scale(ICON_GAP) + textWidth
	local height = interface:Scale(PILL_HEIGHT)
	local x = centerX - width / 2

	interface:Card(x, y, width, height, colors.background, colors.border, height / 2)
	interface:Icon(icon, x + padding, y + height / 2, iconSize, tint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	interface:Text(text, "Section", x + padding + iconSize + interface:Scale(ICON_GAP), y + height / 2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawProtected(ply, width, height)
	local text, textWidth = label("protected", "rules.hud_protected", remaining(ply, "protectedUntil"))

	drawPill("shield_check", text, textWidth, width / 2, height * PROTECTED_ANCHOR, interface.colors.accent)
end

local function drawRespawn(ply, width, height)
	local seconds = remaining(ply, "respawnAt")
	local waiting = seconds > 0
	local text, textWidth = label("respawn", waiting and "rules.hud_respawn_wait" or "rules.hud_respawn_ready", math.max(seconds, 0))

	drawPill(waiting and "hourglass" or "cursor", text, textWidth, width / 2, height * RESPAWN_ANCHOR, waiting and interface.colors.warning or interface.colors.accent)
end

if hud and interface then
	hud:Register("rules-protected", {
		order = HUD_ORDER,
		shouldDraw = function(ply) return ply:Alive() and remaining(ply, "protectedUntil") > 0 end,
		draw = drawProtected,
	})

	hud:Register("rules-respawn", {
		order = HUD_ORDER,
		shouldDraw = function(ply) return not ply:Alive() and (Vars:Get(ply, "respawnAt") or 0) > 0 end,
		draw = drawRespawn,
	})

	MODULE:OnUnload(function()
		hud:Remove("rules-protected")
		hud:Remove("rules-respawn")
	end)
end
