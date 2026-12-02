local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Events = DarkRP.Events
local Config = DarkRP.Config
local Items = DarkRP.Items
local Services = DarkRP.Services
local ENGINE_WEAPON_PREFIX = "weapon_"
local NO_CLIP = -1
local RECONCILE_DELAY = 0
local DROP_HEIGHT = Vector(0, 0, 10)
local EMPTY = {}

Inventory.held = Inventory.held or setmetatable({}, {__mode = "k"})

local function contains(list, value)
	for i = 1, #list do
		if list[i] == value then return true end
	end

	return false
end

local function isLoadoutWeapon(ply, class)
	local jobs = Services:Get("Jobs")

	return jobs ~= nil and jobs:IsLoadoutWeapon(ply, class)
end

local function rememberClip(item, weapon)
	local clip = weapon:Clip1()

	if clip ~= NO_CLIP then
		item.meta.clip = clip
	end
end

local function takeFromHands(ply, weapon)
	weapon.darkrpItemId = nil
	ply:StripWeapon(weapon:GetClass())
end

function Inventory:WeaponExists(class)
	if weapons.GetStored(class) then return true end

	return string.sub(class, 1, #ENGINE_WEAPON_PREFIX) == ENGINE_WEAPON_PREFIX
end

function Inventory:SetIssued(weapon, issued)
	weapon:SetNWBool(self.ISSUED_FLAG, issued == true)
end

function Inventory:HeldItems(ply)
	local list = {}

	for _, item in pairs(self.held[ply] or EMPTY) do
		list[#list + 1] = item
	end

	table.sort(list, function(left, right) return left.id < right.id end)

	return list
end

function Inventory:WielderOf(item)
	local ply = item.wielder

	return IsValid(ply) and ply or nil
end

function Inventory:ItemOfWeapon(weapon)
	local id = IsValid(weapon) and weapon.darkrpItemId

	return id and self.instances[id] or nil
end

function Inventory:HeldWeapon(ply, item)
	local definition = Items:Get(item.def)
	local weapon = definition and definition.weapon and ply:GetWeapon(definition.weapon)

	return IsValid(weapon) and weapon.darkrpItemId == item.id and weapon or nil
end

function Inventory:Hold(ply, item, weapon)
	self.held[ply] = self.held[ply] or {}
	self.held[ply][item.id] = item
	item.wielder = ply
	weapon.darkrpItemId = item.id
end

function Inventory:Release(item)
	local held = item.wielder and self.held[item.wielder]

	if held then
		held[item.id] = nil
	end

	item.wielder = nil
end

function Inventory:CanEquip(ply, item, definition)
	local class = definition.weapon

	if not class then return false, "inventory.not_usable" end
	if not ply:Alive() then return false, "core.must_be_alive" end
	if self:IsItemBroken(item) then return false, "inventory.item_broken" end
	if not self:WeaponExists(class) then return false, "inventory.weapon_missing" end
	if ply:HasWeapon(class) then return false, "inventory.already_carrying" end

	local permitted, problem = self:CheckRestrictions(ply, item.inventory, definition)
	if not permitted then return false, problem end

	local allowed, reason = Events:Query("CanPlayerEquipItem", ply, item, definition)
	if allowed == false then return false, reason or "inventory.blocked" end

	return true
end

function Inventory:TakeOne(item)
	if item.amount > 1 then return self:Split(item, 1) end

	self:Detach(item)

	return item
end

function Inventory:Equip(ply, item)
	local definition = Items:Get(item.def)

	if not definition or not item.inventory then return false, "inventory.empty_slot" end

	local allowed, problem = self:CanEquip(ply, item, definition)
	if not allowed then return false, problem end

	local weapon = ply:Give(definition.weapon, true)

	if not IsValid(weapon) or ply:GetWeapon(definition.weapon) ~= weapon then
		SafeRemoveEntity(weapon)

		return false, "inventory.cannot_carry"
	end

	local taken = self:TakeOne(item)

	self:Hold(ply, taken, weapon)
	self:SetIssued(weapon, false)
	self:SaveItem(taken)

	if weapon:Clip1() ~= NO_CLIP then
		weapon:SetClip1(taken.meta.clip or definition.defaultClip or 0)
	end

	ply:SelectWeapon(definition.weapon)

	if definition.onEquip then
		definition.onEquip(ply, taken)
	end

	Events:Emit("PlayerEquippedItem", ply, taken, definition)

	return true, nil, weapon
end

function Inventory:CanStore(ply, weapon)
	if not IsValid(weapon) or ply:GetWeapon(weapon:GetClass()) ~= weapon then return false, "inventory.not_carrying" end
	if self:ItemOfWeapon(weapon) then return true end

	local class = weapon:GetClass()
	local rules = Services:Get("Rules")

	if contains(Config:Get("inventory.unstorableWeapons"), class) then return false, "inventory.cannot_store" end
	if isLoadoutWeapon(ply, class) then return false, "inventory.cannot_store_loadout" end
	if self:IsIssued(weapon) then return false, "inventory.cannot_store_issued" end
	if rules and not rules:CanDropWeapon(ply, weapon) then return false, "inventory.cannot_store" end
	if not Items:ForWeapon(class) then return false, "inventory.cannot_store" end

	return true
end

function Inventory:Store(ply, weapon)
	local ok, problem = self:CanStore(ply, weapon)
	if not ok then return false, problem end

	local inventory = self:GetPlayerInventory(ply)
	local item = self:ItemOfWeapon(weapon)
	local created = item == nil

	if not inventory then return false, "inventory.not_found" end

	if created then
		item = self:CreateItem(Items:ForWeapon(weapon:GetClass()), 1, {owner = ply:SteamID64()})
	end

	local definition = Items:Get(item.def)
	local allowed, reason = self:CheckRestrictions(ply, inventory, definition)

	if allowed then
		allowed, reason = Events:Query("CanPlayerStoreWeapon", ply, weapon, item)
	end

	if allowed == false or self:Room(inventory, definition) < 1 or not self:FreeSlot(inventory) then
		if created then
			self:Discard(item)
		end

		return false, allowed == false and (reason or "inventory.blocked") or "inventory.full"
	end

	rememberClip(item, weapon)
	self:Release(item)
	takeFromHands(ply, weapon)
	self:Insert(inventory, item)
	Events:Emit("PlayerStoredWeapon", ply, item, definition)

	return true, nil, item
end

function Inventory:LeaveInWorld(item, position, dropper)
	self:SaveItem(item)

	return self:SpawnWorldItem(item, position, dropper)
end

function Inventory:PutAway(ply, item, leaving)
	local weapon = self:HeldWeapon(ply, item)
	local inventory = self:GetPlayerInventory(ply)

	if weapon then
		rememberClip(item, weapon)
	end

	self:Release(item)

	if weapon then
		takeFromHands(ply, weapon)
	end

	if inventory and self:Insert(inventory, item) == 0 then return true end
	if inventory and leaving and self:Park(inventory, item) then return true end

	self:LeaveInWorld(item, ply:GetPos() + DROP_HEIGHT, ply)

	return false
end

function Inventory:PutAwayAll(ply, leaving)
	for _, item in ipairs(self:HeldItems(ply)) do
		self:PutAway(ply, item, leaving)
	end
end

function Inventory:DropHeld(ply, item, weapon)
	local definition = Items:Get(item.def)

	rememberClip(item, weapon)
	self:Release(item)
	takeFromHands(ply, weapon)

	local entity = self:LeaveInWorld(item, self:DropPosition(ply), ply)

	if definition and definition.onDrop then
		definition.onDrop(ply, item, entity)
	end

	Events:Emit("PlayerDroppedItem", ply, item, entity)

	return entity
end

function Inventory:LoseHeld(item)
	local ply = self:WielderOf(item)
	local weapon = ply and self:HeldWeapon(ply, item)

	self:Release(item)

	if weapon then
		takeFromHands(ply, weapon)
	end

	if not item.destroyed then
		self:Discard(item)
	end
end

function Inventory:LoseAllHeld(ply)
	for _, item in ipairs(self:HeldItems(ply)) do
		self:LoseHeld(item)
	end
end

function Inventory:TakeHeld(ply, itemId, remaining)
	for _, item in ipairs(self:HeldItems(ply)) do
		if item.def == itemId and remaining > 0 then
			remaining = remaining - item.amount
			self:LoseHeld(item)
		end
	end

	return remaining
end

function Inventory:SettleDeath(ply)
	if Config:Get("inventory.deathKeepsWeapons") then
		self:PutAwayAll(ply)
	else
		self:LoseAllHeld(ply)
	end
end

function Inventory:Reconcile(item, weapon)
	if item.destroyed or not item.wielder then return end

	local ply = self:WielderOf(item)
	local exists = IsValid(weapon) and weapon.darkrpItemId == item.id

	if exists and ply and ply:GetWeapon(weapon:GetClass()) == weapon then return end

	if exists then
		rememberClip(item, weapon)
		self:Release(item)
		weapon.darkrpItemId = nil
		self:LeaveInWorld(item, weapon:GetPos(), ply)
		weapon:Remove()

		return
	end

	if ply and not ply:Alive() then
		self:SettleDeath(ply)

		return
	end

	self:LoseHeld(item)
end

function Inventory:ReconcileLater(item, weapon)
	timer.Simple(RECONCILE_DELAY, function()
		self:Reconcile(item, weapon)
	end)
end

MODULE:Hook("WeaponEquip", "mark-issued-weapons", function(weapon)
	if weapon:GetCreationTime() >= CurTime() then
		Inventory:SetIssued(weapon, true)
	end
end)

MODULE:Hook("PlayerSpawnedSWEP", "mark-spawned-weapons", function(_, weapon)
	Inventory:SetIssued(weapon, true)
end)

MODULE:Hook("DoPlayerDeath", "keep-held-weapons", function(ply)
	if Config:Get("inventory.deathKeepsWeapons") then
		Inventory:PutAwayAll(ply)
	end
end)

MODULE:Hook("PostPlayerDeath", "settle-held-weapons", function(ply)
	Inventory:SettleDeath(ply)
end)

MODULE:Hook("PlayerSilentDeath", "settle-held-weapons", function(ply)
	Inventory:SettleDeath(ply)
end)

MODULE:Hook("EntityRemoved", "reconcile-removed-weapon", function(entity)
	local item = entity.darkrpItemId and Inventory.instances[entity.darkrpItemId]

	if item and item.wielder then
		Inventory:ReconcileLater(item, entity)
	end
end)

MODULE:Hook("PlayerDroppedWeapon", "reconcile-dropped-weapon", function(_, weapon)
	local item = Inventory:ItemOfWeapon(weapon)

	if item and item.wielder then
		Inventory:ReconcileLater(item, weapon)
	end
end)

MODULE:Hook("EntityFireBullets", "wear-weapons", function(shooter)
	local wear = Config:Get("inventory.weaponWear")
	if wear <= 0 or not shooter:IsPlayer() then return end

	local item = Inventory:ItemOfWeapon(shooter:GetActiveWeapon())

	if item then
		Inventory:Damage(item, wear)
	end
end)

MODULE:On("CanDropWeapon", "check-held-item", function(_, weapon)
	local item = Inventory:ItemOfWeapon(weapon)
	local definition = item and Items:Get(item.def)

	if definition and not definition.droppable then return false, "inventory.not_droppable" end
end)

MODULE:On("DropWeapon", "drop-held-item", function(ply, weapon)
	local item = Inventory:ItemOfWeapon(weapon)
	if not item or item.wielder ~= ply then return end

	Inventory:DropHeld(ply, item, weapon)

	return true
end)

MODULE:On("PlayerLosingWeapons", "put-away-held", function(ply)
	Inventory:PutAwayAll(ply)
end)
