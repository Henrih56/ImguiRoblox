--[[
    Lunar UI - init.lua
    Loader modular. Retorna a Library com CreateWindow / AddTab / etc.

    Uso como ModuleScript no Roblox Studio:
        local Lunar = require(path.to.LunarUI)
        local win = Lunar:CreateWindow({ Title = "Meu Script" })

    Uso em executor (arquivo único recomendado → Lunar.lua):
        local Lunar = loadstring(game:HttpGet("URL/Lunar.lua"))()
]]

local Window
if script then
	Window = require(script:WaitForChild("Window"))
else
	Window = require("src.Window")
end
return Window
