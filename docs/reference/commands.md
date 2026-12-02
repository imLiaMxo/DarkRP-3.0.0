# Command reference

Every command works in chat with a `/` or `!` prefix and in the console as `darkrp <command>`. Commands with a permission can always be run from the server console.

| Command | Permission | Description |
| --- | --- | --- |
| `/a <message>` |  | Speak on the Staff channel. |
| `/abandonhit` |  | Give up your current contract. The customer is refunded. |
| `/access <target>` | `permissions.view` | Show the groups and overrides of a player. |
| `/addagenda <text>` |  | Add a line to your job's agenda. |
| `/addgroup <target> <group> [duration]` | `permissions.manage` | Change the permission groups of a player. |
| `/addjailpos` | `police.manage` | Add a jail position where you are standing. |
| `/addlaw <law>` |  | Pass a new law. |
| `/addmoney <target> <amount>` | `economy.manage` | Give cash to a player. |
| `/addowner <player>` |  | Give another player keys to a property you own. |
| `/addspawn <job>` | `jobs.spawns` | Add another spawn for a job where you are standing. |
| `/advert <message>` |  | Speak on the Advert channel. |
| `/agenda [text]` |  | Write your job's agenda. Use // between lines; leave it empty to clear. |
| `/api` | `dev.console` | Show the framework API version and the range each module targets. |
| `/balance` |  | List your accounts and balances. |
| `/ban <target> <duration> [reason]` | `admin.ban` | Ban a player. A duration of 0 is permanent. |
| `/blockmodel [model]` | `dpp.manage` | Add a model to the model list. Without a model, uses the entity you are looking at. |
| `/bring <target>` | `admin.teleport` | Teleport a player to you. |
| `/broadcast <message>` |  | Speak on the Broadcast channel. |
| `/buddy <target>` |  | Share your entities with a player, or stop sharing if you already do. |
| `/business <action> [rest]` |  | Manage your business: create, info, hire, fire, leave, wage, role, deposit, withdraw, price, placeshop, close. |
| `/buy <item>` |  | Buy something from the shop by its id. |
| `/buydoor` |  | Buy the door or vehicle you are looking at. |
| `/cancelhit <hitman>` | `hitman.manage` | Cancel a hitman's contract and refund the customer. |
| `/cancelvotes` | `voting.manage` | Cancel every vote that is running. |
| `/channels` |  | List your radio channels. |
| `/cleanup <target>` | `dpp.cleanup` | Remove every entity owned by a player. |
| `/cleanupdisconnected` | `dpp.cleanup` | Remove the entities of every player who has left. |
| `/clearinventory <target>` | `inventory.manage` | Destroy everything a player is carrying. |
| `/clearjailpos` | `police.manage` | Remove every jail position on this map. |
| `/cloak [target]` | `admin.cloak` | Toggle invisibility for a player or yourself. |
| `/compat` | `dev.console` | List deprecated and unsupported API usage with call sites. |
| `/config <action> [key] [value]` | `dev.console` | Inspect and change configuration: list [prefix], get, set, reset or reload. |
| `/controller` | `dev.console` | Show the entity controller workload. |
| `/craft` |  | Open the list of things you can craft by hand. |
| `/creategroup <id> <parent> <weight> [name]` | `permissions.manage` | Create a permission group that inherits from another. |
| `/dbflush` | `dev.config` | Write every queued database change now. |
| `/dbstats` | `dev.console` | Show database driver, query and write queue statistics. |
| `/deletegroup <id>` | `permissions.manage` | Delete a permission group. |
| `/demote <target> <reason>` |  | Start a vote to demote a player from their job. |
| `/demotelicense <target> <reason>` |  | Start a vote to take away a player's gun licence. |
| `/deny <target> <node> [duration]` | `permissions.manage` | Give or deny a single permission to a player. |
| `/depcheck` | `dev.console` | Validate module dependencies, optional versions and API ranges. |
| `/disablemodule <module>` | `dev.reload` | Unload a module that nothing else requires. |
| `/doorgroup <group>` | `property.manage` | Assign the door you are looking at to a door group, or none. |
| `/doorownable` | `property.manage` | Toggle whether the door you are looking at can be owned. |
| `/doorprice <price>` | `property.manage` | Override the price of the door you are looking at, or reset it. |
| `/doortitle [title]` |  | Set the title of a property you own. |
| `/drop` |  | Drop the weapon you are holding. |
| `/dropmoney <amount>` |  | Drop cash on the ground. |
| `/dump <subject> [target]` | `dev.console` | Dump framework state: player [target], entity (the one you look at) or vars. |
| `/enablemodule <module>` | `dev.reload` | Load a module that was disabled or unloaded. |
| `/events` | `dev.console` | List framework events with listener counts and descriptions. |
| `/fine <target> <amount> [reason]` |  | Fine a nearby player. |
| `/forcesell` | `property.manage` | Release the property you are looking at from its owner. |
| `/freeze <target>` | `admin.freeze` | Stop a player from moving. |
| `/g <message>` |  | Speak on the Group channel. |
| `/gag <target> <duration> [reason]` | `admin.gag` | Stop a player from using voice chat. A duration of 0 lasts until lifted. |
| `/give <amount>` |  | Hand cash to the player you are looking at. |
| `/giveitem <target> <item> [amount]` | `inventory.manage` | Give an item to a player. |
| `/givelicense [target]` |  | Give a gun licence to a player. |
| `/god [target]` | `admin.god` | Toggle god mode for a player or yourself. |
| `/goto <target>` | `admin.teleport` | Teleport to a player. |
| `/grant <target> <node> [duration]` | `permissions.manage` | Give or deny a single permission to a player. |
| `/groupperm <group> <node> <state>` | `permissions.manage` | Allow, deny or clear a permission on a group. |
| `/groups` | `permissions.view` | List the permission groups. |
| `/help` |  | Available commands: |
| `/history <target>` | `admin.history` | List the punishments a player has received. |
| `/hitprice <amount>` |  | Set the fee you charge for a contract. |
| `/holster` |  | Put the weapon you are holding away in your inventory. |
| `/inspect` | `admin.inspect.entity` | Show details about the entity you are looking at. |
| `/inventory` |  | Open your inventory. |
| `/job <job>` |  | Change to another job. |
| `/jobban <target> <job> [duration] [reason]` | `jobs.manage` | Ban a player from a job. |
| `/jobunban <target> <job>` | `jobs.manage` | Lift a job ban. |
| `/kick <target> [reason]` | `admin.kick` | Kick a player from the server. |
| `/listeners <event>` | `dev.console` | List the listeners of one event in the order they run. |
| `/lockdown` |  | Start a city-wide lockdown. |
| `/loglevel <level> [category]` | `dev.config` | Set the minimum log level, optionally for one category. |
| `/looc <message>` |  | Speak on the Local out of character channel. |
| `/lottery [cost]` |  | Start a lottery. Everyone is asked whether they want a ticket at the price you set. |
| `/me <message>` |  | Speak on the Action channel. |
| `/migratelegacy [mode]` | `legacy.migrate` | Import DarkRP 2 wallets, names, door settings and jail positions. Add "dry" to preview. |
| `/module <module>` | `dev.console` | Show the manifest, dependencies, files and dependents of a module. |
| `/modules` | `dev.console` | List every module with its version, state and load time. |
| `/mute <target> <duration> [reason]` | `admin.mute` | Stop a player from using text chat. A duration of 0 lasts until lifted. |
| `/name <name>` |  | Change your roleplay name. |
| `/netreset` | `dev.profiler` | Reset the network counters. |
| `/netstats [limit]` | `dev.console` | Show per-message network counters ordered by bytes. |
| `/noclip [target]` | `admin.noclip` | Toggle noclip for a player or yourself. |
| `/ooc <message>` |  | Speak on the Out of character channel. |
| `/pardon <id>` | `admin.unban` | Lift a single punishment by its id. |
| `/pay <target> <amount>` |  | Hand cash to a nearby player by name. |
| `/payfine` |  | Pay the fine you were given. |
| `/place <class>` | `world.manage` | Place a persistent entity where you are looking. |
| `/placeables` | `world.manage` | List the entities that can be placed. |
| `/playtime [target]` |  | Show how long you or another player has played. |
| `/pm <target> <message>` |  | Send a private message. |
| `/profiler <action> [category] [limit]` | `dev.profiler` | Control the profiler: start, stop, reset or report [category] [limit]. |
| `/r <message>` |  | Speak on the Radio channel. |
| `/radio <channel> <message>` |  | Speak on a named radio channel. |
| `/radiovoice` |  | Toggle talking over your radio. |
| `/reload <module>` | `dev.reload` | Hot reload a module on the server and on every client. |
| `/removegroup <target> <group>` | `permissions.manage` | Remove a player from a permission group. |
| `/removelaw <number>` |  | Repeal a law by its number. |
| `/removeowner <player>` |  | Take back keys you gave to another player. |
| `/removespawn <job>` | `jobs.spawns` | Remove every spawn of a job on this map. |
| `/reply <message>` |  | Reply to your last private message. |
| `/requesthit <hitman> <target>` |  | Offer a hitman a contract on a player. |
| `/requestlicense [official]` |  | Ask the official you are looking at for a gun licence. |
| `/resetlaws` |  | Restore the default laws. |
| `/return [target]` | `admin.teleport` | Send a player back to where they were before the last teleport. |
| `/revoke <target> <node>` | `permissions.manage` | Remove a permission override from a player. |
| `/revokelicense [target]` |  | Take a gun licence away from a player. |
| `/saveplaced` | `world.manage` | Save the current position of the persistent entity you are looking at. |
| `/sellalldoors` |  | Sell every property you own. |
| `/selldoor` |  | Sell the door or vehicle you are looking at. |
| `/services` | `dev.console` | List registered services with their version and owner. |
| `/setgroup <target> <group> [duration]` | `permissions.manage` | Change the permission groups of a player. |
| `/setjob <target> <job>` | `jobs.manage` | Put a player into a job, ignoring limits. |
| `/setlicense <target>` | `jobs.manage` | Give a player a gun licence from anywhere. |
| `/setmoney <target> <amount>` | `economy.manage` | Set the cash a player is carrying. |
| `/setname <target> <name>` | `admin.setname` | Force a roleplay name on a player. |
| `/setplaytime <target> <duration>` | `admin.playtime` | Set how long a player has played. |
| `/setspawn <job>` | `jobs.spawns` | Make a job spawn where you are standing, replacing its other spawns. |
| `/settax <tax> <percent>` | `economy.tax` | Change a tax rate. |
| `/slay <target>` | `admin.slay` | Kill a player. |
| `/spectate [target]` | `admin.spectate` | Watch a player, or roam freely when no player is given. |
| `/takeitem <target> <item> [amount]` | `inventory.manage` | Take an item from a player. |
| `/takemoney <target> <amount>` | `economy.manage` | Remove cash from a player. |
| `/tax <tax> <percent>` |  | Set a tax rate as mayor. |
| `/tp [target]` | `admin.teleport` | Teleport a player, or yourself, to where you are looking. |
| `/trace <subject> <state>` | `dev.config` | Turn tracing of events or net traffic on or off. |
| `/trade <target>` |  | Ask a nearby player to trade. |
| `/unarrest <target>` |  | Release a nearby player from arrest. |
| `/unban <target>` | `admin.unban` | Lift every active ban on a player. |
| `/unblockmodel <model>` | `dpp.manage` | Remove a model from the model list. |
| `/unfreeze <target>` | `admin.freeze` | Let a frozen player move again. |
| `/ungag <target>` | `admin.gag` | Let a gagged player use voice chat again. |
| `/unlockdown` |  | End the lockdown. |
| `/unmute <target>` | `admin.mute` | Let a muted player use text chat again. |
| `/unplace` | `world.manage` | Remove the persistent entity you are looking at. |
| `/unsetlicense <target>` | `jobs.manage` | Take a player's gun licence from anywhere. |
| `/unspectate` |  | Stop spectating and return to where you were. |
| `/unwanted <target>` |  | Clear a player's wanted status. |
| `/voicemode [mode]` |  | Change how far your voice carries. |
| `/vote <question>` |  | Ask everyone on the server a yes or no question. |
| `/w <message>` |  | Speak on the Whisper channel. |
| `/wanted <target> <reason>` |  | Mark a player as wanted by the police. |
| `/warn <target> [reason]` | `admin.warn` | Give a player a formal warning. |
| `/warrant <target> <reason>` |  | Request a search warrant for a player. |
| `/y <message>` |  | Speak on the Yell channel. |
