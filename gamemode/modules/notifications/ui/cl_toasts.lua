local MODULE = DarkRP.Modules:Get("notifications")
local Notify = DarkRP.Notify

local UI = DarkRP.UI
local L = DarkRP.L
local RealTime = RealTime
local math = math
local TOAST_WIDTH = 400
local TOAST_HEIGHT = 70
local LINE_HEIGHT = 19
local MAX_LINES = 3
local ICON_SIZE = 34
local TITLE_OFFSET = 13
local TEXT_OFFSET = 37
local TIMER_HEIGHT = 3
local TOP_GAP = 14
local FADE_TIME = 0.25
local BUMP_TIME = 0.2
local ELLIPSIS = "..."

local STYLES = {
	info = {color = "accent", icon = "info", title = "notifications.title_info"},
	success = {color = "success", icon = "success", title = "notifications.title_success"},
	warning = {color = "warning", icon = "warning", title = "notifications.title_warning"},
	error = {color = "danger", icon = "error", title = "notifications.title_error"},
	money = {color = "money", icon = "cash", title = "notifications.title_money"},
}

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
	return UI:Scale(TOAST_HEIGHT) + math.max(#lines - 1, 0) * UI:Scale(LINE_HEIGHT)
end

local function drawToast(toast, x, y, width, height, lines, now)
	local colors = UI.colors
	local style = STYLES[toast.type]
	local accent = colors[style.color]
	local fade = fadeOf(toast, now)
	local padding = UI:Metric("padding")
	local iconSize = UI:Scale(ICON_SIZE)
	local left = x + (1 - fade) * width
	local textX = left + padding * 2 + iconSize
	local remaining = math.Clamp((toast.expiresAt - now) / toast.duration, 0, 1)
	local bumped = toast.bumpedAt and now - toast.bumpedAt < BUMP_TIME

	surface.SetAlphaMultiplier(fade)
	UI:Surface(left, y, width, height, bumped and colors.raised or colors.background)
	UI:Icon(style.icon, left + padding, y + height / 2, iconSize, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI:Text(titleOf(toast, style), "BodyBold", textX, y + UI:Scale(TITLE_OFFSET), toast.type == "money" and accent or colors.text)

	for index, line in ipairs(lines) do
		UI:Text(line, "Small", textX, y + UI:Scale(TEXT_OFFSET) + (index - 1) * UI:Scale(LINE_HEIGHT), colors.muted)
	end

	if toast.count > 1 and toast.type ~= "money" then
		UI:Text(repeatOf(toast), "BodyBold", left + width - padding, y + UI:Scale(TITLE_OFFSET), colors.muted, TEXT_ALIGN_RIGHT)
	end

	UI:Rect(left, y + height - UI:Scale(TIMER_HEIGHT), width * remaining, UI:Scale(TIMER_HEIGHT), accent)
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
	local padding = UI:Metric("padding")
	local textWidth = width - padding * 4 - UI:Scale(ICON_SIZE)
	local x, y = screenWidth - width - padding, topOffset()
	local now = RealTime()

	for _, toast in ipairs(active) do
		local lines = linesOf(toast, textWidth)
		local height = heightOf(lines)

		drawToast(toast, x, y, width, height, lines, now)
		y = y + height + UI:Metric("gap")
	end
end)
