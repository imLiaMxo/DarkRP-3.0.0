# Entities

An entity entry sells a scripted entity: a money printer, a microwave, a drug lab. This page covers selling one and writing one that behaves well inside the framework.

## Sell an entity

In `addons/darkrpmodification/lua/darkrp_customthings/shop.lua`:

```lua
DarkRP.Market:Register("microwave", {
	kind = "entity",
	name = "Microwave",
	description = "Cooks food to sell.",
	entity = "my_microwave",
	price = 400,
	max = 1,
	category = "equipment",
	jobs = {"cook"},
	command = "buymicrowave",
})
```

| Field | Meaning |
| --- | --- |
| `entity` | The entity's class name. Any scripted entity from any addon works |
| `max` | Most the buyer may own at once. Removed entities free a slot |
| `command` | Optional chat command: `/buymicrowave` |

The shared fields (`price`, `category`, `jobs`, `flags`, `permission`, `customCheck`) are described under [Shop entries](shop.md).

When a player buys it the entity is created a short distance in front of them (`market.spawnRange`), spawned, given to them as owner, and `PlayerBoughtEntity` fires with `ply, entry, entity`. If the entity cannot be created the money is refunded.

## Write an entity

An entity can live in any addon's `lua/entities/` folder. Inside a [module](../writing-modules.md) it goes in `entities/<class>/`, where the files need no `include` or `AddCSLuaFile` lines and `ENT` is already the table:

```
darkrp_modules/kitchen/
  module.lua
  entities/
    my_microwave/
      shared.lua
      init.lua
      cl_init.lua
```

`shared.lua`:

```lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Microwave"
ENT.Category = "DarkRP"
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Meals")
end
```

`init.lua`:

```lua
local Controller = DarkRP.Controller
local Inventory = DarkRP.Inventory
local COOK_INTERVAL = 45
local MAX_MEALS = 5

function ENT:Initialize()
	self:SetModel("models/props/cs_office/microwave.mdl")
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)

	Controller:Register(self, COOK_INTERVAL, function(entity) entity:Cook() end)
end

function ENT:SetBuyer(ply)
	self.buyer = ply:SteamID64()
end

function ENT:Cook()
	self:SetMeals(math.min(self:GetMeals() + 1, MAX_MEALS))
end

function ENT:Use(activator)
	if not activator:IsPlayer() or self:GetMeals() == 0 then return end
	if not Inventory:Give(activator, "food", 1) then return end

	self:SetMeals(self:GetMeals() - 1)
end
```

### What the framework looks for

Every one of these is optional. Define the ones you need.

| On the entity | Called | Purpose |
| --- | --- | --- |
| `ENT:SetBuyer(ply)` | Once, right after purchase | Remember who paid |
| `ENT:GetInspectData()` | When staff inspect it | Return a flat table of facts to show |
| `ENT:GetPersistData()` | When a placed entity is saved | Return a table to store |
| `ENT:ApplyPersistData(data)` | When a placed entity is restored | Read that table back |

### Periodic work

Do not give every entity a `Think`. Register with the controller instead; it runs due tasks from one hook inside a per-frame time budget and forgets entities when they are removed.

```lua
Controller:Register(self, 60, function(entity) entity:Produce() end)
Controller:SetInterval(self, 30)
```

`darkrp controller` shows what is registered and how long it takes.

### Ownership

The buyer is recorded as the owner, which is what prop protection, the entity limit and staff tools read.

```lua
local Ownership = DarkRP.Ownership

Ownership:GetOwner(entity)           -- SteamID64 or nil
Ownership:IsOwner(ply, entity)
Ownership:GetEntities(steamId64)
Ownership:SetOwner(entity, ply)      -- server
```

### Money

Pay out through the economy so it is logged, taxed where it should be and shows up in the player's notifications:

```lua
DarkRP.Economy:AddMoney(activator, 25, {reason = "microwave_sale", source = "kitchen"})
```

Add a phrase named `economy.reason.microwave_sale` and the notification and bank statement read properly.

## Entities staff place on the map

Entities that belong to the map rather than to a player (cash machines, workbenches, storage) are placed by staff and saved per map. Offer yours the same way:

```lua
DarkRP.World:RegisterPlaceable("my_vending_machine", {name = "my_addon.vending_label"})
```

Staff then use `/place my_vending_machine` while looking at a spot, and `/unplace` to remove one. `/placeables` lists everything that can be placed. Position, angles and whatever `GetPersistData` returns come back after a restart.

## Related

- [Shipments](shipments.md) for crates of weapons.
- [Items and crafting](items.md) if the thing should live in an inventory instead of the world.
- [Interactions](interactions.md) to add actions to an entity without writing a menu.
