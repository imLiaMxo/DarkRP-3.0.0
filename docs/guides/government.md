# Government, votes and licences

The tools a city runs on: agendas for the people in charge, a lottery, gun licences, and votes.

## Agendas

An agenda is a short note a leader writes for their people. It sits in the top left corner of the screen for everyone it is meant for and for nobody else.

Out of the box the Mayor and the Police Chief write the police agenda, and the Mob Boss writes the gang's.

| Command | Does |
| --- | --- |
| `/agenda <text>` | Replace the agenda. Put `//` where a new line should start. Leave the text out to clear it |
| `/addagenda <text>` | Add a line |

Add one of your own:

```lua
DarkRP.Agendas:Register("medics", {
	title = "Hospital board",
	managers = {"surgeon"},
	listeners = {"medic", "paramedic"},
})
```

`managers` write it and `listeners` read it; both are job ids. `DarkRP.Agendas:SetText(DarkRP.Agendas:Get("medics"), text, actor)` changes one from code, the query `CanSetAgenda` (`ply, agenda, text`) can refuse a change, and the filter `FilterAgendaText` lets you clean the text.

## Lottery

The mayor types `/lottery [ticket price]`. Everyone is asked whether they want a ticket; saying yes pays for it there and then. When the time is up one of the buyers takes the whole pot.

- The price must lie between `lottery.minCost` and `lottery.maxCost`, and defaults to the minimum.
- Tickets are sold for `lottery.duration` seconds, and the next lottery must wait `lottery.cooldown`.
- `lottery.treasuryCut` is the percent of the pot the city keeps.
- A player who leaves before the draw gets their ticket back and is out of it. A shutdown or map change returns every ticket the same way.
- If staff cancel the vote, every ticket is refunded. The same happens when the prize cannot be paid to anyone, for instance because every entrant's account is frozen.
- A winner whose wallet is full under `economy.maxWallet` is paid into their current account instead.
- Staff with `lottery.start` can run one without being the mayor.

The query `CanStartLottery` (`ply, cost`) can refuse one; `LotteryStarted`, `PlayerEnteredLottery`, `PlayerLeftLottery` (`ply, cost`), `LotteryFinished` (`winner, prize`) and `LotteryCancelled` report what happened. `DarkRP.Lottery:Withdraw(ply)` takes a player out and refunds them.

## Gun licences

A licence is a flag on the player. It is shown to officers who search them and to anything else that asks `DarkRP.Jobs:HasLicense(ply)`. Jobs with `license = true`, like the police, have one automatically.

Who hands them out depends on who is on duty: the mayor if there is one, otherwise the chief, otherwise any officer.

| Command | Does |
| --- | --- |
| `/requestlicense` | Ask the official you are looking at. They answer yes or no |
| `/givelicense [player]` | Official: give a licence to the player in front of you |
| `/revokelicense [player]` | Official: take it back |
| `/demotelicense <player> <reason>` | Anyone: start a vote to take a player's licence away |
| `/setlicense <player>`, `/unsetlicense <player>` | Staff with `jobs.manage`, from anywhere |

A licence that is voted away also takes the weapons out of the player's hands, unless `jobs.licenseVoteStrips` is off. Weapons that came from their inventory go back into it. A granted licence is lost on a job change unless `jobs.keepLicense` is on.

`CanRequestLicense` (`ply, official`), `CanSetLicense` (`official, target, granted`) and `CanVoteLicense` (`actor, target, reason`) are queries; `PlayerLicenseChanged` (`ply, granted, actor`) is the notification.

## Votes and polls

Votes appear on the left of the screen with a yes and a no button, and the keys set in the preferences (Page Up and Page Down by default) answer the oldest one.

Any player can ask the whole server something:

```
/vote Should the mayor lower taxes?
```

One poll runs at a time, for `voting.pollDuration` seconds, and the next must wait `voting.pollCooldown`. The player who asked must also wait `voting.pollPlayerCooldown` (ten minutes) before asking again, so one person cannot take every turn. Turn `voting.polls` off to leave polls to staff, or take the `voting.poll` permission away from the groups that should not have it.

A poll is something a player says to the whole server, so it is treated like chat: a muted player cannot start one, and anything listening to `FilterChatText` (it is passed the channel `"poll"`) cleans the question the way it cleans chat. `FilterPollText` (`text, ply`) and the query `CanStartPoll` (`ply, text`) are there for rules that apply to polls only.

Staff with `voting.manage` skip both waits and can end every running vote, job votes and lotteries included, with `/cancelvotes`.

`voting.maxActive` (4) limits how many server-wide votes run at once. Questions put to chosen players, such as a licence request to the mayor, do not use up those places; instead no player is asked more than that many things at the same time.

Start a vote from code:

```lua
DarkRP.Votes:Start({
	id = "curfew",
	question = "my_addon.curfew_question",
	args = {mayor:Nick()},
	voters = DarkRP.Jobs:WithFlag("government"),
	initiator = mayor,
	duration = 30,
	onResult = function(passed, yes, no, cancelled)
		if passed then MyAddon:StartCurfew() end
	end,
})
```

`question` is a phrase key and `args` fill it in. `voters` defaults to everyone, `exclude` leaves players out, `passRatio` and `minimumTurnout` override the settings, and a vote is cancelled when its `initiator` leaves unless `cancelWithInitiator` is `false`.

`DarkRP.createVote` and `DarkRP.createQuestion` from DarkRP 2 run on the same system, so old addons keep working. A question that cannot be asked, because its target has left or is already answering too many, calls back with `0` like one that went unanswered. `DarkRP.destroyLastVote` only ever ends a vote made with `DarkRP.createVote`.
