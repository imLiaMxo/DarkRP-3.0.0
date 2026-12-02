local MODULE = DarkRP.Modules:Get("rules")
local Rules = DarkRP.Rules

local Vars = DarkRP.Vars
local Config = DarkRP.Config

Rules.respawnAt = Rules.respawnAt or setmetatable({}, {__mode = "k"})

local respawnAt = Rules.respawnAt

function Rules:CanRespawn(ply)
	return (respawnAt[ply] or 0) <= CurTime()
end

MODULE:Hook("PostPlayerDeath", "start-respawn-timer", function(ply)
	local readyAt = CurTime() + Config:Get("rules.respawnTime")

	respawnAt[ply] = readyAt
	ply.NextSpawnTime = readyAt
	Vars:Set(ply, "respawnAt", readyAt)
end)

MODULE:Hook("PlayerDeathThink", "enforce-respawn-timer", function(ply)
	if not Rules:CanRespawn(ply) then return false end
end)

MODULE:Hook("PlayerSpawn", "clear-respawn-timer", function(ply)
	respawnAt[ply] = nil
	Vars:Set(ply, "respawnAt", 0)
end)
