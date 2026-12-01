local Vars = DarkRP.Vars or {}

DarkRP.Vars = Vars

local Net = DarkRP.Net
local INVALID = Net.INVALID
local EMPTY = {}
local SYNC_CHUNK = 255

Vars.definitions = Vars.definitions or {}
Vars.values = Vars.values or {}
Vars.watchers = Vars.watchers or {}
Vars.SYNC_CHUNK = SYNC_CHUNK

Vars.Entry = Net.Custom(
	function(entry)
		Net.PlayerIndex.Write(entry.index)
		Net.Id.Write(entry.name)
		Vars.definitions[entry.name].codec.Write(entry.value)
	end,
	function()
		local index = Net.PlayerIndex.Read()
		local name = Net.Id.Read()
		local definition = Vars.definitions[name]
		if not definition then return INVALID end

		local value = definition.codec.Read()
		if value == INVALID then return INVALID end

		return {index = index, name = name, value = value}
	end
)

Net:Define("core/vars-set", {fields = {Vars.Entry}})
Net:Define("core/vars-sync", {fields = {Net.Array(Vars.Entry, SYNC_CHUNK)}})
Net:Define("core/vars-clear", {fields = {Net.PlayerIndex}})
Net:Define("core/vars-unset", {fields = {Net.PlayerIndex, Net.Id}})

local function reportWatcherError(err)
	ErrorNoHaltWithStack(err)
end

function Vars:Define(name, definition)
	definition.name = name
	self.definitions[name] = definition
	Net:Intern(name)
end

function Vars:Get(ply, name)
	local store = self.values[ply:EntIndex()]
	local value = store and store[name]
	if value ~= nil then return value end

	local definition = self.definitions[name]

	return definition and definition.default
end

function Vars:Watch(name, id, callback)
	self.watchers[name] = self.watchers[name] or {}
	self.watchers[name][id] = callback
end

function Vars:Unwatch(name, id)
	local watchers = self.watchers[name]
	if not watchers then return end

	watchers[id] = nil
end

function Vars:Announce(ply, name, value, previous)
	for _, callback in pairs(self.watchers[name] or EMPTY) do
		xpcall(callback, reportWatcherError, ply, value, previous)
	end
end

function Vars:Store(index, name, value)
	local store = self.values[index]

	if not store then
		store = {}
		self.values[index] = store
	end

	local previous = store[name]

	store[name] = value

	return previous
end
