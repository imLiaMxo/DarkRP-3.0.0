local MODULE = DarkRP.Modules:Get("police")
local Police = DarkRP.Police

local Vars = DarkRP.Vars
local Events = DarkRP.Events
local Config = DarkRP.Config
local PlayerData = DarkRP.PlayerData
local L = DarkRP.L
local UNTIL_KEY = "arrest_until"
local REASON_KEY = "arrest_reason"
local MIN_DURATION = 1
local STRIP_DELAY = 0

local ARRESTED_QUERIES = {
	"CanPlayerPay",
	"CanPlayerBuy",
	"CanPlayerBuyDoor",
	"CanPlayerUseItem",
	"CanPlayerDropItem",
	"CanPlayerMoveItem",
	"CanPlayerCraft",
}

local function timerId(ply)
	return "release-" .. ply:SteamID64()
end

local function jail(ply)
	local position = Police:GetJailPosition()

	if ply:InVehicle() then
		ply:ExitVehicle()
	end

	if position then
		ply:SetPos(position)
	end

	if Config:Get("police.stripOnArrest") then
		Events:Emit("PlayerLosingWeapons", ply, "arrest")
		ply:StripWeapons()
	end
end

function Police:CanArrest(officer, target)
	if not IsValid(target) or not target:IsPlayer() then return false, "core.invalid_target" end
	if not self:IsOfficer(officer) then return false, "police.not_officer" end
	if self:IsArrested(target) then return false, "police.already_arrested" end

	if not self:MayArrest(officer, target) then
		local needsWanted = Config:Get("police.arrestRequiresWanted") and not self:IsWanted(target)

		return false, needsWanted and "police.not_wanted_arrest" or "police.cannot_arrest"
	end

	if not self:InRange(officer, target) then return false, "core.too_far" end

	local allowed, reason = Events:Query("CanPlayerArrest", officer, target)
	if allowed == false then return false, reason or "police.cannot_arrest" end

	return true
end

function Police:Arrest(target, officer, duration, reason)
	if self:IsArrested(target) then return false, "police.already_arrested" end

	local length = math.Clamp(duration or Config:Get("police.arrestTime"), MIN_DURATION, Config:Get("police.maxArrestTime"))
	local cause = reason and reason ~= "" and reason or L("police.default_reason")

	self:ClearWanted(target)
	Vars:Set(target, "arrested", true)
	Vars:Set(target, "releaseTime", CurTime() + length)
	PlayerData:Set(target, UNTIL_KEY, os.time() + length)
	PlayerData:Set(target, REASON_KEY, cause)
	jail(target)

	MODULE:Timer(timerId(target), length, 1, function()
		if not IsValid(target) then return end

		self:Release(target)
	end)

	Events:Emit("PlayerArrested", target, officer, length, cause)
	Events:Emit("Audit", "police", "arrest", {actor = officer, target = target, data = {duration = length, reason = cause}})

	return true, nil, length, cause
end

function Police:Release(target, officer)
	if not self:IsArrested(target) then return false, "police.not_arrested" end

	MODULE:RemoveTimer(timerId(target))
	Vars:Set(target, "arrested", false)
	Vars:Set(target, "releaseTime", nil)
	PlayerData:Set(target, UNTIL_KEY, nil)
	PlayerData:Set(target, REASON_KEY, nil)

	if target:Alive() then
		target:Spawn()
	end

	Events:Emit("PlayerReleased", target, officer)

	return true
end

function Police:Resume(ply)
	local remaining = PlayerData:Get(ply, UNTIL_KEY, 0) - os.time()
	if remaining <= 0 then return end

	self:Arrest(ply, nil, remaining, PlayerData:Get(ply, REASON_KEY))
end

MODULE:On("PlayerDataLoaded", "resume-arrest", function(ply)
	Police:Resume(ply)
end)

MODULE:On("PlayerDataUnloading", "pause-arrest", function(ply)
	MODULE:RemoveTimer(timerId(ply))
end)

MODULE:On("CanPlayerChangeJob", "block-arrested", function(ply)
	if Police:IsArrested(ply) then return false, "police.under_arrest" end
end)

MODULE:On("CanPlayerDropMoney", "block-arrested-drop", function(ply)
	if Police:IsArrested(ply) then return false, "police.under_arrest" end
end)

MODULE:On("CanPlayersTrade", "block-arrested-trade", function(first, second)
	if Police:IsArrested(first) or Police:IsArrested(second) then return false, "police.under_arrest" end
end)

MODULE:Hook("PlayerSpawn", "return-to-jail", function(ply)
	if not Police:IsArrested(ply) then return end

	timer.Simple(STRIP_DELAY, function()
		if not IsValid(ply) or not Police:IsArrested(ply) then return end

		jail(ply)
	end)
end)

MODULE:Hook("CanPlayerSuicide", "block-arrested-suicide", function(ply)
	if Police:IsArrested(ply) then return false end
end)

MODULE:Hook("PlayerCanPickupWeapon", "block-arrested-pickup", function(ply)
	if Police:IsArrested(ply) then return false end
end)

MODULE:Hook("PlayerSpawnProp", "block-arrested-props", function(ply)
	if Police:IsArrested(ply) then return false end
end)

MODULE:Hook("CanPlayerEnterVehicle", "block-arrested-vehicles", function(ply)
	if Police:IsArrested(ply) then return false end
end)

MODULE:On("CanPlayerReceiveSalary", "withhold-arrested-salary", function(ply)
	if Police:IsArrested(ply) then return false end
end)

local function refuseWhileArrested(ply)
	if Police:IsArrested(ply) then return false, "police.under_arrest" end
end

for _, query in ipairs(ARRESTED_QUERIES) do
	MODULE:On(query, "block-arrested", refuseWhileArrested)
end
