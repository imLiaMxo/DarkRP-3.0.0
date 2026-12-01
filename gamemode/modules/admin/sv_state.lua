local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local Config = DarkRP.Config
local Util = DarkRP.Util
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local PlayerData = DarkRP.PlayerData
local NAME_LIMIT = 48
local REAPPLY_DELAY = 0
local HULL_MINS = Vector(-16, -16, 0)
local HULL_MAXS = Vector(16, 16, 72)

local SPOT_OFFSETS = {
	Vector(48, 0, 0),
	Vector(-48, 0, 0),
	Vector(0, 48, 0),
	Vector(0, -48, 0),
	Vector(48, 48, 0),
	Vector(-48, -48, 0),
	Vector(0, 0, 72),
}

local hullTrace = {mins = HULL_MINS, maxs = HULL_MAXS}

Admin.frozen = Admin.frozen or setmetatable({}, {__mode = "k"})
Admin.godded = Admin.godded or setmetatable({}, {__mode = "k"})
Admin.cloaked = Admin.cloaked or setmetatable({}, {__mode = "k"})
Admin.returnPositions = Admin.returnPositions or setmetatable({}, {__mode = "k"})

function Admin:IsFrozen(ply)
	return self.frozen[ply] == true
end

function Admin:SetFrozen(ply, frozen)
	self.frozen[ply] = frozen and true or nil
	ply:Freeze(frozen)
	Commands:Reply(ply, "warning", frozen and "admin.you_were_frozen" or "admin.you_were_unfrozen")
end

function Admin:HasGod(ply)
	return self.godded[ply] == true
end

function Admin:SetGod(ply, enabled)
	self.godded[ply] = enabled and true or nil

	if enabled then
		ply:GodEnable()
	else
		ply:GodDisable()
	end
end

function Admin:IsCloaked(ply)
	return self.cloaked[ply] == true
end

function Admin:ApplyCloak(ply)
	local hidden = self:IsCloaked(ply)
	local weapon = ply:GetActiveWeapon()

	ply:SetNoDraw(hidden)
	ply:DrawShadow(not hidden)

	if IsValid(weapon) then
		weapon:SetNoDraw(hidden)
	end
end

function Admin:SetCloaked(ply, cloaked)
	self.cloaked[ply] = cloaked and true or nil
	self:ApplyCloak(ply)
end

function Admin:HasNoclip(ply)
	return ply:GetMoveType() == MOVETYPE_NOCLIP
end

function Admin:SetNoclip(ply, enabled)
	ply:SetMoveType(enabled and MOVETYPE_NOCLIP or MOVETYPE_WALK)
end

function Admin:FindSpot(origin, ignore)
	for _, offset in ipairs(SPOT_OFFSETS) do
		local candidate = origin + offset

		hullTrace.start = candidate
		hullTrace.endpos = candidate
		hullTrace.filter = ignore

		if util.IsInWorld(candidate) and not util.TraceHull(hullTrace).Hit then return candidate end
	end

	return origin + SPOT_OFFSETS[#SPOT_OFFSETS]
end

function Admin:Teleport(ply, position)
	if ply:InVehicle() then
		ply:ExitVehicle()
	end

	self.returnPositions[ply] = ply:GetPos()
	ply:SetPos(position)
	ply:SetLocalVelocity(vector_origin)
end

function Admin:Return(ply)
	local position = self.returnPositions[ply]
	if not position then return false end

	self.returnPositions[ply] = nil
	ply:SetPos(position)
	ply:SetLocalVelocity(vector_origin)

	return true
end

function Admin:ForceName(ply, name)
	local cleaned = string.Trim(name)

	if cleaned == "" or #cleaned > NAME_LIMIT or not PlayerData:IsLoaded(ply) then return false end

	return PlayerData:ApplyName(ply, cleaned)
end

local function targetCommand(name, definition)
	local argument = {name = "target", type = "player", optional = definition.optionalTarget}
	local extra = definition.args or {}

	table.insert(extra, 1, argument)

	MODULE:Command(name, {
		description = definition.description,
		permission = definition.permission,
		playerOnly = definition.playerOnly,
		args = extra,
		run = function(actor, args)
			local target = args.target or actor

			if not IsValid(target) then
				Commands:Reply(actor, "error", "core.invalid_target")

				return
			end

			if not Permissions:CanTarget(actor, target) then
				Commands:Reply(actor, "error", "admin.outranked")

				return
			end

			local phrase, detail = definition.apply(actor, target, args)

			if not phrase then
				Commands:Reply(actor, "error", detail or "core.failed", target:Nick())

				return
			end

			Admin:Log(name, actor, target, detail and {detail = detail} or nil)
			Commands:Reply(actor, "success", phrase, target:Nick(), detail)
		end,
	})
end

local function toggle(getter, setter, onPhrase, offPhrase)
	return function(_, target)
		local enabled = not getter(Admin, target)

		setter(Admin, target, enabled)

		return enabled and onPhrase or offPhrase
	end
end

targetCommand("freeze", {
	description = "Stop a player from moving.",
	permission = "admin.freeze",
	apply = function(_, target)
		Admin:SetFrozen(target, true)

		return "admin.frozen"
	end,
})

targetCommand("unfreeze", {
	description = "Let a frozen player move again.",
	permission = "admin.freeze",
	apply = function(_, target)
		Admin:SetFrozen(target, false)

		return "admin.unfrozen"
	end,
})

targetCommand("slay", {
	description = "Kill a player.",
	permission = "admin.slay",
	apply = function(_, target)
		target:Kill()

		return "admin.slain"
	end,
})

targetCommand("goto", {
	description = "Teleport to a player.",
	permission = "admin.teleport",
	playerOnly = true,
	apply = function(actor, target)
		Admin:Teleport(actor, Admin:FindSpot(target:GetPos(), actor))

		return "admin.went_to"
	end,
})

targetCommand("bring", {
	description = "Teleport a player to you.",
	permission = "admin.teleport",
	playerOnly = true,
	apply = function(actor, target)
		Admin:Teleport(target, Admin:FindSpot(actor:GetPos(), target))

		return "admin.brought"
	end,
})

targetCommand("return", {
	description = "Send a player back to where they were before the last teleport.",
	permission = "admin.teleport",
	optionalTarget = true,
	apply = function(_, target)
		if not Admin:Return(target) then return nil, "admin.no_return" end

		return "admin.returned"
	end,
})

targetCommand("tp", {
	description = "Teleport a player, or yourself, to where you are looking.",
	permission = "admin.teleport",
	playerOnly = true,
	optionalTarget = true,
	apply = function(actor, target)
		local trace = Util.EyeTrace(actor, Config:Get("admin.inspectRange"))

		Admin:Teleport(target, Admin:FindSpot(trace.HitPos, target))

		return "admin.teleported"
	end,
})

targetCommand("noclip", {
	description = "Toggle noclip for a player or yourself.",
	permission = "admin.noclip",
	optionalTarget = true,
	apply = toggle(Admin.HasNoclip, Admin.SetNoclip, "admin.noclip_on", "admin.noclip_off"),
})

targetCommand("god", {
	description = "Toggle god mode for a player or yourself.",
	permission = "admin.god",
	optionalTarget = true,
	apply = toggle(Admin.HasGod, Admin.SetGod, "admin.god_on", "admin.god_off"),
})

targetCommand("cloak", {
	description = "Toggle invisibility for a player or yourself.",
	permission = "admin.cloak",
	optionalTarget = true,
	apply = toggle(Admin.IsCloaked, Admin.SetCloaked, "admin.cloak_on", "admin.cloak_off"),
})

targetCommand("setname", {
	description = "Force a roleplay name on a player.",
	permission = "admin.setname",
	args = {{name = "name", type = "text"}},
	apply = function(_, target, args)
		if not Admin:ForceName(target, args.name) then return nil, "admin.name_invalid" end

		return "admin.name_forced", args.name
	end,
})

local function reapplyState(ply)
	if not IsValid(ply) then return end

	if Admin:IsFrozen(ply) then
		ply:Freeze(true)
	end

	if Admin:HasGod(ply) then
		ply:GodEnable()
	end

	if Admin:IsCloaked(ply) then
		Admin:ApplyCloak(ply)
	end
end

local function blockWhileFrozen(ply)
	if Admin:IsFrozen(ply) then return false end
end

MODULE:Hook("PlayerSpawn", "reapply-staff-state", function(ply)
	local needsState = Admin:IsFrozen(ply) or Admin:HasGod(ply) or Admin:IsCloaked(ply)
	if not needsState then return end

	timer.Simple(REAPPLY_DELAY, function() reapplyState(ply) end)
end)

MODULE:Hook("PlayerSwitchWeapon", "cloak-new-weapon", function(ply, _, weapon)
	if not Admin:IsCloaked(ply) or not IsValid(weapon) then return end

	weapon:SetNoDraw(true)
end)

MODULE:Hook("CanPlayerSuicide", "frozen-cannot-suicide", blockWhileFrozen)
MODULE:Hook("PlayerSpawnObject", "frozen-cannot-spawn", blockWhileFrozen)
MODULE:Hook("PlayerNoClip", "frozen-cannot-noclip", blockWhileFrozen)
