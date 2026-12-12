# Lunar UI

Biblioteca de interface para Roblox (Lua/Luau), estilo painel moderno escuro. Foco em uso prático: janela arrastável, abas, seções e controles comuns para client-side scripts.

## Estrutura

```
ImguiRoblox/
  Lunar.lua          -- arquivo único (recomendado para executors)
  src/
    init.lua         -- loader modular
    Utility.lua
    Theme.lua
    Window.lua
  examples/
    demo.lua
```

## Uso rápido (arquivo único)

```lua
-- cole o conteúdo de Lunar.lua no executor ou carregue como ModuleScript
local Lunar = loadstring(game:HttpGet("URL_DO_SEU_HOST/Lunar.lua"))() -- ou require

local Window = Lunar:CreateWindow({
    Title = "Lunar",
    Subtitle = "client panel",
    Size = UDim2.fromOffset(620, 420),
    Keybind = Enum.KeyCode.RightShift, -- toggle da UI
})

local Main = Window:AddTab("Main", "home")
local Visuals = Window:AddTab("Visuals", "eye")
local Misc = Window:AddTab("Misc", "sliders")

local Aim = Main:AddSection("Aim")
Aim:AddToggle("Enabled", { Default = false, Flag = "aim_enabled" }, function(v)
    print("aim:", v)
end)
Aim:AddSlider("FOV", { Min = 10, Max = 300, Default = 90, Suffix = "°", Flag = "aim_fov" }, function(v)
    print("fov:", v)
end)
Aim:AddDropdown("Bone", { Options = {"Head","HumanoidRootPart","Random"}, Default = "Head", Flag = "aim_bone" }, function(v)
    print("bone:", v)
end)

local Move = Main:AddSection("Movement")
Move:AddSlider("WalkSpeed", { Min = 16, Max = 200, Default = 16, Flag = "walkspeed" }, function(v)
    local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v end
end)
Move:AddKeybind("Fly key", { Default = Enum.KeyCode.F, Flag = "fly_key" }, function(key)
    print("fly key:", key.Name)
end)
Move:AddButton("Reset speed", function()
    local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = 16 end
end)

local Esp = Visuals:AddSection("ESP")
Esp:AddToggle("Boxes", { Default = true, Flag = "esp_boxes" }, function(v) end)
Esp:AddToggle("Names", { Default = true, Flag = "esp_names" }, function(v) end)
Esp:AddColorPicker("Box color", { Default = Color3.fromRGB(255, 90, 90), Flag = "esp_color" }, function(c) end)

local Ui = Misc:AddSection("Interface")
Ui:AddKeybind("Toggle UI", { Default = Enum.KeyCode.RightShift, Mode = "Toggle" }, function() end)
Ui:AddButton("Destroy UI", function() Window:Destroy() end)

Window:Notify("Lunar loaded", "RightShift para abrir/fechar", 3)

-- leitura de flags
print(Lunar.Flags.aim_fov)
```

## API

- `Lunar:CreateWindow({ Title, Subtitle, Size, Position, Keybind, Theme }) -> Window`
- `Window:AddTab(name, icon?) -> Tab`
- `Window:SetTab(name)`
- `Window:Notify(title, text, duration?)`
- `Window:Destroy()`
- `Tab:AddSection(title) -> Section`
- `Section:AddToggle(text, { Default, Flag, Callback }, callback?)`
- `Section:AddSlider(text, { Min, Max, Default, Step, Suffix, Flag }, callback?)`
- `Section:AddDropdown(text, { Options, Default, Flag }, callback?)`
- `Section:AddKeybind(text, { Default, Mode = "Toggle"|"Hold", Flag }, callback?)`
- `Section:AddButton(text, callback)`
- `Section:AddColorPicker(text, { Default, Flag }, callback?)`
- `Section:AddLabel(text)`

Flags ficam em `Lunar.Flags[flag]`. `Lunar:Unload()` remove a UI.

## Notas

- Projetado para executors Roblox (CoreGui/gethui). Sem dependências externas.
- Paleta neutra (grafite/âmbar), cantos suaves, sem gradientes neon "de IA".
- O ícone é texto curto (ex: "home", "eye") para evitar assets externos; troque por ImageLabel se quiser ícones próprios.
