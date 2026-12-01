local Net = DarkRP.Net

local Log = DarkRP.Log
local Consume = Net.Consume
local SysTime = SysTime
local BITS_PER_BYTE = 8
local SEQUENCE_BITS = 32

function Net:Attach(message)
	if message.to ~= "client" then return end

	net.Receive(message.wire, function(length)
		local stats = self.stats[message.name]

		stats.received = stats.received + 1
		stats.bytes = stats.bytes + length / BITS_PER_BYTE

		if not message.handler then return end

		local count = self:Read(message)

		if not count then
			stats.dropped = stats.dropped + 1
			Log:Debug("net", "dropped malformed '%s'", message.name)

			return
		end

		message.handler(unpack(message.buffer, 1, count))
	end)
end

function Net:SendToServer(name, ...)
	local message = self.messages[name]

	if not message then
		error(string.format("net message '%s' is not defined", tostring(name)), 2)
	end

	local now = SysTime()
	local bucket = message.bucket

	if not bucket then
		bucket = {tokens = message.burst, last = now}
		message.bucket = bucket
	end

	if not Consume(bucket, now, message.burst, message.refill) then return false end

	local stats = self.stats[name]

	net.Start(message.wire)

	if message.sequenced then
		message.sequence = (message.sequence or 0) + 1
		net.WriteUInt(message.sequence, SEQUENCE_BITS)
	end

	self:Write(message, ...)
	stats.sent = stats.sent + 1
	stats.bytes = stats.bytes + net.BytesWritten()
	net.SendToServer()

	return true
end
