local Police = DarkRP.Police

local UI = DarkRP.UI
local L = DarkRP.L
local Vars = DarkRP.Vars
local Util = DarkRP.Util
local ARREST_ANCHOR = 0.2
local LOCKDOWN_ANCHOR = 0.08
local HUD_ORDER = 30
local OVERHEAD_ORDER = 5

local function drawArrest(ply, width, height)
	local remaining = math.max((Vars:Get(ply, "releaseTime") or 0) - CurTime(), 0)
	local text = L("police.hud_arrested", Util.FormatDuration(remaining))

	UI:ShadowText(text, "Title", width / 2, height * ARREST_ANCHOR, UI.colors.warning, TEXT_ALIGN_CENTER)
end

local function drawLockdown(_, width, height)
	UI:ShadowText(L("police.hud_lockdown"), "Title", width / 2, height * LOCKDOWN_ANCHOR, UI.colors.danger, TEXT_ALIGN_CENTER)
end

local hud = DarkRP.Services:Get("HUD")

if hud then
	hud:Register("police-arrest", {
		order = HUD_ORDER,
		shouldDraw = function(ply) return Police:IsArrested(ply) end,
		draw = drawArrest,
	})

	hud:Register("police-lockdown", {
		order = HUD_ORDER,
		shouldDraw = function() return Police:IsLockdown() end,
		draw = drawLockdown,
	})

	hud:RegisterOverhead("wanted", {
		order = OVERHEAD_ORDER,
		text = function(target)
			if not Police:IsWanted(target) then return nil end

			return L("police.hud_wanted", Police:GetWantedReason(target)), UI.colors.danger
		end,
	})

	DarkRP.Modules:Get("police"):OnUnload(function()
		hud:Remove("police-arrest")
		hud:Remove("police-lockdown")
		hud:RemoveOverhead("wanted")
	end)
end
