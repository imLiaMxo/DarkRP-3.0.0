local MODULE = DarkRP.Modules:Get("property")
local Property = DarkRP.Property

local UI = DarkRP.UI
local L = DarkRP.L
local Util = DarkRP.Util
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local FOCUS_INTERVAL = 0.1
local LINE_HEIGHT = 24
local VERTICAL_ANCHOR = 0.58
local HUD_ORDER = 40

local focused

local function refreshFocus()
	local ply = LocalPlayer()

	if not IsValid(ply) then
		focused = nil

		return
	end

	local entity = Util.EyeTrace(ply, Config:Get("property.range")).Entity

	focused = Property:IsProperty(entity) and entity or nil
end

local function describe(entity)
	local lines = {}
	local title = Property:GetTitle(entity)
	local group = Property:GetGroupDefinition(Property:GetGroup(entity))
	local owner = Property:GetOwner(entity)
	local record = Property:GetRecord(entity)

	if title ~= "" then
		lines[#lines + 1] = {text = title, color = UI.colors.text, font = "Heading"}
	end

	if group then
		lines[#lines + 1] = {text = L("property.hud_group", L(group.name)), color = UI.colors.accentBright}
	elseif IsValid(owner) and record.coOwnerCount > 0 then
		lines[#lines + 1] = {text = L("property.hud_shared", owner:Nick(), record.coOwnerCount), color = UI.colors.muted}
	elseif IsValid(owner) then
		lines[#lines + 1] = {text = L("property.hud_owned", owner:Nick()), color = UI.colors.muted}
	elseif Property:IsUnownable(entity) then
		lines[#lines + 1] = {text = L("property.hud_unownable"), color = UI.colors.muted}
	else
		local price = Currency:Format(Property:GetPriceMinor(entity, LocalPlayer()))

		lines[#lines + 1] = {text = L("property.hud_for_sale", price), color = UI.colors.money}
	end

	return lines
end

local function draw(_, width, height)
	local lines = describe(focused)
	local lineHeight = UI:Scale(LINE_HEIGHT)
	local y = height * VERTICAL_ANCHOR

	for _, line in ipairs(lines) do
		UI:ShadowText(line.text, line.font or "Body", width / 2, y, line.color, TEXT_ALIGN_CENTER)
		y = y + lineHeight
	end
end

MODULE:Timer("refresh-focus", FOCUS_INTERVAL, 0, refreshFocus)

local hud = DarkRP.Services:Get("HUD")

if hud then
	hud:Register("property", {
		order = HUD_ORDER,
		shouldDraw = function() return IsValid(focused) end,
		draw = draw,
	})
end
