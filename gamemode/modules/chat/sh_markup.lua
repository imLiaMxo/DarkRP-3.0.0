local Chat = DarkRP.Chat

local ESCAPE = "\\"
local CODE = "`"
local LINK_PATTERN = "^https?://[^%s<>\"]+"
local LINK_TAIL_PATTERN = "[%.,!%?;:%)%]'\"%*_~]+$"
local WORD_PATTERN = "%w"
local SPACE_PATTERN = "%s"
local SPECIAL_PATTERN = "[\\`%*_~h]"
local STYLES = {"bold", "italic", "underline", "strike"}
local ESCAPABLE = {["*"] = true, ["_"] = true, ["~"] = true, ["`"] = true, ["\\"] = true}
local DEFAULT_OPTIONS = {formatting = true, links = true}

local MARKERS = {
	{token = "**", style = "bold"},
	{token = "__", style = "underline"},
	{token = "~~", style = "strike"},
	{token = "*", style = "italic"},
}

local function isSpace(character)
	return character == "" or string.find(character, SPACE_PATTERN) ~= nil
end

local function flush(state)
	if #state.buffer == 0 then return end

	state.pieces[#state.pieces + 1] = {kind = "text", text = table.concat(state.buffer)}
	state.buffer = {}
end

local function push(state, piece)
	flush(state)
	state.pieces[#state.pieces + 1] = piece
end

local function readEscape(state)
	local text, position = state.text, state.position
	local following = string.sub(text, position + 1, position + 1)

	if string.sub(text, position, position) ~= ESCAPE or not ESCAPABLE[following] then return false end

	state.buffer[#state.buffer + 1] = following
	state.position = position + 2

	return true
end

local function readCode(state)
	local text, position = state.text, state.position
	if string.sub(text, position, position) ~= CODE then return false end

	local closing = string.find(text, CODE, position + 1, true)
	if not closing or closing == position + 1 then return false end

	push(state, {kind = "code", text = string.sub(text, position + 1, closing - 1)})
	state.position = closing + 1

	return true
end

local function readLink(state)
	local text, position = state.text, state.position
	if not state.links or string.find(string.sub(text, position - 1, position - 1), WORD_PATTERN) then return false end

	local url = string.match(text, LINK_PATTERN, position)
	if not url then return false end

	url = string.gsub(url, LINK_TAIL_PATTERN, "")
	push(state, {kind = "link", text = url})
	state.position = position + #url

	return true
end

local function markerAt(text, position)
	for _, marker in ipairs(MARKERS) do
		if string.sub(text, position, position + #marker.token - 1) == marker.token then return marker end
	end
end

local function readMarker(state)
	local text, position = state.text, state.position
	local marker = markerAt(text, position)
	if not marker then return false end

	local after = position + #marker.token

	push(state, {
		kind = "marker",
		token = marker.token,
		style = marker.style,
		canOpen = not isSpace(string.sub(text, after, after)),
		canClose = not isSpace(string.sub(text, position - 1, position - 1)),
	})

	state.position = after

	return true
end

local FORMATTED_READERS = {readEscape, readCode, readLink, readMarker}
local PLAIN_READERS = {readLink}

local function readNext(state)
	for _, reader in ipairs(state.readers) do
		if reader(state) then return end
	end

	local text, position = state.text, state.position
	local nextSpecial = string.find(text, SPECIAL_PATTERN, position + 1) or (#text + 1)

	state.buffer[#state.buffer + 1] = string.sub(text, position, nextSpecial - 1)
	state.position = nextSpecial
end

local function pairMarker(pieces, open, index)
	local piece = pieces[index]
	local opener = open[piece.token]

	if opener and piece.canClose and index > opener + 1 then
		pieces[opener].active = true
		piece.active = true
		open[piece.token] = nil
	elseif piece.canOpen then
		open[piece.token] = index
	end
end

local function pairMarkers(pieces)
	local open = {}

	for index, piece in ipairs(pieces) do
		if piece.kind == "marker" then
			pairMarker(pieces, open, index)
		end
	end
end

local function newRun(text, style)
	return {text = text, bold = style.bold, italic = style.italic, underline = style.underline, strike = style.strike}
end

local function mergeable(run, style)
	if not run or run.code or run.link then return false end

	for _, name in ipairs(STYLES) do
		if run[name] ~= style[name] then return false end
	end

	return true
end

local function addText(runs, text, style)
	local last = runs[#runs]

	if mergeable(last, style) then
		last.text = last.text .. text

		return
	end

	runs[#runs + 1] = newRun(text, style)
end

local EMITTERS = {}

function EMITTERS.text(runs, piece, style)
	addText(runs, piece.text, style)
end

function EMITTERS.code(runs, piece)
	runs[#runs + 1] = {text = piece.text, code = true}
end

function EMITTERS.link(runs, piece, style)
	local run = newRun(piece.text, style)

	run.link = piece.text
	runs[#runs + 1] = run
end

function EMITTERS.marker(runs, piece, style)
	if piece.active then
		style[piece.style] = not style[piece.style]

		return
	end

	addText(runs, piece.token, style)
end

function Chat:ParseMarkup(text, options)
	options = options or DEFAULT_OPTIONS

	local state = {
		text = text,
		position = 1,
		pieces = {},
		buffer = {},
		links = options.links ~= false,
		readers = options.formatting == false and PLAIN_READERS or FORMATTED_READERS,
	}

	while state.position <= #text do
		readNext(state)
	end

	flush(state)
	pairMarkers(state.pieces)

	local runs = {}
	local style = {bold = false, italic = false, underline = false, strike = false}

	for _, piece in ipairs(state.pieces) do
		EMITTERS[piece.kind](runs, piece, style)
	end

	return runs
end

function Chat:StripMarkup(text)
	local parts = {}

	for index, run in ipairs(self:ParseMarkup(text)) do
		parts[index] = run.text
	end

	return table.concat(parts)
end
