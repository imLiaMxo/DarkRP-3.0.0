local MODULE = DarkRP.Modules:Get("chat")
local Chat = DarkRP.Chat
local Box = Chat.Box

if not Box then return end

local UI = DarkRP.UI
local Net = DarkRP.Net
local CommandList = DarkRP.CommandList
local L = DarkRP.L
local BOX_WIDTH = 540
local BOX_HEIGHT = 320
local HEADER_HEIGHT = 34
local OPEN_SPEED = 18
local OPAQUE = 255
local COMMAND_REFRESH = 30
local BOX_PREFERENCE = "chat.customBox"
local GLOBAL_BIND = "messagemode"
local TEAM_BIND = "messagemode2"
local DEFAULT_CHAT = "CHudChat"
local MESSAGE_FORMAT = "/pm \"%s\" "
local MENTION_FORMAT = "@%s "
local EMPTY = {}

local fill = Color(0, 0, 0, 0)
local stroke = Color(0, 0, 0, 0)
local shadow = Color(0, 0, 0, 0)

local FRAME = {}

function FRAME:Init()
	local gap = UI:Metric("gap")

	self.open = false
	self.openness = 0
	self.tabs = vgui.Create("DarkRP.ChatTabs", self)
	self.tabs:Dock(TOP)
	self.tabs:SetTall(UI:Scale(HEADER_HEIGHT))
	self.input = vgui.Create("DarkRP.ChatInput", self)
	self.input:Dock(BOTTOM)
	self.input:DockMargin(gap, 0, gap, gap)
	self.suggest = vgui.Create("DarkRP.ChatSuggest", self)
	self.suggest:Dock(BOTTOM)
	self.suggest:DockMargin(gap, 0, gap, gap / 2)
	self.suggest.OnAccept = function(_, item) self.input:Accept(item) end
	self.input.suggest = self.suggest
	self.history = vgui.Create("DarkRP.ChatHistory", self)
	self.history:Dock(FILL)
	self.history:DockMargin(0, gap / 2, 0, gap / 2)
	self:ApplyOpenness()
end

function FRAME:ApplyOpenness()
	self.tabs:SetAlpha(self.openness * OPAQUE)
	self.input:SetAlpha(self.openness * OPAQUE)
end

function FRAME:Think()
	local target = self.open and 1 or 0

	if self.openness ~= target then
		self.openness = UI:Approach(self.openness, target, OPEN_SPEED)
		self:ApplyOpenness()
	end

	if not self.open then return end

	if input.IsKeyDown(KEY_ESCAPE) then
		Box:Close()
		gui.HideGameUI()

		return
	end

	local entry = self.input.entry
	local focus = vgui.GetKeyboardFocus()
	local stray = not IsValid(focus) or focus == self or focus:HasParent(self)

	if focus ~= entry and stray then
		entry:RequestFocus()
	end
end

function FRAME:Paint(width, height)
	local openness = self.openness
	if openness <= 0 then return end

	local colors = UI.colors
	local radius = UI:Metric("radiusLarge")

	UI:Shadow(0, 0, width, height, radius, nil, UI:Tint(shadow, colors.shadow, colors.shadow.a * openness))

	if openness >= 1 then
		UI:Blur(0, 0, width, height, radius)
	end

	UI:Card(0, 0, width, height, UI:Tint(fill, colors.background, colors.background.a * openness), UI:Tint(stroke, colors.border, colors.border.a * openness), radius)
end

vgui.Register("DarkRP.ChatBox", FRAME, "EditablePanel")

function Box:Place(panel)
	local margin = UI:Metric("padding")
	local width, height = UI:Scale(BOX_WIDTH), UI:Scale(BOX_HEIGHT)
	local bottom = ScrH() - margin
	local hud = DarkRP.Services:Get("HUD")

	if hud and hud.VitalsBounds then
		local _, top = hud:VitalsBounds()

		bottom = top - UI:Metric("gap")
	end

	panel:SetSize(width, height)
	panel:SetPos(margin, bottom - height)
end

function Box:Ensure()
	if IsValid(self.panel) then return self.panel end

	local panel = vgui.Create("DarkRP.ChatBox")

	self.panel = panel
	self:Place(panel)
	panel:SetMouseInputEnabled(false)
	panel:SetKeyboardInputEnabled(false)

	return panel
end

function Box:Destroy()
	if not IsValid(self.panel) then return end

	if self.panel.open then
		self:Close()
	end

	self.panel:Remove()
	self.panel = nil
end

function Box:IsOpen()
	return IsValid(self.panel) and self.panel.open
end

function Box:RequestCommands()
	local now = RealTime()
	if self.commandsRequestedAt and now - self.commandsRequestedAt < COMMAND_REFRESH then return end

	self.commandsRequestedAt = now
	CommandList:Request()
end

function Box:Open(teamMode)
	if not self:IsActive() then return false end

	local panel = self:Ensure()
	if panel.open then return true end

	self.commandChannels = nil
	panel.open = true
	panel.history.open = true
	panel:MakePopup()
	panel.input:Begin(teamMode == true)
	self:RequestCommands()
	hook.Run("StartChat", teamMode == true)

	return true
end

function Box:Close()
	local panel = self.panel
	if not IsValid(panel) or not panel.open then return end

	panel.open = false
	panel.history.open = false
	panel.history:SetScroll(0)
	panel.suggest:SetItems(EMPTY)
	panel.input:Finish()
	panel:SetMouseInputEnabled(false)
	panel:SetKeyboardInputEnabled(false)
	hook.Run("FinishChat")
	hook.Run("ChatTextChanged", "")
end

function Box:Submit(text, teamMode)
	local trimmed = string.Trim(text)

	if trimmed ~= "" then
		self:RememberSent(trimmed)
		Net:SendToServer("chat/say", Chat:Truncate(trimmed, Chat.MAX_TEXT_LENGTH), teamMode == true)
	end

	self:Close()
end

function Box:Insert(text)
	if not self:Open(false) then return end

	self.panel.input:Insert(text)
end

function Box:Prefill(text)
	if not self:Open(false) then return end

	self.panel.input:SetText(text)
end

function Box:PlayerOf(click)
	local target = Entity(click.index)

	if IsValid(target) and target:IsPlayer() and target:UserID() == click.userId then return target end
end

function Box:OpenLink(url)
	self:Close()

	UI:Confirm({
		title = L("chat.link_title"),
		frameIcon = "globe",
		text = L("chat.link_text", url),
		confirmLabel = L("chat.link_open"),
		onConfirm = function() gui.OpenURL(url) end,
	})
end

function Box:AddPlayerOptions(menu, click)
	local target = self:PlayerOf(click)
	local interactions = DarkRP.Services:Get("Interactions")

	menu:AddOption(L("chat.menu.mention"), function() self:Insert(string.format(MENTION_FORMAT, click.name)) end, "user_plus")

	if target and target ~= LocalPlayer() then
		menu:AddOption(L("chat.menu.message"), function() self:Prefill(string.format(MESSAGE_FORMAT, click.name)) end, "mail")
	end

	if target and interactions and interactions.OpenProfile then
		menu:AddOption(L("chat.menu.profile"), function() interactions:OpenProfile(target) end, "user")
	end

	menu:AddOption(L("chat.menu.copy_name"), function() SetClipboardText(click.name) end, "copy")

	if target and not target:IsBot() then
		local steamId = target:SteamID()

		menu:AddOption(L("chat.menu.copy_steamid"), function() SetClipboardText(steamId) end, "copy")
	end
end

function Box:AddLinkOptions(menu, click)
	menu:AddOption(L("chat.link_open"), function() self:OpenLink(click.url) end, "globe")
	menu:AddOption(L("chat.menu.copy_link"), function() SetClipboardText(click.url) end, "copy")
end

function Box:OpenMenu(click, entry)
	local menu = UI:ContextMenu()

	if click and click.kind == "player" then
		self:AddPlayerOptions(menu, click)
	elseif click then
		self:AddLinkOptions(menu, click)
	end

	if entry then
		menu:AddOption(L("chat.menu.copy"), function() SetClipboardText(self:PlainOf(entry)) end, "copy")
	end

	menu:Open()
end

function Box:HandleClick(click, entry, code)
	if code == MOUSE_RIGHT then
		self:OpenMenu(click, entry)

		return
	end

	if code ~= MOUSE_LEFT or not click then return end

	if click.kind == "link" then
		self:OpenLink(click.url)
	else
		self:Insert(string.format(MENTION_FORMAT, click.name))
	end
end

local function refreshHistory()
	if not IsValid(Box.panel) then return end

	Box.panel.history:Refresh()
end

local function rebuildTabs()
	if not IsValid(Box.panel) then return end

	Box.panel.tabs:Rebuild()
end

MODULE:On("ChatEntryAdded", "show-chat-entry", function(entry)
	Box:Ensure().history:OnEntry(entry)
end)

MODULE:On("ChatTabSelected", "refresh-chat-history", refreshHistory)
MODULE:On("ChatLayoutInvalidated", "refresh-chat-history", refreshHistory)
MODULE:On("ChatTabsChanged", "rebuild-chat-tabs", rebuildTabs)
MODULE:On("PermissionsChanged", "rebuild-chat-tabs", rebuildTabs)

MODULE:On("InterfaceRescaled", "rebuild-chat-box", function()
	Box:Destroy()
end)

MODULE:Hook("OnPauseMenuShow", "close-chat-first", function()
	if not Box:IsOpen() then return end

	Box:Close()

	return false
end)

MODULE:Hook("HUDShouldDraw", "hide-default-chat", function(name)
	if name == DEFAULT_CHAT and Box:IsActive() then return false end
end)

UI:OnBind(GLOBAL_BIND, "open-chat", function()
	return Box:Open(false)
end)

UI:OnBind(TEAM_BIND, "open-team-chat", function()
	return Box:Open(true)
end)

local preferences = DarkRP.Services:Get("Preferences")

if preferences then
	preferences:Watch(BOX_PREFERENCE, "chat/frame", function(enabled)
		if enabled == false then
			Box:Destroy()
		end
	end)
end

MODULE:OnUnload(function()
	Box:Destroy()
	UI:RemoveBind(GLOBAL_BIND, "open-chat")
	UI:RemoveBind(TEAM_BIND, "open-team-chat")

	if preferences then
		preferences:Unwatch(BOX_PREFERENCE, "chat/frame")
	end
end)
