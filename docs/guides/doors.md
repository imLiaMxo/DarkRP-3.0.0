# Doors and property

Doors and, if you allow it, vehicles can be owned. An owner can lock them, hand out keys and give them a title. Staff decide per map which doors are for sale, which belong to a group such as the police, and what each one costs.

## Setting up a map

Look at a door and use these. They need `property.manage`, which `superadmin` has, and they are saved per map.

| Command | Does |
| --- | --- |
| `/doorownable` | Toggles whether the door can be bought at all. Use it on spawn rooms and public buildings |
| `/doorgroup police` | Reserves the door for a door group. `/doorgroup none` clears it |
| `/doorprice 250` | Gives this door its own price. `/doorprice` with no number resets it |
| `/forcesell` | Takes the door away from its owner |

## What players do

| Command | Does |
| --- | --- |
| `/buydoor`, `/selldoor` | Buy or sell what you are looking at. Selling refunds `property.refundRatio` of the price |
| `/addowner <player>`, `/removeowner <player>` | Hand out or take back keys |
| `/doortitle [title]` | Name the property |
| `/sellalldoors` | Sell everything |

The same actions are on the interaction menu (F2 or G). The keys every player carries lock with left click and unlock with right click; used on a door you have no keys for, they knock.

## Door groups

A door group gives everyone who matches it keys to every door assigned to it, without anyone buying anything.

```lua
DarkRP.Property:RegisterGroup("medics", {
	name = "Hospital",
	isMember = function(ply) return DarkRP.Jobs:Of(ply).id == "medic" end,
})
```

Put it in a shared file such as `darkrp_customthings/doors.lua`, then assign doors in game with `/doorgroup medics`. The built-in groups are `government` (any job with the `government` flag) and `police` (the `police` flag).

## Prices

The base price of a door is the price key `property:door`, and of a vehicle `property:vehicle`. Change them in `darkrp_config/settings.lua`:

```lua
DarkRP.Config:Set("economy.prices", {
	["property:door"] = 45,
	["property:vehicle"] = 60,
})
```

A door given a price with `/doorprice` ignores the base price. Owners also pay property tax every `property.taxInterval` seconds when `economy.tax.property` is above zero; an owner who cannot pay loses the property.

## More kinds of door

Doors are recognised by entity class. The standard door classes are registered already; add your own, for example a custom gate entity:

```lua
DarkRP.Property:RegisterClass("my_garage_door")
```

## From code

```lua
local Property = DarkRP.Property

Property:IsProperty(entity)
Property:IsOwned(entity)
Property:GetOwner(entity)             -- the owning player, or nil
Property:IsOwner(ply, entity)
Property:HasKeys(ply, entity)         -- owner, co-owner or group member
Property:GetPrice(entity, ply)
Property:OwnedBy(ply)                 -- list of entities
Property:Buy(ply, entity)             -- server: ok, phrase
Property:Sell(ply, entity)            -- server
Property:SetLocked(entity, true)      -- server
```

| Event | Kind | Arguments |
| --- | --- | --- |
| `CanPlayerBuyDoor` | query | `ply, entity` |
| `PlayerBoughtDoor` | notification | `ply, entity, price` |
| `PlayerSoldDoor` | notification | `ply, entity, refund` |
| `PlayerSharedDoor` | notification | `owner, entity, target` |
| `CanPlayerLockpick` | query | `ply, door` |
| `PlayerLockpicked` | notification | `ply, door` |
| `PlayerRammedDoor` | notification | `ply, door` |
| `PlayerPaidPropertyTax` | notification | `ply, amount` |

Stop wanted players buying property:

```lua
DarkRP.Events:On("CanPlayerBuyDoor", "my-addon/no-wanted-buyers", function(ply)
	if DarkRP.Police:IsWanted(ply) then
		return false, "my_addon.wanted_cannot_buy"
	end
end)
```

## Settings

`property.maxDoors`, `property.refundRatio`, `property.range`, `property.vehicles`, `property.lockpickTime` and `property.lockpickChance`. See the [configuration reference](../reference/config.md).
