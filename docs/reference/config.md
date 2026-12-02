# Configuration reference

Generated from the config definitions of every built-in module. Set values in `darkrp_config/settings.lua` with `DarkRP.Config:Set(key, value)` or `DarkRP.Config:SetMany({...})`, or at runtime with `darkrp config set <key> <value>`.

Keys marked *client* are replicated to players.

## admin

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `admin.announce` | enum | `"staff"` | Who is told when a punishment is issued. |
| `admin.inspectRange` | number | `4000` | Furthest distance at which an entity can be inspected. |
| `admin.maxTemporaryBan` | duration | `604800` | Longest ban staff without admin.ban.permanent may issue. *(client)* |
| `admin.requireReason` | boolean | `false` | Refuse punishments that are issued without a reason. *(client)* |
| `admin.sweepInterval` | duration | `30` | Seconds between checks for expired bans, mutes and gags. |
| `admin.warnBanDuration` | duration | `86400` | Length of the automatic ban issued at the warning threshold. Zero is permanent. |
| `admin.warnBanThreshold` | integer | `0` | Active warnings at which a player is banned automatically. Zero disables it. |
| `admin.warnKickThreshold` | integer | `0` | Active warnings at which a player is kicked automatically. Zero disables it. |
| `admin.warnLifetime` | duration | `2592000` | Seconds a warning counts as active. Zero never expires. |

## audit

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `audit.console` | boolean | `false` | Echo audit entries to the server console. |
| `audit.memoryEntries` | integer | `500` | Recent entries kept in memory for live viewers. |
| `audit.retentionDays` | integer | `90` | Days audit entries are kept. Zero keeps them forever. |

## business

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `business.maxPriceRatio` | number | `5` | Highest price a shop may charge, as a multiple of the item's base price. |
| `business.maxShops` | integer | `2` | Shop counters a business may place. *(client)* |
| `business.maxStaff` | integer | `8` | Staff a business may employ. *(client)* |
| `business.maxWage` | money | `500` | Highest wage a business may pay each payday. *(client)* |
| `business.minPriceRatio` | number | `0.25` | Lowest price a shop may charge, as a share of the item's base price. |
| `business.registrationFee` | money | `2500` | Cost of registering a business. *(client)* |
| `business.shopFee` | money | `500` | Cost of placing a shop counter. *(client)* |
| `business.shopModel` | string | `"models/props_c17/display_cooler01a.mdl"` | Model used by shop counters. |
| `business.shopRange` | number | `140` | Distance within which a shop counter can be used. *(client)* |
| `business.stockSlots` | integer | `40` | Slots in a business stock room. |
| `business.stockWeight` | number | `400` | Weight a business stock room can hold. |
| `business.wageInterval` | duration | `600` | Seconds between wage payments when the jobs module is not loaded. |

## chat

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `chat.advert.cooldown` | duration | `60` | Seconds between advertisements. |
| `chat.advert.cost` | money | `50` | Price of an advertisement before tax. |
| `chat.broadcast.cooldown` | duration | `10` | Seconds between broadcasts. |
| `chat.console` | boolean | `true` | Print chat to the server console. |
| `chat.deadCanTalk` | boolean | `false` | Let dead players use in-character channels. |
| `chat.floodLimit` | integer | `6` | Messages allowed within the flood window. |
| `chat.floodMute` | duration | `10` | Seconds a player is silenced after flooding. |
| `chat.floodWindow` | duration | `5` | Seconds over which the flood limit is measured. |
| `chat.formatting` | boolean | `true` | Render bold, italic, underline, strikethrough and code in chat. *(client)* |
| `chat.links` | boolean | `true` | Make web addresses in chat clickable. *(client)* |
| `chat.maxLength` | integer | `256` | Longest chat message accepted. Longer messages are cut off. *(client)* |
| `chat.mentions` | boolean | `true` | Highlight and alert players who are mentioned with @name. *(client)* |
| `chat.ooc.cooldown` | duration | `2` | Seconds between out-of-character messages. |
| `chat.ooc.enabled` | boolean | `true` | Allow the global out-of-character channel. |
| `chat.range.talk` | number | `300` | Distance at which normal speech is heard. |
| `chat.range.whisper` | number | `90` | Distance at which a whisper is heard. |
| `chat.range.yell` | number | `600` | Distance at which a yell is heard. |
| `chat.repeatLimit` | integer | `3` | Identical messages allowed in a row. |
| `chat.repeatWindow` | duration | `10` | Seconds after which a repeated message is allowed again. |
| `chat.staff.cooldown` | duration | `5` | Seconds a non-staff player waits between staff messages. |
| `chat.tags` | boolean | `true` | Show name tags such as the staff rank in front of names. *(client)* |
| `chat.typingIndicator` | boolean | `true` | Show a bubble above players who have their chat box open. *(client)* |

## core

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `controller.budgetMs` | number | `2` | Maximum time the entity controller may spend per tick. |
| `core.language` | string | `"en"` | Language used for server generated text and as the client fallback. *(client)* |
| `database.flushInterval` | number | `5` | Seconds between batched database writes. |
| `database.flushThreshold` | integer | `250` | Queued writes that trigger an immediate flush. |
| `database.slowQueryMs` | number | `50` | Queries slower than this are logged. |
| `log.level` | enum | `"info"` | Minimum severity written to the console. |
| `net.violationKickScore` | integer | `200` | Violation score at which a client is kicked. Zero disables kicking. |
| `profiler.spikeMs` | number | `8` | Calls slower than this are reported while the profiler is running. |

## crafting

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `crafting.moveTolerance` | number | `80` | Distance a player may move while crafting by hand before the job is cancelled. |
| `crafting.stationRange` | number | `150` | Distance a player must stay within while using a crafting station. *(client)* |
| `crafting.timeScale` | number | `1` | Multiplier applied to every recipe's crafting time. *(client)* |
| `crafting.workbenchModel` | string | `"models/props_wasteland/controlroom_desk001b.mdl"` | Model used by workbenches. |

## currency

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `currency.code` | string | `"GBP"` | Currency code shown in statements. *(client)* |
| `currency.decimalMark` | string | `"."` | Separator between the main unit and the sub unit. *(client)* |
| `currency.decimals` | integer | `2` | Sub unit digits. Balances are stored in sub units, so only change this on a fresh database. *(client)* |
| `currency.mainName` | string | `"pounds"` | Name of the main unit. *(client)* |
| `currency.subName` | string | `"pence"` | Name of the sub unit. *(client)* |
| `currency.symbol` | string | `"£"` | Symbol of the main unit. *(client)* |
| `currency.symbolAfter` | boolean | `false` | Place the symbol after the amount. *(client)* |
| `currency.thousands` | string | `","` | Thousands separator. *(client)* |

## devtools

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `dev.dumpRange` | number | `2048` | Distance within which the entity dump looks for a target. |
| `dev.logBacklog` | integer | `64` | Recent log lines sent to a developer console when it starts watching. |
| `dev.logBuffer` | integer | `256` | Log lines held between batches before the oldest are skipped. |
| `dev.logStreamInterval` | number | `0.5` | Seconds between batches of log lines sent to developer consoles. |
| `dev.maxOutputLines` | integer | `400` | Most lines a single command may print to a player's console. |

## dpp

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `dpp.allowedProperties` | list | `["remover","extinguish","keepupright","gravity","collisio...` | Context menu properties everyone may use on their own entities. The rest need the dpp.properties.restricted permission. |
| `dpp.allowedTools` | list | `{}` | When not empty, every tool outside this list needs the dpp.tools.restricted permission. |
| `dpp.antispam.bigPropVolume` | number | `100000` | Volume above which a prop counts as big and spawns ghosted. Zero disables it. |
| `dpp.antispam.bigPropWait` | duration | `1` | Seconds a player waits between big props. |
| `dpp.antispam.decay` | number | `3` | Rapid spawns forgiven per second. |
| `dpp.antispam.denyAfter` | integer | `6` | Rapid spawns after which new props are refused. |
| `dpp.antispam.enabled` | boolean | `true` | Ghost or refuse props that are spawned too quickly or are very large. |
| `dpp.antispam.ghostAfter` | integer | `2` | Rapid spawns after which new props appear ghosted until their owner touches them. |
| `dpp.blockedEntities` | list | `["darkrp_*"]` | Entity classes that need the dpp.spawn.restricted permission, also inside duplications. A trailing * matches a prefix. |
| `dpp.blockedModels` | list | `["models/cranes/crane_frame.mdl","models/props_c17/oildru...` | Models nobody may spawn. *(client)* |
| `dpp.blockedTools` | list | `["creator","duplicator","dynamite","ignite"]` | Tools that need the dpp.tools.restricted permission. |
| `dpp.buddies` | boolean | `true` | Let players share their entities with buddies. *(client)* |
| `dpp.checkConstrained` | boolean | `true` | Refuse to move or edit a contraption that contains entities the player may not touch. |
| `dpp.cleanupDelay` | duration | `120` | Seconds after a disconnect before a player's entities are cleaned up. Zero keeps them. |
| `dpp.cleanupMode` | enum | `"remove"` | Whether the entities of a disconnected player are removed or frozen in place. |
| `dpp.cleanupStaff` | boolean | `true` | Also clean up the entities of staff who disconnect. |
| `dpp.damage.protect` | boolean | `true` | Protect entities from other players using weapons and other damage on them. |
| `dpp.damage.world` | boolean | `true` | Let every player use weapons and other damage on entities that belong to the map. |
| `dpp.dupeWeapons` | boolean | `false` | Allow duplications that contain weapons. |
| `dpp.enabled` | boolean | `true` | Enable touch protection. Turn it off when another prop protection addon is installed. |
| `dpp.ghostHeld` | boolean | `true` | Props carried with the physics gun pass through players, so they cannot be used to push or trap them. |
| `dpp.gravgun.protect` | boolean | `true` | Protect entities from other players using the gravity gun on them. |
| `dpp.gravgun.world` | boolean | `true` | Let every player use the gravity gun on entities that belong to the map. |
| `dpp.gravgunPunt` | boolean | `false` | Allow launching entities with the gravity gun. |
| `dpp.groupPropLimits` | map | `{}` | Prop limit overrides keyed by permission group id. |
| `dpp.modelWhitelist` | boolean | `false` | Treat the model list as the only models that may be spawned. *(client)* |
| `dpp.ownerDisplayRange` | number | `600` | Distance at which the owner of the entity you aim at is shown while holding a building tool. Zero disables it. *(client)* |
| `dpp.physgun.protect` | boolean | `true` | Protect entities from other players using the physics gun on them. |
| `dpp.physgun.world` | boolean | `false` | Let every player use the physics gun on entities that belong to the map. |
| `dpp.propDamage` | boolean | `false` | Let physics props hurt players. Off stops prop killing. |
| `dpp.propLimit` | integer | `50` | Props a player may own at once. Zero is unlimited. |
| `dpp.spawnCooldown` | number | `0.3` | Seconds a player must wait between spawns. |
| `dpp.tool.protect` | boolean | `true` | Protect entities from other players using the tool gun and context menu on them. |
| `dpp.tool.world` | boolean | `false` | Let every player use the tool gun and context menu on entities that belong to the map. |
| `dpp.use.protect` | boolean | `false` | Protect entities from other players using the use key on them. |
| `dpp.use.world` | boolean | `true` | Let every player use the use key on entities that belong to the map. |

## economy

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `economy.atmModel` | string | `"models/props_combine/combine_interface001.mdl"` | Model used by cash machines. |
| `economy.atmRange` | number | `160` | Distance from a cash machine within which banking is allowed. |
| `economy.auditThreshold` | money | `100000` | Transactions at or above this amount are written to the audit trail. |
| `economy.autoOpenChecking` | boolean | `true` | Open a current account for every new player. |
| `economy.bankAnywhere` | boolean | `false` | Allow banking without standing at a cash machine. *(client)* |
| `economy.deathDropPercent` | number | `0` | Share of carried cash dropped on death. |
| `economy.droppedMoneyLifetime` | duration | `600` | Seconds before dropped cash disappears. Zero keeps it until picked up. |
| `economy.interestCap` | money | `5000` | Largest single interest payment. Zero is unlimited. |
| `economy.interestInterval` | duration | `1800` | Seconds between interest payments. |
| `economy.interestRate` | number | `0.5` | Percent paid on savings each interval. *(client)* |
| `economy.maxDroppedMoney` | integer | `200` | Loose cash entities allowed in the world at once. |
| `economy.maxDroppedPerPlayer` | integer | `10` | Loose cash entities one player may have dropped at once. |
| `economy.maxStandingOrders` | integer | `5` | Standing orders a player may have. *(client)* |
| `economy.maxWallet` | money | `0` | Most cash a player may carry. Zero is unlimited. *(client)* |
| `economy.mayorTaxLimit` | number | `30` | Highest tax rate that can be set without the economy.manage permission. *(client)* |
| `economy.minimumDrop` | money | `1` | Smallest amount of cash that can be dropped. |
| `economy.minimumOrderInterval` | duration | `300` | Shortest interval allowed for a standing order. *(client)* |
| `economy.moneyModel` | string | `"models/props/cs_assault/money.mdl"` | Model used by loose cash. |
| `economy.openingFee` | money | `250` | Fee charged for opening an additional account. *(client)* |
| `economy.orderFailureLimit` | integer | `3` | Failed attempts before a standing order is cancelled. |
| `economy.payRange` | number | `200` | Distance within which players can hand each other cash. *(client)* |
| `economy.prices` | map | `{}` | Price overrides keyed by price id. *(client)* |
| `economy.salariesFromTreasury` | boolean | `false` | Pay salaries out of the treasury while it has funds. |
| `economy.salaryDestination` | enum | `"wallet"` | Where salaries are paid. |
| `economy.salesToTreasury` | boolean | `false` | Send shop revenue to the treasury instead of removing it from circulation. |
| `economy.startingMoney` | money | `500` | Cash given to a player who joins for the first time. |
| `economy.tax.income` | number | `0` | Percent withheld from salaries. *(client)* |
| `economy.tax.property` | number | `0` | Percent of a property's price charged each property tax interval. *(client)* |
| `economy.tax.sales` | number | `5` | Percent added to shop purchases. *(client)* |
| `economy.tax.transfer` | number | `0` | Percent charged on bank transfers to other players. *(client)* |

## hitman

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `hitman.acceptTime` | duration | `20` | Seconds a hitman has to answer an offer. |
| `hitman.customerCooldown` | duration | `120` | Seconds a customer must wait between contracts. |
| `hitman.defaultPrice` | money | `500` | Fee a hitman charges until they set their own. *(client)* |
| `hitman.duration` | duration | `600` | Seconds a hitman has to carry out a contract before it is refunded. *(client)* |
| `hitman.maxPrice` | money | `10000` | Highest fee a hitman may set. *(client)* |
| `hitman.minPrice` | money | `100` | Lowest fee a hitman may set. *(client)* |
| `hitman.range` | number | `200` | Distance within which a customer must stand to hire a hitman. Zero removes the limit. *(client)* |
| `hitman.targetCooldown` | duration | `300` | Seconds before the same player can be targeted again. |

## hud

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `hud.overheadRange` | number | `400` | Distance at which names are drawn above other players. Zero disables them. *(client)* |

## interaction

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `interaction.range` | number | `110` | Default distance within which a target can be interacted with. *(client)* |
| `interaction.rangeTolerance` | number | `24` | Extra distance the server allows to absorb latency and movement. |
| `interaction.requireSight` | boolean | `true` | Reject interactions when world geometry is between the player and the target. |

## interface

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `interface.accent` | color | `Color(74, 222, 128)` | Accent colour used across the interface. *(client)* |
| `interface.blur` | boolean | `true` | Blur the world behind windows. *(client)* |
| `interface.downloadIcons` | boolean | `true` | Send the interface icons to clients. Turn off when they are shipped through the Workshop. |
| `interface.serverName` | string | `"DarkRP"` | Name shown at the top of the main menu. *(client)* |

## inventory

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `inventory.bagPrice` | money | `25000` | Price of the first extra bag. The second costs twice this, and so on. *(client)* |
| `inventory.bagSlots` | integer | `60` | Slots in one bag of a player's inventory. *(client)* |
| `inventory.blockedItems` | list | `{}` | Item ids nobody may hold. |
| `inventory.breakRemoves` | boolean | `false` | Destroy items that reach zero durability instead of leaving them broken. |
| `inventory.containerModel` | string | `"models/props_junk/wood_crate001a.mdl"` | Model used by storage containers. |
| `inventory.containerRange` | number | `160` | Distance at which a container or stash stays open. *(client)* |
| `inventory.containerSlots` | integer | `20` | Slots in a storage container. |
| `inventory.containerSpill` | boolean | `true` | Drop the contents of a container when it is removed. |
| `inventory.containerWeight` | number | `100` | Weight a storage container can hold. Zero is unlimited. |
| `inventory.contextMenu` | boolean | `true` | Let players hold the context menu key to show their inventory along the bottom of the screen. *(client)* |
| `inventory.deathKeepsWeapons` | boolean | `false` | Put the weapons a player took out of their inventory back when they die instead of losing them. |
| `inventory.itemModel` | string | `"models/props_junk/cardboard_box004a.mdl"` | Model used by dropped items that do not define one. |
| `inventory.maxBags` | integer | `2` | Bags a player can own in total, counting the ones they start with. *(client)* |
| `inventory.maxWorldItems` | integer | `300` | Dropped items allowed in the world at once. |
| `inventory.maxWorldItemsPerPlayer` | integer | `30` | Dropped items one player may have lying in the world at once. |
| `inventory.playerWeight` | number | `0` | Weight a player can carry. Zero is unlimited. *(client)* |
| `inventory.sellRate` | number | `50` | Percent of an item's price paid when it is quick sold. Zero turns quick selling off. *(client)* |
| `inventory.startingBags` | integer | `1` | Bags every player has without buying any. *(client)* |
| `inventory.stashModel` | string | `"models/props_c17/lockers001a.mdl"` | Model used by personal stashes. |
| `inventory.stashSlots` | integer | `40` | Slots in a personal stash. |
| `inventory.stashWeight` | number | `200` | Weight a personal stash can hold. Zero is unlimited. |
| `inventory.unstorableWeapons` | list | `["weapon_physgun","weapon_physcannon","gmod_tool","gmod_c...` | Weapon classes that can never be put away in an inventory. *(client)* |
| `inventory.useCooldown` | number | `0.5` | Seconds between item uses. |
| `inventory.weaponWear` | number | `0` | Condition a weapon loses per shot. Zero turns wear off. |
| `inventory.worldItemLifetime` | duration | `600` | Seconds before a dropped item disappears. Zero keeps it forever. |

## jobs

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `jobs.announceChanges` | boolean | `true` | Tell everyone when a player changes job. |
| `jobs.changeCooldown` | duration | `10` | Seconds a player must wait between job changes. |
| `jobs.default` | string | `"citizen"` | Job every player starts with. *(client)* |
| `jobs.defaultWeapons` | list | `["darkrp_keys","weapon_physgun","weapon_physcannon","gmod...` | Weapons every job spawns with. |
| `jobs.demoteBanTime` | duration | `120` | Seconds a demoted player is kept out of the job they were demoted from. |
| `jobs.demoteCooldown` | duration | `120` | Seconds a player must wait before starting another demotion vote. |
| `jobs.demoteDuration` | duration | `20` | Seconds a demotion vote stays open. |
| `jobs.demoteReasonLength` | integer | `4` | Shortest reason accepted for a demotion vote. |
| `jobs.keepLicense` | boolean | `false` | Let players keep a granted gun licence when they change job. |
| `jobs.licenseRange` | number | `200` | Distance within which a gun licence can be handed over. |
| `jobs.licenseRequestCooldown` | duration | `30` | Seconds a player must wait before asking for a gun licence again. |
| `jobs.licenseRequestTime` | duration | `20` | Seconds an official has to answer a request for a gun licence. |
| `jobs.licenseVoteStrips` | boolean | `true` | Take the weapons of a player whose gun licence is voted away and hand back their job loadout. |
| `jobs.paydayInterval` | duration | `300` | Seconds between salary payments. *(client)* |
| `jobs.persistJob` | boolean | `false` | Put returning players back into the job they last held. |
| `jobs.resetOnDeath` | boolean | `true` | Return players to the default job when they die in a job marked resetOnDeath. |
| `jobs.respawnOnChange` | boolean | `false` | Respawn players when they change job instead of re-equipping them in place. |
| `jobs.voteCooldown` | duration | `60` | Seconds a player must wait before asking for another job vote. |
| `jobs.voteDuration` | duration | `20` | Seconds a vote for a job stays open. |

## lottery

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `lottery.cooldown` | duration | `300` | Seconds between lotteries. |
| `lottery.duration` | duration | `30` | Seconds players have to buy a ticket. |
| `lottery.enabled` | boolean | `true` | Allow lotteries. |
| `lottery.maxCost` | money | `250` | Most expensive ticket a lottery can have. |
| `lottery.minCost` | money | `30` | Cheapest ticket a lottery can have. |
| `lottery.treasuryCut` | number | `0` | Percent of the pot the treasury keeps. |

## market

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `market.printerAmount` | money | `25` | Cash a money printer produces each cycle. *(client)* |
| `market.printerBurnTime` | duration | `10` | Seconds a burning money printer lasts before it is destroyed. |
| `market.printerCapacity` | money | `500` | Most cash a money printer can hold. *(client)* |
| `market.printerHealth` | integer | `100` | Damage a money printer can take. |
| `market.printerInterval` | duration | `60` | Seconds between money printer cycles. |
| `market.printerOverheatChance` | number | `2` | Percent chance each cycle that a money printer catches fire. |
| `market.printerSeizeReward` | money | `100` | Cash paid to an officer who destroys a money printer. |
| `market.shipmentUseCooldown` | number | `0.5` | Seconds between taking items out of a shipment. |
| `market.spawnRange` | number | `90` | Distance in front of the buyer at which purchases appear. |

## notifications

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `notifications.duration` | number | `5` | Seconds a notification stays on screen by default. *(client)* |
| `notifications.maxVisible` | integer | `5` | Notifications shown at once before the rest are queued. *(client)* |

## permissions

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `permissions.defaultGroup` | string | `"user"` | Group every player belongs to. |
| `permissions.equalRankTargeting` | boolean | `false` | Allow staff to act on players of the same rank. *(client)* |
| `permissions.sweepInterval` | duration | `30` | Seconds between checks for expired temporary access. |
| `permissions.trustNativeGroups` | boolean | `true` | Honour groups assigned through settings/users.txt when a matching group exists. |

## players

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `players.customNames` | boolean | `true` | Allow players to choose a roleplay name. *(client)* |
| `players.loadTimeout` | duration | `30` | Seconds before a player whose data has not loaded is kicked. |
| `players.nameCooldown` | duration | `300` | Seconds a player must wait between name changes. |
| `players.nameMaxLength` | integer | `32` | Longest roleplay name allowed. |
| `players.nameMinLength` | integer | `3` | Shortest roleplay name allowed. |
| `players.saveInterval` | duration | `300` | Seconds between periodic profile saves. |
| `players.uniqueNames` | boolean | `true` | Reject roleplay names already used by another player. |

## police

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `police.arrestOfficers` | boolean | `false` | Allow officers to arrest other officers. *(client)* |
| `police.arrestRange` | number | `110` | Distance within which officers can arrest, search and fine. *(client)* |
| `police.arrestRequiresWanted` | boolean | `false` | Only wanted players can be arrested. *(client)* |
| `police.arrestTime` | duration | `120` | Seconds an arrest lasts by default. *(client)* |
| `police.defaultLaws` | list | `["Do not attack other citizens except in self-defence.","...` | Laws in force when the server starts or the laws are reset. |
| `police.fineTimeout` | duration | `30` | Seconds a player has to answer a fine. |
| `police.lockdownCooldown` | duration | `300` | Seconds between lockdowns. |
| `police.maxArrestTime` | duration | `600` | Longest arrest an officer may hand out. |
| `police.maxFine` | money | `1000` | Largest fine an officer may issue. *(client)* |
| `police.maxLaws` | integer | `12` | Laws that can be in force at once. *(client)* |
| `police.ramCooldown` | number | `2` | Seconds between battering ram swings. |
| `police.ramNeedsWarrant` | boolean | `true` | Battering rams only open doors whose owner has a warrant or is wanted. |
| `police.stripOnArrest` | boolean | `true` | Remove a player's weapons when they are arrested. |
| `police.wantedTime` | duration | `300` | Seconds before a wanted status expires. |
| `police.warrantNeedsMayor` | boolean | `true` | Warrants need the mayor's approval while a mayor is in office. |
| `police.warrantTime` | duration | `300` | Seconds a search warrant stays valid. |

## property

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `property.knockCooldown` | number | `1` | Seconds between knocks or key uses. |
| `property.lockpickChance` | number | `60` | Percent chance that picking a lock succeeds. |
| `property.lockpickTime` | number | `12` | Seconds it takes to pick a lock. *(client)* |
| `property.maxCoOwners` | integer | `8` | Co-owners allowed on one property. *(client)* |
| `property.maxDoors` | integer | `20` | Doors and vehicles a player may own at once. *(client)* |
| `property.range` | number | `160` | Distance within which properties can be bought, sold and locked. *(client)* |
| `property.refundRatio` | number | `0.66` | Share of the purchase price returned when selling. *(client)* |
| `property.taxInterval` | duration | `900` | Seconds between property tax collections. Zero disables them. |
| `property.titleLength` | integer | `32` | Longest title a property can be given. *(client)* |
| `property.unlockOnRelease` | boolean | `true` | Unlock a property when it stops being owned. |
| `property.vehicles` | boolean | `true` | Allow vehicles to be owned like doors. *(client)* |

## rules

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `rules.allowSuicide` | boolean | `true` | Allow players to use the kill command. |
| `rules.arrestedSpeed` | number | `120` | Walking and running speed while under arrest. |
| `rules.deathView` | enum | `"default"` | What a dead player sees: the usual camera, the view from their body, or a black screen. *(client)* |
| `rules.dropOnDeath` | boolean | `false` | Drop the weapon a player was holding when they die. |
| `rules.dropWeapons` | boolean | `true` | Allow players to drop the weapon they are holding with the drop command. |
| `rules.fallbackLoadout` | list | `["weapon_physgun","weapon_physcannon","gmod_tool","gmod_c...` | Tools given on spawn only while no jobs module is loaded. |
| `rules.realisticFallDamage` | boolean | `true` | Scale fall damage with the speed of the impact. |
| `rules.respawnTime` | duration | `1` | Seconds a player must wait after dying before they can respawn. |
| `rules.runSpeed` | number | `240` | Running speed. A job can override it with runSpeed. |
| `rules.spawnProtection` | duration | `5` | Seconds a player cannot be hurt after spawning. Attacking ends it early. Zero disables it. |
| `rules.sprays` | boolean | `true` | Allow players to use sprays. |
| `rules.undroppable` | list | `["weapon_physgun","weapon_physcannon","gmod_tool","gmod_c...` | Weapon classes that can never be dropped. A trailing * matches a prefix. Weapons a job spawns with are never dropped either. |
| `rules.walkSpeed` | number | `160` | Walking speed. A job can override it with walkSpeed. |

## scoreboard

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `scoreboard.showGroups` | boolean | `true` | Show the staff group of each player on the scoreboard. *(client)* |

## trading

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `trading.maxItems` | integer | `24` | Different stacks one player can offer in a single trade. *(client)* |
| `trading.range` | number | `200` | Distance two players must stay within to trade. *(client)* |
| `trading.requestCooldown` | number | `5` | Seconds a player must wait between trade requests. |
| `trading.requestTimeout` | duration | `30` | Seconds a trade request stays open. |
| `trading.sessionTimeout` | duration | `300` | Seconds before an unfinished trade is cancelled. |

## voice

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `voice.deadCanTalk` | boolean | `false` | Let dead players talk to the living. |
| `voice.deadHearDead` | boolean | `false` | Let dead players talk to each other. |
| `voice.enabled` | boolean | `true` | Allow voice chat at all. *(client)* |
| `voice.listenersPerTick` | integer | `16` | Players whose hearing is recalculated on each update. |
| `voice.proximity` | boolean | `true` | Limit voice to nearby players. When off the engine default applies. *(client)* |
| `voice.radio` | boolean | `true` | Allow radio voice between members of a radio channel. *(client)* |
| `voice.range.shout` | number | `1000` | Distance at which a shouting voice is heard. *(client)* |
| `voice.range.talk` | number | `500` | Distance at which a normal voice is heard. *(client)* |
| `voice.range.whisper` | number | `150` | Distance at which a whispering voice is heard. *(client)* |
| `voice.refreshInterval` | number | `0.3` | Seconds between hearing updates. |

## voting

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `voting.duration` | duration | `20` | Seconds a vote stays open when the caller does not specify a duration. |
| `voting.maxActive` | integer | `4` | Server-wide votes that may run at the same time, and questions one player may be asked at once. |
| `voting.minimumTurnout` | number | `0` | Share of eligible voters that must answer for a vote to count. |
| `voting.passRatio` | number | `0.5` | Share of the cast votes that yes must exceed for a vote to pass. |
| `voting.pollCooldown` | duration | `120` | Seconds players must wait after a poll before another can start. |
| `voting.pollDuration` | duration | `30` | Seconds a poll stays open. |
| `voting.pollPlayerCooldown` | duration | `600` | Seconds one player must wait after their own poll before starting another. |
| `voting.polls` | boolean | `true` | Let players ask the server a yes or no question with /vote. |

## world

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `world.placeRange` | number | `300` | Furthest distance at which a persistent entity can be placed. |
