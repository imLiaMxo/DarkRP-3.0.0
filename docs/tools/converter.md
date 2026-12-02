# DarkRP 2 converter

Paste DarkRP 2 jobs, shipments, entities, door groups or settings and get the DarkRP 3 files. It runs in your browser; nothing you paste leaves it.

<div class="github-only">
The converter is interactive and only works on the wiki site. Enable GitHub Pages for the <code>docs</code> folder, or run <code>python -m http.server</code> inside it, then open this page there.
</div>

<!-- tool: converter -->

## How to use it

1. Paste one file or several at once. Pasting `jobs.lua` together with `shipments.lua` and `entities.lua` lets the converter work out which job each `TEAM_` name refers to.
2. Read the notes under the box. **Check** means something needs your eyes, **changed** means it works differently now, **dropped** means it has no equivalent.
3. Copy each result into the file named above it, inside `addons/darkrpmodification/lua/`.
4. Start the server and run `darkrp compat`. When that list is empty, disable the `legacy` module in `darkrp_config/modules.lua`.

You do not have to convert at all. An unchanged DarkRP 2 `darkrpmodification` keeps working through the `legacy` module; see [Migrating from DarkRP 2](../migrating-from-darkrp-2.md). Converting is for when you want to stop depending on it.

## What it converts

| DarkRP 2 | Becomes | Goes in |
| --- | --- | --- |
| `DarkRP.createJob`, `AddExtraTeam` | `Jobs:Register` | `darkrp_customthings/jobs.lua` |
| `DarkRP.createCategory` for jobs | `Jobs:RegisterCategory` | `darkrp_customthings/jobs.lua` |
| `GAMEMODE.CivilProtection` | `flags = {police = true, government = true}` on each job | `darkrp_customthings/jobs.lua` |
| `DarkRP.addHitmanTeam` | `flags = {hitman = true}` on the job | `darkrp_customthings/jobs.lua` |
| `DarkRP.createShipment`, `AddCustomShipment` | A `shipment` entry, plus an `item` entry for `separate` and `noship` | `darkrp_customthings/shop.lua` |
| `DarkRP.createEntity`, `AddEntity` | An `entity` entry | `darkrp_customthings/shop.lua` |
| `DarkRP.createAmmoType` | An `ammo` entry | `darkrp_customthings/shop.lua` |
| `DarkRP.createVehicle`, `AddCustomVehicle` | A `vehicle` entry | `darkrp_customthings/shop.lua` |
| `AddDoorGroup`, `DarkRP.createEntityGroup` | `Property:RegisterGroup` | `darkrp_customthings/doors.lua` |
| `DarkRP.createGroupChat` | `Chat:RegisterGroup` | `darkrp_customthings/chat.lua` |
| `DarkRP.createAgenda`, `AddAgenda` | `Agendas:Register` | `darkrp_customthings/jobs.lua` |
| `GM.Config.x = y`, `GAMEMODE.DefaultTeam` | `DarkRP.Config:SetMany` | `darkrp_config/settings.lua` |

### Jobs in detail

| DarkRP 2 field | DarkRP 3 |
| --- | --- |
| `command` | Also becomes the job's id |
| `model` | `models` |
| `weapons` | Old tool names are renamed (`arrest_stick` to `darkrp_arrest_baton` and so on). `pocket`, `weaponchecker` and `med_kit` are removed |
| `admin = 1`, `admin = 2` | `permission = "jobs.admin_only"` or `"jobs.superadmin_only"`, registered at the top of the file |
| `vote`, `RequiresVote` | `vote = true` |
| `hasLicense` | `license` |
| `candemote = false` | `canDemote = false` |
| `NeedToChangeFrom` | `from`, as job ids |
| `mayor`, `chief`, `medic`, `cook`, `hobo` | `flags` |
| `category` | A category id. Citizens, Civil Protection and Gangsters map to the built-in `citizens`, `government` and `criminals` |
| `PlayerLoadout` | `loadout` |
| `PlayerSpawn` | A `PlayerSpawn` hook that checks the job |
| `customCheck` | Kept. `ply:Team() == TEAM_X` inside it is rewritten to compare job ids |

## What it cannot do

- **It reads text, it does not run your code.** A job built in a loop, or with fields filled in from variables it cannot see, is kept as written and flagged.
- **Only top-level definitions are converted.** One inside an `if` or a function is left alone and flagged.
- **Function bodies are copied, not rewritten.** Calls such as `ply:isCP()` or `ply:getDarkRPVar("money")` still need the `legacy` module. Each one is flagged with its replacement.
- **A `TEAM_` name it has not seen is guessed** from the name itself, and flagged. Paste the file that defines the job to get it right.
- **Features DarkRP 3 does not have are dropped:** hunger mod food, demote groups, and per-job hooks other than `PlayerSpawn` and `PlayerLoadout`.
- **Ids are new.** A shop entry called "Desert eagle" becomes `shipment_desert_eagle`. An entry whose new id matches a built-in one replaces it, and is flagged.

Player data is not touched by any of this. Wallets, names, door settings and jail positions are imported separately with `darkrp migratelegacy`.
