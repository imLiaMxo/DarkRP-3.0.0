SWEP.PrintName = "Battering Ram"
SWEP.Author = "DarkRP"
SWEP.Instructions = "Primary: break down the door in front of you."
SWEP.Category = "DarkRP"
SWEP.Spawnable = false
SWEP.Slot = 4
SWEP.SlotPos = 1
SWEP.ViewModel = "models/weapons/c_rpg.mdl"
SWEP.WorldModel = "models/weapons/w_rocket_launcher.mdl"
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
	self:SetHoldType("rpg")
end

function SWEP:SecondaryAttack()
end
