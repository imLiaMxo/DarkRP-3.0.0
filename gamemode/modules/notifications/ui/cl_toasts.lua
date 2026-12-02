local MODULE = DarkRP.Modules:Get("notifications")
local Notify = DarkRP.Notify

local UI = DarkRP.UI
local L = DarkRP.L
local RealTime = RealTime
local math = math
local TOAST_WIDTH = 320
local TOAST_PADDING = 12
local TOAST_ALPHA = 240
local TOAST_SHADOW = 18
local ICON_SIZE = 18
local ICON_GAP = 12
local TITLE_HEIGHT = 20
local LINE_HEIGHT = 17
local MAX_LINES = 3
local TIMER_HEIGHT = 3
local TIMER_GAP = 9
local TOP_GAP = 8
local FADE_TIME = 0.25
local BUMP_TIME = 0.2
local SLIDE_DISTANCE = 40
local ELLIPSIS = "..."

local STYLES = {
	info = {color = "accent", icon = "info", title = "notifications.title_info"},
	success = {color = "success", icon = "success", title = "notifications.title_success"},
	warning = {color = "warning", icon = "warning", title = "notifications.title_warning"},
	error = {color = "danger", icon = "error", title = "notifications.title_error"},
	money = {color = "money", icon = "cash", title = "notifications.title_money"},
}

local panelFill = Color(0, 0, 0, 0)

local function fadeOf(toast, now)
	local fadeIn = math.Clamp((now - toast.shownAt) / FADE_TIME, 0, 1)
	local fadeOut = math.Clamp((toast.expiresAt - now) / FADE_TIME, 0, 1)

	return math.min(fadeIn, fadeOut)
end

local function moneyTitle(toast)
	local currency = DarkRP.Services:Get("Currency")
	if not currency then return nil end

	local sign = toast.amount >= 0 and "+" or "-"

	return sign .. currency:Format(math.abs(toast.amount))
end

local function titleOf(toast, style)
	if toast.titleAmount == toast.amount and toast.heading then return toast.heading end

	toast.titleAmount = toast.amount
	toast.heading = toast.title or (toast.type == "money" and toast.amount and moneyTitle(toast)) or L(style.title)

	return toast.heading
end

local function repeatOf(toast)
	if toast.repeatCount ~= toast.count then
		toast.repeatCount = toast.count
		toast.repeatLabel = L("notifications.repeat", toast.count)
	end

	return toast.repeatLabel
end

local function linesOf(toast, width)
	if toast.wrapped == toast.text then return toast.lines end

	local lines = UI:Wrap(toast.text, "Small", width)

	while #lines > MAX_LINES do
		lines[#lines] = nil
		lines[MAX_LINES] = lines[MAX_LINES] .. ELLIPSIS
	end

	toast.wrapped = toast.text
	toast.lines = lines

	return lines
end

local function heightOf(lines)
	local text = UI:Scale(TITLE_HEIGHT) + math.max(#lines, 1) * UI:Scale(LINE_HEIGHT)

	return UI:Scale(TOAST_PADDING) * 2 + text + UI:Scale(TIMER_GAP) + UI:Scale(TIMER_HEIGHT)
end

local function drawToast(toast, x, y, width, height, lines, now)
	local colors = UI.colors
	local style = STYLES[toast.type]
	local accent = colors[style.color]
	local fade = fadeOf(toast, now)
	local padding = UI:Scale(TOAST_PADDING)
	local iconSize = UI:Scale(ICON_SIZE)
	local left = x + (1 - fade) * UI:Scale(SLIDE_DISTANCE)
	local textX = left + padding + iconSize + UI:Scale(ICON_GAP)
	local timerY = y + height - padding - UI:Scale(TIMER_HEIGHT)
	local remaining = math.Clamp((toast.expiresAt - now) / toast.duration, 0, 1)
	local bumped = toast.bumpedAt and now - toast.bumpedAt < BUMP_TIME

	surface.SetAlphaMultiplier(fade)
	UI:Shadow(left, y, width, height, nil, UI:Scale(TOAST_SHADOW))
	UI:Card(left, y, width, height, UI:Tint(panelFill, bumped and colors.raised or colors.header, TOAST_ALPHA), bumped and colors.borderHover or colors.border)
	UI:Icon(style.icon, left + padding, y + padding + UI:Scale(TITLE_HEIGHT) / 2, iconSize, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI:Text(titleOf(toast, style), "BodyBold", textX, y + padding + UI:Scale(TITLE_HEIGHT) / 2, toast.type == "money" and accent or colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	for index, line in ipairs(lines) do
		UI:Text(line, "Small", textX, y + padding + UI:Scale(TITLE_HEIGHT) + (index - 1) * UI:Scale(LINE_HEIGHT), colors.muted)
	end

	if toast.count > 1 and toast.type ~= "money" then
		UI:Text(repeatOf(toast), "Section", left + width - padding, y + padding + UI:Scale(TITLE_HEIGHT) / 2, colors.faint, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	UI:Bar(textX, timerY, left + width - padding - textX, UI:Scale(TIMER_HEIGHT), remaining, accent, colors.raised)
	surface.SetAlphaMultiplier(1)
end

local function topOffset()
	local hud = DarkRP.Services:Get("HUD")
	local reserved = hud and hud.ReservedTop and hud:ReservedTop() or 0

	return reserved + UI:Metric("padding") + UI:Scale(TOP_GAP)
end

MODULE:Hook("HUDPaint", "draw-toasts", function()
	Notify:Advance()

	local active = Notify.active
	if #active == 0 then return end

	local screenWidth = UI:ScreenSize()
	local width = UI:Scale(TOAST_WIDTH)
	local padding = UI:Scale(TOAST_PADDING)
	local textWidth = width - padding * 2 - UI:Scale(ICON_SIZE) - UI:Scale(ICON_GAP)
	local x, y = screenWidth - width - UI:Metric("padding"), topOffset()
	local now = RealTime()

	for _, toast in ipairs(active) do
		local lines = linesOf(toast, textWidth)
		local height = heightOf(lines)

		drawToast(toast, x, y, width, height, lines, now)
		y = y + height + UI:Metric("gap")
	end
end)
