local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP
local Ownership = DarkRP.Ownership

local Net = DarkRP.Net
local RealTime = RealTime
local CACHE_LIFETIME = 3
local REQUEST_INTERVAL = 0.3

Ownership.cache = Ownership.cache or {}
Ownership.nextRequest = Ownership.nextRequest or 0

function Ownership:Lookup(entity)
	local index = entity:EntIndex()
	local cached = self.cache[index]
	local now = RealTime()

	if cached and cached.expiresAt > now then return cached end

	if self.nextRequest <= now then
		self.nextRequest = now + REQUEST_INTERVAL
		Net:SendToServer("dpp/owner-request", index)
	end

	return cached
end

function Ownership:GetOwnerName(entity)
	local cached = self:Lookup(entity)

	return cached and cached.name
end

function Ownership:CanTouch(entity, action)
	local cached = self:Lookup(entity)

	return cached ~= nil and DPP:HasFlag(cached.flags, action)
end

MODULE:Receive("dpp/owner", function(index, name, flags)
	Ownership.cache[index] = {name = name, flags = flags, expiresAt = RealTime() + CACHE_LIFETIME}
end)

MODULE:Hook("EntityRemoved", "forget-owner-name", function(entity)
	Ownership.cache[entity:EntIndex()] = nil
end)
