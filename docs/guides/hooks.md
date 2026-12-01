# Hooks and events

The gamemode announces what happens through its own event bus, `DarkRP.Events`. Listening to events is how an addon reacts to the game, forbids things and adjusts values without editing any gamemode file. Every event is listed in the [event reference](../reference/events.md).

Events come in three kinds. Which kind an event is decides what your return value does.

## Notifications

Something happened. Listen and react; return values are ignored.

```lua
DarkRP.Events:On("PlayerBoughtDoor", "my-addon/log-doors", function(ply, door, price)
	print(ply:Nick() .. " bought a door for " .. DarkRP.Currency:FormatMajor(price))
end)
```

The second argument is an id you choose. Registering the same id again replaces the listener, which is what makes reloading a file safe. Prefix it with your addon's name.

## Queries

The gamemode is asking permission. Return nothing to have no opinion. Return `false` to forbid it, with a phrase that tells the player why.

```lua
DarkRP.Events:On("CanPlayerChangeJob", "my-addon/police-limit", function(ply, job)
	if job.flags.police and player.GetCount() < 6 then
		return false, "my_addon.not_enough_players"
	end
end)
```

The first listener to return a value decides, and the rest are not asked. That is why you should only return when you mean it: a listener that returns `true` "to be safe" silences every other addon.

Query names start with `Can`. The common ones:

| Query | Asked before |
| --- | --- |
| `CanPlayerChangeJob` | Joining a job |
| `CanPlayerBuy` | Buying from the shop |
| `CanPlayerBuyDoor` | Buying a door or vehicle |
| `CanTransact` | Any movement of money |
| `CanPlayerHoldItem`, `CanPlayerUseItem`, `CanPlayerDropItem` | Inventory actions |
| `CanPlayersTrade` | Starting a trade |
| `CanPlayerCraft` | Starting a recipe |
| `CanPlayerArrest`, `CanPlayerBeWanted` | Police actions |
| `CanPlayerChat`, `CanPlayerHearChat`, `CanPlayerSpeak` | Text and voice |
| `CanPlayerInteract` | Any interaction |

## Filters

The gamemode hands you a value and uses whatever comes back. Return a replacement to change it, or nothing to leave it alone. Every listener runs, each receiving the result of the one before.

```lua
DarkRP.Events:On("ModifySalary", "my-addon/weekend-bonus", function(amount, ply, job)
	if os.date("%w") == "0" then
		return amount * 1.5
	end
end)
```

| Filter | Value |
| --- | --- |
| `ModifySalary` | A salary about to be paid. Arguments: `amount, ply, job` |
| `ModifyJobModel` | The player model a job is about to apply. Arguments: `model, ply, job` |
| `FilterChatText` | A chat message about to be sent. Arguments: `text, ply, channelId` |

Prices have their own, more specific mechanism: `DarkRP.Economy.Prices:AddModifier`, described under [Shop entries](shop.md#prices).

## Order

Listeners run from highest priority to lowest, and in the order they were added when priorities are equal. The default is `0`.

```lua
DarkRP.Events:On("CanPlayerBuy", "my-addon/vip-override", function(ply, entry)
	if ply:IsUserGroup("vip") then return true end
end, {priority = 100})
```

Use a high priority to decide before others, a low one to see what is left.

## Listening once, and stopping

```lua
DarkRP.Events:Once("DatabaseReady", "my-addon/setup", function() ... end)
DarkRP.Events:Off("PlayerBoughtDoor", "my-addon/log-doors")
```

## Inside a module

Use the module object instead. It prefixes ids with the module's id and removes every listener when the module unloads or reloads.

```lua
local MODULE = DarkRP.Modules:Get("bounties")

MODULE:On("PlayerArrested", "pay-bounty", function(target, officer)
	Bounties:Claim(target, officer)
end)

MODULE:On("CanPlayerBuy", "block-hunted", function(ply) ... end, 50)
```

The fourth argument of `MODULE:On` is the priority.

## Garry's Mod hooks

Engine and base gamemode hooks (`PlayerSpawn`, `EntityTakeDamage`, `HUDPaint`) are still ordinary hooks. From an addon use `hook.Add` as always. From a module use `MODULE:Hook`, which is tracked and profiled:

```lua
MODULE:Hook("EntityTakeDamage", "protect-spawn", function(target, damage)
	if target:IsPlayer() and target.inSpawn then
		return true
	end
end)
```

The same rule applies here as for queries: only return a value when you mean to override, because returning from a hook stops every other addon's handler from running.

## Firing your own

Events are just names. Fire one and other addons can extend yours the same way you extend the gamemode.

```lua
local Events = DarkRP.Events

Events:Emit("BountyPlaced", ply, target, amount)

local allowed, reason = Events:Query("CanPlaceBounty", ply, target, amount)
if allowed == false then return false, reason end

amount = Events:Reduce("ModifyBounty", amount, ply, target)
```

Name notifications after what happened (`BountyPlaced`), queries after the question (`CanPlaceBounty`) and filters after the value (`ModifyBounty`). Describe them so they show up in `darkrp events`:

```lua
Events:Describe("BountyPlaced", "A player placed a bounty. Arguments: ply, target, amount.")
```

For anything sensitive, emit `Audit` and the audit module records it:

```lua
Events:Emit("Audit", "bounties", "placed", {actor = ply, target = target, data = {amount = amount}})
```

## Player lifecycle

These are the events most addons start from.

| Event | When |
| --- | --- |
| `PlayerDataLoaded` | The player's data is in memory. Requests from the client are accepted from here |
| `PlayerClientReady` | Their client finished loading |
| `PlayerReady` | Both of the above. Send your initial state now |
| `PlayerDataUnloading` | They are leaving. Queue your last database writes |
| `PlayerDataUnloaded` | Their data is saved and released |

Do not use `PlayerInitialSpawn` to give a player something stored in the database; their data has not loaded yet. Use `PlayerReady`.

## Debugging

```
darkrp events                 every event with its listener count
darkrp listeners CanPlayerBuy the listeners of one event, in the order they run
darkrp trace events on        print every event as it fires
```

An error inside a listener is reported with a stack trace and does not stop the other listeners.

## DarkRP 2 hooks

With the `legacy` module enabled the old hook names are fired from the new events, so existing addons keep reacting: `playerBoughtDoor`, `OnPlayerChangedTeam`, `playerArrested`, `playerWalletChanged`, `playerCanChangeTeam`, `canBuyShipment` and the rest. The mapping is under [Migrating from DarkRP 2](../migrating-from-darkrp-2.md#api-equivalents).
