local Chat = DarkRP.Chat
local Box = Chat.Box

if not Box then return end

local UI = DarkRP.UI
local Layout = Chat.Layout
local L = DarkRP.L
local RealTime = RealTime
local INSET = 10
local BOTTOM_INSET = 4
local ENTRY_SPACING = 2
local SCROLL_LINES = 3
local FADE_DURATION = 1.5
local FADE_PREFERENCE = "chat.fadeTime"
local DEFAULT_FADE_TIME = 10
local SCROLLBAR_WIDTH = 3
local SCROLLBAR_MARGIN = 3
local SCROLLBAR_MIN = 24
local MENTION_ALPHA = 28
local ACCENT_WIDTH = 2
local PILL_OFFSET = 18
local PILL_ZONE = 34
local OPAQUE = 255
local BACKDROP_ALPHA = 150
local BACKDROP_BLEED = 6
local BACKDROP = Color(14, 14, 16)

local mentionFill = Color(0, 0, 0, 0)
local mentionBar = Color(0, 0, 0, 0)
local backdropFill = Color(0, 0, 0, 0)

local HISTORY = {}

function HISTORY:Init()
	self.scroll = 0
	self.unseen = 0
	self.unseenLabel = ""
	self.open = false
	self.dirty = true
	self.contentHeight = 0
	self.visibleEntries = {}
	self.visibleTops = {}
	self.visibleCount = 0
end

function HISTORY:Measure(entry)
	local width = self:GetWide() - UI:Scale(INSET) * 2

	if entry.composedVersion ~= Box.layoutVersion then
		Box:Compose(entry)
		entry.flowWidth = nil
	end

	if entry.flowWidth ~= width then
		entry.lines = Layout:Flow(entry.items, width)
		entry.height = #entry.lines * Layout:LineHeight() + UI:Scale(ENTRY_SPACING)
		entry.width = Layout:WidthOf(entry.lines)
		entry.flowWidth = width
	end

	return entry.height
end

function HISTORY:ContentHeight()
	if not self.dirty then return self.contentHeight end

	local total = 0
	local tab = Box.selectedTab

	for _, entry in ipairs(Box.entries) do
		if Box:Shows(entry, tab) then
			total = total + self:Measure(entry)
		end
	end

	self.contentHeight = total
	self.dirty = false

	return total
end

function HISTORY:MaxScroll()
	return math.max(self:ContentHeight() + UI:Scale(BOTTOM_INSET) * 2 - self:GetTall(), 0)
end

function HISTORY:SetUnseen(count)
	self.unseen = count
	self.unseenLabel = count > 0 and L("chat.box.new_messages", count) or ""
end

function HISTORY:SetScroll(value)
	self.scroll = math.Clamp(value, 0, self:MaxScroll())

	if self.scroll == 0 then
		self:SetUnseen(0)
	end
end

function HISTORY:Refresh()
	self.dirty = true
	self:SetScroll(0)
end

function HISTORY:OnEntry(entry)
	self.dirty = true

	if self.scroll <= 0 or not Box:Shows(entry, Box.selectedTab) then return end

	self.scroll = self.scroll + self:Measure(entry)
	self:SetUnseen(self.unseen + 1)
end

function HISTORY:OnSizeChanged()
	self.dirty = true
end

function HISTORY:OnMouseWheeled(delta)
	self:SetScroll(self.scroll + delta * Layout:LineHeight() * SCROLL_LINES)
end

function HISTORY:PaintEntry(entry, y, alpha, idle)
	local colors = UI.colors
	local inset = UI:Scale(INSET)
	local height = entry.height - UI:Scale(ENTRY_SPACING)

	if idle then
		local bleed = UI:Scale(BACKDROP_BLEED)

		UI:Box(inset - bleed, y, entry.width + bleed * 2, height, UI:Tint(backdropFill, BACKDROP, BACKDROP_ALPHA * alpha), UI:Metric("radius"))
	end

	if entry.mentioned then
		UI:Rect(0, y, idle and UI:Scale(ACCENT_WIDTH) or self:GetWide(), height, UI:Tint(mentionFill, colors.accent, (idle and OPAQUE or MENTION_ALPHA) * alpha))
		UI:Rect(0, y, UI:Scale(ACCENT_WIDTH), height, UI:Tint(mentionBar, colors.accent, OPAQUE * alpha))
	end

	Layout:Paint(entry.lines, inset, y, alpha, idle)
end

function HISTORY:PaintVisible(entry, y, height, count)
	if y >= height then return count end

	count = count + 1
	self.visibleEntries[count] = entry
	self.visibleTops[count] = y
	self:PaintEntry(entry, y, 1, false)

	return count
end

function HISTORY:PaintOpen(height)
	local entries = Box.entries
	local tab = Box.selectedTab
	local y = height - UI:Scale(BOTTOM_INSET) + self.scroll
	local count = 0

	for index = #entries, 1, -1 do
		local entry = entries[index]

		if Box:Shows(entry, tab) then
			y = y - self:Measure(entry)
			count = self:PaintVisible(entry, y, height, count)
		end

		if y <= 0 then break end
	end

	self.visibleCount = count
end

function HISTORY:IdleAlpha(entry, now, hold)
	local age = now - entry.shownAt - hold
	if age <= 0 then return 1 end

	return math.max(1 - age / FADE_DURATION, 0)
end

function HISTORY:PaintIdle(height)
	local entries = Box.entries
	local now = RealTime()
	local hold = Box:Preference(FADE_PREFERENCE, DEFAULT_FADE_TIME)
	local y = height - UI:Scale(BOTTOM_INSET)

	for index = #entries, 1, -1 do
		local entry = entries[index]
		local alpha = self:IdleAlpha(entry, now, hold)

		if alpha <= 0 then break end

		y = y - self:Measure(entry)

		if y < 0 then break end

		self:PaintEntry(entry, y, alpha, true)
	end

	self.visibleCount = 0
end

function HISTORY:PaintOverlay(width, height)
	local maxScroll = self:MaxScroll()
	if maxScroll <= 0 then return end

	local colors = UI.colors
	local barWidth = UI:Scale(SCROLLBAR_WIDTH)
	local barHeight = math.max(height * height / (maxScroll + height), UI:Scale(SCROLLBAR_MIN))
	local top = (height - barHeight) * (1 - self.scroll / maxScroll)

	UI:Box(width - barWidth - UI:Scale(SCROLLBAR_MARGIN), top, barWidth, barHeight, colors.borderHover, barWidth / 2)

	if self.unseen <= 0 then return end

	local pillWidth = UI:BadgeSize(self.unseenLabel)

	UI:Badge(self.unseenLabel, (width - pillWidth) / 2, height - UI:Scale(PILL_OFFSET), colors.accent, true)
end

function HISTORY:Paint(width, height)
	if width <= UI:Scale(INSET) * 2 then return end

	if not self.open then
		self:PaintIdle(height)

		return
	end

	self:PaintOpen(height)
	self:PaintOverlay(width, height)
end

function HISTORY:EntryAt(localY)
	for index = 1, self.visibleCount do
		local top = self.visibleTops[index]
		local entry = self.visibleEntries[index]

		if localY >= top and localY < top + entry.height then return entry, top end
	end
end

function HISTORY:ClickAt(localX, localY)
	local entry, top = self:EntryAt(localY)
	if not entry then return nil end

	return Layout:Hit(entry.lines, localX - UI:Scale(INSET), localY - top), entry
end

function HISTORY:OnCursorMoved(localX, localY)
	self:SetCursor(self:ClickAt(localX, localY) and "hand" or "arrow")
end

function HISTORY:OnMousePressed(code)
	local localX, localY = self:LocalCursorPos()

	if self.unseen > 0 and localY > self:GetTall() - UI:Scale(PILL_ZONE) then
		self:SetScroll(0)

		return
	end

	local click, entry = self:ClickAt(localX, localY)

	Box:HandleClick(click, entry, code)
end

vgui.Register("DarkRP.ChatHistory", HISTORY, "Panel")
