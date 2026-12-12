local Lunar = loadstring(game:HttpGet("https://raw.githubusercontent.com/Henrih56/ImguiRoblox/main/Lunar.lua"))()

local win = Lunar:CreateWindow({
    Title    = "Meu Script",
    Subtitle = "v1.0",
    Keybind  = Enum.KeyCode.RightShift,
})

-- ── Abas ─────────────────────────────────────────────────────────────────────
local mainTab = win:AddTab("Main")
local miscTab = win:AddTab("Misc")

-- ── Main ─────────────────────────────────────────────────────────────────────
local geral = mainTab:AddSection("Geral")

geral:AddToggle({
    Name     = "Exemplo Toggle",
    Default  = false,
    Flag     = "exemplo",
    Callback = function(v)
        print("toggle:", v)
    end
})

geral:AddSlider({
    Name     = "WalkSpeed",
    Min      = 16,
    Max      = 200,
    Default  = 16,
    Suffix   = " ws",
    Flag     = "walkspeed",
    Callback = function(v)
        local char = game.Players.LocalPlayer.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v end
    end
})

geral:AddSlider({
    Name     = "JumpPower",
    Min      = 50,
    Max      = 300,
    Default  = 50,
    Suffix   = " jp",
    Flag     = "jumppower",
    Callback = function(v)
        local char = game.Players.LocalPlayer.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = v end
    end
})

-- ── Misc ─────────────────────────────────────────────────────────────────────
local ui = miscTab:AddSection("Interface")

ui:AddDropdown({
    Name     = "Tema",
    Options  = win:GetThemes(),
    Default  = "Dark",
    Callback = function(tema)
        win:SetTheme(tema)
    end
})

ui:AddKeybind({
    Name    = "Toggle UI",
    Default = Enum.KeyCode.RightShift,
})

ui:AddButton({
    Name     = "Destruir GUI",
    Callback = function()
        win:Destroy()
    end
})

-- ── Notificação de boas-vindas ────────────────────────────────────────────────
win:Notify({ Title = "Carregado!", Content = "RightShift para abrir/fechar", Duration = 3 })
