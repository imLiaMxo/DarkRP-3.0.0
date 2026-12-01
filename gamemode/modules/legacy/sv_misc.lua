local Legacy = DarkRP.Legacy

local Commands = DarkRP.Commands
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Events = DarkRP.Events
local Log = DarkRP.Log
local NOTIFY_TYPES = {[0] = "info", [1] = "error", [2] = "info", [3] = "info", [4] = "success"}
local PRIVILEGE_PREFIX = "legacy.privilege."

local function send(target, kind, duration, message)
	local notify = DarkRP.Services:Get("Notify")
	local options = {type = NOTIFY_TYPES[kind] or "info", text = tostring(message), duration = duration}

	if notify and target then
		notify:Send(target, options)
	elseif notify then
		notify:Broadcast(options)
	end
end

function DarkRP.notify(target, kind, duration, message)
	Legacy:Deprecated("DarkRP.notify", "DarkRP.Notify:Send")
	send(target, kind, duration, message)
end

function DarkRP.notifyAll(kind, duration, message)
	Legacy:Deprecated("DarkRP.notifyAll", "DarkRP.Notify:Broadcast")
	send(nil, kind, duration, message)
end

function DarkRP.printMessageAll(_, message)
	Legacy:Deprecated("DarkRP.printMessageAll", "DarkRP.Chat:SystemText")

	local chat = DarkRP.Services:Get("Chat")

	if chat then
		chat:SystemText(nil, tostring(message))
	end
end

function DarkRP.talkToPerson(receiver, _, text, _, extra)
	Legacy:Deprecated("DarkRP.talkToPerson", "DarkRP.Chat:SystemText")

	local chat = DarkRP.Services:Get("Chat")
	local message = extra and (tostring(text) .. ": " .. tostring(extra)) or tostring(text)

	if chat then
		chat:SystemText(receiver, message)
	end
end

function DarkRP.talkToRange(speaker, name, message)
	Legacy:Deprecated("DarkRP.talkToRange", "DarkRP.Chat:Send")

	local chat = DarkRP.Services:Get("Chat")

	if chat then
		chat:Send("local", speaker, tostring(name) .. " " .. tostring(message))
	end
end

function DarkRP.log(text)
	Log:Info("legacy", "%s", tostring(text))
	Events:Emit("Audit", "legacy", "log", {data = {text = tostring(text)}})
end

function DarkRP.payPlayer(sender, receiver, amount)
	Legacy:Deprecated("DarkRP.payPlayer", "DarkRP.Economy:Pay")

	return Economy:Pay(sender, receiver, amount)
end

function DarkRP.createMoneyBag(position, amount)
	Legacy:Deprecated("DarkRP.createMoneyBag", "DarkRP.Economy:SpawnMoney")

	return Economy:SpawnMoney(position, Currency:ToMinor(amount) or 0)
end

function DarkRP.storeMoney(ply, amount)
	Legacy:Deprecated("DarkRP.storeMoney", "DarkRP.Economy:SetMoney")
	Economy:SetMoney(ply, amount, {reason = "legacy", source = "legacy"})
end

function DarkRP.storeRPName(ply, name)
	Legacy:Deprecated("DarkRP.storeRPName", "DarkRP.PlayerData:SetName")
	DarkRP.PlayerData:ApplyName(ply, name)
end

function DarkRP.retrieveRPNames(name, callback)
	DarkRP.Database:First("darkrp_players", {where = {rp_name = name}}, function(row)
		callback(row ~= nil)
	end, function() callback(false) end)
end

function DarkRP.offlinePlayerData(steamId, callback)
	local steamId64 = DarkRP.Util.SteamId64(steamId)

	DarkRP.PlayerData:Lookup(steamId64, function(profile)
		callback(profile and {{rpname = profile.rp_name, wallet = 0, salary = 0}} or nil)
	end)
end

local function lockdown(method)
	return function(ply)
		local police = DarkRP.Services:Get("Police")

		Legacy:Deprecated("DarkRP.lockdown", "DarkRP.Police:StartLockdown")

		if police then
			police[method](police, ply)
		end
	end
end

DarkRP.lockdown = lockdown("StartLockdown")
DarkRP.unLockdown = lockdown("EndLockdown")

local function register(command, permission, callback)
	local declared = Legacy.chatCommands[string.lower(command)] or {}

	Commands:Register(string.lower(command), {
		description = declared.description or "",
		cooldown = declared.delay,
		permission = permission,
		playerOnly = true,
		owner = "legacy",
		args = {{name = "text", type = "text", optional = true}},
		run = function(ply, args)
			callback(ply, args.text or "")
		end,
	})
end

function DarkRP.defineChatCommand(command, callback)
	Legacy:Deprecated("DarkRP.defineChatCommand", "MODULE:Command")
	register(command, nil, callback)
end

function DarkRP.definePrivilegedChatCommand(command, privilege, callback)
	local node = PRIVILEGE_PREFIX .. Legacy:Slug(privilege)

	Legacy:Deprecated("DarkRP.definePrivilegedChatCommand", "MODULE:Command with a permission")
	DarkRP.Permissions:RegisterNode(node, {description = privilege, default = "superadmin"})
	register(command, node, callback)
end
