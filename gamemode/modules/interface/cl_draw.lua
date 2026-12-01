local UI = DarkRP.UI

local draw = draw
local surface = surface
local math = math

function UI:Box(x, y, width, height, color, radius)
	draw.RoundedBox(radius or self:Metric("radius"), x, y, width, height, color)
end

function UI:Outline(x, y, width, height, color)
	surface.SetDrawColor(color)
	surface.DrawOutlinedRect(x, y, width, height, 1)
end

function UI:Text(text, font, x, y, color, alignX, alignY)
	return draw.SimpleText(text, self:Font(font), x, y, color or self.colors.text, alignX or TEXT_ALIGN_LEFT, alignY or TEXT_ALIGN_TOP)
end

function UI:ShadowText(text, font, x, y, color, alignX, alignY)
	local offset = self:Scale(1)

	self:Text(text, font, x + offset, y + offset, self.colors.shadow, alignX, alignY)

	return self:Text(text, font, x, y, color, alignX, alignY)
end

function UI:TextSize(text, font)
	surface.SetFont(self:Font(font))

	return surface.GetTextSize(text)
end

function UI:Bar(x, y, width, height, fraction, color, background)
	local filled = math.Round(width * math.Clamp(fraction, 0, 1))

	self:Box(x, y, width, height, background or self.colors.raised)

	if filled <= 0 then return end

	self:Box(x, y, filled, height, color)
end

function UI:Wrap(text, font, maxWidth)
	surface.SetFont(self:Font(font))

	local lines, current = {}, ""

	for word in string.gmatch(text, "%S+") do
		local candidate = current == "" and word or (current .. " " .. word)

		if surface.GetTextSize(candidate) > maxWidth and current ~= "" then
			lines[#lines + 1] = current
			current = word
		else
			current = candidate
		end
	end

	if current ~= "" then
		lines[#lines + 1] = current
	end

	return lines
end
