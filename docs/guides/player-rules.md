# Player rules

The `rules` module holds the small rules of everyday play that are not about building or jobs: spawn protection, movement speed, respawning, dropping weapons, noclip, suicide, sprays and fall damage. Each is a setting.

## Spawning and dying

| Setting | Default | Meaning |
| --- | --- | --- |
| `rules.spawnProtection` | `5` | Seconds a player cannot be hurt after spawning. Attacking ends it early. `0` disables it |
| `rules.respawnTime` | `1` | Seconds before a dead player can respawn. A countdown is shown |
| `rules.deathView` | `default` | What the dead see: `default`, `firstperson` from the body, or `black` |
| `rules.allowSuicide` | `true` | Whether `kill` works |
| `rules.realisticFallDamage` | `true` | Fall damage grows with the speed of the impact |

## Movement

`rules.walkSpeed` (160) and `rules.runSpeed` (240) apply to everyone. A job overrides them with `walkSpeed` and `runSpeed` in its definition:

```lua
DarkRP.Jobs:Register("courier", {
	name = "Courier",
	runSpeed = 280,
	...
})
```

Arrested players move at `rules.arrestedSpeed`. Noclip needs the `rules.noclip` permission.

## Dropping weapons

`/drop` (also `/dropweapon` and `/weapondrop`) drops the weapon in your hands.

- `rules.dropWeapons` turns the command off.
- `rules.undroppable` lists classes that can never be dropped. A trailing `*` matches a prefix, so `darkrp_*` covers every gamemode tool.
- Weapons that come with your job cannot be dropped.
- `rules.dropOnDeath` drops the weapon a player was holding when they die.

A weapon that came out of the [inventory](inventory.md) drops as an item and keeps its serial number.

## Sprays

`rules.sprays` allows or forbids them.

## Without a jobs module

`rules.fallbackLoadout` is what players spawn with when the `jobs` module is disabled. With jobs loaded, loadouts come from the job.

## Rules of your own

```lua
DarkRP.Events:On("ShouldProtectSpawn", "my-addon/no-protection-in-arena", function(ply)
	if MyAddon:InArena(ply) then return false end
end)

DarkRP.Events:On("CanDropWeapon", "my-addon/keep-event-weapons", function(ply, weapon)
	if weapon.isEventWeapon then return false, "my_addon.event_weapon" end
end)
```

| Event | Kind | Arguments |
| --- | --- | --- |
| `ShouldProtectSpawn` | query | `ply` |
| `CanDropWeapon` | query | `ply, weapon` |
| `DropWeapon` | query | `ply, weapon`. Return `true` when you have dropped it yourself |
| `PlayerDroppedWeapon` | notification | `ply, weapon` |

```lua
local Rules = DarkRP.Rules

Rules:Protect(ply, 10)
Rules:IsProtected(ply)
Rules:ApplySpeeds(ply)
Rules:DropWeapon(ply, ply:GetActiveWeapon())
```
