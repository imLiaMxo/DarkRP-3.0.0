# Prop protection

DPP, DarkRP Prop Protection, is the `dpp` module. It records who owns every entity a player spawns or buys, decides who may touch it, and keeps building under control: prop limits, spawn permissions, anti-spam, a model list, tool and duplication checks, and clean-up when somebody leaves.

It implements CPPI, so addons that ask "who owns this?" or "may this player touch that?" get an answer without knowing DPP exists.

## What a player can touch

Five kinds of touch are judged separately:

| Touch | Covers | Protected from others | Map entities usable by everyone |
| --- | --- | --- | --- |
| Physgun | Picking up, freezing and unfreezing | yes | no |
| Gravgun | Picking up and carrying | yes | yes |
| Tools | The tool gun and context menu properties | yes | no |
| Use | The use key | no | yes |
| Damage | Shooting, burning and breaking | yes | yes |

Each has two settings, `dpp.<touch>.protect` and `dpp.<touch>.world`, with the defaults shown. So out of the box you cannot move or tool somebody else's prop, but you can press use on their door, and nobody can physgun the map.

On top of that:

- Things bought in the shop stay usable and breakable by everyone, so a money printer can still be raided. They cannot be moved or tooled by others.
- Staff with `dpp.touch.others` may touch anything, `dpp.touch.world` the map, and `dpp.touch.players` lets them pick players up.
- With `dpp.checkConstrained` on, a contraption cannot be moved or edited while it contains something the player may not touch.
- While holding the physgun, gravgun or tool gun, a pill under the crosshair names the owner of what you are looking at and shows whether you may use that tool on it.

## Buddies

Buddies are players you share your entities with. Open the main menu, choose **Prop protection** and tick what each player may do: physgun, gravgun, tools, use, damage. `/buddy <player>` shares everything, or stops sharing.

![The prop protection page of the main menu](../images/prop-protection.png)

*A software render of the Lua interface, not an in-game capture.*

Buddies are saved, and work for players who are offline too. The same page shows how many props you own against your limit and removes them all with one button. Staff also see what every player owns, with a clean-up button each, and the model list.

## Limits and spam

| Setting | Default | Meaning |
| --- | --- | --- |
| `dpp.propLimit` | `50` | Props one player may own. `0` is unlimited |
| `dpp.groupPropLimits` | none | Limits per permission group, for example `{vip = 100}` |
| `dpp.spawnCooldown` | `0.3` | Seconds between spawns |
| `dpp.antispam.ghostAfter` | `2` | Rapid spawns before new props appear ghosted |
| `dpp.antispam.denyAfter` | `6` | Rapid spawns before new props are refused |
| `dpp.antispam.bigPropVolume` | `100000` | Props larger than this always spawn ghosted |
| `dpp.ghostHeld` | `true` | Props being carried pass through players |
| `dpp.propDamage` | `false` | Whether props can hurt players. Off stops prop killing |
| `dpp.gravgunPunt` | `false` | Whether the gravity gun can launch things |

A ghosted prop is see-through and not solid. It becomes solid as soon as its owner picks it up and puts it down somewhere it does not overlap a player. `dpp.limits.bypass` skips the limit, the cooldown and anti-spam.

## What may be spawned

Spawning is a permission per kind: `dpp.spawn.props` is given to everyone, and `ragdolls`, `effects`, `entities`, `weapons`, `npcs` and `vehicles` to admins. Change who has them in the permission settings, not here.

- **Models.** `dpp.blockedModels` lists models nobody may spawn. Turn on `dpp.modelWhitelist` and the list becomes the only models allowed. Staff with `dpp.manage` edit it in the menu, with `/blockmodel` and `/unblockmodel`, or by right clicking a prop.
- **Entities.** Classes in `dpp.blockedEntities` (`darkrp_*` by default) need `dpp.spawn.restricted`, so nobody spawns a money printer from the spawn menu.
- **Tools.** Tools in `dpp.blockedTools` need `dpp.tools.restricted`. Fill `dpp.allowedTools` and every tool outside it does.
- **Duplications.** A dupe is checked before it is pasted: blocked models, restricted classes and, unless `dpp.dupeWeapons` is on, weapons all stop it.
- **Context menu.** Only the properties in `dpp.allowedProperties` are open to everyone. The rest need `dpp.properties.restricted`, and driving needs `dpp.drive`.

## When a player leaves

Their entities are removed `dpp.cleanupDelay` seconds later (120), unless they come back first. Set `dpp.cleanupMode` to `freeze` to freeze them instead, or the delay to `0` to keep them. `dpp.cleanupStaff` decides whether staff are included.

| Command | Does |
| --- | --- |
| `/buddy <player>` | Share your entities with a player, or stop |
| `/cleanup <player>` | Remove everything a player owns. Needs `dpp.cleanup` |
| `/cleanupdisconnected` | Remove what players who left still own. Needs `dpp.cleanup` |
| `/blockmodel [model]` | Add a model to the list, or the one you are looking at. Needs `dpp.manage` |
| `/unblockmodel <model>` | Take a model off the list. Needs `dpp.manage` |

## Using another prop protection addon

Set `dpp.enabled` to `false`. Ownership is still recorded, which the market, property and clean-up rely on, but touching is left to the other addon. To remove DPP altogether disable the `dpp` module.

## From code

```lua
local Ownership = DarkRP.Ownership
local DPP = DarkRP.DPP

Ownership:GetOwner(entity)                  -- SteamID64, or nil for the map
Ownership:SetOwner(entity, ply)
Ownership:GetEntities(ply:SteamID64())
Ownership:Count(ply:SteamID64())

DPP:CanTouch(ply, entity, "physgun")        -- physgun, gravgun, tool, use or damage
DPP:SetBuddy(owner, buddy, DPP.FLAGS.physgun + DPP.FLAGS.use)
DPP:IsBuddy(ownerSteamId, ply, "tool")
DPP:Cleanup(steamId)
```

CPPI is there too: `entity:CPPIGetOwner()`, `entity:CPPISetOwner(ply)`, `entity:CPPICanTool(ply, tool)`, `ply:CPPIGetFriends()` and the rest.

Decide a touch yourself by answering the query:

```lua
DarkRP.Events:On("CanPlayerTouch", "my-addon/build-zone", function(ply, entity, action)
	if action == "damage" and MyAddon:InBuildZone(entity) then return false end
end)
```

Return `true` to allow, `false` to refuse, or nothing to let DPP decide.
