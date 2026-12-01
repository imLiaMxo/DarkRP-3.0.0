local DISCOUNT = 0.8
local START_HOUR = 18
local END_HOUR = 20
local SHOP_PREFIX = "market:"
local MODIFIER_ID = "happy-hour/discount"

local function isHappyHour()
	local hour = tonumber(os.date("%H"))

	return hour >= START_HOUR and hour < END_HOUR
end

local function discount(price, key)
	if string.sub(key, 1, #SHOP_PREFIX) ~= SHOP_PREFIX or not isHappyHour() then return end

	return price * DISCOUNT
end

hook.Add("PostGamemodeLoaded", "darkrp-examples/happy-hour/add-price-modifier", function()
	local economy = DarkRP and DarkRP.Services:Get("Economy")
	if not economy then return end

	economy.Prices:AddModifier(MODIFIER_ID, discount)
end)
