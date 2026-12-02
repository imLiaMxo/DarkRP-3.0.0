local MODULE = DarkRP.Modules:Get("interface")
local UI = DarkRP.UI

local math = math
local TOOLTIP_DELAY = 0.35
local TOOLTIP_WIDTH = 260
local TOOLTIP_PADDING = 10
local TOOLTIP_SHADOW = 16
local CURSOR_OFFSET = 18
local TITLE_GAP = 4
local LINE_BREAK = "\n"

local current = {since = 0, lines = {}}

function UI:Tooltip(panel, title, text)
	panel.darkrpTooltip = {title = title, text = text}
end

function UI:RefreshTooltip(panel)
	if current.panel == panel then
		current.panel = nil
	end
end

local function sourceOf(panel)
	while IsValid(panel) do
		if panel.darkrpTooltip then return panel end

		panel = panel:GetParent()
	end

	return nil
end

local function resolve(panel)
	local title, text = panel.darkrpTooltip.title, panel.darkrpTooltip.text

	if isfunction(title) then
		title, text = title(panel)
	end

	return title, text
end

local function wrap(text)
	local lines = {}

	for _, paragraph in ipairs(string.Explode(LINE_BREAK, text or "")) do
		for _, line in ipairs(UI:Wrap(paragraph, "Small", UI:Scale(TOOLTIP_WIDTH))) do
			lines[#lines + 1] = line
		end
	end

	return lines
end

local function track()
	local source = sourceOf(vgui.GetHoveredPanel())
	if source == current.panel then return end

	current.panel = source
	current.since = SysTime()

	if not source then return end

	local title, text = resolve(source)

	current.title = title
	current.lines = wrap(text)
end

local function measure(title, lines)
	local width, titleHeight = UI:TextSize(title, "BodyBold")
	local _, lineHeight = UI:TextSize(title, "Small")

	for _, line in ipairs(lines) do
		width = math.max(width, (UI:TextSize(line, "Small")))
	end

	return width, titleHeight, lineHeight
end

function UI:WrapTooltip(text)
	return wrap(text)
end

function UI:PaintTooltip(x, y, title, lines)
	local colors = self.colors
	local padding = self:Scale(TOOLTIP_PADDING)
	local width, titleHeight, lineHeight = measure(title, lines)
	local bodyHeight = #lines * lineHeight
	local gap = bodyHeight > 0 and self:Scale(TITLE_GAP) or 0
	local boxWidth, boxHeight = width + padding * 2, titleHeight + gap + bodyHeight + padding * 2
	local screenWidth, screenHeight = self:ScreenSize()

	x = math.Clamp(x, 0, screenWidth - boxWidth)
	y = math.Clamp(y, 0, screenHeight - boxHeight)

	self:Shadow(x, y, boxWidth, boxHeight, nil, self:Scale(TOOLTIP_SHADOW))
	self:Card(x, y, boxWidth, boxHeight, colors.header, colors.borderHover)
	self:Text(title, "BodyBold", x + padding, y + padding, colors.text)

	for index, line in ipairs(lines) do
		self:Text(line, "Small", x + padding, y + padding + titleHeight + gap + (index - 1) * lineHeight, colors.muted)
	end

	return boxWidth, boxHeight
end

MODULE:Hook("DrawOverlay", "draw-tooltip", function()
	track()

	if not current.panel or not current.title or SysTime() - current.since < TOOLTIP_DELAY then return end

	local x, y = input.GetCursorPos()
	local offset = UI:Scale(CURSOR_OFFSET)

	UI:PaintTooltip(x + offset, y + offset, current.title, current.lines)
end)
