local MODULE = DarkRP.Modules:Get("voice")
local Voice = DarkRP.Voice

local Net = DarkRP.Net
local Config = DarkRP.Config
local FULL_VOLUME_FRACTION = 0.3
local MINIMUM_SCALE = 0.05
local FULL_SCALE = 1
local SCALE_EPSILON = 0.02
local SMOOTH_SCALE = 3
local SMOOTH_SLOPE = 2
local VOLUME_INTERVAL = 0.1
local VOLUME_TIMER = "update-volumes"
local RADIO_DOWN_COMMAND = "+darkrp_radio"
local RADIO_UP_COMMAND = "-darkrp_radio"
local MODE_KEY_ACTION = "voice/cycle-mode"
local RADIO_KEY_ACTION = "voice/toggle-radio"

Voice.speaking = Voice.speaking or {}
Voice.scales = Voice.scales or setmetatable({}, {__mode = "k"})

local function preference(key, default)
	local preferences = DarkRP.Services:Get("Preferences")
	if not preferences then return default end

	local value = preferences:Get(key)
	if value == nil then return default end

	return value
end

function Voice.Falloff(distance, range)
	local full = range * FULL_VOLUME_FRACTION

	if distance <= full then return FULL_SCALE end
	if distance >= range then return MINIMUM_SCALE end

	local progress = (distance - full) / (range - full)
	local eased = progress * progress * (SMOOTH_SCALE - SMOOTH_SLOPE * progress)

	return FULL_SCALE - eased * (FULL_SCALE - MINIMUM_SCALE)
end

function Voice:ScaleFor(listener, talker)
	if Config:Get("voice.radio") and self:IsOnRadio(talker) and self:SharesRadio(listener, talker) then return FULL_SCALE end
	if not Config:Get("voice.proximity") then return FULL_SCALE end

	local distance = listener:EyePos():Distance(talker:GetPos())

	return Voice.Falloff(distance, self:GetRange(talker)) * preference("voice.volume", FULL_SCALE)
end

function Voice:ApplyScale(talker, scale)
	local previous = self.scales[talker] or FULL_SCALE
	if math.abs(previous - scale) < SCALE_EPSILON then return end

	self.scales[talker] = scale
	talker:SetVoiceVolumeScale(scale)
end

function Voice:UpdateVolumes()
	local listener = LocalPlayer()
	if not IsValid(listener) then return end

	for talker in pairs(self.speaking) do
		if IsValid(talker) then
			self:ApplyScale(talker, self:ScaleFor(listener, talker))
		else
			self.speaking[talker] = nil
		end
	end

	if next(self.speaking) == nil then
		MODULE:RemoveTimer(VOLUME_TIMER)
	end
end

function Voice:IsSpeaking(ply)
	return self.speaking[ply] == true
end

function Voice:RequestRadio(enabled)
	return Net:SendToServer("voice/radio", enabled)
end

MODULE:Hook("PlayerStartVoice", "track-speaker", function(talker)
	if not IsValid(talker) or talker == LocalPlayer() then return end

	local idle = next(Voice.speaking) == nil

	Voice.speaking[talker] = true
	Voice:ApplyScale(talker, Voice:ScaleFor(LocalPlayer(), talker))

	if idle then
		MODULE:Timer(VOLUME_TIMER, VOLUME_INTERVAL, 0, function() Voice:UpdateVolumes() end)
	end
end)

MODULE:Hook("PlayerEndVoice", "untrack-speaker", function(talker)
	if not Voice.speaking[talker] then return end

	Voice.speaking[talker] = nil

	if IsValid(talker) then
		Voice.scales[talker] = nil
		talker:SetVoiceVolumeScale(FULL_SCALE)
	end
end)

concommand.Add(RADIO_DOWN_COMMAND, function()
	Voice:RequestRadio(true)
end)

concommand.Add(RADIO_UP_COMMAND, function()
	Voice:RequestRadio(false)
end)

local interface = DarkRP.Services:Get("UI")

if interface then
	interface:OnKey(MODE_KEY_ACTION, function()
		return preference("voice.modeKey")
	end, function()
		RunConsoleCommand("darkrp", "voicemode")
	end)

	interface:OnKey(RADIO_KEY_ACTION, function()
		return preference("voice.radioKey")
	end, function()
		Voice:RequestRadio(not Voice:IsOnRadio(LocalPlayer()))
	end)
end

MODULE:OnUnload(function()
	concommand.Remove(RADIO_DOWN_COMMAND)
	concommand.Remove(RADIO_UP_COMMAND)

	for talker in pairs(Voice.speaking) do
		if IsValid(talker) then
			talker:SetVoiceVolumeScale(FULL_SCALE)
		end
	end

	Voice.speaking = {}

	local loadedInterface = DarkRP.Services:Get("UI")
	if not loadedInterface then return end

	loadedInterface:RemoveKey(MODE_KEY_ACTION)
	loadedInterface:RemoveKey(RADIO_KEY_ACTION)
end)
