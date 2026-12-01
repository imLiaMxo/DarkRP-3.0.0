local UI = DarkRP.UI

local L = DarkRP.L
local LABEL_RANGE = 300
local LABEL_RANGE_SQUARED = LABEL_RANGE * LABEL_RANGE
local LABEL_SCALE = 0.08
local LABEL_OFFSET = Vector(0, 0, 30)
local FLAT_ROLL = 90

local labelAngle = Angle(0, 0, FLAT_ROLL)

function ENT:Draw()
	self:DrawModel()

	if EyePos():DistToSqr(self:GetPos()) > LABEL_RANGE_SQUARED then return end

	local color = self:GetLocked() and UI.colors.danger or UI.colors.text

	labelAngle.y = EyeAngles().y - FLAT_ROLL

	cam.Start3D2D(self:GetPos() + LABEL_OFFSET, labelAngle, LABEL_SCALE)
		UI:ShadowText(L("inventory.container_label"), "Display", 0, 0, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	cam.End3D2D()
end
