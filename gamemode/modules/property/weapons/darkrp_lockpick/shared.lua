SWEP.PrintName = "Lockpick"
SWEP.Author = "DarkRP"
SWEP.Instructions = "Primary: pick the lock of the door in front of you."
SWEP.Category = "DarkRP"
SWEP.Spawnable = false
SWEP.Slot = 5
SWEP.SlotPos = 1
SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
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

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "PickStart")
	self:NetworkVar("Float", 1, "PickEnd")
end

function SWEP:Initialize()
	self:SetHoldType("melee")
end

function SWEP:IsPicking()
	return self:GetPickEnd() > CurTime()
end

function SWEP:SecondaryAttack()
end
