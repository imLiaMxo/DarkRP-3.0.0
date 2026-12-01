# Configuration

Every setting lives in one place, has a type and a default, and is checked before it is accepted. This page covers changing settings as a server owner and defining them as a developer. The full list is in the [configuration reference](../reference/config.md).

## Set values

In `addons/darkrpmodification/lua/darkrp_config/settings.lua`:

```lua
DarkRP.Config:SetMany({
	["interface.serverName"] = "My DarkRP Server",
	["economy.startingMoney"] = 500,
	["economy.tax.sales"] = 5,
	["jobs.paydayInterval"] = 300,
	["property.maxDoors"] = 20,
})
```

A value of the wrong type or outside its limits is logged and ignored; the default stays. A key no loaded module defines is reported at startup, which catches typos.

## Change them while the server runs

```
darkrp config list economy
darkrp config get economy.tax.sales
darkrp config set economy.tax.sales 7.5
darkrp config reset economy.tax.sales
darkrp config reload
```

Runtime changes are stored in the database and win over the files, so they survive a restart. `reset` removes the stored value. In game, `list` and `get` need the `dev.console` permission and `set`, `reset` and `reload` need `dev.config`. The server console needs neither.

## Turn modules off

In `darkrp_config/modules.lua`, which runs before anything is loaded:

```lua
DarkRP.Modules:Disable("crafting")
DarkRP.Modules:Disable("legacy")
```

A module that another enabled module requires cannot be disabled; `darkrp depcheck` explains what depends on what. The same file is where built-in content is switched off:

```lua
DarkRP.Defaults:Disable("jobs", "hobo")
DarkRP.Defaults:Disable("shipments", "shipment_smg")
```

## The database

In `darkrp_config/sv_database.lua`. The `sv_` prefix keeps it on the server; it is never sent to players.

```lua
DarkRP.Database:Configure({
	driver = "mysql",
	host = "127.0.0.1",
	port = 3306,
	username = "darkrp",
	password = "secret",
	database = "darkrp",
	pool = 4,
	serverId = 0,
})
```

Leave the file as it ships to use the built-in SQLite database. MySQL needs [MySQLOO 9](https://github.com/FredyH/MySQLOO). Give each server sharing a database its own `serverId` from 0 to 15.

## Prices

Anything with a price is looked up by key, so prices can change without editing what is being sold.

```lua
DarkRP.Config:Set("economy.prices", {
	["market:money_printer"] = 1500,
	["item:toolkit"] = 180,
	["property:door"] = 45,
})
```

| Prefix | Covers |
| --- | --- |
| `market:<id>` | Shop entries |
| `item:<id>` | Item base values |
| `property:door`, `property:vehicle` | Property |

## Define a setting

In a shared file of your module:

```lua
MODULE:Config("bounties.minimum", {
	type = "money",
	default = 100,
	min = 1,
	max = 100000,
	replicated = true,
	category = "bounties",
	description = "Smallest bounty a player can place.",
})
```

| Field | Meaning |
| --- | --- |
| `type` | See the table below. Defaults to `string` |
| `default` | Required. Must itself be valid |
| `min`, `max` | Limits for numeric types |
| `maxLength` | Longest accepted string |
| `options` | The allowed values of an `enum` |
| `replicated` | `true` sends the value to clients. Leave it off for anything players should not see |
| `category` | Groups keys in `darkrp config list` and the reference |
| `description` | One sentence shown in listings |

| Type | Value |
| --- | --- |
| `string` | Text |
| `number` | Any number |
| `integer` | A whole number |
| `money` | An amount in main units |
| `duration` | Seconds. Accepts `30m`, `2h`, `7d` from the console |
| `boolean` | `true` or `false` |
| `enum` | One of `options` |
| `color` | A `Color` |
| `list` | An array |
| `map` | A table of keys and values |

## Read a setting

```lua
local Config = DarkRP.Config

Config:Get("bounties.minimum")
```

Configuration can change at any moment, so read it when you need it rather than once at load. For values used every frame, keep a local copy fresh instead:

```lua
local minimum

Config:Bind("bounties.minimum", "bounties/minimum", function(value)
	minimum = value
end)
```

`Bind` calls the function straight away and again on every change. `Watch` only calls it on changes. Both take an id so a reload replaces the old listener rather than adding a second.

On the client only replicated keys exist; `Get` returns `nil` for the rest.

## Player preferences

Settings that belong to a player rather than the server are preferences. They show up in the Preferences tab on their own and follow the player between servers that share a database.

```lua
DarkRP.Preferences:Define("bounties.alerts", {
	type = "boolean",
	default = true,
	category = "general",
	label = "bounties.pref_alerts",
})

DarkRP.Preferences:Get(ply, "bounties.alerts")   -- server
DarkRP.Preferences:Get("bounties.alerts")        -- client
```

The types are the same as for configuration, plus `key` for a key binding.
