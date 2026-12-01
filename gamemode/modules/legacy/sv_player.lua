local Legacy = DarkRP.Legacy

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Economy = DarkRP.Economy
local Events = DarkRP.Events
local PLAYER = FindMetaTable("Player")
local SECONDS_PER_MINUTE = 60

local SETTERS = {}

function SETTERS.money(ply, value)
	Economy:SetMoney(ply, value, {reason = "legacy", source = "legacy"})
end

function SETTERS.rpname(ply, value)
	DarkRP.PlayerData:ApplyName(ply, value)
end

function SETTERS.HasGunlicense(ply, value)
	local jobs = DarkRP.Services:Get("Jobs")

	if jobs then
		jobs:SetLicense(ply, value == true)
	end
end

local function publish(ply, name, value, target)
	local primitive = isbool(value) or isnumber(value) or isstring(value)

	if not primitive then return end

	if target then
		Net:Send("legacy/var", target, ply:EntIndex(), {[name] = value})

		return
	end

	Net:Broadcast("legacy/var", ply:EntIndex(), {[name] = value})
end

function Legacy:SetVar(ply, name, value, target)
	local setter = SETTERS[name]

	if setter then
		setter(ply, value)

		return
	end

	if self.registered[name] and not target then
		Vars:Set(ply, self.VAR_PREFIX .. name, value)

		return
	end

	self:StoreVar(ply:EntIndex(), name, value)
	publish(ply, name, value, target)
	Events:Emit("LegacyVarChanged", ply, name, value)
end

function PLAYER:setDarkRPVar(name, value, target)
	Legacy:Deprecated("Player:setDarkRPVar", "DarkRP.Vars:Set")
	Legacy:SetVar(self, name, value, target)
end

function PLAYER:setSelfDarkRPVar(name, value)
	Legacy:Deprecated("Player:setSelfDarkRPVar", "DarkRP.Vars:Set")
	Legacy:SetVar(self, name, value, self)
end

function PLAYER:removeDarkRPVar(name)
	Legacy:Deprecated("Player:removeDarkRPVar", "DarkRP.Vars:Set")
	Legacy:StoreVar(self:EntIndex(), name, nil)
end

function PLAYER:addMoney(amount)
	Legacy:Deprecated("Player:addMoney", "DarkRP.Economy:AddMoney")

	if amount >= 0 then
		return Economy:AddMoney(self, amount, {reason = "legacy", source = "legacy"})
	end

	return Economy:TakeMoney(self, -amount, {reason = "legacy", source = "legacy"})
end

function PLAYER:payDay()
	local jobs = DarkRP.Services:Get("Jobs")

	Legacy:Deprecated("Player:payDay", "DarkRP.Jobs:Pay")

	if jobs then
		jobs:Pay(self)
	end
end

function PLAYER:changeTeam(teamIndex, force, silent)
	local jobs = DarkRP.Services:Get("Jobs")
	local job = jobs and jobs:GetByTeam(teamIndex)

	Legacy:Deprecated("Player:changeTeam", "DarkRP.Jobs:SetJob")

	if not job then return false end

	return (jobs:SetJob(self, job.id, {force = force == true, silent = silent == true}))
end

function PLAYER:teamBan(teamIndex, minutes)
	local jobs = DarkRP.Services:Get("Jobs")
	local job = jobs and jobs:GetByTeam(teamIndex or self:Team())

	Legacy:Deprecated("Player:teamBan", "DarkRP.Jobs:Ban")

	if not job then return end

	jobs:Ban(self, job.id, {duration = (minutes or 0) * SECONDS_PER_MINUTE})
end

function PLAYER:teamUnBan(teamIndex)
	local jobs = DarkRP.Services:Get("Jobs")
	local job = jobs and jobs:GetByTeam(teamIndex or self:Team())

	Legacy:Deprecated("Player:teamUnBan", "DarkRP.Jobs:Unban")

	if not job then return end

	jobs:Unban(self, job.id)
end

function PLAYER:arrest(duration, officer)
	local police = DarkRP.Services:Get("Police")

	Legacy:Deprecated("Player:arrest", "DarkRP.Police:Arrest")

	if police then
		police:Arrest(self, officer, duration)
	end
end

function PLAYER:unArrest(officer)
	local police = DarkRP.Services:Get("Police")

	Legacy:Deprecated("Player:unArrest", "DarkRP.Police:Release")

	if police then
		police:Release(self, officer)
	end
end

function PLAYER:wanted(officer, reason)
	local police = DarkRP.Services:Get("Police")

	Legacy:Deprecated("Player:wanted", "DarkRP.Police:SetWanted")

	if police then
		police:SetWanted(self, officer, reason)
	end
end

function PLAYER:unWanted(officer)
	local police = DarkRP.Services:Get("Police")

	Legacy:Deprecated("Player:unWanted", "DarkRP.Police:ClearWanted")

	if police then
		police:ClearWanted(self, officer)
	end
end

function PLAYER:setRPName(name)
	Legacy:Deprecated("Player:setRPName", "DarkRP.PlayerData:SetName")
	DarkRP.PlayerData:SetName(self, name)
end

function PLAYER:keysUnOwnAll()
	local property = DarkRP.Services:Get("Property")

	Legacy:Deprecated("Player:keysUnOwnAll", "DarkRP.Property:ReleaseAll")

	if property then
		property:ReleaseAll(self)
	end
end
