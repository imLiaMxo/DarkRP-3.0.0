local MODULE = DarkRP.Modules:Get("rules")
local Rules = DarkRP.Rules

local Vars = DarkRP.Vars
local Events = DarkRP.Events
local Config = DarkRP.Config
local PROTECTED_ALPHA = 120
local TIMER_PREFIX = "spawn-protection-"

Rules.protected = Rules.protected or setmetatable({}, {__mode = "k"})

local protected = Rules.protected

function Rules:IsProtected(ply)
	local state = protected[ply]

	return state ~= nil and state.expiresAt > CurTime()
end

function Rules:Unprotect(ply)
	local state = protected[ply]
	if not state then return false end

	protected[ply] = nil
	MODULE:RemoveTimer(TIMER_PREFIX .. ply:SteamID64())
	ply:SetRenderMode(state.renderMode)
	ply:SetColor(state.color)
	Vars:Set(ply, "protectedUntil", 0)
	Events:Emit("PlayerSpawnProtectionEnded", ply)

	return true
end

function Rules:Protect(ply, duration)
	self:Unprotect(ply)

	if duration <= 0 or Events:Query("ShouldProtectSpawn", ply, duration) == false then return false end

	local color = ply:GetColor()
	local expiresAt = CurTime() + duration

	protected[ply] = {expiresAt = expiresAt, color = color, renderMode = ply:GetRenderMode()}
	ply:SetRenderMode(RENDERMODE_TRANSCOLOR)
	ply:SetColor(Color(color.r, color.g, color.b, PROTECTED_ALPHA))
	Vars:Set(ply, "protectedUntil", expiresAt)

	MODULE:Timer(TIMER_PREFIX .. ply:SteamID64(), duration, 1, function()
		if IsValid(ply) then
			self:Unprotect(ply)
		end
	end)

	Events:Emit("PlayerSpawnProtected", ply, duration)

	return true
end

MODULE:Hook("PlayerSpawn", "protect-spawn", function(ply)
	timer.Simple(0, function()
		if IsValid(ply) and ply:Alive() then
			Rules:Protect(ply, Config:Get("rules.spawnProtection"))
		end
	end)
end)

MODULE:Hook("EntityTakeDamage", "spawn-protection", function(target)
	local state = protected[target]

	if state and state.expiresAt > CurTime() then return true end
end)

MODULE:Hook("KeyPress", "end-protection-on-attack", function(ply, key)
	if key == IN_ATTACK and protected[ply] then
		Rules:Unprotect(ply)
	end
end)

MODULE:Hook("PostPlayerDeath", "end-protection-on-death", function(ply)
	Rules:Unprotect(ply)
end)

MODULE:Hook("PlayerDisconnected", "forget-protection", function(ply)
	protected[ply] = nil
	MODULE:RemoveTimer(TIMER_PREFIX .. ply:SteamID64())
end)
