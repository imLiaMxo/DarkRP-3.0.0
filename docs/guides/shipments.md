# Shipments

A shipment is a crate holding several of one weapon or item. A dealer buys the crate, and anyone who uses it takes one out until it is empty. It is how weapons reach players without every job being able to buy them directly.

## Add a shipment

In `addons/darkrpmodification/lua/darkrp_customthings/shop.lua`:

```lua
DarkRP.Market:Register("shipment_ar2", {
	kind = "shipment",
	name = "Pulse Rifle",
	weapon = "weapon_ar2",
	amount = 10,
	price = 12000,
	category = "shipments",
	flags = {"dealer"},
})
```

| Field | Meaning |
| --- | --- |
| `weapon` | Weapon class dropped next to the crate each time it is used |
| `item` | [Inventory item](items.md) id placed in the user's inventory each time it is used |
| `amount` | How many the crate holds. Defaults to `1` |
| `flags`, `jobs` | Who may buy it. The built-in shipments use `flags = {"dealer"}` |

The shared fields (`price`, `category`, `permission`, `customCheck`, `command`) are described under [Shop entries](shop.md). `price` is for the whole crate.

### Weapon or item

Give a shipment both when you can:

```lua
weapon = "weapon_pistol",
item = "weapon_pistol",
```

With the inventory module loaded, each use puts one in the user's inventory and is refused when it does not fit. `item` names the item; a shipment with only `weapon` uses the item that belongs to that weapon, and one is made for any scripted weapon that does not have its own. Without the inventory module, or for a class that is not a weapon the server knows, the weapon is dropped just above the crate instead.

## How the crate behaves

- It appears in front of the buyer, who becomes its owner.
- It is a physics prop: it can be carried, stacked and stolen.
- Using it takes one out. `market.shipmentUseCooldown` (half a second by default) stops it being emptied in one keypress.
- The label and the number left are networked and shown when a player looks at it.
- At zero it removes itself.

## Selling single weapons

To let a job buy one weapon at a time instead of a crate, register it as an item entry:

```lua
DarkRP.Market:Register("single_pistol", {
	kind = "item",
	name = "Pistol",
	weapon = "weapon_pistol",
	price = 300,
	category = "weapons",
	flags = {"dealer"},
})
```

## Events

| Event | Kind | Arguments |
| --- | --- | --- |
| `CanPlayerBuy` | query | `ply, entry` |
| `PlayerBoughtShipment` | notification | `ply, entry, shipment` |
| `PlayerOpenedShipment` | notification | `activator, shipment, entry` |

Log every weapon that leaves a crate:

```lua
DarkRP.Events:On("PlayerOpenedShipment", "my-addon/log-shipments", function(ply, shipment, entry)
	DarkRP.Audit:Log("shipments", "opened", {actor = ply, data = {entry = entry.id, left = shipment:GetRemaining()}})
end)
```

## Built-in shipments

| Id | Contents | Price |
| --- | --- | --- |
| `shipment_pistol` | 10 × `weapon_pistol` | 2,400 |
| `shipment_smg` | 10 × `weapon_smg1` | 7,200 |
| `shipment_shotgun` | 10 × `weapon_shotgun` | 9,600 |
| `shipment_revolver` | 10 × `weapon_357` | 6,400 |

Remove one with `DarkRP.Defaults:Disable("shipments", "shipment_smg")` in `darkrp_config/modules.lua`, or change its price through `economy.prices` with the key `market:shipment_smg`.

## Coming from DarkRP 2

`DarkRP.createShipment` still works through the `legacy` module, including `separate` and `noship`. A `separate` shipment also registers the single-weapon entry for you. See [Migrating from DarkRP 2](../migrating-from-darkrp-2.md).
