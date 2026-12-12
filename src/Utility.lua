-- Utility.lua
-- Small helpers shared by the UI. No external dependencies.

local Utility = {}

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

function Utility.Create(className, props, children)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			inst[k] = v
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

function Utility.Tween(obj, info, props)
	local tween = TweenService:Create(obj, info, props)
	tween:Play()
	return tween
end

function Utility.Round(num, decimals)
	local p = 10 ^ (decimals or 0)
	return math.floor(num * p + 0.5) / p
end

function Utility.Clamp(n, min, max)
	return math.max(min, math.min(max, n))
end

function Utility.Lerp(a, b, t)
	return a + (b - a) * t
end

function Utility.SafeParent(gui)
	-- Works in Studio (PlayerGui) and common executor environments.
	local ok, core = pcall(function()
		-- gethui is provided by some executors; prefer it when available.
		if gethui then
			return gethui()
		end
		return game:GetService("CoreGui")
	end)
	if ok and core then
		gui.Parent = core
		return
	end

	local player = Players.LocalPlayer
	if player then
		local pg = player:FindFirstChildOfClass("PlayerGui")
		if pg then
			gui.Parent = pg
			return
		end
	end

	gui.Parent = game:GetService("CoreGui")
end

function Utility.MakeDraggable(handle, target)
	local dragging = false
	local dragStart
	local startPos

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local delta = input.Position - dragStart
		target.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end)
end

function Utility.HasProperty(inst, prop)
	local ok = pcall(function()
		return inst[prop]
	end)
	return ok
end

return Utility
