--[[
    Lunar UI - init
    Simple loader for organized folder structure.
    Usage in Roblox executor:
        local Library = loadstring(readfile("ImguiRoblox/src/init.lua"))() -- if your env supports; otherwise use Main.lua
    For in-game ModuleScript usage, require this module.
]]

local Utility = require(script and script:WaitForChild("Utility") or "src.Utility")
local Theme = require(script and script:WaitForChild("Theme") or "src.Theme")
local Window = require(script and script:WaitForChild("Window") or "src.Window")

return Window.new(Utility, Theme)