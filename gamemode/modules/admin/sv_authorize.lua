local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local Config = DarkRP.Config
local Lang = DarkRP.Lang
local Util = DarkRP.Util
local Commands = DarkRP.Commands
local Permissions = DarkRP.Permissions
local PlayerData = DarkRP.PlayerData
local PERMANENT = 0
local DATE_FORMAT = "%Y-%m-%d %H:%M"

local LIFT_NODES = {ban = "admin.unban", mute = "admin.mute", gag = "admin.gag"}
local TIMED_KINDS = {ban = true, mute = true, gag = true}

function Admin:NameOf(steamId)
	local ply = PlayerData:GetOnline(steamId)

	return ply and ply:Nick() or steamId
end

function Admin:ActorName(actor)
	if actor == self.CONSOLE_ACTOR then return Lang:Get("admin.actor_console") end
	if actor == self.SYSTEM_ACTOR or actor == nil then return Lang:Get("admin.actor_system") end

	return self:NameOf(actor)
end

function Admin:TargetWeight(steamId, callback)
	local ply = PlayerData:GetOnline(steamId)

	if ply then
		callback(Permissions:GetWeight(ply))

		return
	end

	Permissions:Describe(steamId, function(record)
		local weight, now = 0, os.time()

		for groupId, expires in pairs(record.groups) do
			local group = Permissions:GetGroup(groupId)
			local active = expires == PERMANENT or expires > now

			if group and active then
				weight = math.max(weight, group.weight)
			end
		end

		callback(weight)
	end)
end

function Admin:CanTarget(actor, target, callback)
	local steamId = Util.SteamId64(target)

	if not IsValid(actor) or actor:SteamID64() == steamId then
		callback(true)

		return
	end

	self:TargetWeight(steamId, function(weight)
		local own = Permissions:GetWeight(actor)

		callback(own > weight or (own == weight and Config:Get("permissions.equalRankTargeting")))
	end)
end

function Admin:BanLengthProblem(actor, duration)
	if not IsValid(actor) or Permissions:Has(actor, "admin.ban.permanent") then return nil end

	local limit = Config:Get("admin.maxTemporaryBan")

	if duration <= 0 or duration > limit then return "admin.ban_too_long", Util.FormatDuration(limit) end
end

function Admin:Recipients()
	local audience = Config:Get("admin.announce")
	local recipients = {}

	if audience == "none" then return recipients end

	for _, ply in player.Iterator() do
		if audience == "everyone" or Permissions:Has(ply, "admin.notify") then
			recipients[#recipients + 1] = ply
		end
	end

	return recipients
end

function Admin:AnnouncePunishment(punishment, actor)
	local target = self:NameOf(punishment.steamId)
	local actorName = IsValid(actor) and actor:Nick() or self:ActorName(self:ActorId(actor))
	local arguments = {target, punishment.reason}

	if TIMED_KINDS[punishment.kind] then
		arguments = {target, self:DurationText(punishment), punishment.reason}
	end

	Commands:Reply(actor, "success", "admin.done_" .. punishment.kind, unpack(arguments))

	for _, ply in ipairs(self:Recipients()) do
		if ply ~= actor then
			Commands:Reply(ply, "info", "admin.announce_" .. punishment.kind, actorName, unpack(arguments))
		end
	end
end

function Admin:Moderate(actor, target, kind, duration, reason)
	local steamId = Util.SteamId64(target)

	self:CanTarget(actor, steamId, function(allowed)
		if not allowed then
			Commands:Reply(actor, "error", "admin.outranked")

			return
		end

		local ok, problem, punishment = self:Punish(steamId, kind, {duration = duration, reason = reason, actor = actor})

		if not ok then
			Commands:Reply(actor, "error", problem)

			return
		end

		self:AnnouncePunishment(punishment, actor)
	end)
end

function Admin:StateOf(punishment)
	if punishment.revokedAt ~= 0 then return "admin.state_revoked" end
	if self:IsActive(punishment) then return "admin.state_active" end

	return "admin.state_expired"
end

local function timedCommand(kind, description)
	MODULE:Command(kind, {
		description = description,
		permission = "admin." .. kind,
		args = {
			{name = "target", type = "steamid"},
			{name = "duration", type = "duration"},
			{name = "reason", type = "text", optional = true},
		},
		run = function(actor, args)
			local problem, detail

			if kind == "ban" then
				problem, detail = Admin:BanLengthProblem(actor, args.duration)
			end

			if problem then
				Commands:Reply(actor, "error", problem, detail)

				return
			end

			Admin:Moderate(actor, args.target, kind, args.duration, args.reason)
		end,
	})
end

local function liftCommand(name, kind, description)
	MODULE:Command(name, {
		description = description,
		permission = LIFT_NODES[kind],
		args = {{name = "target", type = "steamid"}},
		run = function(actor, args)
			Admin:Lift(args.target, kind, actor, function(count)
				local targetName = Admin:NameOf(args.target)

				if count == 0 then
					Commands:Reply(actor, "error", "admin.nothing_to_lift", targetName)

					return
				end

				Commands:Reply(actor, "success", "admin.lifted_" .. kind, targetName)
			end)
		end,
	})
end

timedCommand("ban", "Ban a player. A duration of 0 is permanent.")
timedCommand("mute", "Stop a player from using text chat. A duration of 0 lasts until lifted.")
timedCommand("gag", "Stop a player from using voice chat. A duration of 0 lasts until lifted.")
liftCommand("unban", "ban", "Lift every active ban on a player.")
liftCommand("unmute", "mute", "Let a muted player use text chat again.")
liftCommand("ungag", "gag", "Let a gagged player use voice chat again.")

MODULE:Command("warn", {
	description = "Give a player a formal warning.",
	permission = "admin.warn",
	args = {{name = "target", type = "steamid"}, {name = "reason", type = "text", optional = true}},
	run = function(actor, args)
		Admin:Moderate(actor, args.target, "warn", nil, args.reason)
	end,
})

MODULE:Command("kick", {
	description = "Kick a player from the server.",
	permission = "admin.kick",
	args = {{name = "target", type = "player"}, {name = "reason", type = "text", optional = true}},
	run = function(actor, args)
		Admin:Moderate(actor, args.target, "kick", nil, args.reason)
	end,
})

MODULE:Command("pardon", {
	description = "Lift a single punishment by its id.",
	permission = "admin.unban",
	args = {{name = "id", type = "integer", min = 1}},
	run = function(actor, args)
		Admin:Revoke(args.id, actor, function(ok, problem)
			if not ok then
				Commands:Reply(actor, "error", problem)

				return
			end

			Commands:Reply(actor, "success", "admin.revoked", Util.FormatId(args.id))
		end)
	end,
})

MODULE:Command("history", {
	description = "List the punishments a player has received.",
	permission = "admin.history",
	args = {{name = "target", type = "steamid"}},
	run = function(actor, args)
		Admin:History(args.target, function(punishments)
			local name = Admin:NameOf(args.target)

			if #punishments == 0 then
				Commands:Reply(actor, "info", "admin.history_empty", name)

				return
			end

			Commands:Reply(actor, "info", "admin.history_header", name, #punishments)

			for _, punishment in ipairs(punishments) do
				Commands:Reply(
					actor,
					"info",
					"admin.history_line",
					Util.FormatId(punishment.id),
					punishment.kind,
					Lang:Get(Admin:StateOf(punishment)),
					punishment.reason,
					Admin:ActorName(punishment.actor),
					os.date(DATE_FORMAT, punishment.createdAt)
				)
			end
		end)
	end,
})
