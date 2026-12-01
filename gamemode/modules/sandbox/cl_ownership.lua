local MODULE = DarkRP.Modules:Get("sandbox")
local Ownership = DarkRP.Ownership

local Net = DarkRP.Net
local RealTime = RealTime
local CACHE_LIFETIME = 5
local REQUEST_INTERVAL = 0.3

Ownership.names = Ownership.names or {}
Ownership.nextRequest = Ownership.nextRequest or 0

function Ownership:GetOwnerName(entity)
	local index = entity:EntIndex()
	local cached = self.names[index]
	local now = RealTime()

	if cached and cached.expiresAt > now then return cached.name end

	if self.nextRequest <= now then
		self.nextRequest = now + REQUEST_INTERVAL
		Net:SendToServer("sandbox/owner-request", index)
	end

	return cached and cached.name
end

MODULE:Receive("sandbox/owner", function(index, name)
	Ownership.names[index] = {name = name, expiresAt = RealTime() + CACHE_LIFETIME}
end)

MODULE:Hook("EntityRemoved", "forget-owner-name", function(entity)
	Ownership.names[entity:EntIndex()] = nil
end)
