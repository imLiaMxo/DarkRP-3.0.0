# Inventory

Every player carries one inventory: a grid of slots split into bags. Hold the context menu key (C by default) and it slides up along the bottom of the screen. Let go and it is gone again.

![The inventory shown while holding the context menu key](../images/inventory-context.png)

*A software render of the Lua interface, not an in-game capture. Items are drawn as icons here; in game each slot shows the item's 3D model.*

The same panel opens as a window from the inventory key (I by default, changeable in the preferences), `/inventory`, the Inventory page of the main menu, and whenever you open a container, a stash or a shop's stock.

## Using it

| Do this | To |
| --- | --- |
| Drag an item onto a slot | Move it, merge it into a matching stack, or swap the two |
| Drag an item onto a bag tab | Move it to that bag. Hover a tab while dragging to look inside first |
| Drag an item out of the inventory | Drop it on the ground in front of you |
| Double click | Use it: equip a weapon, eat food, load ammo. In a container, take the item |
| Right click | Use, Split, Drop, Quick sell and Destroy |
| Type in the search box | Dim everything that does not match the name, kind or serial number |
| Sort button | Stack everything up and order it by rarity, value, name or type |
| Store button | Put a weapon you are carrying into the inventory |

Hovering an item shows its rarity, what it is worth, what it sells for, its serial number and, for a weapon, how many rounds are loaded.

Dropped items lie on the ground as `darkrp_item` entities. Press use on one to pick it up.

## Weapons

Using a weapon takes it out of the inventory and puts it in your hands, with the rounds that were in its magazine when it was stored. The **store** button, `/holster` or the console command `darkrp_inventory_store` puts the weapon you are holding back.

- A weapon in your hands is **lost when you die**. What is in the inventory is never touched by death. Turn on `inventory.deathKeepsWeapons` to send held weapons back to the inventory instead.
- Changing job, being arrested and spectating put the weapons you took out back in the inventory first, so only dying costs you a weapon. If the inventory is full the weapon is left at your feet.
- Leaving the server puts them back too. With a full inventory the weapon is kept for you instead of dropped: you are told it is waiting when you return, and it comes back the moment a slot is free.
- A weapon in your hands is saved along with the rest of your inventory, so a crash or a restart puts it back in the bag rather than losing it.
- `/drop` on a weapon that came from the inventory leaves it on the ground as an item, serial number and all.
- You can carry one weapon of each kind. Equipping a second pistol while you hold one is refused.

Any weapon you pick up can be stored, not only the ones with an item of their own. A scripted weapon without one gets an item made for it, named after the weapon and using its world model. That is also how weapon shipments from DarkRP 2 content end up in the inventory.

### Issued weapons

A weapon that was handed straight to a player is **issued** and cannot be stored, so nothing that is free can be turned into items and sold. That covers the weapons in a job's `weapons` list, anything a job's `loadout` function gives, the spawn menu, and any command or addon that calls `ply:Give`. Dropping an issued weapon and picking it up again does not change that, for the player who dropped it or for anyone else.

Weapons that came out of the inventory, and weapons found lying in the world, can be stored.

An addon that takes payment and then hands the weapon over with `ply:Give` should say so, or its customers cannot put their purchase away:

```lua
local weapon = ply:Give("weapon_shotgun")

DarkRP.Inventory:SetIssued(weapon, false)
```

To refuse a weapon that would otherwise be accepted, such as one an NPC dropped, return `false` from `CanPlayerStoreWeapon`.

## Bags

A bag is one page of `inventory.bagSlots` slots (60). Everyone starts with `inventory.startingBags` and can unlock more with the **+** tab, up to `inventory.maxBags`. The first extra bag costs `inventory.bagPrice`, the second twice that, and so on. Click a bag's name, or right click its tab, to rename it.

## Quick sell

Quick sell pays `inventory.sellRate` percent of an item's price (50 by default). Set it to `0` to turn selling off. Items without a price, items that cannot be traded and items registered with `sellable = false` cannot be sold.

The price used is what the item is worth: its base price, including any override in `economy.prices`, or the cheapest price the shop sells one for when that is lower. A shipment of ten pistols for 2,400 makes a pistol worth 240 to quick sell, whatever a single pistol costs, so buying in bulk and selling back can never pay more than was spent.

Discounts given to particular players are not taken into account. Keep such discounts smaller than the sell rate, or buying and selling back becomes a way to print money.

## Containers and stashes

Containers (`darkrp_container`), personal stashes (`darkrp_stash`) and shop stock open in the same window, above your bag. Drag between the two, double click to take, or right click an item of yours and choose **Move to**.

![A container open above the inventory, with an item's menu](../images/inventory-window.png)

*A software render of the Lua interface, not an in-game capture.*

A container's owner can lock it with the padlock button. Staff place containers and stashes with `/place darkrp_container` and `/place darkrp_stash`.

## Commands

| Command | Does |
| --- | --- |
| `/inventory`, `/inv` | Open the inventory window |
| `/holster` | Put the weapon you are holding away |
| `/drop` | Drop the weapon you are holding |
| `/giveitem <player> <item> [amount]` | Give an item. Needs `inventory.manage` |
| `/takeitem <player> <item> [amount]` | Take an item. Needs `inventory.manage` |
| `/clearinventory <player>` | Destroy everything a player carries: the bag, their hands and anything waiting for room. Needs `inventory.manage` |

## Preferences

Each player chooses these for themselves in the preferences menu:

- Show the inventory while holding the context menu key
- Drop items by dragging them out of the inventory
- Ask before destroying an item
- Ask before quick selling an item
- The key that opens the inventory window

`inventory.contextMenu` turns the hold-to-show card off for everyone.

## Settings

| Setting | Default | Meaning |
| --- | --- | --- |
| `inventory.bagSlots` | `60` | Slots in one bag. Needs a restart |
| `inventory.startingBags` | `1` | Bags everyone has |
| `inventory.maxBags` | `2` | Most bags a player can own |
| `inventory.bagPrice` | `25000` | Price of the first extra bag |
| `inventory.sellRate` | `50` | Percent paid by quick sell. `0` disables it |
| `inventory.contextMenu` | `true` | Allow the inventory to show while the context menu key is held |
| `inventory.deathKeepsWeapons` | `false` | Return held weapons to the inventory on death |
| `inventory.unstorableWeapons` | tools and keys | Weapon classes that can never be stored |
| `inventory.playerWeight` | `0` | Weight a player can carry. `0` is unlimited |
| `inventory.weaponWear` | `0` | Condition a weapon loses per shot. `0` turns wear off |

The rest are in the [configuration reference](../reference/config.md).

## From code

```lua
local Inventory = DarkRP.Inventory

Inventory:Give(ply, "health_kit", 2)       -- ok, problemPhrase
Inventory:Take(ply, "lockpick", 1)         -- also takes one held in the hands
Inventory:Count(ply, "weapon_pistol")      -- counts the bag and the hands

Inventory:Equip(ply, item)                 -- take a weapon item into the hands
Inventory:Store(ply, ply:GetActiveWeapon())
Inventory:HeldItems(ply)                   -- item instances currently in the hands
Inventory:ItemOfWeapon(weapon)             -- the item behind a weapon entity, if any
Inventory:PutAwayAll(ply)                  -- return every held weapon to the bag
Inventory:IsIssued(weapon)                 -- handed out for free, so not storable
Inventory:SetIssued(weapon, false)         -- mark a weapon you sold as storable

Inventory:GetBags(ply)
Inventory:SetBags(ply, 3)
Inventory:Sell(ply, item, amount)
DarkRP.Items:GetSellValue("weapon_pistol") -- what quick sell takes its share of
Inventory:Sort(Inventory:GetPlayerInventory(ply), "value")
```

Taking a player's weapons away for anything but death? Tell the inventory first so held items go back to the bag:

```lua
DarkRP.Events:Emit("PlayerLosingWeapons", ply, "my-addon")
ply:StripWeapons()
```

| Event | Kind | Arguments |
| --- | --- | --- |
| `CanPlayerEquipItem` | query | `ply, item, definition` |
| `CanPlayerStoreWeapon` | query | `ply, weapon, item` |
| `CanPlayerSellItem` | query | `ply, item, amount, payout` |
| `CanPlayerDestroyItem` | query | `ply, item` |
| `CanPlayerBuyBag` | query | `ply, bag, price` |
| `PlayerEquippedItem` | notification | `ply, item, definition` |
| `PlayerStoredWeapon` | notification | `ply, item, definition` |
| `PlayerSoldItem` | notification | `ply, definition, amount, payout` |
| `PlayerDestroyedItem` | notification | `ply, item` |
| `PlayerBoughtBag` | notification | `ply, bag, price` |
| `PlayerLosingWeapons` | notification | `ply, reason` |

Defining items of your own is covered in [Items and crafting](items.md).

## Upgrading

Earlier builds kept equipped weapons in separate equipment slots. Those slots are gone. Anything a player still had in them moves into their bag the first time they join, and waits for room if the bag is full.
