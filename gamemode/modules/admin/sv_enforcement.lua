local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local Database = DarkRP.Database
local Events = DarkRP.Events
local Config = DarkRP.Config
local Lang = DarkRP.Lang
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local RESTRICTIONS = Admin.RESTRICTIONS
local MUTE_PRIORITY = 100

local IMPOSED_PHRASES = {mute = "admin.you_were_muted", gag = "admin.you_were_gagged"}
local LIFTED_PHRASES = {mute = "admin.mute_lifted", gag = "admin.gag_lifted"}

Admin.gagged = Admin.gagged or setmetatable({}, {__mode = "k"})

function Admin:BanMessage(punishment)
	return Lang:Get("admin.ban_message", self:DurationText(punishment), punishment.reason)
end

function Admin:KickMessage(punishment)
	return Lang:Get("admin.kick_message", punishment.reason)
end

function Admin:GetBan(steamId)
	local ban = self.bans[steamId]
	if not ban then return nil end

	if not self:IsActive(ban) then
		self.bans[steamId] = nil

		return nil
	end

	return ban
end

function Admin:IsBanned(steamId)
	return self:GetBan(steamId) ~= nil
end

function Admin:GetRestriction(ply, kind)
	local held = self.restrictions[ply:SteamID64()]
	local punishment = held and held[kind]
	if not punishment then return nil end

	if not self:IsActive(punishment) then
		self:DropRestriction(ply:SteamID64(), kind, true)

		return nil
	end

	return punishment
end

function Admin:IsMuted(ply)
	return self:GetRestriction(ply, "mute") ~= nil
end

function Admin:IsGagged(ply)
	return self:GetRestriction(ply, "gag") ~= nil
end

function Admin:HoldRestriction(punishment, ply)
	local steamId = punishment.steamId

	if not PlayerData:HasSession(steamId) then return end

	local held = self.restrictions[steamId] or {}

	held[punishment.kind] = self:Stronger(held[punishment.kind], punishment)
	self.restrictions[steamId] = held

	if punishment.kind == "gag" and ply then
		self.gagged[ply] = true
	end
end

function Admin:DropRestriction(steamId, kind, notify)
	local held = self.restrictions[steamId]
	local ply = PlayerData:GetOnline(steamId)

	if held then
		held[kind] = nil
	end

	if not ply then return end

	if kind == "gag" then
		self.gagged[ply] = nil
	end

	if notify then
		Commands:Reply(ply, "info", LIFTED_PHRASES[kind])
	end
end

function Admin:ReloadBan(steamId)
	self:SelectActive(steamId, "ban", function(punishments)
		local strongest

		for _, punishment in ipairs(punishments or {}) do
			strongest = self:Stronger(strongest, punishment)
		end

		self.bans[steamId] = strongest
	end)
end

function Admin:Release(punishment)
	local steamId, kind = punishment.steamId, punishment.kind
	local ban = self.bans[steamId]

	if kind == "ban" and ban and ban.id == punishment.id then
		self.bans[steamId] = nil
		self:ReloadBan(steamId)

		return
	end

	local held = self.restrictions[steamId]

	if not RESTRICTIONS[kind] or not held or not held[kind] or held[kind].id ~= punishment.id then return end

	self:SelectActive(steamId, kind, function(punishments)
		local strongest

		for _, other in ipairs(punishments or {}) do
			strongest = self:Stronger(strongest, other)
		end

		if strongest then
			held[kind] = strongest
		else
			self:DropRestriction(steamId, kind, true)
		end
	end)
end

function Admin:ApplyWarningThresholds(steamId)
	local kickAt = Config:Get("admin.warnKickThreshold")
	local banAt = Config:Get("admin.warnBanThreshold")

	if kickAt <= 0 and banAt <= 0 then return end

	self:CountActiveWarnings(steamId, function(count)
		local reason = Lang:Get("admin.warn_limit_reason", count)

		if banAt > 0 and count >= banAt then
			self:Punish(steamId, "ban", {duration = Config:Get("admin.warnBanDuration"), reason = reason})
		elseif kickAt > 0 and count >= kickAt then
			self:Punish(steamId, "kick", {reason = reason})
		end
	end)
end

local ENFORCERS = {}

function ENFORCERS.kick(self, punishment, ply)
	if not ply then return end

	ply:Kick(self:KickMessage(punishment))
end

function ENFORCERS.ban(self, punishment, ply)
	self.bans[punishment.steamId] = self:Stronger(self:GetBan(punishment.steamId), punishment)

	if not ply then return end

	ply:Kick(self:BanMessage(punishment))
end

function ENFORCERS.warn(self, punishment, ply)
	if ply then
		Commands:Reply(ply, "warning", "admin.you_were_warned", punishment.reason)
	end

	self:ApplyWarningThresholds(punishment.steamId)
end

local function restrict(self, punishment, ply)
	self:HoldRestriction(punishment, ply)

	if not ply then return end

	Commands:Reply(ply, "warning", IMPOSED_PHRASES[punishment.kind], self:DurationText(punishment), punishment.reason)
end

ENFORCERS.mute = restrict
ENFORCERS.gag = restrict

function Admin:Enforce(punishment, ply)
	ENFORCERS[punishment.kind](self, punishment, ply)
end

function Admin:LoadBans(done)
	local where = {"kind = ? AND " .. self.ACTIVE_CLAUSE, "ban", os.time()}

	Database:Select(self.TABLE_NAME, {where = where}, function(rows)
		local bans = {}

		for _, row in ipairs(rows) do
			local punishment = self:FromRow(row)

			bans[punishment.steamId] = self:Stronger(bans[punishment.steamId], punishment)
		end

		self.bans = bans
		self.bansLoaded = true
		MODULE:Info("loaded %d active ban(s)", #rows)

		if done then done() end
	end)
end

function Admin:Sweep()
	local now = os.time()

	for steamId, ban in pairs(self.bans) do
		if not self:IsActive(ban, now) then
			self.bans[steamId] = nil
		end
	end

	for steamId, held in pairs(self.restrictions) do
		for kind, punishment in pairs(held) do
			if not self:IsActive(punishment, now) then
				self:DropRestriction(steamId, kind, true)
			end
		end
	end
end

local function applyLoaded(ply, steamId, punishments)
	local held, ban = {}, nil

	for _, punishment in ipairs(punishments) do
		if punishment.kind == "ban" then
			ban = Admin:Stronger(ban, punishment)
		elseif RESTRICTIONS[punishment.kind] then
			held[punishment.kind] = Admin:Stronger(held[punishment.kind], punishment)
		end
	end

	Admin.restrictions[steamId] = held
	Admin.gagged[ply] = held.gag and true or nil

	return ban
end

PlayerData:RegisterLoader("admin", function(ply, steamId, done)
	Admin:SelectActive(steamId, nil, function(punishments)
		if not punishments or not IsValid(ply) then
			done(false)

			return
		end

		local ban = applyLoaded(ply, steamId, punishments)

		if ban then
			Admin.bans[steamId] = ban
			ply:Kick(Admin:BanMessage(ban))
		end

		done(true)
	end)
end)

MODULE:Hook("CheckPassword", "enforce-bans", function(steamId)
	local ban = Admin:GetBan(steamId)
	if not ban then return end

	return false, Admin:BanMessage(ban)
end)

MODULE:On("CanPlayerChat", "enforce-mute", function(ply)
	if not Admin:IsMuted(ply) then return end

	return false, "admin.you_are_muted"
end)

MODULE:On("CanPlayerSpeak", "enforce-gag", function(ply)
	if not Admin:IsGagged(ply) then return end

	return false, "admin.you_are_gagged"
end)

MODULE:On("PlayerChat", "silence-muted", function(ply)
	if not Admin:IsMuted(ply) then return end

	Commands:Reply(ply, "error", "admin.you_are_muted")

	return ""
end, MUTE_PRIORITY)

local function installVoiceFallback()
	if DarkRP.Modules:IsLoaded("voice") then return end

	MODULE:Hook("PlayerCanHearPlayersVoice", "silence-gagged", function(_, talker)
		if Admin.gagged[talker] and Admin:IsGagged(talker) then return false end
	end)
end

MODULE:On("Loaded", "voice-fallback", installVoiceFallback)

if DarkRP.Modules.booted then
	installVoiceFallback()
end

MODULE:On("PlayerDataUnloaded", "forget-restrictions", function(steamId)
	if PlayerData:HasSession(steamId) then return end

	Admin.restrictions[steamId] = nil
end)

MODULE:On("DatabaseReady", "load-bans", function()
	Admin:LoadBans()
end)

Config:Bind("admin.sweepInterval", "admin/sweep", function(interval)
	MODULE:Timer("sweep", interval, 0, function() Admin:Sweep() end)
end)

if Database:IsReady() then
	Admin:LoadBans()
end

Events:Describe("PlayerPunished", {arguments = {"punishment", "player or nil"}})
