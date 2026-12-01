local HUD = DarkRP.HUD

local UI = DarkRP.UI
local Vars = DarkRP.Vars
local team = team
local math = math
local PANEL_WIDTH = 300
local PANEL_HEIGHT = 112
local BAR_HEIGHT = 10
local LINE_HEIGHT = 24
local FULL_HEALTH = 100
local FULL_ARMOR = 100
local VITALS_ORDER = 10

local function moneyText(ply)
	local currency = DarkRP.Services:Get("Currency")
	local money = Vars:Get(ply, "money")
	if not currency or not money then return nil end

	return currency:Format(money)
end

local function drawVitals(ply, _, screenHeight)
	local colors = UI.colors
	local padding, gap = UI:Metric("padding"), UI:Metric("gap")
	local width, height = UI:Scale(PANEL_WIDTH), UI:Scale(PANEL_HEIGHT)
	local barHeight, lineHeight = UI:Scale(BAR_HEIGHT), UI:Scale(LINE_HEIGHT)
	local x, y = padding, screenHeight - height - padding
	local innerWidth = width - padding * 2
	local jobColor = team.GetColor(ply:Team())
	local money = moneyText(ply)
	local cursor = y + padding

	UI:Box(x, y, width, height, colors.background)
	UI:Text(ply:Nick(), "BodyBold", x + padding, cursor, colors.text)

	if money then
		UI:Text(money, "BodyBold", x + width - padding, cursor, colors.money, TEXT_ALIGN_RIGHT)
	end

	cursor = cursor + lineHeight
	UI:Text(team.GetName(ply:Team()), "Small", x + padding, cursor, jobColor)
	cursor = cursor + lineHeight
	UI:Bar(x + padding, cursor, innerWidth, barHeight, ply:Health() / math.max(ply:GetMaxHealth(), FULL_HEALTH), colors.danger)
	cursor = cursor + barHeight + gap
	UI:Bar(x + padding, cursor, innerWidth, barHeight, ply:Armor() / FULL_ARMOR, colors.accent)
end

HUD:Register("vitals", {
	order = VITALS_ORDER,
	shouldDraw = function(ply) return ply:Alive() end,
	draw = drawVitals,
})
