# Interactions

An interaction is something a player can do to whatever they are looking at: give money to a player, search them, buy a door, open a container. Instead of every addon reading the E key itself, addons register interactions and the gamemode shows the right ones.

Players hold **F2** or **G** to open the menu for their target. When only one interaction applies it can run straight away.

## Register one

In a shared file such as `darkrp_customthings/interactions.lua`:

```lua
DarkRP.Interactions:Register("my_addon.tip", {
	label = "Tip",
	target = "player",
	order = 15,
	cooldown = 3,
	filter = function(ply, target) return DarkRP.Economy:CanAfford(ply, 5) end,
	action = function(ply, target)
		DarkRP.Economy:Pay(ply, target, 5, {source = "tip"})
	end,
})
```

`filter` runs on both sides and decides what is offered; keep it cheap. `action` runs on the server, after the server has repeated every check itself: range, line of sight, permission, cooldown and `filter`. A client cannot trigger an interaction it was not offered.

## Fields

| Field | Type | Meaning |
| --- | --- | --- |
| `label` | string | Text or a phrase key |
| `target` | string | `player`, `entity`, `vehicle`, `property`, or a kind you register |
| `classes` | list | Narrows `entity` to classes: `{"my_microwave", "my_prefix_*"}` |
| `order` | number | Position in the menu, lowest first |
| `range` | number | Furthest distance. Defaults to the interaction range setting |
| `cooldown` | number | Seconds before the same player can use it again |
| `permission` | string | Permission node needed |
| `filter` | function | `function(ply, target)` returning `true` to offer it |
| `prompt` | table | Ask for input first. See below |
| `action` | function | `function(ply, target, input)`, server side |
| `clientAction` | function | `function(target)`, client side, for things that only open a menu |

## Asking for input

```lua
DarkRP.Interactions:Register("my_addon.fine", {
	label = "Issue a fine",
	target = "player",
	filter = function(ply) return DarkRP.Jobs:HasFlag(ply, "police") end,
	prompt = {type = "money", title = "Fine", label = "Amount"},
	action = function(officer, target, amount)
		DarkRP.Police:Fine(officer, target, amount)
	end,
})
```

| `prompt.type` | `input` is |
| --- | --- |
| `money` | A positive amount in main units |
| `number` | A number |
| `text` | A trimmed string |

The server validates the input before `action` sees it.

## Targets

```lua
DarkRP.Interactions:RegisterTargetKind("corpse", function(entity)
	return entity:GetClass() == "prop_ragdoll" and entity:GetNWBool("IsCorpse")
end)

DarkRP.Interactions:Register("my_addon.loot", {
	label = "Search body",
	target = "corpse",
	action = function(ply, body) MyAddon:Loot(ply, body) end,
})
```

For one of your own entities there is no need for a kind; use `target = "entity"` with `classes`.

## Opening a menu

When the interaction only needs to show something on the client, skip the server round trip:

```lua
DarkRP.Interactions:Register("my_addon.menu", {
	label = "Open the vending machine",
	target = "entity",
	classes = {"my_vending_machine"},
	clientAction = function(machine) MyAddon:OpenMenu(machine) end,
})
```

## From code

```lua
local Interactions = DarkRP.Interactions

Interactions:GetAvailable(ply, target)        -- what this player would be offered
Interactions:Run(ply, "my_addon.tip", target) -- server: run one, with every check
Interactions:Remove("my_addon.tip")
```

| Event | Kind | Arguments |
| --- | --- | --- |
| `CanPlayerInteract` | query | `ply, definition, target` |
| `PlayerInteracted` | notification | `ply, definition, target, input` |
| `InteractionRegistered` | notification | `definition` |

## Player profile

Interacting with a player can open a small profile card. Add your own line to it on the client:

```lua
DarkRP.Interactions:RegisterProfileField("my_addon.reputation", {
	label = "Reputation",
	order = 50,
	value = function(target) return tostring(target:GetNWInt("Reputation")) end,
})
```
