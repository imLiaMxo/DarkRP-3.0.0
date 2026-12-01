local Police = DarkRP.Police

local Config = DarkRP.Config
local Util = DarkRP.Util
local SWING_DELAY = 1
local SWING_SOUND = "weapons/stunstick/stunstick_swing1.wav"

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	local target = Util.EyeTrace(owner, Config:Get("police.arrestRange")).Entity

	self:SetNextPrimaryFire(CurTime() + SWING_DELAY)
	self:SendWeaponAnim(ACT_VM_HITCENTER)
	owner:SetAnimation(PLAYER_ATTACK1)
	owner:EmitSound(SWING_SOUND)

	if not IsValid(target) or not target:IsPlayer() then return end

	Police:RequestRelease(owner, target)
end
