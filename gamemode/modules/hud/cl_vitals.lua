local MODULE = DarkRP.Modules:Get("hud")
local HUD = DarkRP.HUD

local UI = DarkRP.UI
local Vars = DarkRP.Vars
local team = team
local math = math
local IsValid = IsValid
local CARD_WIDTH = 480
local CARD_HEIGHT = 104
local AVATAR_SIZE = 76
local AVATAR_RESOLUTION = 184
local NAME_OFFSET = 15
local JOB_OFFSET = 41
local STATS_WIDTH = 190
local STAT_SPACING = 88
local STAT_ICON_SIZE = 20
local STAT_ROW = 27
local MONEY_ROW = 53
local BAR_HEIGHT = 5
local DIVIDER_WIDTH = 1
local FULL_HEALTH = 100
local FULL_ARMOR = 100
local VITALS_ORDER = 10

local avatar
local shownMoney, shownText

local function avatarOf(ply)
	if IsValid(avatar) then return avatar end

	avatar = vgui.Create("AvatarImage")
	avatar:SetPaintedManually(true)
	avatar:SetPlayer(ply, AVATAR_RESOLUTION)

	return avatar
end

local function moneyText(ply)
	local currency = DarkRP.Services:Get("Currency")
	local money = Vars:Get(ply, "money")
	if not currency or not money then return nil end

	if money ~= shownMoney then
		shownMoney = money
		shownText = currency:Format(money)
	end

	return shownText
end

local function drawStat(icon, value, x, y, color)
	local size = UI:Scale(STAT_ICON_SIZE)

	UI:Icon(icon, x, y, size, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI:Text(value, "BodyBold", x + size + UI:Metric("gap"), y, UI.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawPortrait(ply, x, y, size)
	local panel = avatarOf(ply)

	panel:SetPos(x, y)
	panel:SetSize(size, size)
	panel:PaintManual()
end

local function drawVitals(ply, screenWidth, screenHeight)
	local colors = UI.colors
	local padding = UI:Metric("padding")
	local width, height = UI:Scale(CARD_WIDTH), UI:Scale(CARD_HEIGHT)
	local x, y = screenWidth - width - padding, screenHeight - height - padding
	local avatarSize = UI:Scale(AVATAR_SIZE)
	local textX = x + padding * 2 + avatarSize
	local statsX = x + width - UI:Scale(STATS_WIDTH)
	local barY = y + height - padding - UI:Scale(BAR_HEIGHT)
	local money = moneyText(ply)

	UI:Surface(x, y, width, height, colors.background)
	drawPortrait(ply, x + padding, y + padding, avatarSize)
	UI:Text(ply:Nick(), "BodyBold", textX, y + UI:Scale(NAME_OFFSET), colors.text)
	UI:Text(team.GetName(ply:Team()), "Small", textX, y + UI:Scale(JOB_OFFSET), team.GetColor(ply:Team()))
	UI:Rect(statsX, y + padding, UI:Scale(DIVIDER_WIDTH), height - padding * 2, colors.border)
	drawStat("heart", ply:Health(), statsX + padding, y + UI:Scale(STAT_ROW), colors.danger)
	drawStat("shield", ply:Armor(), statsX + padding + UI:Scale(STAT_SPACING), y + UI:Scale(STAT_ROW), colors.muted)

	if money then
		UI:Text(money, "BodyBold", statsX + padding, y + UI:Scale(MONEY_ROW), colors.money, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	UI:Bar(textX, barY, statsX - textX - padding, UI:Scale(BAR_HEIGHT), ply:Health() / math.max(ply:GetMaxHealth(), FULL_HEALTH), colors.accent)
	UI:Bar(statsX + padding, barY, x + width - statsX - padding * 2, UI:Scale(BAR_HEIGHT), ply:Armor() / FULL_ARMOR, colors.info)
end

function HUD:ReservedBottom()
	return UI:Scale(CARD_HEIGHT) + UI:Metric("gap")
end

HUD:Register("vitals", {
	order = VITALS_ORDER,
	shouldDraw = function(ply) return ply:Alive() end,
	draw = drawVitals,
})

MODULE:OnUnload(function()
	if not IsValid(avatar) then return end

	avatar:Remove()
end)
