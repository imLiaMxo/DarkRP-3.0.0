# Shop entries

The Shop tab of the F4 menu lists entries. Each entry sells one thing: an entity, a shipment, an inventory item, ammunition or a vehicle. This page covers what all of them share. [Entities](entities.md) and [Shipments](shipments.md) have pages of their own.

## Add an entry

In `addons/darkrpmodification/lua/darkrp_customthings/shop.lua`:

```lua
local Market = DarkRP.Market

Market:Register("toolkit", {
	kind = "item",
	name = "Repair Toolkit",
	item = "toolkit",
	price = 220,
	category = "equipment",
})
```

The first argument is the entry's id. Players can also buy by id from chat: `/buy toolkit`.

## Kinds

| Kind | Sells | Needs |
| --- | --- | --- |
| `entity` | A scripted entity that appears in front of the buyer | `entity` |
| `shipment` | A crate holding several of one weapon or item | `item` or `weapon`, `amount` |
| `item` | An inventory item, or a weapon that goes into the inventory as its own item | `item` or `weapon` |
| `ammo` | Ammunition straight into the buyer's reserve | `ammoType`, `amount` |
| `vehicle` | A vehicle from the spawn menu's vehicle list | `vehicle` |

## Fields every kind has

| Field | Type | Default | Meaning |
| --- | --- | --- | --- |
| `kind` | string | required | One of the kinds above |
| `name` | string | the id | Shown in the shop. May be a phrase key |
| `description` | string | none | A second line under the name |
| `price` | number | `0` | In main units, before sales tax |
| `category` | string | `general` | Entries are grouped by category |
| `sortOrder` | number | `100` | Position inside the category, lowest first |
| `max` | number | none | Most a player may own at once. Entities and vehicles only |
| `jobs` | list | none | Job ids that may buy it |
| `flags` | list | none | Job flags that may buy it: `{"dealer"}` |
| `permission` | string | none | Permission node needed to buy it |
| `customCheck` | function | none | `function(ply)` returning `false` to hide and refuse |
| `command` | string | none | A chat command that buys it: `command = "buyprinter"` |

An entry with both `jobs` and `flags` is open to anyone matching either. Players who cannot buy an entry do not see it.

## Ammunition

```lua
Market:Register("ammo_pistol", {
	kind = "ammo",
	name = "Pistol rounds",
	ammoType = "Pistol",
	amount = 30,
	price = 30,
	category = "ammo",
})
```

`ammoType` is the engine's ammo name: `Pistol`, `SMG1`, `Buckshot`, `357`, `AR2`, `XBowBolt`, `RPG_Round`, `Grenade`, or one a weapon pack registers.

## Items

```lua
Market:Register("health_kit", {
	kind = "item",
	name = "Health kit",
	item = "health_kit",
	amount = 1,
	price = 150,
	category = "supplies",
})
```

`item` is an [inventory item](items.md) id; the purchase goes into the buyer's [inventory](inventory.md) and is refused if it does not fit. Set `weapon` to a weapon class as well, or instead: the weapon's own item is used when `item` is missing or unknown, and the weapon is spawned in front of the buyer only when the inventory module is disabled.

## Vehicles

```lua
Market:Register("jeep", {
	kind = "vehicle",
	name = "Jeep",
	vehicle = "Jeep",
	price = 4500,
	max = 1,
	category = "vehicles",
})
```

`vehicle` is the key in the game's vehicle list, the same name the spawn menu uses. The buyer becomes the owner and can lock it with their keys.

## Prices

The price a player sees is the entry's `price` run through the price system, plus sales tax (`economy.tax.sales`). Change a price without touching the entry, from `darkrp_config/settings.lua`:

```lua
DarkRP.Config:Set("economy.prices", {
	["market:toolkit"] = 180,
	["market:money_printer"] = 1500,
})
```

Or change it in code for some players or some moments:

```lua
DarkRP.Economy.Prices:AddModifier("my-addon/dealer-discount", function(price, key, ply)
	if string.StartsWith(key, "market:shipment_") and DarkRP.Jobs:HasFlag(ply, "dealer") then
		return price * 0.9
	end
end)
```

## Changing and removing built-in entries

Remove one in `darkrp_config/modules.lua`, before the modules load. The first argument is the group the entry belongs to:

```lua
DarkRP.Defaults:Disable("entities", "money_printer")
DarkRP.Defaults:Disable("shipments", "shipment_smg")
DarkRP.Defaults:Disable("ammo", "ammo_357")
DarkRP.Defaults:Disable("items", "lockpick")
```

Replace one by registering the same id again in `darkrp_customthings/shop.lua`.

| Group | Built-in ids |
| --- | --- |
| `entities` | `money_printer` |
| `shipments` | `shipment_pistol`, `shipment_smg`, `shipment_shotgun`, `shipment_revolver` |
| `ammo` | `ammo_pistol`, `ammo_smg`, `ammo_buckshot`, `ammo_357` |
| `items` | `health_kit`, `food`, `armor`, `lockpick` |

## From code

```lua
local Market = DarkRP.Market

Market:Get("toolkit")
Market:GetAll()                  -- sorted by category, then order
Market:Visible(ply)              -- what this player may buy
Market:GetPrice(entry, ply)      -- before tax, in main units
Market:Buy(ply, "toolkit")       -- server: ok, phrase, receipt, result
Market:CountOwned(ply, entry)    -- server
```

| Event | Kind | Arguments |
| --- | --- | --- |
| `CanPlayerBuy` | query | `ply, entry` |
| `PlayerPurchased` | notification | `ply, entry, receipt, result` |
| `PlayerBoughtEntity` | notification | `ply, entry, entity` |
| `PlayerBoughtShipment` | notification | `ply, entry, shipment` |
| `PlayerBoughtItem` | notification | `ply, entry, item` |
| `PlayerBoughtAmmo` | notification | `ply, entry` |
| `PlayerBoughtVehicle` | notification | `ply, entry, vehicle` |

`receipt` is `{price, tax, total}`. `result` is whatever was delivered: the entity, the item id or the ammo type.

```lua
DarkRP.Events:On("CanPlayerBuy", "my-addon/no-printers-in-lockdown", function(ply, entry)
	if entry.id == "money_printer" and DarkRP.Police:IsLockdown() then
		return false, "my_addon.shop_closed"
	end
end)
```

### A new kind

A kind is a delivery: a function that hands over what was bought and returns it, or returns `nil` to have the purchase refunded. Declare the kind in a shared file and its delivery on the server.

```lua
DarkRP.Market.KINDS.pet = true

if SERVER then
	DarkRP.Market:RegisterDelivery("pet", {
		check = function(ply, entry) return not IsValid(ply.pet), "my_addon.one_pet" end,
		deliver = function(ply, entry) return MyAddon:SpawnPet(ply, entry.species) end,
	})
end
```
