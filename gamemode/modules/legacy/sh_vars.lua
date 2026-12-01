local MODULE = DarkRP.Modules:Get("legacy")
local Legacy = DarkRP.Legacy

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Currency = DarkRP.Currency
local VAR_PREFIX = "legacy:"

Legacy.custom = Legacy.custom or {}
Legacy.registered = Legacy.registered or {}

Net:Define("legacy/var", {fields = {Net.PlayerIndex, Net.Map}})

local function service(name)
	return DarkRP.Services:Get(name)
end

local READERS = {
	money = function(ply) return DarkRP.Economy:GetMoney(ply) end,
	rpname = function(ply) return ply:Nick() end,
	job = function(ply) return team.GetName(ply:Team()) end,
	salary = function(ply) return Currency:ToMajor(Vars:Get(ply, "salary") or 0) end,
	HasGunlicense = function(ply) return Vars:Get(ply, "license") == true end,
	Arrested = function(ply) return Vars:Get(ply, "arrested") == true end,
	wanted = function(ply) return Vars:Get(ply, "wanted") == true end,
	wantedReason = function(ply) return Vars:Get(ply, "wantedReason") end,
}

Legacy.READERS = READERS

function Legacy:GetVar(ply, name, fallback)
	local store = self.custom[ply:EntIndex()]
	local custom = store and store[name]

	if custom ~= nil then return custom end

	if self.registered[name] then
		local value = Vars:Get(ply, VAR_PREFIX .. name)

		if value ~= nil then return value end
	end

	local reader = READERS[name]
	local ready = reader and (name ~= "salary" or service("Jobs")) and (name ~= "money" or service("Economy"))

	if ready then return reader(ply) end

	return fallback
end

function Legacy:StoreVar(index, name, value)
	local store = self.custom[index] or {}

	store[name] = value
	self.custom[index] = store
end

function DarkRP.registerDarkRPVar(name, writer, reader)
	Legacy:Deprecated("DarkRP.registerDarkRPVar", "DarkRP.Vars:Define")
	Legacy.registered[name] = true
	Vars:Define(VAR_PREFIX .. name, {codec = Net.Custom(writer, reader)})
end

function DarkRP.writeNetDarkRPVar()
	Legacy:Unsupported("DarkRP.writeNetDarkRPVar", "player vars are replicated by DarkRP.Vars")
end

function DarkRP.readNetDarkRPVar()
	Legacy:Unsupported("DarkRP.readNetDarkRPVar", "player vars are replicated by DarkRP.Vars")
end

Legacy.VAR_PREFIX = VAR_PREFIX

MODULE:Hook("EntityRemoved", "forget-legacy-vars", function(entity)
	if not entity:IsPlayer() then return end

	Legacy.custom[entity:EntIndex()] = nil
end)
