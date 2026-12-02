local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local Events = DarkRP.Events
local Vars = DarkRP.Vars
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local REAPPLY_DELAY = 0
local FORWARD = 1
local BACKWARD = -1
local FREE_ROAM = ""
local MODES = {OBS_MODE_IN_EYE, OBS_MODE_CHASE, OBS_MODE_ROAMING}

Admin.spectators = Admin.spectators or setmetatable({}, {__mode = "k"})

local function snapshot(ply)
	local weapons = {}
	local active = ply:GetActiveWeapon()

	for _, weapon in ipairs(ply:GetWeapons()) do
		weapons[#weapons + 1] = weapon:GetClass()
	end

	return {
		position = ply:GetPos(),
		angles = ply:EyeAngles(),
		health = ply:Health(),
		armor = ply:Armor(),
		moveType = ply:GetMoveType(),
		weapons = weapons,
		activeWeapon = IsValid(active) and active:GetClass() or nil,
		ammo = table.Copy(ply:GetAmmo()),
	}
end

local function restore(ply, saved)
	ply:SetPos(saved.position)
	ply:SetEyeAngles(saved.angles)
	ply:SetHealth(saved.health)
	ply:SetArmor(saved.armor)
	ply:SetMoveType(saved.moveType)
	ply:StripWeapons()

	for _, class in ipairs(saved.weapons) do
		ply:Give(class, true)
	end

	for ammoType, count in pairs(saved.ammo) do
		ply:SetAmmo(count, ammoType)
	end

	if saved.activeWeapon then
		ply:SelectWeapon(saved.activeWeapon)
	end
end

function Admin:IsSpectating(ply)
	return self.spectators[ply] ~= nil
end

function Admin:GetSpectateTarget(ply)
	local session = self.spectators[ply]
	local target = session and session.target

	return IsValid(target) and target or nil
end

function Admin:ApplySpectate(ply, session)
	local target = session.target
	local following = IsValid(target)

	ply:Spectate(following and session.mode or OBS_MODE_ROAMING)

	if following then
		ply:SpectateEntity(target)
	end

	Vars:Set(ply, "spectating", following and target:Nick() or FREE_ROAM)
end

function Admin:Spectate(ply, target)
	if target == ply then return false, "admin.spectate_self" end

	local session = self.spectators[ply]

	if not session then
		if not ply:Alive() then return false, "core.must_be_alive" end

		Events:Emit("PlayerLosingWeapons", ply, "spectate")
		session = {saved = snapshot(ply), mode = OBS_MODE_IN_EYE}
		self.spectators[ply] = session
		ply:StripWeapons()
	end

	session.target = target
	self:ApplySpectate(ply, session)
	Events:Emit("PlayerStartedSpectating", ply, target)

	return true
end

function Admin:StopSpectating(ply)
	local session = self.spectators[ply]
	if not session then return false end

	self.spectators[ply] = nil
	ply:UnSpectate()
	ply:Spawn()
	restore(ply, session.saved)
	Vars:Set(ply, "spectating", nil)
	Events:Emit("PlayerStoppedSpectating", ply)

	return true
end

function Admin:SpectateCandidates(ply)
	local candidates = {}

	for _, other in player.Iterator() do
		if other ~= ply and not self.spectators[other] and Permissions:CanTarget(ply, other) then
			candidates[#candidates + 1] = other
		end
	end

	return candidates
end

function Admin:CycleSpectateTarget(ply, direction)
	local session = self.spectators[ply]
	local candidates = self:SpectateCandidates(ply)

	if not session or #candidates == 0 then return false end

	local current = 0

	for index, candidate in ipairs(candidates) do
		if candidate == session.target then
			current = index
		end
	end

	session.target = candidates[(current - 1 + direction) % #candidates + 1]
	self:ApplySpectate(ply, session)
	self:Log("spectate", ply, session.target:SteamID64())

	return true
end

function Admin:CycleSpectateMode(ply)
	local session = self.spectators[ply]
	if not session then return false end

	local current = 1

	for index, mode in ipairs(MODES) do
		if mode == session.mode then
			current = index
		end
	end

	session.mode = MODES[current % #MODES + 1]
	self:ApplySpectate(ply, session)

	return true
end

function Admin:SpectatorsOf(target)
	local watching = {}

	for spectator, session in pairs(self.spectators) do
		if session.target == target and IsValid(spectator) then
			watching[#watching + 1] = spectator
		end
	end

	return watching
end

local function blockWhileSpectating(ply)
	if Admin.spectators[ply] then return false end
end

local KEY_ACTIONS = {
	[IN_ATTACK] = function(ply) Admin:CycleSpectateTarget(ply, FORWARD) end,
	[IN_ATTACK2] = function(ply) Admin:CycleSpectateTarget(ply, BACKWARD) end,
	[IN_JUMP] = function(ply) Admin:CycleSpectateMode(ply) end,
}

MODULE:Hook("KeyPress", "spectate-controls", function(ply, key)
	local action = KEY_ACTIONS[key]
	if not action or not Admin.spectators[ply] then return end

	action(ply)
end)

MODULE:Hook("PlayerDisconnected", "end-spectating", function(ply)
	Admin.spectators[ply] = nil

	for _, spectator in ipairs(Admin:SpectatorsOf(ply)) do
		Admin:StopSpectating(spectator)
		Commands:Reply(spectator, "warning", "admin.spectate_target_left")
	end
end)

MODULE:Hook("PlayerSpawn", "keep-spectating", function(ply)
	local session = Admin.spectators[ply]
	local watchers = Admin:SpectatorsOf(ply)

	if not session and #watchers == 0 then return end

	timer.Simple(REAPPLY_DELAY, function()
		if session and Admin.spectators[ply] == session then
			ply:StripWeapons()
			Admin:ApplySpectate(ply, session)
		end

		for _, spectator in ipairs(watchers) do
			local watching = Admin.spectators[spectator]

			if watching and IsValid(spectator) then
				Admin:ApplySpectate(spectator, watching)
			end
		end
	end)
end)

MODULE:Hook("PlayerUse", "spectators-cannot-use", blockWhileSpectating)
MODULE:Hook("PlayerSpawnObject", "spectators-cannot-spawn", blockWhileSpectating)
MODULE:Hook("CanPlayerSuicide", "spectators-cannot-suicide", blockWhileSpectating)
MODULE:Hook("PlayerCanPickupWeapon", "spectators-cannot-pickup-weapons", blockWhileSpectating)
MODULE:Hook("PlayerCanPickupItem", "spectators-cannot-pickup-items", blockWhileSpectating)
MODULE:Hook("CanPlayerEnterVehicle", "spectators-cannot-drive", blockWhileSpectating)
MODULE:Hook("PlayerNoClip", "spectators-cannot-noclip", blockWhileSpectating)

MODULE:On("CanPlayerChangeJob", "spectators-keep-job", function(ply)
	if not Admin.spectators[ply] then return end

	return false, "admin.spectating_blocked"
end)

MODULE:On("CanPlayerSpawn", "spectators-cannot-spawn-things", function(ply)
	if not Admin.spectators[ply] then return end

	return false, "admin.spectating_blocked"
end)

MODULE:On("CanPlayerInteract", "spectators-cannot-interact", function(ply)
	if not Admin.spectators[ply] then return end

	return false, "admin.spectating_blocked"
end)

MODULE:Command("spectate", {
	description = "Watch a player, or roam freely when no player is given.",
	permission = "admin.spectate",
	playerOnly = true,
	args = {{name = "target", type = "player", optional = true}},
	run = function(actor, args)
		local target = args.target

		if target and not Permissions:CanTarget(actor, target) then
			Commands:Reply(actor, "error", "admin.outranked")

			return
		end

		local ok, problem = Admin:Spectate(actor, target)

		if not ok then
			Commands:Reply(actor, "error", problem)

			return
		end

		Admin:Log("spectate", actor, target)

		if target then
			Commands:Reply(actor, "info", "admin.spectating", target:Nick())
		else
			Commands:Reply(actor, "info", "admin.spectating_free")
		end
	end,
})

MODULE:Command("unspectate", {
	description = "Stop spectating and return to where you were.",
	playerOnly = true,
	run = function(actor)
		if not Admin:StopSpectating(actor) then
			Commands:Reply(actor, "error", "admin.not_spectating")

			return
		end

		Admin:Log("unspectate", actor)
		Commands:Reply(actor, "info", "admin.spectate_stopped")
	end,
})

MODULE:OnUnload(function()
	for spectator in pairs(Admin.spectators) do
		if IsValid(spectator) then
			Admin:StopSpectating(spectator)
		end
	end
end)
