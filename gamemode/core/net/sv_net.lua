local Net = DarkRP.Net

local Events = DarkRP.Events
local Log = DarkRP.Log
local Consume = Net.Consume
local SysTime = SysTime
local GLOBAL_BURST = 120
local GLOBAL_REFILL = 60
local VIOLATION_DECAY = 1
local RATE_WEIGHT = 1
local DENIED_WEIGHT = 2
local MALFORMED_WEIGHT = 5
local BITS_PER_BYTE = 8
local DEFAULT_KICK_SCORE = 200
local SEQUENCE_BITS = 32

Net.players = Net.players or {}
Net.kickScore = Net.kickScore or DEFAULT_KICK_SCORE

local function stateOf(ply)
	local state = Net.players[ply]
	if state then return state end

	local now = SysTime()

	state = {
		global = {tokens = GLOBAL_BURST, last = now},
		buckets = {},
		score = 0,
		scoredAt = now,
		sequences = {},
		ready = false,
	}
	Net.players[ply] = state

	return state
end

function Net:SetReady(ply, ready)
	stateOf(ply).ready = ready
end

function Net:IsReady(ply)
	local state = self.players[ply]

	return state ~= nil and state.ready
end

function Net:Throttle(ply, message)
	local state = stateOf(ply)
	local now = SysTime()

	if not Consume(state.global, now, GLOBAL_BURST, GLOBAL_REFILL) then return false end

	local bucket = state.buckets[message.name]

	if not bucket then
		bucket = {tokens = message.burst, last = now}
		state.buckets[message.name] = bucket
	end

	return Consume(bucket, now, message.burst, message.refill)
end

function Net:Violation(ply, message, reason, weight)
	local state = stateOf(ply)
	local now = SysTime()
	local decayed = math.max(state.score - (now - state.scoredAt) * VIOLATION_DECAY, 0)
	local stats = self.stats[message.name]

	state.score = decayed + weight
	state.scoredAt = now
	stats.dropped = stats.dropped + 1
	Log:Debug("net", "dropped '%s' from %s (%s)", message.name, ply:SteamID64(), reason)
	Events:Emit("NetViolation", ply, message.name, reason, state.score)

	if self.kickScore <= 0 or state.score < self.kickScore then return end

	state.score = 0
	Events:Emit("NetViolationKick", ply, message.name, reason)
	ply:Kick(DarkRP.Lang:Get("core.net_kick"))
end

function Net:AcceptSequence(ply, message)
	local sequences = stateOf(ply).sequences
	local sequence = net.ReadUInt(SEQUENCE_BITS)

	if sequence <= (sequences[message.name] or 0) then return false end

	sequences[message.name] = sequence

	return true
end

local function denialFor(ply, message)
	if message.alive and not ply:Alive() then return "dead" end

	local permission = message.permission
	if not permission then return end

	local permissions = DarkRP.Services:Get("Permissions")
	if not permissions or not permissions:Has(ply, permission) then return "permission" end
end

function Net:Dispatch(message, length, ply)
	local stats = self.stats[message.name]

	stats.received = stats.received + 1
	stats.bytes = stats.bytes + length / BITS_PER_BYTE

	if not message.handler then return end

	if not self:Throttle(ply, message) then
		self:Violation(ply, message, "rate", RATE_WEIGHT)

		return
	end

	if message.requireReady ~= false and not self:IsReady(ply) then
		stats.dropped = stats.dropped + 1

		return
	end

	local denial = denialFor(ply, message)

	if denial then
		self:Violation(ply, message, denial, DENIED_WEIGHT)

		return
	end

	if message.sequenced and not self:AcceptSequence(ply, message) then
		self:Violation(ply, message, "replay", MALFORMED_WEIGHT)

		return
	end

	local count = self:Read(message)

	if not count then
		self:Violation(ply, message, "malformed", MALFORMED_WEIGHT)

		return
	end

	message.handler(ply, unpack(message.buffer, 1, count))
end

function Net:Attach(message)
	util.AddNetworkString(message.wire)

	if message.to ~= "server" then return end

	net.Receive(message.wire, function(length, ply)
		self:Dispatch(message, length, ply)
	end)
end

function Net:Begin(name, ...)
	local message = self.messages[name]

	if not message then
		error(string.format("net message '%s' is not defined", tostring(name)), 3)
	end

	local stats = self.stats[name]

	net.Start(message.wire, message.unreliable == true)
	self:Write(message, ...)
	stats.sent = stats.sent + 1
	stats.bytes = stats.bytes + net.BytesWritten()
end

function Net:Send(name, target, ...)
	if target == nil then
		error(string.format("net message '%s' has no recipient", tostring(name)), 2)
	end

	self:Begin(name, ...)
	net.Send(target)
end

function Net:Broadcast(name, ...)
	self:Begin(name, ...)
	net.Broadcast()
end

function Net:SendOmit(name, excluded, ...)
	self:Begin(name, ...)
	net.SendOmit(excluded)
end

function Net:SendPVS(name, position, ...)
	self:Begin(name, ...)
	net.SendPVS(position)
end

hook.Add("PlayerDisconnected", "darkrp/core/forget-net-state", function(ply)
	Net.players[ply] = nil
end)
