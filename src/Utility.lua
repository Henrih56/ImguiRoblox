-- Utility.lua
-- Helpers compartilhados pela UI. Sem dependências externas.

local Utility = {}

local TweenService    = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players         = game:GetService("Players")
local TextService     = game:GetService("TextService")

-- Cria instância com propriedades e filhos opcionais.
-- Parent é atribuído por último para evitar overhead de layout prematuro.
function Utility.create(className, props, parent)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			inst[k] = v
		end
	end
	if parent then
		inst.Parent = parent
	elseif props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

-- Retorna um nome seguro para ScreenGui (evita conflitos com outras libs).
function Utility.safeName(base)
	return (base or "UI") .. "_" .. tostring(math.random(100000, 999999))
end

-- Escolhe o container correto dependendo do ambiente.
function Utility.getGuiParent()
	if gethui then
		return gethui()
	end
	local ok, core = pcall(function()
		if syn and syn.protect_gui then
			local g = Instance.new("ScreenGui")
			syn.protect_gui(g)
			-- apenas para obter o parent; o caller vai criar o gui real
			g:Destroy()
		end
		return game:GetService("CoreGui")
	end)
	if ok and core then return core end
	local player = Players.LocalPlayer
	if player then
		return player:WaitForChild("PlayerGui")
	end
	return game:GetService("CoreGui")
end

-- Mede o tamanho de texto renderizado.
function Utility.textSize(text, size, font)
	local ok, v = pcall(function()
		return TextService:GetTextSize(
			text or "",
			size or 14,
			font or Enum.Font.Gotham,
			Vector2.new(math.huge, math.huge)
		)
	end)
	if ok then return v end
	return Vector2.new(#(text or "") * 7, size or 14)
end

-- Cria tween simples.
function Utility.tween(obj, props, time, style, dir)
	local info = TweenInfo.new(
		time  or 0.14,
		style or Enum.EasingStyle.Quad,
		dir   or Enum.EasingDirection.Out
	)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

-- Arrasta `target` pelo `handle`.
function Utility.makeDraggable(handle, target)
	local dragging, dragStart, startPos
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging  = true
			dragStart = input.Position
			startPos  = target.Position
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
			and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = input.Position - dragStart
		target.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + d.X,
			startPos.Y.Scale, startPos.Y.Offset + d.Y
		)
	end)
end

return Utility
