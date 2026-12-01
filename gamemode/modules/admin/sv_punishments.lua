local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local Database = DarkRP.Database
local Events = DarkRP.Events
local Config = DarkRP.Config
local Lang = DarkRP.Lang
local Util = DarkRP.Util
local Permissions = DarkRP.Permissions
local PlayerData = DarkRP.PlayerData
local TABLE_NAME = "darkrp_punishments"
local PERMANENT = 0
local NOT_REVOKED = 0
local HISTORY_LIMIT = 100
local CONSOLE_ACTOR = "console"
local SYSTEM_ACTOR = "system"
local ACTIVE_CLAUSE = "revoked_at = 0 AND (expires_at = 0 OR expires_at > ?)"
local EMPTY = {}

local KIND_EVENTS = {
	warn = "PlayerWarned",
	kick = "PlayerKicked",
	ban = "PlayerBanned",
	mute = "PlayerMuted",
	gag = "PlayerGagged",
}

Admin.TABLE_NAME = TABLE_NAME
Admin.ACTIVE_CLAUSE = ACTIVE_CLAUSE
Admin.CONSOLE_ACTOR = CONSOLE_ACTOR
Admin.SYSTEM_ACTOR = SYSTEM_ACTOR
Admin.bans = Admin.bans or {}
Admin.restrictions = Admin.restrictions or {}

MODULE:Table(TABLE_NAME, {
	columns = {
		{"id", "bigint"},
		{"steamid", "steamid"},
		{"kind", "string", length = 16},
		{"reason", "string", length = 255},
		{"actor", "string", length = 32, nullable = true},
		{"created_at", "time"},
		{"expires_at", "time"},
		{"revoked_at", "time"},
		{"revoked_by", "string", length = 32, nullable = true},
	},
	primary = {"id"},
	indexes = {{"steamid"}, {"kind", "expires_at"}},
})

function Admin:ActorId(actor)
	if actor == nil then return SYSTEM_ACTOR end
	if isstring(actor) then return actor end
	if not IsValid(actor) then return CONSOLE_ACTOR end

	return actor:SteamID64()
end

function Admin:FromRow(row)
	return {
		id = row.id,
		steamId = row.steamid,
		kind = row.kind,
		reason = row.reason,
		actor = row.actor,
		createdAt = row.created_at,
		expiresAt = row.expires_at,
		revokedAt = row.revoked_at,
		revokedBy = row.revoked_by,
	}
end

function Admin:Save(punishment)
	Database:QueueUpsert(TABLE_NAME, {
		id = punishment.id,
		steamid = punishment.steamId,
		kind = punishment.kind,
		reason = punishment.reason,
		actor = punishment.actor,
		created_at = punishment.createdAt,
		expires_at = punishment.expiresAt,
		revoked_at = punishment.revokedAt,
		revoked_by = punishment.revokedBy,
	})
end

function Admin:IsActive(punishment, now)
	if punishment.revokedAt ~= NOT_REVOKED then return false end

	return punishment.expiresAt == PERMANENT or punishment.expiresAt > (now or os.time())
end

function Admin:IsPermanent(punishment)
	return punishment.expiresAt == PERMANENT
end

function Admin:Stronger(current, candidate)
	if not current then return candidate end
	if current.expiresAt == PERMANENT then return current end
	if candidate.expiresAt == PERMANENT or candidate.expiresAt > current.expiresAt then return candidate end

	return current
end

function Admin:ExpiryFor(kind, duration, now)
	if kind == "kick" then return now end

	if kind == "warn" then
		duration = Config:Get("admin.warnLifetime")
	end

	if not duration or duration <= 0 then return PERMANENT end

	return now + math.floor(duration)
end

function Admin:DurationText(punishment)
	if punishment.expiresAt == PERMANENT then return Lang:Get("admin.permanent") end

	local remaining = math.max(punishment.expiresAt - os.time(), 0)

	return Lang:Get("admin.for_duration", Util.FormatDuration(remaining))
end

function Admin:CleanReason(text)
	local reason = string.Trim(string.sub(text or "", 1, self.REASON_LENGTH))

	if reason ~= "" then return reason end
	if Config:Get("admin.requireReason") then return nil end

	return Lang:Get("admin.no_reason")
end

function Admin:Log(action, actor, target, data)
	Events:Emit("Audit", "admin", action, {actor = actor, target = target, data = data})
end

function Admin:Punish(target, kind, options)
	options = options or EMPTY

	local steamId = Util.SteamId64(target)
	local reason = self:CleanReason(options.reason)

	if not steamId then return false, "core.invalid_target" end
	if not self.KIND_SET[kind] then return false, "admin.unknown_kind" end
	if not reason then return false, "admin.reason_required" end

	local now = os.time()

	local punishment = {
		id = Database:NextId(),
		steamId = steamId,
		kind = kind,
		reason = reason,
		actor = self:ActorId(options.actor),
		createdAt = now,
		expiresAt = self:ExpiryFor(kind, options.duration, now),
		revokedAt = NOT_REVOKED,
	}

	local allowed, why = Events:Query("CanPunishPlayer", punishment, options.actor)
	if allowed == false then return false, why or "core.failed" end

	local ply = PlayerData:GetOnline(steamId)

	self:Save(punishment)

	self:Log(kind, options.actor == nil and SYSTEM_ACTOR or options.actor, steamId, {
		id = Util.FormatId(punishment.id),
		reason = reason,
		expires = punishment.expiresAt,
	})

	Events:Emit("PlayerPunished", punishment, ply)
	Events:Emit(KIND_EVENTS[kind], punishment, ply)
	self:Enforce(punishment, ply)

	return true, nil, punishment
end

function Admin:Canonical(punishment)
	local ban = self.bans[punishment.steamId]

	if ban and ban.id == punishment.id then return ban end

	local held = (self.restrictions[punishment.steamId] or EMPTY)[punishment.kind]

	if held and held.id == punishment.id then return held end

	return punishment
end

function Admin:Find(id, callback)
	Database:Flush(function()
		Database:First(TABLE_NAME, {where = {id = id}}, function(row)
			callback(row and self:Canonical(self:FromRow(row)))
		end, function() callback(nil) end)
	end)
end

function Admin:ApplyRevocation(punishment, actor)
	punishment.revokedAt = os.time()
	punishment.revokedBy = self:ActorId(actor)
	self:Save(punishment)
	self:Release(punishment)
	self:Log("revoke", actor, punishment.steamId, {id = Util.FormatId(punishment.id), kind = punishment.kind})
	Events:Emit("PunishmentRevoked", punishment, actor)
end

function Admin:CanLift(actor, punishment, callback)
	if not IsValid(actor) then
		callback(true)

		return
	end

	local own = actor:SteamID64()
	local onSelf = own == punishment.steamId
	local issuer = Util.SteamId64(punishment.actor)

	if not issuer or issuer == own then
		callback(not onSelf)

		return
	end

	Permissions:WeightOf(issuer, function(weight)
		if not IsValid(actor) or weight == nil then
			callback(false)

			return
		end

		local rank = Permissions:GetWeight(actor)

		callback(rank > weight or (rank == weight and not onSelf))
	end)
end

function Admin:Revoke(id, actor, callback)
	callback = callback or function() end

	self:Find(id, function(punishment)
		if not punishment then
			callback(false, "admin.unknown_punishment")

			return
		end

		if punishment.revokedAt ~= NOT_REVOKED then
			callback(false, "admin.already_revoked")

			return
		end

		self:CanLift(actor, punishment, function(allowed)
			if not allowed then
				callback(false, "admin.outranked")

				return
			end

			self:ApplyRevocation(punishment, actor)
			callback(true, nil, punishment)
		end)
	end)
end

function Admin:SelectActive(steamId, kind, callback)
	local where = {"steamid = ? AND " .. ACTIVE_CLAUSE, steamId, os.time()}

	if kind then
		where = {"steamid = ? AND kind = ? AND " .. ACTIVE_CLAUSE, steamId, kind, os.time()}
	end

	Database:Flush(function()
		Database:Select(TABLE_NAME, {where = where, order = "id ASC"}, function(rows)
			local punishments = {}

			for i, row in ipairs(rows) do
				punishments[i] = self:Canonical(self:FromRow(row))
			end

			callback(punishments)
		end, function() callback(nil) end)
	end)
end

function Admin:Lift(target, kind, actor, callback)
	callback = callback or function() end

	local steamId = Util.SteamId64(target)

	if not steamId then
		callback(0)

		return
	end

	self:SelectActive(steamId, kind, function(punishments)
		self:LiftEach(punishments or EMPTY, actor, callback)
	end)
end

function Admin:LiftEach(punishments, actor, callback)
	local lifted, refused, index = 0, 0, 0

	local function nextOne()
		index = index + 1

		local punishment = punishments[index]

		if not punishment then
			callback(lifted, refused)

			return
		end

		self:CanLift(actor, punishment, function(allowed)
			if allowed then
				self:ApplyRevocation(punishment, actor)
				lifted = lifted + 1
			else
				refused = refused + 1
			end

			nextOne()
		end)
	end

	nextOne()
end

function Admin:History(target, callback, limit)
	local steamId = Util.SteamId64(target)

	if not steamId then
		callback({})

		return
	end

	Database:Flush(function()
		Database:Select(TABLE_NAME, {
			where = {steamid = steamId},
			order = "id DESC",
			limit = limit or HISTORY_LIMIT,
		}, function(rows)
			local punishments = {}

			for i, row in ipairs(rows) do
				punishments[i] = self:FromRow(row)
			end

			callback(punishments)
		end, function() callback({}) end)
	end)
end

function Admin:CountActiveWarnings(steamId, callback)
	self:SelectActive(steamId, "warn", function(punishments)
		callback(punishments and #punishments or 0)
	end)
end
