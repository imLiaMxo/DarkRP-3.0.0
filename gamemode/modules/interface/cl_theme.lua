local MODULE = DarkRP.Modules:Get("interface")
local UI = MODULE:Service("UI")

local Config = DarkRP.Config
local Events = DarkRP.Events
local REFERENCE_HEIGHT = 1080
local MIN_SCALE = 0.6
local FONT_FAMILY = "Roboto"
local FONT_PREFIX = "DarkRP."
local BRIGHTEN = 28
local DIM = 0.82
local COLOR_MAX = 255

local FONTS = {
	Caption = {size = 14, weight = 500},
	Small = {size = 16, weight = 500},
	Body = {size = 19, weight = 500},
	BodyBold = {size = 19, weight = 700},
	Heading = {size = 22, weight = 700},
	Title = {size = 28, weight = 700},
	Display = {size = 40, weight = 800},
}

local COLORS = {
	background = Color(26, 27, 30, 250),
	surface = Color(34, 35, 39, 255),
	sunken = Color(20, 21, 23, 255),
	raised = Color(45, 46, 51, 255),
	hover = Color(58, 59, 65, 255),
	border = Color(60, 61, 67, 255),
	text = Color(240, 240, 242, 255),
	muted = Color(160, 162, 170, 255),
	accent = Color(200, 52, 52, 255),
	accentBright = Color(228, 80, 80, 255),
	accentDim = Color(164, 43, 43, 255),
	success = Color(74, 190, 112, 255),
	warning = Color(236, 172, 62, 255),
	danger = Color(214, 64, 64, 255),
	info = Color(76, 146, 228, 255),
	money = Color(112, 206, 132, 255),
	shadow = Color(0, 0, 0, 150),
	scrim = Color(0, 0, 0, 120),
	highlight = Color(255, 255, 255, 16),
	transparent = Color(0, 0, 0, 0),
}

local METRICS = {
	padding = 14,
	gap = 8,
	radius = 4,
	rowHeight = 42,
	headerHeight = 50,
	footerHeight = 64,
	buttonHeight = 40,
	iconSize = 20,
	accentWidth = 4,
	shadowSpread = 24,
}

local screenWidth, screenHeight = ScrW(), ScrH()

UI.colors = UI.colors or {}
UI.metrics = UI.metrics or {}

for name, color in pairs(COLORS) do
	UI.colors[name] = UI.colors[name] or color
end

for name, value in pairs(METRICS) do
	UI.metrics[name] = UI.metrics[name] or value
end

local function shift(target, source, transform)
	target.r = transform(source.r)
	target.g = transform(source.g)
	target.b = transform(source.b)
	target.a = source.a
end

local function brighten(channel)
	return math.min(channel + BRIGHTEN, COLOR_MAX)
end

local function dim(channel)
	return math.floor(channel * DIM)
end

function UI:ScreenSize()
	return screenWidth, screenHeight
end

function UI:Scale(value)
	local factor = math.max(screenHeight / REFERENCE_HEIGHT, MIN_SCALE)

	return math.Round(value * factor)
end

function UI:Metric(name)
	return self:Scale(self.metrics[name])
end

function UI:Font(name)
	return FONT_PREFIX .. name
end

function UI:Color(name)
	return self.colors[name]
end

function UI:SetAccent(color)
	local colors = self.colors

	colors.accent = color
	shift(colors.accentBright, color, brighten)
	shift(colors.accentDim, color, dim)
end

function UI:RebuildFonts()
	for name, font in pairs(FONTS) do
		surface.CreateFont(FONT_PREFIX .. name, {
			font = FONT_FAMILY,
			size = self:Scale(font.size),
			weight = font.weight,
			extended = true,
			antialias = true,
		})
	end
end

MODULE:Hook("OnScreenSizeChanged", "rescale-interface", function()
	screenWidth, screenHeight = ScrW(), ScrH()
	UI:RebuildFonts()
	Events:Emit("InterfaceRescaled", screenWidth, screenHeight)
end)

Config:Bind("interface.accent", "interface/accent", function(color)
	UI:SetAccent(color)
end)

UI:RebuildFonts()
