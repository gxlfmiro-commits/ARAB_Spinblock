--[[
	C.C. MENU  -  glass / monochrome UI for Roblox (Luau)

	UI only. Every control stores its value in Window.Flags[flag] and fires its Callback.
	Wire your own logic into the callbacks.

	RightShift = show / hide      Drag the top area = move window
	Icons are drawn from Frames, so nothing depends on an asset id.
	To use your own icons, paste ids into the Icons table below.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

------------------------------------------------------------------
-- LAYOUT CONSTANTS
------------------------------------------------------------------
local WIN_W, WIN_H = 760, 472
local SIDE_W = 176
local CONTENT_X = 206
local HEAD_H, ITEM_H = 38, 30

local LEFT = Enum.TextXAlignment.Left
local RIGHT = Enum.TextXAlignment.Right
local AUTO_X = Enum.AutomaticSize.X
local AUTO_Y = Enum.AutomaticSize.Y
local BY_ORDER = Enum.SortOrder.LayoutOrder
local WHITE = Color3.new(1, 1, 1)

------------------------------------------------------------------
-- THEME  (change colors here)
------------------------------------------------------------------
local Theme = {
	WindowTop = Color3.fromRGB(34, 34, 37),
	WindowBottom = Color3.fromRGB(10, 10, 11),
	Panel = Color3.fromRGB(30, 30, 33),
	CardTop = Color3.fromRGB(38, 38, 41),
	CardBottom = Color3.fromRGB(22, 22, 24),
	Control = Color3.fromRGB(40, 40, 44),
	ControlHover = Color3.fromRGB(54, 54, 59),
	Popup = Color3.fromRGB(26, 26, 29),
	Pill = Color3.fromRGB(30, 30, 33),
	PillOn = Color3.fromRGB(88, 88, 94),
	Line = Color3.fromRGB(255, 255, 255),
	Text = Color3.fromRGB(243, 243, 245),
	Sub = Color3.fromRGB(152, 152, 159),
	Dim = Color3.fromRGB(112, 112, 119),
	AccentA = Color3.fromRGB(238, 238, 242), -- gradient start (toggle on / slider fill)
	AccentB = Color3.fromRGB(146, 146, 156), -- gradient end
	Off = Color3.fromRGB(54, 54, 58),
	Knob = Color3.fromRGB(255, 255, 255),
	KnobOff = Color3.fromRGB(170, 170, 176),
	KnobIcon = Color3.fromRGB(24, 24, 26),
}

------------------------------------------------------------------
-- ICON IDS  (leave "" to use the built-in drawn icon)
-- Example: aimbot = 123456789  or  aimbot = "rbxassetid://123456789"
------------------------------------------------------------------
local Icons = {
	combat = "", aimbot = "", triggerbot = "", targeting = "",
	targets = "", response = "", limits = "",
	visuals = "", misc = "", exploits = "",
	gear = "", settings = "", user = "", arrow = "", keyboard = "",
	check = "", minus = "", plus = "", chevron = "",
}

local ShapeFor = {
	check = "check", minus = "minus", plus = "plus", chevron = "chevron", dot = "dot",
	combat = "target", aimbot = "target", targeting = "target", targets = "target",
	visuals = "rect", misc = "gear", gear = "gear", settings = "gear",
	exploits = "plusCircle", triggerbot = "chevronR", response = "chevronR",
	limits = "sliders", user = "user", keyboard = "keyboard", arrow = "arrow",
}

------------------------------------------------------------------
-- LOW LEVEL HELPERS
------------------------------------------------------------------
local Defaults = {
	Frame = { BorderSizePixel = 0 },
	CanvasGroup = { BorderSizePixel = 0 },
	ScrollingFrame = {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromRGB(120, 120, 128),
		ScrollBarImageTransparency = 0.3,
		CanvasSize = UDim2.new(),
	},
	TextLabel = {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		TextColor3 = Theme.Text,
		TextSize = 12,
	},
	TextButton = {
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Font = Enum.Font.GothamMedium,
		TextColor3 = Theme.Text,
		TextSize = 12,
	},
	ImageLabel = { BorderSizePixel = 0, BackgroundTransparency = 1 },
}

local function create(class, props, kids)
	local inst = Instance.new(class)
	local d = Defaults[class]
	if d then
		for k, v in pairs(d) do
			inst[k] = v
		end
	end
	local parent
	if props then
		for k, v in pairs(props) do
			if k == "Parent" then
				parent = v
			else
				inst[k] = v
			end
		end
	end
	if kids then
		for _, kid in ipairs(kids) do
			kid.Parent = inst
		end
	end
	inst.Parent = parent
	return inst
end

local function tween(inst, time, props, style, dir)
	local t = TweenService:Create(
		inst,
		TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

local function corner(parent, r)
	return create("UICorner", { CornerRadius = UDim.new(0, r), Parent = parent })
end

local function stroke(parent, color, transparency, thickness)
	return create("UIStroke", {
		Color = color,
		Transparency = transparency or 0,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

local function gradient(parent, c0, c1, rotation)
	return create("UIGradient", { Color = ColorSequence.new(c0, c1), Rotation = rotation or 90, Parent = parent })
end

local function pad(parent, l, t, r, b)
	return create("UIPadding", {
		PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t),
		PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b),
		Parent = parent,
	})
end

local function inside(gui, pos)
	local a, s = gui.AbsolutePosition, gui.AbsoluteSize
	return pos.X >= a.X and pos.X <= a.X + s.X and pos.Y >= a.Y and pos.Y <= a.Y + s.Y
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

------------------------------------------------------------------
-- DRAWN ICON SHAPES (no assets needed)
------------------------------------------------------------------
local function reg(parts, inst, prop)
	parts[#parts + 1] = { inst, prop }
end

local function bar(root, parts, cx, cy, len, th, rot)
	local b = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(cx, cy),
		Size = UDim2.fromOffset(len, th),
		Rotation = rot or 0,
		BackgroundColor3 = WHITE,
		Parent = root,
	})
	corner(b, th / 2)
	reg(parts, b, "BackgroundColor3")
	return b
end

local function disc(root, parts, cx, cy, d)
	local f = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(cx, cy),
		Size = UDim2.fromOffset(d, d),
		BackgroundColor3 = WHITE,
		Parent = root,
	})
	corner(f, d / 2)
	reg(parts, f, "BackgroundColor3")
	return f
end

local function ring(root, parts, cx, cy, d, th)
	local f = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(cx, cy),
		Size = UDim2.fromOffset(d, d),
		BackgroundTransparency = 1,
		Parent = root,
	})
	corner(f, d / 2)
	reg(parts, stroke(f, WHITE, 0, th), "Color")
	return f
end

local function box(root, parts, cx, cy, w, h, r, th)
	local f = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(cx, cy),
		Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1,
		Parent = root,
	})
	corner(f, r)
	reg(parts, stroke(f, WHITE, 0, th), "Color")
	return f
end

local Shapes = {}

function Shapes.check(root, S, parts)
	bar(root, parts, 0.29, 0.63, S * 0.31, S * 0.17, 45)
	bar(root, parts, 0.61, 0.52, S * 0.62, S * 0.17, -45)
end

function Shapes.minus(root, S, parts)
	bar(root, parts, 0.5, 0.5, S * 0.62, S * 0.17, 0)
end

function Shapes.plus(root, S, parts)
	bar(root, parts, 0.5, 0.5, S * 0.62, S * 0.17, 0)
	bar(root, parts, 0.5, 0.5, S * 0.62, S * 0.17, 90)
end

function Shapes.chevron(root, S, parts)
	bar(root, parts, 0.325, 0.525, S * 0.5, S * 0.16, 45)
	bar(root, parts, 0.675, 0.525, S * 0.5, S * 0.16, -45)
end

function Shapes.chevronR(root, S, parts)
	Shapes.chevron(root, S, parts)
	root.Rotation = -90
end

function Shapes.dot(root, S, parts)
	disc(root, parts, 0.5, 0.5, S * 0.4)
end

function Shapes.target(root, S, parts)
	ring(root, parts, 0.5, 0.5, S * 0.86, math.max(1, S * 0.11))
	disc(root, parts, 0.5, 0.5, S * 0.26)
end

function Shapes.rect(root, S, parts)
	local th = math.max(1, S * 0.11)
	box(root, parts, 0.5, 0.5, S * 0.92, S * 0.72, S * 0.16, th)
	bar(root, parts, 0.5, 0.38, S * 0.8, th, 0)
end

function Shapes.gear(root, S, parts)
	ring(root, parts, 0.5, 0.5, S * 0.82, math.max(1, S * 0.12))
	disc(root, parts, 0.5, 0.5, S * 0.26)
end

function Shapes.plusCircle(root, S, parts)
	local th = math.max(1, S * 0.11)
	ring(root, parts, 0.5, 0.5, S * 0.9, th)
	bar(root, parts, 0.5, 0.5, S * 0.46, th, 0)
	bar(root, parts, 0.5, 0.5, S * 0.46, th, 90)
end

function Shapes.sliders(root, S, parts)
	local th = math.max(1, S * 0.11)
	bar(root, parts, 0.5, 0.3, S * 0.86, th, 0)
	bar(root, parts, 0.5, 0.7, S * 0.86, th, 0)
	disc(root, parts, 0.3, 0.3, S * 0.32)
	disc(root, parts, 0.7, 0.7, S * 0.32)
end

function Shapes.user(root, S, parts)
	disc(root, parts, 0.5, 0.32, S * 0.38)
	local body = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.8),
		Size = UDim2.fromOffset(S * 0.78, S * 0.3),
		BackgroundColor3 = WHITE,
		Parent = root,
	})
	corner(body, S * 0.15)
	reg(parts, body, "BackgroundColor3")
end

function Shapes.keyboard(root, S, parts)
	local th = math.max(1, S * 0.1)
	box(root, parts, 0.5, 0.5, S, S * 0.68, S * 0.14, th)
	bar(root, parts, 0.5, 0.4, S * 0.6, th, 0)
	bar(root, parts, 0.5, 0.62, S * 0.34, th, 0)
end

function Shapes.arrow(root, S, parts)
	local th = math.max(1, S * 0.13)
	bar(root, parts, 0.5, 0.5, S * 0.79, th, -45)
	bar(root, parts, 0.6, 0.22, S * 0.36, th, 0)
	bar(root, parts, 0.78, 0.4, S * 0.36, th, 90)
end

local function makeIcon(parent, key, size, color, pos)
	local ic = { Parts = {} }
	local asset = Icons[key]
	if asset ~= nil and tostring(asset) ~= "" then
		local s = tostring(asset)
		if not string.find(s, "rbxasset") then
			s = "rbxassetid://" .. s
		end
		ic.Gui = create("ImageLabel", { Size = UDim2.fromOffset(size, size), Image = s, Parent = parent })
		reg(ic.Parts, ic.Gui, "ImageColor3")
	else
		ic.Gui = create("Frame", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Parent = parent })
		local builder = Shapes[ShapeFor[key] or "dot"]
		builder(ic.Gui, size, ic.Parts)
	end
	ic.Gui.AnchorPoint = Vector2.new(0.5, 0.5)
	ic.Gui.Position = pos or UDim2.fromScale(0.5, 0.5)
	ic.Scale = create("UIScale", { Parent = ic.Gui })

	function ic.SetColor(c)
		for _, p in ipairs(ic.Parts) do
			p[1][p[2]] = c
		end
	end
	function ic.Tint(c, t)
		for _, p in ipairs(ic.Parts) do
			tween(p[1], t or 0.18, { [p[2]] = c })
		end
	end

	ic.SetColor(color)
	return ic
end

------------------------------------------------------------------
-- MOUNTING
------------------------------------------------------------------
local function getHost()
	local ok, res = pcall(function()
		return gethui()
	end)
	if ok and typeof(res) == "Instance" then
		return res
	end
	local ok2, core = pcall(function()
		local c = game:GetService("CoreGui")
		local probe = Instance.new("Folder")
		probe.Parent = c
		probe:Destroy()
		return c
	end)
	if ok2 and core then
		return core
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

------------------------------------------------------------------
-- WINDOW
------------------------------------------------------------------
local function CreateWindow(opts)
	opts = opts or {}
	local W = { Flags = {}, Elements = {}, Connections = {}, Visible = false }
	local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift
	local openDropdown = nil

	local function connect(signal, fn)
		local c = signal:Connect(fn)
		table.insert(W.Connections, c)
		return c
	end

	-- gui root -----------------------------------------------------
	local guiName = opts.Name or "CCMenu"
	local gui = create("ScreenGui", {
		Name = guiName,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = false,
		DisplayOrder = 999,
	})
	local host = getHost()
	local old = host:FindFirstChild(guiName)
	if old then
		old:Destroy()
	end
	gui.Parent = host

	local holder = create("Frame", {
		Name = "Holder",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	local main = create("Frame", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(WIN_W, WIN_H),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.03,
		Parent = holder,
	})
	local uiScale = create("UIScale", { Parent = main })
	corner(main, 18)
	gradient(main, Theme.WindowTop, Theme.WindowBottom, 125)
	stroke(main, Theme.Line, 0.88)

	-- glossy sheen
	local sheen = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0,
		Parent = main,
	})
	corner(sheen, 18)
	create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.93),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = sheen,
	})

	-- scale fit + open animation ------------------------------------
	local fit, anim = 1, 0.9
	local function applyScale()
		uiScale.Scale = fit * anim
	end
	local function refit()
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		fit = math.clamp(math.min(vp.X / (WIN_W + 40), vp.Y / (WIN_H + 90)), 0.45, 1)
		applyScale()
	end
	refit()
	if workspace.CurrentCamera then
		connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), refit)
	end
	local animV = create("NumberValue", { Value = 0.9, Parent = gui })
	animV.Changed:Connect(function(v)
		anim = v
		applyScale()
	end)

	function W:SetVisible(v)
		W.Visible = v
		if v then
			holder.Visible = true
			tween(animV, 0.35, { Value = 1 }, Enum.EasingStyle.Back)
		else
			if openDropdown then
				openDropdown.Close()
			end
			tween(animV, 0.2, { Value = 0.9 })
			task.delay(0.2, function()
				if not W.Visible then
					holder.Visible = false
				end
			end)
		end
	end

	function W:Destroy()
		for _, c in ipairs(W.Connections) do
			c:Disconnect()
		end
		gui:Destroy()
	end

	function W:Set(flag, value)
		local e = W.Elements[flag]
		if e then
			e:Set(value)
		end
	end

	-- overlay (dropdown popups live here, never clipped) -------------
	local overlay = create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 100,
		Parent = main,
	})
	local function closeDropdown()
		if openDropdown then
			openDropdown.Close()
		end
	end

	-- window drag ------------------------------------------------------
	local dragBar = create("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, Parent = main })
	dragBar.InputBegan:Connect(function(input)
		if isPress(input) then
			local start, origin = input.Position, holder.Position
			W.Drag = function(i)
				local d = i.Position - start
				holder.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
			end
		end
	end)

	-- ====================== SIDEBAR ====================================
	local sidebar = create("Frame", {
		Name = "Sidebar",
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(SIDE_W, WIN_H - 28),
		BackgroundTransparency = 1,
		Parent = main,
	})
	local logo = create("TextLabel", {
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -6, 0, 34),
		Text = opts.Title or "NOVA",
		Font = Enum.Font.GothamBlack,
		TextSize = 30,
		TextXAlignment = LEFT,
		TextColor3 = WHITE,
		Parent = sidebar,
	})
	gradient(logo, Color3.fromRGB(255, 255, 255), Color3.fromRGB(118, 118, 128), 90)
	create("TextLabel", {
		Position = UDim2.fromOffset(8, 33),
		Size = UDim2.new(1, -8, 0, 14),
		Text = opts.SubTitle or "",
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = Theme.Sub,
		TextXAlignment = LEFT,
		Parent = sidebar,
	})

	local catList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 66),
		Size = UDim2.new(1, 0, 0, WIN_H - 28 - 66 - 58),
		AutomaticCanvasSize = AUTO_Y,
		ScrollBarThickness = 0,
		Parent = sidebar,
	})
	create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = BY_ORDER, Parent = catList })

	-- user card
	local user = opts.User or {}
	local userCard = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.4,
		Parent = sidebar,
	})
	corner(userCard, 16)
	stroke(userCard, Theme.Line, 0.93)
	local av = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.Control,
		Parent = userCard,
	})
	corner(av, 14)
	stroke(av, Theme.Line, 0.9)
	makeIcon(av, "user", 14, Theme.Text)
	create("TextLabel", {
		Position = UDim2.fromOffset(44, 7),
		Size = UDim2.new(1, -84, 0, 16),
		Text = user.Name or LocalPlayer.DisplayName,
		Font = Enum.Font.GothamBold,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = userCard,
	})
	create("TextLabel", {
		Position = UDim2.fromOffset(44, 23),
		Size = UDim2.new(1, -84, 0, 12),
		Text = user.Sub or "",
		TextSize = 9,
		TextColor3 = Theme.Dim,
		TextXAlignment = LEFT,
		Parent = userCard,
	})
	local go = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -9, 0.5, 0),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = Theme.Control,
		Parent = userCard,
	})
	corner(go, 13)
	stroke(go, Theme.Line, 0.92)
	local goIcon = makeIcon(go, "arrow", 11, Theme.Sub)
	go.MouseEnter:Connect(function()
		goIcon.Tint(Theme.Text, 0.15)
	end)
	go.MouseLeave:Connect(function()
		goIcon.Tint(Theme.Sub, 0.15)
	end)
	go.MouseButton1Click:Connect(function()
		if opts.OnUserClick then
			opts.OnUserClick()
		end
	end)

	-- ====================== TOP BAR / CONTENT ============================
	local contentW = WIN_W - CONTENT_X - 14
	local tabBar = create("Frame", {
		Position = UDim2.fromOffset(CONTENT_X, 14),
		Size = UDim2.fromOffset(contentW, 32),
		BackgroundTransparency = 1,
		Parent = main,
	})
	local pillHolder = create("Frame", { Size = UDim2.new(1, -44, 1, 0), BackgroundTransparency = 1, Parent = tabBar })
	local sBtn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.3,
		Parent = tabBar,
	})
	corner(sBtn, 15)
	stroke(sBtn, Theme.Line, 0.92)
	local sIcon = makeIcon(sBtn, "settings", 14, Theme.Sub)
	sBtn.MouseEnter:Connect(function()
		sIcon.Tint(Theme.Text, 0.15)
	end)
	sBtn.MouseLeave:Connect(function()
		sIcon.Tint(Theme.Sub, 0.15)
	end)
	sBtn.MouseButton1Click:Connect(function()
		if opts.OnSettings then
			opts.OnSettings()
		end
	end)

	local pagesHolder = create("Frame", {
		Position = UDim2.fromOffset(CONTENT_X, 58),
		Size = UDim2.fromOffset(contentW, WIN_H - 58 - 14),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = main,
	})

	local function showTab(tab)
		tab.Root.Position = UDim2.fromOffset(0, 12)
		tab.Root.GroupTransparency = 1
		tab.Root.Visible = true
		tween(tab.Root, 0.4, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 })
	end

	------------------------------------------------------------------
	-- CONTROLS
	------------------------------------------------------------------
	local function makeFire(o)
		return function(v)
			if o.Flag then
				W.Flags[o.Flag] = v
			end
			if o.Callback then
				task.spawn(o.Callback, v)
			end
		end
	end

	local function mkLabel(parent, text, reserve)
		return create("TextLabel", {
			Size = UDim2.new(1, -(reserve or 0), 1, 0),
			Text = text or "",
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = parent,
		})
	end

	-- toggle: gradient track, knob with animated check / minus ----------
	local function buildToggle(parent, default, onChange, rightOffset)
		local TW, TH, KS = 38, 20, 16
		local t = { State = default and true or false }

		local track = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -(rightOffset or 0), 0.5, 0),
			Size = UDim2.fromOffset(TW, TH),
			BackgroundColor3 = Theme.Off,
			Parent = parent,
		})
		corner(track, TH / 2)
		local tstroke = stroke(track, Theme.Line, 0.9)
		local fill = create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 1,
			Parent = track,
		})
		corner(fill, TH / 2)
		gradient(fill, Theme.AccentA, Theme.AccentB, 0)

		local knob = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 2, 0.5, 0),
			Size = UDim2.fromOffset(KS, KS),
			BackgroundColor3 = Theme.KnobOff,
			Parent = track,
		})
		corner(knob, KS / 2)
		local minus = makeIcon(knob, "minus", 8, Theme.KnobIcon)
		local check = makeIcon(knob, "check", 10, Theme.KnobIcon)
		check.Scale.Scale = 0.01

		local function render(animate)
			local d = animate and 0.28 or 0
			local on = t.State
			tween(knob, d, {
				Position = on and UDim2.new(1, -KS - 2, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
				BackgroundColor3 = on and Theme.Knob or Theme.KnobOff,
			})
			tween(fill, d, { BackgroundTransparency = on and 0 or 1 })
			tween(tstroke, d, { Transparency = on and 0.55 or 0.9 })
			tween(check.Scale, d, { Scale = on and 1 or 0.01 }, on and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
			tween(minus.Scale, d, { Scale = on and 0.01 or 1 }, on and Enum.EasingStyle.Quint or Enum.EasingStyle.Back)
		end

		function t:Set(v, silent)
			v = v and true or false
			if v == t.State then
				return
			end
			t.State = v
			render(true)
			if not silent and onChange then
				onChange(v)
			end
		end

		track.MouseButton1Click:Connect(function()
			t:Set(not t.State)
		end)
		render(false)
		t.Gui = track
		return t
	end

	local function gearButton(parent, callback)
		local b = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(20, 20),
			BackgroundColor3 = Theme.Control,
			Parent = parent,
		})
		corner(b, 10)
		stroke(b, Theme.Line, 0.92)
		local ic = makeIcon(b, "gear", 11, Theme.Sub)
		b.MouseEnter:Connect(function()
			ic.Tint(Theme.Text, 0.15)
			tween(b, 0.15, { BackgroundColor3 = Theme.ControlHover })
		end)
		b.MouseLeave:Connect(function()
			ic.Tint(Theme.Sub, 0.15)
			tween(b, 0.15, { BackgroundColor3 = Theme.Control })
		end)
		b.MouseButton1Click:Connect(function()
			if type(callback) == "function" then
				callback()
			end
		end)
		return b
	end

	-- dropdown --------------------------------------------------------------
	local function buildDropdown(parent, o, fire)
		local options = o.Options or {}
		local d = { Value = o.Default or options[1] }

		local btn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(o.Width or 98, 24),
			BackgroundColor3 = Theme.Control,
			Parent = parent,
		})
		corner(btn, 8)
		local bstroke = stroke(btn, Theme.Line, 0.92)
		local txt = create("TextLabel", {
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -28, 1, 0),
			Text = tostring(d.Value),
			TextSize = 11,
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = btn,
		})
		local arrow = makeIcon(btn, "chevron", 8, Theme.Sub, UDim2.new(1, -12, 0.5, 0))
		local popup = nil

		local function close()
			if not popup then
				return
			end
			local p = popup
			popup = nil
			if openDropdown and openDropdown.Button == btn then
				openDropdown = nil
			end
			tween(arrow.Gui, 0.2, { Rotation = 0 })
			tween(bstroke, 0.2, { Transparency = 0.92 })
			tween(p, 0.18, { Size = UDim2.fromOffset(p.Size.X.Offset, 0) })
			task.delay(0.2, function()
				p:Destroy()
			end)
		end

		local function open()
			closeDropdown()
			local sc = uiScale.Scale
			local rel = (btn.AbsolutePosition - main.AbsolutePosition) / sc
			local w = btn.AbsoluteSize.X / sc
			local h = #options * 26 + 6
			popup = create("Frame", {
				Position = UDim2.fromOffset(rel.X, rel.Y + btn.AbsoluteSize.Y / sc + 4),
				Size = UDim2.fromOffset(w, 0),
				BackgroundColor3 = Theme.Popup,
				ClipsDescendants = true,
				Parent = overlay,
			})
			corner(popup, 10)
			stroke(popup, Theme.Line, 0.86)
			pad(popup, 4, 4, 4, 4)
			create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = BY_ORDER, Parent = popup })
			for i, opt in ipairs(options) do
				local selected = (opt == d.Value)
				local it = create("TextButton", {
					Size = UDim2.new(1, 0, 0, 24),
					BackgroundColor3 = WHITE,
					BackgroundTransparency = selected and 0.9 or 1,
					LayoutOrder = i,
					Parent = popup,
				})
				corner(it, 7)
				create("TextLabel", {
					Position = UDim2.fromOffset(8, 0),
					Size = UDim2.new(1, -16, 1, 0),
					Text = tostring(opt),
					TextSize = 11,
					TextXAlignment = LEFT,
					TextColor3 = selected and Theme.Text or Theme.Sub,
					Parent = it,
				})
				it.MouseEnter:Connect(function()
					if not selected then
						tween(it, 0.12, { BackgroundTransparency = 0.94 })
					end
				end)
				it.MouseLeave:Connect(function()
					if not selected then
						tween(it, 0.12, { BackgroundTransparency = 1 })
					end
				end)
				it.MouseButton1Click:Connect(function()
					d:Set(opt)
					close()
				end)
			end
			tween(popup, 0.22, { Size = UDim2.fromOffset(w, h) })
			tween(arrow.Gui, 0.2, { Rotation = 180 })
			tween(bstroke, 0.2, { Transparency = 0.7 })
			openDropdown = { Button = btn, Popup = popup, Close = close }
		end

		btn.MouseButton1Click:Connect(function()
			if popup then
				close()
			else
				open()
			end
		end)

		function d:Set(v, silent)
			d.Value = v
			txt.Text = tostring(v)
			if not silent then
				fire(v)
			end
		end
		return d
	end

	-- slider ----------------------------------------------------------------
	local function buildSlider(row, o, fire)
		local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
		local suffix = o.Suffix or ""
		local decimals = 0
		do
			local s = step
			while math.abs(s - math.floor(s + 1e-9)) > 1e-9 and decimals < 4 do
				s = s * 10
				decimals = decimals + 1
			end
		end
		local function snap(v)
			v = math.clamp(v, min, max)
			v = min + math.floor((v - min) / step + 0.5) * step
			v = tonumber(string.format("%." .. decimals .. "f", v))
			return math.clamp(v, min, max)
		end

		local s = { Value = snap(o.Default or min) }

		mkLabel(row, o.Name, 70).Size = UDim2.new(1, -70, 0, 16)
		local valueLabel = create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.fromOffset(68, 16),
			TextXAlignment = RIGHT,
			Font = Enum.Font.GothamBold,
			Parent = row,
		})

		local barF = create("Frame", {
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Parent = row,
		})

		local function stepper(anchorX, kind, delta)
			local b = create("TextButton", {
				AnchorPoint = Vector2.new(anchorX, 0.5),
				Position = UDim2.new(anchorX, 0, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				BackgroundColor3 = Theme.Control,
				Parent = barF,
			})
			corner(b, 7)
			stroke(b, Theme.Line, 0.92)
			local ic = makeIcon(b, kind, 8, Theme.Sub)
			b.MouseEnter:Connect(function()
				ic.Tint(Theme.Text, 0.12)
			end)
			b.MouseLeave:Connect(function()
				ic.Tint(Theme.Sub, 0.12)
			end)
			b.MouseButton1Click:Connect(function()
				s:Set(s.Value + delta * step, false, true)
			end)
		end
		stepper(0, "minus", -1)
		stepper(1, "plus", 1)

		local track = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 20, 0.5, 0),
			Size = UDim2.new(1, -40, 0, 4),
			BackgroundColor3 = Theme.Off,
			Parent = barF,
		})
		corner(track, 2)
		local fill = create("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, Parent = track })
		corner(fill, 2)
		gradient(fill, Theme.AccentB, Theme.AccentA, 0)
		local knob = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(11, 11),
			BackgroundColor3 = Theme.Knob,
			Parent = track,
		})
		corner(knob, 6)

		local function render(t)
			local a = (s.Value - min) / (max - min)
			valueLabel.Text = string.format("%." .. decimals .. "f", s.Value) .. suffix
			if t and t > 0 then
				tween(fill, t, { Size = UDim2.fromScale(a, 1) })
				tween(knob, t, { Position = UDim2.fromScale(a, 0.5) })
			else
				fill.Size = UDim2.fromScale(a, 1)
				knob.Position = UDim2.fromScale(a, 0.5)
			end
		end

		function s:Set(v, silent, animate)
			v = snap(v)
			local changed = (v ~= s.Value)
			s.Value = v
			render(animate and 0.18 or 0)
			if changed and not silent then
				fire(v)
			end
		end

		local function setFromX(x)
			local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			s:Set(min + a * (max - min))
		end

		local hit = create("TextButton", {
			Position = UDim2.fromOffset(16, 0),
			Size = UDim2.new(1, -32, 1, 0),
			BackgroundTransparency = 1,
			Parent = barF,
		})
		hit.InputBegan:Connect(function(input)
			if isPress(input) then
				setFromX(input.Position.X)
				tween(knob, 0.15, { Size = UDim2.fromOffset(14, 14) })
				W.Drag = function(i)
					setFromX(i.Position.X)
				end
				W.DragEnd = function()
					tween(knob, 0.15, { Size = UDim2.fromOffset(11, 11) })
				end
			end
		end)

		render(0)
		return s
	end

	-- keybind ---------------------------------------------------------------
	local function buildKeybind(r, o, fire)
		local kb = { Value = o.Default }
		local btn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(78, 22),
			BackgroundColor3 = Theme.Control,
			Parent = r,
		})
		corner(btn, 8)
		local bstroke = stroke(btn, Theme.Line, 0.92)
		kb.Label = create("TextLabel", {
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -28, 1, 0),
			Text = kb.Value and kb.Value.Name or "None",
			TextSize = 11,
			TextColor3 = Theme.Sub,
			TextXAlignment = LEFT,
			Parent = btn,
		})
		makeIcon(btn, "keyboard", 12, Theme.Dim, UDim2.new(1, -14, 0.5, 0))

		function kb:Set(key, silent)
			kb.Value = key
			kb.Label.Text = key and key.Name or "None"
			tween(kb.Label, 0.15, { TextColor3 = Theme.Sub })
			tween(bstroke, 0.15, { Transparency = 0.92 })
			if not silent then
				fire(key)
			end
		end

		btn.MouseButton1Click:Connect(function()
			if W.Listening == kb then
				W.Listening = nil
				kb:Set(kb.Value, true)
				return
			end
			W.Listening = kb
			kb.Label.Text = "..."
			tween(kb.Label, 0.15, { TextColor3 = Theme.Text })
			tween(bstroke, 0.15, { Transparency = 0.6 })
		end)
		return kb
	end

	------------------------------------------------------------------
	-- GLOBAL INPUT
	------------------------------------------------------------------
	connect(UserInputService.InputBegan, function(input, processed)
		if W.Listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				local kb = W.Listening
				W.Listening = nil
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
					kb:Set(nil)
				else
					kb:Set(input.KeyCode)
				end
			end
			return
		end
		if not processed and input.KeyCode == toggleKey then
			W:SetVisible(not W.Visible)
			return
		end
		if openDropdown and isPress(input) then
			local p = input.Position
			if not inside(openDropdown.Popup, p) and not inside(openDropdown.Button, p) then
				closeDropdown()
			end
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if W.Drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			W.Drag(input)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if isPress(input) then
			if W.DragEnd then
				W.DragEnd()
			end
			W.Drag = nil
			W.DragEnd = nil
		end
	end)

	------------------------------------------------------------------
	-- CATEGORIES -> PAGES -> TABS -> CARDS
	------------------------------------------------------------------
	local categories = {}

	function W:SelectPage(page)
		if W.ActivePage == page then
			return
		end
		local prev = W.ActivePage
		if prev then
			prev:SetActive(false)
			prev.PillRow.Visible = false
			if prev.ActiveTab then
				prev.ActiveTab.Root.Visible = false
			end
		end
		W.ActivePage = page
		page:SetActive(true)
		page.PillRow.Visible = true
		if page.ActiveTab then
			showTab(page.ActiveTab)
		end
	end

	function W:AddCategory(name, iconKey, expanded)
		local cat = { Pages = {}, Expanded = expanded and true or false }
		categories[#categories + 1] = cat

		local frame = create("Frame", {
			Size = UDim2.new(1, 0, 0, HEAD_H),
			BackgroundColor3 = Theme.Panel,
			BackgroundTransparency = 0.5,
			ClipsDescendants = true,
			LayoutOrder = #categories,
			Parent = catList,
		})
		corner(frame, 14)
		stroke(frame, Theme.Line, 0.93)

		local head = create("TextButton", { Size = UDim2.new(1, 0, 0, HEAD_H), BackgroundTransparency = 1, Parent = frame })
		local hIcon = makeIcon(head, iconKey, 14, Theme.Text, UDim2.fromOffset(21, HEAD_H / 2))
		create("TextLabel", {
			Position = UDim2.fromOffset(40, 0),
			Size = UDim2.new(1, -72, 1, 0),
			Text = name,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextXAlignment = LEFT,
			Parent = head,
		})
		local chev = makeIcon(head, "chevron", 10, Theme.Sub, UDim2.new(1, -18, 0.5, 0))

		local items = create("Frame", {
			Position = UDim2.fromOffset(0, HEAD_H),
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			Parent = frame,
		})
		pad(items, 8, 0, 8, 0)
		create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = BY_ORDER, Parent = items })

		local function targetHeight()
			if cat.Expanded then
				return HEAD_H + #cat.Pages * (ITEM_H + 2) + 8
			end
			return HEAD_H
		end

		function cat:Refresh(animate)
			local d = animate and 0.35 or 0
			tween(frame, d, {
				Size = UDim2.new(1, 0, 0, targetHeight()),
				BackgroundTransparency = cat.Expanded and 0.22 or 0.5,
			})
			tween(chev.Gui, animate and 0.3 or 0, { Rotation = cat.Expanded and 0 or -90 })
		end

		head.MouseButton1Click:Connect(function()
			cat.Expanded = not cat.Expanded
			cat:Refresh(true)
		end)
		head.MouseEnter:Connect(function()
			chev.Tint(Theme.Text, 0.15)
		end)
		head.MouseLeave:Connect(function()
			chev.Tint(Theme.Sub, 0.15)
		end)

		function cat:AddPage(pname, picon)
			local page = { Name = pname, Tabs = {} }
			cat.Pages[#cat.Pages + 1] = page

			local item = create("TextButton", {
				Size = UDim2.new(1, 0, 0, ITEM_H),
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 1,
				LayoutOrder = #cat.Pages,
				Parent = items,
			})
			corner(item, 10)
			gradient(item, Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 150, 158), 0)
			local pic = makeIcon(item, picon, 12, Theme.Dim, UDim2.fromOffset(17, ITEM_H / 2))
			local plabel = create("TextLabel", {
				Position = UDim2.fromOffset(34, 0),
				Size = UDim2.new(1, -54, 1, 0),
				Text = pname,
				TextColor3 = Theme.Dim,
				TextXAlignment = LEFT,
				Parent = item,
			})
			local dot = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(5, 5),
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 1,
				Parent = item,
			})
			corner(dot, 3)

			page.PillRow = create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Visible = false,
				Parent = pillHolder,
			})
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
				SortOrder = BY_ORDER,
				Parent = page.PillRow,
			})

			function page:SetActive(on)
				tween(item, 0.25, { BackgroundTransparency = on and 0.88 or 1 })
				tween(plabel, 0.25, { TextColor3 = on and Theme.Text or Theme.Dim })
				pic.Tint(on and Theme.Text or Theme.Dim, 0.25)
				tween(dot, 0.25, { BackgroundTransparency = on and 0 or 1 })
			end

			item.MouseEnter:Connect(function()
				if W.ActivePage ~= page then
					tween(plabel, 0.15, { TextColor3 = Theme.Sub })
					pic.Tint(Theme.Sub, 0.15)
				end
			end)
			item.MouseLeave:Connect(function()
				if W.ActivePage ~= page then
					tween(plabel, 0.15, { TextColor3 = Theme.Dim })
					pic.Tint(Theme.Dim, 0.15)
				end
			end)
			item.MouseButton1Click:Connect(function()
				W:SelectPage(page)
			end)

			function page:SelectTab(tab)
				if page.ActiveTab == tab then
					return
				end
				local prev = page.ActiveTab
				if prev then
					prev:SetActive(false)
					prev.Root.Visible = false
				end
				page.ActiveTab = tab
				tab:SetActive(true)
				if W.ActivePage == page then
					showTab(tab)
				end
			end

			function page:AddTab(tname, ticon)
				local tab = { Name = tname }
				page.Tabs[#page.Tabs + 1] = tab

				local pill = create("TextButton", {
					Size = UDim2.fromOffset(0, 30),
					AutomaticSize = AUTO_X,
					BackgroundColor3 = Theme.Pill,
					LayoutOrder = #page.Tabs,
					Parent = page.PillRow,
				})
				corner(pill, 15)
				local pillStroke = stroke(pill, Theme.Line, 0.92)
				gradient(pill, WHITE, Color3.fromRGB(150, 150, 156), 90)
				pad(pill, 14, 0, 16, 0)
				create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 7),
					SortOrder = BY_ORDER,
					Parent = pill,
				})
				local ih = create("Frame", { Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, LayoutOrder = 1, Parent = pill })
				local picon2 = makeIcon(ih, ticon, 12, Theme.Sub)
				local tlabel = create("TextLabel", {
					Size = UDim2.fromOffset(0, 30),
					AutomaticSize = AUTO_X,
					Text = tname,
					TextColor3 = Theme.Sub,
					LayoutOrder = 2,
					Parent = pill,
				})

				function tab:SetActive(on)
					tween(pill, 0.25, { BackgroundColor3 = on and Theme.PillOn or Theme.Pill })
					tween(pillStroke, 0.25, { Transparency = on and 0.8 or 0.92 })
					tween(tlabel, 0.25, { TextColor3 = on and Theme.Text or Theme.Sub })
					picon2.Tint(on and Theme.Text or Theme.Sub, 0.25)
				end
				pill.MouseButton1Click:Connect(function()
					page:SelectTab(tab)
				end)

				-- tab content
				tab.Root = create("CanvasGroup", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Visible = false,
					GroupTransparency = 1,
					Parent = pagesHolder,
				})
				local scroll = create("ScrollingFrame", {
					Size = UDim2.fromScale(1, 1),
					AutomaticCanvasSize = AUTO_Y,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					Parent = tab.Root,
				})
				pad(scroll, 0, 0, 6, 6)
				create("UIListLayout", { SortOrder = BY_ORDER, Parent = scroll })
				local cols = create("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = AUTO_Y,
					BackgroundTransparency = 1,
					Parent = scroll,
				})
				tab.Left = create("Frame", {
					Size = UDim2.new(0.5, -6, 0, 0),
					AutomaticSize = AUTO_Y,
					BackgroundTransparency = 1,
					Parent = cols,
				})
				tab.Right = create("Frame", {
					Position = UDim2.new(0.5, 6, 0, 0),
					Size = UDim2.new(0.5, -6, 0, 0),
					AutomaticSize = AUTO_Y,
					BackgroundTransparency = 1,
					Parent = cols,
				})
				create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = BY_ORDER, Parent = tab.Left })
				create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = BY_ORDER, Parent = tab.Right })

				tab:SetActive(false)
				local cardCount = 0

				function tab:AddCard(copts)
					copts = copts or {}
					cardCount = cardCount + 1
					local column = (copts.Column == "Right") and tab.Right or tab.Left
					local card = { }

					local frameC = create("Frame", {
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = AUTO_Y,
						BackgroundColor3 = WHITE,
						LayoutOrder = cardCount,
						Parent = column,
					})
					corner(frameC, 14)
					gradient(frameC, Theme.CardTop, Theme.CardBottom, 90)
					stroke(frameC, Theme.Line, 0.92)
					pad(frameC, 14, 14, 14, 14)
					create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = BY_ORDER, Parent = frameC })

					local header = create("Frame", {
						Size = UDim2.new(1, 0, 0, 32),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
						Parent = frameC,
					})
					create("TextLabel", {
						Size = UDim2.new(1, -52, 0, 16),
						Text = copts.Title or "",
						Font = Enum.Font.GothamBold,
						TextSize = 13,
						TextXAlignment = LEFT,
						Parent = header,
					})
					create("TextLabel", {
						Position = UDim2.fromOffset(0, 17),
						Size = UDim2.new(1, -52, 0, 14),
						Text = copts.Subtitle or "",
						TextSize = 10,
						TextColor3 = Theme.Dim,
						TextXAlignment = LEFT,
						TextTruncate = Enum.TextTruncate.AtEnd,
						Parent = header,
					})
					if copts.Toggle then
						local ht = buildToggle(header, copts.Default, makeFire(copts), 0)
						ht.Gui.Position = UDim2.new(1, 0, 0, 14)
						if copts.Flag then
							W.Flags[copts.Flag] = ht.State
							W.Elements[copts.Flag] = ht
						end
						card.Toggle = ht
					end

					local body = create("Frame", {
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = AUTO_Y,
						BackgroundTransparency = 1,
						LayoutOrder = 2,
						Parent = frameC,
					})
					create("UIListLayout", { Padding = UDim.new(0, 11), SortOrder = BY_ORDER, Parent = body })
					card.Body = body

					local order = 0
					local function newRow(h)
						order = order + 1
						return create("Frame", {
							Size = UDim2.new(1, 0, 0, h),
							BackgroundTransparency = 1,
							LayoutOrder = order,
							Parent = body,
						})
					end
					local function store(o, element, value)
						if o.Flag then
							W.Flags[o.Flag] = value
							W.Elements[o.Flag] = element
						end
					end

					function card:AddToggle(o)
						local r = newRow(22)
						mkLabel(r, o.Name, 90)
						local off = 0
						if o.Gear then
							gearButton(r, o.Gear)
							off = 28
						end
						local t = buildToggle(r, o.Default, makeFire(o), off)
						store(o, t, t.State)
						return t
					end

					function card:AddSlider(o)
						local r = newRow(40)
						local s = buildSlider(r, o, makeFire(o))
						store(o, s, s.Value)
						return s
					end

					function card:AddDropdown(o)
						local r = newRow(24)
						mkLabel(r, o.Name, (o.Width or 98) + 8)
						local d = buildDropdown(r, o, makeFire(o))
						store(o, d, d.Value)
						return d
					end

					function card:AddKeybind(o)
						local r = newRow(22)
						mkLabel(r, o.Name, 90)
						local kb = buildKeybind(r, o, makeFire(o))
						store(o, kb, kb.Value)
						return kb
					end

					return card
				end

				if not page.ActiveTab then
					page:SelectTab(tab)
				end
				return tab
			end

			if not W.ActivePage then
				W:SelectPage(page)
			end
			cat:Refresh(false)
			if cat.Expanded then
				cat:Refresh(true)
			end
			return page
		end

		cat:Refresh(false)
		return cat
	end

	W:SetVisible(true)
	return W
end

------------------------------------------------------------------
-- DEMO  (layout copied from the reference screenshot)
-- Delete everything below this line to use the library on its own.
------------------------------------------------------------------
local Window = CreateWindow({
	Title = "NOVA",
	SubTitle = "bypass",
	User = { Name = LocalPlayer.DisplayName, Sub = "Days left: 15" },
	ToggleKey = Enum.KeyCode.RightShift,
})

-- Combat ---------------------------------------------------------
local combat = Window:AddCategory("Combat", "combat", true)
local aimbot = combat:AddPage("Aimbot", "aimbot")
local trigger = combat:AddPage("Triggerbot", "triggerbot")
local targeting = combat:AddPage("Targeting", "targeting")

-- Aimbot / Targets
local targets = aimbot:AddTab("Targets", "targets")

local sel = targets:AddCard({
	Title = "Target Selection", Subtitle = "Choose which targets assistance follows",
	Toggle = true, Default = true, Flag = "targetSelection", Column = "Left",
})
sel:AddToggle({ Name = "Visible Targets", Default = true, Gear = function() end, Flag = "visibleTargets" })
sel:AddToggle({ Name = "Skip Teammates", Default = true, Flag = "skipTeammates" })
sel:AddToggle({ Name = "Prefer Nearest", Default = true, Flag = "preferNearest" })
sel:AddSlider({ Name = "Detection Radius", Min = 0, Max = 100, Default = 13, Flag = "detectionRadius" })
sel:AddDropdown({ Name = "Target Priority", Options = { "Automatic", "Nearest", "Center", "Custom" }, Default = "Automatic", Flag = "targetPriority" })

local beh = targets:AddCard({
	Title = "Aimbot Behavior", Subtitle = "Balance responsiveness and control",
	Toggle = true, Default = true, Flag = "behavior", Column = "Left",
})
beh:AddToggle({ Name = "Adaptive Guidance", Default = false, Gear = function() end, Flag = "adaptiveGuidance" })
beh:AddToggle({ Name = "Pause On Manual Input", Default = false, Flag = "pauseManual" })
beh:AddToggle({ Name = "Keep Current Target", Default = false, Flag = "keepTarget" })
beh:AddDropdown({ Name = "Response Policy", Options = { "Balanced", "Fast", "Smooth", "Custom" }, Default = "Balanced", Flag = "responsePolicy" })
beh:AddSlider({ Name = "Transition Delay", Min = 0, Max = 750, Default = 100, Flag = "transitionDelay" })

local prof = targets:AddCard({
	Title = "Aimbot Profile", Subtitle = "Activation and target preferences",
	Toggle = true, Default = true, Flag = "profile", Column = "Right",
})
prof:AddDropdown({ Name = "Profile Mode", Options = { "Default", "Soft", "Hard" }, Default = "Default", Flag = "profileMode" })
prof:AddKeybind({ Name = "Activation Key", Flag = "activationKey" })
prof:AddToggle({ Name = "Target Highlight", Default = false, Gear = function() end, Flag = "targetHighlight" })
prof:AddToggle({ Name = "Show Guidance Radius", Default = false, Flag = "showRadius" })
prof:AddToggle({ Name = "Keep Target History", Default = false, Flag = "keepHistory" })
prof:AddToggle({ Name = "Show Response Hint", Default = false, Flag = "showHint" })
prof:AddToggle({ Name = "Remember Guidance Mode", Default = false, Flag = "rememberMode" })
prof:AddSlider({ Name = "Profile Strength", Min = 0, Max = 100, Default = 50, Suffix = "%", Flag = "profileStrength" })
prof:AddDropdown({ Name = "Indicator Detail", Options = { "Minimal", "Normal", "Detailed" }, Default = "Minimal", Flag = "indicatorDetail" })
prof:AddToggle({ Name = "Use Secondary Profile", Default = false, Flag = "secondaryProfile" })
prof:AddKeybind({ Name = "Override Key", Flag = "overrideKey" })
prof:AddSlider({ Name = "Indicator Fade", Min = 0, Max = 1000, Default = 250, Suffix = " ms", Flag = "indicatorFade" })

-- Aimbot / Response
local response = aimbot:AddTab("Response", "response")
local curve = response:AddCard({
	Title = "Response Curve", Subtitle = "How movement eases toward a target",
	Toggle = true, Default = true, Flag = "curve", Column = "Left",
})
curve:AddDropdown({ Name = "Curve Type", Options = { "Linear", "Ease Out", "Ease In Out" }, Default = "Ease Out", Flag = "curveType" })
curve:AddSlider({ Name = "Smoothness", Min = 1, Max = 100, Default = 35, Flag = "smoothness" })
curve:AddSlider({ Name = "Response Time", Min = 0, Max = 500, Default = 120, Suffix = " ms", Flag = "responseTime" })

-- Aimbot / Limits
local limits = aimbot:AddTab("Limits", "limits")
local range = limits:AddCard({
	Title = "Range Limits", Subtitle = "Keep assistance inside these bounds",
	Toggle = true, Default = true, Flag = "limits", Column = "Left",
})
range:AddSlider({ Name = "Max Distance", Min = 10, Max = 1000, Default = 300, Suffix = " st", Flag = "maxDistance" })
range:AddSlider({ Name = "Field Of View", Min = 1, Max = 180, Default = 60, Suffix = "°", Flag = "fov" })

-- Triggerbot
local trigTab = trigger:AddTab("General", "triggerbot")
local trigCard = trigTab:AddCard({
	Title = "Trigger Settings", Subtitle = "Timing and activation",
	Toggle = true, Default = false, Flag = "trigger", Column = "Left",
})
trigCard:AddKeybind({ Name = "Activation Key", Flag = "triggerKey" })
trigCard:AddSlider({ Name = "Delay", Min = 0, Max = 500, Default = 60, Suffix = " ms", Flag = "triggerDelay" })
trigCard:AddToggle({ Name = "Skip Teammates", Default = true, Flag = "triggerTeam" })

-- Targeting
local tgTab = targeting:AddTab("General", "targeting")
local tgCard = tgTab:AddCard({
	Title = "Targeting Rules", Subtitle = "Filters applied to every module",
	Toggle = true, Default = true, Flag = "targeting", Column = "Left",
})
tgCard:AddToggle({ Name = "Ignore Dead Targets", Default = true, Flag = "ignoreDead" })
tgCard:AddDropdown({ Name = "Sort By", Options = { "Distance", "Screen Center", "Health" }, Default = "Distance", Flag = "sortBy" })

-- Other categories ---------------------------------------------------
local visuals = Window:AddCategory("Visuals", "visuals")
local vPage = visuals:AddPage("Overview", "visuals")
local vTab = vPage:AddTab("General", "visuals")
local vCard = vTab:AddCard({
	Title = "Overlay", Subtitle = "On-screen information",
	Toggle = true, Default = true, Flag = "overlay", Column = "Left",
})
vCard:AddToggle({ Name = "Show Names", Default = true, Flag = "showNames" })
vCard:AddToggle({ Name = "Show Distance", Default = false, Flag = "showDistance" })

local misc = Window:AddCategory("Misc", "misc")
local mPage = misc:AddPage("General", "misc")
local mTab = mPage:AddTab("General", "misc")
local mCard = mTab:AddCard({
	Title = "Interface", Subtitle = "Menu preferences",
	Toggle = false, Column = "Left",
})
mCard:AddKeybind({ Name = "Menu Key", Default = Enum.KeyCode.RightShift, Flag = "menuKey" })
mCard:AddSlider({ Name = "Menu Opacity", Min = 50, Max = 100, Default = 100, Suffix = "%", Flag = "menuOpacity" })

local exploits = Window:AddCategory("Exploits", "exploits")
local ePage = exploits:AddPage("General", "exploits")
local eTab = ePage:AddTab("General", "exploits")
eTab:AddCard({
	Title = "Experimental", Subtitle = "Nothing here yet",
	Toggle = true, Default = false, Flag = "experimental", Column = "Left",
})

return Window
