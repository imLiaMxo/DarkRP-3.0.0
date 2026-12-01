local HUD = DarkRP.HUD

local UI = DarkRP.UI
local RealTime = RealTime
local STATUS_HEIGHT = 52
local STATUS_INSET = 22
local SEGMENT_GAP = 30
local ICON_SIZE = 22
local ICON_GAP = 10
local REFRESH_INTERVAL = 1
local STATUS_ORDER = 20
local STATUS_PREFERENCE = "hud.status"
local COUNT_FORMAT = "%d / %d"
local TIME_FORMAT = "%H:%M"
local DATE_FORMAT = "%s, %d %s"
local WEEKDAY_FORMAT = "%a"
local DAY_FORMAT = "%d"
local MONTH_FORMAT = "%b"

local segments = {
	{icon = "users", text = ""},
	{icon = "clock", text = ""},
	{icon = "calendar", text = ""},
}

local totalWidth = 0
local refreshAt = 0

local function refresh(now)
	local iconSpace = UI:Scale(ICON_SIZE) + UI:Scale(ICON_GAP)

	segments[1].text = string.format(COUNT_FORMAT, player.GetCount(), game.MaxPlayers())
	segments[2].text = os.date(TIME_FORMAT)
	segments[3].text = string.format(DATE_FORMAT, os.date(WEEKDAY_FORMAT), tonumber(os.date(DAY_FORMAT)), os.date(MONTH_FORMAT))
	totalWidth = UI:Scale(STATUS_INSET) * 2 + UI:Scale(SEGMENT_GAP) * (#segments - 1)

	for _, segment in ipairs(segments) do
		segment.width = iconSpace + UI:TextSize(segment.text, "Body")
		totalWidth = totalWidth + segment.width
	end

	refreshAt = now + REFRESH_INTERVAL
end

local function drawStatus(_, screenWidth)
	local now = RealTime()

	if now >= refreshAt then
		refresh(now)
	end

	local colors = UI.colors
	local padding = UI:Metric("padding")
	local height = UI:Scale(STATUS_HEIGHT)
	local iconSize = UI:Scale(ICON_SIZE)
	local x, y = screenWidth - totalWidth - padding, padding
	local cursor = x + UI:Scale(STATUS_INSET)

	UI:Surface(x, y, totalWidth, height, colors.background)

	for _, segment in ipairs(segments) do
		UI:Icon(segment.icon, cursor, y + height / 2, iconSize, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI:Text(segment.text, "Body", cursor + iconSize + UI:Scale(ICON_GAP), y + height / 2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cursor = cursor + segment.width + UI:Scale(SEGMENT_GAP)
	end
end

local function statusEnabled()
	local preferences = DarkRP.Services:Get("Preferences")
	if not preferences then return true end

	return preferences:Get(STATUS_PREFERENCE) ~= false
end

function HUD:ReservedTop()
	if not statusEnabled() then return 0 end

	return UI:Scale(STATUS_HEIGHT) + UI:Metric("padding")
end

HUD:Register("status", {
	order = STATUS_ORDER,
	shouldDraw = statusEnabled,
	draw = drawStatus,
})
