local Vars = DarkRP.Vars

local Net = DarkRP.Net
local Events = DarkRP.Events
local SYNC_CHUNK = Vars.SYNC_CHUNK

function Vars:Set(ply, name, value)
	local definition = self.definitions[name]

	if not definition then
		error(string.format("player var '%s' is not defined", tostring(name)), 2)
	end

	local index = ply:EntIndex()
	local previous = self:Store(index, name, value)
	if previous == value then return end

	if value == nil then
		self:PublishUnset(ply, definition, index)
	else
		self:Publish(ply, definition, {index = index, name = name, value = value})
	end

	self:Announce(ply, name, value, previous)
end

function Vars:Publish(ply, definition, entry)
	if definition.private then
		Net:Send("core/vars-set", ply, entry)

		return
	end

	Net:Broadcast("core/vars-set", entry)
end

function Vars:PublishUnset(ply, definition, index)
	if definition.private then
		Net:Send("core/vars-unset", ply, index, definition.name)

		return
	end

	Net:Broadcast("core/vars-unset", index, definition.name)
end

local function collect(recipient)
	local ownIndex = recipient:EntIndex()
	local entries = {}

	for index, store in pairs(Vars.values) do
		for name, value in pairs(store) do
			local visible = index == ownIndex or not Vars.definitions[name].private

			if visible then
				entries[#entries + 1] = {index = index, name = name, value = value}
			end
		end
	end

	return entries
end

function Vars:Sync(recipient)
	local entries = collect(recipient)

	for first = 1, #entries, SYNC_CHUNK do
		local chunk = {}

		for i = first, math.min(first + SYNC_CHUNK - 1, #entries) do
			chunk[#chunk + 1] = entries[i]
		end

		Net:Send("core/vars-sync", recipient, chunk)
	end
end

Events:On("PlayerClientReady", "core/sync-vars", function(ply)
	Vars:Sync(ply)
end)

hook.Add("PlayerDisconnected", "darkrp/core/clear-vars", function(ply)
	local index = ply:EntIndex()

	Vars.values[index] = nil
	Net:Broadcast("core/vars-clear", index)
end)
