# Module reference

| Module | Version | Requires | Optional | Description |
| --- | --- | --- | --- | --- |
| `admin` | 1.0.0 | audit, interface, permissions, playerdata | dpp, economy, hud, interaction, inventory, jobs, notifications, world | Punishments with history, moderation commands, spectating, investigation and audit viewing. |
| `agendas` | 1.0.0 | jobs, playerdata | audit, hud, interface, notifications | Shared notes a leading job writes for the jobs that follow it, shown on their HUD. |
| `audit` | 1.0.0 |  |  | Append-only trail of administrative, economic and security events. |
| `business` | 1.0.0 | economy, permissions, playerdata | interaction, interface, inventory, jobs, notifications, world | Player owned businesses with a bank account, staff, wages and stocked shop counters. |
| `chat` | 1.2.0 | permissions, playerdata | audit, economy, hud, interaction, interface, jobs, notifications, preferences | Proximity chat, radio, groups, private messages and adverts, shown in a chat box with formatting, mentions and name tags, and a bubble above players who are typing. |
| `crafting` | 1.0.0 | inventory, playerdata | economy, interface, jobs, notifications, world | Recipes that turn items into other items, by hand or at a workbench. |
| `devtools` | 1.0.0 | interface, permissions | audit, economy, notifications, playerdata | Console commands, live log streaming, profiling reports and state dumps for developers. |
| `dpp` | 1.0.0 | permissions, playerdata | audit, hud, interface, notifications, world | Entity ownership, touch protection with buddies, spawn and tool restrictions, anti-spam and cleanup. |
| `economy` | 1.0.0 | permissions, playerdata | audit, interface, notifications, world | Currency, accounts, the transaction ledger, taxes, prices and recurring payments. |
| `hitman` | 1.0.0 | economy, jobs, permissions, playerdata | audit, hud, interaction, interface, notifications, police, voting | Contract killings: players pay a hitman to kill someone, with the fee held until the job is done. |
| `hud` | 1.0.0 | interface | preferences | Element based heads-up display and overhead player information. |
| `interaction` | 1.0.0 | interface, permissions, playerdata | economy, hud, notifications, preferences | Central registry of context-sensitive actions for whatever the player is looking at. |
| `interface` | 3.0.0 |  |  | Theme, fonts, icons, shader drawing, shared controls, dialogs and the main menu shell. |
| `inventory` | 2.0.0 | economy, permissions, playerdata | audit, interface, notifications, preferences, world | Server-authoritative items in a bag grid you open by holding the context menu key, with weapons you equip and store, containers and storage. |
| `jobs` | 1.0.0 | economy, permissions, playerdata | hud, interface, inventory, notifications, voting | Job registry, job changes, loadouts, salaries, licences and demotion votes. |
| `legacy` | 1.0.0 | economy, permissions, playerdata | agendas, chat, hitman, inventory, jobs, market, notifications, police, property, voting | Keeps DarkRP 2.x addons, darkrpmodification content and player data working, with deprecation warnings. |
| `lottery` | 1.0.0 | economy, permissions, playerdata, voting | audit, jobs, notifications | Lotteries the mayor starts: players buy a ticket and one of them wins the pot. |
| `market` | 1.0.0 | economy, permissions, playerdata | dpp, interface, inventory, jobs, notifications, property | The shop catalogue: entities, shipments, items, ammunition and vehicles, plus money printers. |
| `notifications` | 1.0.0 | interface | preferences | Grouped, de-duplicated toast notifications. |
| `permissions` | 1.0.0 | playerdata |  | Hierarchical permission groups, individual grants and temporary access. |
| `playerdata` | 1.0.0 |  |  | Loads, caches and persists per-player data and identity. |
| `police` | 1.0.0 | economy, permissions, playerdata | hud, interaction, interface, inventory, jobs, notifications, property | Arrests, wanted status, warrants, fines, searches, laws and lockdowns. |
| `preferences` | 1.0.0 | interface, playerdata |  | Per-player settings that persist across sessions and servers sharing a database. |
| `property` | 1.0.0 | economy, permissions, playerdata | hud, interaction, interface, jobs, notifications | Ownable doors and vehicles, co-owners, door groups, keys and property tax. |
| `rules` | 1.0.0 | permissions, playerdata | hud, interface, jobs, notifications, police | Spawn protection, movement speeds, respawning, sprays, death view, weapon dropping, noclip, suicide and fall damage. |
| `scoreboard` | 1.0.0 | interface, permissions |  | Player list grouped by job with rank, ping and quick actions. |
| `trading` | 1.0.0 | economy, inventory, playerdata | audit, interaction, interface, notifications | Secure item and money trades between two nearby players. |
| `voice` | 1.0.0 | permissions, playerdata | chat, hud, interface, jobs, preferences | Range based proximity voice with whisper, talk and shout modes and radio voice. |
| `voting` | 1.1.0 | permissions, playerdata | audit, chat, interface, notifications, preferences | Reusable yes or no votes with server side validation, and polls any player can start. |
| `world` | 1.0.0 | permissions |  | Places entities that persist per map across restarts. |

## Services

| Service | Version | Provided by |
| --- | --- | --- |
| `DarkRP.Admin` | 1.0.0 | admin |
| `DarkRP.Agendas` | 1.0.0 | agendas |
| `DarkRP.Audit` | 1.0.0 | audit |
| `DarkRP.Business` | 1.0.0 | business |
| `DarkRP.Chat` | 1.2.0 | chat |
| `DarkRP.Crafting` | 1.0.0 | crafting |
| `DarkRP.Currency` | 1.0.0 | economy |
| `DarkRP.DPP` | 1.0.0 | dpp |
| `DarkRP.Dev` | 1.0.0 | devtools |
| `DarkRP.Economy` | 1.0.0 | economy |
| `DarkRP.Hitman` | 1.0.0 | hitman |
| `DarkRP.Interactions` | 1.0.0 | interaction |
| `DarkRP.Inventory` | 2.0.0 | inventory |
| `DarkRP.Items` | 2.0.0 | inventory |
| `DarkRP.Jobs` | 1.0.0 | jobs |
| `DarkRP.Legacy` | 1.0.0 | legacy |
| `DarkRP.Lottery` | 1.0.0 | lottery |
| `DarkRP.Market` | 1.0.0 | market |
| `DarkRP.Notify` | 1.0.0 | notifications |
| `DarkRP.Ownership` | 1.0.0 | dpp |
| `DarkRP.Permissions` | 1.0.0 | permissions |
| `DarkRP.PlayerData` | 1.0.0 | playerdata |
| `DarkRP.Police` | 1.0.0 | police |
| `DarkRP.Preferences` | 1.0.0 | preferences |
| `DarkRP.Property` | 1.0.0 | property |
| `DarkRP.Rules` | 1.0.0 | rules |
| `DarkRP.Trading` | 1.0.0 | trading |
| `DarkRP.Voice` | 1.0.0 | voice |
| `DarkRP.Votes` | 1.1.0 | voting |
| `DarkRP.World` | 1.0.0 | world |
