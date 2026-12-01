local SWING_DELAY = 1

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + SWING_DELAY)
end
