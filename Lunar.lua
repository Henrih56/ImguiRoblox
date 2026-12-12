--[[
    Lunar UI
    Single-file Roblox UI library (Lua)
    Executor / Studio

    local Lunar = loadstring(game:HttpGet("https://raw.githubusercontent.com/Henrih56/ImguiRoblox/main/Lunar.lua"))()
    local win = Lunar:CreateWindow({ Title = "Lunar", Subtitle = "build" })
    local tab = win:AddTab("Main", "crosshair")
    local sec = tab:AddSection("Aimbot")
    sec:AddToggle({Name="Enabled", Flag="AimEnabled", Default=false, Callback=function(v) end})
    win:Notify({Title="Lunar", Content="loaded", Duration=3})
]]

local Lunar = {}
Lunar.__index = Lunar

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TextService = game:GetService("TextService")

local function protect(gui)
    if gethui then
        gui.Parent = gethui()
        return
    end
    local ok = pcall(function()
        if syn and syn.protect_gui then syn.protect_gui(gui) end
        gui.Parent = CoreGui
    end)
    if not ok then
        gui.Parent = CoreGui
    end
end

local Utility = {}

function Utility.Create(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            inst[k] = v
        end
    end
    for _, c in ipairs(children or {}) do
        c.Parent = inst
    end
    if props and props.Parent then
        inst.Parent = props.Parent
    end
    return inst
end

function Utility.Tween(obj, props, time, style, dir)
    local info = TweenInfo.new(time or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

function Utility.Corner(parent, r)
    return Utility.Create("UICorner", {CornerRadius = UDim.new(0, r or 6), Parent = parent})
end

function Utility.Stroke(parent, color, thickness, transparency)
    return Utility.Create("UIStroke", {
        Color = color or Color3.fromRGB(50, 50, 56),
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent
    })
end

function Utility.Padding(parent, t, b, l, r)
    return Utility.Create("UIPadding", {
        PaddingTop = UDim.new(0, t or 0),
        PaddingBottom = UDim.new(0, b or t or 0),
        PaddingLeft = UDim.new(0, l or t or 0),
        PaddingRight = UDim.new(0, r or l or t or 0),
        Parent = parent
    })
end

function Utility.TextSize(text, size, font, max)
    local ok, v = pcall(function()
        return TextService:GetTextSize(text or "", size or 14, font or Enum.Font.Gotham, max or Vector2.new(10000, 10000))
    end)
    if ok then return v end
    return Vector2.new(#(text or "") * 7, size or 14)
end

function Utility.Draggable(frame, handle)
    handle = handle or frame
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local Icons = {
    crosshair = "rbxassetid://3926305904",
    target = "rbxassetid://3926305904",
    eye = "rbxassetid://3926305904",
    user = "rbxassetid://3926307971",
    sliders = "rbxassetid://3926307971",
    settings = "rbxassetid://3926307971",
    list = "rbxassetid://3926305904",
    home = "rbxassetid://3926305904",
    info = "rbxassetid://3926305904",
    shield = "rbxassetid://3926305904",
}

local function iconId(name)
    if not name or name == "" then return nil end
    if tostring(name):match("^rbxassetid://") then return name end
    return Icons[tostring(name):lower()]
end

-- ── Temas disponíveis ────────────────────────────────────────────────────────
local Themes = {
    ["Dark"] = {
        Bg         = Color3.fromRGB(18, 18, 20),
        Panel      = Color3.fromRGB(24, 24, 27),
        Panel2     = Color3.fromRGB(30, 30, 34),
        Stroke     = Color3.fromRGB(48, 48, 54),
        StrokeSoft = Color3.fromRGB(40, 40, 45),
        Text       = Color3.fromRGB(235, 235, 238),
        Muted      = Color3.fromRGB(140, 140, 148),
        Dim        = Color3.fromRGB(95,  95,  102),
        Accent     = Color3.fromRGB(88,  101, 242),
        AccentSoft = Color3.fromRGB(66,  76,  170),
        Good       = Color3.fromRGB(72,  182, 120),
        Bad        = Color3.fromRGB(220, 90,  90),
        White      = Color3.fromRGB(255, 255, 255),
    },
    ["Midnight"] = {
        Bg         = Color3.fromRGB(8,   8,   14),
        Panel      = Color3.fromRGB(14,  14,  22),
        Panel2     = Color3.fromRGB(20,  20,  32),
        Stroke     = Color3.fromRGB(38,  38,  58),
        StrokeSoft = Color3.fromRGB(30,  30,  46),
        Text       = Color3.fromRGB(220, 220, 255),
        Muted      = Color3.fromRGB(120, 120, 170),
        Dim        = Color3.fromRGB(80,  80,  120),
        Accent     = Color3.fromRGB(140, 80,  255),
        AccentSoft = Color3.fromRGB(90,  50,  180),
        Good       = Color3.fromRGB(72,  182, 120),
        Bad        = Color3.fromRGB(220, 90,  90),
        White      = Color3.fromRGB(255, 255, 255),
    },
    ["Mint"] = {
        Bg         = Color3.fromRGB(14,  20,  18),
        Panel      = Color3.fromRGB(20,  28,  25),
        Panel2     = Color3.fromRGB(26,  36,  32),
        Stroke     = Color3.fromRGB(40,  60,  52),
        StrokeSoft = Color3.fromRGB(32,  48,  42),
        Text       = Color3.fromRGB(220, 245, 235),
        Muted      = Color3.fromRGB(120, 170, 148),
        Dim        = Color3.fromRGB(80,  120, 100),
        Accent     = Color3.fromRGB(50,  220, 140),
        AccentSoft = Color3.fromRGB(30,  140, 90),
        Good       = Color3.fromRGB(50,  220, 140),
        Bad        = Color3.fromRGB(220, 90,  90),
        White      = Color3.fromRGB(255, 255, 255),
    },
    ["Rose"] = {
        Bg         = Color3.fromRGB(20,  14,  16),
        Panel      = Color3.fromRGB(28,  20,  22),
        Panel2     = Color3.fromRGB(36,  26,  28),
        Stroke     = Color3.fromRGB(60,  38,  44),
        StrokeSoft = Color3.fromRGB(48,  30,  36),
        Text       = Color3.fromRGB(245, 220, 228),
        Muted      = Color3.fromRGB(180, 130, 145),
        Dim        = Color3.fromRGB(120, 80,  95),
        Accent     = Color3.fromRGB(240, 80,  120),
        AccentSoft = Color3.fromRGB(160, 50,  80),
        Good       = Color3.fromRGB(72,  182, 120),
        Bad        = Color3.fromRGB(240, 80,  80),
        White      = Color3.fromRGB(255, 255, 255),
    },
    ["Ocean"] = {
        Bg         = Color3.fromRGB(10,  16,  24),
        Panel      = Color3.fromRGB(14,  22,  34),
        Panel2     = Color3.fromRGB(18,  28,  44),
        Stroke     = Color3.fromRGB(30,  50,  72),
        StrokeSoft = Color3.fromRGB(24,  40,  58),
        Text       = Color3.fromRGB(210, 230, 255),
        Muted      = Color3.fromRGB(110, 150, 200),
        Dim        = Color3.fromRGB(70,  100, 150),
        Accent     = Color3.fromRGB(40,  160, 255),
        AccentSoft = Color3.fromRGB(20,  100, 180),
        Good       = Color3.fromRGB(72,  182, 120),
        Bad        = Color3.fromRGB(220, 90,  90),
        White      = Color3.fromRGB(255, 255, 255),
    },
    ["Light"] = {
        Bg         = Color3.fromRGB(242, 242, 246),
        Panel      = Color3.fromRGB(255, 255, 255),
        Panel2     = Color3.fromRGB(232, 232, 238),
        Stroke     = Color3.fromRGB(200, 200, 210),
        StrokeSoft = Color3.fromRGB(215, 215, 224),
        Text       = Color3.fromRGB(20,  20,  28),
        Muted      = Color3.fromRGB(100, 100, 120),
        Dim        = Color3.fromRGB(150, 150, 170),
        Accent     = Color3.fromRGB(88,  101, 242),
        AccentSoft = Color3.fromRGB(180, 185, 255),
        Good       = Color3.fromRGB(40,  160, 90),
        Bad        = Color3.fromRGB(210, 60,  60),
        White      = Color3.fromRGB(255, 255, 255),
    },
}

local Theme = Themes["Dark"]  -- tema padrão

function Lunar:CreateWindow(opts)
    opts = opts or {}
    local selfWindow = {}
    selfWindow.Title = opts.Title or "Lunar"
    selfWindow.Subtitle = opts.Subtitle or ""
    selfWindow.Size = opts.Size or UDim2.fromOffset(640, 440)
    selfWindow.Accent = opts.Accent or Theme.Accent
    selfWindow.ToggleKey = opts.Keybind or Enum.KeyCode.RightShift
    selfWindow.Flags = {}
    selfWindow.Tabs = {}
    selfWindow.CurrentTab = nil
    selfWindow.Open = true
    selfWindow.Connections = {}

    local gui = Utility.Create("ScreenGui", {
        Name = "LunarUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    })
    protect(gui)
    selfWindow.Gui = gui

    local main = Utility.Create("Frame", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = selfWindow.Size,
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        Parent = gui
    })
    Utility.Corner(main, 10)
    Utility.Stroke(main, Theme.Stroke, 1)

    local shadow = Utility.Create("ImageLabel", {
        Name = "Shadow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 40, 1, 40),
        BackgroundTransparency = 1,
        Image = "rbxassetid://6015897843",
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = 0.45,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        ZIndex = 0,
        Parent = main
    })

    local top = Utility.Create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = main
    })
    Utility.Corner(top, 10)
    local topFix = Utility.Create("Frame", {
        Position = UDim2.new(0, 0, 1, -10),
        Size = UDim2.new(1, 0, 0, 10),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = top
    })
    local topLine = Utility.Create("Frame", {
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Stroke,
        BorderSizePixel = 0,
        Parent = top
    })

    local title = Utility.Create("TextLabel", {
        Position = UDim2.fromOffset(16, 8),
        Size = UDim2.new(1, -120, 0, 18),
        BackgroundTransparency = 1,
        Text = selfWindow.Title,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Theme.Text,
        Parent = top
    })
    local subtitle = Utility.Create("TextLabel", {
        Position = UDim2.fromOffset(16, 26),
        Size = UDim2.new(1, -120, 0, 14),
        BackgroundTransparency = 1,
        Text = selfWindow.Subtitle,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Theme.Muted,
        Parent = top
    })

    local closeBtn = Utility.Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = Theme.Panel2,
        Text = "×",
        Font = Enum.Font.GothamMedium,
        TextSize = 18,
        TextColor3 = Theme.Muted,
        AutoButtonColor = false,
        Parent = top
    })
    Utility.Corner(closeBtn, 6)
    Utility.Stroke(closeBtn, Theme.StrokeSoft, 1)

    local minBtn = Utility.Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -46, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = Theme.Panel2,
        Text = "-",
        Font = Enum.Font.GothamMedium,
        TextSize = 18,
        TextColor3 = Theme.Muted,
        AutoButtonColor = false,
        Parent = top
    })
    Utility.Corner(minBtn, 6)
    Utility.Stroke(minBtn, Theme.StrokeSoft, 1)

    local body = Utility.Create("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 1, -48),
        BackgroundTransparency = 1,
        Parent = main
    })

    local sidebar = Utility.Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 150, 1, 0),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = body
    })
    Utility.Corner(sidebar, 10)
    local sideFix1 = Utility.Create("Frame", {
        Position = UDim2.new(1, -10, 0, 0),
        Size = UDim2.new(0, 10, 1, 0),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = sidebar
    })
    local sideFix2 = Utility.Create("Frame", {
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 0, 10),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = sidebar
    })
    local sideLine = Utility.Create("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Theme.Stroke,
        BorderSizePixel = 0,
        Parent = sidebar
    })

    -- ── Perfil do jogador (parte inferior da sidebar) ────────────────────
    local PROFILE_H = 64
    local player = game:GetService("Players").LocalPlayer

    local profileCard = Utility.Create("Frame", {
        Name             = "ProfileCard",
        AnchorPoint      = Vector2.new(0, 1),
        Position         = UDim2.new(0, 0, 1, 0),
        Size             = UDim2.new(1, 0, 0, PROFILE_H),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel  = 0,
        Parent           = sidebar,
    })
    -- linha divisória no topo do card
    Utility.Create("Frame", {
        Size             = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Stroke,
        BorderSizePixel  = 0,
        Parent           = profileCard,
    })
    -- avatar circular
    local avatarImg = Utility.Create("ImageLabel", {
        AnchorPoint        = Vector2.new(0, 0.5),
        Position           = UDim2.new(0, 10, 0.5, 0),
        Size               = UDim2.fromOffset(36, 36),
        BackgroundColor3   = Theme.Panel2,
        BorderSizePixel    = 0,
        Image              = "",   -- preenchido abaixo
        Parent             = profileCard,
    })
    Utility.Create("UICorner",  { CornerRadius = UDim.new(1, 0), Parent = avatarImg })
    Utility.Stroke(avatarImg, Theme.Stroke, 1)
    -- bolinha de status verde (online)
    local dot = Utility.Create("Frame", {
        AnchorPoint      = Vector2.new(1, 1),
        Position         = UDim2.new(1, 2, 1, 2),
        Size             = UDim2.fromOffset(10, 10),
        BackgroundColor3 = Theme.Good,
        BorderSizePixel  = 0,
        Parent           = avatarImg,
    })
    Utility.Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
    Utility.Stroke(dot, Theme.Panel, 1)
    -- nome do jogador
    local nameLabel = Utility.Create("TextLabel", {
        AnchorPoint        = Vector2.new(0, 0.5),
        Position           = UDim2.new(0, 54, 0.5, 0),
        Size               = UDim2.new(1, -62, 0, 16),
        BackgroundTransparency = 1,
        Font               = Enum.Font.GothamMedium,
        Text               = player and player.DisplayName or "...",
        TextColor3         = Theme.Text,
        TextSize           = 12,
        TextXAlignment     = Enum.TextXAlignment.Left,
        TextTruncate       = Enum.TextTruncate.AtEnd,
        Parent             = profileCard,
    })
    local usernameLabel = Utility.Create("TextLabel", {
        AnchorPoint        = Vector2.new(0, 0.5),
        Position           = UDim2.new(0, 54, 0.5, 10),
        Size               = UDim2.new(1, -62, 0, 12),
        BackgroundTransparency = 1,
        Font               = Enum.Font.Gotham,
        Text               = player and ("@" .. player.Name) or "",
        TextColor3         = Theme.Muted,
        TextSize           = 10,
        TextXAlignment     = Enum.TextXAlignment.Left,
        TextTruncate       = Enum.TextTruncate.AtEnd,
        Parent             = profileCard,
    })
    -- registra para tema (feito após reg() ser definido — ver abaixo)
    -- carrega thumbnail do avatar de forma assíncrona
    task.spawn(function()
        if not player then return end
        local ok, url = pcall(function()
            return game:GetService("Players"):GetUserThumbnailAsync(
                player.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size48x48
            )
        end)
        if ok and url then
            avatarImg.Image = url
        end
    end)
    -- ── Lista de abas (deslocada para não cobrir o perfil) ───────────────
    local tabList = Utility.Create("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 10),
        Size = UDim2.new(1, -20, 1, -(PROFILE_H + 10)),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.Stroke,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = sidebar
    })
    Utility.Create("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = tabList
    })

    local pages = Utility.Create("Frame", {
        Name = "Pages",
        Position = UDim2.fromOffset(150, 0),
        Size = UDim2.new(1, -150, 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = body
    })

    Utility.Draggable(main, top)

    closeBtn.MouseEnter:Connect(function() Utility.Tween(closeBtn, {TextColor3 = Theme.White, BackgroundColor3 = Theme.Bad}, 0.12) end)
    closeBtn.MouseLeave:Connect(function() Utility.Tween(closeBtn, {TextColor3 = Theme.Muted, BackgroundColor3 = Theme.Panel2}, 0.12) end)
    closeBtn.MouseButton1Click:Connect(function()
        selfWindow:Destroy()
    end)

    minBtn.MouseEnter:Connect(function() Utility.Tween(minBtn, {TextColor3 = Theme.White, BackgroundColor3 = Theme.StrokeSoft}, 0.12) end)
    minBtn.MouseLeave:Connect(function() Utility.Tween(minBtn, {TextColor3 = Theme.Muted, BackgroundColor3 = Theme.Panel2}, 0.12) end)
    minBtn.MouseButton1Click:Connect(function()
        selfWindow.Open = not selfWindow.Open
        main.Visible = selfWindow.Open
    end)

    selfWindow.Main = main
    selfWindow.Gui = gui
    selfWindow.TabList = tabList
    selfWindow.Pages = pages
    selfWindow._themeName = "Dark"
    selfWindow._refs = {}   -- lista global: {obj, prop, key}

    -- registra um objeto para ser recolorido pelo SetTheme
    local function reg(obj, prop, key)
        table.insert(selfWindow._refs, {obj = obj, prop = prop, key = key})
    end

    -- janela base
    reg(main,     "BackgroundColor3", "Bg")
    reg(top,      "BackgroundColor3", "Panel")
    reg(topFix,   "BackgroundColor3", "Panel")
    reg(topLine,  "BackgroundColor3", "Stroke")
    reg(sidebar,  "BackgroundColor3", "Panel")
    reg(sideFix1, "BackgroundColor3", "Panel")
    reg(sideFix2, "BackgroundColor3", "Panel")
    reg(sideLine, "BackgroundColor3", "Stroke")
    reg(title,    "TextColor3",       "Text")
    reg(subtitle, "TextColor3",       "Muted")
    reg(closeBtn, "BackgroundColor3", "Panel2")
    reg(closeBtn, "TextColor3",       "Muted")
    reg(minBtn,   "BackgroundColor3", "Panel2")
    reg(minBtn,   "TextColor3",       "Muted")

    selfWindow._reg = reg   -- expõe para AddSection / componentes usarem

    -- registra elementos do perfil (reg só existe a partir daqui)
    reg(profileCard,   "BackgroundColor3", "Panel")
    reg(nameLabel,     "TextColor3",       "Text")
    reg(usernameLabel, "TextColor3",       "Muted")

    function selfWindow:SetTheme(name)
        local t = Themes[name]
        if not t then return end
        -- atualiza Theme para novos elementos criados depois
        for k, v in pairs(t) do Theme[k] = v end
        selfWindow._themeName = name
        selfWindow.Accent = t.Accent

        -- recolore tudo registrado (janela + seções + componentes)
        for _, ref in ipairs(selfWindow._refs) do
            if ref.obj and ref.obj.Parent then
                Utility.Tween(ref.obj, {[ref.prop] = t[ref.key]}, 0.18)
            end
        end

        -- abas: botão ativo vs inativo
        for _, tab in ipairs(selfWindow.Tabs) do
            if tab.Button and tab.Button.Parent then
                if tab._Active then
                    Utility.Tween(tab.Button,    {BackgroundColor3 = t.Panel2}, 0.18)
                    Utility.Tween(tab.Label,     {TextColor3 = t.Text}, 0.18)
                    Utility.Tween(tab.Indicator, {BackgroundColor3 = t.Accent}, 0.18)
                else
                    tab.Button.BackgroundTransparency = 1
                    Utility.Tween(tab.Label,     {TextColor3 = t.Muted}, 0.18)
                    Utility.Tween(tab.Indicator, {BackgroundColor3 = t.Accent}, 0.18)
                end
            end
        end
    end

    function selfWindow:GetThemes()
        local list = {}
        for k in pairs(Themes) do table.insert(list, k) end
        table.sort(list)
        return list
    end

    function selfWindow:Destroy()
        for _, c in ipairs(selfWindow.Connections) do
            pcall(function() c:Disconnect() end)
        end
        selfWindow.Connections = {}
        if gui and gui.Parent then
            gui:Destroy()
        end
    end

    table.insert(selfWindow.Connections, UIS.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == selfWindow.ToggleKey then
            selfWindow.Open = not selfWindow.Open
            main.Visible = selfWindow.Open
        end
    end))

    function selfWindow:AddTab(name, icon)
        local tab = {_Active = false}
        local btn = Utility.Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Theme.Panel,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            Parent = tabList
        })
        Utility.Corner(btn, 6)

        local indicator = Utility.Create("Frame", {
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.new(0, 3, 1, -14),
            BackgroundColor3 = selfWindow.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = btn
        })
        Utility.Corner(indicator, 2)

        local iconImage
        local iconAsset = iconId(icon)
        local labelOffset = 14
        if iconAsset then
            iconImage = Utility.Create("ImageLabel", {
                Position = UDim2.fromOffset(14, 9),
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                Image = iconAsset,
                ImageColor3 = Theme.Muted,
                Parent = btn
            })
            labelOffset = 36
        end

        local label = Utility.Create("TextLabel", {
            Position = UDim2.fromOffset(labelOffset, 0),
            Size = UDim2.new(1, -labelOffset - 10, 1, 0),
            BackgroundTransparency = 1,
            Text = name or "Tab",
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Theme.Muted,
            Parent = btn
        })

        local page = Utility.Create("ScrollingFrame", {
            Name = (name or "Tab") .. "_Page",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Stroke,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            Parent = pages
        })
        Utility.Padding(page, 12, 12, 12, 12)
        Utility.Create("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = page
        })

        function tab:Activate()
            local prevTab = selfWindow.CurrentTab

            -- anima saída da aba anterior
            if prevTab and prevTab ~= tab and prevTab.Page.Visible then
                local leaving = prevTab.Page
                Utility.Tween(leaving, {Position = UDim2.new(-0.08, 0, 0, 0)}, 0.18)
                task.delay(0.18, function()
                    if leaving and leaving.Parent then
                        leaving.Visible = false
                        leaving.Position = UDim2.new(0, 0, 0, 0)
                    end
                end)
            end

            for _, t in ipairs(selfWindow.Tabs) do
                t._Active = false
                Utility.Tween(t.Button, {BackgroundTransparency = 1}, 0.12)
                Utility.Tween(t.Label, {TextColor3 = Theme.Muted}, 0.12)
                Utility.Tween(t.Indicator, {BackgroundTransparency = 1}, 0.12)
                if t.Icon then Utility.Tween(t.Icon, {ImageColor3 = Theme.Muted}, 0.12) end
            end

            tab._Active = true
            selfWindow.CurrentTab = tab

            -- posiciona a nova página à direita e faz ela entrar
            page.Position = UDim2.new(0.08, 0, 0, 0)
            page.Visible = true
            Utility.Tween(page, {Position = UDim2.new(0, 0, 0, 0)}, 0.18)

            Utility.Tween(btn, {BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(32, 32, 36)}, 0.12)
            Utility.Tween(label, {TextColor3 = Theme.Text}, 0.12)
            Utility.Tween(indicator, {BackgroundTransparency = 0, BackgroundColor3 = selfWindow.Accent}, 0.12)
            if iconImage then Utility.Tween(iconImage, {ImageColor3 = Theme.Text}, 0.12) end
        end

        btn.MouseEnter:Connect(function()
            if tab._Active then return end
            Utility.Tween(btn, {BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(28, 28, 32)}, 0.12)
            Utility.Tween(label, {TextColor3 = Theme.Text}, 0.12)
            if iconImage then Utility.Tween(iconImage, {ImageColor3 = Theme.Text}, 0.12) end
        end)
        btn.MouseLeave:Connect(function()
            if tab._Active then return end
            Utility.Tween(btn, {BackgroundTransparency = 1}, 0.12)
            Utility.Tween(label, {TextColor3 = Theme.Muted}, 0.12)
            if iconImage then Utility.Tween(iconImage, {ImageColor3 = Theme.Muted}, 0.12) end
        end)
        btn.MouseButton1Click:Connect(function()
            tab:Activate()
        end)

        tab.Button = btn
        tab.Label = label
        tab.Indicator = indicator
        tab.Icon = iconImage
        tab.Page = page

        table.insert(selfWindow.Tabs, tab)
        tab._sections = tab._sections or {}
        if #selfWindow.Tabs == 1 then
            tab:Activate()
        end

        function tab:AddSection(sectionName)
            local section = {}
            local reg = selfWindow._reg  -- atalho local

            local holder = Utility.Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Panel,
                BorderSizePixel = 0,
                Parent = page
            })
            Utility.Corner(holder, 8)
            Utility.Stroke(holder, Theme.StrokeSoft, 1)
            reg(holder, "BackgroundColor3", "Panel")

            local head = Utility.Create("Frame", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundTransparency = 1,
                Parent = holder
            })
            local headTitle = Utility.Create("TextLabel", {
                Position = UDim2.fromOffset(12, 0),
                Size = UDim2.new(1, -24, 1, 0),
                BackgroundTransparency = 1,
                Text = sectionName or "Section",
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Theme.Text,
                Parent = head
            })
            reg(headTitle, "TextColor3", "Text")

            local headLine = Utility.Create("Frame", {
                Position = UDim2.new(0, 0, 1, -1),
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Theme.StrokeSoft,
                BorderSizePixel = 0,
                Parent = head
            })
            reg(headLine, "BackgroundColor3", "StrokeSoft")

            local content = Utility.Create("Frame", {
                Position = UDim2.fromOffset(0, 34),
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = holder
            })
            Utility.Padding(content, 10, 10, 10, 10)
            local list = Utility.Create("UIListLayout", {
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = content
            })

            if not tab._sections then tab._sections = {} end
            table.insert(tab._sections, section)

            local function rowBase(height)
                local row = Utility.Create("Frame", {
                    Size = UDim2.new(1, 0, 0, height or 32),
                    BackgroundTransparency = 1,
                    Parent = content
                })
                return row
            end

            local function labelFor(parent, text, y, h)
                return Utility.Create("TextLabel", {
                    Position = UDim2.fromOffset(0, y or 0),
                    Size = UDim2.new(1, -120, 0, h or 18),
                    BackgroundTransparency = 1,
                    Text = text or "",
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = Theme.Text,
                    Parent = parent
                })
            end

            function section:AddLabel(text)
                local row = rowBase(20)
                local lbl = Utility.Create("TextLabel", {
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Text = text or "",
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = Theme.Muted,
                    Parent = row
                })
                reg(lbl, "TextColor3", "Muted")
                return {Set = function(_, v) lbl.Text = tostring(v) end, Object = row}
            end

            function section:AddParagraph(o)
                o = o or {}
                local titleText = o.Title or o.Name or "Paragraph"
                local bodyText = o.Content or o.Text or ""
                local row = Utility.Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Theme.Panel2,
                    BorderSizePixel = 0,
                    Parent = content
                })
                Utility.Corner(row, 6)
                Utility.Stroke(row, Theme.StrokeSoft, 1)
                Utility.Padding(row, 10, 10, 10, 10)
                reg(row, "BackgroundColor3", "Panel2")
                local tl = Utility.Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 16),
                    BackgroundTransparency = 1,
                    Text = titleText,
                    Font = Enum.Font.GothamBold,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = Theme.Text,
                    Parent = row
                })
                reg(tl, "TextColor3", "Text")
                local bl = Utility.Create("TextLabel", {
                    Position = UDim2.fromOffset(0, 20),
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Text = bodyText,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    TextColor3 = Theme.Muted,
                    Parent = row
                })
                reg(bl, "TextColor3", "Muted")
                return {
                    Set = function(_, t, b) if t then tl.Text = tostring(t) end if b then bl.Text = tostring(b) end end,
                    Object = row
                }
            end

            function section:AddDivider()
                local row = rowBase(9)
                local line = Utility.Create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.new(1, 0, 0, 1),
                    BackgroundColor3 = Theme.StrokeSoft,
                    BorderSizePixel = 0,
                    Parent = row
                })
                reg(line, "BackgroundColor3", "StrokeSoft")
                return {Object = row}
            end

            function section:AddButton(o)
                o = o or {}
                local row = rowBase(34)
                local btn = Utility.Create("TextButton", {
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Theme.Panel2,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Text = o.Name or "Button",
                    Font = Enum.Font.GothamMedium,
                    TextSize = 13,
                    TextColor3 = Theme.Text,
                    Parent = row
                })
                Utility.Corner(btn, 6)
                Utility.Stroke(btn, Theme.StrokeSoft, 1)
                reg(btn, "BackgroundColor3", "Panel2")
                reg(btn, "TextColor3",       "Text")
                btn.MouseEnter:Connect(function() Utility.Tween(btn, {BackgroundColor3 = Theme.Hover or Theme.Panel}, 0.12) end)
                btn.MouseLeave:Connect(function() Utility.Tween(btn, {BackgroundColor3 = Theme.Panel2}, 0.12) end)
                btn.MouseButton1Click:Connect(function()
                    Utility.Tween(btn, {BackgroundColor3 = Theme.Stroke}, 0.06)
                    task.delay(0.1, function()
                        if btn and btn.Parent then Utility.Tween(btn, {BackgroundColor3 = Theme.Panel2}, 0.12) end
                    end)
                    if o.Callback then task.spawn(o.Callback) end
                end)
                return {Object = row, Button = btn}
            end

            function section:AddToggle(o)
                o = o or {}
                local value = o.Default and true or false
                local flag = o.Flag or o.Name
                local row = rowBase(32)
                local lbl = labelFor(row, o.Name or "Toggle")
                reg(lbl, "TextColor3", "Text")

                local box = Utility.Create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(38, 20),
                    BackgroundColor3 = value and selfWindow.Accent or Theme.Panel2,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Text = "",
                    Parent = row
                })
                Utility.Corner(box, 10)
                reg(box, "BackgroundColor3", value and "Accent" or "Panel2")
                local knob = Utility.Create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    BackgroundColor3 = Theme.White,
                    BorderSizePixel = 0,
                    Parent = box
                })
                Utility.Corner(knob, 8)
                reg(knob, "BackgroundColor3", "White")

                local boxRef = selfWindow._refs[#selfWindow._refs] -- ref do box recém registrado

                local function set(v, fire)
                    value = v and true or false
                    if flag then selfWindow.Flags[flag] = value end
                    -- atualiza o key do ref para o SetTheme saber a cor certa
                    if boxRef then boxRef.key = value and "Accent" or "Panel2" end
                    Utility.Tween(box, {BackgroundColor3 = value and selfWindow.Accent or Theme.Panel2}, 0.16)
                    Utility.Tween(knob, {Position = value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)}, 0.16)
                    if fire and o.Callback then task.spawn(o.Callback, value) end
                end

                box.MouseButton1Click:Connect(function() set(not value, true) end)
                if flag then selfWindow.Flags[flag] = value end
                if o.Callback and value then task.spawn(o.Callback, value) end

                return {Set = function(_, v) set(v, true) end, Get = function() return value end, Object = row}
            end

            function section:AddSlider(o)
                o = o or {}
                local min = tonumber(o.Min) or 0
                local max = tonumber(o.Max) or 100
                local value = math.clamp(tonumber(o.Default) or min, min, max)
                local decimals = tonumber(o.Decimals)
                if decimals == nil then decimals = (max - min) % 1 == 0 and 0 or 1 end
                local suffix = o.Suffix or ""
                local flag = o.Flag or o.Name

                local row = rowBase(44)
                local lbl = labelFor(row, o.Name or "Slider", 0, 18)
                reg(lbl, "TextColor3", "Text")
                local valLbl = Utility.Create("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 100, 0, 18),
                    BackgroundTransparency = 1,
                    Text = "",
                    Font = Enum.Font.GothamMedium,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextColor3 = Theme.Muted,
                    Parent = row
                })
                reg(valLbl, "TextColor3", "Muted")

                local bar = Utility.Create("Frame", {
                    Position = UDim2.fromOffset(0, 28),
                    Size = UDim2.new(1, 0, 0, 6),
                    BackgroundColor3 = Theme.Panel2,
                    BorderSizePixel = 0,
                    Parent = row
                })
                Utility.Corner(bar, 3)
                reg(bar, "BackgroundColor3", "Panel2")
                local fill = Utility.Create("Frame", {
                    Size = UDim2.new(0, 0, 1, 0),
                    BackgroundColor3 = selfWindow.Accent,
                    BorderSizePixel = 0,
                    Parent = bar
                })
                Utility.Corner(fill, 3)
                reg(fill, "BackgroundColor3", "Accent")
                local hit = Utility.Create("TextButton", {
                    Size = UDim2.new(1, 0, 1, 12),
                    Position = UDim2.fromOffset(0, -6),
                    BackgroundTransparency = 1,
                    Text = "",
                    Parent = bar
                })

                local function fmt(v)
                    local m = 10 ^ decimals
                    local n = math.floor(v * m + 0.5) / m
                    if decimals <= 0 then
                        return tostring(math.floor(n + 0.5)) .. suffix
                    end
                    return string.format("%." .. decimals .. "f", n) .. suffix
                end

                local function set(v, fire)
                    value = math.clamp(tonumber(v) or min, min, max)
                    local alpha = (max == min) and 0 or ((value - min) / (max - min))
                    fill.Size = UDim2.new(alpha, 0, 1, 0)
                    valLbl.Text = fmt(value)
                    if flag then selfWindow.Flags[flag] = value end
                    if fire and o.Callback then task.spawn(o.Callback, value) end
                end

                local dragging = false
                local function updateFromInput(input)
                    local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
                    local raw = min + (max - min) * rel
                    if decimals <= 0 then raw = math.floor(raw + 0.5) end
                    set(raw, true)
                end

                hit.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        updateFromInput(input)
                    end
                end)
                hit.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)
                table.insert(selfWindow.Connections, UIS.InputChanged:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        updateFromInput(input)
                    end
                end))

                set(value, false)
                return {Set = function(_, v) set(v, true) end, Get = function() return value end, Object = row}
            end

            function section:AddDropdown(o)
                o = o or {}
                local options = o.Options or o.Values or {}
                local value = o.Default or options[1]
                local flag = o.Flag or o.Name
                local open = false

                local row = Utility.Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 58),
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Parent = content
                })
                local lbl = labelFor(row, o.Name or "Dropdown", 0, 18)
                reg(lbl, "TextColor3", "Text")

                local box = Utility.Create("TextButton", {
                    Position = UDim2.fromOffset(0, 22),
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundColor3 = Theme.Panel2,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Text = "",
                    Parent = row
                })
                Utility.Corner(box, 6)
                Utility.Stroke(box, Theme.StrokeSoft, 1)
                reg(box, "BackgroundColor3", "Panel2")
                local current = Utility.Create("TextLabel", {
                    Position = UDim2.fromOffset(10, 0),
                    Size = UDim2.new(1, -36, 1, 0),
                    BackgroundTransparency = 1,
                    Text = tostring(value or ""),
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = Theme.Text,
                    Parent = box
                })
                reg(current, "TextColor3", "Text")
                local arrow = Utility.Create("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -10, 0, 0),
                    Size = UDim2.new(0, 16, 1, 0),
                    BackgroundTransparency = 1,
                    Text = "v",
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    TextColor3 = Theme.Muted,
                    Parent = box
                })
                reg(arrow, "TextColor3", "Muted")

                local listHolder = Utility.Create("Frame", {
                    Position = UDim2.fromOffset(0, 56),
                    Size = UDim2.new(1, 0, 0, 0),
                    BackgroundColor3 = Theme.Panel2,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Parent = row
                })
                Utility.Corner(listHolder, 6)
                Utility.Stroke(listHolder, Theme.StrokeSoft, 1)
                reg(listHolder, "BackgroundColor3", "Panel2")
                local optionList = Utility.Create("ScrollingFrame", {
                    Position = UDim2.fromOffset(4, 4),
                    Size = UDim2.new(1, -8, 1, -8),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ScrollBarThickness = 2,
                    ScrollBarImageColor3 = Theme.Stroke,
                    CanvasSize = UDim2.new(0, 0, 0, 0),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    Parent = listHolder
                })
                Utility.Create("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = optionList})

                local function refresh()
                    for _, c in ipairs(optionList:GetChildren()) do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    for _, opt in ipairs(options) do
                        local b = Utility.Create("TextButton", {
                            Size = UDim2.new(1, 0, 0, 26),
                            BackgroundColor3 = (opt == value) and Theme.AccentSoft or Theme.Panel2,
                            BorderSizePixel = 0,
                            AutoButtonColor = false,
                            Text = tostring(opt),
                            Font = Enum.Font.Gotham,
                            TextSize = 12,
                            TextColor3 = (opt == value) and Theme.Text or Theme.Muted,
                            Parent = optionList
                        })
                        Utility.Corner(b, 5)
                        b.MouseEnter:Connect(function()
                            if opt ~= value then Utility.Tween(b, {BackgroundColor3 = Theme.Stroke}, 0.1) end
                        end)
                        b.MouseLeave:Connect(function()
                            if opt ~= value then Utility.Tween(b, {BackgroundColor3 = Theme.Panel2}, 0.1) end
                        end)
                        b.MouseButton1Click:Connect(function()
                            value = opt
                            current.Text = tostring(opt)
                            if flag then selfWindow.Flags[flag] = value end
                            if o.Callback then task.spawn(o.Callback, value) end
                            open = false
                            arrow.Text = "v"
                            Utility.Tween(row, {Size = UDim2.new(1, 0, 0, 58)}, 0.16)
                            Utility.Tween(listHolder, {Size = UDim2.new(1, 0, 0, 0)}, 0.16)
                            refresh()
                        end)
                    end
                end

                local function setOpen(v)
                    open = v
                    arrow.Text = open and "^" or "v"
                    local h = math.min(#options, 5) * 30 + 8
                    Utility.Tween(row, {Size = UDim2.new(1, 0, 0, open and (62 + h) or 58)}, 0.16)
                    Utility.Tween(listHolder, {Size = UDim2.new(1, 0, 0, open and h or 0)}, 0.16)
                end

                box.MouseButton1Click:Connect(function() setOpen(not open) end)
                refresh()
                if flag then selfWindow.Flags[flag] = value end

                return {
                    Set = function(_, v)
                        value = v
                        current.Text = tostring(v)
                        if flag then selfWindow.Flags[flag] = value end
                        if o.Callback then task.spawn(o.Callback, value) end
                        refresh()
                    end,
                    Refresh = function(_, newOpts)
                        options = newOpts or {}
                        refresh()
                    end,
                    Get = function() return value end,
                    Object = row
                }
            end
            -- ── AddKeybind ───────────────────────────────────────────────────────
            function section:AddKeybind(o)
                o = o or {}
                local key       = o.Default or Enum.KeyCode.Unknown
                local flag      = o.Flag or o.Name
                local listening = false

                local row = Utility.Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundTransparency = 1,
                    Parent = content
                })
                local kblbl = labelFor(row, o.Name or "Keybind")
                reg(kblbl, "TextColor3", "Text")

                local keyBtn = Utility.Create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(84, 24),
                    BackgroundColor3 = Theme.Panel2,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Font = Enum.Font.Code,
                    Text = key.Name or "None",
                    TextColor3 = Theme.Muted,
                    TextSize = 12,
                    Parent = row
                })
                Utility.Corner(keyBtn, 5)
                Utility.Stroke(keyBtn, Theme.StrokeSoft, 1)
                reg(keyBtn, "BackgroundColor3", "Panel2")
                reg(keyBtn, "TextColor3",       "Muted")

                keyBtn.MouseButton1Click:Connect(function()
                    listening = true
                    keyBtn.Text = "..."
                    Utility.Tween(keyBtn, {TextColor3 = selfWindow.Accent}, 0.12)
                end)

                table.insert(selfWindow.Connections, UIS.InputBegan:Connect(function(input, gpe)
                    if listening then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            key = input.KeyCode
                            keyBtn.Text = key.Name
                            Utility.Tween(keyBtn, {TextColor3 = Theme.Muted}, 0.12)
                            listening = false
                            if flag then selfWindow.Flags[flag] = key end
                        end
                        return
                    end
                    if not gpe and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == key then
                        if o.Callback then task.spawn(o.Callback, key) end
                    end
                end))

                if flag then selfWindow.Flags[flag] = key end
                return {Get = function() return key end, Object = row}
            end

            -- ── AddColorPicker ───────────────────────────────────────────────────
            function section:AddColorPicker(o)
                o = o or {}
                local value  = o.Default or Color3.fromRGB(255, 255, 255)
                local flag   = o.Flag or o.Name
                local open   = false

                local row = Utility.Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Parent = content
                })
                local cplbl = labelFor(row, o.Name or "Color")
                reg(cplbl, "TextColor3", "Text")

                local swatch = Utility.Create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(28, 20),
                    BackgroundColor3 = value,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Text = "",
                    Parent = row
                })
                Utility.Corner(swatch, 4)
                Utility.Stroke(swatch, Theme.StrokeSoft, 1)

                local panel = Utility.Create("Frame", {
                    Position = UDim2.fromOffset(0, 32),
                    Size = UDim2.new(1, 0, 0, 100),
                    BackgroundColor3 = Theme.Panel2,
                    BorderSizePixel = 0,
                    Parent = row
                })
                Utility.Corner(panel, 6)
                Utility.Stroke(panel, Theme.StrokeSoft, 1)
                Utility.Padding(panel, 8, 8, 8, 8)
                reg(panel, "BackgroundColor3", "Panel2")

                -- Gradient SV (saturation/value)
                local svBox = Utility.Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 56),
                    BackgroundColor3 = Color3.fromHSV(Color3.toHSV(value)),
                    BorderSizePixel = 0,
                    Parent = panel
                })
                Utility.Corner(svBox, 4)
                -- branco para transparente da esquerda para direita
                local grW = Instance.new("UIGradient")
                grW.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Color3.new(1,1,1)), ColorSequenceKeypoint.new(1, Color3.new(1,1,1))}
                grW.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0,0), NumberSequenceKeypoint.new(1,1)}
                grW.Rotation = 0; grW.Parent = svBox
                local grB = Instance.new("UIGradient")
                grB.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Color3.new(0,0,0)), ColorSequenceKeypoint.new(1, Color3.new(0,0,0))}
                grB.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(1,0)}
                grB.Rotation = 90; grB.Parent = Utility.Create("Frame", {Size = UDim2.fromScale(1,1), BackgroundTransparency = 0, BorderSizePixel = 0, Parent = svBox})

                local svKnob = Utility.Create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Size = UDim2.fromOffset(10, 10),
                    BackgroundColor3 = Color3.new(1,1,1),
                    BorderSizePixel = 0,
                    ZIndex = 3,
                    Parent = svBox
                })
                Utility.Corner(svKnob, 5)

                -- Hue slider
                local hueBar = Utility.Create("Frame", {
                    Position = UDim2.fromOffset(0, 64),
                    Size = UDim2.new(1, 0, 0, 10),
                    BackgroundColor3 = Color3.new(1,1,1),
                    BorderSizePixel = 0,
                    Parent = panel
                })
                Utility.Corner(hueBar, 4)
                local hueGrad = Instance.new("UIGradient")
                hueGrad.Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0,    Color3.fromHSV(0,1,1)),
                    ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17,1,1)),
                    ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33,1,1)),
                    ColorSequenceKeypoint.new(0.5,  Color3.fromHSV(0.5,1,1)),
                    ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67,1,1)),
                    ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83,1,1)),
                    ColorSequenceKeypoint.new(1,    Color3.fromHSV(1,1,1)),
                }
                hueGrad.Parent = hueBar
                local hueKnob = Utility.Create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.fromOffset(8, 14),
                    BackgroundColor3 = Color3.new(1,1,1),
                    BorderSizePixel = 0,
                    ZIndex = 3,
                    Parent = hueBar
                })
                Utility.Corner(hueKnob, 3)
                Utility.Stroke(hueKnob, Theme.Stroke, 1)

                local h, s, v2 = Color3.toHSV(value)

                local function updateColor(fire)
                    local c = Color3.fromHSV(h, s, v2)
                    value = c
                    swatch.BackgroundColor3 = c
                    svBox.BackgroundColor3  = Color3.fromHSV(h, 1, 1)
                    if flag then selfWindow.Flags[flag] = c end
                    if fire and o.Callback then task.spawn(o.Callback, c) end
                end

                -- interação SV
                local svDrag = false
                local function svFromInput(input)
                    local rx = math.clamp((input.Position.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
                    local ry = math.clamp((input.Position.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
                    s = rx; v2 = 1 - ry
                    svKnob.Position = UDim2.new(rx, 0, ry, 0)
                    updateColor(true)
                end
                svBox.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        svDrag = true; svFromInput(input)
                    end
                end)
                svBox.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then svDrag = false end
                end)

                -- interação Hue
                local hueDrag = false
                local function hueFromInput(input)
                    h = math.clamp((input.Position.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 1)
                    hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
                    updateColor(true)
                end
                hueBar.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        hueDrag = true; hueFromInput(input)
                    end
                end)
                hueBar.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then hueDrag = false end
                end)

                table.insert(selfWindow.Connections, UIS.InputChanged:Connect(function(input)
                    if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
                    if svDrag  then svFromInput(input) end
                    if hueDrag then hueFromInput(input) end
                end))

                -- toggle painel
                swatch.MouseButton1Click:Connect(function()
                    open = not open
                    Utility.Tween(row, {Size = UDim2.new(1, 0, 0, open and 136 or 28)}, 0.14)
                end)

                -- posição inicial dos knobs
                svKnob.Position = UDim2.new(s, 0, 1 - v2, 0)
                hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
                updateColor(false)

                if flag then selfWindow.Flags[flag] = value end
                return {
                    Set = function(_, c)
                        value = c
                        h, s, v2 = Color3.toHSV(c)
                        svKnob.Position = UDim2.new(s, 0, 1 - v2, 0)
                        hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
                        updateColor(false)
                    end,
                    Get = function() return value end,
                    Object = row
                }
            end

            return section
        end

        return tab
    end

    function selfWindow:Notify(o)
        o = o or {}
        local titleText = o.Title or "Notification"
        local content = o.Content or o.Text or ""
        local duration = tonumber(o.Duration) or 3

        local holder = selfWindow._NotifyHolder
        if not holder or not holder.Parent then
            holder = Utility.Create("Frame", {
                Name = "Notifications",
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(1, -16, 1, -16),
                Size = UDim2.new(0, 280, 1, -32),
                BackgroundTransparency = 1,
                Parent = gui
            })
            Utility.Create("UIListLayout", {
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Bottom,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                Parent = holder
            })
            selfWindow._NotifyHolder = holder
        end

        local card = Utility.Create("Frame", {
            Size = UDim2.new(0, 280, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            Parent = holder
        })
        Utility.Corner(card, 8)
        Utility.Stroke(card, Theme.Stroke, 1)

        local accent = Utility.Create("Frame", {
            Size = UDim2.new(0, 3, 1, 0),
            BackgroundColor3 = selfWindow.Accent,
            BorderSizePixel = 0,
            Parent = card
        })
        Utility.Corner(accent, 2)

        local pad = Utility.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = card
        })
        Utility.Padding(pad, 10, 10, 14, 10)
        Utility.Create("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = pad})

        Utility.Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            Text = titleText,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Theme.Text,
            Parent = pad
        })
        Utility.Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            TextWrapped = true,
            Text = content,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextColor3 = Theme.Muted,
            Parent = pad
        })

        card.BackgroundTransparency = 1
        Utility.Tween(card, {BackgroundTransparency = 0}, 0.18)

        task.spawn(function()
            task.wait(duration)
            if card and card.Parent then
                Utility.Tween(card, {BackgroundTransparency = 1}, 0.2)
                task.wait(0.25)
                if card and card.Parent then card:Destroy() end
            end
        end)
    end

    return selfWindow
end

return Lunar
