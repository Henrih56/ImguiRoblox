-- Lunar Loader (login gate)
-- Public loader. Keep payload private on your server.

local CONFIG = {
	Title = "LUNAR",
	Subtitle = "Acesso privado",
	ScriptURL = "https://SEU-SERVIDOR.COM/payload?key=", -- troque pelo seu endpoint
	ValidKeys = {
		["lunar-1234"] = true,
		["test"] = true,
	},
	RemoteVerify = nil, -- function(key) -> true/false
	OnSuccess = nil,     -- function(key) chamada após validar; padrão carrega CONFIG.ScriptURL .. key
}

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local function tween(obj, props, t, style, dir)
	local info = TweenInfo.new(t or 0.25, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
	local tw = TweenService:Create(obj, info, props)
	tw:Play()
	return tw
end

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = parent
	return c
end

local function stroke(parent, color, transparency, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Transparency = transparency or 0
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function padding(parent, top, bottom, left, right)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top or 0)
	p.PaddingBottom = UDim.new(0, bottom or 0)
	p.PaddingLeft = UDim.new(0, left or 0)
	p.PaddingRight = UDim.new(0, right or 0)
	p.Parent = parent
	return p
end

local function setClipboard(text)
	if setclipboard then
		setclipboard(text)
		return true
	end
	if toclipboard then
		toclipboard(text)
		return true
	end
	return false
end

local function protectGui(gui)
	local cg = game:GetService("CoreGui")
	local ok = pcall(function()
		gui.Parent = cg
	end)
	if ok and gui.Parent == cg then return end

	local lp = game:GetService("Players").LocalPlayer
	local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
	if pg then
		gui.Parent = pg
	end
end

local function validateKey(key)
	key = tostring(key or "")
	key = string.gsub(key, "^%s+", "")
	key = string.gsub(key, "%s+$", "")
	if key == "" then
		return false, "Digite sua key."
	end

	if type(CONFIG.RemoteVerify) == "function" then
		local ok, res, msg = pcall(CONFIG.RemoteVerify, key)
		if not ok then
			return false, "Falha na verificação remota."
		end
		if res == true then
			return true, msg or "Key válida."
		end
		return false, msg or "Key inválida."
	end

	if CONFIG.ValidKeys and CONFIG.ValidKeys[key] then
		return true, "Key válida."
	end
	return false, "Key inválida."
end

local function build()
	local C = {
		Bg = Color3.fromRGB(8, 9, 12),
		Panel = Color3.fromRGB(12, 13, 18),
		Panel2 = Color3.fromRGB(16, 18, 24),
		Card = Color3.fromRGB(18, 20, 27),
		Card2 = Color3.fromRGB(24, 26, 34),
		Stroke = Color3.fromRGB(52, 56, 68),
		StrokeSoft = Color3.fromRGB(38, 41, 50),
		Text = Color3.fromRGB(244, 245, 248),
		Muted = Color3.fromRGB(150, 154, 166),
		Dim = Color3.fromRGB(100, 104, 116),
		Accent = Color3.fromRGB(110, 140, 255),
		Accent2 = Color3.fromRGB(160, 120, 255),
		Good = Color3.fromRGB(88, 201, 133),
		Bad = Color3.fromRGB(230, 92, 92),
		White = Color3.fromRGB(255, 255, 255),
	}

	local existing = game:GetService("CoreGui"):FindFirstChild("LunarLoader")
	if existing then existing:Destroy() end
	local lp = game:GetService("Players").LocalPlayer
	local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
	if pg then
		local old = pg:FindFirstChild("LunarLoader")
		if old then old:Destroy() end
	end

	local Gui = Instance.new("ScreenGui")
	Gui.Name = "LunarLoader"
	Gui.IgnoreGuiInset = true
	Gui.ResetOnSpawn = false
	Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	protectGui(Gui)

	-- backdrop
	local Backdrop = Instance.new("Frame")
	Backdrop.Name = "Backdrop"
	Backdrop.Size = UDim2.fromScale(1, 1)
	Backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	Backdrop.BackgroundTransparency = 0.35
	Backdrop.BorderSizePixel = 0
	Backdrop.Parent = Gui

	local Vignette = Instance.new("ImageLabel")
	Vignette.Name = "Vignette"
	Vignette.Size = UDim2.fromScale(1, 1)
	Vignette.BackgroundTransparency = 1
	Vignette.Image = "rbxassetid://5028857084"
	Vignette.ImageColor3 = Color3.fromRGB(0, 0, 0)
	Vignette.ImageTransparency = 0.25
	Vignette.ScaleType = Enum.ScaleType.Slice
	Vignette.SliceCenter = Rect.new(24, 24, 276, 276)
	Vignette.Parent = Backdrop

	-- ambient glow blobs (subtle)
	local GlowA = Instance.new("ImageLabel")
	GlowA.Name = "GlowA"
	GlowA.AnchorPoint = Vector2.new(0.5, 0.5)
	GlowA.Position = UDim2.fromScale(0.5, 0.5)
	GlowA.Size = UDim2.fromOffset(720, 420)
	GlowA.BackgroundTransparency = 1
	GlowA.Image = "rbxassetid://5028857084"
	GlowA.ImageColor3 = C.Accent
	GlowA.ImageTransparency = 0.92
	GlowA.ScaleType = Enum.ScaleType.Slice
	GlowA.SliceCenter = Rect.new(24, 24, 276, 276)
	GlowA.Parent = Backdrop

	local GlowB = Instance.new("ImageLabel")
	GlowB.Name = "GlowB"
	GlowB.AnchorPoint = Vector2.new(0.5, 0.5)
	GlowB.Position = UDim2.fromScale(0.52, 0.46)
	GlowB.Size = UDim2.fromOffset(420, 260)
	GlowB.BackgroundTransparency = 1
	GlowB.Image = "rbxassetid://5028857084"
	GlowB.ImageColor3 = C.Accent2
	GlowB.ImageTransparency = 0.95
	GlowB.ScaleType = Enum.ScaleType.Slice
	GlowB.SliceCenter = Rect.new(24, 24, 276, 276)
	GlowB.Parent = Backdrop

	-- shadow
	local Shadow = Instance.new("ImageLabel")
	Shadow.Name = "Shadow"
	Shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	Shadow.Position = UDim2.fromScale(0.5, 0.5)
	Shadow.Size = UDim2.fromOffset(620, 420)
	Shadow.BackgroundTransparency = 1
	Shadow.Image = "rbxassetid://6015897843"
	Shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	Shadow.ImageTransparency = 0.35
	Shadow.ScaleType = Enum.ScaleType.Slice
	Shadow.SliceCenter = Rect.new(49, 49, 450, 450)
	Shadow.ZIndex = 2
	Shadow.Parent = Gui

	-- main card
	local Card = Instance.new("Frame")
	Card.Name = "Card"
	Card.AnchorPoint = Vector2.new(0.5, 0.5)
	Card.Position = UDim2.fromScale(0.5, 0.52)
	Card.Size = UDim2.fromOffset(560, 340)
	Card.BackgroundColor3 = C.Card
	Card.BorderSizePixel = 0
	Card.ClipsDescendants = true
	Card.ZIndex = 5
	Card.Parent = Gui
	corner(Card, 16)
	local CardStroke = stroke(Card, C.StrokeSoft, 0.35, 1)

	local CardGradient = Instance.new("UIGradient")
	CardGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 32, 42)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 15, 20)),
	})
	CardGradient.Rotation = 135
	CardGradient.Parent = Card

	-- top accent line
	local AccentLine = Instance.new("Frame")
	AccentLine.Name = "AccentLine"
	AccentLine.Size = UDim2.new(1, 0, 0, 2)
	AccentLine.BackgroundColor3 = C.Accent
	AccentLine.BorderSizePixel = 0
	AccentLine.ZIndex = 8
	AccentLine.Parent = Card
	local AccentGrad = Instance.new("UIGradient")
	AccentGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.Accent2),
		ColorSequenceKeypoint.new(0.5, C.Accent),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 200, 255)),
	})
	AccentGrad.Parent = AccentLine

	-- left brand panel
	local Left = Instance.new("Frame")
	Left.Name = "Left"
	Left.Size = UDim2.new(0, 190, 1, 0)
	Left.BackgroundColor3 = C.Panel
	Left.BorderSizePixel = 0
	Left.ZIndex = 6
	Left.Parent = Card
	local LeftGrad = Instance.new("UIGradient")
	LeftGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 30, 44)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 15, 22)),
	})
	LeftGrad.Rotation = 90
	LeftGrad.Parent = Left

	-- decorative rings in left panel
	local Ring1 = Instance.new("ImageLabel")
	Ring1.Name = "Ring1"
	Ring1.AnchorPoint = Vector2.new(0.5, 0.5)
	Ring1.Position = UDim2.new(0.5, 0, 0.42, 0)
	Ring1.Size = UDim2.fromOffset(180, 180)
	Ring1.BackgroundTransparency = 1
	Ring1.Image = "rbxassetid://5028857084"
	Ring1.ImageColor3 = C.Accent
	Ring1.ImageTransparency = 0.9
	Ring1.ScaleType = Enum.ScaleType.Slice
	Ring1.SliceCenter = Rect.new(24, 24, 276, 276)
	Ring1.ZIndex = 7
	Ring1.Parent = Left

	local Ring2 = Instance.new("ImageLabel")
	Ring2.Name = "Ring2"
	Ring2.AnchorPoint = Vector2.new(0.5, 0.5)
	Ring2.Position = UDim2.new(0.5, 0, 0.42, 0)
	Ring2.Size = UDim2.fromOffset(120, 120)
	Ring2.BackgroundTransparency = 1
	Ring2.Image = "rbxassetid://5028857084"
	Ring2.ImageColor3 = C.Accent2
	Ring2.ImageTransparency = 0.88
	Ring2.ScaleType = Enum.ScaleType.Slice
	Ring2.SliceCenter = Rect.new(24, 24, 276, 276)
	Ring2.ZIndex = 7
	Ring2.Parent = Left

	local Orb = Instance.new("Frame")
	Orb.Name = "Orb"
	Orb.AnchorPoint = Vector2.new(0.5, 0.5)
	Orb.Position = UDim2.new(0.5, 0, 0.42, 0)
	Orb.Size = UDim2.fromOffset(64, 64)
	Orb.BackgroundColor3 = C.Accent
	Orb.BorderSizePixel = 0
	Orb.ZIndex = 8
	Orb.Parent = Left
	corner(Orb, 32)
	local OrbGrad = Instance.new("UIGradient")
	OrbGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(170, 150, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 120, 255)),
	})
	OrbGrad.Rotation = 45
	OrbGrad.Parent = Orb
	local OrbStroke = stroke(Orb, C.White, 0.82, 1)

	local OrbLetter = Instance.new("TextLabel")
	OrbLetter.BackgroundTransparency = 1
	OrbLetter.Size = UDim2.fromScale(1, 1)
	OrbLetter.Font = Enum.Font.GothamBold
	OrbLetter.Text = "L"
	OrbLetter.TextColor3 = C.White
	OrbLetter.TextSize = 28
	OrbLetter.ZIndex = 9
	OrbLetter.Parent = Orb

	local Brand = Instance.new("TextLabel")
	Brand.BackgroundTransparency = 1
	Brand.Position = UDim2.new(0, 0, 0.64, 0)
	Brand.Size = UDim2.new(1, 0, 0, 22)
	Brand.Font = Enum.Font.GothamBold
	Brand.Text = CONFIG.Title
	Brand.TextColor3 = C.Text
	Brand.TextSize = 22
	Brand.ZIndex = 8
	Brand.Parent = Left

	local BrandSub = Instance.new("TextLabel")
	BrandSub.BackgroundTransparency = 1
	BrandSub.Position = UDim2.new(0, 0, 0.64, 26)
	BrandSub.Size = UDim2.new(1, 0, 0, 16)
	BrandSub.Font = Enum.Font.Gotham
	BrandSub.Text = "private loader"
	BrandSub.TextColor3 = C.Dim
	BrandSub.TextSize = 11
	BrandSub.ZIndex = 8
	BrandSub.Parent = Left

	-- left footer markers
	local Version = Instance.new("TextButton")
	Version.Name = "Version"
	Version.AutoButtonColor = false
	Version.BackgroundTransparency = 1
	Version.Position = UDim2.new(0, 20, 1, -34)
	Version.Size = UDim2.new(1, -40, 0, 14)
	Version.Font = Enum.Font.Gotham
	Version.Text = "v1.0  |  secure access"
	Version.TextColor3 = Color3.fromRGB(80, 84, 96)
	Version.TextSize = 10
	Version.TextXAlignment = Enum.TextXAlignment.Left
	Version.ZIndex = 8
	Version.Parent = Left

	local LeftLine = Instance.new("Frame")
	LeftLine.AnchorPoint = Vector2.new(0, 0.5)
	LeftLine.Position = UDim2.new(0, 20, 0.82, 0)
	LeftLine.Size = UDim2.new(0, 40, 0, 2)
	LeftLine.BackgroundColor3 = C.Accent
	LeftLine.BorderSizePixel = 0
	LeftLine.ZIndex = 8
	LeftLine.Parent = Left
	corner(LeftLine, 2)

	-- divider
	local Divider = Instance.new("Frame")
	Divider.Position = UDim2.new(0, 190, 0, 16)
	Divider.Size = UDim2.new(0, 1, 1, -32)
	Divider.BackgroundColor3 = C.StrokeSoft
	Divider.BackgroundTransparency = 0.4
	Divider.BorderSizePixel = 0
	Divider.ZIndex = 7
	Divider.Parent = Card

	-- right panel
	local Right = Instance.new("Frame")
	Right.Name = "Right"
	Right.Position = UDim2.new(0, 190, 0, 0)
	Right.Size = UDim2.new(1, -190, 1, 0)
	Right.BackgroundTransparency = 1
	Right.BorderSizePixel = 0
	Right.ZIndex = 6
	Right.Parent = Card

	local RightPad = Instance.new("Frame")
	RightPad.BackgroundTransparency = 1
	RightPad.Position = UDim2.fromOffset(34, 34)
	RightPad.Size = UDim2.new(1, -68, 1, -68)
	RightPad.ZIndex = 7
	RightPad.Parent = Right

	local Eyebrow = Instance.new("TextLabel")
	Eyebrow.BackgroundTransparency = 1
	Eyebrow.Size = UDim2.new(1, 0, 0, 14)
	Eyebrow.Font = Enum.Font.GothamBold
	Eyebrow.Text = "BEM-VINDO"
	Eyebrow.TextColor3 = C.Accent
	Eyebrow.TextSize = 11
	Eyebrow.TextXAlignment = Enum.TextXAlignment.Left
	Eyebrow.ZIndex = 8
	Eyebrow.Parent = RightPad

	local Heading = Instance.new("TextLabel")
	Heading.BackgroundTransparency = 1
	Heading.Position = UDim2.new(0, 0, 0, 20)
	Heading.Size = UDim2.new(1, 0, 0, 30)
	Heading.Font = Enum.Font.GothamBold
	Heading.Text = "Entre com sua key"
	Heading.TextColor3 = C.Text
	Heading.TextSize = 24
	Heading.TextXAlignment = Enum.TextXAlignment.Left
	Heading.ZIndex = 8
	Heading.Parent = RightPad

	local Sub = Instance.new("TextLabel")
	Sub.BackgroundTransparency = 1
	Sub.Position = UDim2.new(0, 0, 0, 54)
	Sub.Size = UDim2.new(1, 0, 0, 18)
	Sub.Font = Enum.Font.Gotham
	Sub.Text = "Cole sua chave para desbloquear o script."
	Sub.TextColor3 = C.Muted
	Sub.TextSize = 13
	Sub.TextXAlignment = Enum.TextXAlignment.Left
	Sub.ZIndex = 8
	Sub.Parent = RightPad

	-- key label
	local KeyLabel = Instance.new("TextLabel")
	KeyLabel.BackgroundTransparency = 1
	KeyLabel.Position = UDim2.new(0, 0, 0, 98)
	KeyLabel.Size = UDim2.new(1, 0, 0, 14)
	KeyLabel.Font = Enum.Font.GothamBold
	KeyLabel.Text = "KEY"
	KeyLabel.TextColor3 = C.Dim
	KeyLabel.TextSize = 10
	KeyLabel.TextXAlignment = Enum.TextXAlignment.Left
	KeyLabel.ZIndex = 8
	KeyLabel.Parent = RightPad

	-- input
	local BoxWrap = Instance.new("Frame")
	BoxWrap.Name = "BoxWrap"
	BoxWrap.Position = UDim2.new(0, 0, 0, 118)
	BoxWrap.Size = UDim2.new(1, 0, 0, 48)
	BoxWrap.BackgroundColor3 = C.Panel2
	BoxWrap.BorderSizePixel = 0
	BoxWrap.ZIndex = 8
	BoxWrap.Parent = RightPad
	corner(BoxWrap, 10)
	local BoxStroke = stroke(BoxWrap, C.Stroke, 0.35, 1)

	local BoxIcon = Instance.new("TextLabel")
	BoxIcon.BackgroundTransparency = 1
	BoxIcon.Position = UDim2.fromOffset(14, 0)
	BoxIcon.Size = UDim2.new(0, 20, 1, 0)
	BoxIcon.Font = Enum.Font.GothamBold
	BoxIcon.Text = ">"
	BoxIcon.TextColor3 = C.Dim
	BoxIcon.TextSize = 14
	BoxIcon.ZIndex = 9
	BoxIcon.Parent = BoxWrap

	local KeyBox = Instance.new("TextBox")
	KeyBox.Name = "KeyBox"
	KeyBox.BackgroundTransparency = 1
	KeyBox.Position = UDim2.fromOffset(38, 0)
	KeyBox.Size = UDim2.new(1, -52, 1, 0)
	KeyBox.ClearTextOnFocus = false
	KeyBox.Font = Enum.Font.Gotham
	KeyBox.PlaceholderText = "cole sua key aqui"
	KeyBox.PlaceholderColor3 = Color3.fromRGB(95, 100, 112)
	KeyBox.Text = ""
	KeyBox.TextColor3 = C.Text
	KeyBox.TextSize = 14
	KeyBox.TextXAlignment = Enum.TextXAlignment.Left
	KeyBox.ZIndex = 9
	KeyBox.Parent = BoxWrap

	-- status
	local StatusDot = Instance.new("Frame")
	StatusDot.Name = "StatusDot"
	StatusDot.Position = UDim2.new(0, 0, 0, 178)
	StatusDot.Size = UDim2.fromOffset(6, 6)
	StatusDot.BackgroundColor3 = C.Dim
	StatusDot.BorderSizePixel = 0
	StatusDot.ZIndex = 9
	StatusDot.Parent = RightPad
	corner(StatusDot, 3)

	local Status = Instance.new("TextLabel")
	Status.Name = "Status"
	Status.BackgroundTransparency = 1
	Status.Position = UDim2.new(0, 14, 0, 173)
	Status.Size = UDim2.new(1, -14, 0, 16)
	Status.Font = Enum.Font.Gotham
	Status.Text = "Aguardando key..."
	Status.TextColor3 = C.Dim
	Status.TextSize = 12
	Status.TextXAlignment = Enum.TextXAlignment.Left
	Status.ZIndex = 9
	Status.Parent = RightPad

	-- enter button
	local EnterBtn = Instance.new("TextButton")
	EnterBtn.Name = "EnterBtn"
	EnterBtn.Position = UDim2.new(0, 0, 0, 204)
	EnterBtn.Size = UDim2.new(1, 0, 0, 46)
	EnterBtn.AutoButtonColor = false
	EnterBtn.BackgroundColor3 = C.Accent
	EnterBtn.BorderSizePixel = 0
	EnterBtn.Font = Enum.Font.GothamBold
	EnterBtn.Text = "Entrar"
	EnterBtn.TextColor3 = C.White
	EnterBtn.TextSize = 14
	EnterBtn.ZIndex = 9
	EnterBtn.Parent = RightPad
	corner(EnterBtn, 10)
	local EnterGrad = Instance.new("UIGradient")
	EnterGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(135, 150, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(95, 115, 235)),
	})
	EnterGrad.Rotation = 20
	EnterGrad.Parent = EnterBtn
	local EnterStroke = stroke(EnterBtn, Color3.fromRGB(170, 185, 255), 0.75, 1)

	local Hint = Instance.new("TextLabel")
	Hint.BackgroundTransparency = 1
	Hint.Position = UDim2.new(0, 0, 1, -16)
	Hint.Size = UDim2.new(1, 0, 0, 14)
	Hint.Font = Enum.Font.Gotham
	Hint.Text = "pressione Enter para confirmar"
	Hint.TextColor3 = Color3.fromRGB(82, 86, 98)
	Hint.TextSize = 11
	Hint.TextXAlignment = Enum.TextXAlignment.Left
	Hint.ZIndex = 8
	Hint.Parent = RightPad

	-- botão de fechar (canto superior direito, para testes)
	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Name = "CloseBtn"
	CloseBtn.AnchorPoint = Vector2.new(1, 0)
	CloseBtn.Position = UDim2.new(1, -14, 0, 14)
	CloseBtn.Size = UDim2.fromOffset(24, 24)
	CloseBtn.AutoButtonColor = false
	CloseBtn.BackgroundColor3 = C.Panel2
	CloseBtn.BorderSizePixel = 0
	CloseBtn.Font = Enum.Font.GothamMedium
	CloseBtn.Text = "×"
	CloseBtn.TextColor3 = C.Dim
	CloseBtn.TextSize = 16
	CloseBtn.ZIndex = 10
	CloseBtn.Parent = Card
	corner(CloseBtn, 8)
	local CloseStroke = stroke(CloseBtn, C.StrokeSoft, 0.5, 1)

	-- ── Personalização dinâmica ─────────────────────────────────────────
	OrbLetter.Text = (CONFIG.Title and #CONFIG.Title > 0) and CONFIG.Title:sub(1, 1) or "L"
	BrandSub.Text = CONFIG.Subtitle or "private loader"

	local localPlayer = game:GetService("Players").LocalPlayer
	if localPlayer and localPlayer.DisplayName and localPlayer.DisplayName ~= "" then
		Eyebrow.Text = ("BEM-VINDO, %s"):format(string.upper(localPlayer.DisplayName))
	end

	-- HWID no rodapé do painel esquerdo (clique para copiar)
	local hwidText = "v1.0  |  secure access"
	if gethwid then
		local ok, id = pcall(gethwid)
		if ok and id then
			hwidText = "HWID: " .. tostring(id):sub(1, 14) .. "…  (clique p/ copiar)"
			Version.TextColor3 = C.Dim
		end
	end
	Version.Text = hwidText
	Version.Active = true
	Version.Selectable = true

	local State = { busy = false, authed = false }

	local StatusColors = {
		idle = C.Dim,
		working = C.Accent,
		good = C.Good,
		bad = C.Bad,
	}

	local function setStatus(kind, text)
		local color = StatusColors[kind] or StatusColors.idle
		tween(StatusDot, {BackgroundColor3 = color}, 0.15)
		tween(Status, {TextColor3 = kind == "idle" and C.Dim or color}, 0.15)
		Status.Text = text
	end

	local function setBusy(isBusy, text)
		State.busy = isBusy
		EnterBtn.Text = text or (isBusy and "Verificando..." or "Entrar")
		EnterBtn.AutoButtonColor = false
		tween(EnterBtn, {
			BackgroundColor3 = isBusy and Color3.fromRGB(90, 98, 138) or C.Accent,
		}, 0.15)
		tween(EnterStroke, {Transparency = isBusy and 0.9 or 0.75}, 0.15)
		KeyBox.TextEditable = not isBusy
	end

	-- HWID: clique no rodapé esquerdo copia para a área de transferência
	Version.MouseButton1Click:Connect(function()
		if not gethwid then return end
		local ok, id = pcall(gethwid)
		if ok and id and setClipboard(tostring(id)) then
			setStatus("good", "HWID copiado para a área de transferência.")
			task.delay(2, function()
				if not State.authed and not State.busy then
					setStatus("idle", "Aguardando key...")
				end
			end)
		end
	end)

	local function shake()
		local baseX, baseY = 0.5, 0.52
		local offsets = {
			{baseX, baseY - 0.008},
			{baseX - 0.010, baseY},
			{baseX + 0.010, baseY},
			{baseX - 0.006, baseY},
			{baseX, baseY},
		}
		task.spawn(function()
			for _, o in ipairs(offsets) do
				tween(Card, {Position = UDim2.fromScale(o[1], o[2])}, 0.05)
				task.wait(0.05)
			end
		end)
		tween(BoxStroke, {Color = C.Bad, Transparency = 0}, 0.12)
		task.delay(0.6, function()
			if not State.busy then
				tween(BoxStroke, {Color = C.Stroke, Transparency = 0.35}, 0.3)
			end
		end)
	end

	-- ── Fluxo pós-login ──────────────────────────────────────────────────
	local function loadPayload(key)
		if type(CONFIG.OnSuccess) == "function" then
			local ok, err = pcall(CONFIG.OnSuccess, key)
			if not ok then
				setStatus("bad", "Erro no payload: " .. tostring(err))
			end
			return
		end

		local url = tostring(CONFIG.ScriptURL or "")
		if url == "" or url:find("SEU%-SERVIDOR") then
			warn("[Lunar] Configure CONFIG.ScriptURL ou CONFIG.OnSuccess para carregar o script após o login.")
			return
		end

		local full
		if url:find("{key}", 1, true) then
			full = url:gsub("{key}", function() return key end)
		else
			full = url .. key
		end
		local ok, err = pcall(function()
			if not (game and game.HttpGet) then
				error("HttpGet indisponível neste ambiente")
			end
			local src = game:HttpGet(full)
			if loadstring then
				loadstring(src)()
			else
				error("loadstring indisponível neste ambiente")
			end
		end)
		if not ok then
			setStatus("bad", "Falha ao carregar payload: " .. tostring(err))
			setBusy(false)
		end
	end

	local function finishLogin(key)
		State.authed = true
		setStatus("good", "Acesso liberado. Carregando...")
		tween(EnterStroke, {Color = C.Good}, 0.2)
		EnterBtn.Text = "Acesso liberado"

		task.delay(0.55, function()
			-- sai da cena
			tween(Shadow, {ImageTransparency = 1}, 0.25)
			tween(Backdrop, {BackgroundTransparency = 1}, 0.3)
			tween(Vignette, {ImageTransparency = 1}, 0.3)
			tween(GlowA, {ImageTransparency = 1}, 0.3)
			tween(GlowB, {ImageTransparency = 1}, 0.3)
			tween(CardStroke, {Transparency = 1}, 0.3)
			for _, obj in ipairs(Card:GetDescendants()) do
				if obj:IsA("TextLabel") or obj:IsA("TextButton") then
					tween(obj, {TextTransparency = 1}, 0.3)
				elseif obj:IsA("Frame") then
					tween(obj, {BackgroundTransparency = 1}, 0.3)
				elseif obj:IsA("UIStroke") then
					tween(obj, {Transparency = 1}, 0.3)
				end
			end
			task.delay(0.32, function()
				loadPayload(key)
				Gui:Destroy()
			end)
		end)
	end

	local function tryLogin()
		if State.busy or State.authed then
			return
		end

		local key = tostring(KeyBox.Text or "")
		local trimmed = key:gsub("^%s+", ""):gsub("%s+$", "")

		if trimmed == "" then
			setStatus("bad", "Digite sua key.")
			shake()
			KeyBox:CaptureFocus()
			return
		end

		setBusy(true)
		setStatus("working", "Verificando key...")

		task.delay(0.45, function()
			local ok, msg = validateKey(trimmed)
			if ok then
				State.busy = true
				finishLogin(trimmed)
			else
				setBusy(false)
				setStatus("bad", msg or "Key inválida.")
				shake()
				KeyBox.Text = ""
				KeyBox:CaptureFocus()
			end
		end)
	end

	-- ── Interações ───────────────────────────────────────────────────────
	EnterBtn.MouseButton1Click:Connect(tryLogin)

	EnterBtn.MouseEnter:Connect(function()
		if State.busy or State.authed then return end
		tween(EnterBtn, {BackgroundColor3 = Color3.fromRGB(150, 165, 255)}, 0.12)
		tween(EnterStroke, {Transparency = 0.55}, 0.12)
	end)
	EnterBtn.MouseLeave:Connect(function()
		if State.busy or State.authed then return end
		tween(EnterBtn, {BackgroundColor3 = C.Accent}, 0.12)
		tween(EnterStroke, {Transparency = 0.75}, 0.12)
	end)
	EnterBtn.MouseButton1Down:Connect(function()
		if State.busy or State.authed then return end
		tween(EnterBtn, {Size = UDim2.new(1, -6, 0, 44), Position = UDim2.new(0, 3, 0, 206)}, 0.08)
	end)
	EnterBtn.MouseButton1Up:Connect(function()
		if State.busy or State.authed then return end
		tween(EnterBtn, {Size = UDim2.new(1, 0, 0, 46), Position = UDim2.new(0, 0, 0, 204)}, 0.08)
	end)

	KeyBox.FocusLost:Connect(function(enterPressed)
		tween(BoxStroke, {Color = C.Stroke, Transparency = 0.35}, 0.2)
		tween(BoxIcon, {TextColor3 = C.Dim}, 0.2)
		if enterPressed then
			tryLogin()
		end
	end)
	KeyBox.Focused:Connect(function()
		if State.busy or State.authed then return end
		tween(BoxStroke, {Color = C.Accent, Transparency = 0.1}, 0.2)
		tween(BoxIcon, {TextColor3 = C.Accent}, 0.2)
		-- seleciona o texto existente para colar por cima
		KeyBox.CursorPosition = 1
		KeyBox.SelectionStart = #(KeyBox.Text or "") + 1
	end)

	-- Enter global quando o input não está focado
	local inputCon = UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe or State.authed then return end
		if input.KeyCode == Enum.KeyCode.Return then
			tryLogin()
		end
	end)

	-- destruir a GUI (botão ×)
	local function destroyGui()
		State.authed = true -- bloqueia novos cliques/enters durante a saída
		if inputCon then
			pcall(function() inputCon:Disconnect() end)
		end
		tween(CloseBtn, {BackgroundTransparency = 1, TextTransparency = 1}, 0.15)
		tween(Shadow, {ImageTransparency = 1}, 0.25)
		tween(Backdrop, {BackgroundTransparency = 1}, 0.3)
		tween(Vignette, {ImageTransparency = 1}, 0.3)
		tween(GlowA, {ImageTransparency = 1}, 0.3)
		tween(GlowB, {ImageTransparency = 1}, 0.3)
		tween(CardStroke, {Transparency = 1}, 0.3)
		for _, obj in ipairs(Card:GetDescendants()) do
			if obj:IsA("TextLabel") or obj:IsA("TextButton") then
				tween(obj, {TextTransparency = 1}, 0.3)
			elseif obj:IsA("Frame") then
				tween(obj, {BackgroundTransparency = 1}, 0.3)
			elseif obj:IsA("UIStroke") then
				tween(obj, {Transparency = 1}, 0.3)
			end
		end
		task.delay(0.32, function()
			if Gui and Gui.Parent then
				Gui:Destroy()
			end
		end)
	end

	CloseBtn.MouseEnter:Connect(function()
		tween(CloseBtn, {BackgroundColor3 = C.Bad, TextColor3 = C.White}, 0.12)
		tween(CloseStroke, {Color = C.Bad, Transparency = 0.4}, 0.12)
	end)
	CloseBtn.MouseLeave:Connect(function()
		tween(CloseBtn, {BackgroundColor3 = C.Panel2, TextColor3 = C.Dim}, 0.12)
		tween(CloseStroke, {Color = C.StrokeSoft, Transparency = 0.5}, 0.12)
	end)
	CloseBtn.MouseButton1Click:Connect(destroyGui)

	-- ── Intro ────────────────────────────────────────────────────────────
	Card.Position = UDim2.fromScale(0.5, 0.56)
	Card.Size = UDim2.fromOffset(540, 328)
	Backdrop.BackgroundTransparency = 1
	Shadow.ImageTransparency = 1
	Status.TextTransparency = 1

	task.defer(function()
		tween(Backdrop, {BackgroundTransparency = 0.35}, 0.4)
		tween(Shadow, {ImageTransparency = 0.35}, 0.4)
		tween(Card, {Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(560, 340)}, 0.45)
		tween(Status, {TextTransparency = 0}, 0.4)
	end)

	KeyBox:CaptureFocus()
end

build()
