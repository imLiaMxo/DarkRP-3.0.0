local Chat = DarkRP.Chat
local Box = Chat.Box

if not Box then return end

local UI = DarkRP.UI
local Layout = Chat.Layout
local Config = DarkRP.Config
local L = DarkRP.L
local team = team
local TIME_FORMAT = "%H:%M  "
local TIMESTAMP_PREFERENCE = "chat.timestamps"
local CODE_GAP = 3
local BRACKET_PATTERN = "[%[%]]"
local NEWLINE_PATTERN = "[\r\n]+"
local WORD_CHARACTER = "[%w_]"
local MENTION = "@"
local EVERYONE_NEEDLE = "everyone"
local SEPARATOR = ": "
local DIRECTION = " \194\187 "
local ACTION_LEAD = "* "
local NO_INDEX = 0
local NO_FLAGS = 0
local LEGIBLE_LUMINANCE = 110
local LEGIBLE_LIFT = 0.55
local RED_WEIGHT, GREEN_WEIGHT, BLUE_WEIGHT = 0.299, 0.587, 0.114
local WHITE = 255
local OPAQUE = 255
local PLAIN_CONTEXT = {formatting = false, links = true}
local INERT_CONTEXT = {formatting = false, links = false}

local function addGap(items, width)
	items[#items + 1] = Layout:Gap(width)
end

local function addText(items, text, color, options)
	if text == "" then return end

	items[#items + 1] = Layout:Text(text, color, options)
end

local function addBadge(items, text, color)
	if not text or text == "" then return end

	items[#items + 1] = Layout:Badge(string.upper(text), color or UI.colors.muted)
end

local function badgeText(text)
	return string.Trim((string.gsub(text, BRACKET_PATTERN, "")))
end

local function playerClick(index, name)
	if index == NO_INDEX then return nil end

	local target = Entity(index)
	local present = IsValid(target) and target:IsPlayer()

	return {kind = "player", index = index, name = name, userId = present and target:UserID() or nil}
end

local function addName(items, name, color, index, font)
	addText(items, name, color, {font = font or "ChatBold", click = playerClick(index, name)})
end

local function longestFirst(left, right)
	return #left.needle > #right.needle
end

local function lift(channel)
	return channel + (WHITE - channel) * LEGIBLE_LIFT
end

function Box:Legible(color)
	local luminance = color.r * RED_WEIGHT + color.g * GREEN_WEIGHT + color.b * BLUE_WEIGHT
	if luminance >= LEGIBLE_LUMINANCE then return color end

	return Color(lift(color.r), lift(color.g), lift(color.b))
end

function Box:MentionCandidates(flags)
	local candidates = {}

	for _, ply in player.Iterator() do
		local needle = string.lower(ply:Nick())

		if needle ~= "" then
			candidates[#candidates + 1] = {needle = needle, ply = ply}
		end
	end

	if bit.band(flags or NO_FLAGS, Chat.FLAG_EVERYONE) ~= 0 then
		candidates[#candidates + 1] = {needle = EVERYONE_NEEDLE, everyone = true}
	end

	table.sort(candidates, longestFirst)

	return candidates
end

local function mentionAt(lowered, at, candidates)
	if string.find(string.sub(lowered, at - 1, at - 1), WORD_CHARACTER) then return nil end

	for _, candidate in ipairs(candidates) do
		local finish = at + #candidate.needle
		local matches = string.sub(lowered, at + 1, finish) == candidate.needle

		if matches and not string.find(string.sub(lowered, finish + 1, finish + 1), WORD_CHARACTER) then return candidate, finish end
	end
end

local function pushPlain(pieces, text, from, to)
	if to < from then return end

	pieces[#pieces + 1] = {text = string.sub(text, from, to)}
end

function Box:SplitMentions(text, candidates)
	local pieces, cursor = {}, 1
	local lowered = string.lower(text)
	local at = string.find(text, MENTION, 1, true)

	while at do
		local candidate, finish = mentionAt(lowered, at, candidates)

		if candidate then
			pushPlain(pieces, text, cursor, at - 1)
			pieces[#pieces + 1] = {text = string.sub(text, at, finish), mention = candidate}
			cursor = finish + 1
		end

		at = string.find(text, MENTION, candidate and cursor or at + 1, true)
	end

	pushPlain(pieces, text, cursor, #text)

	return pieces
end

local function addCode(items, run)
	addGap(items, CODE_GAP)
	addText(items, run.text, UI.colors.text, {font = "ChatCode", code = true})
	addGap(items, CODE_GAP)
end

local function addLink(items, run, context)
	addText(items, run.text, UI.colors.info, {
		font = Layout:FontFor(run.bold, run.italic or context.italic, false),
		underline = true,
		click = {kind = "link", url = run.link},
	})
end

local function addMention(items, entry, piece, italic)
	local candidate = piece.mention
	local target = candidate.ply
	local personal = candidate.everyone or target == LocalPlayer()

	if personal then
		entry.mentioned = true
	end

	addText(items, piece.text, candidate.everyone and UI.colors.warning or UI.colors.accentBright, {
		font = Layout:FontFor(true, italic, false),
		chip = true,
		click = target and playerClick(target:EntIndex(), target:Nick()) or nil,
	})
end

local function addStyled(items, entry, run, color, context)
	local italic = run.italic or context.italic
	local options = {font = Layout:FontFor(run.bold, italic, false), underline = run.underline, strike = run.strike}

	if not context.candidates then
		addText(items, run.text, color, options)

		return
	end

	for _, piece in ipairs(Box:SplitMentions(run.text, context.candidates)) do
		if piece.mention then
			addMention(items, entry, piece, italic)
		else
			addText(items, piece.text, color, options)
		end
	end
end

function Box:AddBody(items, entry, text, color, context)
	for _, run in ipairs(Chat:ParseMarkup(text, context)) do
		if run.code then
			addCode(items, run)
		elseif run.link then
			addLink(items, run, context)
		else
			addStyled(items, entry, run, color, context)
		end
	end
end

local function addSpeaker(items, entry)
	local speaker = entry.speakerIndex ~= NO_INDEX and Entity(entry.speakerIndex) or nil

	for _, tag in ipairs(Chat:TagsOf(speaker)) do
		addBadge(items, tag.text, tag.color)
	end

	addName(items, entry.name, Box:Legible(entry.nameColor), entry.speakerIndex)
end

local function describeTarget(index)
	local target = Entity(index)

	if index ~= NO_INDEX and IsValid(target) and target:IsPlayer() then return target:Nick(), Box:Legible(team.GetColor(target:Team())) end

	return L("chat.unknown"), UI.colors.text
end

local STYLES = {}

function STYLES.say(items, entry, channel, context)
	if channel.prefix then
		addBadge(items, badgeText(L(channel.prefix)), channel.color)
	end

	addSpeaker(items, entry)
	addText(items, SEPARATOR, UI.colors.muted)
	Box:AddBody(items, entry, entry.text, channel.textColor or UI.colors.text, context)
end

function STYLES.action(items, entry, channel, context)
	context.italic = true
	addName(items, ACTION_LEAD .. entry.name .. " ", channel.color, entry.speakerIndex, "ChatItalic")
	Box:AddBody(items, entry, entry.text, channel.color, context)
end

function STYLES.direct(items, entry, channel, context)
	local targetName, targetColor = describeTarget(entry.targetIndex)

	addBadge(items, L("chat.badge.pm"), channel.color)
	addName(items, entry.name, Box:Legible(entry.nameColor), entry.speakerIndex)
	addText(items, DIRECTION, UI.colors.faint)
	addName(items, targetName, targetColor, entry.targetIndex)
	addText(items, SEPARATOR, UI.colors.muted)
	Box:AddBody(items, entry, entry.text, UI.colors.text, context)
end

function STYLES.labelled(items, entry, channel, context)
	local phrase, name, color = channel.describe(entry.label)

	addBadge(items, badgeText(L(phrase, name)), color or channel.color)
	addSpeaker(items, entry)
	addText(items, SEPARATOR, UI.colors.muted)
	Box:AddBody(items, entry, entry.text, UI.colors.text, context)
end

local function isColorTable(part)
	return istable(part) and isnumber(part.r) and isnumber(part.g) and isnumber(part.b)
end

local function addRawPart(items, entry, part, color)
	if IsColor(part) then return part end
	if isColorTable(part) then return Color(part.r, part.g, part.b, part.a or OPAQUE) end

	if isentity(part) and IsValid(part) and part:IsPlayer() then
		addName(items, part:Nick(), Box:Legible(team.GetColor(part:Team())), part:EntIndex())

		return color
	end

	Box:AddBody(items, entry, (string.gsub(tostring(part), NEWLINE_PATTERN, " ")), color, PLAIN_CONTEXT)

	return color
end

local KINDS = {}

function KINDS.chat(items, entry)
	local channel = Chat.channels[entry.channel]
	local style = STYLES[channel.style] or STYLES.say

	style(items, entry, channel, {
		formatting = Config:Get("chat.formatting"),
		links = Config:Get("chat.links"),
		candidates = Config:Get("chat.mentions") and Box:MentionCandidates(entry.flags) or nil,
	})
end

function KINDS.system(items, entry)
	addBadge(items, L("chat.badge.system"), UI.colors.info)
	Box:AddBody(items, entry, entry.text, UI.colors.text, entry.untrusted and INERT_CONTEXT or PLAIN_CONTEXT)
end

function KINDS.raw(items, entry)
	local color = UI.colors.text

	for _, part in ipairs(entry.parts) do
		color = addRawPart(items, entry, part, color)
	end
end

function Box:Compose(entry)
	local items = {}

	KINDS[entry.kind](items, entry)
	entry.items = items
	entry.plain = Layout:Plain(items)
	entry.stamp = Layout:Text(os.date(TIME_FORMAT, entry.time), UI.colors.faint, {font = "ChatTime"})

	return items
end

function Box:ItemsOf(entry)
	if not self:Preference(TIMESTAMP_PREFERENCE, false) then return entry.items end
	if entry.stamped then return entry.stamped end

	local stamped = {entry.stamp}

	for index, item in ipairs(entry.items) do
		stamped[index + 1] = item
	end

	entry.stamped = stamped

	return stamped
end

function Box:PlainOf(entry)
	if not self:Preference(TIMESTAMP_PREFERENCE, false) then return entry.plain end

	return entry.stamp.text .. entry.plain
end
