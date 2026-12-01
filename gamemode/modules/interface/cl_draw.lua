local UI = DarkRP.UI

local Config = DarkRP.Config
local draw = draw
local surface = surface
local math = math
local Lerp = Lerp
local FrameTime = FrameTime
local ELLIPSIS = "..."
local HAIRLINE = 1
local SETTLE_DISTANCE = 0.002
local SHADOW_INTENSITY = 1.4
local BADGE_HEIGHT = 20
local BADGE_PADDING = 8
local BADGE_RADIUS = 3
local BADGE_TINT = 26
local BAR_PILL_HEIGHT = 10
local LUMINANCE_RED = 0.299
local LUMINANCE_GREEN = 0.587
local LUMINANCE_BLUE = 0.114
local LUMINANCE_THRESHOLD = 160
local GRADIENT_FLAGS = "smooth mips"
local GLOW_PATH = "darkrp/gradients/glow.png"
local FADE_PATH = "darkrp/gradients/fade.png"

local badgeFill = Color(0, 0, 0, 0)
local glowMaterial = Material(GLOW_PATH, GRADIENT_FLAGS)
local fadeMaterial = Material(FADE_PATH, GRADIENT_FLAGS)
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

function UI:Approach(current, target, speed)
	local value = Lerp(math.min(FrameTime() * speed, 1), current, target)

	if math.abs(target - value) < SETTLE_DISTANCE then return target end

	return value
end

function UI:Blend(target, fraction, from, to)
	target.r = Lerp(fraction, from.r, to.r)
	target.g = Lerp(fraction, from.g, to.g)
	target.b = Lerp(fraction, from.b, to.b)
	target.a = Lerp(fraction, from.a, to.a)

	return target
end

function UI:Tint(target, source, alpha)
	target.r, target.g, target.b, target.a = source.r, source.g, source.b, alpha

	return target
end

function UI:ContrastText(color)
	local luminance = LUMINANCE_RED * color.r + LUMINANCE_GREEN * color.g + LUMINANCE_BLUE * color.b

	return luminance > LUMINANCE_THRESHOLD and self.colors.sunken or self.colors.text
end

function UI:Rect(x, y, width, height, color)
	surface.SetDrawColor(color)
	surface.DrawRect(x, y, width, height)
end

function UI:Hairline(x, y, length, vertical, color)
	surface.SetDrawColor(color or self.colors.border)

	if vertical then
		surface.DrawRect(x, y, HAIRLINE, length)

		return
	end

	surface.DrawRect(x, y, length, HAIRLINE)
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
		rndx.DrawOutlined(radius or self:Metric("radius"), x, y, width, height, color, thickness or HAIRLINE)

		return
	end

	surface.SetDrawColor(color)
	surface.DrawOutlinedRect(x, y, width, height, thickness or HAIRLINE)
end

function UI:Card(x, y, width, height, fill, border, radius)
	radius = radius or self:Metric("radius")

	if fill then
		self:Box(x, y, width, height, fill, radius)
	end

	if border then
		self:Outline(x, y, width, height, border, radius)
	end
end

function UI:Circle(x, y, diameter, color)
	local rndx = shader()

	if rndx then
		rndx.DrawCircle(x, y, diameter, color)

		return
	end

	draw.RoundedBox(diameter / 2, x - diameter / 2, y - diameter / 2, diameter, diameter, color)
end

function UI:Ring(x, y, diameter, color, thickness)
	local rndx = shader()
	if not rndx then return end

	rndx.DrawCircleOutlined(x, y, diameter, color, thickness or HAIRLINE)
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
	radius = radius or self:Metric("radiusLarge")
	self:Shadow(x, y, width, height, radius)

	if blur then
		self:Blur(x, y, width, height, radius)
	end

	self:Card(x, y, width, height, color or self.colors.background, self.colors.border, radius)
end

local function drawGradient(material, x, y, width, height, color)
	if material:IsError() then return end

	surface.SetMaterial(material)
	surface.SetDrawColor(color)
	surface.DrawTexturedRect(x, y, width, height)
end

function UI:Glow(x, y, width, height, color)
	drawGradient(glowMaterial, x, y, width, height, color)
end

function UI:Fade(x, y, width, height, color)
	drawGradient(fadeMaterial, x, y, width, height, color)
end

function UI:Text(text, font, x, y, color, alignX, alignY)
	return draw.SimpleText(text, self:Font(font), x, y, color or self.colors.text, alignX or TEXT_ALIGN_LEFT, alignY or TEXT_ALIGN_TOP)
end

function UI:ShadowText(text, font, x, y, color, alignX, alignY)
	local offset = self:Scale(1)

	self:Text(text, font, x + offset, y + offset, self.colors.shadow, alignX, alignY)

	return self:Text(text, font, x, y, color, alignX, alignY)
end

function UI:Caption(text, x, y, color, alignX, alignY)
	return self:Text(text, "Caption", x, y, color or self.colors.faint, alignX, alignY)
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
	local colors = self.colors
	local pill = height <= self:Scale(BAR_PILL_HEIGHT)
	local radius = pill and height / 2 or self:Metric("radius")
	local filled = width * math.Clamp(fraction, 0, 1)

	self:Card(x, y, width, height, background or colors.sunken, colors.border, radius)

	if filled < 1 then return end

	self:Box(x, y, math.max(filled, radius * 2), height, color, radius)
end

function UI:BadgeSize(text)
	return self:TextSize(text, "Caption") + self:Scale(BADGE_PADDING) * 2, self:Scale(BADGE_HEIGHT)
end

function UI:Badge(text, x, y, color, filled)
	local width, height = self:BadgeSize(text)
	local radius = self:Scale(BADGE_RADIUS)
	local top = y - height / 2
	local ink = color

	color = color or self.colors.muted

	if filled then
		self:Box(x, top, width, height, color, radius)
		ink = self:ContrastText(color)
	else
		self:Card(x, top, width, height, self:Tint(badgeFill, color, BADGE_TINT), color, radius)
	end

	self:Text(text, "Caption", x + width / 2, y, ink or color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return width, height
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
