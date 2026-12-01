local Legacy = DarkRP.Legacy

local PLAYER = FindMetaTable("Player")

local function jobs()
	return DarkRP.Services:Get("Jobs")
end

local function police()
	return DarkRP.Services:Get("Police")
end

function PLAYER:getDarkRPVar(name, fallback)
	return Legacy:GetVar(self, name, fallback)
end

function PLAYER:canAfford(amount)
	return DarkRP.Economy:CanAfford(self, amount)
end

function PLAYER:getJobTable()
	return RPExtraTeams[self:Team()]
end

function PLAYER:isCP()
	local service = jobs()

	return service ~= nil and service:HasFlag(self, "police")
end

function PLAYER:isMayor()
	local service = jobs()

	return service ~= nil and service:HasFlag(self, "mayor")
end

function PLAYER:isChief()
	local service = jobs()

	return service ~= nil and service:HasFlag(self, "chief")
end

function PLAYER:isMedic()
	local service = jobs()

	return service ~= nil and service:HasFlag(self, "medic")
end

function PLAYER:isCook()
	local service = jobs()

	return service ~= nil and service:HasFlag(self, "cook")
end

function PLAYER:isHitman()
	return false
end

function PLAYER:hasHit()
	return false
end

function PLAYER:isArrested()
	local service = police()

	return service ~= nil and service:IsArrested(self)
end

function PLAYER:isWanted()
	local service = police()

	return service ~= nil and service:IsWanted(self)
end

function PLAYER:getWantedReason()
	local service = police()

	return service and service:GetWantedReason(self) or nil
end

function PLAYER:hasDarkRPPrivilege(privilege)
	return DarkRP.Permissions:Has(self, privilege)
end

function PLAYER:getEyeSightHitEntity()
	return self:GetEyeTrace().Entity
end

function PLAYER:nickSortedPlayers()
	local players = {}

	for _, ply in player.Iterator() do
		players[#players + 1] = ply
	end

	table.sort(players, function(left, right) return left:Nick() < right:Nick() end)

	return players
end
