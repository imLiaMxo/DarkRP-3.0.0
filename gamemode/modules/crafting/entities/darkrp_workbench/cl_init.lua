local UI = DarkRP.UI

local L = DarkRP.L
local LABEL_RANGE = 350
local LABEL_RANGE_SQUARED = LABEL_RANGE * LABEL_RANGE
local LABEL_SCALE = 0.09
local LABEL_OFFSET = Vector(0, 0, 40)
local FLAT_ROLL = 90

local labelAngle = Angle(0, 0, FLAT_ROLL)

function ENT:Draw()
	self:DrawModel()

	if EyePos():DistToSqr(self:GetPos()) > LABEL_RANGE_SQUARED then return end

	labelAngle.y = EyeAngles().y - FLAT_ROLL

	cam.Start3D2D(self:GetPos() + LABEL_OFFSET, labelAngle, LABEL_SCALE)
		UI:ShadowText(L("crafting.workbench_label"), "Display", 0, 0, UI.colors.accentBright, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	cam.End3D2D()
end
