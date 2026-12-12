--[[
    Lunar UI
    Single-file modern Roblox interface library (Drawing-based)
    Usage:
        local Lunar = loadstring(game:HttpGet("URL"))()
        local win = Lunar:CreateWindow({ Title = "My Script" })
        local tab = win:AddTab("Main")
        local sec = tab:AddSection("Player")
        sec:AddToggle("God Mode", false, function(v) end)
        win:Load()
]]

local Lunar = {}
Lunar.__index = Lunar

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- utility ---------------------------------------------------------
local Utility = {}

function Utility:Clamp(v, min, max)
    if v < min then return min end
    if v > max then return max end
    return v
end

function Utility:Lerp(a, b, t)
    return a + (b - a) * t
end

function Utility:Round(v, decimals)
    local m = 10 ^ (decimals or 0)
    return math.floor(v * m + 0.5) / m
end

function Utility:Copy(t)
    local c = {}
    for k, v in pairs(t) do c[k] = v end
    return c
end

function Utility:Create(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            pcall(function() inst[k] = v end)
        end
    end
    if props and props.Parent then
        inst.Parent = props.Parent
    end
    return inst
end

function Utility:Corner(parent, radius)
    return self:Create("UICorner", { CornerRadius = UDim.new(0, radius or 6), Parent = parent })
end

function Utility:Stroke(parent, color, thickness, transparency)
    return self:Create("UIStroke", {
        Color = color or Color3.fromRGB(60, 60, 70),
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent
    })
end

function Utility:Padding(parent, l, t, r, b)
    return self:Create("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0),
        PaddingTop = UDim.new(0, t or 0),
        PaddingRight = UDim.new(0, r or 0),
        PaddingBottom = UDim.new(0, b or 0),
        Parent = parent
    })
end

function Utility:Tween(inst, props, time, style, dir)
    local info = TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
    local tw = TweenService:Create(inst, info, props)
    tw:Play()
    return tw
end

function Utility:MakeDraggable(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- theme -----------------------------------------------------------
local Theme = {
    Background = Color3.fromRGB(14, 14, 17),
    Topbar     = Color3.fromRGB(18, 18, 22),
    Sidebar    = Color3.fromRGB(16, 16, 20),
    Section    = Color3.fromRGB(20, 20, 25),
    Card       = Color3.fromRGB(24, 24, 30),
    CardHover  = Color3.fromRGB(30, 30, 38),
    Stroke     = Color3.fromRGB(42, 42, 52),
    StrokeSoft = Color3.fromRGB(32, 32, 40),
    Accent     = Color3.fromRGB(110, 140, 255),
    AccentDim  = Color3.fromRGB(70, 90, 170),
    Text       = Color3.fromRGB(235, 235, 240),
    TextDim    = Color3.fromRGB(140, 140, 152),
    TextDark   = Color3.fromRGB(90, 90, 100),
    Success    = Color3.fromRGB(90, 200, 140),
    Danger     = Color3.fromRGB(220, 90, 90),
    White      = Color3.fromRGB(255, 255, 255),
}

-- window ----------------------------------------------------------
function Lunar:CreateWindow(opts)
    opts = opts or {}
    local selfWindow = setmetatable({}, Lunar)

    selfWindow.Title = opts.Title or "Lunar"
    selfWindow.Subtitle = opts.Subtitle or "interface"
    selfWindow.Size = opts.Size or UDim2.fromOffset(640, 420)
    selfWindow.Theme = Utility:Copy(Theme)
    if opts.Accent then selfWindow.Theme.Accent = opts.Accent end
    selfWindow.Accent = selfWindow.Theme.Accent
    selfWindow.Tabs = {}
    selfWindow.ActiveTab = nil
    selfWindow.Flags = {}
    selfWindow.Config = { Enabled = opts.Config ~= false, File = opts.ConfigFile or (selfWindow.Title .. "_config") }
    selfWindow.Visible = true
    selfWindow.Connections = {}

    -- screen gui
    local gui = Utility:Create("ScreenGui", {
        Name = "LunarUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    })
    local ok = pcall(function() gui.Parent = CoreGui end)
    if not ok then gui.Parent = player:WaitForChild("PlayerGui") end
    selfWindow.Gui = gui

    -- notification holder
    local notifyHolder = Utility:Create("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.fromOffset(280, 400),
        BackgroundTransparency = 1,
        Parent = gui
    })
    Utility:Create("UIListLayout", {
        Parent = notifyHolder,
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 8)
    })

    -- shadow
    local shadow = Utility:Create("ImageLabel", {
        Name = "Shadow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 4),
        Size = UDim2.new(0, selfWindow.Size.X.Offset + 40, 0, selfWindow.Size.Y.Offset + 40),
        BackgroundTransparency = 1,
        Image = "rbxassetid://6015897843",
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = 0.45,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        Parent = gui
    })

    -- main window
    local main = Utility:Create("Frame", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = selfWindow.Size,
        BackgroundColor3 = selfWindow.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = gui
    })
    Utility:Corner(main, 10)
    Utility:Stroke(main, selfWindow.Theme.Stroke, 1)

    -- keep shadow synced
    main:GetPropertyChangedSignal("Position"):Connect(function()
        shadow.Position = UDim2.new(main.Position.X.Scale, main.Position.X.Offset, main.Position.Y.Scale, main.Position.Y.Offset + 4)
    end)
    main:GetPropertyChangedSignal("Size"):Connect(function()
        shadow.Size = UDim2.new(0, main.AbsoluteSize.X + 40, 0, main.AbsoluteSize.Y + 40)
    end)

    -- topbar
    local topbar = Utility:Create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = selfWindow.Theme.Topbar,
        BorderSizePixel = 0,
        Parent = main
    })
    Utility:Corner(topbar, 10)
    -- cover bottom corners of topbar
    Utility:Create("Frame", {
        Name = "Cover",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 10),
        BackgroundColor3 = selfWindow.Theme.Topbar,
        BorderSizePixel = 0,
        Parent = topbar
    })

    local titleWrap = Utility:Create("Frame", {
        Name = "TitleWrap",
        Position = UDim2.new(0, 14, 0, 0),
        Size = UDim2.new(1, -120, 1, 0),
        BackgroundTransparency = 1,
        Parent = topbar
    })
    Utility:Create("UIListLayout", {
        Parent = titleWrap,
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8)
    })

    local titleAccent = Utility:Create("TextLabel", {
        Name = "Dot",
        Size = UDim2.fromOffset(8, 8),
        BackgroundColor3 = selfWindow.Theme.Accent,
        Text = "",
        Parent = titleWrap
    })
    Utility:Corner(titleAccent, 4)

    local titleLabel = Utility:Create("TextLabel", {
        Name = "Title",
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 20),
        BackgroundTransparency = 1,
        Text = selfWindow.Title,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = selfWindow.Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = titleWrap
    })

    local subtitleLabel = Utility:Create("TextLabel", {
        Name = "Subtitle",
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 20),
        BackgroundTransparency = 1,
        Text = selfWindow.Subtitle,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = selfWindow.Theme.TextDim,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = titleWrap
    })

    -- window controls
    local controls = Utility:Create("Frame", {
        Name = "Controls",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(60, 24),
        BackgroundTransparency = 1,
        Parent = topbar
    })
    Utility:Create("UIListLayout", {
        Parent = controls,
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6)
    })

    local function makeControl(text, hoverColor, cb)
        local btn = Utility:Create("TextButton", {
            Size = UDim2.fromOffset(24, 24),
            BackgroundColor3 = Color3.fromRGB(28, 28, 34),
            Text = text,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = selfWindow.Theme.TextDim,
            AutoButtonColor = false,
            Parent = controls
        })
        Utility:Corner(btn, 6)
        Utility:Stroke(btn, selfWindow.Theme.StrokeSoft, 1)
        btn.MouseEnter:Connect(function()
            Utility:Tween(btn, {BackgroundColor3 = hoverColor, TextColor3 = selfWindow.Theme.White}, 0.15)
        end)
        btn.MouseLeave:Connect(function()
            Utility:Tween(btn, {BackgroundColor3 = Color3.fromRGB(28, 28, 34), TextColor3 = selfWindow.Theme.TextDim}, 0.15)
        end)
        btn.MouseButton1Click:Connect(cb)
        return btn
    end

    local minimizeBtn = makeControl("-", Color3.fromRGB(50, 50, 60), function()
        selfWindow:Minimize()
    end)
    local closeBtn = makeControl("×", Color3.fromRGB(170, 60, 60), function()
        selfWindow:Close()
    end)

    -- accent line
    local accentLine = Utility:Create("Frame", {
        Name = "AccentLine",
        Position = UDim2.new(0, 0, 0, 44),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = selfWindow.Theme.Accent,
        BorderSizePixel = 0,
        Parent = main
    })
    local accentGrad = Utility:Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, selfWindow.Theme.Accent),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(160, 120, 255)),
            ColorSequenceKeypoint.new(1, selfWindow.Theme.Accent)
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.6),
            NumberSequenceKeypoint.new(0.2, 0),
            NumberSequenceKeypoint.new(0.8, 0),
            NumberSequenceKeypoint.new(1, 0.6)
        }),
        Parent = accentLine
    })

    -- body
    local body = Utility:Create("Frame", {
        Name = "Body",
        Position = UDim2.new(0, 0, 0, 45),
        Size = UDim2.new(1, 0, 1, -45),
        BackgroundTransparency = 1,
        Parent = main
    })

    -- sidebar
    local sidebar = Utility:Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 150, 1, 0),
        BackgroundColor3 = selfWindow.Theme.Sidebar,
        BorderSizePixel = 0,
        Parent = body
    })
    Utility:Create("Frame", {
        Name = "Divider",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = selfWindow.Theme.StrokeSoft,
        BorderSizePixel = 0,
        Parent = sidebar
    })

    local tabList = Utility:Create("ScrollingFrame", {
        Name = "TabList",
        Position = UDim2.new(0, 8, 0, 10),
        Size = UDim2.new(1, -16, 1, -50),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = selfWindow.Theme.Stroke,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = sidebar
    })
    Utility:Create("UIListLayout", {
        Parent = tabList,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4)
    })

    local sidebarFooter = Utility:Create("TextLabel", {
        Name = "Footer",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 12, 1, -10),
        Size = UDim2.new(1, -24, 0, 20),
        BackgroundTransparency = 1,
        Text = "v1.0",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = selfWindow.Theme.TextDark,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = sidebar
    })

    -- pages
    local pages = Utility:Create("Frame", {
        Name = "Pages",
        Position = UDim2.new(0, 150, 0, 0),
        Size = UDim2.new(1, -150, 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = body
    })

    Utility:MakeDraggable(topbar, main)

    -- notify function
    function selfWindow:Notify(opts)
        opts = opts or {}
        local title = opts.Title or "Notice"
        local msg = opts.Message or opts.Text or ""
        local duration = opts.Duration or 3
        local accent = opts.Color or selfWindow.Theme.Accent

        local card = Utility:Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = selfWindow.Theme.Card,
            BorderSizePixel = 0,
            Parent = notifyHolder
        })
        Utility:Corner(card, 8)
        local stroke = Utility:Stroke(card, selfWindow.Theme.Stroke, 1)

        local bar = Utility:Create("Frame", {
            Size = UDim2.new(0, 3, 1, -12),
            Position = UDim2.new(0, 6, 0, 6),
            BackgroundColor3 = accent,
            BorderSizePixel = 0,
            Parent = card
        })
        Utility:Corner(bar, 2)

        local content = Utility:Create("Frame", {
            Size = UDim2.new(1, -24, 0, 0),
            Position = UDim2.new(0, 16, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = card
        })
        Utility:Padding(content, 0, 10, 10, 10)
        Utility:Create("UIListLayout", { Parent = content, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) })

        Utility:Create("TextLabel", {
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            Text = title,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextColor3 = selfWindow.Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = content
        })
        if msg ~= "" then
            Utility:Create("TextLabel", {
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = msg,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextColor3 = selfWindow.Theme.TextDim,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                Parent = content
            })
        end

        card.BackgroundTransparency = 1
        stroke.Transparency = 1
        Utility:Tween(card, {BackgroundTransparency = 0}, 0.2)
        Utility:Tween(stroke, {Transparency = 0}, 0.2)

        task.delay(duration, function()
            Utility:Tween(card, {BackgroundTransparency = 1}, 0.25)
            Utility:Tween(stroke, {Transparency = 1}, 0.25)
            for _, d in ipairs(card:GetDescendants()) do
                if d:IsA("TextLabel") then Utility:Tween(d, {TextTransparency = 1}, 0.25) end
                if d:IsA("Frame") and d ~= card then Utility:Tween(d, {BackgroundTransparency = 1}, 0.25) end
            end
            task.wait(0.3)
            if card and card.Parent then card:Destroy() end
        end)
    end
