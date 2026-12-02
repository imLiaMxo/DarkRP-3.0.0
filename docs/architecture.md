# Architecture

## Kernel and modules

`gamemode/core` is the kernel. It knows nothing about money, jobs or doors. It provides the plumbing every module uses:

| Namespace | Role |
| --- | --- |
| `DarkRP.Events` | Event bus: `On`, `Once`, `Off`, `Emit`, `Query`, `Reduce` |
| `DarkRP.Services` | Named service tables with versions: `Provide`, `Get`, `Require`, `Replace`, `Wrap` |
| `DarkRP.Config` | Typed, validated configuration: `Define`, `Get`, `Set`, `Bind`, `Watch` |
| `DarkRP.Net` | Typed network messages with rate limiting and validation |
| `DarkRP.Vars` | Replicated per-player variables, public or private |
| `DarkRP.Database` | SQLite and MySQL behind one API, schema sync, batched writes |
| `DarkRP.Commands` | Chat and console commands with typed arguments |
| `DarkRP.Controller` | One budgeted scheduler for periodic entity work |
| `DarkRP.Modules` | Discovery, dependency resolution, loading and hot reload |
| `DarkRP.Lang` | Phrases and translations |
| `DarkRP.Log`, `DarkRP.Profiler`, `DarkRP.Compat` | Logging, timing and deprecation tracking |

Everything else is a module under `gamemode/modules/<id>/`.

## Load order

1. The kernel files load in a fixed order.
2. `darkrp_config/modules.lua` (and a legacy `disabled_defaults.lua`) run, so modules can be disabled before discovery.
3. Modules are discovered in `gamemode/modules/` and in every addon's `lua/darkrp_modules/`. An addon module with the same id as a built-in one replaces it.
4. Dependencies and version ranges are checked. A module with an unmet requirement is skipped with an error, along with anything that needs it. The rest are sorted so dependencies load first.
5. Each module's files load: shared, then server, then client, alphabetically, with any `files` listed in the manifest first. Its `entities/` and `weapons/` folders are registered.
6. `darkrp_config/*.lua` runs, then `darkrp_language/*.lua`, then `darkrp_customthings/*.lua`.
7. The `Loaded` event fires. Configuration is final from here on, but it can still change at runtime, so read it with `Config:Get` when you need it or keep a cached copy fresh with `Config:Bind`.
8. On `Initialize` the database connects, tables are synchronised and `DatabaseReady` fires.

## Players

```
PlayerInitialSpawn
  └ PlayerData runs every registered loader in parallel
      └ PlayerDataLoaded        data is in memory, client requests are accepted
client finishes loading
  └ PlayerClientReady           kernel sends config and player vars
both done
  └ PlayerReady                 modules send their initial state
...
PlayerDisconnected
  └ PlayerDataUnloading         modules queue their last writes
      └ database flush
          └ PlayerDataUnloaded  caches are released; a rejoin waits for this
```

A loader that fails or times out kicks the player rather than letting them play with missing data. Until `PlayerDataLoaded`, every client message that changes state is dropped.

## Networking

Messages are declared once, in a shared file, with typed fields:

```lua
DarkRP.Net:Define("economy/deposit", {
	to = "server",
	sequenced = true,
	alive = true,
	fields = {Net.Double, Net.Money},
	burst = 4,
	refill = 1,
})
```

For every client message the kernel enforces, in order: a global and a per-message token bucket, that the player's data is loaded, `alive` and `permission` if declared, a strictly increasing sequence number when `sequenced` is set (so a replayed packet is rejected), and that every field decodes within its bounds. Anything that fails is dropped and scored; a client that keeps sending bad traffic is kicked. Handlers therefore start from well-typed values and only have to check game rules: ownership, range, state and funds.

There is no `WriteTable`. Structured data uses `Net.Struct`, `Net.Array`, `Net.Optional`, `Net.Enum` and `Net.Map`. Names both sides already know (item ids, phrase keys, config keys) travel as a 32-bit id through `Net.Id`.

Player state uses `DarkRP.Vars`. A var is sent when it changes, to everyone or only to its owner, never on a timer.

## Persistence

Modules declare tables and the kernel creates them and adds missing columns and indexes on both databases:

```lua
MODULE:Table("darkrp_accounts", {
	columns = {
		{"id", "bigint"},
		{"owner_id", "string", length = 32},
		{"balance", "bigint"},
		{"frozen", "boolean"},
	},
	primary = {"id"},
	indexes = {{"owner_id"}},
})
```

Writes are queued and flushed together in one transaction every few seconds, when the queue grows large, when a player leaves and at shutdown. Repeated writes to the same row are merged, so a balance that changes fifty times between flushes is written once. Reads are asynchronous on both drivers.

In-memory state is authoritative while its owner is loaded. That is what makes item and money operations atomic without waiting on the database.

## Money

Balances are integers in sub units. The public `DarkRP.Economy` API takes main units and converts at the boundary. Every change goes through one function that validates the entry, checks idempotency, asks `CanTransact`, applies it and appends to the ledger. Multi-leg operations such as price plus tax are validated together and applied together or not at all.

## Items

An item instance has an id and is in exactly one place: a slot of an inventory, a player's hands as the weapon it stands for, or the world as a dropped item. Every move goes through a single place and detach primitive. Clients refer to inventories by short-lived handles and to slots by index; the server never trusts what a client says a slot contains.

## Hot reload

`darkrp reload <module>` removes everything the module registered through its `MODULE` object (hooks, events, timers, net receivers, commands), runs its files again and tells clients to do the same. Service tables survive, so cached state is kept. Write state as `Service.field = Service.field or {}` and a module is reload-safe. A module can opt out with `hotReload = false` in its manifest.
