# DarkRP 3

A from-scratch rewrite of DarkRP for Garry's Mod. Same sandbox roleplay: join as a citizen, pick a job, earn money, buy property, run a business, enforce or break the law. The difference is underneath: a small kernel, independent modules, consistent service APIs and server-authoritative everything.

It is DarkRP, not an RPG framework. There are no characters, attributes, skills, levels or quests.

## Status

This is the base. Every module is implemented and covered by an automated harness that runs the real gamemode code for both realms against a mock Garry's Mod API, on SQLite and on a real MariaDB server. It has **not yet been run inside a real Garry's Mod server**, so expect a shake-down pass. The interface is drawn entirely in Lua with shader-based rounded shapes, blur and shadows (RNDX); no HTML panels are used anywhere. See [Interface](docs/interface.md).

## Install

1. Clone this repository into `garrysmod/gamemodes/darkrp`.
2. Copy `extras/darkrpmodification` into `garrysmod/addons/`. That is where you configure the server and add your own jobs, items and modules.
3. Start the server with `+gamemode darkrp`.
4. From the server console, make yourself an owner: `darkrp setgroup <steamid> superadmin`.

An existing DarkRP 2 `darkrpmodification` addon can be dropped in as it is. See [Migrating from DarkRP 2](docs/migrating-from-darkrp-2.md).

## Layout

```
darkrp.txt                  gamemode manifest
gamemode/
  init.lua, cl_init.lua     entry points
  core/                     the kernel
    foundation/             versioning, logging, events, services, compat, language
    net/                    typed codecs, message definitions, rate limiting
    config/                 central configuration
    state/                  replicated player vars
    database/               SQLite and MySQL drivers, schema sync, batched writes
    commands/               chat and console command routing
    entities/               the entity controller
    modules/                module loader, dependency resolution, hot reload
  modules/<id>/             one folder per module
    module.lua              manifest
    sh_*.lua sv_*.lua cl_*.lua
    ui/                     panels
    entities/, weapons/     scripted entities owned by the module
content/materials/darkrp/   interface icons and gradients
extras/darkrpmodification/  the addon you edit
templates/module/           copy this to start a module
examples/                   small standalone addons
docs/                       the wiki: guides, reference and the site that renders them
```

## What is in the box

| Area | Modules |
| --- | --- |
| Foundation | `playerdata`, `permissions`, `audit`, `notifications`, `preferences`, `interface`, `hud`, `world` |
| Economy | `economy`, `market`, `business`, `property` |
| Items | `inventory`, `trading`, `crafting` |
| Roles | `jobs`, `voting`, `police`, `hitman`, `agendas`, `lottery` |
| Social | `chat`, `voice`, `interaction`, `scoreboard` |
| Building and rules | `dpp`, `rules` |
| Staff and developers | `admin`, `devtools` |
| Compatibility | `legacy` |

Each one can be disabled, replaced by an addon module with the same id, or extended through events and services.

## A taste of the API

```lua
DarkRP.Economy:AddMoney(ply, 500.53, {
	reason = "business_sale",
	source = "business_system",
})

DarkRP.Events:On("PlayerBoughtDoor", "my-addon/log-doors", function(ply, door, price)
	print(ply:Nick(), "bought a door for", DarkRP.Currency:FormatMajor(price))
end)

DarkRP.Interactions:Register("my-addon.salute", {
	label = "my-addon.salute",
	target = "player",
	action = function(ply, target)
		DarkRP.Notify:Info(target, "my-addon.saluted", ply:Nick())
	end,
})
```

Money is stored in sub units (pence, cents) as integers and accepted in main units, so `500.53` is exact. Every movement is a ledger entry with a reason, a source and an optional idempotency key.

## Documentation

The [wiki](docs/README.md) covers everything: adding jobs, shop entries, entities and shipments, writing modules, and a reference for every hook, function, command and config key. It is plain Markdown in `docs/`, and `docs/index.html` turns it into a searchable site styled like the in-game interface. Enable GitHub Pages for the `docs` folder, or run `python -m http.server` inside it.

- Start: [Getting started](docs/getting-started.md), [Configuration](docs/guides/configuration.md), [Architecture](docs/architecture.md)
- Adding content: [Jobs](docs/guides/jobs.md), [Shop entries](docs/guides/shop.md), [Entities](docs/guides/entities.md), [Shipments](docs/guides/shipments.md), [Items and crafting](docs/guides/items.md), [Doors](docs/guides/doors.md), [Chat](docs/guides/chat.md), [Interactions](docs/guides/interactions.md), [Language](docs/guides/language.md)
- Development: [Writing modules](docs/writing-modules.md), [Hooks and events](docs/guides/hooks.md), [Services](docs/services.md), [Interface](docs/interface.md), [Developer tools](docs/guides/developer-tools.md), [Migrating from DarkRP 2](docs/migrating-from-darkrp-2.md), [DarkRP 2 converter](docs/tools/converter.md)
- Reference: [functions](docs/reference/functions.md), [events](docs/reference/events.md), [configuration](docs/reference/config.md), [commands](docs/reference/commands.md), [permissions](docs/reference/permissions.md), [modules](docs/reference/modules.md)

Bundled third-party work is listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
