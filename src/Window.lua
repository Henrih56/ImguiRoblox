-- src/Window.lua
-- Janela principal + API de componentes (checkbox, slider, toggle, button, label, keybind)
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Utility = require(script.Parent.Utility)
local Theme = require(script.Parent.Theme)

local Library = {}
Library.__index = Library
Library.Flags = {}

local function tween(obj, props, t)
	local ti = TweenInfo.new(t or Theme.TweenTime, Theme.TweenStyle, Theme.TweenDir)
	local tw = TweenService:Create(obj, ti, props)
	tw:Play()
	return tw
end

local function makeCorner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or Theme.Corner)
	c.Parent = parent
	return c
end

local function makeStroke(parent, color, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.Colors.Stroke
	s.Transparency = transparency or 0
	s.Thickness = 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function makePadding(parent, v)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, v)
	p.PaddingBottom = UDim.new(0, v)
	p.PaddingLeft = UDim.new(0, v)
	p.PaddingRight = UDim.new(0, v)
	p.Parent = parent
	return p
end

function Library:CreateWindow(opts)
	opts = opts or {}
	local title = opts.Title or "Window"
	local subtitle = opts.Subtitle or "v1.0"
	local size = opts.Size or UDim2.fromOffset(560, 380)
	local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift

	local self = setmetatable({}, Library)
	self.Visible = true
	self.Tabs = {}
	self.ActiveTab = nil

	local gui = Utility.create("ScreenGui", {
		Name = Utility.safeName("LunarUI"),
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	}, Utility.getGuiParent())
	self.Gui = gui

	local main = Utility.create("Frame", {
		Name = "Main",
		Size = size,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Theme.Colors.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = gui,
	})
	self.Main = main
	makeCorner(main, Theme.Corner)
	makeStroke(main, Theme.Colors.Stroke, 0.2)

	-- subtle top accent line
	local accent = Utility.create("Frame", {
		Name = "Accent",
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = Theme.Colors.Accent,
		BorderSizePixel = 0,
		Parent = main,
	})
	local accentGrad = Instance.new("UIGradient")
	accentGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.Colors.Accent),
		ColorSequenceKeypoint.new(0.5, Theme.Colors.AccentDim),
		ColorSequenceKeypoint.new(1, Theme.Colors.Background),
	})
	accentGrad.Parent = accent

	-- shadow (soft)
	local shadow = Utility.create("ImageLabel", {
		Name = "Shadow",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(-15, -15),
		Size = UDim2.new(1, 30, 1, 30),
		ZIndex = 0,
		Image = "rbxassetid://6015897843",
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 0.6,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		Parent = main,
	})

	-- Topbar
	local topbar = Utility.create("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Theme.Colors.Topbar,
		BorderSizePixel = 0,
		Parent = main,
	})
	makeCorner(topbar, Theme.Corner)
	-- cover bottom corners of topbar
	Utility.create("Frame", {
		Name = "Cover",
		Size = UDim2.new(1, 0, 0, 10),
		Position = UDim2.new(0, 0, 1, -10),
		BackgroundColor3 = Theme.Colors.Topbar,
		BorderSizePixel = 0,
		Parent = topbar,
	})

	local titleLabel = Utility.create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -100, 1, 0),
		Font = Theme.FontBold,
		Text = title,
		TextColor3 = Theme.Colors.Text,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = topbar,
	})

	local subLabel = Utility.create("TextLabel", {
		Name = "Subtitle",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16 + Utility.textSize(title, 15, Theme.FontBold).X + 8, 0),
		Size = UDim2.new(0, 100, 1, 0),
		Font = Theme.Font,
		Text = subtitle,
		TextColor3 = Theme.Colors.TextDim,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = topbar,
	})

	-- close button
	local closeBtn = Utility.create("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.Colors.Section,
		BorderSizePixel = 0,
		Font = Theme.FontBold,
		Text = "×",
		TextColor3 = Theme.Colors.TextDim,
		TextSize = 18,
		AutoButtonColor = false,
		Parent = topbar,
	})
	makeCorner(closeBtn, 6)
	closeBtn.MouseEnter:Connect(function() tween(closeBtn, {BackgroundColor3 = Color3.fromRGB(180, 60, 60), TextColor3 = Theme.Colors.Text}) end)
	closeBtn.MouseLeave:Connect(function() tween(closeBtn, {BackgroundColor3 = Theme.Colors.Section, TextColor3 = Theme.Colors.TextDim}) end)
	closeBtn.MouseButton1Click:Connect(function()
		self:Destroy()
	end)

	-- minimize button
	local minBtn = Utility.create("TextButton", {
		Name = "Minimize",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -42, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.Colors.Section,
		BorderSizePixel = 0,
		Font = Theme.FontBold,
		Text = "–",
		TextColor3 = Theme.Colors.TextDim,
		TextSize = 18,
		AutoButtonColor = false,
		Parent = topbar,
	})
	makeCorner(minBtn, 6)
	minBtn.MouseEnter:Connect(function() tween(minBtn, {BackgroundColor3 = Theme.Colors.Hover, TextColor3 = Theme.Colors.Text}) end)
	minBtn.MouseLeave:Connect(function() tween(minBtn, {BackgroundColor3 = Theme.Colors.Section, TextColor3 = Theme.Colors.TextDim}) end)
	minBtn.MouseButton1Click:Connect(function()
		self:SetVisible(not self.Visible)
	end)

	-- body
	local body = Utility.create("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 1, -44),
		BackgroundTransparency = 1,
		Parent = main,
	})

	-- sidebar
	local sidebar = Utility.create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, 140, 1, -16),
		Position = UDim2.fromOffset(8, 8),
		BackgroundColor3 = Theme.Colors.Sidebar,
		BorderSizePixel = 0,
		Parent = body,
	})
	makeCorner(sidebar, Theme.Corner - 2)
	makeStroke(sidebar, Theme.Colors.Stroke, 0.5)

	local tabList = Utility.create("ScrollingFrame", {
		Name = "TabList",
		Size = UDim2.new(1, -12, 1, -12),
		Position = UDim2.fromOffset(6, 6),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Colors.Stroke,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = sidebar,
	})
	local tabLayout = Instance.new("UIListLayout")
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Padding = UDim.new(0, 4)
	tabLayout.Parent = tabList

	-- pages container
	local pages = Utility.create("Frame", {
		Name = "Pages",
		Position = UDim2.fromOffset(156, 8),
		Size = UDim2.new(1, -164, 1, -16),
		BackgroundTransparency = 1,
		Parent = body,
	})
	self.Pages = pages
	self.TabList = tabList

	-- drag
	local dragging, dragInput, dragStart, startPos
	topbar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	topbar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	-- toggle key
	UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe then return end
		if input.KeyCode == toggleKey then
			self:SetVisible(not self.Visible)
		end
	end)

	-- notification holder
	local notifyHolder = Utility.create("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20),
		Size = UDim2.fromOffset(260, 300),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	local notifyLayout = Instance.new("UIListLayout")
	notifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	notifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	notifyLayout.Padding = UDim.new(0, 6)
	notifyLayout.Parent = notifyHolder
	self.NotifyHolder = notifyHolder

	return self
end

function Library:SetVisible(state)
	self.Visible = state
	self.Main.Visible = state
end

function Library:Destroy()
	if self.Gui then self.Gui:Destroy() end
end

function Library:Notify(opts)
	opts = opts or {}
	local text = opts.Text or "Notification"
	local duration = opts.Duration or 2.5

	local card = Utility.create("Frame", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = Theme.Colors.Section,
		BorderSizePixel = 0,
		Parent = self.NotifyHolder,
	})
	makeCorner(card, 6)
	makeStroke(card, Theme.Colors.Stroke, 0.4)

	local bar = Utility.create("Frame", {
		Size = UDim2.new(0, 3, 1, -10),
		Position = UDim2.fromOffset(6, 5),
		BackgroundColor3 = Theme.Colors.Accent,
		BorderSizePixel = 0,
		Parent = card,
	})
	makeCorner(bar, 2)

	local label = Utility.create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -22, 1, 0),
		Font = Theme.Font,
		Text = text,
		TextColor3 = Theme.Colors.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Parent = card,
	})

	card.BackgroundTransparency = 1
	label.TextTransparency = 1
	bar.BackgroundTransparency = 1
	tween(card, {BackgroundTransparency = 0}, 0.2)
	tween(label, {TextTransparency = 0}, 0.2)
	tween(bar, {BackgroundTransparency = 0}, 0.2)

	task.delay(duration, function()
		tween(card, {BackgroundTransparency = 1}, 0.25)
		tween(label, {TextTransparency = 1}, 0.25)
		tween(bar, {BackgroundTransparency = 1}, 0.25)
		task.wait(0.3)
		if card then card:Destroy() end
	end)
end

function Library:CreateTab(name)
	local tab = {Name = name, Window = self, Sections = {}}

	local btn = Utility.create("TextButton", {
		Name = name .. "Tab",
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = Theme.Colors.Section,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Theme.Font,
		Text = "",
		Parent = self.TabList,
	})
	makeCorner(btn, 6)

	local indicator = Utility.create("Frame", {
		Name = "Indicator",
		Size = UDim2.new(0, 3, 0, 16),
		Position = UDim2.new(0, 4, 0.5, -8),
		BackgroundColor3 = Theme.Colors.Accent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = btn,
	})
	makeCorner(indicator, 2)

	local label = Utility.create("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Font = Theme.Font,
		Text = name,
		TextColor3 = Theme.Colors.TextDim,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = btn,
	})

	local page = Utility.create("ScrollingFrame", {
		Name = name .. "Page",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Colors.Stroke,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		Parent = self.Pages,
	})
	local pageLayout = Instance.new("UIListLayout")
	pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
	pageLayout.Padding = UDim.new(0, 8)
	pageLayout.Parent = page
	local pagePad = Instance.new("UIPadding")
	pagePad.PaddingRight = UDim.new(0, 4)
	pagePad.Parent = page

	tab.Button = btn
	tab.Label = label
	tab.Indicator = indicator
	tab.Page = page

	local function activate()
		for _, t in ipairs(self.Tabs) do
			t.Page.Visible = false
			tween(t.Button, {BackgroundTransparency = 1})
			tween(t.Indicator, {BackgroundTransparency = 1})
			tween(t.Label, {TextColor3 = Theme.Colors.TextDim})
		end
		page.Visible = true
		tween(btn, {BackgroundTransparency = 0})
		tween(indicator, {BackgroundTransparency = 0})
		tween(label, {TextColor3 = Theme.Colors.Text})
		self.ActiveTab = tab
	end

	btn.MouseEnter:Connect(function()
		if self.ActiveTab ~= tab then
			tween(btn, {BackgroundTransparency = 0.5})
			tween(label, {TextColor3 = Theme.Colors.Text})
		end
	end)
	btn.MouseLeave:Connect(function()
		if self.ActiveTab ~= tab then
			tween(btn, {BackgroundTransparency = 1})
			tween(label, {TextColor3 = Theme.Colors.TextDim})
		end
	end)
	btn.MouseButton1Click:Connect(activate)

	table.insert(self.Tabs, tab)
	if #self.Tabs == 1 then
		activate()
	end

	function tab:CreateSection(sectionName)
		local section = {}
		local holder = Utility.create("Frame", {
			Name = sectionName .. "Section",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Theme.Colors.Section,
			BorderSizePixel = 0,
			Parent = page,
		})
		makeCorner(holder, Theme.Corner - 2)
		makeStroke(holder, Theme.Colors.Stroke, 0.6)

		local header = Utility.create("TextLabel", {
			Name = "Header",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -20, 0, 30),
			Position = UDim2.fromOffset(10, 2),
			Font = Theme.FontBold,
			Text = string.upper(sectionName),
			TextColor3 = Theme.Colors.TextDim,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = holder,
		})

		local content = Utility.create("Frame", {
			Name = "Content",
			Position = UDim2.fromOffset(10, 32),
			Size = UDim2.new(1, -20, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Parent = holder,
		})
		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, 6)
		layout.Parent = content
		local pad = Instance.new("UIPadding")
		pad.PaddingBottom = UDim.new(0, 10)
		pad.Parent = content

		section.Holder = holder
		section.Content = content

		function section:Label(text)
			local lbl = Utility.create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 20),
				BackgroundTransparency = 1,
				Font = Theme.Font,
				Text = text,
				TextColor3 = Theme.Colors.TextDim,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = content,
			})
			return lbl
		end

		function section:Button(opts)
			opts = opts or {}
			local bName = opts.Name or "Button"
			local callback = opts.Callback or function() end

			local btnFrame = Utility.create("TextButton", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundColor3 = Theme.Colors.Element,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = Theme.FontMedium,
				Text = bName,
				TextColor3 = Theme.Colors.Text,
				TextSize = 13,
				Parent = content,
			})
			makeCorner(btnFrame, 6)
			makeStroke(btnFrame, Theme.Colors.Stroke, 0.7)

			btnFrame.MouseEnter:Connect(function() tween(btnFrame, {BackgroundColor3 = Theme.Colors.Hover}) end)
			btnFrame.MouseLeave:Connect(function() tween(btnFrame, {BackgroundColor3 = Theme.Colors.Element}) end)
			btnFrame.MouseButton1Down:Connect(function() tween(btnFrame, {BackgroundColor3 = Theme.Colors.Active}, 0.08) end)
			btnFrame.MouseButton1Up:Connect(function() tween(btnFrame, {BackgroundColor3 = Theme.Colors.Hover}, 0.08) end)
			btnFrame.MouseButton1Click:Connect(function()
				task.spawn(callback)
			end)
			return btnFrame
		end

		function section:Toggle(opts)
			opts = opts or {}
			local tName = opts.Name or "Toggle"
			local default = opts.Default or false
			local flag = opts.Flag
			local callback = opts.Callback or function() end
			local state = default

			local row = Utility.create("Frame", {
				Size = UDim2.new(1, 0, 0, 32),
				BackgroundTransparency = 1,
				Parent = content,
			})

			local lbl = Utility.create("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -50, 1, 0),
				Font = Theme.Font,
				Text = tName,
				TextColor3 = Theme.Colors.Text,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			local switch = Utility.create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(40, 22),
				BackgroundColor3 = state and Theme.Colors.Accent or Theme.Colors.Element,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Parent = row,
			})
			makeCorner(switch, 11)
			makeStroke(switch, Theme.Colors.Stroke, 0.5)

			local knob = Utility.create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				Size = UDim2.fromOffset(16, 16),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 0,
				Parent = switch,
			})
			makeCorner(knob, 8)

			local function set(val)
				state = val
				if flag then Library.Flags[flag] = val end
				tween(switch, {BackgroundColor3 = state and Theme.Colors.Accent or Theme.Colors.Element})
				tween(knob, {Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)})
				task.spawn(callback, state)
			end

			switch.MouseButton1Click:Connect(function() set(not state) end)
			if flag then Library.Flags[flag] = state end
			if default then task.spawn(callback, state) end

			return {Set = set, Get = function() return state end}
		end

		function section:Checkbox(opts)
			opts = opts or {}
			local cName = opts.Name or "Checkbox"
			local default = opts.Default or false
			local flag = opts.Flag
			local callback = opts.Callback or function() end
			local state = default

			local row = Utility.create("TextButton", {
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				Parent = content,
			})

			local box = Utility.create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.fromOffset(20, 20),
				BackgroundColor3 = state and Theme.Colors.Accent or Theme.Colors.Element,
				BorderSizePixel = 0,
				Parent = row,
			})
			makeCorner(box, 5)
			makeStroke(box, state and Theme.Colors.AccentDim or Theme.Colors.Stroke, 0.3)

			local check = Utility.create("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Font = Theme.FontBold,
				Text = "✓",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 14,
				TextTransparency = state and 0 or 1,
				Parent = box,
			})

			local lbl = Utility.create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(28, 0),
				Size = UDim2.new(1, -28, 1, 0),
				Font = Theme.Font,
				Text = cName,
				TextColor3 = Theme.Colors.Text,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			local function set(val)
				state = val
				if flag then Library.Flags[flag] = val end
				tween(box, {BackgroundColor3 = state and Theme.Colors.Accent or Theme.Colors.Element})
				tween(check, {TextTransparency = state and 0 or 1})
				task.spawn(callback, state)
			end

			row.MouseButton1Click:Connect(function() set(not state) end)
			if flag then Library.Flags[flag] = state end
			if default then task.spawn(callback, state) end

			return {Set = set, Get = function() return state end}
		end

		function section:Slider(opts)
			opts = opts or {}
			local sName = opts.Name or "Slider"
			local min = opts.Min or 0
			local max = opts.Max or 100
			local default = math.clamp(opts.Default or min, min, max)
			local step = opts.Step or 1
			local suffix = opts.Suffix or ""
			local flag = opts.Flag
			local callback = opts.Callback or function() end
			local value = default

			local holderS = Utility.create("Frame", {
				Size = UDim2.new(1, 0, 0, 44),
				BackgroundTransparency = 1,
				Parent = content,
			})

			local top = Utility.create("Frame", {
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				Parent = holderS,
			})

			local lbl = Utility.create("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -60, 1, 0),
				Font = Theme.Font,
				Text = sName,
				TextColor3 = Theme.Colors.Text,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = top,
			})

			local valLabel = Utility.create("TextLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.new(0, 60, 1, 0),
				Font = Theme.FontMono,
				Text = tostring(value) .. suffix,
				TextColor3 = Theme.Colors.TextDim,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = top,
			})

			local track = Utility.create("Frame", {
				Position = UDim2.new(0, 0, 0, 28),
				Size = UDim2.new(1, 0, 0, 6),
				BackgroundColor3 = Theme.Colors.Element,
				BorderSizePixel = 0,
				Parent = holderS,
			})
			makeCorner(track, 3)

			local fill = Utility.create("Frame", {
				Size = UDim2.new((value - min) / math.max(max - min, 1), 0, 1, 0),
				BackgroundColor3 = Theme.Colors.Accent,
				BorderSizePixel = 0,
				Parent = track,
			})
			makeCorner(fill, 3)

			local knob = Utility.create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new((value - min) / math.max(max - min, 1), 0, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 0,
				Parent = track,
			})
			makeCorner(knob, 7)
			makeStroke(knob, Theme.Colors.Accent, 0.2)

			local dragging = false
			local function setFromInput(input)
				local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
				local raw = min + (max - min) * rel
				local stepped = math.floor(raw / step + 0.5) * step
				value = math.clamp(stepped, min, max)
				local pct = (value - min) / math.max(max - min, 1)
				fill.Size = UDim2.new(pct, 0, 1, 0)
				knob.Position = UDim2.new(pct, 0, 0.5, 0)
				valLabel.Text = tostring(value) .. suffix
				if flag then Library.Flags[flag] = value end
				task.spawn(callback, value)
			end

			track.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					setFromInput(input)
				end
			end)
			track.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end)
			UserInputService.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					setFromInput(input)
				end
			end)

			if flag then Library.Flags[flag] = value end
			if default ~= min then task.spawn(callback, value) end

			return {
				Set = function(v)
					value = math.clamp(v, min, max)
					local pct = (value - min) / math.max(max - min, 1)
					fill.Size = UDim2.new(pct, 0, 1, 0)
					knob.Position = UDim2.new(pct, 0, 0.5, 0)
					valLabel.Text = tostring(value) .. suffix
					if flag then Library.Flags[flag] = value end
					task.spawn(callback, value)
				end,
				Get = function() return value end,
			}
		end

		function section:Keybind(opts)
			opts = opts or {}
			local kName = opts.Name or "Keybind"
			local default = opts.Default or Enum.KeyCode.Unknown
			local callback = opts.Callback or function() end
			local key = default
			local listening = false

			local row = Utility.create("Frame", {
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = 1,
				Parent = content,
			})

			local lbl = Utility.create("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -90, 1, 0),
				Font = Theme.Font,
				Text = kName,
				TextColor3 = Theme.Colors.Text,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			local keyBtn = Utility.create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(84, 24),
				BackgroundColor3 = Theme.Colors.Element,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = Theme.FontMono,
				Text = key.Name or "None",
				TextColor3 = Theme.Colors.TextDim,
				TextSize = 12,
				Parent = row,
			})
			makeCorner(keyBtn, 5)
			makeStroke(keyBtn, Theme.Colors.Stroke, 0.6)

			keyBtn.MouseButton1Click:Connect(function()
				listening = true
				keyBtn.Text = "..."
				keyBtn.TextColor3 = Theme.Colors.Accent
			end)

			UserInputService.InputBegan:Connect(function(input, gpe)
				if listening then
					if input.UserInputType == Enum.UserInputType.Keyboard then
						key = input.KeyCode
						keyBtn.Text = key.Name
						keyBtn.TextColor3 = Theme.Colors.TextDim
						listening = false
					end
					return
				end
				if not gpe and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == key then
					task.spawn(callback, key)
				end
			end)

			return {Get = function() return key end}
		end

		return section
	end

	return tab
end

return Library