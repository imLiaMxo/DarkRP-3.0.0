# Writing modules

Copy `templates/module` to `addons/<your addon>/lua/darkrp_modules/<id>/` and rename the id. It is a complete working module: config, a permission, a typed net message, a service, a command, an interaction, a menu tab and an entity.

## Manifest

`module.lua` returns a table:

```lua
return {
	id = "bounties",
	name = "Bounties",
	version = "1.2.0",
	api = ">=3.0.0",
	author = "You",
	description = "Players place bounties on each other.",
	dependencies = {economy = ">=1.0.0", playerdata = ">=1.0.0"},
	optional = {interaction = ">=1.0.0", police = "^1.0"},
	conflicts = {"oldbounties"},
	files = {"sh_config.lua", "sv_service.lua"},
}
```

| Field | Meaning |
| --- | --- |
| `id` | Unique id. Using the id of a built-in module replaces it |
| `api` | Range of gamemode versions the module supports |
| `dependencies` | Modules that must be loaded first, with version ranges |
| `optional` | Modules loaded first when present |
| `conflicts` | Modules that must not be loaded alongside |
| `replaces` | Ids this module stands in for |
| `files` | Files to load first, in order. Everything else loads after, by realm then name |
| `hotReload` | Set to `false` if the module cannot be reloaded safely |

Version ranges accept `>=1.2.0`, `<2.0.0`, `^1.2`, `~1.2.3`, exact versions, `*`, and several comparators separated by spaces.

File realm comes from the name: `sv_` server, `cl_` client, `sh_` or no prefix shared. Server files are never sent to clients.

## The MODULE object

Start every file with:

```lua
local MODULE = DarkRP.Modules:Get("bounties")
```

Register through it and the loader can clean up and reload your module.

| Call | Purpose |
| --- | --- |
| `MODULE:Service(name)` | Get or create a service table, published as `DarkRP.<name>` |
| `MODULE:Config(key, definition)` | Define a config key |
| `MODULE:Permission(node, definition)` | Define a permission node |
| `MODULE:Phrases(language, table)` | Add phrases |
| `MODULE:Var(name, definition)` | Define a replicated player var |
| `MODULE:Table(name, definition)` | Declare a database table (server) |
| `MODULE:Migration(version, run)` | A one-off data migration (server) |
| `MODULE:Hook(event, id, callback)` | `hook.Add`, namespaced and tracked |
| `MODULE:On(event, id, callback, priority)` | Listen to a framework event |
| `MODULE:Receive(message, callback)` | Handle a net message |
| `MODULE:Timer(id, delay, repetitions, callback)` | A tracked timer |
| `MODULE:Command(name, definition)` | A chat and console command (server) |
| `MODULE:OnUnload(callback)` | Run when the module is unloaded |
| `MODULE:Info/Warn/Error/Debug(format, ...)` | Log under the module's name |

Only return a value from a `MODULE:Hook` callback when you mean to override the default; returning `false` blocks every other addon.

## Services and state

```lua
local Bounties = MODULE:Service("Bounties")

Bounties.active = Bounties.active or {}

function Bounties:Place(ply, target, amount)
	...
end
```

Keeping state on the service with `or {}` is what makes hot reload safe.

Other code reaches you through `DarkRP.Bounties`, or `DarkRP.Services:Get("Bounties")` when you might not be loaded. Use the same guard for your own optional dependencies:

```lua
local police = DarkRP.Services:Get("Police")

if police and police:IsWanted(target) then
	...
end
```

## Per-player data

Small values go in the key-value store, which is loaded with the player and written in batches:

```lua
DarkRP.PlayerData:Set(ply, "bounties_claimed", 3)
DarkRP.PlayerData:Get(ply, "bounties_claimed", 0)
```

For your own tables, register a loader and call `done(true)` or `done(false)`:

```lua
DarkRP.PlayerData:RegisterLoader("bounties", function(ply, steamId, done)
	DarkRP.Database:Select("darkrp_bounties", {where = {target = steamId}}, function(rows)
		Bounties.active[steamId] = rows
		done(true)
	end, function() done(false) end)
end)
```

Save on `PlayerDataUnloading`, not on `PlayerDisconnected`, and release caches on `PlayerDataUnloaded`.

## Networking

Declare messages in a shared file, handle them in a realm file:

```lua
DarkRP.Net:Define("bounties/place", {
	to = "server",
	sequenced = true,
	alive = true,
	cooldown = 2,
	fields = {Net.Player, Net.Money},
})

MODULE:Receive("bounties/place", function(ply, target, amount)
	Bounties:Request(ply, target, DarkRP.Currency:ToMajor(amount))
end)
```

The handler receives decoded, bounds-checked values. You still check the game rules. Mark every client request that changes state as `sequenced`.

Codecs: `Net.UInt(bits)`, `Net.Int(bits)`, `Net.Bool`, `Net.Float`, `Net.Double`, `Net.Money`, `Net.String(maxLength)`, `Net.Id`, `Net.LooseId`, `Net.Entity`, `Net.Player`, `Net.EntityIndex`, `Net.PlayerIndex`, `Net.Vector`, `Net.Angle`, `Net.Color`, `Net.Enum(options)`, `Net.Optional(codec)`, `Net.Array(codec, maxCount)`, `Net.Struct(fields)`, `Net.Map`, `Net.Custom(write, read)`.

## Commands

```lua
MODULE:Command("bounty", {
	description = "Place a bounty on a player.",
	playerOnly = true,
	cooldown = 5,
	args = {
		{name = "target", type = "player"},
		{name = "amount", type = "money"},
		{name = "reason", type = "text", optional = true},
	},
	run = function(ply, args)
		Bounties:Request(ply, args.target, args.amount, args.reason)
	end,
})
```

Argument types: `string`, `text` (the rest of the line), `number`, `integer`, `boolean`, `duration`, `steamid`, `player`, `money`, `job`. Add `permission = "node"` to restrict a command and `audit = true` to record each use. The console caller is an invalid entity and passes every permission check.

Reply with `DarkRP.Commands:Reply(ply, "success", "bounties.placed", ...)`, which shows a notification to a player and prints to the console otherwise.

## Entities

Put scripted entities in `entities/<class>/` and weapons in `weapons/<class>/`, each with any of `shared.lua`, `init.lua`, `cl_init.lua`. `ENT` or `SWEP` is the table. No `include` or `AddCSLuaFile` lines are needed.

For periodic work use the controller rather than `Think`:

```lua
function ENT:Initialize()
	DarkRP.Controller:Register(self, 30, function(entity) entity:Produce() end)
end
```

It runs due tasks from one hook, within a per-frame time budget, and forgets entities when they are removed.

Expose `ENT:GetInspectData()` returning a flat map to show details in the staff inspector, and `ENT:GetPersistData()` / `ENT:ApplyPersistData(data)` to save state for placed entities.

## Events

```lua
DarkRP.Events:Emit("BountyPlaced", ply, target, amount)

local allowed, reason = DarkRP.Events:Query("CanPlaceBounty", ply, target, amount)
if allowed == false then return false, reason end

amount = DarkRP.Events:Reduce("ModifyBounty", amount, ply, target)
```

Emit an `Audit` event for anything sensitive and the audit module records it:

```lua
DarkRP.Events:Emit("Audit", "bounties", "placed", {actor = ply, target = target, data = {amount = amount}})
```

## Replacing or extending a built-in module

- **Replace**: ship a module with the same `id`. It must provide the same services.
- **Extend**: depend on the module and listen to its events, or wrap a method:

```lua
DarkRP.Services:Wrap("Economy", "PaySalary", function(original, economy, ply, amount, options)
	return original(economy, ply, amount * 2, options)
end)
```

- **Disable**: list the id in `darkrp_config/modules.lua`.
