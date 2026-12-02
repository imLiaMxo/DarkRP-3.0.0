# Migrating from DarkRP 2

The `legacy` module keeps DarkRP 2 content running while you move it over. Nothing is removed outright: an old call works, does the equivalent new thing and records a deprecation warning with the file and line that made it.

```
darkrp compat
```

lists every deprecated call seen so far, where it came from and how often. Work through that list at your own pace. When it is empty you can disable the `legacy` module.

## Your existing darkrpmodification

Drop it into `addons/` unchanged. These are read from the same places as before:

| File | Handling |
| --- | --- |
| `darkrp_config/settings.lua` | `GM.Config.x = y` is mapped onto the new configuration where an equivalent exists. Other keys are kept and readable through `GAMEMODE.Config` |
| `darkrp_config/disabled_defaults.lua` | Disabled modules and default jobs are honoured |
| `darkrp_config/mysql.lua` | `RP_MySQLConfig` configures the database. Never sent to clients |
| `darkrp_customthings/jobs.lua` | `DarkRP.createJob`, `TEAM_` globals, `GAMEMODE.DefaultTeam`, `GAMEMODE.CivilProtection` |
| `darkrp_customthings/shipments.lua` | `DarkRP.createShipment`, including `separate` and `noship` |
| `darkrp_customthings/entities.lua` | `DarkRP.createEntity`, with its buy command |
| `ammo.lua`, `vehicles.lua`, `doorgroups.lua`, `groupchats.lua`, `categories.lua` | `createAmmoType`, `createVehicle`, `AddDoorGroup`, `createGroupChat`, `createCategory` |
| `darkrp_language/*.lua` | `DarkRP.addLanguage`, `DarkRP.addPhrase` |
| `darkrp_modules/<name>/` | Folders without a `module.lua` load the old way: `sh_`, then `sv_`, then `cl_` files |

### Settings that carry over

`startingmoney`, `paydelay`, `changejobtime`, `demotetime`, `DefaultWeapons`, `maxdoors`, `doorcost`, `vehiclecost`, `jailtimer`, `wantedtime`, `searchtime`, `lockdowndelay`, `talkDistance`, `whisperDistance`, `yellDistance`, `ooc`, `voiceDistance`, `voiceradius`, `allowrpnames`, `currency`, `currencyLeft`, `currencyThousandSeparator`, `dropmoneyondeath`, `maxlaws`, `walkspeed`, `runspeed`, `arrestspeed`, `respawntime`, `babygod`, `babygodtime`, `deathblack`, `dropweapondeath`, `allowsprays`, `realisticfalldamage`, `lottery`, `minlotterycost`, `maxlotterycost`, `DisabledCustomModules`.

### Things that are different

- **Weapons.** Tool weapons were renamed and are translated in job definitions: `keys`, `arrest_stick`, `unarrest_stick`, `door_ram`, `lockpick`, `stunstick`. The pocket, weapon checker and medkit SWEPs are gone (the inventory, the police search and health kit items replace them) and are dropped from loadouts. The CS:S weapon pack is not bundled; shipments that reference classes you do not have installed will not deliver.
- **Inventory instead of the pocket.** Bought weapons and shipment contents go into the player's [inventory](guides/inventory.md), opened by holding the context menu key. Using a weapon there takes it into the hands and `/holster` puts it back. Every scripted weapon gets an inventory item automatically, so your shipments need no changes.
- **Prop protection.** FPP is replaced by [DPP](guides/prop-protection.md), which speaks CPPI. Addons that call CPPI functions keep working; addons that reach into `FPP` tables directly do not. Buddies, the blocked model list and tool restrictions have to be set up again.
- **Money.** Balances have sub units. `ply:addMoney(100)` and `ply:getDarkRPVar("money")` still work in main units.
- **Hits.** `DarkRP.addHitmanTeam(TEAM_X)` still works and sets the `hitman` flag on the job. Contracts are handled by the [hitman](guides/hitman.md) module: the fee is held when the hitman accepts and paid out on the kill.
- **Agendas, lottery, licences and votes** are all here: see [Government, votes and licences](guides/government.md). `DarkRP.createAgenda`, `DarkRP.createVote` and `DarkRP.createQuestion` keep working.
- **Not included.** The hunger mod and AFK mode. Their creation functions are accepted and report themselves as unsupported.
- **Admin jobs.** `admin = 1` and `admin = 2` become the permission nodes `legacy.job.admin` and `legacy.job.superadmin`.

## API equivalents

| DarkRP 2 | DarkRP 3 |
| --- | --- |
| `DarkRP.createJob(name, tbl)` | `DarkRP.Jobs:Register(id, definition)` |
| `DarkRP.createShipment`, `createEntity`, `createAmmoType`, `createVehicle` | `DarkRP.Market:Register(id, definition)` |
| `GM.Config.x = y` | `DarkRP.Config:Set(key, value)` |
| `ply:getDarkRPVar("money")`, `ply:canAfford(n)` | `DarkRP.Economy:GetMoney(ply)`, `DarkRP.Economy:CanAfford(ply, n)` |
| `ply:addMoney(n)` | `DarkRP.Economy:AddMoney(ply, n, {reason, source})` / `TakeMoney` |
| `ply:setDarkRPVar(k, v)` | `DarkRP.Vars:Define` and `DarkRP.Vars:Set` |
| `ply:changeTeam(t, force)` | `DarkRP.Jobs:SetJob(ply, id, {force = true})` |
| `ply:isCP()`, `ply:isMayor()` | `DarkRP.Jobs:HasFlag(ply, "police")`, `"mayor"` |
| `ply:arrest(time, cop)`, `ply:unArrest()` | `DarkRP.Police:Arrest(ply, cop, time)`, `Release` |
| `ply:wanted(cop, reason)` | `DarkRP.Police:SetWanted(ply, cop, reason)` |
| `ent:isKeysOwned()`, `ent:getDoorOwner()` | `DarkRP.Property:IsOwned(ent)`, `GetOwner(ent)` |
| `ent:keysLock()` | `DarkRP.Property:SetLocked(ent, true)` |
| `DarkRP.notify(ply, type, len, msg)` | `DarkRP.Notify:Send(ply, {type, phrase or text})` |
| `DarkRP.defineChatCommand` | `MODULE:Command` |
| `DarkRP.createAgenda(title, managers, listeners)` | `DarkRP.Agendas:Register(id, {title, managers, listeners})` |
| `DarkRP.createVote`, `DarkRP.createQuestion` | `DarkRP.Votes:Start({question, voters, duration, onResult})` |
| `ent:CPPIGetOwner()`, `FPP` | `DarkRP.Ownership:GetOwner(ent)`, `DarkRP.DPP:CanTouch(ply, ent, action)` |
| the pocket | `DarkRP.Inventory:Give`, `Take`, `Equip`, `Store` |
| `DarkRP.formatMoney(n)` | `DarkRP.Currency:FormatMajor(n)` |
| `DarkRP.getPhrase(key, ...)` | `DarkRP.L(key, ...)` |
| hook `playerBoughtDoor` | event `PlayerBoughtDoor` |
| hook `OnPlayerChangedTeam` | event `PlayerChangedJob` |
| hook `playerArrested` | event `PlayerArrested` |
| hook `playerWalletChanged` | event `PlayerMoneyChanged` |
| hook `playerCanChangeTeam` | query `CanPlayerChangeJob` |
| hook `canBuyShipment` and friends | query `CanPlayerBuy` |

The old hooks are still fired from the new events, so existing addons keep reacting.

## Player data

DarkRP 2 kept wallets and roleplay names in `darkrp_player`, in the same database the new tables use. Import them once from the **server console**:

```
darkrp migratelegacy dry
darkrp migratelegacy
```

The dry run reports what would happen without writing. The import:

- creates a wallet for every player who does not have one yet, with their old balance converted to sub units, and writes a ledger entry with the reason `legacy_migration`;
- carries over roleplay names;
- resolves pre-2.6 rows through the `playerinformation` table and reports the ones it cannot identify;
- copies door settings (`darkrp_door`, `darkrp_doorgroups`) and jail positions;
- never touches a player who already has a wallet, so it is safe to run again.

Imported players do not receive the starting balance on top. The old tables are left in place.

Running it in game needs the permission `legacy.migrate`, which no group is given by default; only groups holding the `*` wildcard, such as `superadmin`, have it.

## Converting your files

The [DarkRP 2 converter](tools/converter.md) turns pasted jobs, shipments, entities, door groups and settings into the DarkRP 3 form and lists everything it changed or could not carry over. Use it when you are ready to stop relying on the compatibility layer.

## Turning the layer off

Once `darkrp compat` stays empty, add `"legacy"` to `darkrp_config/modules.lua`. The `TEAM_` globals, `GM.Config` and the old functions disappear with it.
