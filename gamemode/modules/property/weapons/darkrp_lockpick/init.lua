local Property = DarkRP.Property

local Events = DarkRP.Events
local Config = DarkRP.Config
local Controller = DarkRP.Controller
local Util = DarkRP.Util
local Commands = DarkRP.Commands
local ATTEMPT_DELAY = 1
local CHECK_INTERVAL = 0.2
local PICK_SOUND = "weapons/357/357_reload4.wav"
local PERCENT = 100

function SWEP:Target()
	local door = Util.EyeTrace(self:GetOwner(), Config:Get("property.range")).Entity

	if not Property:IsProperty(door) then return nil end

	return door
end

function SWEP:Stop()
	self.pickTarget = nil
	self:SetPickStart(0)
	self:SetPickEnd(0)
	Controller:Unregister(self)
end

function SWEP:Finish(door)
	local owner = self:GetOwner()
	local succeeded = math.random(PERCENT) <= Config:Get("property.lockpickChance")

	self:Stop()

	if not succeeded then
		Commands:Reply(owner, "warning", "property.lockpick_failed")
		Events:Emit("PlayerFailedLockpick", owner, door)

		return
	end

	Property:Open(door)
	Events:Emit("PlayerLockpicked", owner, door)
	Events:Emit("Audit", "property", "lockpicked", {actor = owner, target = door:GetClass(), data = {door = door:MapCreationID()}})
end

function SWEP:Progress()
	local owner = self:GetOwner()
	local door = self.pickTarget
	local interrupted = not IsValid(owner) or not owner:Alive() or owner:GetActiveWeapon() ~= self or self:Target() ~= door

	if interrupted then
		self:Stop()

		return
	end

	owner:EmitSound(PICK_SOUND)

	if CurTime() < self:GetPickEnd() then return end

	self:Finish(door)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + ATTEMPT_DELAY)

	if self:IsPicking() then return end

	local owner = self:GetOwner()
	local door = self:Target()
	if not door then return end

	local allowed, reason = Events:Query("CanPlayerLockpick", owner, door)

	if allowed == false then
		Commands:Reply(owner, "error", reason or "core.failed")

		return
	end

	self.pickTarget = door
	self:SetPickStart(CurTime())
	self:SetPickEnd(CurTime() + Config:Get("property.lockpickTime"))
	Controller:Register(self, CHECK_INTERVAL, function(weapon) weapon:Progress() end)
	Events:Emit("PlayerStartedLockpick", owner, door)
end

function SWEP:Holster()
	self:Stop()

	return true
end

function SWEP:OnRemove()
	Controller:Unregister(self)
end
