local HUD = DarkRP.HUD

local UI = DarkRP.UI
local RealTime = RealTime
local STATUS_HEIGHT = 36
local STATUS_INSET = 14
local SEGMENT_GAP = 14
local ICON_SIZE = 14
local ICON_GAP = 8
local DIVIDER_HEIGHT = 14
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
	totalWidth = UI:Scale(STATUS_INSET) * 2 + UI:Scale(SEGMENT_GAP) * 2 * (#segments - 1)

	for _, segment in ipairs(segments) do
		segment.width = iconSpace + UI:TextSize(segment.text, "Section")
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
	local margin = UI:Metric("padding")
	local height = UI:Scale(STATUS_HEIGHT)
	local iconSize = UI:Scale(ICON_SIZE)
	local gap = UI:Scale(SEGMENT_GAP)
	local dividerHeight = UI:Scale(DIVIDER_HEIGHT)
	local x, y = screenWidth - totalWidth - margin, margin
	local middle = y + height / 2
	local cursor = x + UI:Scale(STATUS_INSET)

	UI:Surface(x, y, totalWidth, height, colors.background)

	for index, segment in ipairs(segments) do
		if index > 1 then
			UI:Hairline(cursor - gap, middle - dividerHeight / 2, dividerHeight, true)
		end

		UI:Icon(segment.icon, cursor, middle, iconSize, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI:Text(segment.text, "Section", cursor + iconSize + UI:Scale(ICON_GAP), middle, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cursor = cursor + segment.width + gap * 2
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
