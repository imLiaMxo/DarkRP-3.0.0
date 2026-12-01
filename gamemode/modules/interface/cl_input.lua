local MODULE = DarkRP.Modules:Get("interface")
local UI = DarkRP.UI

UI.bindActions = UI.bindActions or {}
UI.keyActions = UI.keyActions or {}
UI.cursorEnabled = UI.cursorEnabled or false

function UI:OnBind(bind, id, callback)
	self.bindActions[bind] = self.bindActions[bind] or {}
	self.bindActions[bind][id] = callback
end

function UI:RemoveBind(bind, id)
	local actions = self.bindActions[bind]
	if not actions then return end

	actions[id] = nil
end

function UI:OnKey(id, resolve, callback)
	self.keyActions[id] = {resolve = resolve, callback = callback}
end

function UI:RemoveKey(id)
	self.keyActions[id] = nil
end

function UI:IsTyping()
	return vgui.GetKeyboardFocus() ~= nil or gui.IsGameUIVisible() or gui.IsConsoleVisible()
end

function UI:ToggleCursor()
	self.cursorEnabled = not self.cursorEnabled
	gui.EnableScreenClicker(self.cursorEnabled)
end

MODULE:Hook("PlayerBindPress", "run-bind-actions", function(_, bind, pressed)
	if not pressed then return end

	local actions = UI.bindActions[bind]
	if not actions then return end

	local handled = false

	for _, callback in pairs(actions) do
		if callback() ~= false then
			handled = true
		end
	end

	if handled then return true end
end)

MODULE:Hook("PlayerButtonDown", "run-key-actions", function(ply, button)
	if not IsFirstTimePredicted() or ply ~= LocalPlayer() or UI:IsTyping() then return end

	for _, action in pairs(UI.keyActions) do
		if action.resolve() == button then
			action.callback()
		end
	end
end)

UI:OnBind("gm_showspare1", "toggle-cursor", function()
	UI:ToggleCursor()
end)
