-- Theme.lua
-- Centralized visual tokens. Edit these to reskin the UI.

local Theme = {
	Name = "Lunar Dark",

	Font = Enum.Font.GothamMedium,
	FontRegular = Enum.Font.Gotham,
	FontMono = Enum.Font.Code,

	TextSize = 13,
	TextSizeSmall = 11,
	TextSizeHeader = 14,

	Corner = UDim.new(0, 6),
	CornerSmall = UDim.new(0, 4),

	Colors = {
		Background = Color3.fromRGB(18, 20, 22),      -- main window
		Panel = Color3.fromRGB(24, 27, 30),            -- sidebar / sections
		PanelAlt = Color3.fromRGB(30, 34, 38),         -- inputs / cards
		Hover = Color3.fromRGB(38, 43, 48),
		Stroke = Color3.fromRGB(45, 50, 55),
		StrokeLight = Color3.fromRGB(60, 67, 73),

		Text = Color3.fromRGB(232, 236, 239),
		TextMuted = Color3.fromRGB(140, 148, 156),
		TextDark = Color3.fromRGB(18, 20, 22),

		Accent = Color3.fromRGB(127, 227, 160),        -- mint
		AccentDim = Color3.fromRGB(46, 92, 66),
		AccentSoft = Color3.fromRGB(30, 52, 40),

		Danger = Color3.fromRGB(255, 107, 107),
		Success = Color3.fromRGB(127, 227, 160),
		White = Color3.fromRGB(255, 255, 255),
		Black = Color3.fromRGB(0, 0, 0),
	},

	Transparency = {
		Window = 0,
		Overlay = 0.35,
	},

	Animation = {
		Fast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		Medium = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		Slow = TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	},
}

function Theme:Extend(overrides)
	local new = {}
	for k, v in pairs(self) do
		new[k] = v
	end
	for k, v in pairs(overrides or {}) do
		if type(v) == "table" and type(new[k]) == "table" then
			local merged = {}
			for ik, iv in pairs(new[k]) do merged[ik] = iv end
			for ik, iv in pairs(v) do merged[ik] = iv end
			new[k] = merged
		else
			new[k] = v
		end
	end
	return new
end

return Theme
