# Jobs

A job is a team a player can join. It decides their salary, model, loadout and what they are allowed to do.

## Add a job

Put this in `addons/darkrpmodification/lua/darkrp_customthings/jobs.lua`. The file is shared, so the job exists on the server and on every client.

```lua
local Jobs = DarkRP.Jobs

Jobs:Register("taxi", {
	name = "Taxi Driver",
	description = "Drive people around the city and agree a fare before you set off.",
	color = Color(240, 200, 40),
	models = {"models/player/group01/male_07.mdl", "models/player/group01/female_02.mdl"},
	weapons = {},
	command = "taxi",
	max = 4,
	salary = 55,
	category = "transport",
})
```

The first argument is the job's id. It never changes, is what other code refers to, and is the default chat command. Registering the same id again replaces the job, which is how you change a built-in one.

Players join from the Jobs tab of the F4 menu or by typing the command: `/taxi`.

## Fields

| Field | Type | Default | Meaning |
| --- | --- | --- | --- |
| `name` | string | the id | Shown everywhere. May be a phrase key |
| `description` | string | empty | Shown on the job card |
| `color` | Color | green | Team colour |
| `models` | list or string | a citizen | Player models. With more than one the player can pick |
| `weapons` | list | none | Weapon classes given on spawn, on top of `jobs.defaultWeapons` |
| `ammo` | map | none | Ammo given on spawn: `{Pistol = 60}` |
| `command` | string | the id | Chat command that joins the job |
| `aliases` | list | none | Extra commands: `{"cp"}` |
| `max` | number | `0` | Most players in the job at once. `0` is unlimited |
| `salary` | number | `0` | Paid every `jobs.paydayInterval` seconds, in main units |
| `category` | string | `citizens` | Category id. Unknown categories are created |
| `sortOrder` | number | `100` | Position inside the category, lowest first |
| `flags` | map | none | What the job counts as. See below |
| `radio` | list | none | Radio channels the job can use: `{"police"}` |
| `vote` | boolean | `false` | Joining starts a server vote |
| `license` | boolean | `false` | Members hold a gun licence |
| `from` | string or list | none | Job the player must currently have |
| `permission` | string | none | Permission node needed to join |
| `customCheck` | function | none | `function(ply)` returning `false` to refuse |
| `resetOnDeath` | boolean | `false` | Dying returns the player to the default job |
| `canDemote` | boolean | `true` | `false` protects members from demotion votes |
| `loadout` | function | none | `function(ply, job)`; return `true` to skip the standard loadout |

### Flags

Flags are how the rest of the gamemode recognises a job without knowing its id. A job can have several.

| Flag | Effect |
| --- | --- |
| `police` | Can arrest, search, issue warrants and fines |
| `chief` | Leads the police. Combine with `police` |
| `mayor` | Sets laws, taxes and lockdowns |
| `government` | Shares the government door group and group chat |
| `criminal` | Shares the criminal group chat. Sees criminal-only shop entries |
| `dealer` | Sees dealer-only shop entries such as weapon shipments |
| `medic`, `hobo` | Carried by the built-in jobs so addons and the legacy `ply:isMedic()` style checks can recognise them |

Invent your own and test for them anywhere:

```lua
flags = {driver = true}

if DarkRP.Jobs:HasFlag(ply, "driver") then
	...
end
```

## Categories

```lua
Jobs:RegisterCategory("transport", {
	name = "Transport",
	color = Color(240, 200, 40),
	sortOrder = 35,
})
```

Categories group jobs in the menu. The built-in ones are `citizens` (10), `government` (20), `services` (30) and `criminals` (40); the number is their `sortOrder`.

## Restricting who can join

```lua
Jobs:Register("swat", {
	name = "SWAT",
	from = "police",
	max = 2,
	permission = "jobs.swat",
	customCheck = function(ply) return ply:Frags() >= 0 end,
	...
})
```

Checks run in this order and the first that fails explains itself to the player: permission, job ban, `max`, `from`, the change cooldown, `customCheck`, then any listener of the `CanPlayerChangeJob` query.

For rules that depend on other systems, listen instead of editing the job:

```lua
DarkRP.Events:On("CanPlayerChangeJob", "my-addon/no-wanted-police", function(ply, job)
	if job.flags.police and DarkRP.Police:IsWanted(ply) then
		return false, "my_addon.wanted_cannot_join"
	end
end)
```

## Votes, licences and loadouts

- `vote = true` makes joining an election. Everyone votes; the player joins if it passes.
- `license = true` gives members a gun licence for as long as they hold the job.
- `loadout` replaces or extends what the job spawns with:

```lua
loadout = function(ply)
	ply:Give("weapon_medkit")
	ply:SetArmor(50)
end,
```

Return `true` from it to skip `jobs.defaultWeapons`, `weapons` and `ammo` entirely.

## Changing and removing built-in jobs

Remove one before the modules load, in `darkrp_config/modules.lua`:

```lua
DarkRP.Defaults:Disable("jobs", "hobo")
```

Change one by registering its id again in `darkrp_customthings/jobs.lua` with the full definition, or adjust a field after it exists:

```lua
DarkRP.Jobs:Get("police").max = 8
```

The built-in ids are `citizen`, `hobo`, `police`, `chief`, `mayor`, `gundealer`, `medic`, `gangster` and `mobboss`. `jobs.default` names the job every player starts in.

## From code

```lua
local Jobs = DarkRP.Jobs

Jobs:Of(ply)                                  -- the player's job definition
Jobs:HasFlag(ply, "police")
Jobs:Get("taxi")
Jobs:GetAll()                                 -- sorted for display
Jobs:Count("taxi")                            -- players in the job
Jobs:SetJob(ply, "taxi", {force = true})      -- server
Jobs:CanBecome(ply, Jobs:Get("taxi"))         -- server: ok, phrase
```

| Event | Kind | Arguments |
| --- | --- | --- |
| `CanPlayerChangeJob` | query | `ply, job` |
| `PlayerChangedJob` | notification | `ply, previous, current` |
| `PlayerJobLoadout` | notification | `ply, job` |
| `PlayerPayday` | notification | `ply, amount, job, tax` |
| `ModifySalary` | filter | `amount, ply, job` |
| `PlayerDemoted` | notification | `target, actor, reason, job` |

Double salaries during an event:

```lua
DarkRP.Events:On("ModifySalary", "my-addon/happy-hour", function(amount)
	return amount * 2
end)
```

## Settings

`jobs.default`, `jobs.paydayInterval`, `jobs.changeCooldown`, `jobs.defaultWeapons`, `jobs.announceChanges`, `jobs.persistJob`, `jobs.keepLicense` and `jobs.resetOnDeath` are the ones most servers touch. All of them are in the [configuration reference](../reference/config.md).
