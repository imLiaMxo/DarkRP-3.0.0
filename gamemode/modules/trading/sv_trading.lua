local MODULE = DarkRP.Modules:Get("trading")
local Trading = DarkRP.Trading

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Inventory = DarkRP.Inventory
local Items = DarkRP.Items
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local MONITOR_INTERVAL = 1
local DROP_HEIGHT = Vector(0, 0, 16)

Trading.sessions = Trading.sessions or {}
Trading.requests = Trading.requests or {}
Trading.cooldowns = Trading.cooldowns or Util.Cooldown(0)
Trading.completed = Trading.completed or 0

local function newOffer()
	return {items = {}, order = {}, money = 0, ready = false, confirmed = false}
end

local function isTrader(ply)
	return IsValid(ply) and ply:IsPlayer() and ply:Alive() and PlayerData:IsLoaded(ply)
end

function Trading:GetSession(ply)
	return self.sessions[ply]
end

function Trading:PartnerOf(session, ply)
	return session.a == ply and session.b or session.a
end

function Trading:InRange(a, b)
	local range = Config:Get("trading.range")

	return a:GetPos():DistToSqr(b:GetPos()) <= range * range
end

function Trading:CanTrade(a, b)
	if a == b then return false, "trading.self" end
	if not isTrader(a) or not isTrader(b) then return false, "trading.not_ready_target" end
	if self.sessions[a] or self.sessions[b] then return false, "trading.busy" end
	if not self:InRange(a, b) then return false, "trading.too_far" end

	local allowed, reason = Events:Query("CanPlayersTrade", a, b)
	if allowed == false then return false, reason or "inventory.blocked" end

	return true
end

function Trading:OfferLines(ply, offer)
	local inventory = Inventory:GetPlayerInventory(ply)
	local lines = {}

	for _, itemId in ipairs(offer.order) do
		local item = Inventory:GetItem(itemId)

		if item and item.inventory == inventory then
			lines[#lines + 1] = {
				slot = item.slot,
				amount = offer.items[itemId],
				item = item.def,
				durability = item.durability,
				serial = item.serial or "",
			}
		end
	end

	return lines
end

function Trading:StateOf(ply, offer)
	return {
		lines = self:OfferLines(ply, offer),
		money = offer.money,
		ready = offer.ready,
		confirmed = offer.confirmed,
	}
end

function Trading:Sync(session)
	local a, b = session.a, session.b
	local stateA, stateB = self:StateOf(a, session.offers[a]), self:StateOf(b, session.offers[b])

	Net:Send("trading/state", a, b:EntIndex(), stateA, stateB)
	Net:Send("trading/state", b, a:EntIndex(), stateB, stateA)
end

function Trading:ResetFlags(session)
	for _, offer in pairs(session.offers) do
		offer.ready = false
		offer.confirmed = false
	end
end

function Trading:Start(a, b)
	local session = {
		a = a,
		b = b,
		offers = {[a] = newOffer(), [b] = newOffer()},
		expiresAt = CurTime() + Config:Get("trading.sessionTimeout"),
	}

	self.sessions[a] = session
	self.sessions[b] = session
	Events:Emit("TradeStarted", a, b, session)
	self:Sync(session)

	return session
end

function Trading:ClearRequests(ply)
	self.requests[ply] = nil

	for _, pending in pairs(self.requests) do
		pending[ply] = nil
	end
end

function Trading:Request(a, b)
	local ok, problem = self:CanTrade(a, b)

	if not ok then
		Commands:Reply(a, "error", problem)

		return false, problem
	end

	local incoming = self.requests[a] and self.requests[a][b]

	if incoming and incoming > CurTime() then
		self:ClearRequests(a)
		self:ClearRequests(b)
		self:Start(a, b)

		return true
	end

	local cooldown = Config:Get("trading.requestCooldown")

	if cooldown > 0 and not self.cooldowns:Try(a, cooldown) then
		Commands:Reply(a, "error", "trading.cooldown")

		return false, "trading.cooldown"
	end

	self.requests[b] = self.requests[b] or {}
	self.requests[b][a] = CurTime() + Config:Get("trading.requestTimeout")
	Net:Send("trading/request", b, a:EntIndex())
	Commands:Reply(a, "info", "trading.request_sent", b:Nick())

	return true
end

function Trading:Respond(ply, requester, accept)
	local pending = self.requests[ply]
	local expiresAt = pending and pending[requester]

	if not expiresAt then return false end

	pending[requester] = nil

	if expiresAt <= CurTime() then
		Commands:Reply(ply, "error", "trading.request_expired")

		return false
	end

	if not accept then
		Commands:Reply(requester, "info", "trading.request_declined", ply:Nick())

		return true
	end

	local ok, problem = self:CanTrade(requester, ply)

	if not ok then
		Commands:Reply(ply, "error", problem)

		return false
	end

	self:ClearRequests(ply)
	self:ClearRequests(requester)
	self:Start(requester, ply)

	return true
end

function Trading:Finish(session, completed)
	self.sessions[session.a] = nil
	self.sessions[session.b] = nil
	session.closed = true

	for _, ply in ipairs({session.a, session.b}) do
		if IsValid(ply) then
			Net:Send("trading/end", ply, completed)
		end
	end
end

function Trading:Cancel(session, phrase, ...)
	if session.closed then return end

	self:Finish(session, false)

	for _, ply in ipairs({session.a, session.b}) do
		if IsValid(ply) then
			Commands:Reply(ply, "warning", phrase or "trading.cancelled", ...)
		end
	end

	Events:Emit("TradeCancelled", session.a, session.b, session)
end

function Trading:RemoveLine(offer, itemId)
	if not offer.items[itemId] then return false end

	offer.items[itemId] = nil

	for index, known in ipairs(offer.order) do
		if known == itemId then
			table.remove(offer.order, index)

			break
		end
	end

	return true
end

function Trading:SetItem(ply, slot, amount)
	local session = self.sessions[ply]
	if not session then return false, "trading.not_trading" end

	local offer = session.offers[ply]
	local inventory = Inventory:GetPlayerInventory(ply)
	local item = inventory and inventory.items[slot]

	if not item then return false, "inventory.empty_slot" end

	if amount == 0 then
		if not self:RemoveLine(offer, item.id) then return false end

		self:ResetFlags(session)
		self:Sync(session)

		return true
	end

	local definition = Items:Get(item.def)

	if not definition or not definition.tradeable then return false, "inventory.not_tradeable" end
	if amount > item.amount then return false, "inventory.invalid_amount" end
	if not offer.items[item.id] and #offer.order >= Config:Get("trading.maxItems") then return false, "trading.too_many" end

	if not offer.items[item.id] then
		offer.order[#offer.order + 1] = item.id
	end

	offer.items[item.id] = amount
	self:ResetFlags(session)
	self:Sync(session)

	return true
end

function Trading:SetMoney(ply, amount)
	local session = self.sessions[ply]
	if not session then return false, "trading.not_trading" end

	if amount ~= 0 and not Currency:IsValidAmount(amount) then return false, "economy.invalid_amount" end
	if amount > Economy:GetBalanceMinor(ply) then return false, "economy.insufficient_funds" end

	session.offers[ply].money = amount
	self:ResetFlags(session)
	self:Sync(session)

	return true
end

function Trading:SetReady(ply, ready)
	local session = self.sessions[ply]
	if not session then return false, "trading.not_trading" end

	session.offers[ply].ready = ready

	for _, offer in pairs(session.offers) do
		offer.confirmed = false
	end

	self:Sync(session)

	return true
end

function Trading:Confirm(ply)
	local session = self.sessions[ply]
	if not session then return false, "trading.not_trading" end

	local own, theirs = session.offers[ply], session.offers[self:PartnerOf(session, ply)]

	if not own.ready or not theirs.ready then return false, "trading.need_ready" end

	own.confirmed = true

	if not theirs.confirmed then
		self:Sync(session)

		return true
	end

	return self:Execute(session)
end

function Trading:Resolve(session, ply, receiver)
	local offer = session.offers[ply]
	local inventory = Inventory:GetPlayerInventory(ply)
	local receiving = Inventory:GetPlayerInventory(receiver)
	local lines = {}

	for _, itemId in ipairs(offer.order) do
		local amount = offer.items[itemId]
		local item = Inventory:GetItem(itemId)
		local definition = item and Items:Get(item.def)

		if not definition or item.inventory ~= inventory or amount < 1 or amount > item.amount then
			return nil, "trading.offer_changed"
		end

		if not definition.tradeable then return nil, "inventory.not_tradeable" end

		local allowed, problem = Inventory:CheckRestrictions(receiver, receiving, definition)
		if not allowed then return nil, problem end

		lines[#lines + 1] = {item = item, amount = amount, definition = definition}
	end

	return lines
end

local function fits(inventory, outgoing, incoming)
	local model = Inventory:Model(inventory)

	for _, line in ipairs(outgoing) do
		if not model:Remove(line.item, line.amount) then return false end
	end

	for _, line in ipairs(incoming) do
		if not model:Add(line.definition, line.amount, line.item.meta) then return false end
	end

	return true
end

local function detach(lines)
	local moving = {}

	for _, line in ipairs(lines) do
		if line.amount < line.item.amount then
			moving[#moving + 1] = Inventory:Split(line.item, line.amount)
		else
			Inventory:Detach(line.item)
			moving[#moving + 1] = line.item
		end
	end

	return moving
end

local function deliver(receiver, sender, moving)
	local anomalies = 0

	for _, item in ipairs(moving) do
		local remaining = Inventory:Insert(receiver, item)

		if remaining > 0 then
			anomalies = anomalies + 1
			remaining = Inventory:Insert(sender, item)
		end

		if remaining > 0 then
			Inventory:SpawnWorldItem(item, sender:GetPos() + DROP_HEIGHT, sender)
		end
	end

	return anomalies
end

local function summarize(lines)
	local summary = {}

	for i, line in ipairs(lines) do
		summary[i] = {item = line.item.def, amount = line.amount, id = Util.FormatId(line.item.id), serial = line.item.serial}
	end

	return summary
end

function Trading:MoveMoney(session)
	local a, b = session.a, session.b
	local entries = {}

	for _, pair in ipairs({{a, b}, {b, a}}) do
		local amount = session.offers[pair[1]].money

		if amount > 0 then
			entries[#entries + 1] = Economy:Entry(Economy:GetWallet(pair[1]), Economy:GetWallet(pair[2]), amount, {
				reason = "trade",
				source = "trading",
				actor = pair[1],
			})
		end
	end

	if #entries == 0 then return true end

	return Economy:PostMany(entries)
end

function Trading:Validate(session)
	local a, b = session.a, session.b

	if not isTrader(a) or not isTrader(b) then return nil, nil, "trading.not_ready_target" end
	if not self:InRange(a, b) then return nil, nil, "trading.too_far" end

	local fromA, problemA = self:Resolve(session, a, b)
	if not fromA then return nil, nil, problemA end

	local fromB, problemB = self:Resolve(session, b, a)
	if not fromB then return nil, nil, problemB end

	if not fits(Inventory:GetPlayerInventory(a), fromA, fromB) then return nil, nil, "trading.other_full", a:Nick() end
	if not fits(Inventory:GetPlayerInventory(b), fromB, fromA) then return nil, nil, "trading.other_full", b:Nick() end

	return fromA, fromB
end

function Trading:Fail(session, problem, detail)
	self:ResetFlags(session)
	self:Sync(session)

	for _, ply in ipairs({session.a, session.b}) do
		Commands:Reply(ply, "error", problem, detail)
	end

	return false, problem
end

function Trading:Execute(session)
	local a, b = session.a, session.b
	local fromA, fromB, problem, detail = self:Validate(session)

	if not fromA then return self:Fail(session, problem, detail) end

	local paid, moneyProblem = self:MoveMoney(session)

	if not paid then return self:Fail(session, moneyProblem) end

	local summary = {
		a = {items = summarize(fromA), money = session.offers[a].money},
		b = {items = summarize(fromB), money = session.offers[b].money},
	}

	session.executing = true

	local movingA, movingB = detach(fromA), detach(fromB)
	local anomalies = deliver(b, a, movingA) + deliver(a, b, movingB)

	self.completed = self.completed + 1
	self:Finish(session, true)
	Commands:Reply(a, "success", "trading.completed", b:Nick())
	Commands:Reply(b, "success", "trading.completed", a:Nick())
	Events:Emit("TradeCompleted", a, b, summary)

	Events:Emit("Audit", "trading", anomalies > 0 and "completed_with_anomalies" or "completed", {
		actor = a,
		target = b,
		data = summary,
	})

	return true
end

function Trading:OnItemTouched(inventory, item)
	local holder = Inventory:HolderOf(inventory)
	local session = holder and self.sessions[holder]

	if not session or session.executing then return end

	local offer = session.offers[holder]
	local offered = offer.items[item.id]

	if not offered then return end

	local intact = item.inventory == Inventory:GetPlayerInventory(holder) and item.amount >= offered

	if intact then return end

	self:RemoveLine(offer, item.id)
	self:ResetFlags(session)
	self:Sync(session)
end

function Trading:Monitor()
	local now = CurTime()
	local checked = {}

	for _, session in pairs(self.sessions) do
		if not checked[session] then
			checked[session] = true
			self:Inspect(session, now)
		end
	end

	for target, pending in pairs(self.requests) do
		for requester, expiresAt in pairs(pending) do
			if expiresAt <= now then
				pending[requester] = nil
			end
		end

		if next(pending) == nil then
			self.requests[target] = nil
		end
	end
end

function Trading:Inspect(session, now)
	local a, b = session.a, session.b

	if not isTrader(a) or not isTrader(b) then
		self:Cancel(session, "trading.cancelled")
	elseif not self:InRange(a, b) then
		self:Cancel(session, "trading.cancelled_distance")
	elseif session.expiresAt <= now then
		self:Cancel(session, "trading.cancelled_timeout")
	end
end

function Trading:Leave(ply, phrase, ...)
	local session = self.sessions[ply]

	self:ClearRequests(ply)

	if not session then return false end

	self:Cancel(session, phrase, ...)

	return true
end

MODULE:Timer("monitor", MONITOR_INTERVAL, 0, function()
	Trading:Monitor()
end)

MODULE:Hook("PlayerDeath", "cancel-on-death", function(victim)
	Trading:Leave(victim, "trading.cancelled_death")
end)

MODULE:On("PlayerDataUnloading", "cancel-on-leave", function(ply)
	Trading:Leave(ply, "trading.cancelled")
end)

MODULE:On("ItemRemoved", "watch-offered-items", function(inventory, item)
	Trading:OnItemTouched(inventory, item)
end)

MODULE:On("ItemChanged", "watch-offered-amounts", function(inventory, item)
	Trading:OnItemTouched(inventory, item)
end)
