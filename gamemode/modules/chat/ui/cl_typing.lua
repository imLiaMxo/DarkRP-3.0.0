local MODULE = DarkRP.Modules:Get("chat")
local Chat = DarkRP.Chat

local Net = DarkRP.Net
local Config = DarkRP.Config
local LocalPlayer = LocalPlayer
local IsValid = IsValid
local OVERHEAD_ID = "typing"
local OVERHEAD_ORDER = 0
local RESYNC_INTERVAL = 1
local BUBBLE_WIDTH = 46
local BUBBLE_HEIGHT = 22
local BUBBLE_GAP = 6
local DOT_COUNT = 3
local DOT_SIZE = 5
local DOT_SPACING = 11
local DOT_SPEED = 1.4
local DOT_STAGGER = 0.18
local DOT_LIFT = 3
local DOT_MIN_ALPHA = 90
local DOT_MAX_ALPHA = 255
local FULL_TURN = math.pi * 2

local dotColor = Color(255, 255, 255)
local chatOpen = false

local function report()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local typing = chatOpen and ply:Alive() and Config:Get("chat.typingIndicator") == true

	if Chat:IsTyping(ply) ~= typing then
		Net:SendToServer("chat/typing", typing)
	end
end

local function measure(target)
	if not Chat:IsTyping(target) then return nil end

	return DarkRP.UI:Scale(BUBBLE_HEIGHT + BUBBLE_GAP)
end

local function drawBubble(_, _, x, y)
	local UI = DarkRP.UI
	local colors = UI.colors
	local width, height = UI:Scale(BUBBLE_WIDTH), UI:Scale(BUBBLE_HEIGHT)
	local time = RealTime() * DOT_SPEED

	UI:Card(x - width / 2, y, width, height, colors.background, colors.border, height / 2)

	for i = 1, DOT_COUNT do
		local wave = (math.sin((time - i * DOT_STAGGER) * FULL_TURN) + 1) / 2
		local dotX = x + (i - (DOT_COUNT + 1) / 2) * UI:Scale(DOT_SPACING)
		local dotY = y + height / 2 - wave * UI:Scale(DOT_LIFT)

		UI:Circle(dotX, dotY, UI:Scale(DOT_SIZE), UI:Tint(dotColor, colors.text, Lerp(wave, DOT_MIN_ALPHA, DOT_MAX_ALPHA)))
	end
end

MODULE:Hook("StartChat", "typing-start", function()
	chatOpen = true
	report()
end)

MODULE:Hook("FinishChat", "typing-finish", function()
	chatOpen = false
	report()
end)

MODULE:Timer("typing-resync", RESYNC_INTERVAL, 0, report)

local hud = DarkRP.Services:Get("HUD")

if hud and DarkRP.Services:Get("UI") then
	hud:RegisterOverhead(OVERHEAD_ID, {order = OVERHEAD_ORDER, measure = measure, draw = drawBubble})

	MODULE:OnUnload(function()
		hud:RemoveOverhead(OVERHEAD_ID)
	end)
end
