# Event reference

Listen with `DarkRP.Events:On(event, id, callback)` or, inside a module, `MODULE:On(event, id, callback)`. The [hooks guide](../guides/hooks.md) explains the three kinds with examples.

- **notification** events are fired with `Emit`; return values are ignored.
- **query** events are fired with `Query`; the first listener that returns a value decides. Return `false, "phrase.key"` to block.
- **filter** events are fired with `Reduce`; return a replacement for the first argument to change it.

Generated from the source. The arguments are named after what the code passes at the place the event is fired.

| Event | Kind | Arguments | Fired by |
| --- | --- | --- | --- |
| `AccountBalanceChanged` | notification | `account` | economy (server) |
| `AccountClosed` | notification | `account` | economy (server) |
| `AccountOpened` | notification | `account` | economy (server) |
| `AdminAuditUpdated` | notification |  | admin (client) |
| `AdminEntityInfo` | notification | `data` | admin (client) |
| `AdminReportUpdated` | notification | `steamId, field` | admin (client) |
| `AdminSearchUpdated` | notification |  | admin (client) |
| `AgendaChanged` | notification | `agenda, text, actor` | agendas (server) |
| `AgendaRegistered` | notification | `definition` | agendas (shared) |
| `AgendaRemoved` | notification | `agenda` | agendas (shared) |
| `Audit` | notification | `category, action, details` | admin (server), agendas (server), business (server), chat (server), dpp (server), economy (server), hitman (server), inventory (server), jobs (server), legacy (server), lottery (server), permissions (server), police (server), property (server), trading (server), voting (server), world (server) |
| `AuditLogged` | notification | `entry` | audit (server) |
| `BuddiesChanged` | notification | `owner, buddyId, flags` | dpp (client), dpp (server) |
| `BusinessClosed` | notification | `business, actor` | business (server) |
| `BusinessCreated` | notification | `business, ply` | business (server) |
| `BusinessLoaded` | notification | `business` | business (server) |
| `BusinessSale` | notification | `business, buyer, itemId, receipt` | business (server) |
| `BusinessShopPlaced` | notification | `business, shop, ply` | business (server) |
| `BusinessShopReceived` | notification | `data` | business (client) |
| `CanDropWeapon` | query | `ply, weapon` | rules (server) |
| `CanPlayerArrest` | query | `officer, target` | police (server) |
| `CanPlayerBeWanted` | query | `target, officer, cause` | police (server) |
| `CanPlayerBuy` | query | `ply, entry` | market (server) |
| `CanPlayerBuyBag` | query | `ply, value, price` | inventory (server) |
| `CanPlayerBuyDoor` | query | `ply, entity` | property (server) |
| `CanPlayerBuyFromBusiness` | query | `buyer, business, itemId` | business (server) |
| `CanPlayerChangeJob` | query | `ply, job` | jobs (server) |
| `CanPlayerChangeName` | query | `ply, name` | playerdata (server) |
| `CanPlayerChat` | query | `ply, id, text` | chat (server), voting (server) |
| `CanPlayerCraft` | query | `ply, recipe, station` | crafting (server) |
| `CanPlayerDemote` | query | `actor, target, reason` | jobs (server) |
| `CanPlayerDestroyItem` | query | `ply, item` | inventory (server) |
| `CanPlayerDropItem` | query | `ply, item, amount` | inventory (server) |
| `CanPlayerDropMoney` | query | `ply, amount` | economy (server) |
| `CanPlayerEquipItem` | query | `ply, item, definition` | inventory (server) |
| `CanPlayerHearChat` | query | `listener, speaker, channelId` | chat (server) |
| `CanPlayerHoldItem` | query | `holder, definition, inventory` | inventory (server) |
| `CanPlayerInteract` | query | `ply, definition, target` | interaction (server) |
| `CanPlayerLockpick` | query | `owner, door` | property (server) |
| `CanPlayerMoveItem` | query | `ply, item, source, destination, destinationSlot` | inventory (server) |
| `CanPlayerOpenContainer` | query | `ply, entity, inventory` | inventory (server) |
| `CanPlayerPay` | query | `sender, receiver, amount` | economy (server) |
| `CanPlayerPickUpItem` | query | `ply, item, entity` | inventory (server) |
| `CanPlayerReceiveSalary` | query | `ply, amount, job` | jobs (server) |
| `CanPlayerSellItem` | query | `ply, item, amount, payout` | inventory (server) |
| `CanPlayerSpawn` | query | `ply, kind, identifier` | dpp (server) |
| `CanPlayerSpeak` | query | `ply` | voice (server) |
| `CanPlayerStoreWeapon` | query | `ply, weapon, item` | inventory (server) |
| `CanPlayerTouch` | query | `ply, entity, action` | dpp (server) |
| `CanPlayerUseItem` | query | `ply, item, definition` | inventory (server) |
| `CanPlayerUseTool` | query | `ply, tool` | dpp (server) |
| `CanPlayersTrade` | query | `a, b` | trading (server) |
| `CanPunishPlayer` | query | `punishment, actor` | admin (server) |
| `CanRequestHit` | query | `customer, hitman, target, price` | hitman (server) |
| `CanRequestLicense` | query | `ply, issuer` | jobs (server) |
| `CanRunCommand` | query | `ply, definition` | core (server) |
| `CanSetAgenda` | query | `actor, agenda, text` | agendas (server) |
| `CanSetLicense` | query | `ply, target, granted` | jobs (server) |
| `CanStartLottery` | query | `ply, cost` | lottery (server) |
| `CanStartPoll` | query | `ply, text` | voting (server) |
| `CanStartVote` | query | `options` | voting (server) |
| `CanTransact` | query | `entry` | economy (server) |
| `CanUseJobSpawn` | query | `ply, job` | jobs (server) |
| `CanVoteLicense` | query | `actor, target, reason` | jobs (server) |
| `ChatEntryAdded` | notification | `entry` | chat (client) |
| `ChatLayoutInvalidated` | notification |  | chat (client) |
| `ChatMessageDisplayed` | notification | `message` | chat (client) |
| `ChatSystemDisplayed` | notification | `text` | chat (client) |
| `ChatTabSelected` | notification | `id` | chat (client) |
| `ChatTabsChanged` | notification |  | chat (client) |
| `CommandRun` | notification | `ply, definition, args, raw` | core (server) |
| `CommandsReceived` | notification | `entries` | core (client) |
| `ConfigChanged` | notification | `key, value, previous, options` | core (shared) |
| `ConfigLoaded` | notification |  | core (shared) |
| `ConfigReloaded` | notification |  | core (shared) |
| `CraftingMenuRequested` | notification | `value, station` | crafting (client) |
| `CraftingProgressChanged` | notification | `active, completed` | crafting (client) |
| `DatabaseError` | notification | `message, statement` | core (server) |
| `DatabaseReady` | notification |  | core (server) |
| `DatabaseWritesLost` | notification | `data, message` | core (server) |
| `DevOutput` | notification | `ply, lines` | devtools (server) |
| `DropWeapon` | query | `ply, weapon` | rules (server) |
| `EconomyAccountsChanged` | notification |  | economy (client) |
| `EconomyBankRequested` | notification |  | economy (client) |
| `EconomyOrdersChanged` | notification |  | economy (client) |
| `EconomyReady` | notification |  | economy (server) |
| `EconomyStatementReceived` | notification | `accountId, lines` | economy (client) |
| `EntityGhosted` | notification | `entity, reason` | dpp (server) |
| `EntityOwnerChanged` | notification | `entity, steamId` | dpp (server) |
| `EntityUnghosted` | notification | `entity` | dpp (server) |
| `FilterAgendaText` | filter | `text, actor, agenda` | agendas (server) |
| `FilterBagName` | filter | `cleanName, ply, bag` | inventory (server) |
| `FilterChatText` | filter | `text, ply, channelId` | chat (server), police (server), property (server), voting (server) |
| `FilterPollText` | filter | `text, ply` | voting (server) |
| `HitAccepted` | notification | `hitman, target, customer, price` | hitman (server) |
| `HitCompleted` | notification | `hitman, target, customer, price` | hitman (server) |
| `HitFailed` | notification | `hitman, target, customer, reason` | hitman (server) |
| `HitRequested` | notification | `customer, hitman, target, price` | hitman (server) |
| `InteractionFocusChanged` | notification | `target, available` | interaction (client) |
| `InteractionFocusRefreshed` | notification | `target, available` | interaction (client) |
| `InteractionKindRegistered` | notification | `kind` | interaction (shared) |
| `InteractionRegistered` | notification | `definition` | interaction (shared) |
| `InteractionRemoved` | notification | `definition` | interaction (shared) |
| `InterfaceRescaled` | notification | `screenWidth, screenHeight` | interface (client) |
| `InventoryBagsChanged` | notification | `count, names` | inventory (client) |
| `InventoryClosed` | notification | `ply, inventory` | inventory (server) |
| `InventoryMenuRequested` | notification |  | inventory (client) |
| `InventoryOpened` | notification | `ply, inventory` | inventory (server) |
| `InventorySorted` | notification | `inventory, mode` | inventory (server) |
| `InventoryViewChanged` | notification | `source, sourceSlot` | inventory (client) |
| `InventoryViewClosed` | notification | `view` | inventory (client) |
| `ItemAdded` | notification | `inventory, item` | inventory (server) |
| `ItemBroke` | notification | `item, holder` | inventory (server) |
| `ItemChanged` | notification | `inventory, item` | inventory (server) |
| `ItemDestroyed` | notification | `item` | inventory (server) |
| `ItemMoved` | notification | `ply, moved, source, destination` | inventory (server) |
| `ItemRegistered` | notification | `definition` | inventory (shared) |
| `ItemRemoved` | notification | `inventory, item, slot` | inventory (server) |
| `ItemsGiven` | notification | `inventory, definition, amount, options` | inventory (server) |
| `ItemsTaken` | notification | `target, itemId, amount, value` | inventory (server) |
| `JobRegistered` | notification | `job` | jobs (shared) |
| `JobRemoved` | notification | `job` | jobs (shared) |
| `JobSpawnsChanged` | notification | `jobId` | jobs (server) |
| `LawsChanged` | notification | `laws, actor` | police (client), police (server) |
| `LegacyVarChanged` | notification | `ply, name, value` | legacy (server) |
| `Loaded` | notification |  | core (shared) |
| `LockdownEnded` | notification | `actor` | police (server) |
| `LockdownStarted` | notification | `actor` | police (server) |
| `LotteryCancelled` | notification | `lottery` | lottery (server) |
| `LotteryFinished` | notification | `winner, prize, lottery` | lottery (server) |
| `LotteryStarted` | notification | `ply, cost` | lottery (server) |
| `MarketEntryRegistered` | notification | `definition` | market (shared) |
| `ModifyJobModel` | filter | `model, ply, job` | jobs (server) |
| `ModifySalary` | filter | `salary, ply, job` | jobs (server) |
| `ModuleLoaded` | notification | `id, module` | core (shared) |
| `ModuleReloaded` | notification | `id, module` | core (shared) |
| `ModuleUnloaded` | notification | `id, module` | core (shared) |
| `ModuleUnloading` | notification | `id, module` | core (shared) |
| `ModulesLoaded` | notification |  | core (shared) |
| `NetViolation` | notification | `ply, name, reason, score` | core (server) |
| `NetViolationKick` | notification | `ply, name, reason` | core (server) |
| `NotificationPushed` | notification | `toast` | notifications (client) |
| `PaydayFinished` | notification |  | jobs (server) |
| `PermissionGroupsChanged` | notification |  | permissions (client) |
| `PermissionsChanged` | notification |  | permissions (client) |
| `PlayerAccessExpired` | notification | `ply` | permissions (server) |
| `PlayerAppliedToBusiness` | notification | `ply, business` | business (server) |
| `PlayerArrested` | notification | `target, officer, length, cause` | police (server) |
| `PlayerBoughtAmmo` | notification | `ply, entry` | market (server) |
| `PlayerBoughtBag` | notification | `ply, bag, price` | inventory (server) |
| `PlayerBoughtDoor` | notification | `ply, entity, total` | property (server) |
| `PlayerBoughtEntity` | notification | `ply, entry, entity` | market (server) |
| `PlayerBoughtItem` | notification | `ply, entry, item` | market (server) |
| `PlayerBoughtShipment` | notification | `ply, entry, shipment` | market (server) |
| `PlayerBoughtVehicle` | notification | `ply, entry, vehicle` | market (server) |
| `PlayerCancelledCrafting` | notification | `ply, recipe, problem` | crafting (server) |
| `PlayerChangedJob` | notification | `ply, previous, job` | jobs (server) |
| `PlayerChat` | query | `ply, text, teamOnly` | core (server) |
| `PlayerChatFlooded` | notification | `ply, duration` | chat (server) |
| `PlayerChatted` | notification | `speaker, id, text, recipients, context` | chat (server) |
| `PlayerClientReady` | notification | `ply` | core (server) |
| `PlayerCollectedPrinter` | notification | `activator, entity, major` | market (server) |
| `PlayerConfiscated` | notification | `officer, target, removed` | police (server) |
| `PlayerCraftedItem` | notification | `ply, recipe, produced` | crafting (server) |
| `PlayerDataFailed` | notification | `ply, steamId, reason` | playerdata (server) |
| `PlayerDataLoaded` | notification | `ply, steamId` | playerdata (server) |
| `PlayerDataLoading` | notification | `ply, steamId` | playerdata (server) |
| `PlayerDataUnloaded` | notification | `steamId` | playerdata (server) |
| `PlayerDataUnloading` | notification | `ply, steamId` | playerdata (server) |
| `PlayerDemoted` | notification | `target, actor, reason, job` | jobs (server) |
| `PlayerDestroyedItem` | notification | `ply, item` | inventory (server) |
| `PlayerDroppedItem` | notification | `ply, item, entity` | inventory (server) |
| `PlayerDroppedMoney` | notification | `ply, amount, money` | economy (server) |
| `PlayerDroppedWeapon` | notification | `ply, weapon` | rules (server) |
| `PlayerEarnedMoney` | notification | `receiver, amount, entry` | economy (server) |
| `PlayerEnteredLottery` | notification | `ply, cost` | lottery (server) |
| `PlayerEntitiesCleaned` | notification | `steamId, affected, mode` | dpp (server) |
| `PlayerEquippedItem` | notification | `ply, taken, definition` | inventory (server) |
| `PlayerFailedLockpick` | notification | `owner, door` | property (server) |
| `PlayerFined` | notification | `officer, target, amount, cause` | police (server) |
| `PlayerFired` | notification | `steamId, business, actor` | business (server) |
| `PlayerForeclosed` | notification | `ply, value` | property (server) |
| `PlayerGroupChanged` | notification | `ply, primary, previous` | permissions (server) |
| `PlayerHired` | notification | `target, business, actor` | business (server) |
| `PlayerInteracted` | notification | `ply, definition, target, value` | interaction (server) |
| `PlayerJobBanned` | notification | `steamId, job, expires, actor` | jobs (server) |
| `PlayerJobLoadout` | notification | `ply, job` | jobs (server) |
| `PlayerJobUnbanned` | notification | `steamId, job, actor` | jobs (server) |
| `PlayerLeftLottery` | notification | `ply, cost` | lottery (server) |
| `PlayerLicenseChanged` | notification | `ply, granted, actor` | jobs (server) |
| `PlayerLockpicked` | notification | `owner, door` | property (server) |
| `PlayerLosingWeapons` | notification | `ply, "spectate"` | admin (server), jobs (server), police (server) |
| `PlayerLostJobOnDeath` | notification | `victim, job` | jobs (server) |
| `PlayerMentioned` | notification | `entry` | chat (client) |
| `PlayerNameChanged` | notification | `ply, previous, nick` | playerdata (server) |
| `PlayerOpenedShipment` | notification | `activator, entity, entry` | market (server) |
| `PlayerPaidFine` | notification | `target, officer, major` | police (server) |
| `PlayerPaidPlayer` | notification | `sender, receiver, amount, entry` | economy (server) |
| `PlayerPaidPropertyTax` | notification | `ply, major` | property (server) |
| `PlayerPayday` | notification | `ply, 0, job, 0` | jobs (server) |
| `PlayerPickedUpItem` | notification | `ply, definition, amount, entity` | inventory (server) |
| `PlayerPickedUpMoney` | notification | `activator, major, entity` | economy (server) |
| `PlayerPlaytimeChanged` | notification | `ply, playtime` | playerdata (server) |
| `PlayerPunished` | notification | `punishment, ply` | admin (server) |
| `PlayerPurchased` | notification | `ply, entry, receipt, result` | market (server) |
| `PlayerRadioVoiceChanged` | notification | `ply, enabled` | voice (server) |
| `PlayerRammedDoor` | notification | `owner, door` | police (server) |
| `PlayerReady` | notification | `ply` | playerdata (server) |
| `PlayerReceivedSalary` | notification | `ply, major, major` | economy (server) |
| `PlayerRefusedFine` | notification | `target, officer, major` | police (server) |
| `PlayerReleased` | notification | `target, officer` | police (server) |
| `PlayerRenamedBag` | notification | `ply, bag, value` | inventory (server) |
| `PlayerRequestedLicense` | notification | `ply, issuer` | jobs (server) |
| `PlayerSearched` | notification | `officer, target, result` | police (server) |
| `PlayerSharedDoor` | notification | `owner, entity, target` | property (server) |
| `PlayerSoldDoor` | notification | `ply, entity, major` | property (server) |
| `PlayerSoldItem` | notification | `ply, definition, amount, payout` | inventory (server) |
| `PlayerSpawnProtected` | notification | `ply, duration` | rules (server) |
| `PlayerSpawnProtectionEnded` | notification | `ply` | rules (server) |
| `PlayerSpentMoney` | notification | `sender, amount, entry` | economy (server) |
| `PlayerStartedCrafting` | notification | `ply, recipe, station` | crafting (server) |
| `PlayerStartedLockpick` | notification | `owner, door` | property (server) |
| `PlayerStartedSpectating` | notification | `ply, target` | admin (server) |
| `PlayerStoppedSpectating` | notification | `ply` | admin (server) |
| `PlayerStoredWeapon` | notification | `ply, item, definition` | inventory (server) |
| `PlayerTypingChanged` | notification | `ply, typing` | chat (server) |
| `PlayerUnwanted` | notification | `target, officer` | police (server) |
| `PlayerUsedItem` | notification | `ply, item, definition` | inventory (server) |
| `PlayerUsedJobSpawn` | notification | `ply, job, spawn` | jobs (server) |
| `PlayerVoiceModeChanged` | notification | `ply, value` | voice (server) |
| `PlayerWanted` | notification | `target, officer, cause` | police (server) |
| `PlayerWarrantExpired` | notification | `target` | police (server) |
| `PlayerWarranted` | notification | `target, officer, reason` | police (server) |
| `PoliceSearchResult` | notification | `entity, licensed, weapons, items` | police (client) |
| `PollFinished` | notification | `vote, passed, yes, no, cancelled` | voting (server) |
| `PollStarted` | notification | `ply, text, vote` | voting (server) |
| `PrinterDestroyed` | notification | `entity, attacker` | market (server) |
| `PrinterOverheated` | notification | `entity` | market (server) |
| `ProfileOpened` | notification | `target, frame` | interaction (client) |
| `PropertyChanged` | notification | `index` | property (client) |
| `PropertySettingsLoaded` | notification |  | property (server) |
| `PunishmentRevoked` | notification | `punishment, actor` | admin (server) |
| `RecipeRegistered` | notification | `definition` | crafting (shared) |
| `ServerShutdown` | notification |  | core (server) |
| `ServiceProvided` | notification | `name, service` | core (shared) |
| `ServiceRemoved` | notification | `name` | core (shared) |
| `ShouldCleanupEntity` | query | `entity, steamId` | dpp (server) |
| `ShouldDisplayChat` | query | `message` | chat (client) |
| `ShouldProtectSpawn` | query | `ply, duration` | rules (server) |
| `TaxRateChanged` | notification | `id, percent, actor` | economy (server) |
| `TradeCancelled` | notification | `a, b, session` | trading (server) |
| `TradeCompleted` | notification | `a, b, summary` | trading (server) |
| `TradeEnded` | notification | `completed` | trading (client) |
| `TradeRequested` | notification | `entity` | trading (client) |
| `TradeStarted` | notification | `a, b, session` | trading (server) |
| `TransactionPosted` | notification | `entry` | economy (server) |
| `VoteAnswered` | notification | `vote` | voting (client) |
| `VoteCast` | notification | `vote, ply, answer` | voting (server) |
| `VoteFinished` | notification | `vote, result, yes, no` | voting (client), voting (server) |
| `VoteStarted` | notification | `vote` | voting (client), voting (server) |
| `WorldEntityPersisted` | notification | `entity` | world (server) |
| `WorldEntityRestored` | notification | `entity` | world (server) |
| `WorldLoaded` | notification |  | world (server) |
