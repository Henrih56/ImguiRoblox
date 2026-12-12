-- src/Window.lua
-- Janela + API de abas, seções e componentes.

local UserInputService = game:GetService("UserInputService")
local Utility = require(script.Parent.Utility)
local Theme   = require(script.Parent.Theme)

local Library = {}
Library.__index = Library
Library.Flags = {}

local function tw(obj, props, t)
	return Utility.tween(obj, props, t or Theme.TweenTime, Theme.TweenStyle, Theme.TweenDir)
end

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or Theme.Corner)
	c.Parent = parent
	return c
end

local function stroke(parent, color, transparency)
	local s = Instance.new("UIStroke")
	s.Color           = color or Theme.Colors.Stroke
	s.Transparency    = transparency or 0
	s.Thickness       = 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent          = parent
	return s
end

local function listLayout(parent, padding)
	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding   = UDim.new(0, padding or 6)
	l.Parent    = parent
	return l
end

local function padding(parent, v)
	local p = Instance.new("UIPadding")
	p.PaddingTop    = UDim.new(0, v)
	p.PaddingBottom = UDim.new(0, v)
	p.PaddingLeft   = UDim.new(0, v)
	p.PaddingRight  = UDim.new(0, v)
	p.Parent        = parent
	return p
end

-- ─── CreateWindow ────────────────────────────────────────────────────────────

function Library:CreateWindow(opts)
	opts = opts or {}
	local title     = opts.Title    or "Lunar"
	local subtitle  = opts.Subtitle or ""
	local size      = opts.Size     or UDim2.fromOffset(640, 440)
	local toggleKey = opts.Keybind  or Enum.KeyCode.RightShift

	local win = setmetatable({}, Library)
	win.Visible     = true
	win.Tabs        = {}
	win.ActiveTab   = nil
	win.Connections = {}

	local gui = Utility.create("ScreenGui", {
		Name           = Utility.safeName("LunarUI"),
		ResetOnSpawn   = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	}, Utility.getGuiParent())
	win.Gui = gui

	local main = Utility.create("Frame", {
		Name             = "Main",
		Size             = size,
		Position         = UDim2.fromScale(0.5, 0.5),
		AnchorPoint      = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Theme.Colors.Background,
		BorderSizePixel  = 0,
		ClipsDescendants = true,
	}, gui)
	win.Main = main
	corner(main, Theme.Corner)
	stroke(main, Theme.Colors.Stroke, 0.3)

	Utility.create("ImageLabel", {
		Name              = "Shadow",
		BackgroundTransparency = 1,
		Position          = UDim2.fromOffset(-18, -18),
		Size              = UDim2.new(1, 36, 1, 36),
		ZIndex            = 0,
		Image             = "rbxassetid://6015897843",
		ImageColor3       = Color3.new(0, 0, 0),
		ImageTransparency = 0.5,
		ScaleType         = Enum.ScaleType.Slice,
		SliceCenter       = Rect.new(49, 49, 450, 450),
	}, main)

	local topbar = Utility.create("Frame", {
		Name             = "Topbar",
		Size             = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = Theme.Colors.Topbar,
		BorderSizePixel  = 0,
	}, main)
	corner(topbar, Theme.Corner)
	Utility.create("Frame", {
		Size             = UDim2.new(1, 0, 0, Theme.Corner),
		Position         = UDim2.new(0, 0, 1, -Theme.Corner),
		BackgroundColor3 = Theme.Colors.Topbar,
		BorderSizePixel  = 0,
	}, topbar)
	Utility.create("Frame", {
		Position         = UDim2.new(0, 0, 1, -1),
		Size             = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Colors.Stroke,
		BorderSizePixel  = 0,
	}, topbar)

	Utility.create("TextLabel", {
		BackgroundTransparency = 1,
		Position       = UDim2.fromOffset(16, 8),
		Size           = UDim2.new(1, -120, 0, 18),
		Font           = Theme.FontBold,
		Text           = title,
		TextColor3     = Theme.Colors.Text,
		TextSize       = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, topbar)
	Utility.create("TextLabel", {
		BackgroundTransparency = 1,
		Position       = UDim2.fromOffset(16, 28),
		Size           = UDim2.new(1, -120, 0, 13),
		Font           = Theme.Font,
		Text           = subtitle,
		TextColor3     = Theme.Colors.TextDim,
		TextSize       = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, topbar)

	local closeBtn = Utility.create("TextButton", {
		AnchorPoint     = Vector2.new(1, 0.5),
		Position        = UDim2.new(1, -12, 0.5, 0),
		Size            = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.Colors.Element,
		BorderSizePixel  = 0,
		Font            = Theme.FontBold,
		Text            = "×",
		TextColor3      = Theme.Colors.TextDim,
		TextSize        = 18,
		AutoButtonColor = false,
	}, topbar)
	corner(closeBtn, 6)
	stroke(closeBtn, Theme.Colors.StrokeSoft)
	closeBtn.MouseEnter:Connect(function()
		tw(closeBtn, {BackgroundColor3 = Theme.Colors.Danger, TextColor3 = Theme.Colors.White})
	end)
	closeBtn.MouseLeave:Connect(function()
		tw(closeBtn, {BackgroundColor3 = Theme.Colors.Element, TextColor3 = Theme.Colors.TextDim})
	end)
	closeBtn.MouseButton1Click:Connect(function() win:Destroy() end)

	local minBtn = Utility.create("TextButton", {
		AnchorPoint     = Vector2.new(1, 0.5),
		Position        = UDim2.new(1, -46, 0.5, 0),
		Size            = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.Colors.Element,
		BorderSizePixel  = 0,
		Font            = Theme.FontBold,
		Text            = "–",
		TextColor3      = Theme.Colors.TextDim,
		TextSize        = 18,
		AutoButtonColor = false,
	}, topbar)
	corner(minBtn, 6)
	stroke(minBtn, Theme.Colors.StrokeSoft)
	minBtn.MouseEnter:Connect(function()
		tw(minBtn, {BackgroundColor3 = Theme.Colors.Hover, TextColor3 = Theme.Colors.Text})
	end)
	minBtn.MouseLeave:Connect(function()
		tw(minBtn, {BackgroundColor3 = Theme.Colors.Element, TextColor3 = Theme.Colors.TextDim})
	end)
	minBtn.MouseButton1Click:Connect(function() win:SetVisible(not win.Visible) end)

	Utility.makeDraggable(topbar, main)

	local body = Utility.create("Frame", {
		Name                = "Body",
		Position            = UDim2.fromOffset(0, 48),
		Size                = UDim2.new(1, 0, 1, -48),
		BackgroundTransparency = 1,
	}, main)

	local sidebar = Utility.create("Frame", {
		Name             = "Sidebar",
		Size             = UDim2.new(0, 150, 1, 0),
		BackgroundColor3 = Theme.Colors.Sidebar,
		BorderSizePixel  = 0,
	}, body)
	corner(sidebar, Theme.Corner)
	Utility.create("Frame", { Size = UDim2.new(0, Theme.Corner, 1, 0), Position = UDim2.new(1, -Theme.Corner, 0, 0), BackgroundColor3 = Theme.Colors.Sidebar, BorderSizePixel = 0 }, sidebar)
	Utility.create("Frame", { Size = UDim2.new(1, 0, 0, Theme.Corner), BackgroundColor3 = Theme.Colors.Sidebar, BorderSizePixel = 0 }, sidebar)
	Utility.create("Frame", {
		AnchorPoint      = Vector2.new(1, 0),
		Position         = UDim2.new(1, 0, 0, 0),
		Size             = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = Theme.Colors.Stroke,
		BorderSizePixel  = 0,
	}, sidebar)

	-- ── Perfil do jogador (parte inferior da sidebar) ───────────────────
	local PROFILE_H = 64
	local Players   = game:GetService("Players")
	local localPlayer = Players.LocalPlayer

	local profileCard = Utility.create("Frame", {
		Name             = "ProfileCard",
		AnchorPoint      = Vector2.new(0, 1),
		Position         = UDim2.new(0, 0, 1, 0),
		Size             = UDim2.new(1, 0, 0, PROFILE_H),
		BackgroundColor3 = Theme.Colors.Sidebar,
		BorderSizePixel  = 0,
	}, sidebar)
	Utility.create("Frame", {
		Size             = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Colors.Stroke,
		BorderSizePixel  = 0,
	}, profileCard)

	local avatarImg = Utility.create("ImageLabel", {
		AnchorPoint      = Vector2.new(0, 0.5),
		Position         = UDim2.new(0, 10, 0.5, 0),
		Size             = UDim2.fromOffset(36, 36),
		BackgroundColor3 = Theme.Colors.Element,
		BorderSizePixel  = 0,
		Image            = "",
	}, profileCard)
	corner(avatarImg, 18)   -- círculo perfeito
	stroke(avatarImg, Theme.Colors.Stroke, 0.4)

	local dot = Utility.create("Frame", {
		AnchorPoint      = Vector2.new(1, 1),
		Position         = UDim2.new(1, 2, 1, 2),
		Size             = UDim2.fromOffset(10, 10),
		BackgroundColor3 = Theme.Colors.Success,
		BorderSizePixel  = 0,
	}, avatarImg)
	corner(dot, 5)
	stroke(dot, Theme.Colors.Sidebar, 1)

	local nameLabel = Utility.create("TextLabel", {
		AnchorPoint        = Vector2.new(0, 0.5),
		Position           = UDim2.new(0, 54, 0.5, -7),
		Size               = UDim2.new(1, -62, 0, 16),
		BackgroundTransparency = 1,
		Font               = Theme.FontMedium,
		Text               = localPlayer and localPlayer.DisplayName or "...",
		TextColor3         = Theme.Colors.Text,
		TextSize           = 12,
		TextXAlignment     = Enum.TextXAlignment.Left,
		TextTruncate       = Enum.TextTruncate.AtEnd,
	}, profileCard)

	local usernameLabel = Utility.create("TextLabel", {
		AnchorPoint        = Vector2.new(0, 0.5),
		Position           = UDim2.new(0, 54, 0.5, 8),
		Size               = UDim2.new(1, -62, 0, 12),
		BackgroundTransparency = 1,
		Font               = Theme.Font,
		Text               = localPlayer and ("@" .. localPlayer.Name) or "",
		TextColor3         = Theme.Colors.TextDim,
		TextSize           = 10,
		TextXAlignment     = Enum.TextXAlignment.Left,
		TextTruncate       = Enum.TextTruncate.AtEnd,
	}, profileCard)

	-- carrega thumbnail de forma assíncrona
	task.spawn(function()
		if not localPlayer then return end
		local ok, url = pcall(function()
			return Players:GetUserThumbnailAsync(
				localPlayer.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size48x48
			)
		end)
		if ok and url then avatarImg.Image = url end
	end)

	-- ── Lista de abas (sobe para não cobrir o perfil) ────────────────────
	local tabList = Utility.create("ScrollingFrame", {
		Position               = UDim2.fromOffset(10, 10),
		Size                   = UDim2.new(1, -20, 1, -(PROFILE_H + 10)),
		BackgroundTransparency = 1,
		BorderSizePixel        = 0,
		ScrollBarThickness     = 2,
		ScrollBarImageColor3   = Theme.Colors.Stroke,
		CanvasSize             = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize    = Enum.AutomaticSize.Y,
	}, sidebar)
	listLayout(tabList, 6)
	win.TabList = tabList

	local pages = Utility.create("Frame", {
		Name                = "Pages",
		Position            = UDim2.fromOffset(150, 0),
		Size                = UDim2.new(1, -150, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants    = true,
	}, body)
	win.Pages = pages

	table.insert(win.Connections, UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe then return end
		if input.KeyCode == toggleKey then win:SetVisible(not win.Visible) end
	end))

	local notifyHolder = Utility.create("Frame", {
		Name                = "Notifications",
		AnchorPoint         = Vector2.new(1, 1),
		Position            = UDim2.new(1, -16, 1, -16),
		Size                = UDim2.new(0, 280, 1, -32),
		BackgroundTransparency = 1,
	}, gui)
	local nl = listLayout(notifyHolder, 8)
	nl.VerticalAlignment   = Enum.VerticalAlignment.Bottom
	nl.HorizontalAlignment = Enum.HorizontalAlignment.Right
	win.NotifyHolder = notifyHolder

	return win
end

-- ─── Métodos de janela ───────────────────────────────────────────────────────

function Library:SetVisible(state)
	self.Visible      = state
	self.Main.Visible = state
end

function Library:Destroy()
	for _, c in ipairs(self.Connections or {}) do
		pcall(function() c:Disconnect() end)
	end
	if self.Gui then self.Gui:Destroy() end
end

function Library:Notify(opts)
	opts = opts or {}
	local titleText = opts.Title   or opts.Text or "Notification"
	local bodyText  = opts.Content or ""
	local duration  = opts.Duration or 3

	local card = Utility.create("Frame", {
		Size             = UDim2.new(0, 280, 0, 0),
		AutomaticSize    = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Colors.Section,
		BorderSizePixel  = 0,
	}, self.NotifyHolder)
	corner(card, 8)
	stroke(card, Theme.Colors.Stroke)

	local accentBar = Utility.create("Frame", {
		Size             = UDim2.new(0, 3, 1, 0),
		BackgroundColor3 = Theme.Colors.Accent,
		BorderSizePixel  = 0,
	}, card)
	corner(accentBar, 2)

	local pad = Utility.create("Frame", {
		Size              = UDim2.new(1, 0, 0, 0),
		AutomaticSize     = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, card)
	local padInst = Instance.new("UIPadding")
	padInst.PaddingTop    = UDim.new(0, 10)
	padInst.PaddingBottom = UDim.new(0, 10)
	padInst.PaddingLeft   = UDim.new(0, 14)
	padInst.PaddingRight  = UDim.new(0, 10)
	padInst.Parent = pad
	listLayout(pad, 4)

	Utility.create("TextLabel", {
		Size                = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Text                = titleText,
		Font                = Theme.FontBold,
		TextSize            = 13,
		TextXAlignment      = Enum.TextXAlignment.Left,
		TextColor3          = Theme.Colors.Text,
	}, pad)
	if bodyText ~= "" then
		Utility.create("TextLabel", {
			Size                = UDim2.new(1, 0, 0, 0),
			AutomaticSize       = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text                = bodyText,
			Font                = Theme.Font,
			TextSize            = 12,
			TextWrapped         = true,
			TextXAlignment      = Enum.TextXAlignment.Left,
			TextYAlignment      = Enum.TextYAlignment.Top,
			TextColor3          = Theme.Colors.TextDim,
		}, pad)
	end

	card.BackgroundTransparency = 1
	tw(card, {BackgroundTransparency = 0}, 0.18)

	task.spawn(function()
		task.wait(duration)
		if card and card.Parent then
			tw(card, {BackgroundTransparency = 1}, 0.2)
			task.wait(0.25)
			if card and card.Parent then card:Destroy() end
		end
	end)
end

-- ─── AddTab ──────────────────────────────────────────────────────────────────

function Library:AddTab(name, icon)
	local tab = {_Active = false, Name = name}

	local btn = Utility.create("TextButton", {
		Size                = UDim2.new(1, 0, 0, 34),
		BackgroundColor3    = Theme.Colors.Section,
		BackgroundTransparency = 1,
		BorderSizePixel     = 0,
		AutoButtonColor     = false,
		Text                = "",
	}, self.TabList)
	corner(btn, 6)

	local indicator = Utility.create("Frame", {
		Position         = UDim2.fromOffset(0, 7),
		Size             = UDim2.new(0, 3, 1, -14),
		BackgroundColor3 = Theme.Colors.Accent,
		BackgroundTransparency = 1,
		BorderSizePixel  = 0,
	}, btn)
	corner(indicator, 2)

	local labelOffset = 14
	local iconImg
	if icon and tostring(icon):match("^rbxassetid://") then
		iconImg = Utility.create("ImageLabel", {
			Position           = UDim2.fromOffset(14, 9),
			Size               = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Image              = icon,
			ImageColor3        = Theme.Colors.TextDim,
		}, btn)
		labelOffset = 36
	end

	local label = Utility.create("TextLabel", {
		Position           = UDim2.fromOffset(labelOffset, 0),
		Size               = UDim2.new(1, -labelOffset - 10, 1, 0),
		BackgroundTransparency = 1,
		Font               = Theme.FontMedium,
		Text               = name,
		TextColor3         = Theme.Colors.TextDim,
		TextSize           = 13,
		TextXAlignment     = Enum.TextXAlignment.Left,
	}, btn)

	local page = Utility.create("ScrollingFrame", {
		Name                   = name .. "_Page",
		Size                   = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel        = 0,
		ScrollBarThickness     = 2,
		ScrollBarImageColor3   = Theme.Colors.Stroke,
		CanvasSize             = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize    = Enum.AutomaticSize.Y,
		Visible                = false,
	}, self.Pages)
	local pagePad = Instance.new("UIPadding")
	pagePad.PaddingTop    = UDim.new(0, 12)
	pagePad.PaddingBottom = UDim.new(0, 12)
	pagePad.PaddingLeft   = UDim.new(0, 12)
	pagePad.PaddingRight  = UDim.new(0, 12)
	pagePad.Parent = page
	listLayout(page, 10)

	tab.Button    = btn
	tab.Label     = label
	tab.Indicator = indicator
	tab.Icon      = iconImg
	tab.Page      = page

	local function activate()
		local prevTab = self.ActiveTab

		-- saída da aba anterior com slide para a esquerda
		if prevTab and prevTab ~= tab and prevTab.Page.Visible then
			local leaving = prevTab.Page
			tw(leaving, {Position = UDim2.new(-0.08, 0, 0, 0)}, 0.18)
			task.delay(0.18, function()
				if leaving and leaving.Parent then
					leaving.Visible = false
					leaving.Position = UDim2.new(0, 0, 0, 0)
				end
			end)
		end

		for _, t in ipairs(self.Tabs) do
			t._Active = false
			tw(t.Button, {BackgroundTransparency = 1})
			tw(t.Indicator, {BackgroundTransparency = 1})
			tw(t.Label, {TextColor3 = Theme.Colors.TextDim})
			if t.Icon then tw(t.Icon, {ImageColor3 = Theme.Colors.TextDim}) end
		end

		tab._Active = true
		self.ActiveTab = tab

		-- entrada da nova página com slide da direita
		page.Position = UDim2.new(0.08, 0, 0, 0)
		page.Visible = true
		tw(page, {Position = UDim2.new(0, 0, 0, 0)}, 0.18)

		tw(btn, {BackgroundTransparency = 0, BackgroundColor3 = Theme.Colors.Section})
		tw(indicator, {BackgroundTransparency = 0})
		tw(label, {TextColor3 = Theme.Colors.Text})
		if iconImg then tw(iconImg, {ImageColor3 = Theme.Colors.Text}) end
	end

	btn.MouseEnter:Connect(function()
		if tab._Active then return end
		tw(btn, {BackgroundTransparency = 0, BackgroundColor3 = Theme.Colors.Hover})
		tw(label, {TextColor3 = Theme.Colors.Text})
	end)
	btn.MouseLeave:Connect(function()
		if tab._Active then return end
		tw(btn, {BackgroundTransparency = 1})
		tw(label, {TextColor3 = Theme.Colors.TextDim})
	end)
	btn.MouseButton1Click:Connect(activate)

	table.insert(self.Tabs, tab)
	if #self.Tabs == 1 then activate() end

	-- Alias para compatibilidade com o README (CreateTab vs AddTab)
	tab.CreateSection = function(self2, n) return tab:AddSection(n) end

	-- ─── AddSection ────────────────────────────────────────────────────────

	function tab:AddSection(sectionName)
		local section = {}

		local holder = Utility.create("Frame", {
			Size             = UDim2.new(1, 0, 0, 0),
			AutomaticSize    = Enum.AutomaticSize.Y,
			BackgroundColor3 = Theme.Colors.Section,
			BorderSizePixel  = 0,
		}, page)
		corner(holder, 8)
		stroke(holder, Theme.Colors.StrokeSoft)

		local head = Utility.create("Frame", {
			Size                = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
		}, holder)
		Utility.create("TextLabel", {
			Position           = UDim2.fromOffset(12, 0),
			Size               = UDim2.new(1, -24, 1, 0),
			BackgroundTransparency = 1,
			Text               = sectionName or "Section",
			Font               = Theme.FontBold,
			TextSize           = 12,
			TextXAlignment     = Enum.TextXAlignment.Left,
			TextColor3         = Theme.Colors.Text,
		}, head)
		Utility.create("Frame", {
			Position         = UDim2.new(0, 0, 1, -1),
			Size             = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Theme.Colors.StrokeSoft,
			BorderSizePixel  = 0,
		}, head)

		local content = Utility.create("Frame", {
			Position          = UDim2.fromOffset(0, 34),
			Size              = UDim2.new(1, 0, 0, 0),
			AutomaticSize     = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, holder)
		padding(content, 10)
		listLayout(content, 8)
		section.Holder  = holder
		section.Content = content

		-- helpers internos à seção
		local function row(h)
			return Utility.create("Frame", {
				Size                = UDim2.new(1, 0, 0, h or 32),
				BackgroundTransparency = 1,
			}, content)
		end
		local function rowLabel(parent, text)
			return Utility.create("TextLabel", {
				Size                = UDim2.new(1, -120, 1, 0),
				BackgroundTransparency = 1,
				Font                = Theme.Font,
				Text                = text or "",
				TextColor3          = Theme.Colors.Text,
				TextSize            = 13,
				TextXAlignment      = Enum.TextXAlignment.Left,
			}, parent)
		end

		-- ── Label ──────────────────────────────────────────────────────────
		function section:AddLabel(text)
			local lbl = Utility.create("TextLabel", {
				Size                = UDim2.new(1, 0, 0, 20),
				BackgroundTransparency = 1,
				Font                = Theme.Font,
				Text                = text or "",
				TextColor3          = Theme.Colors.TextDim,
				TextSize            = 13,
				TextXAlignment      = Enum.TextXAlignment.Left,
			}, content)
			return {Set = function(_, v) lbl.Text = tostring(v) end, Object = lbl}
		end
		-- alias
		section.Label = section.AddLabel

		-- ── Button ─────────────────────────────────────────────────────────
		function section:AddButton(o)
			o = type(o) == "table" and o or {Name = tostring(o)}
			local r = row(34)
			local btn2 = Utility.create("TextButton", {
				Size            = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = Theme.Colors.Element,
				BorderSizePixel  = 0,
				AutoButtonColor  = false,
				Font            = Theme.FontMedium,
				Text            = o.Name or "Button",
				TextColor3      = Theme.Colors.Text,
				TextSize        = 13,
			}, r)
			corner(btn2, 6)
			stroke(btn2, Theme.Colors.StrokeSoft)
			btn2.MouseEnter:Connect(function() tw(btn2, {BackgroundColor3 = Theme.Colors.Hover}) end)
			btn2.MouseLeave:Connect(function() tw(btn2, {BackgroundColor3 = Theme.Colors.Element}) end)
			btn2.MouseButton1Down:Connect(function() tw(btn2, {BackgroundColor3 = Theme.Colors.Active}, 0.06) end)
			btn2.MouseButton1Up:Connect(function() tw(btn2, {BackgroundColor3 = Theme.Colors.Hover}, 0.06) end)
			btn2.MouseButton1Click:Connect(function()
				if o.Callback then task.spawn(o.Callback) end
			end)
			return {Object = r, Button = btn2}
		end
		section.Button = section.AddButton

		-- ── Toggle ─────────────────────────────────────────────────────────
		function section:AddToggle(o)
			o = o or {}
			local value = o.Default and true or false
			local flag  = o.Flag or o.Name
			local r     = row(32)
			rowLabel(r, o.Name or "Toggle")

			local box = Utility.create("TextButton", {
				AnchorPoint     = Vector2.new(1, 0.5),
				Position        = UDim2.new(1, 0, 0.5, 0),
				Size            = UDim2.fromOffset(38, 20),
				BackgroundColor3 = value and Theme.Colors.Accent or Theme.Colors.Element,
				BorderSizePixel  = 0,
				AutoButtonColor  = false,
				Text            = "",
			}, r)
			corner(box, 10)

			local knob = Utility.create("Frame", {
				AnchorPoint     = Vector2.new(0, 0.5),
				Position        = value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
				Size            = UDim2.fromOffset(16, 16),
				BackgroundColor3 = Theme.Colors.White,
				BorderSizePixel  = 0,
			}, box)
			corner(knob, 8)

			local function set(v, fire)
				value = v and true or false
				if flag then Library.Flags[flag] = value end
				tw(box, {BackgroundColor3 = value and Theme.Colors.Accent or Theme.Colors.Element}, 0.16)
				tw(knob, {Position = value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)}, 0.16)
				if fire and o.Callback then task.spawn(o.Callback, value) end
			end

			box.MouseButton1Click:Connect(function() set(not value, true) end)
			if flag then Library.Flags[flag] = value end
			if o.Callback and value then task.spawn(o.Callback, value) end

			return {Set = function(_, v) set(v, true) end, Get = function() return value end, Object = r}
		end
		section.Toggle = section.AddToggle

		-- ── Slider ─────────────────────────────────────────────────────────
		function section:AddSlider(o)
			o = o or {}
			local minV    = tonumber(o.Min)     or 0
			local maxV    = tonumber(o.Max)     or 100
			local value   = math.clamp(tonumber(o.Default) or minV, minV, maxV)
			local step    = tonumber(o.Step)    or 1
			local suffix  = o.Suffix or ""
			local flag    = o.Flag or o.Name

			local r = row(44)
			rowLabel(r, o.Name or "Slider")

			local valLbl = Utility.create("TextLabel", {
				AnchorPoint     = Vector2.new(1, 0),
				Position        = UDim2.new(1, 0, 0, 0),
				Size            = UDim2.new(0, 80, 0, 18),
				BackgroundTransparency = 1,
				Font            = Theme.FontMono,
				TextSize        = 12,
				TextXAlignment  = Enum.TextXAlignment.Right,
				TextColor3      = Theme.Colors.TextDim,
				Text            = "",
			}, r)

			local track = Utility.create("Frame", {
				Position        = UDim2.fromOffset(0, 28),
				Size            = UDim2.new(1, 0, 0, 6),
				BackgroundColor3 = Theme.Colors.Element,
				BorderSizePixel  = 0,
			}, r)
			corner(track, 3)

			local fill = Utility.create("Frame", {
				Size            = UDim2.new(0, 0, 1, 0),
				BackgroundColor3 = Theme.Colors.Accent,
				BorderSizePixel  = 0,
			}, track)
			corner(fill, 3)

			local hitbox = Utility.create("TextButton", {
				Size            = UDim2.new(1, 0, 1, 12),
				Position        = UDim2.fromOffset(0, -6),
				BackgroundTransparency = 1,
				Text            = "",
			}, track)

			local function set(v, fire)
				local stepped = math.floor(v / step + 0.5) * step
				value = math.clamp(stepped, minV, maxV)
				local alpha = (maxV == minV) and 0 or ((value - minV) / (maxV - minV))
				fill.Size   = UDim2.new(alpha, 0, 1, 0)
				valLbl.Text = tostring(value) .. suffix
				if flag then Library.Flags[flag] = value end
				if fire and o.Callback then task.spawn(o.Callback, value) end
			end

			local dragging = false
			local function fromInput(input)
				local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
				set(minV + (maxV - minV) * rel, true)
			end

			hitbox.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true; fromInput(input)
				end
			end)
			hitbox.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end)
			UserInputService.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					fromInput(input)
				end
			end)

			set(value, false)
			return {Set = function(_, v) set(v, true) end, Get = function() return value end, Object = r}
		end
		section.Slider = section.AddSlider

		-- ── Dropdown ───────────────────────────────────────────────────────
		function section:AddDropdown(o)
			o = o or {}
			local options = o.Options or o.Values or {}
			local value   = o.Default or options[1]
			local flag    = o.Flag or o.Name
			local open    = false

			local r = Utility.create("Frame", {
				Size             = UDim2.new(1, 0, 0, 56),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
			}, content)
			rowLabel(r, o.Name or "Dropdown")

			local box = Utility.create("TextButton", {
				Position        = UDim2.fromOffset(0, 20),
				Size            = UDim2.new(1, 0, 0, 30),
				BackgroundColor3 = Theme.Colors.Element,
				BorderSizePixel  = 0,
				AutoButtonColor  = false,
				Text            = "",
			}, r)
			corner(box, 6)
			stroke(box, Theme.Colors.StrokeSoft)

			local curLbl = Utility.create("TextLabel", {
				Position        = UDim2.fromOffset(10, 0),
				Size            = UDim2.new(1, -30, 1, 0),
				BackgroundTransparency = 1,
				Font            = Theme.Font,
				TextSize        = 12,
				TextXAlignment  = Enum.TextXAlignment.Left,
				TextColor3      = Theme.Colors.Text,
				Text            = tostring(value or ""),
			}, box)
			local arrow = Utility.create("TextLabel", {
				AnchorPoint     = Vector2.new(1, 0.5),
				Position        = UDim2.new(1, -8, 0.5, 0),
				Size            = UDim2.fromOffset(14, 14),
				BackgroundTransparency = 1,
				Font            = Theme.Font,
				TextSize        = 11,
				TextColor3      = Theme.Colors.TextDim,
				Text            = "▼",
			}, box)

			local listHolder = Utility.create("Frame", {
				Position        = UDim2.fromOffset(0, 54),
				Size            = UDim2.new(1, 0, 0, 0),
				BackgroundColor3 = Theme.Colors.Element,
				BorderSizePixel  = 0,
				ClipsDescendants = true,
			}, r)
			corner(listHolder, 6)
			stroke(listHolder, Theme.Colors.StrokeSoft)

			local optScroll = Utility.create("ScrollingFrame", {
				Position               = UDim2.fromOffset(4, 4),
				Size                   = UDim2.new(1, -8, 1, -8),
				BackgroundTransparency = 1,
				BorderSizePixel        = 0,
				ScrollBarThickness     = 2,
				ScrollBarImageColor3   = Theme.Colors.Stroke,
				CanvasSize             = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize    = Enum.AutomaticSize.Y,
			}, listHolder)
			listLayout(optScroll, 4)

			local function refresh()
				for _, c2 in ipairs(optScroll:GetChildren()) do
					if c2:IsA("TextButton") then c2:Destroy() end
				end
				for _, opt in ipairs(options) do
					local ob = Utility.create("TextButton", {
						Size            = UDim2.new(1, 0, 0, 26),
						BackgroundColor3 = (opt == value) and Theme.Colors.AccentSoft or Theme.Colors.Element,
						BorderSizePixel  = 0,
						AutoButtonColor  = false,
						Font            = Theme.Font,
						TextSize        = 12,
						TextColor3      = (opt == value) and Theme.Colors.Text or Theme.Colors.TextDim,
						Text            = tostring(opt),
					}, optScroll)
					corner(ob, 4)
					ob.MouseEnter:Connect(function()
						if opt ~= value then tw(ob, {BackgroundColor3 = Theme.Colors.Hover}) end
					end)
					ob.MouseLeave:Connect(function()
						if opt ~= value then tw(ob, {BackgroundColor3 = Theme.Colors.Element}) end
					end)
					ob.MouseButton1Click:Connect(function()
						value = opt
						curLbl.Text = tostring(opt)
						if flag then Library.Flags[flag] = value end
						if o.Callback then task.spawn(o.Callback, value) end
						open = false
						arrow.Text = "▼"
						tw(r, {Size = UDim2.new(1, 0, 0, 56)}, 0.14)
						tw(listHolder, {Size = UDim2.new(1, 0, 0, 0)}, 0.14)
						refresh()
					end)
				end
			end

			local function setOpen(v)
				open = v
				arrow.Text = open and "▲" or "▼"
				local h = math.min(#options, 5) * 30 + 8
				tw(r, {Size = UDim2.new(1, 0, 0, open and (58 + h) or 56)}, 0.14)
				tw(listHolder, {Size = UDim2.new(1, 0, 0, open and h or 0)}, 0.14)
			end

			box.MouseButton1Click:Connect(function() setOpen(not open) end)
			refresh()
			if flag then Library.Flags[flag] = value end

			return {
				Set = function(_, v) value = v; curLbl.Text = tostring(v); if flag then Library.Flags[flag] = v end; if o.Callback then task.spawn(o.Callback, v) end; refresh() end,
				Refresh = function(_, newOpts) options = newOpts or {}; refresh() end,
				Get = function() return value end,
				Object = r,
			}
		end
		section.Dropdown = section.AddDropdown

		-- ── Keybind ────────────────────────────────────────────────────────
		function section:AddKeybind(o)
			o = o or {}
			local key       = o.Default or Enum.KeyCode.Unknown
			local flag      = o.Flag or o.Name
			local listening = false
			local r         = row(28)
			rowLabel(r, o.Name or "Keybind")

			local keyBtn = Utility.create("TextButton", {
				AnchorPoint     = Vector2.new(1, 0.5),
				Position        = UDim2.new(1, 0, 0.5, 0),
				Size            = UDim2.fromOffset(84, 24),
				BackgroundColor3 = Theme.Colors.Element,
				BorderSizePixel  = 0,
				AutoButtonColor  = false,
				Font            = Theme.FontMono,
				Text            = key.Name or "None",
				TextColor3      = Theme.Colors.TextDim,
				TextSize        = 12,
			}, r)
			corner(keyBtn, 5)
			stroke(keyBtn, Theme.Colors.StrokeSoft)

			keyBtn.MouseButton1Click:Connect(function()
				listening = true
				keyBtn.Text = "..."
				tw(keyBtn, {TextColor3 = Theme.Colors.Accent})
			end)

			UserInputService.InputBegan:Connect(function(input, gpe)
				if listening then
					if input.UserInputType == Enum.UserInputType.Keyboard then
						key = input.KeyCode
						keyBtn.Text = key.Name
						tw(keyBtn, {TextColor3 = Theme.Colors.TextDim})
						listening = false
						if flag then Library.Flags[flag] = key end
					end
					return
				end
				if not gpe and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == key then
					if o.Callback then task.spawn(o.Callback, key) end
				end
			end)

			if flag then Library.Flags[flag] = key end
			return {Get = function() return key end, Object = r}
		end
		section.Keybind = section.AddKeybind

		-- ── Checkbox ───────────────────────────────────────────────────────
		function section:AddCheckbox(o)
			o = o or {}
			local value = o.Default and true or false
			local flag  = o.Flag or o.Name

			local r = Utility.create("TextButton", {
				Size            = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = 1,
				Text            = "",
				AutoButtonColor  = false,
			}, content)

			local box2 = Utility.create("Frame", {
				AnchorPoint     = Vector2.new(0, 0.5),
				Position        = UDim2.new(0, 0, 0.5, 0),
				Size            = UDim2.fromOffset(20, 20),
				BackgroundColor3 = value and Theme.Colors.Accent or Theme.Colors.Element,
				BorderSizePixel  = 0,
			}, r)
			corner(box2, 5)
			stroke(box2, value and Theme.Colors.AccentDim or Theme.Colors.StrokeSoft, 0.3)

			local check = Utility.create("TextLabel", {
				BackgroundTransparency = 1,
				Size            = UDim2.fromScale(1, 1),
				Font            = Theme.FontBold,
				Text            = "✓",
				TextColor3      = Theme.Colors.White,
				TextSize        = 14,
				TextTransparency = value and 0 or 1,
			}, box2)

			Utility.create("TextLabel", {
				BackgroundTransparency = 1,
				Position        = UDim2.fromOffset(28, 0),
				Size            = UDim2.new(1, -28, 1, 0),
				Font            = Theme.Font,
				Text            = o.Name or "Checkbox",
				TextColor3      = Theme.Colors.Text,
				TextSize        = 13,
				TextXAlignment  = Enum.TextXAlignment.Left,
			}, r)

			local function set(v, fire)
				value = v and true or false
				if flag then Library.Flags[flag] = value end
				tw(box2, {BackgroundColor3 = value and Theme.Colors.Accent or Theme.Colors.Element})
				tw(check, {TextTransparency = value and 0 or 1})
				if fire and o.Callback then task.spawn(o.Callback, value) end
			end

			r.MouseButton1Click:Connect(function() set(not value, true) end)
			if flag then Library.Flags[flag] = value end
			if o.Callback and value then task.spawn(o.Callback, value) end

			return {Set = function(_, v) set(v, true) end, Get = function() return value end, Object = r}
		end
		section.Checkbox = section.AddCheckbox

		return section
	end

	return tab
end

return Library
