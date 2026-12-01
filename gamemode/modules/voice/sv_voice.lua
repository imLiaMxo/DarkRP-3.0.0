local MODULE = DarkRP.Modules:Get("voice")
local Voice = DarkRP.Voice

local Vars = DarkRP.Vars
local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local L = DarkRP.L
local HEAR_PROXIMITY = 1
local HEAR_DIRECT = 2
local MODE_KEY = "voice_mode"

local proximityEnabled = true

Voice.matrix = Voice.matrix or {}
Voice.cursor = Voice.cursor or 0
Voice.HEAR_PROXIMITY = HEAR_PROXIMITY
Voice.HEAR_DIRECT = HEAR_DIRECT

function Voice:CanTalk(ply)
	if not Config:Get("voice.enabled") then return false end

	return Events:Query("CanPlayerSpeak", ply) ~= false
end

function Voice:Snapshot()
	local snapshot = {
		players = {},
		positions = {},
		alive = {},
		talkers = {},
		ranges = {},
		radios = {},
		memberships = {},
		deadCanTalk = Config:Get("voice.deadCanTalk"),
		deadHearDead = Config:Get("voice.deadHearDead"),
		radioEnabled = Config:Get("voice.radio"),
	}

	for _, ply in player.Iterator() do
		snapshot.players[#snapshot.players + 1] = ply
		snapshot.positions[ply] = ply:GetPos()
		snapshot.alive[ply] = ply:Alive()
		self:SnapshotTalker(snapshot, ply)
	end

	return snapshot
end

function Voice:SnapshotTalker(snapshot, ply)
	if not self:CanTalk(ply) then return end

	local range = self:GetRange(ply)

	snapshot.talkers[#snapshot.talkers + 1] = ply
	snapshot.ranges[ply] = range * range

	if snapshot.radioEnabled and self:IsOnRadio(ply) then
		snapshot.radios[ply] = self:RadioChannelsOf(ply)
	end
end

function Voice:MembershipOf(snapshot, ply)
	local membership = snapshot.memberships[ply]
	if membership then return membership end

	membership = {}

	for _, id in ipairs(self:RadioChannelsOf(ply)) do
		membership[id] = true
	end

	snapshot.memberships[ply] = membership

	return membership
end

function Voice:OnSharedRadio(snapshot, listener, talker)
	local channels = snapshot.radios[talker]
	if not channels then return false end

	local membership = self:MembershipOf(snapshot, listener)

	for i = 1, #channels do
		if membership[channels[i]] then return true end
	end

	return false
end

function Voice:Verdict(snapshot, listener, talker)
	if listener == talker or not snapshot.ranges[talker] then return nil end

	local talkerAlive, listenerAlive = snapshot.alive[talker], snapshot.alive[listener]

	if not talkerAlive then
		if snapshot.deadHearDead and not listenerAlive then return HEAR_DIRECT end
		if not snapshot.deadCanTalk then return nil end
	end

	if talkerAlive and self:OnSharedRadio(snapshot, listener, talker) then return HEAR_DIRECT end

	local distance = snapshot.positions[listener]:DistToSqr(snapshot.positions[talker])
	if distance <= snapshot.ranges[talker] then return HEAR_PROXIMITY end

	return nil
end

function Voice:RefreshListener(listener, snapshot)
	local row = {}
	local talkers = snapshot.talkers

	for i = 1, #talkers do
		row[talkers[i]] = self:Verdict(snapshot, listener, talkers[i])
	end

	self.matrix[listener] = row
end

function Voice:RefreshTalker(talker, snapshot)
	snapshot = snapshot or self:Snapshot()

	local players = snapshot.players

	for i = 1, #players do
		local listener = players[i]
		local row = self.matrix[listener] or {}

		row[talker] = self:Verdict(snapshot, listener, talker)
		self.matrix[listener] = row
	end
end

function Voice:RefreshPlayer(ply)
	if not IsValid(ply) then return end

	local snapshot = self:Snapshot()

	self:RefreshListener(ply, snapshot)
	self:RefreshTalker(ply, snapshot)
end

function Voice:RefreshAll()
	local snapshot = self:Snapshot()

	for _, listener in ipairs(snapshot.players) do
		self:RefreshListener(listener, snapshot)
	end
end

function Voice:Tick()
	local snapshot = self:Snapshot()
	local players = snapshot.players
	local count = #players

	if count == 0 then return end

	for _ = 1, math.min(Config:Get("voice.listenersPerTick"), count) do
		self.cursor = self.cursor % count + 1
		self:RefreshListener(players[self.cursor], snapshot)
	end
end

function Voice:Forget(ply)
	self.matrix[ply] = nil

	for _, row in pairs(self.matrix) do
		row[ply] = nil
	end
end

function Voice:Hears(listener, talker)
	local row = self.matrix[listener]

	return row and row[talker] or nil
end

function Voice:SetMode(ply, mode)
	local index = isnumber(mode) and mode or self:FindMode(mode)
	if not self.MODES[index] then return false, "voice.unknown_mode" end

	Vars:Set(ply, "voiceMode", index)
	PlayerData:Set(ply, MODE_KEY, index)
	self:RefreshTalker(ply)
	Events:Emit("PlayerVoiceModeChanged", ply, self.MODES[index])

	return true, nil, self.MODES[index]
end

function Voice:CycleMode(ply)
	return self:SetMode(ply, self:GetModeIndex(ply) % #self.MODES + 1)
end

function Voice:SetRadio(ply, enabled)
	if enabled and not Config:Get("voice.radio") then return false, "voice.radio_disabled" end
	if enabled and not ply:Alive() then return false, "core.must_be_alive" end
	if enabled and #self:RadioChannelsOf(ply) == 0 then return false, "voice.no_radio" end
	if self:IsOnRadio(ply) == enabled then return true end

	Vars:Set(ply, "voiceRadio", enabled)
	self:RefreshTalker(ply)
	Events:Emit("PlayerRadioVoiceChanged", ply, enabled)

	return true
end

local function requestRadio(ply, enabled)
	local ok, problem = Voice:SetRadio(ply, enabled)

	if not ok then
		Commands:Reply(ply, "error", problem)

		return
	end

	Commands:Reply(ply, "info", enabled and "voice.radio_on" or "voice.radio_off")
end

MODULE:Receive("voice/radio", function(ply, enabled)
	local ok, problem = Voice:SetRadio(ply, enabled)
	if ok then return end

	Commands:Reply(ply, "error", problem)
end)

MODULE:Command("voicemode", {
	aliases = {"vm"},
	description = L("voice.command.mode"),
	playerOnly = true,
	args = {{name = "mode", type = "string", optional = true}},
	run = function(ply, args)
		local ok, problem, mode

		if args.mode then
			ok, problem, mode = Voice:SetMode(ply, args.mode)
		else
			ok, problem, mode = Voice:CycleMode(ply)
		end

		if not ok then
			Commands:Reply(ply, "error", problem)

			return
		end

		Commands:Reply(ply, "info", "voice.mode_changed", L(mode.name))
	end,
})

MODULE:Command("radiovoice", {
	aliases = {"rv"},
	description = L("voice.command.radio"),
	playerOnly = true,
	run = function(ply)
		requestRadio(ply, not Voice:IsOnRadio(ply))
	end,
})

MODULE:Hook("PlayerCanHearPlayersVoice", "lookup-hearing", function(listener, talker)
	if not proximityEnabled then
		if not Voice:CanTalk(talker) then return false, false end

		return
	end

	local row = Voice.matrix[listener]
	local verdict = row and row[talker]

	if not verdict then return false, false end

	return true, verdict == HEAR_PROXIMITY
end)

MODULE:Hook("PlayerSpawn", "refresh-on-spawn", function(ply)
	Voice:RefreshPlayer(ply)
end)

MODULE:Hook("PostPlayerDeath", "refresh-on-death", function(ply)
	if Voice:IsOnRadio(ply) then
		Vars:Set(ply, "voiceRadio", false)
	end

	Voice:RefreshPlayer(ply)
end)

MODULE:Hook("PlayerDisconnected", "forget-hearing", function(ply)
	Voice:Forget(ply)
end)

MODULE:On("PlayerDataLoaded", "restore-mode", function(ply)
	local stored = PlayerData:Get(ply, MODE_KEY)
	if not Voice.MODES[stored] or stored == Voice.DEFAULT_MODE then return end

	Vars:Set(ply, "voiceMode", stored)
	Voice:RefreshTalker(ply)
end)

MODULE:On("PlayerChangedJob", "drop-radio-without-channel", function(ply)
	if Voice:IsOnRadio(ply) and #Voice:RadioChannelsOf(ply) == 0 then
		Vars:Set(ply, "voiceRadio", false)
	end

	Voice:RefreshPlayer(ply)
end)

Config:Bind("voice.proximity", "voice/proximity", function(enabled)
	proximityEnabled = enabled
end)

Config:Bind("voice.refreshInterval", "voice/refresh-interval", function(interval)
	MODULE:Timer("refresh-hearing", interval, 0, function() Voice:Tick() end)
end)

MODULE:OnUnload(function()
	Config:Unwatch("voice.proximity", "voice/proximity")
	Config:Unwatch("voice.refreshInterval", "voice/refresh-interval")
end)
