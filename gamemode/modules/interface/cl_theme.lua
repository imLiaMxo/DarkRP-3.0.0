local MODULE = DarkRP.Modules:Get("interface")
local UI = MODULE:Service("UI")

local Config = DarkRP.Config
local Events = DarkRP.Events
local REFERENCE_HEIGHT = 1080
local MIN_SCALE = 0.6
local FONT_FAMILY = "Roboto"
local FONT_PREFIX = "DarkRP."
local BRIGHTEN = 30
local DIM = 0.8
local COLOR_MAX = 255
local THEME_VERSION = 3

local FONTS = {
	Caption = {size = 11, weight = 700},
	Small = {size = 13, weight = 500},
	Body = {size = 15, weight = 500},
	BodyBold = {size = 15, weight = 700},
	Button = {size = 14, weight = 700},
	Section = {size = 13, weight = 700},
	Heading = {size = 18, weight = 700},
	Title = {size = 24, weight = 700},
	Display = {size = 34, weight = 800},
}

local COLORS = {
	background = Color(21, 21, 23, 250),
	header = Color(27, 27, 30, 255),
	surface = Color(29, 29, 32, 255),
	sunken = Color(17, 17, 19, 255),
	raised = Color(35, 35, 39, 255),
	hover = Color(43, 43, 48, 255),
	border = Color(45, 45, 50, 255),
	borderHover = Color(70, 70, 78, 255),
	text = Color(236, 236, 239, 255),
	muted = Color(148, 148, 156, 255),
	faint = Color(98, 98, 106, 255),
	accent = Color(74, 222, 128, 255),
	accentBright = Color(104, 252, 158, 255),
	accentDim = Color(59, 178, 102, 255),
	success = Color(74, 222, 128, 255),
	warning = Color(250, 204, 21, 255),
	danger = Color(239, 68, 68, 255),
	info = Color(96, 165, 250, 255),
	purple = Color(168, 85, 247, 255),
	orange = Color(251, 146, 60, 255),
	money = Color(110, 231, 160, 255),
	shadow = Color(0, 0, 0, 150),
	scrim = Color(0, 0, 0, 140),
	highlight = Color(255, 255, 255, 16),
	transparent = Color(0, 0, 0, 0),
}

local METRICS = {
	padding = 16,
	gap = 8,
	radius = 4,
	radiusLarge = 6,
	rowHeight = 40,
	headerHeight = 48,
	footerHeight = 60,
	buttonHeight = 36,
	iconSize = 16,
	accentWidth = 3,
	shadowSpread = 30,
}

local screenWidth, screenHeight = ScrW(), ScrH()

if UI.themeVersion ~= THEME_VERSION then
	UI.colors = {}
	UI.metrics = {}
	UI.themeVersion = THEME_VERSION
end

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

function UI:CreateFont(name, font)
	surface.CreateFont(FONT_PREFIX .. name, {
		font = font.family or FONT_FAMILY,
		size = self:Scale(font.size),
		weight = font.weight,
		italic = font.italic == true,
		extended = true,
		antialias = true,
	})
end

function UI:RegisterFont(name, font)
	FONTS[name] = font
	self:CreateFont(name, font)
end

function UI:RebuildFonts()
	for name, font in pairs(FONTS) do
		self:CreateFont(name, font)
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
