local Ownership = DarkRP.Ownership

local Config = DarkRP.Config
local L = DarkRP.L
local IsValid = IsValid
local DISPLAY_ORDER = 300
local VERTICAL_OFFSET = 34
local PILL_HEIGHT = 26
local PILL_PADDING = 10
local ICON_SIZE = 12
local ICON_GAP = 6
local TOOL_ACTIONS = {weapon_physgun = "physgun", gmod_tool = "tool", weapon_physcannon = "gravgun"}

local shown = {name = false, label = "", width = 0}

local function heldAction(ply)
	local weapon = ply:GetActiveWeapon()

	return IsValid(weapon) and TOOL_ACTIONS[weapon:GetClass()] or nil
end

local function aimedEntity(ply)
	local range = Config:Get("dpp.ownerDisplayRange")
	if range <= 0 then return nil end

	local entity = ply:GetEyeTrace().Entity

	if not IsValid(entity) or entity:IsPlayer() then return nil end
	if entity:GetPos():DistToSqr(ply:GetPos()) > range * range then return nil end

	return entity
end

local function labelFor(UI, name)
	if shown.name ~= name then
		shown.name = name
		shown.label = L("dpp.owner_label", name ~= "" and name or L("dpp.owner_world"))
		shown.width = UI:TextSize(shown.label, "Small")
	end

	return shown.label, shown.width
end

local function drawOwner(ply, width, height)
	local UI = DarkRP.UI
	local entity = aimedEntity(ply)
	if not entity then return end

	local name = Ownership:GetOwnerName(entity)
	if not name then return end

	local colors = UI.colors
	local allowed = Ownership:CanTouch(entity, heldAction(ply))
	local label, labelWidth = labelFor(UI, name)
	local padding, iconSize = UI:Scale(PILL_PADDING), UI:Scale(ICON_SIZE)
	local pillWidth = padding * 2 + iconSize + UI:Scale(ICON_GAP) + labelWidth
	local pillHeight = UI:Scale(PILL_HEIGHT)
	local x, y = (width - pillWidth) / 2, height / 2 + UI:Scale(VERTICAL_OFFSET)
	local tint = allowed and colors.success or colors.danger

	UI:Card(x, y, pillWidth, pillHeight, colors.background, colors.border, pillHeight / 2)
	UI:Icon(allowed and "unlock" or "lock", x + padding, y + pillHeight / 2, iconSize, tint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI:Text(label, "Small", x + padding + iconSize + UI:Scale(ICON_GAP), y + pillHeight / 2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local hud = DarkRP.Services:Get("HUD")

if hud and DarkRP.Services:Get("UI") then
	hud:Register("dpp-owner", {
		order = DISPLAY_ORDER,
		shouldDraw = function(ply) return heldAction(ply) ~= nil end,
		draw = drawOwner,
	})

	DarkRP.Modules:Get("dpp"):OnUnload(function()
		hud:Remove("dpp-owner")
	end)
end
