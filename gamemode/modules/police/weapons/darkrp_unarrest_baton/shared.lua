SWEP.PrintName = "Unarrest Baton"
SWEP.Author = "DarkRP"
SWEP.Instructions = "Primary: release the player in front of you."
SWEP.Category = "DarkRP"
SWEP.Spawnable = false
SWEP.Slot = 1
SWEP.SlotPos = 3
SWEP.ViewModel = "models/weapons/c_stunstick.mdl"
SWEP.WorldModel = "models/weapons/w_stunbaton.mdl"
SWEP.UseHands = true
SWEP.DrawAmmo = false
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
	self:SetHoldType("melee")
end

function SWEP:SecondaryAttack()
end
