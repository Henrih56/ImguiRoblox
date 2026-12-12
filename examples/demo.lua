-- Demo de uso da Lunar UI
-- Coloque Lunar.lua no mesmo lugar ou carregue via loadstring.

local Lunar = loadstring(readfile("Lunar.lua"))() -- ajuste para seu executor

local Window = Lunar:CreateWindow({
    Title = "Lunar",
    Subtitle = "build 0.1",
    Size = UDim2.fromOffset(640, 440),
    Keybind = Enum.KeyCode.RightShift,
})

local Combat = Window:AddTab("Combat", "cross")
local Visual = Window:AddTab("Visuals", "eye")
local Player = Window:AddTab("Player", "user")
local Settings = Window:AddTab("Settings", "gear")

-- Combat
local Aim = Combat:AddSection("Aimbot")
Aim:AddToggle("Enabled", { Default = false, Flag = "aim_enabled" }, function(on)
    -- seu código aqui
end)
Aim:AddSlider("Smoothness", { Min = 1, Max = 100, Default = 35, Suffix = "%", Flag = "aim_smooth" })
Aim:AddSlider("FOV", { Min = 10, Max = 360, Default = 120, Suffix = "°", Flag = "aim_fov" })
Aim:AddDropdown("Target bone", { Options = {"Head", "UpperTorso", "HumanoidRootPart"}, Default = "Head", Flag = "aim_bone" })
Aim:AddKeybind("Aim key", { Default = Enum.KeyCode.E, Mode = "Hold", Flag = "aim_key" })

local Trigger = Combat:AddSection("Trigger")
Trigger:AddToggle("Triggerbot", { Default = false, Flag = "trigger_enabled" })
Trigger:AddSlider("Delay", { Min = 0, Max = 500, Default = 50, Suffix = "ms", Flag = "trigger_delay" })

-- Visuals
local Esp = Visual:AddSection("ESP")
Esp:AddToggle("Box", { Default = true, Flag = "esp_box" })
Esp:AddToggle("Name", { Default = true, Flag = "esp_name" })
Esp:AddToggle("Health", { Default = false, Flag = "esp_health" })
Esp:AddColorPicker("Enemy color", { Default = Color3.fromRGB(255, 92, 92), Flag = "esp_enemy" })
Esp:AddColorPicker("Team color", { Default = Color3.fromRGB(120, 220, 140), Flag = "esp_team" })

local World = Visual:AddSection("World")
World:AddSlider("Field of view", { Min = 70, Max = 120, Default = 70, Flag = "world_fov" }, function(v)
    workspace.CurrentCamera.FieldOfView = v
end)
World:AddToggle("Fullbright", { Default = false, Flag = "fullbright" }, function(on)
    local l = game:GetService("Lighting")
    if on then
        l.Brightness = 2
        l.ClockTime = 14
        l.FogEnd = 100000
        l.GlobalShadows = false
    else
        l.Brightness = 1
        l.ClockTime = 14
        l.FogEnd = 100000
        l.GlobalShadows = true
    end
end)

-- Player
local Move = Player:AddSection("Movement")
Move:AddSlider("WalkSpeed", { Min = 16, Max = 250, Default = 16, Flag = "walkspeed" }, function(v)
    local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v end
end)
Move:AddSlider("JumpPower", { Min = 50, Max = 300, Default = 50, Flag = "jumppower" }, function(v)
    local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.UseJumpPower = true; hum.JumpPower = v end
end)
Move:AddButton("Reset character", function()
    local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.Health = 0 end
end)

-- Settings
local Cfg = Settings:AddSection("Config")
Cfg:AddLabel("Flags são salvas em Lunar.Flags")
Cfg:AddKeybind("Toggle UI", { Default = Enum.KeyCode.RightShift, Mode = "Toggle" }, function()
    -- a keybind da janela já faz o toggle; este é só exemplo de bind
end)
Cfg:AddButton("Unload UI", function()
    Lunar:Unload()
end)

Window:Notify("Lunar", "UI carregada. RightShift para toggle.", 4)
