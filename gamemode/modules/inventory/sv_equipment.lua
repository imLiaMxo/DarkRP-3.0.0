local MODULE = DarkRP.Modules:Get("inventory")
local Inventory = DarkRP.Inventory

local Events = DarkRP.Events
local Config = DarkRP.Config
local Items = DarkRP.Items
local ENGINE_WEAPON_PREFIX = "weapon_"
local RESTORE_DELAY = 0
local REMOVE_DELAY = 0

function Inventory:WeaponExists(class)
	if weapons.GetStored(class) then return true end

	return string.sub(class, 1, #ENGINE_WEAPON_PREFIX) == ENGINE_WEAPON_PREFIX
end

function Inventory:GiveWeapon(ply, item, definition)
	local class = definition.weapon

	if not class or item.givenWeapon or not ply:Alive() then return end
	if not self:WeaponExists(class) or ply:HasWeapon(class) or self:IsItemBroken(item) then return end

	local weapon = ply:Give(class, true)
	if not IsValid(weapon) then return end

	if weapon:GetOwner() ~= ply then
		weapon:Remove()

		return
	end

	weapon.darkrpItemId = item.id
	weapon:SetClip1(item.meta.clip or definition.defaultClip or 0)
	item.givenWeapon = true
end

function Inventory:CaptureClip(ply, item, definition)
	local weapon = item.givenWeapon and definition.weapon and ply:GetWeapon(definition.weapon)

	if not IsValid(weapon) or weapon.darkrpItemId ~= item.id then return nil end

	item.meta.clip = weapon:Clip1()

	return weapon
end

function Inventory:TakeWeapon(ply, item, definition)
	local weapon = self:CaptureClip(ply, item, definition)

	item.givenWeapon = nil

	if weapon then
		ply:StripWeapon(definition.weapon)
	end
end

function Inventory:AfterPlaced(inventory, item)
	if inventory.type ~= "equipment" then return end

	local holder = self:HolderOf(inventory)
	local definition = Items:Get(item.def)

	if not holder or not definition then return end

	self:GiveWeapon(holder, item, definition)

	if definition.onEquip then
		definition.onEquip(holder, item)
	end

	Events:Emit("PlayerEquippedItem", holder, item, definition)
end

function Inventory:AfterDetached(inventory, item)
	if inventory.type ~= "equipment" then return end

	local holder = self:HolderOf(inventory)
	local definition = Items:Get(item.def)

	if not holder or not definition then return end

	self:TakeWeapon(holder, item, definition)

	if definition.onUnequip then
		definition.onUnequip(holder, item)
	end

	Events:Emit("PlayerUnequippedItem", holder, item, definition)
end

function Inventory:EquippedItems(ply)
	local equipment = self:GetEquipment(ply)
	if not equipment then return {} end

	return self:ItemList(equipment)
end

function Inventory:GetEquipped(ply, slotName)
	local equipment = self:GetEquipment(ply)
	local slot = self:EquipmentSlotIndex(slotName)

	return equipment and slot and equipment.items[slot] or nil
end

function Inventory:RestoreEquipment(ply)
	for _, item in ipairs(self:EquippedItems(ply)) do
		local definition = Items:Get(item.def)
		local weapon = definition and definition.weapon and ply:GetWeapon(definition.weapon)
		local stillHeld = IsValid(weapon) and weapon.darkrpItemId == item.id

		if definition and not stillHeld then
			item.givenWeapon = nil
			self:GiveWeapon(ply, item, definition)
		end
	end
end

function Inventory:StripEquipment(ply)
	for _, item in ipairs(self:EquippedItems(ply)) do
		local definition = Items:Get(item.def)

		if definition then
			self:TakeWeapon(ply, item, definition)
		end
	end
end

function Inventory:CaptureClips(ply)
	for _, item in ipairs(self:EquippedItems(ply)) do
		local definition = Items:Get(item.def)

		if definition and self:CaptureClip(ply, item, definition) then
			self:SaveItem(item)
		end
	end
end

function Inventory:RevalidateEquipment(ply)
	local equipment = self:GetEquipment(ply)
	if not equipment then return end

	for _, item in ipairs(self:ItemList(equipment)) do
		local definition = Items:Get(item.def)
		local allowed = definition and self:CheckRestrictions(ply, equipment, definition)

		if definition and not allowed and not self:Stow(ply, item) then
			self:DropToWorld(ply, item, item.amount)
		end
	end
end

local function restoreLater(ply)
	timer.Simple(RESTORE_DELAY, function()
		if not IsValid(ply) or not ply:Alive() then return end

		Inventory:RestoreEquipment(ply)
	end)
end

MODULE:Hook("PlayerSpawn", "restore-equipment", function(ply)
	restoreLater(ply)
end)

MODULE:Hook("DoPlayerDeath", "remember-clips", function(ply)
	Inventory:CaptureClips(ply)
end)

MODULE:Hook("PlayerSwitchWeapon", "remember-clip", function(ply, previous)
	if not IsValid(previous) or not previous.darkrpItemId then return end

	local item = Inventory.instances[previous.darkrpItemId]

	if item then
		item.meta.clip = previous:Clip1()
	end
end)

MODULE:Hook("PlayerDroppedWeapon", "reclaim-item-weapon", function(_, weapon)
	if not IsValid(weapon) or not weapon.darkrpItemId then return end

	local item = Inventory.instances[weapon.darkrpItemId]

	if item then
		item.meta.clip = weapon:Clip1()
		item.givenWeapon = nil
	end

	SafeRemoveEntityDelayed(weapon, REMOVE_DELAY)
end)

MODULE:Hook("EntityFireBullets", "wear-weapons", function(shooter)
	if not shooter:IsPlayer() then return end

	local weapon = shooter:GetActiveWeapon()
	local item = IsValid(weapon) and weapon.darkrpItemId and Inventory.instances[weapon.darkrpItemId]
	if not item then return end

	Inventory:Damage(item, Config:Get("inventory.weaponWear"))
end)

MODULE:On("PlayerChangedJob", "revalidate-equipment", function(ply)
	Inventory:RevalidateEquipment(ply)
	restoreLater(ply)
end)

MODULE:On("PlayerDataLoaded", "restore-after-load", function(ply)
	restoreLater(ply)
end)
