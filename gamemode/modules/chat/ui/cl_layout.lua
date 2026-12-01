local Chat = DarkRP.Chat
local UI = DarkRP.Services:Get("UI")

if not UI then return end

local Layout = Chat.Layout or {}

Chat.Layout = Layout

local surface = surface
local WORD_PATTERN = "(%S*)(%s*)"
local UNMEASURED = "&"
local MEASURED_AS = "8"
local WINDOWS_MONOSPACE = "Consolas"
local MAC_MONOSPACE = "Menlo"
local LINUX_MONOSPACE = "DejaVu Sans Mono"
local CHARACTER_PATTERN = "[%z\1-\127\194-\244][\128-\191]*"
local LINE_SPACING = 5
local BADGE_GAP = 6
local BADGE_HEIGHT = 16
local BADGE_PADDING = 6
local BADGE_RADIUS = 3
local BADGE_TINT = 44
local CODE_BLEED = 3
local CHIP_BLEED = 2
local CHIP_ALPHA = 46
local CODE_ALPHA = 255
local SHADOW_ALPHA = 210
local SHADOW_OFFSET = 1
local DECORATION_THICKNESS = 1
local UNDERLINE_DROP = 1
local OPAQUE = 255

local FONTS = {
	Chat = {size = 15, weight = 500},
	ChatBold = {size = 15, weight = 700},
	ChatItalic = {size = 15, weight = 500, italic = true},
	ChatBoldItalic = {size = 15, weight = 700, italic = true},
	ChatCode = {size = 14, weight = 500, family = system.IsWindows() and WINDOWS_MONOSPACE or system.IsOSX() and MAC_MONOSPACE or LINUX_MONOSPACE},
	ChatTime = {size = 12, weight = 500},
}

local STYLE_FONTS = {
	[false] = {[false] = "Chat", [true] = "ChatItalic"},
	[true] = {[false] = "ChatBold", [true] = "ChatBoldItalic"},
}

local chipFill = Color(0, 0, 0, 0)
local codeFill = Color(0, 0, 0, 0)
local badgeFill = Color(0, 0, 0, 0)
local badgeInk = Color(0, 0, 0, 0)

Layout.heights = {}

local function measure(text)
	return (surface.GetTextSize((string.gsub(text, UNMEASURED, MEASURED_AS))))
end

for name, font in pairs(FONTS) do
	UI:RegisterFont(name, font)
end

function Layout:FontFor(bold, italic, code)
	if code then return "ChatCode" end

	return STYLE_FONTS[bold == true][italic == true]
end

function Layout:FontHeight(fontName)
	local cached = self.heights[fontName]
	if cached then return cached end

	surface.SetFont(fontName)

	local _, height = surface.GetTextSize("Ay")

	self.heights[fontName] = height

	return height
end

function Layout:LineHeight()
	return self:FontHeight(UI:Font("Chat")) + UI:Scale(LINE_SPACING)
end

function Layout:Reset()
	self.heights = {}
end

function Layout:Text(text, color, options)
	options = options or {}

	return {
		kind = "text",
		text = text,
		color = color,
		fontName = UI:Font(options.font or "Chat"),
		underline = options.underline,
		strike = options.strike,
		code = options.code,
		chip = options.chip,
		click = options.click,
	}
end

function Layout:Badge(text, color)
	return {kind = "badge", text = text, color = color}
end

function Layout:Gap(width)
	return {kind = "gap", width = width}
end

local function newLine(flow)
	flow.line = {}
	flow.lines[#flow.lines + 1] = flow.line
	flow.x = 0
end

local function append(flow, item, text, width)
	local line = flow.line
	local last = line[#line]

	if last and last.item == item then
		last.text = last.text .. text
		last.width = measure(last.text)
		flow.x = last.x + last.width

		return
	end

	line[#line + 1] = {item = item, text = text, x = flow.x, width = width}
	flow.x = flow.x + width
end

local function breakWord(flow, item, word)
	local chunk, chunkWidth = "", 0

	for character in string.gmatch(word, CHARACTER_PATTERN) do
		local characterWidth = measure(character)

		if chunk ~= "" and flow.x + chunkWidth + characterWidth > flow.width then
			append(flow, item, chunk, chunkWidth)
			newLine(flow)
			chunk, chunkWidth = "", 0
		end

		chunk = chunk .. character
		chunkWidth = chunkWidth + characterWidth
	end

	append(flow, item, chunk, chunkWidth)
end

local function placeWord(flow, item, word, spaces)
	local wordWidth = measure(word)

	if flow.x > 0 and flow.x + wordWidth > flow.width then
		newLine(flow)
	end

	if wordWidth > flow.width then
		breakWord(flow, item, word)
	elseif word ~= "" then
		append(flow, item, word, wordWidth)
	end

	if spaces ~= "" then
		append(flow, item, spaces, measure(spaces))
	end
end

local PLACERS = {}

function PLACERS.text(flow, item)
	surface.SetFont(item.fontName)

	for word, spaces in string.gmatch(item.text, WORD_PATTERN) do
		if word ~= "" or spaces ~= "" then
			placeWord(flow, item, word, spaces)
		end
	end
end

function PLACERS.badge(flow, item)
	local width = UI:TextSize(item.text, "Caption") + UI:Scale(BADGE_PADDING) * 2

	if flow.x > 0 and flow.x + width > flow.width then
		newLine(flow)
	end

	flow.line[#flow.line + 1] = {item = item, text = item.text, x = flow.x, width = width}
	flow.x = flow.x + width + UI:Scale(BADGE_GAP)
end

function PLACERS.gap(flow, item)
	if flow.x == 0 then return end

	flow.x = flow.x + UI:Scale(item.width)
end

function Layout:Flow(items, width)
	local flow = {lines = {}, width = math.max(width, 1), x = 0}

	newLine(flow)

	for _, item in ipairs(items) do
		PLACERS[item.kind](flow, item)
	end

	return flow.lines
end

function Layout:WidthOf(lines)
	local widest = 0

	for _, line in ipairs(lines) do
		local last = line[#line]

		if last then
			widest = math.max(widest, last.x + last.width)
		end
	end

	return widest
end

local function paintDecorations(item, x, y, width, height, textHeight, alpha)
	local color = item.color

	surface.SetDrawColor(color.r, color.g, color.b, color.a * alpha)

	if item.underline then
		surface.DrawRect(x, y + (height + textHeight) / 2 - UI:Scale(UNDERLINE_DROP), width, UI:Scale(DECORATION_THICKNESS))
	end

	if item.strike then
		surface.DrawRect(x, y + height / 2, width, UI:Scale(DECORATION_THICKNESS))
	end
end

local function paintBacking(item, x, y, width, height, alpha)
	local radius = UI:Metric("radius")

	if item.code then
		local bleed = UI:Scale(CODE_BLEED)

		UI:Box(x - bleed, y + 1, width + bleed * 2, height - 2, UI:Tint(codeFill, UI.colors.sunken, CODE_ALPHA * alpha), radius)
	end

	if item.chip then
		local bleed = UI:Scale(CHIP_BLEED)

		UI:Box(x - bleed, y + 1, width + bleed * 2, height - 2, UI:Tint(chipFill, item.color, CHIP_ALPHA * alpha), radius)
	end
end

local PAINTERS = {}

function PAINTERS.text(segment, x, y, height, alpha, shadow)
	local item = segment.item
	local color = item.color
	local textHeight = Layout:FontHeight(item.fontName)
	local textY = math.floor(y + (height - textHeight) / 2)

	if item.code or item.chip then
		paintBacking(item, x, y, segment.width, height, alpha)
	end

	surface.SetFont(item.fontName)

	if shadow then
		surface.SetTextColor(0, 0, 0, SHADOW_ALPHA * alpha)
		surface.SetTextPos(x + SHADOW_OFFSET, textY + SHADOW_OFFSET)
		surface.DrawText(segment.text)
	end

	surface.SetTextColor(color.r, color.g, color.b, color.a * alpha)
	surface.SetTextPos(x, textY)
	surface.DrawText(segment.text)

	if item.underline or item.strike then
		paintDecorations(item, x, y, segment.width, height, textHeight, alpha)
	end
end

function PAINTERS.badge(segment, x, y, height, alpha)
	local item = segment.item
	local badgeHeight = UI:Scale(BADGE_HEIGHT)
	local middle = y + height / 2

	UI:Box(x, middle - badgeHeight / 2, segment.width, badgeHeight, UI:Tint(badgeFill, item.color, BADGE_TINT * alpha), UI:Scale(BADGE_RADIUS))
	UI:Text(item.text, "Caption", x + segment.width / 2, middle, UI:Tint(badgeInk, item.color, OPAQUE * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function Layout:PaintLine(line, x, y, height, alpha, shadow)
	for _, segment in ipairs(line) do
		PAINTERS[segment.item.kind](segment, x + segment.x, y, height, alpha, shadow)
	end
end

function Layout:Paint(lines, x, y, alpha, shadow)
	local height = self:LineHeight()

	for index, line in ipairs(lines) do
		self:PaintLine(line, x, y + (index - 1) * height, height, alpha, shadow)
	end
end

function Layout:Hit(lines, localX, localY)
	local line = lines[math.floor(localY / self:LineHeight()) + 1]
	if not line then return nil end

	for _, segment in ipairs(line) do
		local inside = localX >= segment.x and localX <= segment.x + segment.width

		if inside and segment.item.click then return segment.item.click end
	end
end

function Layout:Plain(items)
	local parts = {}

	for _, item in ipairs(items) do
		if item.kind ~= "gap" then
			parts[#parts + 1] = item.kind == "badge" and ("[" .. item.text .. "] ") or item.text
		end
	end

	return table.concat(parts)
end

DarkRP.Modules:Get("chat"):On("InterfaceRescaled", "reset-chat-metrics", function()
	Layout:Reset()
end)
