local Net = DarkRP.Net

local INVALID = Net.INVALID
local WIRE_PREFIX = "darkrp/"
local DEFAULT_BURST = 8
local DEFAULT_REFILL = 4

Net.messages = Net.messages or {}
Net.stats = Net.stats or {}

function Net.Consume(bucket, now, burst, refill)
	local tokens = math.min(burst, bucket.tokens + (now - bucket.last) * refill)

	bucket.last = now

	if tokens < 1 then
		bucket.tokens = tokens

		return false
	end

	bucket.tokens = tokens - 1

	return true
end

function Net:Define(name, definition)
	local previous = self.messages[name]

	definition.name = name
	definition.wire = WIRE_PREFIX .. name
	definition.fields = definition.fields or {}
	definition.to = definition.to or "client"
	definition.buffer = {}
	definition.handler = previous and previous.handler
	definition.sequence = previous and previous.sequence
	definition.bucket = previous and previous.bucket

	if definition.cooldown then
		definition.burst = 1
		definition.refill = 1 / definition.cooldown
	end

	definition.burst = definition.burst or DEFAULT_BURST
	definition.refill = definition.refill or DEFAULT_REFILL
	self.messages[name] = definition
	self.stats[name] = self.stats[name] or {sent = 0, received = 0, dropped = 0, bytes = 0}
	self:Attach(definition)

	return definition
end

function Net:Get(name)
	return self.messages[name]
end

function Net:Receive(name, handler)
	local message = self.messages[name]

	if not message then
		error(string.format("net message '%s' is not defined", name), 2)
	end

	message.handler = DarkRP.Profiler:Wrap("net", name, handler)
end

function Net:Forget(name)
	local message = self.messages[name]
	if not message then return end

	message.handler = nil
end

function Net:Write(message, ...)
	local fields = message.fields

	for i = 1, #fields do
		fields[i].Write((select(i, ...)))
	end
end

function Net:Read(message)
	local fields, buffer = message.fields, message.buffer
	local count = #fields

	for i = 1, count do
		local value = fields[i].Read()
		if value == INVALID then return false end

		buffer[i] = value
	end

	return count
end
