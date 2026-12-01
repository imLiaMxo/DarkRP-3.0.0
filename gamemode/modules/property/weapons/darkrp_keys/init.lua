local Property = DarkRP.Property

local Config = DarkRP.Config

function SWEP:Delay()
	local readyAt = CurTime() + Config:Get("property.knockCooldown")

	self:SetNextPrimaryFire(readyAt)
	self:SetNextSecondaryFire(readyAt)
end

function SWEP:PrimaryAttack()
	self:Delay()
	Property:UseKeys(self:GetOwner(), true)
end

function SWEP:SecondaryAttack()
	self:Delay()
	Property:UseKeys(self:GetOwner(), false)
end
