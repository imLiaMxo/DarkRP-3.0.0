# Services

Each module publishes its API as a service on the `DarkRP` table. Use `DarkRP.Services:Get("Name")` when the module might be disabled. Unless noted, functions that change state are server only and return `ok, problemPhrase`.

## Economy and Currency

Amounts in the public API are main units (`12.50`). Storage, networking and player vars use integer sub units.

```lua
local Economy, Currency = DarkRP.Economy, DarkRP.Currency

Economy:GetMoney(ply)
Economy:CanAfford(ply, 250)
Economy:AddMoney(ply, 500.53, {reason = "business_sale", source = "business_system"})
Economy:TakeMoney(ply, 20, {reason = "fee", source = "my_addon"})
Economy:Pay(sender, receiver, 50)
Economy:Transfer(fromPlyOrAccount, toPlyOrAccount, 100, {reason = "rent", tax = "transfer"})
Economy:Purchase(ply, 100, {reason = "shop", source = "my_addon", to = sellerAccount})
Economy:PaySalary(ply, 45)

Currency:Format(1250)        --> "£12.50"
Currency:FormatMajor(12.5)   --> "£12.50"
Currency:Parse("£1,234.5")   --> 123450
```

Options: `reason`, `source`, `actor`, `meta`, `account` (an account type or id instead of the wallet) and `key`. A `key` makes the call idempotent: the same key is rejected as `economy.duplicate` for fifteen minutes, and `Economy:HasProcessed(key, callback)` checks the ledger beyond that.

`Purchase` adds sales tax, sends the price to `to` (or removes it from circulation) and the tax to the treasury, and returns a receipt `{price, tax, total}`.

Accounts: `Economy:GetAccounts(ply)`, `FindAccount(ply, "checking")`, `GetWallet(ply)`, `GetSystemAccount()` (the treasury), `CreateAccount(ownerType, ownerId, type, name)`, `RegisterAccountType(id, definition)`, `AccountNumber(id)`.

Taxes: `Economy:RegisterTax(id, {name})`, `GetTaxRate(id)`, `SetTaxRate(id, percent, actor)`. Built in: `sales`, `income`, `property`, `transfer`.

Prices are looked up by key so servers and addons can change them without touching the code that sells:

```lua
Economy.Prices:Define("my_addon:licence", 300)
Economy.Prices:Get("my_addon:licence", ply)
Economy.Prices:AddModifier("my_addon/sale", function(price, key, ply)
	if key == "my_addon:licence" then return price * 0.5 end
end)
```

Server owners override any key through the `economy.prices` config map.

Events: `PlayerEarnedMoney(ply, amount, entry)`, `PlayerSpentMoney`, `PlayerMoneyChanged`, `PlayerPaidPlayer`, `PlayerReceivedSalary`, `TransactionPosted(entry)`, query `CanTransact(entry)`.

## Inventory and Items

```lua
DarkRP.Items:Register("medkit", {
	name = "my_addon.medkit",
	model = "models/items/healthkit.mdl",
	category = "medical",
	weight = 0.5,
	stack = 5,
	price = 150,
	rarity = "uncommon",
	restrictions = {jobs = {"medic"}},
	onUse = function(ply, item)
		ply:SetHealth(ply:GetMaxHealth())

		return 1
	end,
})

local Inventory = DarkRP.Inventory

Inventory:Give(ply, "medkit", 2)
Inventory:Take(ply, "medkit", 1)
Inventory:Count(ply, "medkit")
Inventory:CanFit(ply, "medkit", 3)
Inventory:GiveOrDrop(ply, "medkit", 1)
```

Item fields: `name`, `description`, `model`, `category`, `weight`, `stack`, `rarity`, `maxDurability`, `weapon`, `defaultClip`, `illegal`, `tradeable`, `droppable`, `sellable`, `serialized`, `defaultMeta`, `price`, `useLabel`, `restrictions = {jobs, flags, permission, maxPerInventory, inventoryTypes, check}`, and the callbacks `onUse`, `canUse`, `onEquip`, `onDrop`. `onUse` returns how many to consume, or `false` to cancel. An item with a `weapon` is taken into the hands when used.

Instances carry `id`, `def`, `amount`, `durability`, `meta`, `serial` and `owner`. Work with them through `Inventory:GetPlayerInventory(ply)`, `ItemList(inventory)`, `SetMeta(item, key, value)`, `Damage(item, n)`, `Repair(item, n)`, `Use`, `Equip`, `Store`, `Drop`, `Sell`, `Sort`.

Inventories: `Inventory:RegisterType(id, {slots, maxWeight, persistent})`, `Create(type, ownerType, ownerId)`, `LoadOwner(ownerType, ownerId, callback)`, `AddViewer(ply, inventory, {anchor = entity})`. A player's inventory is split into bags: `GetBags(ply)`, `SetBags(ply, n)`, `BuyBag(ply)`. With a player as target, `Count` and `Take` cover the bags and any weapon item held in the hands (`HeldItems(ply)`). A weapon handed out with `ply:Give` is issued and cannot be stored: `IsIssued(weapon)`, `SetIssued(weapon, false)`.

Trading: `DarkRP.Trading:Request(a, b)`. Crafting: `DarkRP.Crafting:RegisterRecipe(id, {name, inputs = {{item, amount}}, tools, outputs, time, station, jobs, flags})`, `Crafting:Craft(ply, id, stationEntity)`.

Events: `ItemAdded`, `ItemRemoved`, `ItemMoved`, `PlayerUsedItem`, `PlayerDroppedItem`, `PlayerPickedUpItem`, `PlayerEquippedItem`, `PlayerStoredWeapon`, `PlayerSoldItem`, `PlayerBoughtBag`, `PlayerLosingWeapons`, `PlayerCraftedItem`, `TradeCompleted`; queries `CanPlayerHoldItem`, `CanPlayerUseItem`, `CanPlayerEquipItem`, `CanPlayerStoreWeapon`, `CanPlayerDropItem`, `CanPlayerMoveItem`, `CanPlayerSellItem`, `CanPlayerDestroyItem`, `CanPlayersTrade`, `CanPlayerCraft`. See the [inventory guide](guides/inventory.md).

## Jobs

```lua
DarkRP.Jobs:Register("taxi", {
	name = "Taxi Driver",
	description = "Drive people around the city.",
	color = Color(240, 200, 40),
	models = {"models/player/group01/male_07.mdl"},
	weapons = {},
	command = "taxi",
	max = 4,
	salary = 55,
	category = "services",
	radio = {"taxi"},
	flags = {driver = true},
})

DarkRP.Jobs:Of(ply)                 -- shared
DarkRP.Jobs:HasFlag(ply, "police")  -- shared
DarkRP.Jobs:SetJob(ply, "taxi", {force = true})
```

Other fields: `vote`, `license`, `permission`, `customCheck`, `from`, `ammo`, `resetOnDeath`, `loadout`. Flags used by the built-in modules: `police`, `chief`, `mayor`, `government`, `criminal`, `medic`, `dealer`, `hobo`.

Events: `PlayerChangedJob(ply, previous, current)`, `PlayerPayday`, `PlayerDemoted`; query `CanPlayerChangeJob(ply, job)`; filter `ModifySalary(amount, ply, job)`.

## Interactions

Register in a shared file. `filter` decides what the player is offered and must be cheap; the server repeats every check before running `action`.

```lua
DarkRP.Interactions:Register("my_addon.inspect_licence", {
	label = "my_addon.inspect_licence",
	target = "player",
	order = 25,
	range = 100,
	cooldown = 2,
	permission = nil,
	filter = function(ply, target) return DarkRP.Jobs:HasFlag(ply, "police") end,
	prompt = {type = "text", title = "my_addon.note", label = "my_addon.note"},
	action = function(ply, target, input) ... end,
})
```

`target` is `player`, `entity`, `vehicle`, `property` or a kind you add with `RegisterTargetKind(kind, matcher)`; `classes = {"my_entity", "my_prefix_*"}` narrows it to entity classes. `prompt.type` is `money`, `number` or `text`, validated before `action` sees it. Use `clientAction = function(target)` for things that only open a menu.

## Permissions

```lua
MODULE:Permission("bounties.manage", {description = "Cancel bounties.", default = "admin"})

DarkRP.Permissions:Has(ply, "bounties.manage")   -- shared; on the client only for the local player
DarkRP.Permissions:CanTarget(actor, target)
DarkRP.Permissions:AddToGroup(steamId, "moderator", {duration = 86400, actor = admin})
DarkRP.Permissions:Grant(steamId, "bounties.manage", {duration = 3600})
```

`default` names the lowest group that has the node, or is `false` for nobody. Player overrides beat groups; among a player's groups the heaviest one that has an opinion wins; a child group overrides its parent.

## Notifications

```lua
DarkRP.Notify:Success(ply, "bounties.placed", target:Nick())
DarkRP.Notify:Send(ply, {type = "warning", phrase = "bounties.expiring", key = "bounty-expiry", duration = 8})
DarkRP.Notify:Money(ply, 2500, "economy.reason.salary")
DarkRP.Notify:Broadcast({type = "info", phrase = "bounties.new"})
```

Identical notifications collapse into one toast with a counter. Give related notifications the same `key` and each new one replaces the last. Money toasts with the same reason add up.

## Player data, preferences and config

```lua
DarkRP.PlayerData:Get(ply, key, default)
DarkRP.PlayerData:Set(ply, key, value)
DarkRP.PlayerData:IsLoaded(ply)
DarkRP.PlayerData:GetOnline(steamId)

DarkRP.Preferences:Define("bounties.alerts", {type = "boolean", default = true, category = "general", label = "bounties.pref_alerts"})
DarkRP.Preferences:Get(ply, "bounties.alerts")   -- server
DarkRP.Preferences:Get("bounties.alerts")        -- client

DarkRP.Config:Get("bounties.minimum")
DarkRP.Config:Bind("bounties.minimum", "bounties/minimum", function(value) minimum = value end)
```

## The rest

| Service | Highlights |
| --- | --- |
| `DarkRP.Property` | `IsProperty`, `IsOwner`, `HasKeys`, `Buy`, `Sell`, `SetLocked`, `RegisterGroup`; events `PlayerBoughtDoor`, `PlayerSoldDoor`, query `CanPlayerBuyDoor` |
| `DarkRP.Police` | `IsOfficer`, `IsArrested`, `IsWanted`, `Arrest`, `Release`, `SetWanted`, `Fine`, `AddLaw`; events `PlayerArrested`, `PlayerReleased`, `PlayerWanted` |
| `DarkRP.Market` | `Register(id, {kind = "entity" \| "shipment" \| "item" \| "ammo" \| "vehicle", ...})`, `Buy`; event `PlayerPurchased`, query `CanPlayerBuy` |
| `DarkRP.Business` | `Of(ply)`, `Create`, `Hire`, `SetWage`, `SetPrice`, `Purchase`; event `BusinessSale` |
| `DarkRP.Chat` | `RegisterChannel`, `RegisterRadio`, `RegisterGroup`, `Send`, `System`; query `CanPlayerChat`, filter `FilterChatText` |
| `DarkRP.Voice` | `SetMode`, `SetRadio`, `Hears`; query `CanPlayerSpeak` |
| `DarkRP.Votes` | `Start({question, voters, duration, onResult})`, `Cast`, `Cancel` |
| `DarkRP.Admin` | `Punish(steamId, kind, {duration, reason, actor})`, `History`, `Spectate`, `Investigate` |
| `DarkRP.Ownership` | `GetOwner(entity)`, `SetOwner`, `GetEntities(steamId)` |
| `DarkRP.World` | `RegisterPlaceable(class, {name})`, `Persist(entity)`, `Forget(entity)` |
| `DarkRP.Audit` | `Log(category, action, {actor, target, data})`, `Query(filter, callback)` |
| `DarkRP.UI`, `DarkRP.HUD` | Client: `UI:Frame`, `UI:Prompt`, `UI.Menu:RegisterTab`, `HUD:Register`, `HUD:RegisterOverhead`. See [Interface](interface.md) |
| `DarkRP.Dev` | `Print(ply, lines)` for long console output |

The full list of events is in the [event reference](reference/events.md).
