local Module = DarkRP.Module or {}

DarkRP.Module = Module
Module.__index = Module

local Events = DarkRP.Events
local Net = DarkRP.Net
local Log = DarkRP.Log
local Profiler = DarkRP.Profiler
local Services = DarkRP.Services
local IDENTIFIER_PREFIX = "darkrp/"
local DEFAULT_VERSION = "1.0.0"

local function reportUnloadError(err)
	ErrorNoHaltWithStack(err)
end

function Module.New(id)
	return setmetatable({
		id = id,
		status = "declared",
		hooks = {},
		timers = {},
		receivers = {},
		unloaders = {},
	}, Module)
end

function Module:Describe(manifest, path, builtin)
	self.manifest = manifest
	self.path = path
	self.builtin = builtin
	self.name = manifest.name or self.id
	self.version = manifest.version or DEFAULT_VERSION
	self.description = manifest.description or ""
	self.author = manifest.author or ""
end

function Module:IsLoaded()
	return self.status == "loaded"
end

function Module:Identifier(id)
	return IDENTIFIER_PREFIX .. self.id .. "/" .. id
end

function Module:Hook(event, id, callback)
	local identifier = self:Identifier(id)

	self.hooks[event .. "|" .. identifier] = {event = event, identifier = identifier}
	hook.Add(event, identifier, Profiler:Wrap("hook", event .. " > " .. identifier, callback))
end

function Module:Unhook(event, id)
	local identifier = self:Identifier(id)

	self.hooks[event .. "|" .. identifier] = nil
	hook.Remove(event, identifier)
end

function Module:On(event, id, callback, priority)
	Events:On(event, self.id .. "/" .. id, callback, {priority = priority, owner = self.id})
end

function Module:Once(event, id, callback, priority)
	Events:Once(event, self.id .. "/" .. id, callback, {priority = priority, owner = self.id})
end

function Module:Off(event, id)
	Events:Off(event, self.id .. "/" .. id)
end

function Module:Receive(name, callback)
	self.receivers[name] = true
	Net:Receive(name, callback)
end

function Module:Timer(id, delay, repetitions, callback)
	local identifier = self:Identifier(id)

	self.timers[identifier] = true
	timer.Create(identifier, delay, repetitions, Profiler:Wrap("timer", identifier, callback))

	return identifier
end

function Module:RemoveTimer(id)
	local identifier = self:Identifier(id)

	self.timers[identifier] = nil
	timer.Remove(identifier)
end

function Module:Command(name, definition)
	definition.owner = self.id
	DarkRP.Commands:Register(name, definition)
end

function Module:Service(name, version)
	return Services:Provide(name, {version = version or self.version, owner = self.id})
end

function Module:Config(key, definition)
	definition.owner = self.id
	DarkRP.Config:Define(key, definition)
end

function Module:Permission(node, definition)
	DarkRP.Services:Require("Permissions"):RegisterNode(node, definition)
end

function Module:Var(name, definition)
	DarkRP.Vars:Define(name, definition)
end

function Module:Table(name, definition)
	DarkRP.Database:DefineTable(name, definition)
end

function Module:Migration(version, run)
	DarkRP.Database:Migration(self.id, version, run)
end

function Module:Phrases(language, phrases)
	DarkRP.Lang:Add(language, phrases)
end

function Module:OnUnload(callback)
	self.unloaders[#self.unloaders + 1] = callback
end

function Module:Debug(message, ...)
	Log:Debug(self.id, message, ...)
end

function Module:Info(message, ...)
	Log:Info(self.id, message, ...)
end

function Module:Warn(message, ...)
	Log:Warn(self.id, message, ...)
end

function Module:Error(message, ...)
	Log:Error(self.id, message, ...)
end

function Module:Cleanup()
	for _, unloader in ipairs(self.unloaders) do
		xpcall(unloader, reportUnloadError, self)
	end

	for _, entry in pairs(self.hooks) do
		hook.Remove(entry.event, entry.identifier)
	end

	for identifier in pairs(self.timers) do
		timer.Remove(identifier)
	end

	for name in pairs(self.receivers) do
		Net:Forget(name)
	end

	Events:OffOwner(self.id)

	if DarkRP.Commands then
		DarkRP.Commands:RemoveOwner(self.id)
	end

	self.hooks = {}
	self.timers = {}
	self.receivers = {}
	self.unloaders = {}
end
