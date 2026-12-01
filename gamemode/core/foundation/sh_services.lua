local Services = DarkRP.Services or {}

DarkRP.Services = Services

local Version = DarkRP.Version
local Events = DarkRP.Events
local DEFAULT_VERSION = "1.0.0"
local EMPTY = {}

Services.entries = Services.entries or {}

function Services:Provide(name, options)
	options = options or EMPTY

	local entry = self.entries[name]

	if not entry then
		entry = {name = name, service = {}, wrapped = {}}
		self.entries[name] = entry
	end

	entry.version = options.version or entry.version or DEFAULT_VERSION
	entry.owner = options.owner or entry.owner
	DarkRP[name] = entry.service
	Events:Emit("ServiceProvided", name, entry.service)

	return entry.service
end

function Services:Replace(name, service, options)
	options = options or EMPTY

	local entry = self.entries[name] or {name = name, wrapped = {}}

	entry.service = service
	entry.version = options.version or entry.version or DEFAULT_VERSION
	entry.owner = options.owner or entry.owner
	self.entries[name] = entry
	DarkRP[name] = service
	Events:Emit("ServiceProvided", name, service)

	return service
end

function Services:Remove(name)
	if not self.entries[name] then return end

	self.entries[name] = nil
	DarkRP[name] = nil
	Events:Emit("ServiceRemoved", name)
end

function Services:RemoveOwner(owner)
	for name, entry in pairs(self.entries) do
		if entry.owner == owner then
			self:Remove(name)
		end
	end
end

function Services:Get(name)
	local entry = self.entries[name]

	return entry and entry.service
end

function Services:VersionOf(name)
	local entry = self.entries[name]

	return entry and entry.version
end

function Services:Has(name, range)
	local entry = self.entries[name]
	if not entry then return false end

	return Version.Satisfies(entry.version, range)
end

function Services:Require(name, range)
	local entry = self.entries[name]

	if not entry then
		error(string.format("service '%s' is not available", name), 2)
	end

	if not Version.Satisfies(entry.version, range) then
		error(string.format("service '%s' %s does not satisfy '%s'", name, entry.version, range), 2)
	end

	return entry.service
end

function Services:Wrap(name, method, wrapper)
	local entry = self.entries[name]

	if not entry or not isfunction(entry.service[method]) then
		error(string.format("cannot wrap '%s.%s'", name, method), 2)
	end

	local original = entry.service[method]

	entry.wrapped[method] = entry.wrapped[method] or original
	entry.service[method] = function(...)
		return wrapper(original, ...)
	end
end

function Services:Unwrap(name, method)
	local entry = self.entries[name]
	if not entry or not entry.wrapped[method] then return end

	entry.service[method] = entry.wrapped[method]
	entry.wrapped[method] = nil
end

function Services:List()
	local list = {}

	for name, entry in SortedPairs(self.entries) do
		list[#list + 1] = {name = name, version = entry.version, owner = entry.owner}
	end

	return list
end
