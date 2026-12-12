-- Theme.lua
-- Tokens visuais centralizados. Edite aqui para mudar o visual da UI.

local Theme = {}

-- Tipografia
Theme.Font       = Enum.Font.Gotham
Theme.FontBold   = Enum.Font.GothamBold
Theme.FontMedium = Enum.Font.GothamMedium
Theme.FontMono   = Enum.Font.Code

-- Animações
Theme.TweenTime = 0.14
Theme.TweenStyle = Enum.EasingStyle.Quad
Theme.TweenDir   = Enum.EasingDirection.Out

-- Cantos (pixels)
Theme.Corner = 8

-- Cores
Theme.Colors = {
	Background  = Color3.fromRGB(18, 18, 20),
	Topbar      = Color3.fromRGB(24, 24, 27),
	Sidebar     = Color3.fromRGB(24, 24, 27),
	Section     = Color3.fromRGB(30, 30, 34),
	Element     = Color3.fromRGB(36, 36, 42),
	Hover       = Color3.fromRGB(44, 44, 52),
	Active      = Color3.fromRGB(52, 52, 62),
	Stroke      = Color3.fromRGB(50, 50, 56),
	StrokeSoft  = Color3.fromRGB(40, 40, 46),

	Accent      = Color3.fromRGB(88, 101, 242),
	AccentDim   = Color3.fromRGB(66, 76, 170),
	AccentSoft  = Color3.fromRGB(44, 50, 100),

	Text        = Color3.fromRGB(235, 235, 238),
	TextDim     = Color3.fromRGB(140, 140, 148),
	TextDark    = Color3.fromRGB(18, 18, 20),

	Danger      = Color3.fromRGB(220, 90, 90),
	Success     = Color3.fromRGB(72, 182, 120),
	White       = Color3.fromRGB(255, 255, 255),
	Black       = Color3.fromRGB(0, 0, 0),
}

return Theme
