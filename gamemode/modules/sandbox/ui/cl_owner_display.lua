local Ownership = DarkRP.Ownership

local Config = DarkRP.Config
local L = DarkRP.L
local IsValid = IsValid
local DISPLAY_ORDER = 300
local VERTICAL_OFFSET = 40
local BUILDING_TOOLS = {weapon_physgun = true, gmod_tool = true, weapon_physcannon = true}

local function isHoldingTool(ply)
	local weapon = ply:GetActiveWeapon()

	return IsValid(weapon) and BUILDING_TOOLS[weapon:GetClass()] == true
end

local function aimedEntity(ply)
	local range = Config:Get("sandbox.ownerDisplayRange")
	if range <= 0 then return nil end

	local entity = ply:GetEyeTrace().Entity

	if not IsValid(entity) or entity:IsPlayer() then return nil end
	if entity:GetPos():DistToSqr(ply:GetPos()) > range * range then return nil end

	return entity
end

local function drawOwner(ply, width, height)
	local UI = DarkRP.UI
	local entity = aimedEntity(ply)
	if not entity then return end

	local name = Ownership:GetOwnerName(entity)
	if not name then return end

	local label = L("sandbox.owner_label", name ~= "" and name or L("sandbox.owner_world"))

	UI:ShadowText(label, "Small", width / 2, height / 2 + UI:Scale(VERTICAL_OFFSET), UI.colors.muted, TEXT_ALIGN_CENTER)
end

local hud = DarkRP.Services:Get("HUD")

if hud and DarkRP.Services:Get("UI") then
	hud:Register("sandbox-owner", {
		order = DISPLAY_ORDER,
		shouldDraw = isHoldingTool,
		draw = drawOwner,
	})
end
