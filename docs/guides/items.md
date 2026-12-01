# Items and crafting

Items live in inventories: a player's bag, their equipment slots, a stash, a container. Each item has a definition, registered once, and instances that players actually hold.

## Add an item

In `addons/darkrpmodification/lua/darkrp_customthings/items.lua`:

```lua
DarkRP.Items:Register("toolkit", {
	name = "Repair Toolkit",
	description = "Restores the durability of the weapon you are holding.",
	model = "models/props_c17/tools_wrench01a.mdl",
	category = "equipment",
	weight = 2,
	stack = 3,
	price = 220,
	onUse = function(ply, item)
		ply:SetArmor(100)

		return 1
	end,
})
```

Registering an item does not put it in the shop. Add a [shop entry](shop.md) with `kind = "item"` for that.

## Fields

| Field | Type | Default | Meaning |
| --- | --- | --- | --- |
| `name` | string | the id | May be a phrase key |
| `description` | string | none | Shown in the tooltip |
| `model` | string | a box | World model when dropped |
| `category` | string | `misc` | Used for grouping and price categories |
| `weight` | number | `0` | Per item, against the inventory's weight limit |
| `stack` | number | `1` | Most per slot |
| `rarity` | string | `common` | `common`, `uncommon`, `rare`, or one you register |
| `price` | number | none | Base value, used by businesses and as a price key `item:<id>` |
| `maxDurability` | number | none | Gives each instance durability. Forces `stack = 1` |
| `equipSlot` | string | none | Slot it can be worn in: `primary`, `secondary`, `melee`, `armor`, `accessory` |
| `weapon` | string | none | Weapon class given while it is equipped |
| `illegal` | boolean | `false` | Found by police searches |
| `tradeable` | boolean | `true` | Can be offered in a trade |
| `droppable` | boolean | `true` | Can be dropped on the ground |
| `serialized` | boolean | `false` | Every instance gets a unique serial number. Forces `stack = 1` |
| `defaultMeta` | table | none | Starting metadata for new instances |
| `restrictions` | table | none | See below |

### Callbacks

| Callback | Arguments | Return |
| --- | --- | --- |
| `onUse` | `ply, item` | How many to consume, or `false` to cancel |
| `canUse` | `ply, item` | `false` to refuse |
| `onEquip` | `ply, item` | |
| `onUnequip` | `ply, item` | |
| `onDrop` | `ply, item, entity` | |

`item` is the instance: `item.id`, `item.def` (the definition id), `item.amount`, `item.durability`, `item.meta`, `item.serial`.

### Restrictions

```lua
restrictions = {
	jobs = {"medic"},
	flags = {"police"},
	permission = "items.riot_shield",
	maxPerInventory = 2,
	inventoryTypes = {"player"},
	check = function(holder, inventory, definition) return holder:Alive() end,
}
```

## Rarities

```lua
DarkRP.Items:RegisterRarity("legendary", {
	name = "Legendary",
	color = Color(250, 204, 21),
	order = 40,
})
```

## Working with inventories

All of these run on the server and return `ok, problemPhrase`.

```lua
local Inventory = DarkRP.Inventory

Inventory:Give(ply, "toolkit", 2)
Inventory:Take(ply, "toolkit", 1)
Inventory:Count(ply, "toolkit")
Inventory:CanFit(ply, "toolkit", 3)
Inventory:GiveOrDrop(ply, "toolkit", 1)
```

`Give` fails when there is no room, so nothing is ever lost silently. Use `GiveOrDrop` when the player must receive the item one way or another.

Your own storage:

```lua
Inventory:RegisterType("locker", {slots = 12, maxWeight = 30, persistent = true})

local locker = Inventory:Create("locker", "entity", self:EntIndex())

Inventory:AddViewer(ply, locker, {anchor = self})
```

`AddViewer` opens it for the player and closes it when they walk away from the anchor.

## Recipes

In `addons/darkrpmodification/lua/darkrp_customthings/recipes.lua`:

```lua
DarkRP.Crafting:RegisterRecipe("toolkit", {
	name = "Repair Toolkit",
	inputs = {{"scrap_metal", 4}, {"electronics", 1}},
	tools = {"hammer"},
	outputs = {{"toolkit", 1}},
	station = "workbench",
	time = 12,
	jobs = {"mechanic"},
})
```

| Field | Meaning |
| --- | --- |
| `inputs` | Items consumed: `{id, amount}` pairs |
| `tools` | Item ids that must be held but are not consumed |
| `outputs` | Items produced: `{id, amount}` pairs |
| `station` | Station id it needs. Leave out for crafting by hand with `/craft` |
| `time` | Seconds, multiplied by `crafting.timeScale` |
| `jobs`, `flags` | Who may craft it |
| `check` | `function(ply, recipe, station)` returning `false` to refuse |

Ingredients and space for the result are checked before the timer starts and again when it finishes. Moving away from the station cancels the job and nothing is consumed.

### Stations

```lua
DarkRP.Crafting:RegisterStation("forge", {
	name = "Forge",
	classes = {"my_forge"},
})
```

Any entity whose class is listed opens the station's recipes when used. The built-in `workbench` station is the `darkrp_workbench` entity, which staff place with `/place darkrp_workbench`.

## Events

| Event | Kind | Arguments |
| --- | --- | --- |
| `CanPlayerHoldItem` | query | `holder, definition, inventory` |
| `CanPlayerUseItem` | query | `ply, item, definition` |
| `CanPlayerDropItem` | query | `ply, item, amount` |
| `CanPlayerCraft` | query | `ply, recipe, station` |
| `PlayerUsedItem` | notification | `ply, item, definition` |
| `PlayerDroppedItem` | notification | `ply, item, entity` |
| `PlayerPickedUpItem` | notification | `ply, definition, amount, entity` |
| `PlayerCraftedItem` | notification | `ply, recipe, produced` |

The full list is in the [event reference](../reference/events.md).

## Settings

`inventory.playerSlots`, `inventory.playerWeight`, `inventory.blockedItems`, `inventory.maxWorldItems` and `crafting.timeScale` are the ones most servers touch. See the [configuration reference](../reference/config.md).
