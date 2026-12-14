local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

local ok, WindUI = pcall(function()
    return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
end)
if not ok or not WindUI then
    warn("[DekHoI] โหลด WindUI ไม่สำเร็จ: " .. tostring(WindUI))
    return
end

local Window = WindUI:CreateWindow({
    Title = "DEKHOI Hub",
    Icon = "door-open",
    Author = "by KONPOK8",
    Folder = "MyKonxHub",
    Size = UDim2.fromOffset(580, 460),
    MinSize = Vector2.new(560, 350),
    MaxSize = Vector2.new(850, 560),
    Transparent = true,
    Theme = "Dark",
    Resizable = true,
    SideBarWidth = 200,
    BackgroundImageTransparency = 0.42,
    HideSearchBar = true,
    ScrollBarEnabled = false,
    
    
    -- ↓ Optional. You can remove it.
    User = {
        Enabled = true,
        Anonymous = true,
        Callback = function()
            print("clicked")
        end,
    },
    
    --       remove this all, 
    -- !  ↓  if you DON'T need the key system
    KeySystem = { 
        -- ↓ Optional. You can remove it.
        Key = { "DEKHOI-LOVE-FEMBOY-OXAS-DY", "DEKHOI-LOVE-FEMBOY-ZXXXE-REASS" },
        
        Note = "Key Purchase Channel. (TikTok)",
        
        -- ↓ Optional. You can remove it.
        Thumbnail = {
            Image = "rbxassetid://82474118010334",
        },
        
        URL = "@gxlfmhenmht",
        
        SaveKey = false, -- automatically save and load the key.
        
        -- ↓ Optional. You can remove it.
        -- API = {} ← Services. Read about it below ↓
    },
})

Window:Tag({
    Title = "Paid",
    Icon = "lock-keyhole",
    Color = Color3.fromHex("#63F86D"),
    Radius = 13,
})

Window:Tag({
    Title = "V. 1.5.11",
    Icon = "wrench",
    Color = Color3.fromHex("#F4320B"),
    Radius = 13,
})

Window:Tag({
    Title = "Beta",
    Icon = "wrench",
    Color = Color3.fromHex("#FBFF00"),
    Radius = 13,
})

Window:EditOpenButton({ Enabled = false })

local ScreenGui = Instance.new("ScreenGui")
local ToggleBtn = Instance.new("ImageButton")

ScreenGui.Name = "WindUI_Toggle"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Position = UDim2.new(0, 20, 0.5, -25)
ToggleBtn.BackgroundTransparency = 1
ToggleBtn.Image = "rbxassetid://82474118010334" 
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.Parent = ScreenGui

local opened = true

local function toggle()
    opened = not opened
    if Window.UI then
        Window.UI.Enabled = opened
    else
        Window:Toggle()
    end
end

ToggleBtn.MouseButton1Click:Connect(function()
    ToggleBtn:TweenSize(
        UDim2.new(0, 56, 0, 56),
        Enum.EasingDirection.Out,
        Enum.EasingStyle.Quad,
        0.12,
        true,
        function()
            ToggleBtn:TweenSize(
                UDim2.new(0, 50, 0, 50),
                Enum.EasingDirection.Out,
                Enum.EasingStyle.Quad,
                0.12,
                true
            )
        end
    )
    toggle()
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.G then
        pcall(function() Window:Toggle() end) -- แก้จาก toggle() ที่ไม่เคยถูกประกาศ
    end
end)

local infoTab = Window:Tab({ Title = "Info", Icon = "info" })

Window:Divider()

local MainSection = Window:Section({
    Title = "Main",
    Icon = "star",
    Opened = false,
})

local CombatTab = MainSection:Tab({ Title = "Pvp :", Icon = "swords" })
local applyTab = MainSection:Tab({ Title = "apply gun :", Icon = "box" })
local CheaterTab = MainSection:Tab({ Title = "Character :", Icon = "user-pen" })
local EspTab = MainSection:Tab({ Title = "Visual :", Icon = "scan-eye" })
local CarTab = MainSection:Tab({ Title = "CAR :", Icon = "car" })
local farmingTab = MainSection:Tab({ Title = "Farming :", Icon = "tractor" })
Window:Divider()
local ConfigTab = Window:Tab({ Title = "setting", Icon = "settings" })

local function copyLink(name, url)
    local function note(text)
        pcall(function() WindUI:Notify({ Title = name, Content = text, Duration = 3 }) end)
    end
    if not url or url == "" then return note("ยังไม่ได้ใส่ลิงก์") end
    local clip = setclipboard or toclipboard
    if typeof(clip) ~= "function" then return note(url) end
    note(pcall(clip, url) and "คัดลอกลิงก์แล้ว" or "คัดลอกไม่ได้")
end

infoTab:Button({
    Title = '<font color="#5865F2">Discord</font>',
    Icon = "message-circle",
    Callback = function()
        copyLink("Discord", "https://discord.gg/6nYtsQgpM2")
    end,
})

infoTab:Button({
    Title = '<font color="#000000">TikTok</font>',
    Icon = "music",
    Callback = function()
        copyLink("TikTok", "tiktok.com/@gxlfmhenmht")
    end,
})

-- AIM LOCK 1/2: วางก่อน แล้ววาง 2/2 ต่อท้ายทันที (ห้ามมีอะไรคั่น) | แทนบล็อก Aim Silent เดิมทั้งก้อน
;(function()
    local Players = game:GetService("Players")
    local RS = game:GetService("ReplicatedStorage")
    local UIS = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local CoreGui = game:GetService("CoreGui")
    local Debris = game:GetService("Debris")
    local LP = Players.LocalPlayer
    local caps = {
        hookmetamethod = hookmetamethod, newcclosure = newcclosure,
        checkcaller = checkcaller, getnamecallmethod = getnamecallmethod,
        setnamecallmethod = setnamecallmethod,
    }
    for name, fn in pairs(caps) do
        if typeof(fn) ~= "function" then
            warn("[Aim] executor ไม่รองรับ " .. name)
            return
        end
    end
    local Remote = RS:WaitForChild("SpawnAnacondaAction", 5)
    if not Remote then
        warn("[Aim] ไม่เจอ SpawnAnacondaAction ในแมพนี้")
        return
    end
    local CFG = {
        On = true,
        ShowFOV = true,
        FOV = 250,
        LockRange = 500,
        HitPercent = 100,
        WallCheck = true,
        MinHealthSkip = 0,
        Jitter = 0.2,
        PickInterval = 0.01,
        Stale = 0.1,
        Overshoot = 3,
        HideLocalImpact = true,
        FillHits = false,
        HideLines = false,
        FOVMode = "Mouse", -- "Mouse" = วง FOV ตามเมาส์ | "Center" = กลางจอ
    }
    local Excluded = {}
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    env.AimGen = (env.AimGen or 0) + 1
    local GEN = env.AimGen
    local function alive() return env.AimGen == GEN end
    if env.AimGui then pcall(function() env.AimGui:Destroy() end) end
    if env.AimConns then
        for _, c in ipairs(env.AimConns) do pcall(function() c:Disconnect() end) end
    end
    local conns = {}
    env.AimConns = conns
    local highlights = {}
    local function applyHighlight(p)
        local char = p.Character
        if not char then return end
        if highlights[p] and highlights[p].Parent then return end
        local h = Instance.new("Highlight")
        h.FillColor = Color3.fromRGB(0, 255, 0)
        h.OutlineColor = Color3.fromRGB(0, 255, 0)
        h.FillTransparency = 0.6
        h.Adornee = char
        h.Parent = char
        highlights[p] = h
    end
    local function clearHighlight(p)
        if highlights[p] then
            pcall(function() highlights[p]:Destroy() end)
            highlights[p] = nil
        end
    end
    local function refreshHighlights()
        for _, p in ipairs(Players:GetPlayers()) do
            if Excluded[p.Name] then applyHighlight(p) else clearHighlight(p) end
        end
    end
    conns[#conns + 1] = Players.PlayerAdded:Connect(function(p)
        p.CharacterAdded:Connect(function()
            if Excluded[p.Name] then task.wait(0.5) applyHighlight(p) end
        end)
    end)
    for _, p in ipairs(Players:GetPlayers()) do
        conns[#conns + 1] = p.CharacterAdded:Connect(function()
            if Excluded[p.Name] then task.wait(0.5) applyHighlight(p) end
        end)
    end
    local targets = {}
    local function rescan()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and not Excluded[p.Name] then
                local m = p.Character
                local h = m and m:FindFirstChildOfClass("Humanoid")
                local head = m and m:FindFirstChild("Head")
                local root = m and m:FindFirstChild("HumanoidRootPart")
                if h and h.Health > CFG.MinHealthSkip and head and head:IsA("BasePart") and root then
                    list[#list + 1] = { hum = h, head = head, root = root, model = m }
                end
            end
        end
        targets = list
    end
    task.spawn(function()
        while alive() do
            pcall(rescan)
            task.wait(1)
        end
    end)
    local function aimSpotOf(t)
        local pct = math.clamp(CFG.HitPercent, 50, 100)
        local a = (pct - 50) / 50
        return t.root.Position:Lerp(t.head.Position, a)
    end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    pcall(function() rp.RespectCanCollide = true end)
    local function visible(cam, pos, excludeModel)
        local o = cam.CFrame.Position
        local hit = workspace:Raycast(o, pos - o, rp)
        return not hit or hit.Instance:IsDescendantOf(excludeModel)
    end
    local function aimCenter(cam) -- จุดศูนย์กลางของวง FOV (ใช้ทั้งเลือกเป้า วาดวง และเส้นชี้เป้า)
        if CFG.FOVMode == "Mouse" then
            local okM, m = pcall(function() return UIS:GetMouseLocation() end)
            if okM and m then return m end
        end
        local vp = cam.ViewportSize
        return Vector2.new(vp.X / 2, vp.Y / 2)
    end
    local function pick()
        local cam = workspace.CurrentCamera
        if not cam then return nil end
        local filter = { cam }
        if LP.Character then filter[#filter + 1] = LP.Character end
        rp.FilterDescendantsInstances = filter
        local c = aimCenter(cam)
        local myPos = LP.Character and LP.Character.PrimaryPart and LP.Character.PrimaryPart.Position
        local best, bestD = nil, math.huge
        for _, t in ipairs(targets) do
            if t.head.Parent and t.hum.Health > CFG.MinHealthSkip
                and t.hum:GetState() ~= Enum.HumanoidStateType.Dead then
                local spot = aimSpotOf(t)
                if myPos and (spot - myPos).Magnitude > CFG.LockRange then
                    continue
                end
                local sp, on = cam:WorldToViewportPoint(spot)
                if on then
                    local d = (Vector2.new(sp.X, sp.Y) - c).Magnitude
                    if d < CFG.FOV and d < bestD then
                        if (not CFG.WallCheck) or visible(cam, spot, t.head.Parent) then
                            best, bestD = t, d
                        end
                    end
                end
            end
        end
        return best
    end
    local cache = { target = nil, t = 0 }
    local function visibleFrom(from, pos, excludeModel)
        local hit = workspace:Raycast(from, pos - from, rp)
        return not hit or hit.Instance:IsDescendantOf(excludeModel)
    end
-- AIM LOCK 2/2: วางต่อจาก 1/2 ทันที
    local function rewrite(a)
        if a[2] ~= "shoot" or typeof(a[4]) ~= "Vector3" then return false end
        local tgt = cache.target
        if not (tgt and tgt.head.Parent and os.clock() - cache.t < CFG.Stale) then return false end
        if tgt.hum.Health <= CFG.MinHealthSkip then return false end
        local cam = workspace.CurrentCamera
        local from = (typeof(a[5]) == "Vector3" and a[5]) or (cam and cam.CFrame.Position)
        if not from then return false end
        local spot = aimSpotOf(tgt)
        -- ไม่มีการคาดเดาทิศทาง: ยิงไปที่ตำแหน่งจริงของเป้า
        local j = CFG.Jitter
        local aimPos = spot + Vector3.new(
            (math.random() - 0.5) * 2 * j, (math.random() - 0.5) * 2 * j, (math.random() - 0.5) * 2 * j)
        if CFG.WallCheck and not visibleFrom(from, aimPos, tgt.head.Parent) then return false end
        local dir = aimPos - from
        local dist = dir.Magnitude
        if dist < 0.5 then return false end
        a[4] = from + dir.Unit * (dist + CFG.Overshoot)
        cache.rw = os.clock()
        if CFG.FillHits then
            local pellets = (type(a[8]) == "table" and #a[8] > 0) and #a[8] or 1
            a[8] = table.create(pellets, tgt.head)
        end
        return true
    end
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        conns[#conns + 1] = terrain.ChildAdded:Connect(function(d)
            if CFG.HideLocalImpact and (d.Name == "XXImpact" or d.Name == "XXHitSound")
                and os.clock() - (cache.rw or 0) < 0.6 then
                task.defer(function() d:Destroy() end)
            end
        end)
    end
    local old
    local okHook, errHook = pcall(function()
        old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            if self == Remote and CFG.On and alive() and not checkcaller()
                and getnamecallmethod() == "FireServer" then
                local a = table.pack(...)
                local ok, changed = pcall(rewrite, a)
                if ok and changed then
                    setnamecallmethod("FireServer")
                    return old(self, table.unpack(a, 1, a.n))
                end
            end
            return old(self, ...)
        end))
    end)
    if not okHook then
        warn("[Aim] ติดตั้ง hook ไม่ได้: " .. tostring(errHook))
        return
    end
    local okU, ui = pcall(function() return gethui and gethui() end)
    local gui = Instance.new("ScreenGui")
    gui.Name = "AimGui"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.Parent = (okU and ui) or CoreGui
    env.AimGui = gui
    local GREEN = Color3.fromRGB(0, 255, 90)
    local function circle(parent, size)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.BackgroundTransparency = 1
        f.BorderSizePixel = 0
        f.Active = false
        f.Size = size
        f.Parent = parent
        Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
        return f
    end
    -- วง FOV สีเขียวเรืองแสง + จุดกลมที่ 4 ทิศ (ตามรูป)
    local glow = circle(gui, UDim2.fromOffset(CFG.FOV * 2, CFG.FOV * 2))
    glow.Position = UDim2.fromScale(0.5, 0.5)
    local gs = Instance.new("UIStroke", glow)
    gs.Color = GREEN
    gs.Thickness = 7
    gs.Transparency = 0.75
    local ring = circle(gui, UDim2.fromOffset(CFG.FOV * 2, CFG.FOV * 2))
    ring.Position = UDim2.fromScale(0.5, 0.5)
    local rs = Instance.new("UIStroke", ring)
    rs.Color = GREEN
    rs.Thickness = 2.5
    rs.Transparency = 0
    for _, pos in ipairs({ Vector2.new(0.5, 0), Vector2.new(1, 0.5), Vector2.new(0.5, 1), Vector2.new(0, 0.5) }) do
        local d = circle(ring, UDim2.fromOffset(9, 9))
        d.Position = UDim2.fromScale(pos.X, pos.Y)
        d.BackgroundTransparency = 0
        d.BackgroundColor3 = GREEN
        local ds = Instance.new("UIStroke", d)
        ds.Color = Color3.new(0, 0, 0)
        ds.Thickness = 1
        ds.Transparency = 0.3
    end
    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BackgroundTransparency = 0
    line.BorderSizePixel = 0
    line.Visible = false
    line.Active = false
    line.Parent = gui
    -- จุดวงกลมปลายเส้น = ตำแหน่งที่ล็อกอยู่
    local dot = circle(gui, UDim2.fromOffset(10, 10))
    dot.BackgroundTransparency = 0
    dot.Visible = false
    local dotStroke = Instance.new("UIStroke", dot)
    dotStroke.Color = Color3.new(0, 0, 0)
    dotStroke.Thickness = 1
    dotStroke.Transparency = 0.2
    local HUE_SPEED = 0.25 -- รอบสี/วินาที (0.25 = ครบรอบทุก ~4 วิ เห็นเป็นสีรุ้งชัด)
    local LINE_THICK = 1 -- ความหนาเส้นชี้เป้า
    local function rainbow()
        return Color3.fromHSV((os.clock() * HUE_SPEED) % 1, 0.9, 1)
    end
    local function setLine(a, b)
        local v = b - a
        local len = v.Magnitude
        local col = rainbow()
        dot.Position = UDim2.fromOffset(b.X, b.Y)
        dot.BackgroundColor3 = col
        dot.Visible = true
        if len < 1 then line.Visible = false return end
        line.Visible = true
        line.Size = UDim2.fromOffset(math.ceil(len), LINE_THICK)
        line.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
        line.Rotation = math.deg(math.atan2(v.Y, v.X))
        line.BackgroundColor3 = col
    end
    local function hideLine() line.Visible = false dot.Visible = false end
    local acc, warned = 0, false
    conns[#conns + 1] = RunService.RenderStepped:Connect(function(dt)
        if not alive() then return end
        ring.Visible = CFG.On and CFG.ShowFOV
        glow.Visible = ring.Visible
        ring.Size = UDim2.fromOffset(CFG.FOV * 2, CFG.FOV * 2)
        glow.Size = ring.Size
        local cam = workspace.CurrentCamera
        local center = cam and aimCenter(cam)
        if center then
            ring.Position = UDim2.fromOffset(center.X, center.Y)
            glow.Position = ring.Position
        end
        if not CFG.On then
            hideLine()
            cache.target = nil
            return
        end
        acc += dt
        if acc >= CFG.PickInterval then
            acc = 0
            local ok, tgt = pcall(pick)
            if ok then
                cache.target = tgt
                if tgt then cache.t = os.clock() end
                env.AimLockedChar = tgt and tgt.model or nil -- ให้ ESP รู้ว่าใครถูกล็อกอยู่ (ไฮไลท์แดงอ่อน)
            elseif not warned then
                warned = true
                warn("[Aim] pick error: " .. tostring(tgt))
            end
        end
        local tgt = cache.target
        if tgt and tgt.head.Parent and cam then
            local spot = aimSpotOf(tgt) -- เส้นชี้เป้าจริง ไม่ตามค่านำหน้า
            local sp, on = cam:WorldToViewportPoint(spot)
            if on then
                if CFG.HideLines then hideLine() else
                    setLine(center, Vector2.new(sp.X, sp.Y))
                end
                return
            end
        end
        hideLine()
    end)
    CombatTab:Section({ Title = "Aim Silent :" })
    CombatTab:Toggle({
        Title = "Aim Silent",
        Desc = "เปิด/ปิดระบบล็อกเป้า ตอนยิงกระสุนจะพุ่งไปหาเป้าที่อยู่ในวง FOV",
        Flag = "AimOn",
        Value = CFG.On,
        Callback = function(s) CFG.On = s end,
    })
CombatTab:Divider()
CombatTab:Space()
    CombatTab:Toggle({
        Title = "Show FOV",
        Desc = "แสดงวงกลม FOV บนจอ ไว้ดูขอบเขตที่ล็อกเป้า",
        Flag = "AimShowFOV",
        Value = CFG.ShowFOV,
        Callback = function(s) CFG.ShowFOV = s end,
    })
    CombatTab:Toggle({
        Title = "Hide Lines",
        Desc = "ซ่อนเส้นสีรุ้งที่ลากจากจุดศูนย์กลางวง FOV ไปหาเป้า พร้อมจุดปลายเส้น",
        Flag = "AimHideLines",
        Value = CFG.HideLines,
        Callback = function(s) CFG.HideLines = s end,
    })
    CombatTab:Dropdown({
        Title = "FOV Mode",
        Desc = "วง FOV อยู่ที่ไหน: ตามเมาส์ = วงและการเลือกเป้าขยับตามเมาส์ | กลางจอ = ตรึงไว้กลางจอ",
        Values = { "ตามเมาส์", "กลางจอ" },
        Multi = false,
        AllowNone = false,
        Flag = "AimFOVMode",
        Value = "ตามเมาส์",
        Callback = function(v)
            local name = v
            if type(v) == "table" then name = v.Title or v.Name or v[1] end
            CFG.FOVMode = (name == "กลางจอ") and "Center" or "Mouse"
        end,
    })
CombatTab:Divider()
CombatTab:Space()
    CombatTab:Slider({
        Title = "Lock Range",
        Desc = "ระยะไกลสุดที่จะล็อกเป้า (studs)",
        Flag = "AimLockRange",
        Value = { Min = 100, Max = 1500, Default = CFG.LockRange },
        Callback = function(v) CFG.LockRange = v end,
    })
    CombatTab:Slider({
        Title = "Hit Position",
        Desc = "ตำแหน่งที่ล็อก: 100 = หัว, 80 ≈ คอ, 50 = ตัว",
        Flag = "AimHitPercent",
        Value = { Min = 50, Max = 100, Default = CFG.HitPercent },
        Callback = function(v) CFG.HitPercent = v end,
    })
    CombatTab:Toggle({
        Title = "Lock Through Walls",
        Desc = "ล็อกเป้าได้แม้มีกำแพงบัง (ปิด = ไม่ล็อกเป้าที่อยู่หลังกำแพง)",
        Flag = "AimWallCheck",
        Value = not CFG.WallCheck,
        Callback = function(s) CFG.WallCheck = not s end,
    })
    CombatTab:Slider({
        Title = "FOV Size",
        Desc = "ขนาดวงกลม FOV (ใหญ่ = ล็อกกว้างขึ้น)",
        Flag = "AimFOVSize",
        Value = { Min = 100, Max = 2000, Default = CFG.FOV },
        Callback = function(v) CFG.FOV = v end,
    })
    CombatTab:Slider({
        Title = "Skip Low Health",
        Desc = "เป้าที่เลือดต่ำกว่าค่านี้จะไม่ถูกล็อก",
        Flag = "AimMinHealthSkip",
        Value = { Min = 0, Max = 30, Default = CFG.MinHealthSkip },
        Callback = function(v) CFG.MinHealthSkip = v end,
    })
    local function playerNames()
        local names = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then names[#names + 1] = p.Name end
        end
        return names
    end
CombatTab:Divider()
CombatTab:Space()
    local excludeDropdown
    excludeDropdown = CombatTab:Dropdown({
        Title = "Exclude Players",
        Desc = "เลือกผู้เล่นที่จะไม่ล็อก (ไฮไลท์เขียว) กดซ้ำเพื่อเอาออกได้จนว่าง",
        Values = playerNames(),
        Multi = true,
        AllowNone = true,
        Flag = "AimExcludedPlayers",
        Value = {},
        Callback = function(selected)
            table.clear(Excluded)
            if type(selected) == "table" then
                for k, v in pairs(selected) do
                    if type(v) == "string" then
                        Excluded[v] = true
                    elseif type(v) == "table" and (v.Title or v.Name) then
                        Excluded[v.Title or v.Name] = true
                    elseif v == true and type(k) == "string" then
                        Excluded[k] = true
                    end
                end
            elseif type(selected) == "string" and selected ~= "" then
                Excluded[selected] = true
            end
            refreshHighlights()
        end,
    })
    local function tryRefreshDropdown()
        if not excludeDropdown then return end
        local names = playerNames()
        local ok = pcall(function() excludeDropdown:Refresh(names) end)
        if not ok then pcall(function() excludeDropdown:SetValues(names) end) end
    end
    conns[#conns + 1] = Players.PlayerAdded:Connect(function() task.wait(0.5) tryRefreshDropdown() end)
    conns[#conns + 1] = Players.PlayerRemoving:Connect(function(p)
        Excluded[p.Name] = nil
        clearHighlight(p)
        env.AimLockedChar = nil
        task.wait(0.5)
        tryRefreshDropdown()
    end)
end)()


-- ===== แต่งปืน (XXSpin) : สไลด์แยก 5 ตัว ขยับปุ๊บค่าเข้าปืนทันที =====
-- วางในฮับ: ลบตั้งแต่  local applyWeaponBtn = applyTab:Button({  (บรรทัด 634)  ถึงท้ายปุ่ม "No Muzzle Flash" (บรรทัด 926)
--           แล้ววางไฟล์นี้แทน | รันเดี่ยวๆ ก็ได้ (ถ้าไม่มี applyTab จะสร้างหน้าต่าง WindUI เอง)
do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local LocalPlayer = Players.LocalPlayer
    local UI = WindUI -- ในฮับมีอยู่แล้ว ถ้ารันเดี่ยวจะโหลดเองด้านล่าง
    local tab = applyTab

    -- รันซ้ำแล้วไม่ซ้อนกัน
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    env.GunModGen = (env.GunModGen or 0) + 1
    local GEN = env.GunModGen
    if env.GunModConn then pcall(function() env.GunModConn:Disconnect() end) end
    local function alive() return env.GunModGen == GEN end

    local function notify(title, text)
        print(("[%s] %s"):format(title, text))
        pcall(function() UI:Notify({ Title = title, Content = text, Duration = 3 }) end)
    end

    -- ---------- ตัวกลาง: อ่าน/เขียน stat ของปืน ----------
    -- เกมเก็บค่าเป็น Attribute บนปืน หรือ NumberValue/IntValue ในปืน/โฟลเดอร์ Configuration
    -- แตะเฉพาะ stat ที่ "มีอยู่จริง" บนปืนนั้น ไม่สร้างของใหม่
    local active = {}                                      -- [ชื่อ stat] = ค่าที่ผู้ใช้ตั้งไว้ (เฉพาะตัวที่ขยับสไลด์แล้ว)
    local originals = setmetatable({}, { __mode = "k" })   -- [tool] = { [stat] = ค่าเดิม }

    local function containers(tool)
        local list = { tool }
        local cfg = tool:FindFirstChild("Configuration")
        if cfg then list[#list + 1] = cfg end
        return list
    end

    local function findStat(tool, name)
        local lower = name:lower()
        for _, c in ipairs(containers(tool)) do
            if c:GetAttribute(name) ~= nil then return c, "attr", name end
            local v = c:FindFirstChild(name)
            if v and v:IsA("ValueBase") then return v, "value", name end
        end
        for _, c in ipairs(containers(tool)) do -- ชื่อเพี้ยนแค่ตัวพิมพ์เล็กใหญ่ก็ยังเจอ
            for k in pairs(c:GetAttributes()) do
                if k:lower() == lower then return c, "attr", k end
            end
            for _, ch in ipairs(c:GetChildren()) do
                if ch:IsA("ValueBase") and ch.Name:lower() == lower then return ch, "value", ch.Name end
            end
        end
        return nil
    end

    local function readStat(holder, kind, name)
        if kind == "attr" then return holder:GetAttribute(name) end
        return holder.Value
    end

    local function writeStat(holder, kind, name, value)
        if kind == "attr" then
            if holder:GetAttribute(name) ~= value then holder:SetAttribute(name, value) end
        elseif holder.Value ~= value then
            holder.Value = value
        end
    end

    local function eachTool(fn)
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:FindFirstChild("Backpack")
        if backpack then
            for _, t in ipairs(backpack:GetChildren()) do
                if t:IsA("Tool") then fn(t) end
            end
        end
        local char = LocalPlayer.Character
        local held = char and char:FindFirstChildOfClass("Tool")
        if held then fn(held) end
    end

    local function applyStatToTool(tool, name, value)
        local holder, kind, real = findStat(tool, name)
        if not holder then return end
        local saved = originals[tool]
        if not saved then saved = {} originals[tool] = saved end
        if saved[name] == nil then saved[name] = readStat(holder, kind, real) end
        writeStat(holder, kind, real, value)
    end

    -- ใส่ค่า stat เดียวให้ปืนทุกกระบอกทันที และจำไว้ให้ลูปใส่ซ้ำ (ปืนใหม่/เกมรีเซ็ตค่า)
    local function setStat(name, value)
        active[name] = value
        pcall(eachTool, function(tool) applyStatToTool(tool, name, value) end)
    end

    local function resetAll()
        for tool, saved in pairs(originals) do
            if tool.Parent then
                for name, old in pairs(saved) do
                    local holder, kind, real = findStat(tool, name)
                    if holder then writeStat(holder, kind, real, old) end
                end
            end
        end
        table.clear(originals)
        table.clear(active)
    end

    -- ---------- UI ----------
    if not tab then
        -- รันเดี่ยวๆ (ไม่ได้วางในฮับ): โหลด WindUI และสร้างหน้าต่างของตัวเอง
        local okL, lib = pcall(function()
            return UI or loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
        end)
        if not (okL and lib) then
            warn("[Weapon] โหลด WindUI ไม่สำเร็จ: " .. tostring(lib))
            return
        end
        UI = lib
        local okW, win = pcall(function()
            return lib:CreateWindow({
                Title = "Weapon Mods",
                Icon = "box",
                Folder = "WeaponMods",
                Size = UDim2.fromOffset(520, 420),
                Theme = "Dark",
                Resizable = true,
                ToggleKey = Enum.KeyCode.RightShift,
            })
        end)
        if not (okW and win) then
            warn("[Weapon] สร้างหน้าต่างไม่สำเร็จ: " .. tostring(win))
            return
        end
        tab = win:Tab({ Title = "apply gun :", Icon = "box" })
    end

    local function build(label, fn)
        local ok, res = pcall(fn)
        if not ok then warn(("[Weapon] สร้าง %s ไม่ได้: %s"):format(label, tostring(res))) return nil end
        return res
    end

    -- WindUI เรียก Callback ตอนสร้างสไลด์ด้วยค่าเริ่มต้น: ข้ามช่วงนั้น จะได้ไม่ใส่ค่าเองโดยที่นายยังไม่ได้ขยับ
    local ready = false

    local applyWeaponBtn = build("ปุ่มชื่อปืน", function()
        return tab:Button({ Title = "apply weapon :", Desc = "None", Locked = false, Callback = function() end })
    end)

applyTab:Divider()
applyTab:Space()

    -- สไลด์ 1: Accuracy 0 - 1 (สไลด์ 0-100 แล้วหาร 100)
    build("สไลด์ Accuracy", function()
        return tab:Slider({
            Title = "Accuracy",
            Desc = "Set Accuracy for all weapons (0 - 1)",
            Flag = "WM_accuracy",
            Value = { Min = 0, Max = 1, Default = 0 },
            Callback = function(v)
                if not ready then return end
                local n = tonumber(v)
                if n then setStat("accuracy", math.clamp(n / 100, 0, 1)) end
            end,
        })
    end)

    -- สไลด์ 2: Base_DisplayRecoil 0 - 1
    build("สไลด์ Display Recoil", function()
        return tab:Slider({
            Title = "Display Recoil",
            Desc = "Set Base_DisplayRecoil for all weapons (0 - 1)",
            Flag = "WM_Base_DisplayRecoil",
            Value = { Min = 0, Max = 100, Default = 0 },
            Callback = function(v)
                if not ready then return end
                local n = tonumber(v)
                if n then setStat("Base_DisplayRecoil", math.clamp(n / 100, 0, 1)) end
            end,
        })
    end)

    -- สไลด์ 3: Recoil 0 - 1
    build("สไลด์ Recoil", function()
        return tab:Slider({
            Title = "Recoil",
            Desc = "Set Recoil for all weapons (0 - 1)",
            Flag = "WM_Recoil",
            Value = { Min = 0, Max = 100, Default = 0 },
            Callback = function(v)
                if not ready then return end
                local n = tonumber(v)
                if n then setStat("Recoil", math.clamp(n / 100, 0, 1)) end
            end,
        })
    end)

    -- สไลด์ 4: fire_rate 500 - 1500
    build("สไลด์ Fire Rate", function()
        return tab:Slider({
            Title = "Fire Rate",
            Desc = "Set Fire Rate for all weapons (500 - 1500)",
            Flag = "WM_fire_rate",
            Value = { Min = 500, Max = 1500, Default = 1000 },
            Callback = function(v)
                if not ready then return end
                local n = tonumber(v)
                if n then setStat("fire_rate", math.clamp(n, 500, 1500)) end
            end,
        })
    end)

    -- สไลด์ 5: XXSpreadMul 0 - 1
    build("สไลด์ Spread Multiplier", function()
        return tab:Slider({
            Title = "Spread Multiplier",
            Desc = "Set XXSpreadMul for all weapons (0 - 1)",
            Flag = "WM_XXSpreadMul",
            Value = { Min = 0, Max = 100, Default = 0 },
            Callback = function(v)
                if not ready then return end
                local n = tonumber(v)
                if n then setStat("XXSpreadMul", math.clamp(n / 100, 0, 1)) end
            end,
        })
    end)

applyTab:Divider()
applyTab:Space()

    build("ปุ่ม Reset Weapons", function()
        return tab:Button({
            Title = "Reset Weapons",
            Desc = "Restore all weapon stats to the original values",
            Callback = function()
                resetAll()
                notify("Weapon", "คืนค่าปืนเดิมแล้ว (ขยับสไลด์เพื่อตั้งใหม่)")
            end,
        })
    end)

    -- ปุ่มดูค่าปืนที่ถืออยู่ ไว้เช็กว่าเกมเก็บ stat ไว้ตรงไหน/ชื่อตรงไหม (ก๊อปลงคลิปบอร์ด)
    build("ปุ่ม Weapon Info", function()
        return tab:Button({
            Title = "Weapon Info",
            Desc = "Copy the stats of the weapon you are holding",
            Callback = function()
                local char = LocalPlayer.Character
                local tool = char and char:FindFirstChildOfClass("Tool")
                if not tool then return notify("Weapon", "ถือปืนก่อน") end
                local lines = { "Tool: " .. tool.Name }
                for _, c in ipairs(containers(tool)) do
                    for k, v in pairs(c:GetAttributes()) do
                        lines[#lines + 1] = ("%s attr %s = %s"):format(c.Name, k, tostring(v))
                    end
                    for _, ch in ipairs(c:GetChildren()) do
                        if ch:IsA("ValueBase") then
                            lines[#lines + 1] = ("%s %s %s = %s"):format(c.Name, ch.ClassName, ch.Name, tostring(ch.Value))
                        end
                    end
                end
                local text = table.concat(lines, "\n")
                print(text)
                if typeof(setclipboard) == "function" then pcall(setclipboard, text) end
                notify("Weapon", "คัดลอกค่าปืนแล้ว")
            end,
        })
    end)

    task.delay(1.5, function() ready = true end)
    notify("Weapon", "โหลดระบบแต่งปืนแล้ว")

    -- ---------- ลูปหลัก ----------
    -- ใส่ค่าซ้ำเฉพาะ stat ที่นายขยับสไลด์แล้ว (เขียนเมื่อค่าต่างเท่านั้น) + แสดงชื่อปืนที่ถืออยู่
    local acc, fails = 0, 0
    env.GunModConn = RunService.Heartbeat:Connect(function(dt)
        if not alive() then return end
        acc += dt
        if acc < 0.25 then return end
        acc = 0

        local ok, err = pcall(function()
            if applyWeaponBtn and applyWeaponBtn.SetDesc then
                local char = LocalPlayer.Character
                local tool = char and char:FindFirstChildOfClass("Tool")
                applyWeaponBtn:SetDesc(tool and tool.Name or "None")
            end
            if next(active) ~= nil then
                eachTool(function(tool)
                    for name, value in pairs(active) do applyStatToTool(tool, name, value) end
                end)
            end
        end)
        if ok then
            fails = 0
        else
            fails += 1
            if fails == 1 then warn("[Weapon] error: " .. tostring(err)) end
            if fails >= 30 then
                table.clear(active)
                warn("[Weapon] พังซ้ำ 30 ครั้ง หยุดใส่ค่าปืน")
            end
        end
    end)
end


do
    local lp = Players.LocalPlayer
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    local function note(text)
        print("[Speed] " .. text)
        pcall(function() WindUI:Notify({ Title = "Speed", Content = text, Duration = 3 }) end)
    end
    local DASH = {
        Mult = 1.4,       -- เร็วกว่าเดิมกี่เท่า (คิดจาก WalkSpeed ตอนนั้น รวมตอนกดสปรินต์) ปรับด้วยสไลด์ได้ 1.0 - 1.4
        MIN = 1.0,
        MAX = 1.4,
        MAX_DELTA = 0.05, -- กันกระโดดไกลตอนเฟรมสะดุด (วินาที)
    }
    local conn

    local function startDash()
        if conn then return end
        conn = RunService.RenderStepped:Connect(function(delta)
            local ch = lp.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local root = ch and ch:FindFirstChild("HumanoidRootPart")
            if not (hum and root) or hum.Health <= 0 then return end
            if hum.Sit or hum.SeatPart then return end -- นั่งอยู่ (รวมตอนวาร์ปด้วยเก้าอี้) ไม่ยุ่ง
            local moveDir = hum.MoveDirection
            if moveDir.Magnitude > 0 then
                local extra = hum.WalkSpeed * (DASH.Mult - 1) -- ความเร็วที่บวกเพิ่ม (studs/วินาที) ค่า 1.0 = ไม่เพิ่ม
                root.CFrame = root.CFrame + moveDir.Unit * extra * math.min(delta, DASH.MAX_DELTA)
            end
        end)
        note(("พุ่งเปิดแล้ว x%.2f"):format(DASH.Mult))
    end

    local function stopDash()
        if conn then conn:Disconnect() conn = nil end
        note("พุ่งปิดแล้ว")
    end

    if env.DashStop then pcall(env.DashStop) end
    env.DashStop = function() stopDash() env.DashStop = nil end
    _G.StartDash, _G.StopDash, _G.DashConfig = startDash, stopDash, DASH -- ปรับตอนรันได้: _G.DashConfig.Mult = 1.3

    if CheaterTab then
        CheaterTab:Slider({
            Title = "Speed Multiplier",
            Desc = "เร็วกว่าเดิมกี่เท่า ปรับได้ตอนเปิดอยู่",
            Flag = "DashMult",
            Step = 0.05,
            Value = { Min = DASH.MIN, Max = DASH.MAX, Default = DASH.Mult },
            Callback = function(v)
                DASH.Mult = math.clamp(tonumber(v) or DASH.Mult, DASH.MIN, DASH.MAX)
            end,
        })
        CheaterTab:Toggle({
            Title = "Speed",
            Desc = "เดินแล้วพุ่งเร็วกว่าเดิมตามค่าที่ตั้งในสไลด์ Speed Multiplier",
            Flag = "DashSpeed",
            Value = false,
            Callback = function(s) if s then startDash() else stopDash() end end,
        })
    else
        startDash()
    end
end

CheaterTab:Divider()
CheaterTab:Space()

do
    local Players = game:GetService("Players")
    local CoreGui = game:GetService("CoreGui")
    local LP = Players.LocalPlayer

    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    env.OwnTagGen = (env.OwnTagGen or 0) + 1
    local GEN = env.OwnTagGen
    local function alive() return env.OwnTagGen == GEN end
    if env.OwnTagConns then
        for _, c in ipairs(env.OwnTagConns) do pcall(function() c:Disconnect() end) end
    end
    local conns = {}
    env.OwnTagConns = conns

    local okU, hubUi = pcall(function() return gethui and gethui() end)
    local hubParent = (okU and hubUi) or CoreGui

    local hideOn = false
    local scanToken = 0
    local original = setmetatable({}, { __mode = "k" })
    local guarded = setmetatable({}, { __mode = "k" })
    local savedDisplay = nil

    local function isOwnTag(gui)
        local char = LP.Character
        if not char then return false end
        local a = gui.Adornee
        if not a then
            local p = gui.Parent
            if p and p:IsA("BasePart") then a = p end
        end
        return a ~= nil and (a == char or a:IsDescendantOf(char))
    end

    local function hideGui(gui)
        if gui:IsDescendantOf(hubParent) then return end
        if original[gui] == nil then
            original[gui] = gui.Enabled
            print("[OwnTag] ซ่อน: " .. gui:GetFullName())
        end
        gui.Enabled = false
        if not guarded[gui] then
            guarded[gui] = true
            conns[#conns + 1] = gui:GetPropertyChangedSignal("Enabled"):Connect(function()
                if alive() and hideOn and gui.Enabled and isOwnTag(gui) then
                    gui.Enabled = false
                end
            end)
        end
    end

    local function scanSmall(root)
        if not root then return 0 end
        local n = 0
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("BillboardGui") and isOwnTag(d) then
                hideGui(d)
                n += 1
            end
        end
        return n
    end

    local function scanWorkspaceOnce(token)
        local n, found = 0, 0
        for _, d in ipairs(workspace:GetDescendants()) do
            if token ~= scanToken or not alive() or not hideOn then return found end
            if d:IsA("BillboardGui") and isOwnTag(d) then
                hideGui(d)
                found += 1
            end
            n += 1
            if n % 1500 == 0 then task.wait() end
        end
        return found
    end

    local function dumpNearby()
        local char = LP.Character
        local head = char and char:FindFirstChild("Head")
        if not head then return end
        local params = OverlapParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local ok, parts = pcall(function()
            return workspace:GetPartBoundsInRadius(head.Position, 12, params)
        end)
        if not ok then return end
        local seen = {}
        for _, part in ipairs(parts) do
            for _, d in ipairs(part:GetChildren()) do
                if d:IsA("BillboardGui") and not seen[d] and not d:IsDescendantOf(hubParent) then
                    seen[d] = true
                    print("[OwnTag] ใกล้หัว: " .. d:GetFullName())
                end
            end
        end
    end

    local function fullScan()
        scanToken += 1
        local token = scanToken
        task.spawn(function()
            local found = scanSmall(LP.Character) + scanSmall(LP:FindFirstChildOfClass("PlayerGui"))
            found += scanWorkspaceOnce(token)
            if token == scanToken and hideOn and found == 0 then
                warn("[OwnTag] ยังไม่เจอป้ายที่ชี้มาที่ตัวเรา รายชื่อด้านล่างคือป้ายที่อยู่ใกล้หัว")
                pcall(dumpNearby)
            end
        end)
    end

    local lockedHum = setmetatable({}, { __mode = "k" })

    local function applyToChar(char)
        local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
        if hum and alive() and hideOn then
            pcall(function()
                savedDisplay = savedDisplay or hum.DisplayDistanceType
                hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            end)
            if not lockedHum[hum] then
                lockedHum[hum] = true
                conns[#conns + 1] = hum:GetPropertyChangedSignal("DisplayDistanceType"):Connect(function()
                    if alive() and hideOn and hum.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
                        pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end)
                    end
                end)
            end
        end
        if alive() and hideOn then pcall(scanSmall, char) end
    end

    local function setHidden(state)
        hideOn = state and true or false
        if hideOn then
            if LP.Character then task.spawn(applyToChar, LP.Character) end
            fullScan()
        else
            scanToken += 1
            for gui, was in pairs(original) do
                if gui.Parent then pcall(function() gui.Enabled = was end) end
            end
            table.clear(original)
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if hum and savedDisplay then
                pcall(function() hum.DisplayDistanceType = savedDisplay end)
            end
            savedDisplay = nil
        end
    end

    local function onAdded(d)
        if not hideOn or not d:IsA("BillboardGui") then return end
        task.defer(function()
            if alive() and hideOn and d.Parent and isOwnTag(d) then pcall(hideGui, d) end
        end)
    end

    local function watchChar(char)
        if not char then return end
        conns[#conns + 1] = char.DescendantAdded:Connect(onAdded)
    end

    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if pg then conns[#conns + 1] = pg.DescendantAdded:Connect(onAdded) end
    conns[#conns + 1] = workspace.DescendantAdded:Connect(onAdded)
    watchChar(LP.Character)
    conns[#conns + 1] = LP.CharacterAdded:Connect(function(char)
        watchChar(char)
        if not hideOn then return end
        task.spawn(function()
            applyToChar(char)
            for _, t in ipairs({ 0.3, 1, 2.5 }) do
                task.wait(t)
                if not (alive() and hideOn and LP.Character == char) then return end
                pcall(scanSmall, char)
                pcall(scanSmall, LP:FindFirstChildOfClass("PlayerGui"))
            end
        end)
    end)

    task.spawn(function()
        while alive() do
            task.wait(2)
            if hideOn and LP.Character then pcall(scanSmall, LP.Character) end
        end
    end)

    if CheaterTab then
        CheaterTab:Toggle({
            Title = "Hide Name",
            Desc = "ซ่อนชื่อตัวละครของคุณ",
            Flag = "HideOwnTag",
            Value = false,
            Callback = setHidden,
        })
    else
        setHidden(true)
    end
end

local lp = Players.LocalPlayer
local UITab = MiscTab or FarmTab -- ไม่มีทั้งคู่ = nil
local env = (typeof(getgenv) == "function" and getgenv()) or _G

local function note(text)
    print("[DashTP] " .. text)
    if type(WindUI) == "table" then
        pcall(function() WindUI:Notify({ Title = "DashTP", Content = text, Duration = 3 }) end)
    end
end

do
    local RS = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local lp = game:GetService("Players").LocalPlayer
    local XX = RS:WaitForChild("XXSpin", 10)
    local bf = XX and XX:FindFirstChild("XXSpinConsumeStamina")
    if not bf then warn("[Stamina] ไม่เจอ XXSpinConsumeStamina") return end

    -- ปิดบล็อกเก่าที่รันค้างอยู่ทุกเวอร์ชัน
    local env = (getgenv and getgenv()) or _G
    env.InfStaminaGen = (env.InfStaminaGen or 0) + 1
    env.InfStamina2Gen = (env.InfStamina2Gen or 0) + 1
    env.InfStamina3Gen = (env.InfStamina3Gen or 0) + 1
    env.InfStamina4Gen = (env.InfStamina4Gen or 0) + 1
    local GEN = env.InfStamina4Gen
    local function alive() return env.InfStamina4Gen == GEN end

    local function notify(text)
        pcall(function()
            WindUI:Notify({ Title = "Stamina", Content = text, Duration = 3 })
        end)
    end

    local ST = { On = false, Orig = nil, PrevMult = nil, Warned = false }
    local function free() return true end

    local function grabOrig()
        if ST.Orig then return ST.Orig end
        if not getcallbackvalue then return end
        local ok, f = pcall(getcallbackvalue, bf, "OnInvoke")
        if not ok or type(f) ~= "function" then return end
        local ok2, ups = pcall(debug.getupvalues, f)
        if ok2 and typeof(ups[1]) == "Instance" and ups[1]:IsA("Humanoid") and type(ups[2]) == "number" then
            ST.Orig = f
        end
        return ST.Orig
    end

    RunService.Heartbeat:Connect(function()
        if not alive() or not ST.On then return end

        -- ชั้นสำรอง: ตัวคูณการหักเป็น 0
        if lp:GetAttribute("StaminaConsumeMultiplier") ~= 0 then
            lp:SetAttribute("StaminaConsumeMultiplier", 0)
        end

        -- ชั้นหลัก: เขียนทับตัวแปรสตามิน่าจริงผ่าน upvalue
        local f = grabOrig()
        if f and debug.setupvalue then
            local maxv = lp:GetAttribute("MaxStamina") or 110
            pcall(debug.setupvalue, f, 2, maxv)   -- สตามิน่าปัจจุบัน
            pcall(debug.setupvalue, f, 3, 0)      -- ตัวหน่วง regen
            pcall(debug.setupvalue, f, 4, false)  -- สถานะหมดแรง
        else
            -- ล็อกค่าจริงไม่ได้ ให้ต่อย/ตีจ่ายได้เสมอแทน
            pcall(function() bf.OnInvoke = free end)
            if not ST.Warned then
                ST.Warned = true
                notify("ล็อกค่าจริงไม่ได้ ใช้ชั้นสำรอง (วิ่ง/ต่อยไม่หัก กระโดดยังหัก)")
            end
        end
    end)

    local function enable()
        ST.PrevMult = lp:GetAttribute("StaminaConsumeMultiplier")
        grabOrig() -- จับตัวจริงก่อนจะมีอะไรไปทับ
        ST.On = true
    end

    local function disable()
        ST.On = false
        ST.Warned = false
        lp:SetAttribute("StaminaConsumeMultiplier", ST.PrevMult)
        if ST.Orig then pcall(function() bf.OnInvoke = ST.Orig end) end
    end

   CheaterTab:Toggle({
        Title = "Infinite Stamina",
        Desc = "Staminaไม่จำกัด เปิดแล้วใช้ได้เรื่อยๆ",
        Flag = "InfStamina",
        Value = false,
        Callback = function(s)
            if s then enable() else disable() end
        end,
    })
end

-- ===== Anti AFK (กันโดนเตะเพราะไม่ขยับนาน) =====
do
    local Players = game:GetService("Players")
    local VirtualUser = game:GetService("VirtualUser")
    local lp = Players.LocalPlayer

    local PULSE_EVERY = 60 -- กระตุ้นสำรองทุกกี่วินาที (สุ่มเพิ่มไม่เกิน 15 วิ)
    local alive, gen, idleConn, warned = false, 0, nil, false

    local function poke()
        local ok = pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
        if not ok and not warned then
            warned = true
            warn("[AntiAFK] VirtualUser ใช้ไม่ได้บน executor นี้")
        end
        return ok
    end

    local function startAFK()
        if alive then return end
        alive, gen = true, gen + 1
        local myGen = gen
        idleConn = lp.Idled:Connect(poke)
        task.spawn(function()
            while alive and gen == myGen do
                task.wait(PULSE_EVERY + math.random() * 15)
                if alive and gen == myGen then poke() end
            end
        end)
    end

    local function stopAFK()
        alive = false
        if idleConn then idleConn:Disconnect() idleConn = nil end
    end

    CheaterTab:Toggle({
        Title = "Anti AFK (กันหลุด)",
        Desc = "กันโดนเตะเพราะไม่ขยับเกิน 20 นาที",
        Flag = "AntiAFK",
        Value = true,
        Callback = function(s) if s then startAFK() else stopAFK() end end,
    })

    startAFK() -- เปิดทันที เผื่อ WindUI ไม่เรียก Callback ตอนสร้างปุ่ม
    _G.StartAntiAFK, _G.StopAntiAFK = startAFK, stopAFK
end

-- ESP (v3: เล็กลง ตามรูปตัวอย่าง | ชื่อ -> การ์ดไอเทม -> เลือด -> ระยะ | ไฮไลท์ขาว | ไม่มีเลขช่อง | โชว์เฉพาะไอเทมที่รูปโหลดขึ้น)
do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local CoreGui = game:GetService("CoreGui")
    local RS = game:GetService("ReplicatedStorage")
    local ContentProvider = game:GetService("ContentProvider")
    local LP = Players.LocalPlayer
    local UITab = EspTab
    local CFG = {
        On = (UITab == nil), Name = true, Health = true, Distance = true, Items = true, Highlight = true,
        MaxDist = 2000,
        NameSize = 10,
        HpSize = 11,
        DistSize = 11,
        LineH = 13,          -- ความสูงต่อบรรทัดข้อความ
        MaxItems = 3,
        CardSize = 22,
        CardGap = 4,
        CardCorner = 5,
        ShowSlotNum = false, -- เปลี่ยนเป็น true ถ้าอยากได้เลขช่องที่มุมการ์ด
        SlotNumSize = 8,
        ItemRefresh = 0.2,
        HiFillTr = 0.75,     -- ไฮไลท์ปกติ: ขาว โปร่งใสมาก
        HiLockFillTr = 0.45, -- ไฮไลท์ตอนถูกล็อก: แดงอ่อน
    }
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    -- ล้างของเก่าให้หมด กันข้อความซ้อนกันสองชั้น
    if env.EspStop then pcall(env.EspStop) end
    env.EspGen = (env.EspGen or 0) + 1
    local GEN = env.EspGen
    if env.EspConn then pcall(function() env.EspConn:Disconnect() end) end
    if env.EspRemoving then pcall(function() env.EspRemoving:Disconnect() end) end
    local okU, ui = pcall(function() return gethui and gethui() end)
    local parent = (okU and ui) or CoreGui
    local function purge(par)
        pcall(function()
            for _, c in ipairs(par:GetChildren()) do
                if c.Name == "EspGui" or c.Name == "EspHighlights" then pcall(function() c:Destroy() end) end
            end
        end)
    end
    purge(CoreGui)
    purge(parent)
    local gui = Instance.new("ScreenGui")
    gui.Name = "EspGui"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 900
    gui.Parent = parent
    env.EspGui = gui
    local hiFolder = Instance.new("Folder") -- Highlight ต้องไม่อยู่ใต้ ScreenGui
    hiFolder.Name = "EspHighlights"
    hiFolder.Parent = parent
    local LOCK_RED = Color3.fromRGB(255, 120, 130)
    local WHITE = Color3.new(1, 1, 1)
    local RARITY_COLORS = {
        Common    = Color3.fromRGB(150, 150, 150),
        Uncommon  = Color3.fromRGB(60, 170, 80),
        Rare      = Color3.fromRGB(50, 110, 220),
        Epic      = Color3.fromRGB(160, 70, 230),
        Legendary = Color3.fromRGB(220, 150, 30),
        Omega     = Color3.fromRGB(220, 50, 50),
    }
    local UNKNOWN_BG = Color3.fromRGB(110, 110, 110)
    local WeaponDB, ImageOK, PreloadedImages = {}, {}, {}
    local function generateUniqueKey(tool)
        if not tool or not tool:IsA("Tool") then return nil end
        local itemId = tool:GetAttribute("ItemId") or tool:GetAttribute("Id")
            or tool:GetAttribute("WeaponId") or tool:GetAttribute("GunId")
        if itemId and itemId ~= "" then return "ITEMID_" .. tostring(itemId) end
        local partsData = {}
        for _, part in ipairs(tool:GetDescendants()) do
            if part:IsA("SpecialMesh") and part.MeshId and part.MeshId ~= "" then
                table.insert(partsData, "MESH_" .. part.MeshId .. "|TEX_" .. (part.TextureId or "NOTEX"))
            elseif part:IsA("MeshPart") and part.MeshId and part.MeshId ~= "" then
                local okT, tex = pcall(function() return part.TextureID end)
                table.insert(partsData, "MESH_" .. part.MeshId .. "|TEX_" .. ((okT and tex) or "NOTEX"))
            elseif part:IsA("Decal") and part.Texture and part.Texture ~= "" then
                table.insert(partsData, "DECAL_" .. part.Texture)
            end
        end
        if #partsData > 0 then
            table.sort(partsData)
            return "MESHKEY_" .. table.concat(partsData, ";")
        end
        local displayName = tool:GetAttribute("DisplayName") or tool.Name
        local rarity = tool:GetAttribute("RarityName") or tool:GetAttribute("Rarity") or "Common"
        local imageId = tool:GetAttribute("ImageId") or "NOIMAGE"
        return "NAME_" .. displayName .. "_" .. tool.Name .. "_" .. rarity .. "_" .. imageId
    end
    local keyCache = setmetatable({}, { __mode = "k" })
    local function cachedKey(tool)
        local k = keyCache[tool]
        if k == nil then
            k = generateUniqueKey(tool) or false
            keyCache[tool] = k
        end
        return k or nil
    end
    local function registerItems(folder)
        for _, tool in ipairs(folder:GetDescendants()) do
            if not tool:IsA("Tool") then continue end
            local key = generateUniqueKey(tool)
            if not key then continue end
            local displayName = tool:GetAttribute("DisplayName") or tool.Name
            local imageId = tool:GetAttribute("ImageId") or "rbxassetid://7072725737"
            local rarity = tool:GetAttribute("RarityName") or tool:GetAttribute("Rarity") or "Common"
            WeaponDB[key] = { Name = displayName, Rarity = rarity, ImageId = imageId, ToolName = tool.Name }
            if imageId and imageId ~= "" and not PreloadedImages[imageId] then
                PreloadedImages[imageId] = true
                task.spawn(function()
                    local okP = pcall(function()
                        ContentProvider:PreloadAsync({ imageId }, function(_, status)
                            ImageOK[imageId] = (status == Enum.AssetFetchStatus.Success)
                        end)
                    end)
                    if not okP and ImageOK[imageId] == nil then ImageOK[imageId] = false end
                end)
            end
        end
    end
    pcall(function()
        local itemsFolder = RS:WaitForChild("Items", 5)
        if itemsFolder then registerItems(itemsFolder) end
        local info = RS:FindFirstChild("ConsumableItemsInfo")
        if info then registerItems(info) end
        for _, obj in ipairs(RS:GetChildren()) do
            if obj:IsA("Folder") and (obj.Name:find("Weapon") or obj.Name:find("Item") or obj.Name:find("Tool")) then
                registerItems(obj)
            end
        end
        registerItems(game:GetService("StarterPack"))
    end)
    local function getWeaponInfo(tool)
        if not tool or not tool:IsA("Tool") then return nil end
        local key = cachedKey(tool)
        return key and WeaponDB[key]
    end


    -- ลำดับไอเทมของผู้เล่นแต่ละคน (คงที่ ไม่สลับตอนถือ/เก็บ)
    local order = {}
    local function getItems(char, player)
        local list = order[player]
        if not list then
            list = {}
            order[player] = list
        end
        local backpack = player:FindFirstChildOfClass("Backpack")
        for i = #list, 1, -1 do
            local par = list[i].Parent
            if not par or (par ~= char and par ~= backpack) then table.remove(list, i) end
        end
        local known = {}
        for _, t in ipairs(list) do known[t] = true end
        local function scan(container)
            if not container then return end
            for _, c in ipairs(container:GetChildren()) do
                if c:IsA("Tool") and c.Name ~= "Fists" and not known[c] then
                    known[c] = true
                    list[#list + 1] = c
                end
            end
        end
        scan(char)
        scan(backpack)
        local out = {}
        for i = 1, #list do
            if #out >= CFG.MaxItems then break end
            local info = getWeaponInfo(list[i])
            -- รูปไม่ขึ้น/ไม่รู้จัก = ข้ามไปเลย โชว์เฉพาะอันที่รูปโหลดสำเร็จ
            if info and info.ImageId and info.ImageId ~= "" and ImageOK[info.ImageId] == true then
                out[#out + 1] = {
                    slot = i,
                    img = info.ImageId,
                    color = RARITY_COLORS[info.Rarity] or UNKNOWN_BG,
                }
            end
        end
        return out
    end
    local objs = {}
    local function label(size, font)
        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Font = font or Enum.Font.GothamBold
        t.TextSize = size
        t.TextColor3 = WHITE
        t.TextStrokeColor3 = Color3.new(0, 0, 0)
        t.TextStrokeTransparency = 0.5
        t.AnchorPoint = Vector2.new(0.5, 0.5)
        t.Size = UDim2.fromOffset(160, CFG.LineH)
        t.Visible = false
        t.Active = false
        t.Parent = gui
        return t
    end
    local function itemCard()
        local card = Instance.new("Frame")
        card.AnchorPoint = Vector2.new(0.5, 0.5)
        card.Size = UDim2.fromOffset(CFG.CardSize, CFG.CardSize)
        card.BackgroundColor3 = UNKNOWN_BG
        card.BorderSizePixel = 0
        card.Visible = false
        card.Active = false
        card.Parent = gui
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, CFG.CardCorner)
        local img = Instance.new("ImageLabel")
        img.BackgroundTransparency = 1
        img.AnchorPoint = Vector2.new(0.5, 0.5)
        img.Position = UDim2.fromScale(0.5, 0.5)
        img.Size = UDim2.new(1, -4, 1, -4)
        img.ScaleType = Enum.ScaleType.Fit
        img.Image = ""
        img.ZIndex = 1
        img.Parent = card
        local num
        if CFG.ShowSlotNum then
            num = Instance.new("TextLabel")
            num.BackgroundTransparency = 1
            num.Font = Enum.Font.GothamBold
            num.TextSize = CFG.SlotNumSize
            num.TextColor3 = WHITE
            num.TextStrokeColor3 = Color3.new(0, 0, 0)
            num.TextStrokeTransparency = 0.3
            num.TextXAlignment = Enum.TextXAlignment.Left
            num.TextYAlignment = Enum.TextYAlignment.Top
            num.Position = UDim2.fromOffset(2, 0)
            num.Size = UDim2.fromOffset(10, 10)
            num.ZIndex = 2
            num.Active = false
            num.Parent = card
        end
        return { card = card, img = img, num = num, lastImg = nil }
    end
    local function newObj()
        local hi = Instance.new("Highlight")
        hi.FillColor, hi.OutlineColor = WHITE, WHITE
        hi.FillTransparency, hi.OutlineTransparency = CFG.HiFillTr, 0.3
        hi.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hi.Enabled = false
        hi.Parent = hiFolder
        local o = {
            name = label(CFG.NameSize, Enum.Font.GothamMedium),
            hp = label(CFG.HpSize),
            dist = label(CFG.DistSize),
            hi = hi,
            items = {}, itemData = {}, itemAt = 0,
        }
        for i = 1, CFG.MaxItems do o.items[i] = itemCard() end
        return o
    end
    local function hide(o)
        o.name.Visible, o.hp.Visible, o.dist.Visible = false, false, false
        o.hi.Enabled = false
        for _, it in ipairs(o.items) do it.card.Visible = false end
    end
    local function destroyObj(p)
        order[p] = nil
        local o = objs[p]
        if not o then return end
        for _, k in ipairs({ "name", "hp", "dist" }) do pcall(function() o[k]:Destroy() end) end
        pcall(function() o.hi:Destroy() end)
        for _, it in ipairs(o.items) do pcall(function() it.card:Destroy() end) end
        objs[p] = nil
    end
    local function update()
        if GEN ~= env.EspGen then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local now = os.clock()
        local lockedChar = env.AimLockedChar
        local LH = CFG.LineH
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                local o = objs[p]
                if not o then
                    if not CFG.On then continue end
                    o = newObj()
                    objs[p] = o
                end
                local char = p.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local head = char and char:FindFirstChild("Head")
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local shown = false
                if CFG.On and hum and head and root and hum.Health > 0 then
                    local dist = (root.Position - cam.CFrame.Position).Magnitude
                    local rsp, on = cam:WorldToViewportPoint(root.Position)
                    if on and dist <= CFG.MaxDist then
                        shown = true
                        local top = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 1.2, 0))
                        local cx = rsp.X
                        local y = top.Y - 2
                        -- 1) ระยะ (ล่างสุด ติดหัว)
                        o.dist.Visible = CFG.Distance
                        if CFG.Distance then
                            o.dist.Text = math.floor(dist) .. " studs"
                            o.dist.Position = UDim2.fromOffset(cx, y - LH / 2)
                            y = y - LH
                        end
                        -- 2) เลือด
                        o.hp.Visible = CFG.Health
                        if CFG.Health then
                            o.hp.Text = math.floor(hum.Health + 0.5) .. "hp"
                            o.hp.Position = UDim2.fromOffset(cx, y - LH / 2)
                            y = y - LH
                        end
                        -- 3) การ์ดไอเทม (เฉพาะที่รูปขึ้น)
                        local n = 0
                        if CFG.Items then
                            if now - o.itemAt >= CFG.ItemRefresh then
                                o.itemAt = now
                                local okI, items = pcall(getItems, char, p)
                                o.itemData = okI and items or {}
                            end
                            local items = o.itemData
                            n = #items
                            local step = CFG.CardSize + CFG.CardGap
                            local cy = y - CFG.CardSize / 2 - 2
                            for i = 1, CFG.MaxItems do
                                local it, data = o.items[i], items[i]
                                if data then
                                    if it.lastImg ~= data.img then
                                        it.img.Image = data.img
                                        it.lastImg = data.img
                                    end
                                    it.card.BackgroundColor3 = data.color
                                    if it.num then it.num.Text = tostring(data.slot) end
                                    it.card.Position = UDim2.fromOffset(cx - (n - 1) * step / 2 + (i - 1) * step, cy)
                                    it.card.Visible = true
                                else
                                    it.card.Visible = false
                                end
                            end
                            if n > 0 then y = y - CFG.CardSize - 4 end
                        else
                            for _, it in ipairs(o.items) do it.card.Visible = false end
                        end
                        -- 4) ชื่อ (บนสุด)
                        local locked = (lockedChar == char)
                        o.name.Visible = CFG.Name
                        if CFG.Name then
                            o.name.Text = p.DisplayName
                            o.name.TextColor3 = locked and Color3.fromRGB(255, 45, 45) or WHITE
                            o.name.Position = UDim2.fromOffset(cx, y - LH / 2)
                        end
                        -- ไฮไลท์ขาว (ตอนถูกล็อกเป็นแดงอ่อน)
                        o.hi.Adornee = char
                        o.hi.Enabled = CFG.Highlight
                        if locked then
                            o.hi.FillColor, o.hi.OutlineColor = LOCK_RED, LOCK_RED
                            o.hi.FillTransparency = CFG.HiLockFillTr
                        else
                            o.hi.FillColor, o.hi.OutlineColor = WHITE, WHITE
                            o.hi.FillTransparency = CFG.HiFillTr
                        end
                    end
                end
                if not shown then hide(o) end
            end
        end
    end
    env.EspConn = RunService.RenderStepped:Connect(function()
        local ok, err = pcall(update)
        if not ok and not env.EspWarned then
            env.EspWarned = true
            warn("[ESP] error: " .. tostring(err))
        end
    end)
    env.EspRemoving = Players.PlayerRemoving:Connect(destroyObj)
    env.EspStop = function()
        CFG.On = false
        pcall(function() env.EspConn:Disconnect() end)
        pcall(function() env.EspRemoving:Disconnect() end)
        pcall(function() gui:Destroy() end)
        pcall(function() hiFolder:Destroy() end)
        env.EspStop = nil
    end
    _G.EspConfig = CFG
    if EspTab then
        EspTab:Section({ Title = "ESP :" })
        EspTab:Toggle({
            Title = "open Esp",
            Desc = "เปิด/ปิด ESP ทั้งหมด แสดงข้อมูลผู้เล่นเหนือหัวตามที่เลือกไว้ด้านล่าง",
            Flag = "EspOn",
            Value = CFG.On,
            Callback = function(s) CFG.On = s end,
        })
EspTab:Divider()
EspTab:Space()
        EspTab:Toggle({
            Title = "ESP Name",
            Desc = "ชื่อผู้เล่นบนสุดของกอง",
            Flag = "EspName",
            Value = CFG.Name,
            Callback = function(s) CFG.Name = s end,
        })
        EspTab:Toggle({
            Title = "ESP Items",
            Desc = "การ์ดไอเทมใต้ชื่อ (สูงสุด 3 ชิ้น) โชว์เฉพาะอันที่รูปโหลดขึ้น",
            Flag = "EspItems",
            Value = CFG.Items,
            Callback = function(s) CFG.Items = s end,
        })
        EspTab:Toggle({
            Title = "ESP Health",
            Desc = "ตัวเลขเลือด เช่น 100hp ใต้การ์ดไอเทม",
            Flag = "EspHealth",
            Value = CFG.Health,
            Callback = function(s) CFG.Health = s end,
        })
        EspTab:Toggle({
            Title = "ESP Distance",
            Desc = "ระยะห่างเป็น studs ล่างสุด ติดหัวผู้เล่น",
            Flag = "EspDistance",
            Value = CFG.Distance,
            Callback = function(s) CFG.Distance = s end,
        })
        EspTab:Toggle({
            Title = "ESP Highlight",
            Desc = "ไฮไลท์ตัวผู้เล่นสีขาวมองทะลุกำแพง (ถูกล็อกเป้าอยู่จะเป็นแดงอ่อน)",
            Flag = "EspHighlight",
            Value = CFG.Highlight,
            Callback = function(s) CFG.Highlight = s end,
        })
EspTab:Divider()
EspTab:Space()
        EspTab:Slider({
            Title = "Esp Max Dist (studs)",
            Desc = "ผู้เล่นที่อยู่ไกลกว่าค่านี้จะไม่ถูกวาด ตั้งน้อยลงเพื่อให้เกมลื่นขึ้น",
            Flag = "EspMaxDist",
            Value = { Min = 100, Max = 5000, Default = CFG.MaxDist },
            Callback = function(v) CFG.MaxDist = v end,
        })
    else
        print("[ESP] เปิดแล้ว (ปิดด้วย getgenv().EspStop())")
    end
end


do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local lp = Players.LocalPlayer

    local CFG = {
        FOLDER = "Vehicles",
        OWNER_FIELD = "OwnerUserId",
        OWN_ONLY = true,
        SPEED = 120,
        SPEED_MIN = 20, SPEED_MAX = 400, SPEED_STEP = 10,
        KEY_SPEED_RATE = 120,
        VSPEED = 70,
        H_BELOW = 20, H_ABOVE = 600,
        TURN_RATE = math.rad(220),
        NOSE_OFFSET_DEG = 0,
        DEADZONE = 0.1,
        JOY_RADIUS = 60,
        KNOB = 38,
        AUTO_ALIGN = true,
        JOY_FROM_LEFT = 90,
        JOY_FROM_BOTTOM = 90,
        PANEL_W = 190,
    }

    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    env.FlyCarGen = (env.FlyCarGen or 0) + 1
    local GEN = env.FlyCarGen
    if env.FlyCarConn then pcall(function() env.FlyCarConn:Disconnect() end) end
    for _, c in ipairs(env.FlyCarInputConns or {}) do pcall(function() c:Disconnect() end) end
    local inputConns = {}
    env.FlyCarInputConns = inputConns

    local HttpService = game:GetService("HttpService")
    local SAVE_FILE = "FlyCarUI.json"
    local function loadSaved()
        local ok, data = pcall(function()
            if isfile and readfile and isfile(SAVE_FILE) then
                return HttpService:JSONDecode(readfile(SAVE_FILE))
            end
        end)
        return (ok and type(data) == "table") and data or nil
    end
    local saved = env.FlyCarPos or loadSaved() or {}
    saved.joy = nil
    local function persist()
        env.FlyCarPos = saved
        pcall(function() if writefile then writefile(SAVE_FILE, HttpService:JSONEncode(saved)) end end)
    end

    local enabled = false
    local joy = Vector2.zero
    local targetY = nil
    local hLo, hHi = -math.huge, math.huge

    local DARK = Color3.fromRGB(35, 35, 45)
    local GREY = Color3.fromRGB(150, 150, 160)
    local WHITE = Color3.new(1, 1, 1)

    local function notify(text)
        print("[FlyCar] " .. text)
        pcall(function() WindUI:Notify({ Title = "Flying Car", Content = text, Duration = 3 }) end)
    end

    local parent = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
    local old = parent:FindFirstChild("FlyCarGui")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "FlyCarGui"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Enabled = false
    gui.Parent = parent

    local R = CFG.JOY_RADIUS
    local base = Instance.new("Frame")
    base.AnchorPoint = Vector2.new(0.5, 0.5)
    base.Size = UDim2.fromOffset(R * 2, R * 2)
    base.BackgroundColor3 = WHITE
    base.BackgroundTransparency = 0.55
    base.BorderSizePixel = 0
    base.Active = true
    base.Parent = gui
    Instance.new("UICorner", base).CornerRadius = UDim.new(1, 0)
    local baseStroke = Instance.new("UIStroke", base)
    baseStroke.Color = WHITE
    baseStroke.Thickness = 2
    baseStroke.Transparency = 0.15

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(CFG.KNOB, CFG.KNOB)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.fromScale(0.5, 0.5)
    knob.BackgroundColor3 = WHITE
    knob.BackgroundTransparency = 0.05
    knob.BorderSizePixel = 0
    knob.Parent = base
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local knobStroke = Instance.new("UIStroke", knob)
    knobStroke.Color = GREY
    knobStroke.Thickness = 1.5

    local PW = CFG.PANEL_W
    local PH = 122
    local panel = Instance.new("Frame")
    panel.AnchorPoint = Vector2.new(0, 1)
    panel.Size = UDim2.fromOffset(PW, PH)
    panel.BackgroundColor3 = WHITE
    panel.BackgroundTransparency = 0.15
    panel.BorderSizePixel = 0
    panel.Active = true
    panel.Parent = gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
    local panelStroke = Instance.new("UIStroke", panel)
    panelStroke.Color = WHITE
    panelStroke.Thickness = 1.5
    panelStroke.Transparency = 0.2

    local panelHandle = Instance.new("TextLabel")
    panelHandle.Position = UDim2.fromOffset(4, 4)
    panelHandle.Size = UDim2.new(1, -40, 0, 20)
    panelHandle.BackgroundColor3 = Color3.fromRGB(232, 232, 238)
    panelHandle.BackgroundTransparency = 0.1
    panelHandle.BorderSizePixel = 0
    panelHandle.Active = true
    panelHandle.Font = Enum.Font.GothamBold
    panelHandle.TextSize = 11
    panelHandle.TextColor3 = GREY
    panelHandle.Text = "☰  ย้าย"
    panelHandle.Parent = panel
    Instance.new("UICorner", panelHandle).CornerRadius = UDim.new(0, 8)

    local resetBtn = Instance.new("TextButton")
    resetBtn.AnchorPoint = Vector2.new(1, 0)
    resetBtn.Position = UDim2.new(1, -4, 0, 4)
    resetBtn.Size = UDim2.fromOffset(28, 20)
    resetBtn.BackgroundColor3 = Color3.fromRGB(232, 232, 238)
    resetBtn.BackgroundTransparency = 0.1
    resetBtn.BorderSizePixel = 0
    resetBtn.Font = Enum.Font.GothamBold
    resetBtn.TextSize = 14
    resetBtn.TextColor3 = DARK
    resetBtn.Text = "↺"
    resetBtn.Parent = panel
    Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 8)

    local function isPress(i)
        return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
    end

    local function makeSlider(title, y, minV, maxV, step, getV, setV, fmt)
        local lab = Instance.new("TextLabel")
        lab.BackgroundTransparency = 1
        lab.Position = UDim2.fromOffset(12, y)
        lab.Size = UDim2.fromOffset(PW - 24, 16)
        lab.Font = Enum.Font.GothamBold
        lab.TextSize = 13
        lab.TextColor3 = DARK
        lab.TextXAlignment = Enum.TextXAlignment.Left
        lab.Parent = panel

        local hit = Instance.new("Frame")
        hit.BackgroundTransparency = 1
        hit.Position = UDim2.fromOffset(12, y + 16)
        hit.Size = UDim2.fromOffset(PW - 24, 26)
        hit.Active = true
        hit.Parent = panel

        local track = Instance.new("Frame")
        track.AnchorPoint = Vector2.new(0, 0.5)
        track.Position = UDim2.fromScale(0, 0.5)
        track.Size = UDim2.new(1, 0, 0, 6)
        track.BackgroundColor3 = Color3.fromRGB(215, 215, 222)
        track.BorderSizePixel = 0
        track.Parent = hit
        Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.fromScale(0, 1)
        fill.BackgroundColor3 = GREY
        fill.BorderSizePixel = 0
        fill.Parent = track
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

        local k = Instance.new("Frame")
        k.AnchorPoint = Vector2.new(0.5, 0.5)
        k.Size = UDim2.fromOffset(18, 18)
        k.Position = UDim2.fromScale(0, 0.5)
        k.BackgroundColor3 = WHITE
        k.BorderSizePixel = 0
        k.Parent = track
        Instance.new("UICorner", k).CornerRadius = UDim.new(1, 0)
        local ks = Instance.new("UIStroke", k)
        ks.Color = GREY
        ks.Thickness = 2

        local lo, hi = minV, maxV
        local S = {}
        function S.refresh()
            local v = math.clamp(getV(), lo, hi)
            local f = (hi > lo) and (v - lo) / (hi - lo) or 0
            k.Position = UDim2.new(f, 0, 0.5, 0)
            fill.Size = UDim2.fromScale(f, 1)
            lab.Text = title .. ": " .. fmt(v)
        end
        function S.setRange(a, b) lo, hi = a, b S.refresh() end

        local function setFromX(x)
            local f = math.clamp((x - hit.AbsolutePosition.X) / math.max(hit.AbsoluteSize.X, 1), 0, 1)
            local v = lo + f * (hi - lo)
            v = math.floor(v / step + 0.5) * step
            setV(math.clamp(v, lo, hi))
            S.refresh()
        end

        local drag
        inputConns[#inputConns + 1] = hit.InputBegan:Connect(function(i)
            if isPress(i) and not drag then drag = i setFromX(i.Position.X) end
        end)
        inputConns[#inputConns + 1] = UIS.InputChanged:Connect(function(i)
            if not drag then return end
            local same = i == drag
                or (drag.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)
            if same then setFromX(i.Position.X) end
        end)
        inputConns[#inputConns + 1] = UIS.InputEnded:Connect(function(i)
            if drag and (i == drag or (isPress(i) and i.UserInputType == drag.UserInputType)) then drag = nil end
        end)

        S.refresh()
        return S
    end

    local speedSlider = makeSlider("Speed", 30, CFG.SPEED_MIN, CFG.SPEED_MAX, CFG.SPEED_STEP,
        function() return CFG.SPEED end,
        function(v) CFG.SPEED = v end,
        function(v) return tostring(math.floor(v)) end)

    local heightSlider = makeSlider("Height", 76, 0, 100, 1,
        function() return targetY or 0 end,
        function(v) targetY = v end,
        function(v) return tostring(math.floor(v)) end)

    local function gameThumbCenter()
        local pg = lp:FindFirstChildOfClass("PlayerGui")
        local tg = pg and pg:FindFirstChild("TouchGui")
        local cf = tg and tg:FindFirstChild("TouchControlFrame")
        local tf = cf and cf:FindFirstChild("ThumbstickFrame")
        if tf and tf:IsA("GuiObject") and tf.AbsoluteSize.X > 0 and tf.AbsoluteSize.X < 300 then
            return tf.AbsolutePosition + tf.AbsoluteSize / 2
        end
        return nil
    end

    local function viewport()
        return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    end

    local function layout()
        local vp = viewport()
        local cx, cy = CFG.JOY_FROM_LEFT, vp.Y - CFG.JOY_FROM_BOTTOM
        if CFG.AUTO_ALIGN then
            local ok, c = pcall(gameThumbCenter)
            if ok and c then cx, cy = c.X, c.Y end
        end
        local px, py = cx + R + 14, cy + R
        if saved.panel then px, py = saved.panel[1] * vp.X, saved.panel[2] * vp.Y end
        cx = math.clamp(cx, R, vp.X - R)
        cy = math.clamp(cy, R, vp.Y - R)
        px = math.clamp(px, 0, math.max(vp.X - PW, 0))
        py = math.clamp(py, PH, vp.Y)
        base.Position = UDim2.fromOffset(cx, cy)
        panel.Position = UDim2.fromOffset(px, py)
    end

    local function makeDraggable(handle, getPos, setPos, onDone)
        local drag, startMouse, startPos
        inputConns[#inputConns + 1] = handle.InputBegan:Connect(function(i)
            if isPress(i) and not drag then
                drag = i
                startMouse = Vector2.new(i.Position.X, i.Position.Y)
                startPos = getPos()
            end
        end)
        inputConns[#inputConns + 1] = UIS.InputChanged:Connect(function(i)
            if not drag then return end
            local same = i == drag
                or (drag.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)
            if same then
                setPos(startPos + (Vector2.new(i.Position.X, i.Position.Y) - startMouse))
            end
        end)
        inputConns[#inputConns + 1] = UIS.InputEnded:Connect(function(i)
            if drag and (i == drag or (isPress(i) and i.UserInputType == drag.UserInputType)) then
                drag = nil
                onDone()
            end
        end)
    end

    makeDraggable(panelHandle,
        function() return Vector2.new(panel.Position.X.Offset, panel.Position.Y.Offset) end,
        function(p)
            local vp = viewport()
            panel.Position = UDim2.fromOffset(
                math.clamp(p.X, 0, math.max(vp.X - PW, 0)),
                math.clamp(p.Y, PH, vp.Y))
        end,
        function()
            local vp = viewport()
            saved.panel = { panel.Position.X.Offset / vp.X, panel.Position.Y.Offset / vp.Y }
            persist()
        end)

    local function resetLayout()
        saved.joy, saved.panel = nil, nil
        persist()
        layout()
    end
    inputConns[#inputConns + 1] = resetBtn.Activated:Connect(resetLayout)
    _G.FlyCarResetUI = resetLayout

    local active

    local function updateJoy(pos)
        local center = base.AbsolutePosition + base.AbsoluteSize / 2
        local off = Vector2.new(pos.X, pos.Y) - center
        if off.Magnitude > R then off = off.Unit * R end
        knob.Position = UDim2.new(0.5, off.X, 0.5, off.Y)
        joy = off / R
    end

    local function resetJoy()
        active, joy = nil, Vector2.zero
        knob.Position = UDim2.fromScale(0.5, 0.5)
    end

    inputConns[#inputConns + 1] = base.InputBegan:Connect(function(i)
        if isPress(i) and not active then
            active = i
            updateJoy(i.Position)
        end
    end)
    inputConns[#inputConns + 1] = UIS.InputChanged:Connect(function(i)
        if not active then return end
        local same = i == active
            or (active.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)
        if same then updateJoy(i.Position) end
    end)
    inputConns[#inputConns + 1] = UIS.InputEnded:Connect(function(i)
        if active and (i == active or (isPress(i) and i.UserInputType == active.UserInputType)) then resetJoy() end
    end)

    local function matchesMe(v)
        return v == lp.UserId or v == tostring(lp.UserId) or v == lp.Name
    end

    local function carOfSeat(seat)
        local folder = workspace:FindFirstChild(CFG.FOLDER)
        if not (folder and seat) then return nil end
        local m = seat
        while m and m.Parent ~= folder do m = m.Parent end
        if not (m and m:IsA("Model")) then return nil end
        if CFG.OWN_ONLY and not matchesMe(m:GetAttribute(CFG.OWNER_FIELD)) then return nil end
        return m
    end

    local curSeat, curCar
    local function setUiVisible(v)
        if gui.Enabled == v then return end
        if v then layout() end
        gui.Enabled = v
        if not v then resetJoy() end
    end

    local function onEnterCar(car)
        local y = car:GetPivot().Position.Y
        targetY = y
        hLo, hHi = y - CFG.H_BELOW, y + CFG.H_ABOVE
        heightSlider.setRange(hLo, hHi)
    end

    local function flatten(v)
        local f = Vector3.new(v.X, 0, v.Z)
        return f.Magnitude > 1e-3 and f.Unit or nil
    end

    env.FlyCarConn = RunService.Heartbeat:Connect(function(dt)
        if env.FlyCarGen ~= GEN then return end
        local ok, err = pcall(function()
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            local seat = hum and hum.SeatPart
            if not (enabled and seat) then
                curSeat, curCar = nil, nil
                return setUiVisible(false)
            end
            if seat ~= curSeat then
                curSeat, curCar = seat, carOfSeat(seat)
                if curCar then onEnterCar(curCar) end
            end
            local car = curCar
            if not (car and car.Parent) then return setUiVisible(false) end
            setUiVisible(true)

            local P = car:GetPivot()
            local newP = P
            local move = Vector3.zero

            local typing = UIS:GetFocusedTextBox() ~= nil
            local function key(k) return (not typing) and UIS:IsKeyDown(k) end

            local dv = (key(Enum.KeyCode.G) and 1 or 0) - (key(Enum.KeyCode.H) and 1 or 0)
            if dv ~= 0 then
                CFG.SPEED = math.clamp(CFG.SPEED + dv * CFG.KEY_SPEED_RATE * dt, CFG.SPEED_MIN, CFG.SPEED_MAX)
                speedSlider.refresh()
            end

            local dh = (key(Enum.KeyCode.Y) and 1 or 0) - (key(Enum.KeyCode.T) and 1 or 0)
            if dh ~= 0 then
                targetY = math.clamp((targetY or P.Position.Y) + dh * CFG.VSPEED * dt, hLo, hHi)
                heightSlider.refresh()
            end

            local kv = Vector2.new(
                (key(Enum.KeyCode.D) and 1 or 0) - (key(Enum.KeyCode.A) and 1 or 0),
                (key(Enum.KeyCode.S) and 1 or 0) - (key(Enum.KeyCode.W) and 1 or 0))
            local jv = joy + kv
            if jv.Magnitude > 1 then jv = jv.Unit end
            local mag = math.min(jv.Magnitude, 1)

            if mag > CFG.DEADZONE then
                local cam = workspace.CurrentCamera.CFrame
                local fwd = flatten(cam.LookVector) or flatten(cam.UpVector) or Vector3.new(0, 0, -1)
                local right = flatten(cam.RightVector) or Vector3.new(1, 0, 0)
                local dir = right * jv.X + fwd * -jv.Y
                if dir.Magnitude > 1e-3 then
                    dir = dir.Unit
                    move += dir * CFG.SPEED * mag * dt

                    local nose = CFrame.Angles(0, math.rad(CFG.NOSE_OFFSET_DEG), 0):VectorToWorldSpace(seat.CFrame.LookVector)
                    local f = flatten(nose)
                    if f then
                        local ang = math.atan2(f:Cross(dir).Y, f:Dot(dir))
                        local lim = CFG.TURN_RATE * dt
                        ang = math.clamp(ang, -lim, lim)
                        newP = CFrame.new(P.Position) * CFrame.Angles(0, ang, 0) * (P - P.Position)
                    end
                end
            end

            if targetY then
                local dy = math.clamp(targetY - P.Position.Y, -CFG.VSPEED * dt, CFG.VSPEED * dt)
                if math.abs(dy) > 1e-4 then move += Vector3.new(0, dy, 0) end
            end

            car:PivotTo(newP + move)
            local root = seat.AssemblyRootPart or seat
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
        if not ok then
            warn("[FlyCar] error: " .. tostring(err))
            enabled = false
            setUiVisible(false)
        end
    end)

    local function setEnabled(on)
        enabled = on and true or false
        if not enabled then setUiVisible(false) end
        notify(enabled and "เปิดรถบิน: ขึ้นรถของตัวเองแล้วลากจอย (คอม: WASD/Y/T/G/H)" or "ปิดรถบิน")
    end
    _G.FlyCar = setEnabled

    if CarTab then
        local okUI, uiErr = pcall(function()
            CarTab:Toggle({
                Title = "🚗 Flying Car (รถบิน)",
                Flag = "FlyCar",
                Value = false,
                Callback = setEnabled,
            })
        end)
        if not okUI then warn("[FlyCar] สร้าง Toggle ไม่ได้: " .. tostring(uiErr)) end
    end
end



local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer

local bankButton = farmingTab:Button({
    Title = "🏦 Bank Balance :",
    Desc = "<font color=\"rgb(0,255,255)\">$0</font>", -- สีฟ้าสดใส
    Locked = false,
    Callback = function()
        -- ไม่ต้องทำอะไรเมื่อกด
    end
})

-- สร้างปุ่มสำหรับดูเงินในมือ
local handButton = farmingTab:Button({
    Title = "💵 Hand Balance :",
    Desc = "<font color=\"rgb(0,255,0)\">$0</font>", -- สีเขียวสดใส
    Locked = false,
    Callback = function()
        -- ไม่ต้องทำอะไรเมื่อกด
    end
})

-- ฟังก์ชันดึงจำนวนเงิน ATM (แมพนี้ไม่มีโมดูล Data: หาจากแอตทริบิวต์ที่ชื่อมี bank ก่อน ไม่งั้นใช้ยอดตอนฝากล่าสุด)
local function GetBankMoney()
    for k, v in pairs(lp:GetAttributes()) do
        if type(v) == "number" and tostring(k):lower():find("bank", 1, true) then
            return v
        end
    end
    return tonumber(_G.XXBankBalance) or 0
end

-- ฟังก์ชันดึงจำนวนเงินในมือ (แอตทริบิวต์ตัวเดียวกับ cashNow ของสคริปต์ฟาร์ม)
local function GetHandMoney()
    return tonumber(lp:GetAttribute("Money")) or tonumber(lp:GetAttribute("Cash")) or 0
end

-- อัปเดต Desc ทุกเฟรม
RunService.RenderStepped:Connect(function()
    if bankButton and bankButton.SetDesc then
        local bankMoney = GetBankMoney()
        bankButton:SetDesc(("<font color=\"rgb(0,255,255)\">$%s</font>"):format(tostring(bankMoney)))
    end
    if handButton and handButton.SetDesc then
        local handMoney = GetHandMoney()
        handButton:SetDesc(("<font color=\"rgb(0,255,0)\">$%s</font>"):format(tostring(handMoney)))
    end
end)



-- Server tab (XXSpin) | วางหลังประกาศ MainSection / ConfigTab / Window ของฮับ
do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local TeleportService = game:GetService("TeleportService")
    local HttpService = game:GetService("HttpService")
    local LocalPlayer = Players.LocalPlayer

    
    -- รันซ้ำแล้วไม่ซ้อนกัน
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    env.ServerGen = (env.ServerGen or 0) + 1
    local GEN = env.ServerGen
    local function alive() return env.ServerGen == GEN end
    if env.ServerConn then pcall(function() env.ServerConn:Disconnect() end) end

    local placeId = game.PlaceId -- ใช้แมพปัจจุบันเสมอ (ของเดิมฮาร์ดโค้ด PlaceId ของแมพ BlockSpin)
    local jobInput = ""
    local TargetPlayers = 15

    local function notify(title, text)
        print(("[Server] %s: %s"):format(title, text))
        pcall(function() WindUI:Notify({ Title = title, Content = text, Duration = 3 }) end)
    end

    -- ---------- Ping / FPS / Players ----------
    local statsButton
    pcall(function()
        statsButton = ConfigTab:Button({
            Title = '<font color="rgb(255,0,0)">Ping : 0ms</font> | <font color="rgb(0,255,0)">FPS : 0</font> | <font color="rgb(0,170,255)">Players : 0</font>',
            Callback = function() end,
        })
    end)

    local frames = 0
    env.ServerConn = RunService.RenderStepped:Connect(function() frames += 1 end)

    -- อัปเดตป้ายทุก 0.5 วิ (ของเดิมยิง SetTitle ทุกเฟรม)
    task.spawn(function()
        local last = os.clock()
        while alive() do
            task.wait(0.5)
            local now = os.clock()
            local fps = math.floor(frames / math.max(now - last, 1e-3) + 0.5)
            frames, last = 0, now
            local okPing, ping = pcall(function() return math.floor(LocalPlayer:GetNetworkPing() * 1000) end)
            local count = #Players:GetPlayers()
            if statsButton and type(statsButton.SetTitle) == "function" then
                pcall(statsButton.SetTitle, statsButton, ('<font color="rgb(255,0,0)">Ping : %dms</font> | <font color="rgb(0,255,0)">FPS : %d</font> | <font color="rgb(0,170,255)">Players : %d</font>')
                    :format(okPing and ping or 0, fps, count))
            end
        end
    end)

ConfigTab:Divider()
ConfigTab:Space()

    -- ---------- Server state ----------
    pcall(function() ConfigTab:Section({ Title = "💻Server state :" }) end)
    pcall(function()
        ConfigTab:Code({ Title = "Server Id :", Code = "ServerId : " .. tostring(game.JobId) })
    end)

    ConfigTab:Button({
        Title = "Copy serverId",
        Callback = function()
            if typeof(setclipboard) == "function" then
                pcall(setclipboard, game.JobId)
                notify("Server", "คัดลอก JobId แล้ว")
            else
                notify("Server", "executor ไม่มี setclipboard: " .. tostring(game.JobId))
            end
        end,
    })

    ConfigTab:Input({
        Title = "🌐JobId :",
        Placeholder = "ใส่ ID",
        Callback = function(text)
            jobInput = tostring(text or ""):gsub("%s+", "") -- ตัดช่องว่างที่ติดมาตอนวาง
        end,
    })

    ConfigTab:Button({
        Title = "🎮Join JobId",
        Callback = function()
            if jobInput == "" then return notify("Server", "ใส่ JobId ให้ถูกต้อง") end
            if jobInput == game.JobId then return notify("Server", "อยู่เซิร์ฟนี้อยู่แล้ว") end
            local ok, err = pcall(function()
                TeleportService:TeleportToPlaceInstance(placeId, jobInput, LocalPlayer)
            end)
            if not ok then notify("Server", "เข้าเซิร์ฟไม่ได้: " .. tostring(err)) end
        end,
    })

    -- ---------- Server Hop ----------
    local function httpGet(url)
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if ok and type(body) == "string" and body ~= "" then return body end
        local req = (typeof(request) == "function" and request) or (typeof(http_request) == "function" and http_request)
        if req then
            local ok2, res = pcall(req, { Url = url, Method = "GET" })
            if ok2 and res and res.Body and res.Body ~= "" then return res.Body end
        end
        return nil
    end

    local function GetServers(cursor)
        -- เรียงจากคนน้อยไปมาก (Asc) เจอเซิร์ฟโล่งเร็วกว่าเดิมที่เรียงมากไปน้อย
        local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s"):format(
            placeId, cursor and ("&cursor=" .. cursor) or "")
        local body = httpGet(url)
        if not body then return nil end
        local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
        return ok and type(data) == "table" and type(data.data) == "table" and data or nil
    end

    local hopping, hopToken = false, 0
    local tried = {}

    local function startHop()
        hopToken += 1
        local token = hopToken
        hopping = true
        tried = {}
        task.spawn(function()
            notify("Server Hop", "ค้นหาเซิร์ฟคน ≤ " .. TargetPlayers .. " ...")
            local backoff = 1
            while hopping and token == hopToken and alive() do
                local cursor, pages, foundAny = nil, 0, false
                repeat
                    local data = GetServers(cursor)
                    if not data then
                        task.wait(backoff) -- โดนจำกัดความถี่หรือเน็ตสะดุด: รอแล้วลองใหม่ ค่อยๆ เพิ่มเวลา
                        backoff = math.min(backoff * 2, 10)
                        break
                    end
                    backoff = 1
                    pages += 1
                    for _, server in ipairs(data.data) do
                        local playing = server.playing or 0
                        local full = server.maxPlayers and playing >= server.maxPlayers
                        if server.id ~= game.JobId and not tried[server.id] and not full and playing <= TargetPlayers then
                            tried[server.id] = true
                            foundAny = true
                            notify("Server Hop", ("เจอเซิร์ฟ %d คน กำลังย้าย"):format(playing))
                            pcall(function()
                                TeleportService:TeleportToPlaceInstance(placeId, server.id, LocalPlayer)
                            end)
                            task.wait(6) -- ถ้าย้ายสำเร็จเรากำลังจะหลุดเซิร์ฟนี้ไปแล้ว ถ้ายังอยู่แปลว่าไม่ติด ลองตัวต่อไป
                            if not (hopping and token == hopToken and alive()) then return end
                        end
                    end
                    cursor = data.nextPageCursor
                until not cursor or pages >= 10 or not (hopping and token == hopToken)
                if not foundAny then task.wait(3) end -- ไม่เจอเลยรอบนี้ พักก่อนสแกนใหม่
            end
        end)
    end

    ConfigTab:Slider({
        Title = "Max Players",
        Desc = "เลือกจำนวนคนในแต่ละ server เข้าไป",
        Flag = "HopMaxPlayers",
        Step = 1,
        Value = { Min = 1, Max = 16, Default = TargetPlayers },
        Callback = function(v) TargetPlayers = math.floor(tonumber(v) or TargetPlayers) end,
    })

    ConfigTab:Button({
        Title = "Server Hop",
        Desc = "กดอีกครั้งระหว่างค้นหาเพื่อหยุด",
        Callback = function()
            if hopping then
                hopping = false
                hopToken += 1
                notify("Server Hop", "หยุดค้นหาแล้ว")
            else
                startHop()
            end
        end,
    })

    -- ---------- Rejoin ----------
    local function Rejoin()
        local ok, err = pcall(function()
            TeleportService:TeleportToPlaceInstance(placeId, game.JobId, LocalPlayer)
        end)
        if not ok then
            warn("Rejoin แบบ instance เดิมล้มเหลว:", err)
            pcall(function() TeleportService:Teleport(placeId, LocalPlayer) end)
        end
    end

    ConfigTab:Button({ Title = "Rejoin", Callback = Rejoin })
end

ConfigTab:Divider()
ConfigTab:Space()


;(function()
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")

local FILE = "DekhoiFpsBoost.json"

local CFG = {
    SKY_ID = "140698133250102",
    FOLIAGE = { "tree", "bush", "leaf", "leaves", "branch", "foliage", "shrub", "hedge", "flower", "palm", "pine", "twig", "vine", "plant" },
    PROTECT = { "dumpster", "bin", "seat", "chair", "spawn" },
    MAX_PART = 60,
    MAX_MODEL = 80,
}

local EFFECT_CLASSES = {
    Atmosphere = true,
    Clouds = true,
    BloomEffect = true,
    BlurEffect = true,
    ColorCorrectionEffect = true,
    DepthOfFieldEffect = true,
    SunRaysEffect = true,
}

local LIGHT_CLASSES = {
    PointLight = true,
    SpotLight = true,
    SurfaceLight = true,
}

local opts = { light = false, tex = false, fol = false }
local conns = {}
local scanGen = 0

local function notify(t)
    print("[FPS] " .. tostring(t))
    pcall(function()
        StarterGui:SetCore("SendNotification", { Title = "FPS Boost", Text = tostring(t), Duration = 3 })
    end)
end

local function loadSaved()
    local ok, data = pcall(function()
        if isfile and readfile and isfile(FILE) then
            return HttpService:JSONDecode(readfile(FILE))
        end
    end)
    if ok and type(data) == "table" then return data end
    return {}
end

local function save()
    pcall(function()
        if writefile then writefile(FILE, HttpService:JSONEncode(opts)) end
    end)
end

local function setProp(name, value)
    pcall(function() Lighting[name] = value end)
end

local function nameHas(name, list)
    name = name:lower()
    for _, w in ipairs(list) do
        if name:find(w, 1, true) then return true end
    end
    return false
end

local function isFoliage(o)
    if not (o:IsA("BasePart") or o:IsA("Model")) then return false end
    if o:IsA("Terrain") then return false end
    if not nameHas(o.Name, CFG.FOLIAGE) then return false end
    if nameHas(o.Name, CFG.PROTECT) then return false end
    if not o:IsDescendantOf(workspace) then return false end
    if o:FindFirstChildOfClass("Humanoid") then return false end
    if o:IsA("BasePart") then
        local s = o.Size
        if math.max(s.X, s.Y, s.Z) > CFG.MAX_PART then return false end
    else
        local ok, size = pcall(function() return o:GetExtentsSize() end)
        if not ok or math.max(size.X, size.Y, size.Z) > CFG.MAX_MODEL then return false end
    end
    if o:FindFirstChildWhichIsA("ProximityPrompt", true) or o:FindFirstChildWhichIsA("Seat", true) then return false end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character and o:IsDescendantOf(p.Character) then return false end
    end
    return true
end

local function processInstance(o)
    local c = o.ClassName
    if opts.light then
        if c == "Sky" then
            if o.Name ~= "FpsSky" then o:Destroy() return end
        elseif EFFECT_CLASSES[c] then
            o:Destroy()
            return
        elseif LIGHT_CLASSES[c] then
            o.Enabled = false
        elseif o:IsA("BasePart") and o.CastShadow then
            o.CastShadow = false
        end
    end
    if opts.tex then
        if c == "Decal" or c == "Texture" or c == "SurfaceAppearance" then
            o:Destroy()
            return
        elseif o:IsA("BasePart") then
            if o.Material ~= Enum.Material.SmoothPlastic then o.Material = Enum.Material.SmoothPlastic end
            if c == "MeshPart" and o.TextureID ~= "" then o.TextureID = "" end
        end
    end
    if opts.fol and isFoliage(o) then
        o:Destroy()
    end
end

local function fullScan()
    scanGen += 1
    local gen = scanGen
    for _, o in ipairs(Lighting:GetChildren()) do
        pcall(processInstance, o)
    end
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        for _, o in ipairs(terrain:GetChildren()) do
            pcall(processInstance, o)
        end
    end
    local n = 0
    for _, o in ipairs(workspace:GetDescendants()) do
        if gen ~= scanGen then return end
        if o.Parent then pcall(processInstance, o) end
        n += 1
        if n % 2000 == 0 then task.wait() end
    end
end

local function buildSky()
    local existing = Lighting:FindFirstChild("FpsSky")
    if existing then return end
    local sky
    local okObj, objs = pcall(function() return game:GetObjects("rbxassetid://" .. CFG.SKY_ID) end)
    if okObj and objs then
        for _, ob in ipairs(objs) do
            if ob:IsA("Sky") then sky = ob break end
            local inner = ob:FindFirstChildWhichIsA("Sky", true)
            if inner then sky = inner break end
        end
    end
    if not sky then
        sky = Instance.new("Sky")
        local id = "rbxassetid://" .. CFG.SKY_ID
        sky.SkyboxBk = id
        sky.SkyboxDn = id
        sky.SkyboxFt = id
        sky.SkyboxLf = id
        sky.SkyboxRt = id
        sky.SkyboxUp = id
        sky.StarCount = 0
    end
    sky.Name = "FpsSky"
    sky.Parent = Lighting
end

local function applyLighting()
    setProp("FogStart", 0)
    setProp("FogEnd", 9e9)
    setProp("GlobalShadows", false)
    setProp("Brightness", 2)
    setProp("ClockTime", 14)
    setProp("Ambient", Color3.fromRGB(170, 170, 170))
    setProp("OutdoorAmbient", Color3.fromRGB(170, 170, 170))
    setProp("EnvironmentDiffuseScale", 0)
    setProp("EnvironmentSpecularScale", 0)
    setProp("ShadowSoftness", 0)
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    task.spawn(function()
        local ok, err = pcall(buildSky)
        if not ok then warn("[FPS] ตั้ง Sky ไม่สำเร็จ: " .. tostring(err)) end
    end)
end

local function ensureConns()
    if #conns > 0 then return end
    conns[#conns + 1] = workspace.DescendantAdded:Connect(function(o)
        pcall(processInstance, o)
    end)
    conns[#conns + 1] = Lighting.ChildAdded:Connect(function(o)
        pcall(processInstance, o)
    end)
    conns[#conns + 1] = Lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
        if opts.light and Lighting.FogEnd < 1e8 then setProp("FogEnd", 9e9) end
    end)
    conns[#conns + 1] = Lighting:GetPropertyChangedSignal("GlobalShadows"):Connect(function()
        if opts.light and Lighting.GlobalShadows then setProp("GlobalShadows", false) end
    end)
end

local function apply(name, fromSaved)
    if opts[name] then return end
    opts[name] = true
    if not fromSaved then save() end
    if name == "light" then applyLighting() end
    ensureConns()
    task.spawn(function()
        local ok, err = pcall(fullScan)
        if not ok then warn("[FPS] error: " .. tostring(err)) end
        notify("ทำเสร็จแล้ว: " .. name)
    end)
end

local Tab = ConfigTab
if ConfigTab then
    ConfigTab:Button({
        Title = "FPS Boost: ลบหมอก/แสง/เงา + ตั้ง Sky (ถาวร)",
        Callback = function()
            pcall(apply, "light")
        end,
    })
    ConfigTab:Button({
        Title = "ลบ Texture ทั้งหมด (ถาวร)",
        Callback = function()
            pcall(apply, "tex")
        end,
    })
    ConfigTab:Button({
        Title = "ลบต้นไม้/พุ่มไม้/กิ่งไม้/ใบไม้ (ถาวร)",
        Callback = function()
            pcall(apply, "fol")
        end,
    })
else
    warn("[FPS] ไม่เจอแท็บ (ต้องวางหลังประกาศ ConfigTab หรือ farmingTab)")
end

task.spawn(function()
    if not game:IsLoaded() then game.Loaded:Wait() end
    local s = loadSaved()
    for name in pairs(opts) do
        if s[name] == true then pcall(apply, name, true) end
    end
end)

_G.FpsBoostApply = function(name)
    pcall(apply, name)
end
end)()

ConfigTab:Divider()
ConfigTab:Space()

ConfigTab:Section({ Title = "Config Manager" })

local ConfigManager = Window.ConfigManager  
local Loaded = false  
local AutoSaveName = "MyAutoConfig"  
_G.LastConfigName = _G.LastConfigName or AutoSaveName  

local function SendNotify(title, content, icon)  
    if WindUI and WindUI.Notify then  
        pcall(function()
            WindUI:Notify({  
                Title = title or "Notification",  
                Content = content or "",  
                Duration = 2,  
                Icon = icon or "zap"  
            })  
        end)
    end  
end  

-- ปุ่มบันทึก Config
ConfigTab:Button({  
    Title = "Save Config",  
    Icon = "save",  
    Callback = function()  
        local oldCfg = ConfigManager:CreateConfig(AutoSaveName)  
        oldCfg:Delete()  -- ลบก่อนบันทึกใหม่  
        local c = ConfigManager:CreateConfig(AutoSaveName)  
        c:Save()  
        _G.LastConfigName = AutoSaveName  
        SendNotify("Config Manager", "Config Successfully Saved", "save")  
    end  
})  

-- ปุ่มโหลด Config
ConfigTab:Button({  
    Title = "Load Config",  
    Icon = "clock",  
    Callback = function()  
        local success, err = pcall(function()  
            local cfg = ConfigManager:CreateConfig(AutoSaveName)  
            cfg:Load()  
        end)  
        if success then  
            _G.LastConfigName = AutoSaveName  
            SendNotify("Config Manager", "Config Successfully Loaded", "check")  
        else  
            SendNotify("Config Manager", "Load Failed: " .. tostring(err), "alert")  
        end  
    end  
})  

-- ปุ่มลบ Config
ConfigTab:Button({  
    Title = "Delete Config",  
    Icon = "trash",  
    Callback = function()  
        local success, err = pcall(function()  
            local cfg = ConfigManager:CreateConfig(AutoSaveName)  
            cfg:Delete()  
        end)  
        if success then  
            SendNotify("Config Manager", "Config Successfully Deleted", "trash")  
        else  
            SendNotify("Config Manager", "Delete Failed: " .. tostring(err), "alert")  
        end  
    end  
})  

-- โหลดอัตโนมัติเมื่อสคริปต์เริ่ม
task.spawn(function()  
    while not ConfigManager or not WindUI or not WindUI.Notify do  
        task.wait(0.5)  
    end  

    if Loaded then return end  
    Loaded = true  

    SendNotify("Config Manager", "Loading Config...", "clock")  
    task.wait(1)  

    local success, err = pcall(function()  
        local cfg = ConfigManager:CreateConfig(AutoSaveName)  
        cfg:Load()  
    end)  

    if success then  
        _G.LastConfigName = AutoSaveName  
        SendNotify("Config Manager", "Config Successfully Loaded", "check")  
    else  
        SendNotify("Config Manager", "Load Failed: " .. tostring(err), "alert")  
    end  
end)
