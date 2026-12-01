# Hitman

A hitman is paid to kill another player. The customer's money is taken when the hitman accepts and held until the job is over: the hitman gets it for the kill, and the customer gets it back if the contract fails.

The Mob Boss is a hitman out of the box. The `hitman` module can be disabled like any other.

## How a contract runs

1. The customer walks up to a hitman, opens the interaction menu and chooses **Hire as hitman**, or types `/requesthit <hitman> <target>`.
2. They pick the target and confirm the fee.
3. The hitman is asked whether they accept. They have `hitman.acceptTime` seconds to answer.
4. On acceptance the fee leaves the customer's wallet. The hitman sees the target, the reward and the time left on their HUD. Nobody else can see the contract.
5. The hitman kills the target and is paid.

![The contract card on the hitman's HUD](../images/hitman-contract.png)

*A software render of the Lua interface, not an in-game capture.*

The contract fails, and the customer is refunded, when:

- time runs out (`hitman.duration`)
- the hitman dies, is arrested, changes job or leaves
- somebody else kills the target, or the target leaves
- the customer leaves
- the hitman gives it up with `/abandonhit`, or staff cancel it

A hitman holds one contract at a time, and so does a customer. A customer waits `hitman.customerCooldown` seconds between contracts, and the same player cannot be targeted again for `hitman.targetCooldown` seconds. If the hitman changes their fee while the customer is confirming, the order is refused and the customer is shown the new fee.

## Commands

| Command | Does |
| --- | --- |
| `/hitprice <amount>` | Hitman: set your fee, between `hitman.minPrice` and `hitman.maxPrice` |
| `/requesthit <hitman> <target>` | Offer a hitman a contract |
| `/abandonhit` | Hitman: give up the contract. The customer is refunded |
| `/cancelhit <hitman>` | Cancel a hitman's contract. Needs `hitman.manage` |

A hitman's fee is shown on their profile. Until they set one they charge `hitman.defaultPrice`, and the fee resets when they leave the job.

## Make a job a hitman

Give it the `hitman` flag:

```lua
DarkRP.Jobs:Register("assassin", {
	name = "Assassin",
	description = "Takes contracts. Works alone.",
	color = Color(120, 40, 40),
	models = {"models/player/phoenix.mdl"},
	weapons = {"weapon_pistol"},
	command = "assassin",
	max = 2,
	salary = 35,
	category = "criminals",
	playtime = "5h",
	flags = {criminal = true, hitman = true},
})
```

To stop the Mob Boss taking contracts:

```lua
DarkRP.Jobs:Get("mobboss").flags.hitman = nil
```

## Rules of your own

Refuse a contract before it is offered:

```lua
DarkRP.Events:On("CanRequestHit", "my-addon/protect-new-players", function(customer, hitman, target, price)
	if DarkRP.PlayerData:GetPlaytime(target) < 3600 then
		return false, "my_addon.target_too_new"
	end
end)
```

Pay a bonus for a kill on a wanted player:

```lua
DarkRP.Events:On("HitCompleted", "my-addon/bounty-bonus", function(hitman, target, customer, price)
	if DarkRP.Police:IsWanted(target) then
		DarkRP.Economy:AddMoney(hitman, price * 0.25, {reason = "bounty_bonus"})
	end
end)
```

| Event | Kind | Arguments |
| --- | --- | --- |
| `CanRequestHit` | query | `customer, hitman, target, price` |
| `HitRequested` | notification | `customer, hitman, target, price` |
| `HitAccepted` | notification | `hitman, target, customer, price` |
| `HitCompleted` | notification | `hitman, target, customer, price` |
| `HitFailed` | notification | `hitman, target, customer, reason` |

The reasons are `expired`, `hitman_died`, `hitman_arrested`, `hitman_left`, `hitman_changed_job`, `target_died`, `target_left`, `customer_left`, `abandoned` and `cancelled`.

## From code

```lua
local Hitman = DarkRP.Hitman

Hitman:IsHitman(ply)
Hitman:GetPrice(ply)                         -- the fee, in main units
Hitman:HasContract(ply)                      -- true on the server, and on the hitman's own client
Hitman:GetTarget(ply)
Hitman:TimeLeft(ply)

Hitman:Request(customer, hitman, target)     -- server: ok, phrase, ...
Hitman:GetContract(hitman)                   -- server: {hitman, target, customer, price, expiresAt}
Hitman:Complete(hitman:SteamID64())          -- server
Hitman:Fail(hitman:SteamID64(), "cancelled") -- server
```

## Settings

`hitman.defaultPrice`, `hitman.minPrice`, `hitman.maxPrice`, `hitman.duration`, `hitman.acceptTime`, `hitman.range`, `hitman.customerCooldown` and `hitman.targetCooldown`. See the [configuration reference](../reference/config.md).
