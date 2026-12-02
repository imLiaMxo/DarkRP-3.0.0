local MODULE = DarkRP.Modules:Get("voting")
local Votes = DarkRP.Votes

local L = DarkRP.L
local PANEL_WIDTH = 340
local MIN_LINES = 2
local MAX_LINES = 4
local QUESTION_GAP = 10
local BUTTON_WIDTH = 140
local TIMER_HEIGHT = 4
local TOP_FRACTION = 0.3
local EXPIRY_INTERVAL = 1
local ALIGN_TOP_LEFT = 7

local container

local function answerLabel(vote)
	return L(vote.answered and "voting.answered_yes" or "voting.answered_no")
end

local function addActions(UI, row, vote)
	local actions = UI:Panel(row, false)

	actions:Dock(BOTTOM)
	actions:SetTall(UI:Metric("buttonHeight"))

	if vote.answered ~= nil then
		UI:Label(actions, answerLabel(vote), "BodyBold", UI.colors.muted):Dock(FILL)

		return
	end

	local yes = UI:Button(actions, L("voting.yes"), function() Votes:Cast(vote.handle, true) end, "success")
	local no = UI:Button(actions, L("voting.no"), function() Votes:Cast(vote.handle, false) end, "danger")

	yes:Dock(LEFT)
	yes:SetWide(UI:Scale(BUTTON_WIDTH))
	no:Dock(RIGHT)
	no:SetWide(UI:Scale(BUTTON_WIDTH))
end

local function questionHeight(UI, vote)
	local lines = UI:Wrap(vote.text, "Body", UI:Scale(PANEL_WIDTH) - UI:Metric("padding") * 2)
	local _, lineHeight = UI:TextSize(vote.text, "Body")

	return math.Clamp(#lines, MIN_LINES, MAX_LINES) * lineHeight
end

local function rowHeight(UI, vote)
	return questionHeight(UI, vote) + UI:Scale(QUESTION_GAP) + UI:Metric("buttonHeight") + UI:Metric("padding") * 2
end

local function addVote(UI, parent, vote)
	local padding = UI:Metric("padding")
	local row = UI:Panel(parent, "background")

	row:Dock(TOP)
	row:SetTall(rowHeight(UI, vote))
	row:DockMargin(0, 0, 0, UI:Metric("gap"))
	row:DockPadding(padding, padding, padding, padding)

	local question = UI:Label(row, vote.text, "Body")

	question:Dock(TOP)
	question:SetTall(questionHeight(UI, vote))
	question:SetWrap(true)
	question:SetContentAlignment(ALIGN_TOP_LEFT)
	addActions(UI, row, vote)

	row.PaintOver = function(_, width, height)
		local remaining = (vote.endsAt - RealTime()) / vote.duration
		local barHeight = UI:Scale(TIMER_HEIGHT)

		UI:Bar(0, height - barHeight, width, barHeight, remaining, UI.colors.accent)
	end
end

local function rebuild()
	local UI = DarkRP.Services:Get("UI")
	if not UI then return end

	local votes = Votes:GetActive()

	if #votes == 0 then
		if IsValid(container) then
			container:Remove()
		end

		return
	end

	if not IsValid(container) then
		container = UI:Panel(nil, false)
		container:ParentToHUD()
	end

	local _, screenHeight = UI:ScreenSize()
	local height = 0

	container:Clear()

	for _, vote in ipairs(votes) do
		addVote(UI, container, vote)
		height = height + rowHeight(UI, vote) + UI:Metric("gap")
	end

	container:SetPos(UI:Metric("padding"), math.Round(screenHeight * TOP_FRACTION))
	container:SetSize(UI:Scale(PANEL_WIDTH), height)
end

local function bindKeys()
	local UI = DarkRP.Services:Get("UI")
	local preferences = DarkRP.Services:Get("Preferences")
	if not UI or not preferences then return end

	UI:OnKey("voting/yes", function() return preferences:Get(Votes.YES_PREFERENCE) end, function()
		Votes:AnswerNext(true)
	end)

	UI:OnKey("voting/no", function() return preferences:Get(Votes.NO_PREFERENCE) end, function()
		Votes:AnswerNext(false)
	end)
end

MODULE:On("VoteStarted", "show-vote", rebuild)
MODULE:On("VoteAnswered", "refresh-vote", rebuild)
MODULE:On("VoteFinished", "hide-vote", rebuild)
MODULE:On("InterfaceRescaled", "rescale-votes", rebuild)

MODULE:Timer("expire-votes", EXPIRY_INTERVAL, 0, function()
	if Votes:Expire() then
		rebuild()
	end
end)

MODULE:OnUnload(function()
	if IsValid(container) then
		container:Remove()
	end
end)

bindKeys()
