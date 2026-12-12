-- Lunar Loader
-- Tela de login. Key valida -> carrega o script.

local CONFIG = {
	ScriptURL = "https://raw.githubusercontent.com/Henrih56/ImguiRoblox/main/src/init.lua",
	GetKeyURL = "https://linkvertise.com/SEU_LINK_AQUI",
	ValidKeys = {
		["LUNAR-TEST"] = true,
	},
	-- Troque por validacao no seu backend (request/http_request).
	-- return true | false, "motivo"
	RemoteVerify = nil,
}

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

local C = {
	Bg        = Color3.fromRGB(14, 14, 16),
	Card      = Color3.fromRGB(22, 22, 26),
	CardTop   = Color3.fromRGB(28, 28, 32),
	Stroke    = Color3.fromRGB(48, 48, 56),
	StrokeDim = Color3.fromRGB(36, 36, 42),
	Accent    = Color3.fromRGB(110, 140, 255),
	AccentDim = Color3.fromRGB(70, 92, 180),
	Text      = Color3.fromRGB(240, 240, 245),
	TextDim   = Color3.fromRGB(140, 140, 150),
	TextMute  = Color3.fromRGB(90, 90, 100),
	Input     = Color3.fromRGB(16, 16, 20),
	Good      = Color3.fromRGB(90, 200, 140),
	Bad       = Color3.fromRGB(235, 95, 95),
	Warn      = Color3.fromRGB(240, 190, 90),
	White     = Color3.fromRGB(255, 255, 255),
}

local function tween(obj, props, t, style, dir)
	local info = TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
	local tw = TweenService:Create(obj, info, props)
	tw:Play()
	return tw
end

local function corner(parent, r)
	local u = Instance.new("UICorner")
	u.CornerRadius = UDim.new(0, r or 8)
	u.Parent = parent
	return u
end

local function stroke(parent, color, transparency)
	local u = Instance.new("UIStroke")
	u.Color = color or C.Stroke
	u.Transparency = transparency or 0
	u.Thickness = 1
	u.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	u.Parent = parent
	return u
end

local function padding(parent, t, b, l, r)
	local u = Instance.new("UIPadding")
	u.PaddingTop = UDim.new(0, t or 0)
	u.PaddingBottom = UDim.new(0, b or t or 0)
	u.PaddingLeft = UDim.new(0, l or t or 0)
	u.PaddingRight = UDim.new(0, r or l or t or 0)
	u.Parent = parent
	return u
end

local function protectGui(gui)
	gui.Name = "LunarLoader_" .. tostring(math.random(10000, 99999))
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 999
	local ok, core = pcall(function() return game:GetService("CoreGui") end)
	if ok and core then
		local ok2 = pcall(function() gui.Parent = core end)
		if ok2 then return end
	end
	gui.Parent = PlayerGui
end

local function trim(s)
	return (string.gsub(s or "", "^%s*(.-)%s*$", "%1"))
end

local function validateKey(key)
	key = trim(key)
	if key == "" then return false, "digite a key" end

	if CONFIG.RemoteVerify then
		local ok, valid, reason = pcall(CONFIG.RemoteVerify, key)
		if not ok then return false, "erro ao validar" end
		return valid and true or false, reason or "key invalida"
	end

	if CONFIG.ValidKeys[key] then
		return true
	end
	return false, "key invalida"
end

local function build()
	local old = PlayerGui:FindFirstChildWhichIsA("ScreenGui")
	-- nao destruir guis alheias; so remove loader anterior
	for _, g in ipairs(PlayerGui:GetChildren()) do
		if g:IsA("ScreenGui") and string.sub(g.Name, 1, 12) == "LunarLoader_" then
			g:Destroy()
		end
	end
	pcall(function()
		local cg = game:GetService("CoreGui")
		for _, g in ipairs(cg:GetChildren()) do
			if g:IsA("ScreenGui") and string.sub(g.Name, 1, 12) == "LunarLoader_" then
				g:Destroy()
			end
		end
	end)

	local Gui = Instance.new("ScreenGui")
	protectGui(Gui)

	-- blur leve
	local Blur = Instance.new("BlurEffect")
	Blur.Name = "LunarLoaderBlur"
	Blur.Size = 0
	Blur.Parent = game:GetService("Lighting")

	-- dim
	local Dim = Instance.new("Frame")
	Dim.Name = "Dim"
	Dim.Size = UDim2.fromScale(1, 1)
	Dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	Dim.BackgroundTransparency = 1
	Dim.BorderSizePixel = 0
	Dim.Parent = Gui

	-- card
	local Card = Instance.new("Frame")
	Card.Name = "Card"
	Card.AnchorPoint = Vector2.new(0.5, 0.5)
	Card.Position = UDim2.fromScale(0.5, 0.5)
	Card.Size = UDim2.fromOffset(420, 280)
	Card.BackgroundColor3 = C.Card
	Card.BorderSizePixel = 0
	Card.Parent = Gui
	corner(Card, 14)
	local CardStroke = stroke(Card, C.Stroke, 1)

	local Scale = Instance.new("UIScale")
	Scale.Scale = 0.92
	Scale.Parent = Card

	-- top accent line
	local AccentLine = Instance.new("Frame")
	AccentLine.Name = "Accent"
	AccentLine.Size = UDim2.new(1, -28, 0, 2)
	AccentLine.Position = UDim2.fromOffset(14, 14)
	AccentLine.BackgroundColor3 = C.Accent
	AccentLine.BorderSizePixel = 0
	AccentLine.BackgroundTransparency = 1
	AccentLine.Parent = Card
	corner(AccentLine, 2)

	-- title
	local Title = Instance.new("TextLabel")
	Title.Name = "Title"
	Title.Position = UDim2.fromOffset(28, 34)
	Title.Size = UDim2.new(1, -56, 0, 34)
	Title.BackgroundTransparency = 1
	Title.Text = "Lunar"
	Title.TextColor3 = C.Text
	Title.TextSize = 30
	Title.Font = Enum.Font.GothamBold
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.TextTransparency = 1
	Title.Parent = Card

	local Sub = Instance.new("TextLabel")
	Sub.Name = "Sub"
	Sub.Position = UDim2.fromOffset(28, 70)
	Sub.Size = UDim2.new(1, -56, 0, 18)
	Sub.BackgroundTransparency = 1
	Sub.Text = "entre com sua key para continuar"
	Sub.TextColor3 = C.TextDim
	Sub.TextSize = 13
	Sub.Font = Enum.Font.Gotham
	Sub.TextXAlignment = Enum.TextXAlignment.Left
	Sub.TextTransparency = 1
	Sub.Parent = Card

	-- input
	local InputWrap = Instance.new("Frame")
	InputWrap.Name = "InputWrap"
	InputWrap.Position = UDim2.fromOffset(28, 118)
	InputWrap.Size = UDim2.new(1, -56, 0, 46)
	InputWrap.BackgroundColor3 = C.Input
	InputWrap.BorderSizePixel = 0
	InputWrap.BackgroundTransparency = 1
	InputWrap.Parent = Card
	corner(InputWrap, 10)
	local InputStroke = stroke(InputWrap, C.StrokeDim, 1)

	local KeyBox = Instance.new("TextBox")
	KeyBox.Name = "KeyBox"
	KeyBox.Position = UDim2.fromOffset(14, 0)
	KeyBox.Size = UDim2.new(1, -28, 1, 0)
	KeyBox.BackgroundTransparency = 1
	KeyBox.Text = ""
	KeyBox.PlaceholderText = "sua key aqui"
	KeyBox.PlaceholderColor3 = C.TextMute
	KeyBox.TextColor3 = C.Text
	KeyBox.TextSize = 14
	KeyBox.Font = Enum.Font.Gotham
	KeyBox.TextXAlignment = Enum.TextXAlignment.Left
	KeyBox.ClearTextOnFocus = false
	KeyBox.TextTransparency = 1
	KeyBox.Parent = InputWrap

	-- status
	local Status = Instance.new("TextLabel")
	Status.Name = "Status"
	Status.Position = UDim2.fromOffset(28, 170)
	Status.Size = UDim2.new(1, -56, 0, 16)
	Status.BackgroundTransparency = 1
	Status.Text = ""
	Status.TextColor3 = C.Bad
	Status.TextSize = 12
	Status.Font = Enum.Font.Gotham
	Status.TextXAlignment = Enum.TextXAlignment.Left
	Status.TextTransparency = 1
	Status.Parent = Card

	-- enter button
	local Enter = Instance.new("TextButton")
	Enter.Name = "Enter"
	Enter.Position = UDim2.fromOffset(28, 200)
	Enter.Size = UDim2.new(1, -56, 0, 46)
	Enter.BackgroundColor3 = C.Accent
	Enter.BorderSizePixel = 0
	Enter.AutoButtonColor = false
	Enter.Text = "Entrar"
	Enter.TextColor3 = C.White
	Enter.TextSize = 15
	Enter.Font = Enum.Font.GothamBold
	Enter.TextTransparency = 1
	Enter.BackgroundTransparency = 1
	Enter.Parent = Card
	corner(Enter, 10)
	local EnterStroke = stroke(Enter, C.Accent, 1)
	EnterStroke.Transparency = 1

	local busy = false

	local function setStatus(msg, color)
		Status.Text = msg or ""
		Status.TextColor3 = color or C.Bad
		Status.TextTransparency = 1
		tween(Status, {TextTransparency = 0}, 0.15)
	end

	local function clearStatus()
		tween(Status, {TextTransparency = 1}, 0.15)
	end

	local function setBusy(v)
		busy = v
		KeyBox.TextEditable = not v
		Enter.Active = not v
		Enter.AutoButtonColor = false
	end

	local function shake()
		local origin = Card.Position
		task.spawn(function()
			for i, off in ipairs({-10, 10, -7, 7, -4, 4, -2, 2, 0}) do
				tween(Card, {Position = origin + UDim2.fromOffset(off, 0)}, 0.035).Completed:Wait()
			end
			Card.Position = origin
		end)
	end

	-- input focus anim
	KeyBox.Focused:Connect(function()
		tween(InputStroke, {Color = C.Accent, Transparency = 0}, 0.18)
		tween(InputWrap, {BackgroundColor3 = Color3.fromRGB(20, 20, 26)}, 0.18)
	end)
	KeyBox.FocusLost:Connect(function(enterPressed)
		tween(InputStroke, {Color = C.StrokeDim, Transparency = 0}, 0.18)
		tween(InputWrap, {BackgroundColor3 = C.Input}, 0.18)
	end)

	-- hover/press
	Enter.MouseEnter:Connect(function()
		if busy then return end
		tween(Enter, {BackgroundColor3 = Color3.fromRGB(125, 152, 255)}, 0.15)
	end)
	Enter.MouseLeave:Connect(function()
		if busy then return end
		tween(Enter, {BackgroundColor3 = C.Accent}, 0.15)
	end)
	Enter.MouseButton1Down:Connect(function()
		if busy then return end
		tween(Scale, {Scale = 0.985}, 0.08)
	end)
	Enter.MouseButton1Up:Connect(function()
		tween(Scale, {Scale = 1}, 0.12)
	end)

	local function onSuccess()
		setStatus("key aceita", C.Good)
		Enter.Text = "Entrando..."
		tween(Enter, {BackgroundColor3 = C.Good}, 0.2)
		tween(EnterStroke, {Color = C.Good}, 0.2)
		tween(AccentLine, {BackgroundColor3 = C.Good}, 0.2)
		task.wait(0.35)

		-- fade out
		tween(Dim, {BackgroundTransparency = 1}, 0.25)
		tween(Blur, {Size = 0}, 0.3)
		tween(Scale, {Scale = 0.96}, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(Card, {BackgroundTransparency = 1}, 0.22)
		tween(CardStroke, {Transparency = 1}, 0.22)
		tween(AccentLine, {BackgroundTransparency = 1}, 0.18)
		tween(Title, {TextTransparency = 1}, 0.18)
		tween(Sub, {TextTransparency = 1}, 0.18)
		tween(InputWrap, {BackgroundTransparency = 1}, 0.18)
		tween(InputStroke, {Transparency = 1}, 0.18)
		tween(KeyBox, {TextTransparency = 1}, 0.18)
		tween(Status, {TextTransparency = 1}, 0.18)
		tween(Enter, {BackgroundTransparency = 1, TextTransparency = 1}, 0.18)
		tween(EnterStroke, {Transparency = 1}, 0.18)
		task.wait(0.32)

		pcall(function() Blur:Destroy() end)
		pcall(function() Gui:Destroy() end)

		local ok, err = pcall(function()
			loadstring(game:HttpGet(CONFIG.ScriptURL))()
		end)
		if not ok then
			warn("[Lunar Loader] falha ao carregar script: " .. tostring(err))
		end
	end

	local function submit()
		if busy then return end
		local key = KeyBox.Text
		setBusy(true)
		Enter.Text = "Verificando..."
		clearStatus()
		tween(Enter, {BackgroundColor3 = C.AccentDim}, 0.12)

		task.spawn(function()
			local ok, reason = validateKey(key)
			if ok then
				onSuccess()
			else
				setBusy(false)
				Enter.Text = "Entrar"
				tween(Enter, {BackgroundColor3 = C.Accent}, 0.15)
				setStatus(reason or "key invalida", C.Bad)
				tween(InputStroke, {Color = C.Bad, Transparency = 0}, 0.12)
				shake()
				task.delay(0.6, function()
					if not busy then
						tween(InputStroke, {Color = C.StrokeDim, Transparency = 0}, 0.2)
					end
				end)
			end
		end)
	end

	Enter.MouseButton1Click:Connect(submit)
	KeyBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then submit() end
	end)

	-- entrada animada (stagger)
	Dim.BackgroundTransparency = 1
	tween(Dim, {BackgroundTransparency = 0.45}, 0.25)
	tween(Blur, {Size = 16}, 0.35)
	tween(Card, {BackgroundTransparency = 0}, 0.28)
	tween(CardStroke, {Transparency = 0}, 0.28)
	tween(Scale, {Scale = 1}, 0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	task.delay(0.08, function() tween(AccentLine, {BackgroundTransparency = 0}, 0.25) end)
	task.delay(0.12, function() tween(Title, {TextTransparency = 0}, 0.22) end)
	task.delay(0.16, function() tween(Sub, {TextTransparency = 0}, 0.22) end)
	task.delay(0.22, function()
		tween(InputWrap, {BackgroundTransparency = 0}, 0.22)
		tween(InputStroke, {Transparency = 0}, 0.22)
		tween(KeyBox, {TextTransparency = 0}, 0.22)
	end)
	task.delay(0.30, function()
		tween(Enter, {BackgroundTransparency = 0, TextTransparency = 0}, 0.22)
		tween(EnterStroke, {Transparency = 0.7}, 0.22)
	end)
end

local ok, err = pcall(build)
if not ok then
	warn("[Lunar Loader] " .. tostring(err))
end
