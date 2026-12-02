# Getting started

## Requirements

- A Garry's Mod dedicated server.
- Optional: [MySQLOO 9](https://github.com/FredyH/MySQLOO) if you want MySQL. Without it the server uses the built-in SQLite database.

## Installing

1. Clone the repository into `garrysmod/gamemodes/darkrp`.
2. Copy `extras/darkrpmodification` to `garrysmod/addons/darkrpmodification`.
3. Launch with `+gamemode darkrp +map <your rp map>`.

## The first administrator

Permissions live in the database. Give yourself the top group from the **server console**:

```
darkrp setgroup <steamid or steamid64> superadmin
```

Groups listed in `settings/users.txt` are honoured too when a group with the same name exists (`permissions.trustNativeGroups`).

The default groups are `user` → `moderator` → `admin` → `superadmin`, each inheriting from the one before. Useful commands:

```
darkrp groups
darkrp creategroup <id> <parent> <weight> [name]
darkrp groupperm <group> <node> allow|deny|clear
darkrp addgroup <steamid> <group> [duration]
darkrp grant <steamid> <node> [duration]
darkrp access <steamid>
```

Durations look like `30m`, `2h`, `7d`. A bare number is minutes.

## Configuration

Everything is configured from `addons/darkrpmodification/lua/`:

| File | Purpose |
| --- | --- |
| `darkrp_config/modules.lua` | Modules to disable |
| `darkrp_config/settings.lua` | Values for the central configuration |
| `darkrp_config/sv_database.lua` | Database driver and credentials. Server only, never sent to clients |
| `darkrp_customthings/*.lua` | Your jobs, items, shop entries, recipes and interactions |
| `darkrp_language/*.lua` | Phrases and translations |
| `darkrp_modules/<id>/` | Your own modules |

Every key is listed in the [configuration reference](reference/config.md). Values are validated against their definition; a rejected value is logged and the default is kept. A key that no loaded module defines is reported at startup.

Settings can also be changed while the server runs. Runtime changes are stored in the database and win over the files:

```
darkrp config list economy
darkrp config get economy.tax.sales
darkrp config set economy.tax.sales 7.5
darkrp config reset economy.tax.sales
darkrp config reload
```

### Currency

```lua
DarkRP.Config:SetMany({
	["currency.symbol"] = "€",
	["currency.symbolAfter"] = true,
	["currency.decimals"] = 2,
	["currency.thousands"] = ".",
	["currency.decimalMark"] = ",",
})
```

Balances are stored in sub units. Decide on `currency.decimals` before the server has data; changing it later changes what every stored balance means. Use `0` for a currency without sub units.

### MySQL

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

`pool` is the number of connections. Writes go through one connection in order; reads are spread over the rest. Give each server that shares a database a different `serverId` (0 to 15) so generated ids never collide. Tables are created and extended automatically on start.

## Setting up a map

These need `world.manage`, `police.manage` or `property.manage`, which `superadmin` has.

```
/place darkrp_atm            cash machine where you are looking
/place darkrp_workbench      crafting station
/place darkrp_stash          personal storage
/place darkrp_container      shared container
/placeables                  everything that can be placed
/unplace                     remove the placed entity you are looking at
/addjailpos                  add a jail position where you stand
/doorownable                 toggle whether the door you look at can be bought
/doorgroup police            reserve a door for a door group
/doorprice 250               override the price of one door
```

Placed entities, door settings and jail positions are saved per map.

## Playing

| Key | Action |
| --- | --- |
| F1 | Commands list |
| F2 or G | Interaction menu for what you are looking at |
| F3 | Toggle the cursor |
| F4 | Main menu: jobs, shop, inventory, business, laws, prop protection, preferences |
| Hold C | Inventory along the bottom of the screen |
| I | Inventory window |
| Tab | Scoreboard |

Keys other than the F keys can be changed in the Preferences tab. All commands are in the [command reference](reference/commands.md).

## Developer tools

```
darkrp modules               status of every module
darkrp depcheck              dependency and version problems
darkrp reload <module>       hot reload one module
darkrp profiler start        then: darkrp profiler report
darkrp netstats              traffic per message
darkrp dbstats               queries, slow queries, pending writes
darkrp compat                deprecated API usage with call sites
darkrp_devconsole            in-game console with live server logs
```
