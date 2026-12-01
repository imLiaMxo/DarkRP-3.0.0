# Developer tools

The `devtools` module is a set of commands for looking inside a running server. Every command works from the server console as `darkrp <command>`, and in game from chat or the developer console for anyone with the matching permission.

| Permission | Allows | Default |
| --- | --- | --- |
| `dev.console` | Reading state and watching the live log | superadmin |
| `dev.config` | Changing configuration, log levels and tracing | superadmin |
| `dev.profiler` | Running the profiler and resetting counters | superadmin |
| `dev.reload` | Reloading, enabling and disabling modules | superadmin |

## The in-game console

`darkrp_devconsole` in the client console, or the **Developer** tab of the F4 menu, opens a window with the server's log streamed live. Filter it by level, category or text, and type commands into the line at the bottom exactly as you would after `darkrp` in the server console.

Long output from any command is paged into this console rather than flooding chat.

## Modules

| Command | Shows or does |
| --- | --- |
| `darkrp modules` | Every module with its version, state and load time |
| `darkrp module <id>` | One module's manifest, dependencies, files and dependents |
| `darkrp depcheck` | Missing dependencies, version mismatches and API range problems |
| `darkrp api` | The framework API version and the range each module targets |
| `darkrp reload <id>` | Hot reloads a module on the server and every client |
| `darkrp disablemodule <id>` | Unloads a module that nothing else requires |
| `darkrp enablemodule <id>` | Loads a module that was disabled or unloaded |

### Hot reload

`darkrp reload bounties` removes everything the module registered through its `MODULE` object (hooks, event listeners, timers, net receivers, commands), runs its files again and tells every client to do the same. Edit, save, reload; no map change.

Service tables survive a reload, so state kept on the service is still there afterwards. Write it this way and a module is reload-safe:

```lua
local Bounties = MODULE:Service("Bounties")

Bounties.active = Bounties.active or {}
```

A module that cannot be reloaded safely says so with `hotReload = false` in its manifest.

## Events and services

| Command | Shows or does |
| --- | --- |
| `darkrp events` | Every event with its listener count and description |
| `darkrp listeners <event>` | The listeners of one event in the order they run |
| `darkrp services` | Every service with its version and the module that owns it |
| `darkrp trace events on` | Prints every event as it fires. `off` stops it |
| `darkrp trace net on` | Prints every network message as it is sent or received |

## Configuration

| Command | Shows or does |
| --- | --- |
| `darkrp config list [prefix]` | Keys and their current values |
| `darkrp config get <key>` | One key: value, type, where the value came from, default, limits |
| `darkrp config set <key> <value>` | Changes it and stores the change in the database |
| `darkrp config reset <key>` | Back to the file or default value |
| `darkrp config reload` | Reads the stored values again |

## Profiler

The profiler times everything that goes through the framework: event listeners, hooks added with `MODULE:Hook`, timers, net handlers, commands and database queries. It costs nothing while it is off.

```
darkrp profiler start
darkrp profiler report
darkrp profiler report event 20
darkrp profiler stop
darkrp profiler reset
```

`report` takes a category (`event`, `hook`, `timer`, `net`, `command`, `database`) and a row limit. Each row shows calls, total time, average and the slowest single call.

That profiles the server. For your own client, type `darkrp_devprofiler start` and `darkrp_devprofiler stop` in the client console; `darkrp_devprofiler report [category]` prints the result there.

Time your own code under a name of your choosing:

```lua
local Profiler = DarkRP.Profiler

Profiler:Measure("bounties", "expire", function()
	Bounties:ExpireOld()
end)

local fast = Profiler:Wrap("bounties", "lookup", function(id) return Bounties.active[id] end)
```

## Network and database

| Command | Shows or does |
| --- | --- |
| `darkrp netstats [limit]` | Messages ordered by bytes: count, size, how many were dropped and why |
| `darkrp netreset` | Zeroes the network counters |
| `darkrp dbstats` | Driver, query counts, slow queries and the size of the write queue |
| `darkrp dbflush` | Writes every queued change now |
| `darkrp controller` | What the entity controller is running and how long it takes |

A message with a high dropped count in `netstats` is either being spammed by a client or sent faster than its rate limit by your own code.

## Dumps

| Command | Shows |
| --- | --- |
| `darkrp dump player [target]` | What the framework knows about a player: identity, state, job and vars |
| `darkrp dump entity` | The entity you are looking at: class, owner and its `GetInspectData` |
| `darkrp dump vars` | Every replicated player var and who can see it |

## Logging

```lua
MODULE:Info("loaded %d bounties", count)
MODULE:Warn("bounty %s has no target", id)
MODULE:Error("could not save bounty %s", id)
MODULE:Debug("tick took %.2fms", elapsed)
```

Outside a module, `DarkRP.Log:Info(category, message, ...)` and its siblings do the same with a category you name. The levels are `debug`, `info`, `warn` and `error`; `debug` is hidden until you ask for it:

```
darkrp loglevel debug
darkrp loglevel debug bounties
darkrp loglevel info
```

To send log lines somewhere else, such as a file or a webhook:

```lua
DarkRP.Log:Subscribe("my-addon/discord", function(entry)
	if entry.level >= DarkRP.Log.LEVELS.error then
		MyAddon:PostToDiscord(entry.category, entry.message)
	end
end)
```

## Deprecations

```
darkrp compat
```

lists every deprecated or unsupported call made so far, with the file and line that made it and how often. It is how you find what is still using the DarkRP 2 API. Mark your own old functions the same way:

```lua
MyAddon.OldName = DarkRP.Compat:Wrap("MyAddon.OldName", "MyAddon:NewName", function(...)
	return MyAddon:NewName(...)
end)
```

## Interface

| Command | Does |
| --- | --- |
| `darkrp_ui_showcase` | Lays out every control of the UI kit on screen |
| `darkrp_menu [tab]` | Opens the main menu, optionally on a tab |

See [Interface](../interface.md) for the kit itself.

## Staff tools that help developers

The **Admin** tab of the F4 menu has an audit log of who did what and when, and an investigation view per player.

| Command | Does |
| --- | --- |
| `/inspect` | Shows what the framework knows about the entity you look at |
| `/access <player>` | Lists a player's groups and permission overrides |
