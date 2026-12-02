local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP

local Events = DarkRP.Events
local Config = DarkRP.Config
local Permissions = DarkRP.Permissions
local Util = DarkRP.Util
local GHOST_ALPHA = 110
local SETTLE_INTERVAL = 0.5
local SETTLE_TIMER = "settle-carried"
local PROP_CLASSES = {prop_physics = true, prop_physics_multiplayer = true, prop_physics_override = true}
local SPAM_KINDS = {props = true, ragdolls = true, effects = true, entities = true}

DPP.ghosts = DPP.ghosts or {}
DPP.carried = DPP.carried or {}
DPP.settling = DPP.settling or {}
DPP.spam = DPP.spam or setmetatable({}, {__mode = "k"})

function DPP:IsGhosted(entity)
	return self.ghosts[entity] ~= nil
end

function DPP:Ghost(entity, reason)
	if not IsValid(entity) or self.ghosts[entity] then return false end

	local physics = entity:GetPhysicsObject()
	local color = entity:GetColor()

	self.ghosts[entity] = {
		color = color,
		renderMode = entity:GetRenderMode(),
		collisionGroup = entity:GetCollisionGroup(),
		moveable = IsValid(physics) and physics:IsMoveable(),
	}

	entity:SetRenderMode(RENDERMODE_TRANSCOLOR)
	entity:SetColor(Color(color.r, color.g, color.b, GHOST_ALPHA))
	entity:DrawShadow(false)
	entity:SetCollisionGroup(COLLISION_GROUP_WORLD)

	if IsValid(physics) then
		physics:EnableMotion(false)
	end

	Events:Emit("EntityGhosted", entity, reason)

	return true
end

function DPP:Unghost(entity)
	local state = self.ghosts[entity]
	if not state or not IsValid(entity) then return false end

	local physics = entity:GetPhysicsObject()

	self.ghosts[entity] = nil
	entity:SetRenderMode(state.renderMode)
	entity:SetColor(state.color)
	entity:DrawShadow(true)
	entity:SetCollisionGroup(state.collisionGroup)

	if IsValid(physics) then
		physics:EnableMotion(state.moveable)
	end

	Events:Emit("EntityUnghosted", entity)

	return true
end

function DPP:Carry(ply, entity)
	if not Config:Get("dpp.ghostHeld") or not IsValid(entity) or not PROP_CLASSES[entity:GetClass()] then return end
	if self.carried[entity] or Permissions:Has(ply, "dpp.limits.bypass") then return end

	self.settling[entity] = nil
	self.carried[entity] = entity:GetCollisionGroup()
	entity:SetCollisionGroup(COLLISION_GROUP_PASSABLE_DOOR)
end

function DPP:TouchesPlayer(entity)
	local mins, maxs = entity:WorldSpaceAABB()

	for _, other in ipairs(ents.FindInBox(mins, maxs)) do
		if other:IsPlayer() and other:Alive() then return true end
	end

	return false
end

function DPP:Release(entity)
	local group = self.carried[entity]

	self.carried[entity] = nil
	self.settling[entity] = nil

	if group and IsValid(entity) and not self.ghosts[entity] then
		entity:SetCollisionGroup(group)
	end
end

function DPP:Settle(entity)
	if not self.carried[entity] then return end

	if self:TouchesPlayer(entity) then
		self.settling[entity] = true

		return
	end

	self:Release(entity)
end

function DPP:SettleAll()
	for entity in pairs(self.settling) do
		if not IsValid(entity) or not self:TouchesPlayer(entity) then
			self:Release(entity)
		end
	end
end

function DPP:Heat(ply)
	local state = self.spam[ply]

	if not state then
		state = {heat = 0, at = CurTime(), nextBig = 0}
		self.spam[ply] = state
	end

	local now = CurTime()

	state.heat = math.max(state.heat - (now - state.at) * Config:Get("dpp.antispam.decay"), 0)
	state.at = now

	return state
end

function DPP:RegisterBigProp(ply, entity, state)
	local wait = state.nextBig - CurTime()

	if wait > 0 then
		entity:Remove()
		self:Deny(ply, "dpp.big_prop_wait", Util.FormatDuration(math.ceil(wait)))

		return
	end

	state.nextBig = CurTime() + Config:Get("dpp.antispam.bigPropWait")
	self:Ghost(entity, "big")
	self:Deny(ply, "dpp.big_prop_ghosted")
end

function DPP:RegisterSpawn(ply, entity, kind)
	if not SPAM_KINDS[kind] or not IsValid(entity) or not Config:Get("dpp.antispam.enabled") then return end
	if Permissions:Has(ply, "dpp.limits.bypass") then return end

	local physics = entity:GetPhysicsObject()
	local threshold = Config:Get("dpp.antispam.bigPropVolume")
	local state = self:Heat(ply)

	if not IsValid(physics) then return end

	if threshold > 0 and (physics:GetVolume() or 0) > threshold then
		self:RegisterBigProp(ply, entity, state)

		return
	end

	state.heat = state.heat + 1

	if state.heat > Config:Get("dpp.antispam.denyAfter") then
		entity:Remove()
		self:Deny(ply, "dpp.spam_removed")
	elseif state.heat >= Config:Get("dpp.antispam.ghostAfter") then
		self:Ghost(entity, "spam")
		self:Deny(ply, "dpp.spam_ghosted")
	end
end

MODULE:Timer(SETTLE_TIMER, SETTLE_INTERVAL, 0, function()
	if next(DPP.settling) == nil then return end

	DPP:SettleAll()
end)

MODULE:Hook("EntityRemoved", "forget-ghosts", function(entity)
	DPP.ghosts[entity] = nil
	DPP.carried[entity] = nil
	DPP.settling[entity] = nil
end)
