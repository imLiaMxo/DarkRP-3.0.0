# Permission reference

Nodes are granted to the group in the *Default* column and every group that inherits from it. Change them with `darkrp groupperm <group> <node> allow|deny|clear`, or per player with `darkrp grant` / `darkrp deny` (both accept a duration). Wildcards such as `admin.*` are supported.

| Node | Default | Description |
| --- | --- | --- |
| `admin.audit.view` | admin | Read the audit and staff activity logs. |
| `admin.ban` | admin | Ban players for a limited time. |
| `admin.ban.permanent` | admin | Ban players permanently or beyond the temporary limit. |
| `admin.cloak` | admin | Toggle invisibility. |
| `admin.freeze` | moderator | Freeze and unfreeze players. |
| `admin.gag` | moderator | Gag and ungag voice chat. |
| `admin.god` | admin | Toggle god mode. |
| `admin.history` | moderator | View the punishment history of a player. |
| `admin.inspect.access` | admin | Inspect the job, groups and permissions of a player. |
| `admin.inspect.economy` | admin | Inspect the accounts and transactions of a player. |
| `admin.inspect.entities` | moderator | Inspect the entities a player owns. |
| `admin.inspect.entity` | moderator | Inspect the entity you are looking at. |
| `admin.inspect.items` | admin | Inspect the inventories of a player. |
| `admin.investigate` | moderator | View the identity and punishments of any player. |
| `admin.kick` | moderator | Kick players. |
| `admin.menu` | moderator | Open the administration menu. |
| `admin.mute` | moderator | Mute and unmute text chat. |
| `admin.noclip` | moderator | Toggle noclip for yourself or others. |
| `admin.notify` | moderator | Receive staff announcements. |
| `admin.playtime` | superadmin | Change the recorded playtime of a player. |
| `admin.setname` | admin | Force a roleplay name on a player. |
| `admin.slay` | admin | Kill players. |
| `admin.spectate` | moderator | Spectate players. |
| `admin.teleport` | moderator | Teleport to, bring and return players. |
| `admin.unban` | admin | Lift bans. |
| `admin.warn` | moderator | Warn players. |
| `business.manage` | admin | Close any business and inspect its staff and finances. |
| `chat.broadcast` | admin | Send server-wide broadcasts without being the mayor. |
| `chat.bypass_limits` | admin | Ignore chat cooldowns and flood protection. |
| `chat.mention_everyone` | admin | Alert every player at once with @everyone. |
| `chat.staff` | moderator | Read and answer the staff channel. |
| `dev.config` | superadmin | Change configuration, log levels and tracing at runtime. |
| `dev.console` | superadmin | Read framework state, run inspection commands and watch the live server log. |
| `dev.profiler` | superadmin | Start, stop and read the profiler and reset diagnostic counters. |
| `dev.reload` | superadmin | Hot reload, enable and disable modules. |
| `dpp.cleanup` | admin | Remove the entities of other players. |
| `dpp.drive` | admin | Drive entities from the context menu. |
| `dpp.limits.bypass` | superadmin | Ignore the prop limit, the spawn cooldown and anti-spam. |
| `dpp.manage` | superadmin | Change the blocked model list in game. |
| `dpp.properties.restricted` | admin | Use context menu properties that are restricted by the server. |
| `dpp.spawn.effects` | admin | Spawn effects. |
| `dpp.spawn.entities` | admin | Spawn scripted entities from the spawn menu. |
| `dpp.spawn.npcs` | admin | Spawn NPCs. |
| `dpp.spawn.props` | user | Spawn props. |
| `dpp.spawn.ragdolls` | admin | Spawn ragdolls. |
| `dpp.spawn.restricted` | superadmin | Spawn entity classes that are reserved for the gamemode. |
| `dpp.spawn.vehicles` | admin | Spawn vehicles from the spawn menu. |
| `dpp.spawn.weapons` | admin | Spawn or give weapons from the spawn menu. |
| `dpp.tools` | user | Use the tool gun. |
| `dpp.tools.restricted` | admin | Use tools that are restricted by the server. |
| `dpp.touch.others` | admin | Move, edit and damage entities owned by other players. |
| `dpp.touch.players` | admin | Pick up players with the physics gun. |
| `dpp.touch.world` | superadmin | Move and edit entities that belong to the map. |
| `economy.inspect` | admin | View the accounts and transactions of other players. |
| `economy.manage` | superadmin | Set balances, tax rates and freeze accounts. |
| `economy.tax` | superadmin | Change tax rates up to the configured limit. |
| `hitman.manage` | admin | Cancel the contract of any hitman. |
| `inventory.inspect` | admin | View the items other players are holding. |
| `inventory.manage` | superadmin | Give and take items, clear inventories and open locked containers. |
| `jobs.manage` | admin | Force players into jobs and ban or unban them from jobs. |
| `jobs.playtime.bypass` | admin | Join jobs without the playtime they require. |
| `jobs.spawns` | superadmin | Set where each job spawns on the map. |
| `legacy.job.admin` | admin | Take jobs that DarkRP 2 marked as admin only. |
| `legacy.job.superadmin` | superadmin | Take jobs that DarkRP 2 marked as superadmin only. |
| `legacy.migrate` | nobody | Import DarkRP 2 player data into the new tables. |
| `lottery.start` | admin | Start a lottery without being the mayor, and ignore the wait between lotteries. |
| `market.manage` | superadmin | Buy anything regardless of job restrictions and limits. |
| `permissions.manage` | superadmin | Create groups and change who has which permissions. |
| `permissions.view` | admin | Inspect the groups and permissions of other players. |
| `police.manage` | admin | Set jail positions and override police restrictions. |
| `police.officer` | nobody | Use police powers without holding a police job. |
| `property.keys.all` | admin | Lock and unlock any door. |
| `property.manage` | superadmin | Change which doors can be owned, their groups and prices, and force sales. |
| `rules.noclip` | admin | Use noclip. |
| `voting.manage` | admin | Cancel running votes, and start polls without waiting. |
| `voting.poll` | user | Start a poll with /vote. |
| `world.manage` | superadmin | Place and remove persistent map entities. |
