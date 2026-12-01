local Vars = DarkRP.Vars

local Net = DarkRP.Net

local function apply(index, name, value)
	local previous = Vars:Store(index, name, value)
	if previous == value then return end

	Vars:Announce(Entity(index), name, value, previous)
end

Net:Receive("core/vars-set", function(entry)
	apply(entry.index, entry.name, entry.value)
end)

Net:Receive("core/vars-sync", function(entries)
	for _, entry in ipairs(entries) do
		apply(entry.index, entry.name, entry.value)
	end
end)

Net:Receive("core/vars-unset", function(index, name)
	apply(index, name, nil)
end)

Net:Receive("core/vars-clear", function(index)
	Vars.values[index] = nil
end)
