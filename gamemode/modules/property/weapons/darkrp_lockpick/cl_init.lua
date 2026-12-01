local UI = DarkRP.UI

local BAR_WIDTH = 260
local BAR_HEIGHT = 12
local BAR_ANCHOR = 0.62
local ATTEMPT_DELAY = 1
local MIN_DURATION = 0.01

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + ATTEMPT_DELAY)
end

function SWEP:DrawHUD()
	if not self:IsPicking() then return end

	local started, finishes = self:GetPickStart(), self:GetPickEnd()
	local fraction = (CurTime() - started) / math.max(finishes - started, MIN_DURATION)
	local screenWidth, screenHeight = UI:ScreenSize()
	local width, height = UI:Scale(BAR_WIDTH), UI:Scale(BAR_HEIGHT)

	UI:Bar((screenWidth - width) / 2, screenHeight * BAR_ANCHOR, width, height, fraction, UI.colors.accent, UI.colors.background)
end
