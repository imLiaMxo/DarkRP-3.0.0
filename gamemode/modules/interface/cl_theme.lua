local MODULE = DarkRP.Modules:Get("interface")
local UI = MODULE:Service("UI")

local Config = DarkRP.Config
local Events = DarkRP.Events
local REFERENCE_HEIGHT = 1080
local MIN_SCALE = 0.6
local FONT_FAMILY = "Roboto"
local FONT_PREFIX = "DarkRP."

local FONTS = {
	Small = {size = 15, weight = 500},
	Body = {size = 18, weight = 500},
	BodyBold = {size = 18, weight = 700},
	Heading = {size = 22, weight = 700},
	Title = {size = 28, weight = 800},
	Display = {size = 40, weight = 800},
}

local screenWidth, screenHeight = ScrW(), ScrH()

UI.colors = UI.colors or {
	background = Color(18, 20, 24, 245),
	surface = Color(28, 31, 37, 250),
	raised = Color(38, 42, 50, 255),
	hover = Color(50, 55, 66, 255),
	border = Color(60, 66, 78, 255),
	text = Color(236, 238, 242, 255),
	muted = Color(150, 157, 170, 255),
	accent = Color(64, 148, 255, 255),
	success = Color(80, 200, 120, 255),
	warning = Color(240, 180, 70, 255),
	danger = Color(235, 90, 90, 255),
	money = Color(110, 210, 130, 255),
	shadow = Color(0, 0, 0, 160),
}

UI.metrics = UI.metrics or {
	padding = 12,
	gap = 8,
	radius = 6,
	rowHeight = 40,
	headerHeight = 44,
	buttonHeight = 36,
}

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
	UI.colors.accent = color
end)

UI:RebuildFonts()
