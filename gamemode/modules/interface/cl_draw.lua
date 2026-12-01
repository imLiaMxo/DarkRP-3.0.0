local UI = DarkRP.UI

local Config = DarkRP.Config
local draw = draw
local surface = surface
local math = math
local ELLIPSIS = "..."
local OUTLINE_THICKNESS = 1
local SHADOW_INTENSITY = 1.3
local BADGE_PADDING_X = 8
local BADGE_PADDING_Y = 3
local ACCENT_BAR_HEIGHT = 0.42
local ACCENT_GAP = 12

local blurAllowed = true
local blurWanted = true

local function shader()
	return UI.RNDX
end

function UI:SetBlur(enabled)
	blurWanted = enabled ~= false
end

function UI:IsBlurEnabled()
	return blurAllowed and blurWanted
end

function UI:Rect(x, y, width, height, color)
	surface.SetDrawColor(color)
	surface.DrawRect(x, y, width, height)
end

function UI:Box(x, y, width, height, color, radius)
	local rndx = shader()

	radius = radius or self:Metric("radius")

	if rndx then
		rndx.Draw(radius, x, y, width, height, color)

		return
	end

	draw.RoundedBox(radius, x, y, width, height, color)
end

function UI:BoxEx(x, y, width, height, color, topLeft, topRight, bottomLeft, bottomRight)
	local rndx = shader()

	if rndx then
		rndx.DrawEx(x, y, width, height, color, nil, topLeft, topRight, bottomLeft, bottomRight)

		return
	end

	local radius = math.max(topLeft, topRight, bottomLeft, bottomRight)

	draw.RoundedBoxEx(radius, x, y, width, height, color, topLeft > 0, topRight > 0, bottomLeft > 0, bottomRight > 0)
end

function UI:Outline(x, y, width, height, color, radius, thickness)
	local rndx = shader()

	if rndx then
		rndx.DrawOutlined(radius or self:Metric("radius"), x, y, width, height, color, thickness or OUTLINE_THICKNESS)

		return
	end

	surface.SetDrawColor(color)
	surface.DrawOutlinedRect(x, y, width, height, thickness or OUTLINE_THICKNESS)
end

function UI:Circle(x, y, diameter, color)
	local rndx = shader()

	if rndx then
		rndx.DrawCircle(x, y, diameter, color)

		return
	end

	draw.RoundedBox(diameter / 2, x - diameter / 2, y - diameter / 2, diameter, diameter, color)
end

function UI:Shadow(x, y, width, height, radius, spread, color)
	local rndx = shader()
	if not rndx then return end

	spread = spread or self:Metric("shadowSpread")
	rndx.DrawShadows(radius or self:Metric("radius"), x, y, width, height, color or self.colors.shadow, spread, spread * SHADOW_INTENSITY)
end

function UI:Blur(x, y, width, height, radius)
	local rndx = shader()
	if not rndx or not blurAllowed or not blurWanted then return end

	radius = radius or self:Metric("radius")
	rndx.DrawBlur(x, y, width, height, nil, radius, radius, radius, radius)
end

function UI:Surface(x, y, width, height, color, radius, blur)
	self:Shadow(x, y, width, height, radius)

	if blur then
		self:Blur(x, y, width, height, radius)
	end

	self:Box(x, y, width, height, color or self.colors.background, radius)
end

function UI:Text(text, font, x, y, color, alignX, alignY)
	return draw.SimpleText(text, self:Font(font), x, y, color or self.colors.text, alignX or TEXT_ALIGN_LEFT, alignY or TEXT_ALIGN_TOP)
end

function UI:ShadowText(text, font, x, y, color, alignX, alignY)
	local offset = self:Scale(1)

	self:Text(text, font, x + offset, y + offset, self.colors.shadow, alignX, alignY)

	return self:Text(text, font, x, y, color, alignX, alignY)
end

function UI:TextSize(text, font)
	surface.SetFont(self:Font(font))

	return surface.GetTextSize(text)
end

function UI:Truncate(text, font, maxWidth)
	surface.SetFont(self:Font(font))

	if surface.GetTextSize(text) <= maxWidth then return text end

	local length = utf8.len(text) or #text

	while length > 0 do
		length = length - 1

		local candidate = utf8.sub(text, 1, length) .. ELLIPSIS

		if surface.GetTextSize(candidate) <= maxWidth then return candidate end
	end

	return ELLIPSIS
end

function UI:Bar(x, y, width, height, fraction, color, background)
	local filled = math.Round(width * math.Clamp(fraction, 0, 1))
	local radius = math.min(height / 2, self:Metric("radius"))

	self:Box(x, y, width, height, background or self.colors.raised, radius)

	if filled <= 0 then return end

	self:Box(x, y, filled, height, color, math.min(radius, filled / 2))
end

function UI:Badge(text, font, x, y, fill, color)
	local width, height = self:TextSize(text, font)
	local paddingX, paddingY = self:Scale(BADGE_PADDING_X), self:Scale(BADGE_PADDING_Y)
	local boxWidth, boxHeight = width + paddingX * 2, height + paddingY * 2

	self:Box(x, y - boxHeight / 2, boxWidth, boxHeight, fill or self.colors.raised)
	self:Text(text, font, x + paddingX, y, color or self.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return boxWidth, boxHeight
end

function UI:Heading(text, x, y, height, font)
	local accentWidth = self:Metric("accentWidth")
	local barHeight = math.Round(height * ACCENT_BAR_HEIGHT)

	self:Rect(x, y + (height - barHeight) / 2, accentWidth, barHeight, self.colors.accentBright)

	return self:Text(text, font or "Heading", x + accentWidth + self:Scale(ACCENT_GAP), y + height / 2, self.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function UI:Wrap(text, font, maxWidth)
	surface.SetFont(self:Font(font))

	local lines, current = {}, ""

	for word in string.gmatch(text, "%S+") do
		local candidate = current == "" and word or (current .. " " .. word)

		if surface.GetTextSize(candidate) > maxWidth and current ~= "" then
			lines[#lines + 1] = current
			current = word
		else
			current = candidate
		end
	end

	if current ~= "" then
		lines[#lines + 1] = current
	end

	return lines
end

Config:Bind("interface.blur", "interface/blur", function(enabled)
	blurAllowed = enabled
end)
