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
        
        SaveKey = true, -- automatically save and load the key.
        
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
    Title = "V. 1.0.11",
    Icon = "wrench",
    Color = Color3.fromHex("#F4320B"),
    Radius = 13,
})

Window:Tag({
    Title = "Beta Test",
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

local FarmTab = MainSection:Tab({ Title = "FARMING :", Icon = "car" })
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

infoTab:Paragraph({
    Title = "About Script",
    Desc = "Welcome, everyone! This is DEKHOI HUB Paid auto-farm script, updated weekly. It only supports the maps we've created. It has many features; check out the updates on Discord!",
    Image = "rbxassetid://97999393514526",
    ImageSize = 70,
})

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
 
-- JOBFARM 1/2 (ระบบหลัก + นับกล่อง + Anti AFK) | วางต่อท้ายฮับก่อน แล้ววาง 2/2 ต่อทันที
do
    local Players = game:GetService("Players")
    local RS = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local VirtualUser = game:GetService("VirtualUser")
    local PathfindingService = game:GetService("PathfindingService")
    local env = getgenv()
    if env.JF and env.JF.unload then pcall(env.JF.unload) end
    if env.jobfarm and env.jobfarm.stop then pcall(env.jobfarm.stop) end

    local CFG = {
        BoxName = "CajaTrabajo_blender",
        DeliverBase = 15,
        DeliverPerBox = 4,
        MaxFails = 5,
        AutoDeposit = true,
        MinDeposit = 200, -- มีเงินส่วนเกินถึงเท่านี้ค่อยไปฝาก
        KeepCash = 0, -- เงินที่เก็บติดตัว
        LineWidth = 0.6, -- ความกว้างเส้นนำทาง
        LineColor = Color3.fromRGB(195, 160, 255),
        FlySpeed = 23, -- studs ต่อวินาที ถ้าโดนดึงกลับให้ลดลง
        MaxCarry = 6, -- เพดานกล่องที่จะลองหยิบ (ใช้ตอนเกมยังไม่บอกความจุ)
        AntiAfk = true, -- กันโดนเตะตอนไม่มี input 20 นาที
    }
    local lp = Players.LocalPlayer
    local S = {
        running = false, currentJob = nil, cash = nil,
        bankOpened = false, depositing = false, nextDeposit = 0, learned = nil, cycles = 0,
        jobState = { instruction = nil, target = nil, boxes = nil, capacity = nil }, -- capacity=nil จนกว่าเกมจะบอก
    }
    local stats = { income = 0, delivered = 0, missed = 0, bank = nil, deposited = 0 }
    local conns = {}
    local JF = { CFG = CFG, S = S, stats = stats, alive = true }
    env.JF = JF
    local jobState = S.jobState

    local function flat(a, b)
        return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
    end
    local function promptPos(p)
        local par = p.Parent
        if par and par:IsA("Attachment") then return par.WorldPosition end
        if par and par:IsA("BasePart") then return par.Position end
        local part = par and par:FindFirstAncestorWhichIsA("BasePart")
        return part and part.Position or nil
    end

    -- ค้นหาตัวเลขยอดธนาคารใน payload (ชื่อฟิลด์มี bank/balance/saldo/saving)
    local function scanBank(t, depth)
        if type(t) ~= "table" or depth > 2 then return nil end
        for k, v in pairs(t) do
            if type(k) == "string" and type(v) == "number" then
                local lk = k:lower()
                if lk:find("bank") or lk:find("balance") or lk:find("saldo") or lk:find("saving") then
                    return v
                end
            end
        end
        for _, v in pairs(t) do
            if type(v) == "table" then
                local r = scanBank(v, depth + 1)
                if r then return r end
            end
        end
        return nil
    end
    local printed = {}
    local function dumpKeys(tag, t) -- พิมพ์ชื่อฟิลด์ครั้งเดียว ไว้ดูว่ายอดธนาคารอยู่ฟิลด์ไหน
        if printed[tag] or type(t) ~= "table" then return end
        printed[tag] = true
        local ks = {}
        for k, v in pairs(t) do ks[#ks + 1] = tostring(k) .. "=" .. typeof(v) end
        print("[jobfarm] " .. tag .. " keys: " .. table.concat(ks, ", "))
    end
    JF.scanBank, JF.dumpKeys = scanBank, dumpKeys

    -- ประตู: ไม่นับเป็นสิ่งกีดขวาง (เปิดเฉพาะตอนฟาร์มทำงาน)
    local doorParts, doorConn = {}, nil
    local function isDoorPart(part)
        if not part:IsA("BasePart") then return false end
        local s = part.Size
        if math.max(s.X, s.Y, s.Z) > 14 or s.Y < 2 then return false end -- กันพื้น/ผนังใหญ่
        local node = part
        while node and node ~= workspace do
            local n = node.Name:lower():gsub("outdoor", ""):gsub("indoor", "")
            if n:find("door", 1, true) or n:find("puerta", 1, true) then return true end
            node = node.Parent
        end
        return false
    end
    local function registerDoor(part)
        if doorParts[part] or not isDoorPart(part) then return end
        local mod = Instance.new("PathfindingModifier")
        mod.PassThrough = true
        mod.Parent = part
        doorParts[part] = { part.CanCollide, mod }
        part.CanCollide = false
    end
    function JF.enableDoors()
        for _, d in ipairs(workspace:GetDescendants()) do registerDoor(d) end
        if not doorConn then doorConn = workspace.DescendantAdded:Connect(registerDoor) end
        local n = 0
        for _ in pairs(doorParts) do n = n + 1 end
        print("[jobfarm] door parts " .. n)
    end
    function JF.disableDoors()
        if doorConn then doorConn:Disconnect() doorConn = nil end
        for part, info in pairs(doorParts) do
            pcall(function()
                part.CanCollide = info[1]
                info[2]:Destroy()
            end)
        end
        doorParts = {}
    end

    -- ฟังข้อมูลเกม (ทำงานตลอด แม้ยังไม่เปิดฟาร์ม เพื่อให้สถานะอัปเดต)
    local remotes = RS:WaitForChild("Remotes", 10)
    JF.remotes = remotes
    if remotes then
        local Data = remotes:WaitForChild("Data", 5)
        local Event = remotes:WaitForChild("Event", 5)
        if Data then
            conns[#conns + 1] = Data.OnClientEvent:Connect(function(kind, data)
                if kind == "wallet" and type(data) == "table" then
                    dumpKeys("wallet", data)
                    if type(data.cash) == "number" then
                        local prev = S.cash
                        S.cash = data.cash
                        -- นับรายได้เฉพาะตอนเงินเพิ่ม (ไม่นับตอนถอน/ฝากธนาคารของสคริปต์)
                        if prev and data.cash > prev and not S.depositing then
                            stats.income = stats.income + (data.cash - prev)
                        end
                    end
                    local b = scanBank(data, 0)
                    if b then stats.bank = b end
                end
                if kind == "jobs" and type(data) == "table" then
                    S.currentJob = data.working
                    if not data.working then jobState.boxes, jobState.instruction = nil, nil end
                end
            end)
        end
        if Event then
            conns[#conns + 1] = Event.OnClientEvent:Connect(function(kind, data)
                if kind == "open" and type(data) == "table" and data.screen == "bank" then
                    S.bankOpened = true
                    dumpKeys("bank-open", data)
                    local b = scanBank(data, 0)
                    if b then stats.bank = b end
                end
                if kind == "job" and type(data) == "table" then
                    do -- พิมพ์ payload ครั้งเดียวต่อคำสั่ง ไว้ตรวจว่าเกมรายงานจำนวนกล่องยังไง
                        local tag = "job:" .. tostring(data.instruction)
                        if not printed[tag] then
                            printed[tag] = true
                            local ks = {}
                            for k, v in pairs(data) do ks[#ks + 1] = tostring(k) .. "=" .. tostring(v) end
                            print("[jobfarm] " .. tag .. " {" .. table.concat(ks, ", ") .. "}")
                        end
                    end
                    jobState.instruction = data.instruction
                    jobState.target = data.target
                    if type(data.boxes) == "number" then jobState.boxes = data.boxes end
                    if type(data.capacity) == "number" and data.capacity ~= jobState.capacity then
                        jobState.capacity = data.capacity
                        print("[jobfarm] capacity " .. data.capacity)
                    end
                end
            end)
        end
    else
        warn("[jobfarm] ไม่เจอ ReplicatedStorage.Remotes (แมพนี้ไม่รองรับ)")
    end

    -- นับกล่อง: เกมบอกตรงๆ > กล่องจริงบนตัวละคร > คำใบ้ "หลายกล่อง" (เดิมนับได้สูงสุด 1 ถ้าเกมไม่ส่งตัวเลข)
    local function physical()
        local c, n = lp.Character, 0
        if not c then return 0 end
        for _, d in ipairs(c:GetDescendants()) do
            if d.Name == CFG.BoxName then n = n + 1 end
        end
        return n
    end
    local function hasBox() return physical() > 0 end
    local function boxCount()
        if type(jobState.boxes) == "number" then return jobState.boxes end
        local n = physical()
        if n == 1 and jobState.instruction == "job_do_shelf_many" then n = 2 end
        return n
    end
    local function capacity() return jobState.capacity or S.learned end
    local function reallyVisible(obj, pg) -- ปุ่มต้องมองเห็นจริงทั้งสายพาเรนต์ (กันเมนูที่ซ่อนอยู่แต่ Visible=true)
        local o = obj
        while o and o ~= pg do
            if o:IsA("GuiObject") and not o.Visible then return false end
            if o:IsA("LayerCollector") and not o.Enabled then return false end
            o = o.Parent
        end
        return true
    end
    local function working()
        if S.currentJob == "market" then return true end
        local pg = lp:FindFirstChild("PlayerGui")
        if not pg then return false end
        for _, d in ipairs(pg:GetDescendants()) do
            if d:IsA("TextButton") then
                local t = (d.Text or ""):lower():match("^%s*(.-)%s*$")
                if (t == "quit job" or t == "remove job") and d.AbsoluteSize.X > 0 and reallyVisible(d, pg) then return true end
            end
        end
        return false
    end
    local function findPrompt(action)
        local root = workspace:FindFirstChild("Town")
        root = root and root:FindFirstChild("Edificios")
        root = root and root:FindFirstChild("Minimercado")
        if not root then return nil end
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.ActionText:find(action, 1, true) then return d end
        end
        return nil
    end
    local function targetPos()
        local t = jobState.target
        if typeof(t) ~= "Instance" then return nil end
        if t:IsA("BasePart") then return t.Position end
        if t:IsA("Model") then
            local ok, cf = pcall(function() return t:GetPivot() end)
            if ok then return cf.Position end
        end
        local prompt = t:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then return promptPos(prompt) end
        local part = t:FindFirstAncestorWhichIsA("BasePart") or t:FindFirstChildWhichIsA("BasePart", true)
        return part and part.Position or nil
    end
    local function firePrompt(p, keepHold)
        pcall(function()
            p.RequiresLineOfSight = false
            if not keepHold then p.HoldDuration = 0 end
        end)
        if keepHold then
            p:InputHoldBegin()
            task.wait(p.HoldDuration + 0.3)
            p:InputHoldEnd()
        else
            fireproximityprompt(p)
        end
    end
    local function settleOnGround()
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        task.wait(0.1)
        local t = os.clock()
        while os.clock() - t < 1.5 and hum.FloorMaterial == Enum.Material.Air do task.wait(0.05) end
    end

    local function castParams()
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.RespectCanCollide = true -- ประตูถูกปิดชนไว้แล้ว จึงไม่นับ
        local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        -- ตรวจตามกลุ่มชนของตัวละคร: รั้ว/กำแพงที่กั้นเฉพาะผู้เล่นจะถูกนับด้วย (เดิมใช้กลุ่ม Default เลยมองไม่เห็นแล้วบินทะลุ)
        if root then pcall(function() params.CollisionGroup = root.CollisionGroup end) end
        local ignore = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character then ignore[#ignore + 1] = plr.Character end
        end
        params.FilterDescendantsInstances = ignore
        return params
    end
    local function firstHit(from, to, radius) -- ผลชนแรกบนเส้นทาง (มีตำแหน่งที่ชน)
        local dir = to - from
        if dir.Magnitude < 0.1 then return nil end
        local back = dir.Unit * 1.6 -- เริ่มถอยหลังนิด กันกรณียืนชิดรั้วจนทรงกลมเริ่มซ้อนทับแล้วตรวจไม่เจอ
        return workspace:Spherecast(from - back, radius or 1.5, dir + back, castParams())
    end
    local function obstacle(from, to, radius)
        local hit = firstHit(from, to, radius)
        return hit and hit.Instance
    end
    local function findRoute(from, target)
        local offsets = { Vector3.zero }
        for _, r in ipairs({ 3, 5 }) do
            for i = 0, 7 do
                local a = i * math.pi / 4
                offsets[#offsets + 1] = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
            end
        end
        for _, off in ipairs(offsets) do
            local path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 4 })
            local ok = pcall(function() path:ComputeAsync(from, target + off) end)
            if ok and path.Status == Enum.PathStatus.Success then return path:GetWaypoints() end
            if not S.running then break end
        end
        return nil
    end
    local function glide(root, dest, deadline)
        while S.running and root.Parent and os.clock() < deadline do
            local dt = RunService.Heartbeat:Wait()
            local delta = dest - root.Position
            if delta.Magnitude <= 1 then return true end
            root.CFrame = root.CFrame + delta.Unit * math.min(delta.Magnitude, CFG.FlySpeed * dt)
            root.AssemblyLinearVelocity = Vector3.zero
        end
        return false
    end

    local lineParts = {}
    local function clearLine()
        for _, p in pairs(lineParts) do p:Destroy() end
        lineParts = {}
    end
    local function drawLine(from, points, height)
        clearLine()
        local drop = Vector3.new(0, height - 0.05, 0)
        local prev = from - drop
        for i, point in ipairs(points) do
            local nextPos = point - drop
            local length = (nextPos - prev).Magnitude
            if length > 0.05 then
                local part = Instance.new("Part")
                part.Name = "JobfarmLine"
                part.Anchored = true
                part.CanCollide = false
                part.CanQuery = false
                part.CanTouch = false
                part.CastShadow = false
                part.Material = Enum.Material.Neon
                part.Color = CFG.LineColor
                part.Size = Vector3.new(CFG.LineWidth, 0.1, length)
                part.CFrame = CFrame.lookAt((prev + nextPos) / 2, nextPos)
                part.Parent = workspace
                lineParts[i] = part
            end
            prev = nextPos
        end
    end

    local function partTop(part) -- ยอดสูงสุดของชิ้นส่วน (รวมกรณีหมุน)
        local c, z = part.CFrame, part.Size
        return part.Position.Y + (math.abs(c.UpVector.Y) * z.Y + math.abs(c.RightVector.Y) * z.X + math.abs(c.LookVector.Y) * z.Z) / 2
    end
    local function freeSpot(root, pos) -- ตำแหน่งนี้ไม่ซ้อนกับสิ่งที่ชนได้
        local op = OverlapParams.new()
        op.FilterType = Enum.RaycastFilterType.Exclude
        op.FilterDescendantsInstances = { lp.Character }
        pcall(function() op.RespectCanCollide = true op.CollisionGroup = root.CollisionGroup end)
        for _, part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(pos), Vector3.new(3, 5, 3), op)) do
            if part.CanCollide then return false end -- นับเฉพาะชิ้นที่ชนได้จริง (ไม่นับโซน/ทริกเกอร์)
        end
        return true
    end
    -- ถ้าลงมาแล้วซ้อนอยู่ในรั้ว/กำแพง ให้ดันขึ้นจนพ้นก่อนคืนการชน (กันติด)
    local function unstick(root)
        for _ = 1, 20 do
            if freeSpot(root, root.Position) then return end
            root.CFrame = root.CFrame + Vector3.new(0, 2, 0)
        end
    end
    -- กระโดดข้ามเฉพาะรั้วที่ขวางตรงหน้า: ขึ้นแค่พอพ้นยอดรั้ว > ข้าม > ลงฝั่งตรงข้ามทันที (ไม่ลอยไปเหนือบ้าน/ตึก)
    local function hopOver(root, height, start, direct, hit)
        local part = hit.Instance
        if not (part and part:IsA("BasePart")) then return nil end
        local hopY = math.max(start.Y, partTop(part) + 2.5)
        if hopY - start.Y > 14 then return nil end -- สูงเกิน ไม่ใช่รั้ว: ใช้เส้นทางเดินแทน
        local flatDir = Vector3.new(direct.X - start.X, 0, direct.Z - start.Z)
        if flatDir.Magnitude < 1 then return nil end
        local dir = flatDir.Unit
        local face = math.max((hit.Position - start):Dot(dir), 0) -- ระยะถึงผิวรั้ว
        for d = face + 1, face + 16, 1.5 do -- หาจุดโล่งจุดแรกหลังรั้ว
            local cand = Vector3.new(start.X + dir.X * d, start.Y, start.Z + dir.Z * d)
            if freeSpot(root, cand) then
                local over = Vector3.new(cand.X, hopY, cand.Z)
                local down = workspace:Raycast(over, Vector3.new(0, -(hopY - start.Y) - 25, 0), castParams())
                local landY = down and (down.Position.Y + height) or start.Y
                return { Vector3.new(start.X, hopY, start.Z), over, Vector3.new(cand.X, landY, cand.Z) }
            end
        end
        return nil
    end

    local function flyTo(target, stop, timeout)
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (hum and root and target) then return false end
        if flat(root.Position, target) <= stop and math.abs(root.Position.Y - target.Y) < 6 then return true end

        local height = hum.RigType == Enum.HumanoidRigType.R6 and 3 or hum.HipHeight + root.Size.Y / 2
        local saved = {}
        local noclip = RunService.Stepped:Connect(function()
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    saved[part] = true
                    part.CanCollide = false
                end
            end
        end)
        local deadline = os.clock() + timeout
        local function run(points) -- วาดเส้น + ลอยไปตามจุด
            drawLine(root.Position, points, height)
            for i, point in ipairs(points) do
                if not glide(root, point, deadline) then return false end
                if lineParts[i] then -- ลบช่วงที่ผ่านแล้ว
                    lineParts[i]:Destroy()
                    lineParts[i] = nil
                end
            end
            return true
        end

        for _ = 1, 6 do -- ข้ามรั้วได้หลายชั้น (สูงสุด 6 ครั้ง)
            if not (S.running and root.Parent and os.clock() < deadline) then break end
            local start = root.Position
            if flat(start, target) <= stop and math.abs(start.Y - target.Y) < 6 then break end
            local back = Vector3.new(start.X - target.X, 0, start.Z - target.Z)
            if back.Magnitude > stop then back = back.Unit * stop * 0.8 end
            local direct = Vector3.new(target.X + back.X, start.Y, target.Z + back.Z)
            local hit = firstHit(start, direct)
            local level = math.abs(target.Y - start.Y) < 6
            if not hit and level then
                run({ direct })
                break
            end
            local points = hit and hopOver(root, height, start, direct, hit)
            if points then
                print("[jobfarm] hop over " .. hit.Instance.Name)
                if not run(points) then break end
            else
                local route = findRoute(start, target) -- กำแพงสูง/ต่างระดับ: ใช้เส้นทางเดิม (ผ่านประตู)
                if not route then
                    print("[jobfarm] no route, blocked by " .. (hit and hit.Instance:GetFullName() or "height"))
                else
                    local pts = {}
                    for i = 2, #route do pts[#pts + 1] = route[i].Position + Vector3.new(0, height, 0) end
                    local last = pts[#pts]
                    if last then
                        local final = Vector3.new(direct.X, last.Y, direct.Z)
                        if not obstacle(last, final) then pts[#pts + 1] = final end
                    end
                    run(pts)
                end
                break
            end
        end
        clearLine()
        pcall(unstick, root) -- ถ้าลงมาทับรั้ว/กำแพง ดันขึ้นจนพ้นก่อนคืนการชน
        noclip:Disconnect()
        for part in pairs(saved) do part.CanCollide = true end
        if not root.Parent then return false end
        root.AssemblyLinearVelocity = Vector3.zero
        return flat(root.Position, target) <= stop + 5
    end

    -- ไปรับงานแบบติดพื้น: ไม่ข้ามรั้ว ไม่ดันตัวขึ้น ไม่ขึ้นหลังคา
    local function groundTo(target, stop, timeout)
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (hum and root and target) then return false end
        local height = hum.RigType == Enum.HumanoidRigType.R6 and 3 or hum.HipHeight + root.Size.Y / 2
        local down = workspace:Raycast(target + Vector3.new(0, 1, 0), Vector3.new(0, -20, 0), castParams())
        local floorY = down and (down.Position.Y + height) or target.Y
        if math.abs(root.Position.Y - floorY) < 5 then floorY = math.min(floorY, root.Position.Y) end -- กันปีนขึ้นชั้นวาง
        if flat(root.Position, target) <= stop and math.abs(root.Position.Y - floorY) < 3 then return true end

        local points = {}
        if root.Position.Y - floorY < 5 then -- ถ้าอยู่บนหลังคาแล้ว ให้ลงตรง ๆ เลย
            local route = findRoute(root.Position, target)
            if route then
                for i = 2, #route do
                    local p = route[i].Position
                    points[#points + 1] = Vector3.new(p.X, math.min(p.Y + height, floorY + 4), p.Z)
                end
            end
        end
        local from = points[#points] or root.Position
        local back = Vector3.new(from.X - target.X, 0, from.Z - target.Z)
        if back.Magnitude > stop then back = back.Unit * stop * 0.8 end
        points[#points + 1] = Vector3.new(target.X + back.X, floorY, target.Z + back.Z)

        local saved = {}
        local noclip = RunService.Stepped:Connect(function()
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    saved[part] = true
                    part.CanCollide = false
                end
            end
        end)
        local deadline = os.clock() + timeout
        drawLine(root.Position, points, height)
        for _, point in ipairs(points) do
            if not glide(root, point, deadline) then break end
        end
        clearLine()
        noclip:Disconnect()
        for part in pairs(saved) do part.CanCollide = true end
        if not root.Parent then return false end
        root.AssemblyLinearVelocity = Vector3.zero
        return flat(root.Position, target) <= stop + 3
    end

    JF.flat, JF.promptPos, JF.hasBox, JF.boxCount, JF.working, JF.capacity = flat, promptPos, hasBox, boxCount, working, capacity
    JF.findPrompt, JF.targetPos, JF.firePrompt = findPrompt, targetPos, firePrompt
    JF.settleOnGround, JF.flyTo, JF.clearLine = settleOnGround, flyTo, clearLine
    JF.groundTo = groundTo

    function JF.unload()
        JF.alive = false
        S.running = false
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        conns = {}
        JF.disableDoors()
        clearLine()
    end
    -- Anti AFK: ปิดตัวฟัง Idled เดิมถ้า executor รองรับ แล้วคลิกจำลองทุกครั้งที่เกมจะเตะ (ทำงานแม้ปิดหน้าต่างฮับ)
    pcall(function() for _, c in ipairs(getconnections(lp.Idled)) do c:Disable() end end)
    conns[#conns + 1] = lp.Idled:Connect(function()
        if not CFG.AntiAfk then return end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end)
    env.jobfarm = { stop = JF.unload }
    print("[jobfarm] engine พร้อม")
end
-- JOBFARM 2/2 (งาน + UI) | วางต่อจาก 1/2 ทันที
do
    local env = getgenv()
    local JF = env.JF
    if not (JF and JF.alive) then warn("[jobfarm] วางส่วน 1/2 ก่อน") return end
    if not (WindUI and MainSection) then warn("[jobfarm] ต้องวางต่อท้ายโค้ด WindUI ของฮับ") return end

    local S, CFG, stats = JF.S, JF.CFG, JF.stats
    local jobState = S.jobState
    local remotes = JF.remotes
    local flat, promptPos, hasBox, boxCount, working, capacity = JF.flat, JF.promptPos, JF.hasBox, JF.boxCount, JF.working, JF.capacity
    local findPrompt, targetPos, firePrompt = JF.findPrompt, JF.targetPos, JF.firePrompt
    local settleOnGround, flyTo, groundTo = JF.settleOnGround, JF.flyTo, JF.groundTo
    local lp = game:GetService("Players").LocalPlayer

    local function notify(msg)
        pcall(function() WindUI:Notify({ Title = "Job Farm", Content = msg, Duration = 3 }) end)
    end

    local function goStore(pos, stop, timeout) -- นอกร้านบินข้ามรั้ว, ในร้านติดพื้น (ทะลุประตู)
        if not pos then return false end
        local town = workspace:FindFirstChild("Town")
        local buildings = town and town:FindFirstChild("Edificios")
        local store = buildings and buildings:FindFirstChild("Minimercado")
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if store and root then
            local cf, size = store:GetBoundingBox()
            local radius = math.max(size.X, size.Z) / 2 + 6
            local out = Vector3.new(root.Position.X - cf.Position.X, 0, root.Position.Z - cf.Position.Z)
            if out.Magnitude > radius + 3 then
                local edge = cf.Position + out.Unit * radius
                flyTo(Vector3.new(edge.X, pos.Y, edge.Z), 3, 60)
                settleOnGround()
            end
        end
        return groundTo(pos, stop, timeout)
    end

    ---------------------------------------------------------------- งาน Market (ยกกล่อง)
    local function findTakePrompt() -- หา prompt รับงาน: ข้อความตรงก่อน ไม่เจอค่อยหาที่มีคำว่า job (ไม่ใช่ quit/remove/grab)
        local p = findPrompt("Take the job")
        if p then return p end
        local root = workspace:FindFirstChild("Town")
        root = root and root:FindFirstChild("Edificios")
        root = root and root:FindFirstChild("Minimercado")
        if not root then return nil end
        local seen, found = {}, nil
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                local a = d.ActionText:lower()
                seen[#seen + 1] = d.ActionText
                if not found and a:find("job", 1, true) and not (a:find("quit", 1, true) or a:find("remove", 1, true) or a:find("grab", 1, true)) then
                    found = d
                end
            end
        end
        if not found then print("[jobfarm] prompts ในร้าน: " .. table.concat(seen, " | ")) end
        return found
    end

    local function takeJob()
        local p = findTakePrompt()
        if not p then print("[jobfarm] hire prompt not found") return false end
        local pos = promptPos(p)
        if pos then print("[jobfarm] hire spot arrived=" .. tostring(goStore(pos, 2, 60))) end
        settleOnGround()
        for _ = 1, 4 do
            if not S.running then return false end
            firePrompt(p, true)
            local t = os.clock()
            while os.clock() - t < 1.5 and not working() do task.wait(0.1) end
            if working() then print("[jobfarm] job taken") return true end
        end
        print("[jobfarm] take job failed")
        return false
    end

    local function grab() -- หยิบจนเต็มความจุ (เกมบอก/เรียนรู้เอง) ไม่หยุดที่กล่องแรกอีกต่อไป
        local p = findPrompt("Grab a box")
        if not p then print("[jobfarm] grab prompt not found") return false end
        goStore(promptPos(p), 3, 40)
        settleOnGround()
        local misses = 0
        while S.running and misses < 2 do
            local cap, before = capacity(), boxCount()
            if (cap and before >= cap) or before >= CFG.MaxCarry then break end
            firePrompt(p)
            local t = os.clock()
            while os.clock() - t < 1.2 and boxCount() <= before do task.wait(0.1) end
            if boxCount() > before then misses = 0 else misses = misses + 1 end
        end
        local n = boxCount()
        if n > 0 and not jobState.capacity then S.learned = math.max(S.learned or 0, n) end -- จำความจุไว้ใช้รอบถัดไป
        print("[jobfarm] carrying " .. n .. "/" .. tostring(capacity() or "?"))
        return n > 0 or hasBox()
    end

    local function deliver()
        local t = os.clock()
        while S.running and not (jobState.instruction == "job_do_shelf" or jobState.instruction == "job_do_shelf_many") and os.clock() - t < 3 do
            task.wait(0.1)
        end
        local lastProgress = os.clock()
        local lastCount = boxCount()
        local limit = CFG.DeliverBase + CFG.DeliverPerBox * math.max(lastCount, 1)
        local lastSpot = nil
        while S.running and (boxCount() > 0 or hasBox()) and os.clock() - lastProgress < limit do
            local spot = targetPos()
            local char = lp.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if spot and root then
                local changed = not lastSpot or (spot - lastSpot).Magnitude > 1
                if changed then
                    lastSpot = spot
                    lastProgress = os.clock()
                    print("[jobfarm] target " .. tostring(jobState.target) .. " at " .. tostring(spot))
                end
                if changed or flat(root.Position, spot) > 2 then
                    goStore(spot, 1.2, 40)
                    settleOnGround()
                end
            end
            local now = boxCount()
            if now < lastCount then
                stats.delivered = stats.delivered + (lastCount - now) -- วางกล่องสำเร็จ
                lastCount = now
                lastProgress = os.clock()
                print("[jobfarm] placed, left " .. lastCount)
            end
            task.wait(0.2)
        end
        if not lastSpot then print("[jobfarm] no target position, instruction=" .. tostring(jobState.instruction)) end
        -- กล่องสุดท้ายหายแล้วลูปจบก่อนนับ: ต้องนับตรงนี้ (เดิมตกหล่น ทำให้ได้รอบละ 1 กล่อง)
        local final = boxCount()
        if final < lastCount then stats.delivered = stats.delivered + (lastCount - final) end
        local left = final
        if left == 0 and hasBox() then left = 1 end
        if S.running and left > 0 then
            stats.missed = stats.missed + left -- ส่งไม่ทัน/วางไม่สำเร็จ
        end
        return boxCount() == 0 and not hasBox()
    end

    local function marketCycle() -- 1 รอบ: รับงาน > หยิบให้เต็ม > ส่งทุกกล่อง
        if not working() then
            local engaged = false
            for _ = 1, 3 do -- ลองรับงานสูงสุด 3 ครั้ง ไม่รับก็ไม่ไปหยิบกล่องลอย ๆ
                if not S.running then return false end
                if takeJob() then engaged = true break end
                -- เกมอาจบอกว่ามีงานอยู่แล้ว (ได้คำสั่ง/ถือกล่องอยู่) แม้ตรวจปุ่มไม่เจอ
                if working() or jobState.instruction ~= nil or hasBox() then engaged = true break end
                task.wait(1)
            end
            if not engaged then
                print("[jobfarm] รับงานไม่สำเร็จ ข้ามรอบนี้ (ไม่ไปหยิบกล่อง)")
                task.wait(2)
                return false
            end
        end
        S.cycles = S.cycles + 1
        if not jobState.capacity and S.cycles % 8 == 0 then S.learned = nil end -- สุ่มลองความจุใหม่เป็นระยะ
        local cap, n = capacity(), boxCount()
        if n == 0 or not cap or n < cap then grab() end
        local ok = boxCount() > 0 or hasBox()
        if ok then ok = deliver() end
        return ok
    end

    -- เพิ่มงานใหม่: ใส่ชื่อ + cycle() ที่คืน true เมื่อทำรอบนั้นสำเร็จ
    local Jobs = {
        ["Market - ยกกล่อง"] = { cycle = marketCycle },
    }
    local jobNames = {}
    for name in pairs(Jobs) do jobNames[#jobNames + 1] = name end
    table.sort(jobNames)
    local selected = jobNames[1]

    ---------------------------------------------------------------- ATM
    local function findATMs()
        local node = workspace:FindFirstChild("Town")
        node = node and node:FindFirstChild("Publico")
        node = node and node:FindFirstChild("Cajeros")
        local list = {}
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (node and root) then return list end
        for _, d in ipairs(node:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.Parent.Name == "ATMSpot" and promptPos(d) then list[#list + 1] = d end
        end
        local from = root.Position
        table.sort(list, function(a, b) return (promptPos(a) - from).Magnitude < (promptPos(b) - from).Magnitude end)
        return list
    end

    local function doDeposit()
        if not CFG.AutoDeposit or not S.cash or os.clock() < S.nextDeposit or not remotes then return end
        if math.floor(S.cash - CFG.KeepCash) < math.max(CFG.MinDeposit, 1) then return end
        S.nextDeposit = os.clock() + 60 -- ถ้าพลาด รอก่อนค่อยลองใหม่
        local atms = findATMs()
        for i = 1, math.min(#atms, 3) do
            if not S.running then return end
            local p = atms[i]
            if flyTo(promptPos(p), 3, 60) then
                settleOnGround()
                S.bankOpened = false
                firePrompt(p, true)
                local t = os.clock()
                while not S.bankOpened and os.clock() - t < 3 do task.wait(0.1) end
                if S.bankOpened then
                    local amount = math.floor(S.cash - CFG.KeepCash)
                    local ok, res = pcall(function()
                        return remotes.Request:InvokeServer("bank.transfer", { amount = amount, op = "deposit" })
                    end)
                    task.wait(0.5)
                    if ok and S.cash <= CFG.KeepCash + 1 then
                        S.nextDeposit = 0
                        stats.deposited = stats.deposited + amount
                        JF.dumpKeys("deposit-result", res)
                        local b = JF.scanBank(res, 0)
                        if b then stats.bank = b elseif stats.bank then stats.bank = stats.bank + amount end
                        print("[jobfarm] deposited " .. amount)
                    else
                        print("[jobfarm] deposit not confirmed " .. tostring(res))
                    end
                    return
                end
                print("[jobfarm] bank screen did not open")
            end
        end
        print("[jobfarm] deposit failed, ATMs found " .. #atms)
    end
    local function deposit()
        S.depositing = true -- กันไม่ให้นับเงินที่ฝาก/ถอนเป็นรายได้
        local ok, err = pcall(doDeposit)
        S.depositing = false
        if not ok then warn("[jobfarm] deposit error: " .. tostring(err)) end
    end

    ---------------------------------------------------------------- เริ่ม/หยุดฟาร์ม
    local autoToggle
    local busy = false
    local function stopFarm()
        S.running = false
        JF.disableDoors()
        JF.clearLine()
    end
    local function startFarm()
        if S.running then return end
        if busy then
            notify("รอรอบก่อนหน้าหยุดก่อนครับ")
            pcall(function() autoToggle:Set(false) end)
            return
        end
        if not (remotes and Jobs[selected]) then
            notify("แมพนี้ไม่รองรับ / ยังไม่ได้เลือกงาน")
            pcall(function() autoToggle:Set(false) end)
            return
        end
        S.running = true
        JF.enableDoors()
        busy = true
        task.spawn(function()
            local fails = 0
            while S.running and JF.alive do
                local job = Jobs[selected]
                local ok = job and job.cycle()
                if ok then
                    fails = 0
                    print("[jobfarm] cycle ok, boxes " .. stats.delivered .. " / missed " .. stats.missed)
                    deposit()
                elseif S.running then
                    fails = fails + 1
                    print("[jobfarm] fail " .. fails .. "/" .. CFG.MaxFails .. " boxes=" .. boxCount() .. " working=" .. tostring(working()))
                    if fails >= CFG.MaxFails then
                        stopFarm()
                        notify("หยุดอัตโนมัติ: พลาดติดกัน " .. CFG.MaxFails .. " รอบ")
                        pcall(function() autoToggle:Set(false) end)
                    end
                end
                task.wait(0.3)
            end
            busy = false
        end)
    end

FarmTab:Section({ Title = "Auto Farm :" })

    FarmTab:Dropdown({
        Title = "Job :",
        Flag = "JobFarmJob",
        Values = jobNames,
        Value = selected,
        Callback = function(v)
            if type(v) == "table" then v = v[1] end
            if Jobs[v] then selected = v end
        end,
    })
    autoToggle = FarmTab:Toggle({
        Title = "Auto Farm",
        Flag = "JobFarmOn",
        Value = false,
        Callback = function(v)
            if v then startFarm() else stopFarm() end
        end,
    })
    ;(ConfigTab or FarmTab):Toggle({
        Title = "Anti AFK (กันโดนเตะ 20 นาที)",
        Flag = "JobFarmAntiAfk",
        Value = true,
        Callback = function(v) CFG.AntiAfk = v and true or false end,
    })
    FarmTab:Divider()
    FarmTab:Section({ Title = "Status :" })

    local function fmt(n)
        local s = tostring(math.floor(n or 0))
        local neg = s:sub(1, 1) == "-"
        if neg then s = s:sub(2) end
        s = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
        s = s:gsub("^,", "")
        return (neg and "-" or "") .. s
    end
    local cache = {}
    local function setBtn(key, btn, title, desc)
        if cache[key] == title .. "\n" .. desc then return end
        cache[key] = title .. "\n" .. desc
        pcall(function() btn:SetTitle(title) end)
        pcall(function() btn:SetDesc(desc) end)
    end
    local btnIncome, btnBank, btnBoxes
    local function refresh()
        setBtn("income", btnIncome,
            "รายได้: $" .. fmt(stats.income),
            "เงินที่ได้จากงาน/ยกกล่อง (ไม่นับเงินที่ฝาก) | เงินติดตัว: " .. (S.cash and ("$" .. fmt(S.cash)) or "ยังไม่ทราบ"))
        setBtn("bank", btnBank,
            "ATM : " .. (stats.bank and ("$" .. fmt(stats.bank)) or "ยังไม่ทราบ"),
            "ฝากเข้า ATM รอบนี้: $" .. fmt(stats.deposited) .. (stats.bank and "" or " | ยอดจริงจะขึ้นหลังฝากครั้งแรก/เปิดหน้า ATM"))
        setBtn("boxes", btnBoxes,
            "ยกกล่องสำเร็จ: " .. fmt(stats.delivered) .. " กล่อง",
            "ถืออยู่: " .. boxCount() .. "/" .. tostring(capacity() or "?") .. " | พลาด: " .. fmt(stats.missed) .. " กล่อง")
    end
    btnIncome = FarmTab:Button({ Title = "รายได้: ", Desc = "...", Icon = "banknote", Callback = refresh })
    btnBank = FarmTab:Button({ Title = "ATM :", Desc = "...", Icon = "landmark", Callback = refresh })
    btnBoxes = FarmTab:Button({ Title = "ยกกล่องสำเร็จ :", Desc = "...", Icon = "package", Callback = refresh })
    task.spawn(function()
        while JF.alive do
            pcall(refresh)
            task.wait(0.5)
        end
    end)
end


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
        Value = { Min = 1, Max = 24, Default = TargetPlayers },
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
