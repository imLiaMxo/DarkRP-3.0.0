local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP
local Ownership = DarkRP.Ownership

local Events = DarkRP.Events
local Config = DarkRP.Config
local Permissions = DarkRP.Permissions
local OPEN_KIND = "purchase"
local EMPTY = {}

local ACTION_GROUPS = {
	physgun = "physgun",
	unfreeze = "physgun",
	gravgun = "gravgun",
	carry = "gravgun",
	tool = "tool",
	property = "tool",
	drive = "tool",
	use = "use",
	damage = "damage",
}

local OPEN_GROUPS = {use = true, damage = true}
local FREE_GROUPS = {gravgun = true, use = true, damage = true}

local settings = {}
local enabled = true

for _, action in ipairs(DPP.ACTIONS) do
	settings[action] = {protect = true, world = false}
end

function DPP:IsProtected(action)
	local group = settings[ACTION_GROUPS[action] or action]

	return enabled and group ~= nil and group.protect
end

function DPP:CanTouchPlayer(ply, target, action)
	if OPEN_GROUPS[ACTION_GROUPS[action] or action] then return true end

	return Permissions:Has(ply, "dpp.touch.players") and Permissions:CanTarget(ply, target)
end

function DPP:CanTouchUnowned(ply, entity, group)
	if entity:CreatedByMap() then return settings[group].world or Permissions:Has(ply, "dpp.touch.world") end
	if FREE_GROUPS[group] then return true end

	return Permissions:Has(ply, "dpp.touch.others")
end

function DPP:CanTouch(ply, entity, action)
	if not IsValid(entity) then return true end

	local verdict = Events:Query("CanPlayerTouch", ply, entity, action)
	if verdict ~= nil then return verdict end

	if entity:IsPlayer() then return self:CanTouchPlayer(ply, entity, action) end

	local group = ACTION_GROUPS[action] or action

	if not enabled or not settings[group].protect then return true end

	local owner = Ownership.owners[entity]

	if not owner then return self:CanTouchUnowned(ply, entity, group) end
	if owner == ply:SteamID64() or self:IsBuddy(owner, ply, group) then return true end
	if OPEN_GROUPS[group] and Ownership:GetKind(entity) == OPEN_KIND then return true end

	return Permissions:Has(ply, "dpp.touch.others")
end

function DPP:CanTouchContraption(ply, entity, action)
	if not Config:Get("dpp.checkConstrained") or not self:IsProtected(action) then return true end

	for _, other in pairs(constraint.GetAllConstrainedEntities(entity) or EMPTY) do
		if other ~= entity and not self:CanTouch(ply, other, action) then return false end
	end

	return true
end

function DPP:TouchFlags(ply, entity)
	local flags = 0

	for _, action in ipairs(self.ACTIONS) do
		if self:CanTouch(ply, entity, action) then
			flags = flags + self.FLAGS[action]
		end
	end

	return flags
end

local function guard(action)
	return function(ply, entity)
		if not DPP:CanTouch(ply, entity, action) then return false end
	end
end

MODULE:Hook("PhysgunPickup", "protect-physgun", function(ply, entity)
	if entity:IsPlayer() and not enabled then return end
	if entity:IsPlayer() then return DPP:CanTouch(ply, entity, "physgun") end
	if not DPP:CanTouch(ply, entity, "physgun") or not DPP:CanTouchContraption(ply, entity, "physgun") then return false end
end)

MODULE:Hook("OnPhysgunPickup", "handle-physgun-pickup", function(ply, entity)
	DPP:Unghost(entity)
	DPP:Carry(ply, entity)
end)

MODULE:Hook("PhysgunDrop", "handle-physgun-drop", function(_, entity)
	DPP:Settle(entity)
end)

MODULE:Hook("GravGunPickupAllowed", "protect-gravgun-pickup", guard("gravgun"))
MODULE:Hook("AllowPlayerPickup", "protect-carrying", guard("carry"))
MODULE:Hook("CanPlayerUnfreeze", "protect-unfreeze", guard("unfreeze"))

MODULE:Hook("GravGunOnPickedUp", "handle-gravgun-pickup", function(_, entity)
	DPP:Unghost(entity)
end)

MODULE:Hook("GravGunPunt", "protect-gravgun-punt", function(ply, entity)
	if not Config:Get("dpp.gravgunPunt") and not Permissions:Has(ply, "dpp.limits.bypass") then return false end
	if not DPP:CanTouch(ply, entity, "gravgun") then return false end
end)

MODULE:Hook("OnPhysgunReload", "protect-physgun-reload", function(_, ply)
	if not DPP:CanTouch(ply, ply:GetEyeTrace().Entity, "unfreeze") then return false end
end)

MODULE:Hook("PlayerUse", "protect-use", function(ply, entity)
	if not enabled or not settings.use.protect then return end
	if not entity:IsPlayer() and not DPP:CanTouch(ply, entity, "use") then return false end
end)

MODULE:Hook("CanDrive", "protect-drive", function(ply, entity)
	if not Permissions:Has(ply, "dpp.drive") then return false end
	if not DPP:CanTouch(ply, entity, "drive") then return false end
end)

local function propertyAllowed(ply, property)
	if Permissions:Has(ply, "dpp.properties.restricted") then return true end

	for _, allowed in ipairs(Config:Get("dpp.allowedProperties")) do
		if allowed == property then return true end
	end

	return false
end

MODULE:Hook("CanProperty", "protect-properties", function(ply, property, entity)
	if not propertyAllowed(ply, property) then return false end
	if not DPP:CanTouch(ply, entity, "property") then return false end
end)

MODULE:Hook("CanEditVariable", "protect-variables", function(entity, ply)
	if not DPP:CanTouch(ply, entity, "property") then return false end
end)

MODULE:Receive("dpp/owner-request", function(ply, index)
	local entity = Entity(index)
	if not IsValid(entity) or entity:IsPlayer() then return end

	DarkRP.Net:Send("dpp/owner", ply, index, Ownership:GetOwnerName(entity) or "", DPP:TouchFlags(ply, entity))
end)

Config:Bind("dpp.enabled", "dpp/enabled", function(value)
	enabled = value == true
end)

for _, action in ipairs(DPP.ACTIONS) do
	Config:Bind("dpp." .. action .. ".protect", "dpp/protect-" .. action, function(value)
		settings[action].protect = value == true
	end)

	Config:Bind("dpp." .. action .. ".world", "dpp/world-" .. action, function(value)
		settings[action].world = value == true
	end)
end

local function installInterface()
	local ENTITY = FindMetaTable("Entity")
	local PLAYER = FindMetaTable("Player")

	if ENTITY.CPPIGetOwner and not Ownership.providesInterface then return end

	Ownership.providesInterface = true

	CPPI = {CPPI_DEFER = DPP.CPPI_DEFER, CPPI_NOTIMPLEMENTED = DPP.CPPI_NOT_IMPLEMENTED}

	function CPPI:GetName()
		return MODULE.name
	end

	function CPPI:GetVersion()
		return MODULE.version
	end

	function CPPI:GetInterfaceVersion()
		return DPP.CPPI_INTERFACE_VERSION
	end

	function CPPI:GetNameFromUID()
		return DPP.CPPI_NOT_IMPLEMENTED
	end

	function PLAYER:CPPIGetFriends()
		return DPP:Friends(self)
	end

	function ENTITY:CPPIGetOwner()
		local steamId, ply = Ownership:GetOwner(self)
		if not steamId then return nil, nil end
		if not ply then return nil, DPP.CPPI_NOT_IMPLEMENTED end

		return ply, ply:UniqueID()
	end

	function ENTITY:CPPISetOwner(ply)
		if not IsValid(ply) then return Ownership:ClearOwner(self) end

		return Ownership:SetOwner(self, ply)
	end

	for method, action in pairs(DPP.CPPI_CHECKS) do
		ENTITY[method] = function(self, ply)
			return DPP:CanTouch(ply, self, action)
		end
	end
end

installInterface()
