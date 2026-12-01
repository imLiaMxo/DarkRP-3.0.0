local UI = DarkRP.UI

local L = DarkRP.L
local LABEL_RANGE = 350
local LABEL_RANGE_SQUARED = LABEL_RANGE * LABEL_RANGE
local LABEL_SCALE = 0.1
local LABEL_HEIGHT = Vector(0, 0, 30)
local FLAT_ROLL = 90

local labelAngle = Angle(0, 0, FLAT_ROLL)

function ENT:Draw()
	self:DrawModel()

	if EyePos():DistToSqr(self:GetPos()) > LABEL_RANGE_SQUARED then return end

	labelAngle.y = EyeAngles().y - FLAT_ROLL

	cam.Start3D2D(self:GetPos() + LABEL_HEIGHT, labelAngle, LABEL_SCALE)
		UI:ShadowText(L("market.shipment_label", self:GetLabel(), self:GetRemaining()), "Display", 0, 0, UI.colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	cam.End3D2D()
end
