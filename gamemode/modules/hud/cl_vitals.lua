local MODULE = DarkRP.Modules:Get("hud")
local HUD = DarkRP.HUD

local UI = DarkRP.UI
local L = DarkRP.L
local Vars = DarkRP.Vars
local Services = DarkRP.Services
local team = team
local math = math
local IsValid = IsValid
local PANEL_WIDTH = 300
local PANEL_PADDING = 14
local AVATAR_SIZE = 36
local AVATAR_RESOLUTION = 64
local SECTION_GAP = 12
local ROW_HEIGHT = 16
local ROW_GAP = 8
local ROW_COUNT = 2
local BAR_HEIGHT = 6
local BAR_SPEED = 8
local ICON_SIZE = 14
local ICON_GAP = 10
local VALUE_WIDTH = 34
local MONEY_HEIGHT = 30
local MONEY_ICON = 18
local MONEY_GAP = 10
local NAME_NUDGE = 1
local FULL_HEALTH = 100
local FULL_ARMOR = 100
local VITALS_ORDER = 10

local ROWS = {
	{icon = "heart", color = "danger", shown = 1, value = function(ply) return ply:Health(), math.max(ply:GetMaxHealth(), FULL_HEALTH) end},
	{icon = "shield", color = "info", shown = 0, value = function(ply) return ply:Armor(), FULL_ARMOR end},
}

local avatar
local shownMoney, moneyLabel
local shownJob, salaryLabel
local salaryCaption

local function avatarOf(ply)
	if IsValid(avatar) then return avatar end

	avatar = vgui.Create("AvatarImage")
	avatar:SetPaintedManually(true)
	avatar:SetPlayer(ply, AVATAR_RESOLUTION)

	return avatar
end

local function moneyText(ply)
	local currency = Services:Get("Currency")
	local money = Vars:Get(ply, "money")
	if not currency or not money then return nil end

	if money ~= shownMoney then
		shownMoney = money
		moneyLabel = currency:Format(money)
	end

	return moneyLabel
end

local function salaryText(ply)
	local jobs, currency = Services:Get("Jobs"), Services:Get("Currency")
	if not jobs or not currency then return nil end

	local job = jobs:Of(ply)
	if not job or not job.salary then return nil end

	if job ~= shownJob then
		shownJob = job
		salaryLabel = currency:FormatMajor(job.salary)
		salaryCaption = string.upper(L("hud.salary"))
	end

	return salaryLabel
end

local function panelHeight()
	local rows = ROW_COUNT * UI:Scale(ROW_HEIGHT) + (ROW_COUNT - 1) * UI:Scale(ROW_GAP)

	return UI:Scale(PANEL_PADDING) * 2 + UI:Scale(AVATAR_SIZE) + UI:Scale(SECTION_GAP) * 3 + rows + UI:Scale(MONEY_HEIGHT)
end

local function drawHeader(ply, x, y)
	local size = UI:Scale(AVATAR_SIZE)
	local panel = avatarOf(ply)
	local middle = y + size / 2 + UI:Scale(NAME_NUDGE)
	local textX = x + size + UI:Scale(ICON_GAP)

	panel:SetPos(x, y)
	panel:SetSize(size, size)
	panel:PaintManual()
	UI:Text(ply:Nick(), "BodyBold", textX, middle, UI.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	UI:Text(team.GetName(ply:Team()), "Small", textX, middle, team.GetColor(ply:Team()), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local function drawRow(ply, row, x, y, width)
	local colors = UI.colors
	local value, maximum = row.value(ply)
	local middle = y + UI:Scale(ROW_HEIGHT) / 2
	local iconSize = UI:Scale(ICON_SIZE)
	local barX = x + iconSize + UI:Scale(ICON_GAP)
	local barHeight = UI:Scale(BAR_HEIGHT)

	row.shown = UI:Approach(row.shown, math.Clamp(value / maximum, 0, 1), BAR_SPEED)
	UI:Icon(row.icon, x, middle, iconSize, colors[row.color], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI:Bar(barX, math.Round(middle - barHeight / 2), x + width - UI:Scale(VALUE_WIDTH) - barX, barHeight, row.shown, colors[row.color], colors.raised)
	UI:Text(math.max(value, 0), "Section", x + width, middle, colors.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function drawMoney(ply, x, y, width)
	local colors = UI.colors
	local middle = y + UI:Scale(MONEY_HEIGHT) / 2
	local iconSize = UI:Scale(MONEY_ICON)
	local money, salary = moneyText(ply), salaryText(ply)

	UI:Icon("wallet", x, middle, iconSize, colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if money then
		UI:Text(money, "Heading", x + iconSize + UI:Scale(MONEY_GAP), middle, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if not salary then return end

	UI:Caption(salaryCaption, x + width, middle, colors.faint, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	UI:Text(salary, "Small", x + width, middle, colors.money, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end

function HUD:VitalsBounds()
	local _, screenHeight = UI:ScreenSize()
	local margin = UI:Metric("padding")
	local height = panelHeight()

	return margin, screenHeight - height - margin, UI:Scale(PANEL_WIDTH), height
end

local function drawVitals(ply)
	local x, y, width, height = HUD:VitalsBounds()
	local padding, gap = UI:Scale(PANEL_PADDING), UI:Scale(SECTION_GAP)
	local innerX, innerWidth = x + padding, width - padding * 2
	local cursor = y + padding

	UI:Surface(x, y, width, height, UI.colors.background)
	drawHeader(ply, innerX, cursor)
	cursor = cursor + UI:Scale(AVATAR_SIZE) + gap

	for _, row in ipairs(ROWS) do
		drawRow(ply, row, innerX, cursor, innerWidth)
		cursor = cursor + UI:Scale(ROW_HEIGHT) + UI:Scale(ROW_GAP)
	end

	cursor = cursor - UI:Scale(ROW_GAP) + gap
	UI:Hairline(innerX, cursor, innerWidth)
	drawMoney(ply, innerX, cursor + gap, innerWidth)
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
