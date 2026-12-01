local MODULE = DarkRP.Modules:Get("notifications")
local Notify = DarkRP.Notify

local UI = DarkRP.UI
local L = DarkRP.L
local RealTime = RealTime
local TOAST_WIDTH = 360
local TOAST_HEIGHT = 46
local ACCENT_WIDTH = 4
local TOP_OFFSET = 90
local FADE_TIME = 0.25
local BUMP_TIME = 0.2
local BUMP_ALPHA = 60
local OPAQUE = 255

local TYPE_COLORS = {
	info = "accent",
	success = "success",
	warning = "warning",
	error = "danger",
	money = "money",
}

local function fadeOf(toast, now)
	local fadeIn = math.Clamp((now - toast.shownAt) / FADE_TIME, 0, 1)
	local fadeOut = math.Clamp((toast.expiresAt - now) / FADE_TIME, 0, 1)

	return math.min(fadeIn, fadeOut)
end

local function labelOf(toast)
	if toast.type ~= "money" or not toast.amount then return toast.text end

	local currency = DarkRP.Services:Get("Currency")
	if not currency then return toast.text end

	local sign = toast.amount >= 0 and "+" or "-"

	return sign .. currency:Format(math.abs(toast.amount)) .. "  " .. toast.text
end

local function drawToast(toast, x, y, width, height, now)
	local colors = UI.colors
	local fade = fadeOf(toast, now)
	local padding = UI:Metric("padding")
	local slide = (1 - fade) * width

	surface.SetAlphaMultiplier(fade)
	UI:Box(x + slide, y, width, height, colors.surface)
	UI:Box(x + slide, y, UI:Scale(ACCENT_WIDTH), height, colors[TYPE_COLORS[toast.type]], 0)

	if toast.bumpedAt and now - toast.bumpedAt < BUMP_TIME then
		surface.SetDrawColor(OPAQUE, OPAQUE, OPAQUE, BUMP_ALPHA)
		surface.DrawRect(x + slide, y, width, height)
	end

	UI:Text(labelOf(toast), "Body", x + slide + padding, y + height / 2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if toast.count > 1 and toast.type ~= "money" then
		local badge = L("notifications.repeat", toast.count)

		UI:Text(badge, "BodyBold", x + slide + width - padding, y + height / 2, colors.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	surface.SetAlphaMultiplier(1)
end

MODULE:Hook("HUDPaint", "draw-toasts", function()
	Notify:Advance()

	local active = Notify.active
	if #active == 0 then return end

	local screenWidth = UI:ScreenSize()
	local width, height = UI:Scale(TOAST_WIDTH), UI:Scale(TOAST_HEIGHT)
	local gap = UI:Metric("gap")
	local x = screenWidth - width - UI:Metric("padding")
	local now = RealTime()

	for index, toast in ipairs(active) do
		drawToast(toast, x, UI:Scale(TOP_OFFSET) + (index - 1) * (height + gap), width, height, now)
	end
end)
