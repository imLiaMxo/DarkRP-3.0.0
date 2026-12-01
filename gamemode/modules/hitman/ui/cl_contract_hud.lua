local MODULE = DarkRP.Modules:Get("hitman")
local Hitman = DarkRP.Hitman

local Currency = DarkRP.Currency
local Util = DarkRP.Util
local L = DarkRP.L
local RealTime = RealTime
local HUD_ELEMENT = "hitman-contract"
local HUD_ORDER = 25
local CARD_WIDTH = 240
local CARD_HEIGHT = 64
local ICON_SIZE = 18
local ICON_COLUMN = 44
local TITLE_OFFSET = 14
local NAME_OFFSET = 32
local DETAIL_OFFSET = 50
local BAR_HEIGHT = 2
local REFRESH_INTERVAL = 0.5

local hud = DarkRP.Services:Get("HUD")
local interface = DarkRP.Services:Get("UI")

local state = {title = "", name = "", reward = "", time = "", fraction = 0, refreshAt = 0}

local function refresh(ply, now)
	local target = Hitman:GetTarget(ply)
	local left = Hitman:TimeLeft(ply)
	local total = DarkRP.Config:Get("hitman.duration")

	state.title = string.upper(L("hitman.hud_title"))
	state.name = IsValid(target) and target:Nick() or ""
	state.reward = L("hitman.hud_reward", Currency:FormatMajor(Hitman:GetReward(ply)))
	state.time = Util.FormatDuration(math.ceil(left))
	state.fraction = total > 0 and math.Clamp(left / total, 0, 1) or 0
	state.refreshAt = now + REFRESH_INTERVAL
end

local function drawContract(ply, screenWidth)
	local now = RealTime()

	if now >= state.refreshAt then
		refresh(ply, now)
	end

	local colors = interface.colors
	local margin = interface:Metric("padding")
	local width, height = interface:Scale(CARD_WIDTH), interface:Scale(CARD_HEIGHT)
	local x, y = screenWidth - width - margin, margin + hud:ReservedTop()
	local textLeft = x + interface:Scale(ICON_COLUMN)
	local right = x + width - margin

	interface:Surface(x, y, width, height, colors.background)
	interface:Icon("crosshair", x + interface:Scale(ICON_COLUMN) / 2, y + height / 2, interface:Scale(ICON_SIZE), colors.danger, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	interface:Caption(state.title, textLeft, y + interface:Scale(TITLE_OFFSET), colors.danger, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	interface:Text(state.time, "Section", right, y + interface:Scale(TITLE_OFFSET), colors.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	interface:Text(state.name, "BodyBold", textLeft, y + interface:Scale(NAME_OFFSET), colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	interface:Text(state.reward, "Small", textLeft, y + interface:Scale(DETAIL_OFFSET), colors.money, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	interface:Bar(x, y + height - interface:Scale(BAR_HEIGHT), width, interface:Scale(BAR_HEIGHT), state.fraction, colors.danger)
end

if hud and interface then
	hud:Register(HUD_ELEMENT, {
		order = HUD_ORDER,
		shouldDraw = function(ply) return Hitman:HasContract(ply) end,
		draw = drawContract,
	})

	MODULE:OnUnload(function()
		hud:Remove(HUD_ELEMENT)
	end)
end
