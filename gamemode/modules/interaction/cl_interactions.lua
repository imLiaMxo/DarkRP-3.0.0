local Interactions = DarkRP.Interactions

local Net = DarkRP.Net
local UI = DarkRP.UI
local L = DarkRP.L
local IsValid = IsValid
local MAX_INPUT = Interactions.MAX_INPUT
local KEY_PREFERENCE = "interaction.key"
local QUICK_PREFERENCE = "interaction.quick"
local DEFAULT_KEY = KEY_G

function Interactions:Preference(key, default)
	local preferences = DarkRP.Services:Get("Preferences")
	if not preferences then return default end

	local value = preferences:Get(key)
	if value == nil then return default end

	return value
end

function Interactions:GetKey()
	return self:Preference(KEY_PREFERENCE, DEFAULT_KEY)
end

function Interactions:IsQuick()
	return self:Preference(QUICK_PREFERENCE, true)
end

function Interactions:LabelOf(definition)
	return L(definition.label)
end

function Interactions:Request(definition, target, input)
	return Net:SendToServer("interaction/run", definition.id, target:EntIndex(), input)
end

function Interactions:AskInput(definition, target)
	local prompt = definition.prompt

	UI:Prompt({
		title = L(prompt.title or definition.label),
		label = prompt.label and L(prompt.label) or "",
		default = prompt.default,
		numeric = prompt.type == "number",
		onSubmit = function(text)
			if not IsValid(target) then return end

			self:Request(definition, target, string.sub(text, 1, MAX_INPUT))
		end,
	})
end

function Interactions:Trigger(definition, target)
	if not IsValid(target) then return false end

	if definition.clientAction then
		definition.clientAction(target)

		return true
	end

	if definition.prompt then
		self:AskInput(definition, target)

		return true
	end

	return self:Request(definition, target)
end
