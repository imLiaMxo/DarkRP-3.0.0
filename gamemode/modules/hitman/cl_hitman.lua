local MODULE = DarkRP.Modules:Get("hitman")
local Hitman = DarkRP.Hitman

local Net = DarkRP.Net
local Currency = DarkRP.Currency
local L = DarkRP.L
local PROFILE_ORDER = 45

local function byName(left, right)
	return string.lower(left.label) < string.lower(right.label)
end

function Hitman:Targets(hitman)
	local choices = {}

	for _, ply in player.Iterator() do
		if ply ~= hitman and ply ~= LocalPlayer() then
			choices[#choices + 1] = {label = ply:Nick(), value = ply, icon = "crosshair"}
		end
	end

	table.sort(choices, byName)

	return choices
end

function Hitman:Confirm(hitman, target)
	local interface = DarkRP.Services:Get("UI")
	local quoted = self:GetPrice(hitman)

	interface:Confirm({
		title = L("hitman.confirm_title"),
		frameIcon = "crosshair",
		text = L("hitman.confirm_text", Currency:FormatMajor(quoted), hitman:Nick(), target:Nick()),
		confirmLabel = L("hitman.confirm_button"),
		danger = true,
		onConfirm = function()
			if not IsValid(hitman) or not IsValid(target) then return end

			Net:SendToServer("hitman/request", hitman, target, Currency:ToMinor(quoted))
		end,
	})
end

function Hitman:OpenRequest(hitman)
	local interface = DarkRP.Services:Get("UI")
	if not interface or not IsValid(hitman) then return end

	local choices = self:Targets(hitman)

	if #choices == 0 then
		chat.AddText(interface.colors.warning, L("hitman.no_targets"))

		return
	end

	interface:Choose({
		title = L("hitman.choose_target"),
		frameIcon = "crosshair",
		choices = choices,
		onChoose = function(target)
			if not IsValid(hitman) or not IsValid(target) then return end

			self:Confirm(hitman, target)
		end,
	})
end

MODULE:On("Loaded", "add-hit-fee-profile-field", function()
	local interactions = DarkRP.Services:Get("Interactions")
	if not interactions then return end

	interactions:RegisterProfileField("hitFee", {
		label = "hitman.profile_fee",
		order = PROFILE_ORDER,
		value = function(target)
			if not Hitman:IsHitman(target) then return nil end

			return Currency:FormatMajor(Hitman:GetPrice(target))
		end,
	})
end)
