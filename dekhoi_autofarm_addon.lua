
-- ===== DEKHOI Auto Farm (วางต่อท้ายสคริปต์ hub) =====
do
local Storage = game:GetService("ReplicatedStorage")
local stats = {running = false, earned = 0, cash = nil, bank = nil, capacity = 1, placed = 0, missed = 0, rounds = 0}

-- ฟังยอดเงินตลอด แม้ยังไม่เปิดฟาร์ม
task.spawn(function()
    local data = Storage:WaitForChild("Remotes"):WaitForChild("Data")
    data.OnClientEvent:Connect(function(kind, info)
        if kind ~= "wallet" or type(info) ~= "table" then
            return
        end
        local before = stats.cash and stats.bank and (stats.cash + stats.bank)
        stats.cash = info.cash or stats.cash
        stats.bank = info.bank or stats.bank
        if stats.running and before and stats.cash and stats.bank then
            stats.earned = stats.earned + math.max(stats.cash + stats.bank - before, 0)
        end
    end)
end)

local function startFarm()
    local knownCash = stats.cash
    local Players = game:GetService("Players")
    local RS = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local PathfindingService = game:GetService("PathfindingService")

    local BOX_NAME = "CajaTrabajo_blender"
    local DELIVER_BASE = 15
    local DELIVER_PER_BOX = 4
    local MAX_FAILS = 5
    local AUTO_DEPOSIT = true
    local MIN_DEPOSIT = 200 -- มีเงินส่วนเกินถึงเท่านี้ค่อยไปฝาก
    local KEEP_CASH = 0 -- เงินที่เก็บติดตัว
    local LINE_WIDTH = 0.6 -- ความกว้างเส้นนำทาง
    local LINE_COLOR = Color3.fromRGB(195, 160, 255)
    local FLY_SPEED = 30 -- studs ต่อวินาที ถ้าโดนดึงกลับให้ลดลง

    local env = getgenv()
    if env.jobfarm then
        pcall(env.jobfarm.stop)
    end

    local lp = Players.LocalPlayer
    local remotes = RS:WaitForChild("Remotes")
    local running = true
    local currentJob = nil
    local cash = knownCash
    local bankOpened = false
    local nextDeposit = 0
    local jobState = {instruction = nil, target = nil, boxes = nil, capacity = 1}
    local conns = {}

    local function flat(a, b)
        return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
    end

    local function promptPos(p)
        local par = p.Parent
        if par and par:IsA("Attachment") then
            return par.WorldPosition
        end
        if par and par:IsA("BasePart") then
            return par.Position
        end
        local part = par and par:FindFirstAncestorWhichIsA("BasePart")
        return part and part.Position or nil
    end

    -- ประตู: ไม่นับเป็นสิ่งกีดขวาง
    local doorParts = {} -- [part] = {CanCollide เดิม, modifier}

    local function isDoorPart(part)
        if not part:IsA("BasePart") then
            return false
        end
        local s = part.Size
        if math.max(s.X, s.Y, s.Z) > 14 or s.Y < 2 then
            return false -- กันไปโดนพื้นหรือผนังใหญ่
        end
        local node = part
        while node and node ~= workspace do
            local n = node.Name:lower():gsub("outdoor", ""):gsub("indoor", "")
            if n:find("door", 1, true) or n:find("puerta", 1, true) then
                return true
            end
            node = node.Parent
        end
        return false
    end

    local function registerDoor(part)
        if doorParts[part] or not isDoorPart(part) then
            return
        end
        local mod = Instance.new("PathfindingModifier")
        mod.PassThrough = true
        mod.Parent = part
        doorParts[part] = {part.CanCollide, mod}
        part.CanCollide = false
    end

    local doorCount = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        registerDoor(d)
    end
    for _ in pairs(doorParts) do
        doorCount = doorCount + 1
    end
    print("[jobfarm] door parts " .. doorCount)
    conns[#conns + 1] = workspace.DescendantAdded:Connect(registerDoor)

    conns[#conns + 1] = remotes.Data.OnClientEvent:Connect(function(kind, data)
        if kind == "wallet" and type(data) == "table" and type(data.cash) == "number" then
            cash = data.cash
        end
        if kind == "jobs" and type(data) == "table" then
            currentJob = data.working
        end
    end)

    conns[#conns + 1] = remotes.Event.OnClientEvent:Connect(function(kind, data)
        if kind == "open" and type(data) == "table" and data.screen == "bank" then
            bankOpened = true
        end
        if kind == "job" and type(data) == "table" then
            jobState.instruction = data.instruction
            jobState.target = data.target
            if type(data.boxes) == "number" then
                jobState.boxes = data.boxes
            end
            if type(data.capacity) == "number" and data.capacity ~= jobState.capacity then
                jobState.capacity = data.capacity
                stats.capacity = data.capacity
                print("[jobfarm] capacity " .. data.capacity)
            end
        end
    end)

    local function hasBox()
        local c = lp.Character
        return c ~= nil and c:FindFirstChild(BOX_NAME) ~= nil
    end

    local function boxCount()
        if jobState.boxes ~= nil then
            return jobState.boxes
        end
        return hasBox() and 1 or 0
    end

    local function working()
        if currentJob == "market" then
            return true
        end
        local pg = lp:FindFirstChild("PlayerGui")
        if not pg then
            return false
        end
        for _, d in ipairs(pg:GetDescendants()) do
            if d:IsA("TextButton") and d.Visible and d.Text == "Remove job" then
                return true
            end
        end
        return false
    end

    local function findPrompt(action)
        local root = workspace:FindFirstChild("Town")
        root = root and root:FindFirstChild("Edificios")
        root = root and root:FindFirstChild("Minimercado")
        if not root then
            return nil
        end
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.ActionText:find(action, 1, true) then
                return d
            end
        end
        return nil
    end

    local function targetPos()
        local t = jobState.target
        if typeof(t) ~= "Instance" then
            return nil
        end
        if t:IsA("BasePart") then
            return t.Position
        end
        if t:IsA("Model") then
            local ok, cf = pcall(function()
                return t:GetPivot()
            end)
            if ok then
                return cf.Position
            end
        end
        local prompt = t:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then
            return promptPos(prompt)
        end
        local part = t:FindFirstAncestorWhichIsA("BasePart") or t:FindFirstChildWhichIsA("BasePart", true)
        return part and part.Position or nil
    end

    local function firePrompt(p, keepHold)
        pcall(function()
            p.RequiresLineOfSight = false
            if not keepHold then
                p.HoldDuration = 0
            end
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
        if not hum then
            return
        end
        task.wait(0.1)
        local t = os.clock()
        while os.clock() - t < 1.5 and hum.FloorMaterial == Enum.Material.Air do
            task.wait(0.05)
        end
    end

    local function obstacle(from, to)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.RespectCanCollide = true -- ประตูถูกปิดชนไว้แล้ว จึงไม่นับ
        local ignore = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character then
                ignore[#ignore + 1] = plr.Character
            end
        end
        params.FilterDescendantsInstances = ignore
        local hit = workspace:Spherecast(from, 1.5, to - from, params)
        return hit and hit.Instance
    end

    local function findRoute(from, target)
        local offsets = {Vector3.zero}
        for _, r in ipairs({3, 5}) do
            for i = 0, 7 do
                local a = i * math.pi / 4
                offsets[#offsets + 1] = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
            end
        end
        for _, off in ipairs(offsets) do
            local path = PathfindingService:CreatePath({AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 4})
            local ok = pcall(function()
                path:ComputeAsync(from, target + off)
            end)
            if ok and path.Status == Enum.PathStatus.Success then
                return path:GetWaypoints()
            end
            if not running then
                break
            end
        end
        return nil
    end

    local function glide(root, dest, deadline)
        while running and root.Parent and os.clock() < deadline do
            local dt = RunService.Heartbeat:Wait()
            local delta = dest - root.Position
            if delta.Magnitude <= 1 then
                return true
            end
            root.CFrame = root.CFrame + delta.Unit * math.min(delta.Magnitude, FLY_SPEED * dt)
            root.AssemblyLinearVelocity = Vector3.zero
        end
        return false
    end

    local lineParts = {}

    local function clearLine()
        for _, p in pairs(lineParts) do
            p:Destroy()
        end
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
                part.Color = LINE_COLOR
                part.Size = Vector3.new(LINE_WIDTH, 0.1, length)
                part.CFrame = CFrame.lookAt((prev + nextPos) / 2, nextPos)
                part.Parent = workspace
                lineParts[i] = part
            end
            prev = nextPos
        end
    end

    local function flyTo(target, stop, timeout)
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (hum and root and target) then
            return false
        end
        if flat(root.Position, target) <= stop and math.abs(root.Position.Y - target.Y) < 6 then
            return true
        end

        local start = root.Position
        local height = hum.RigType == Enum.HumanoidRigType.R6 and 3 or hum.HipHeight + root.Size.Y / 2
        local points

        local back = Vector3.new(start.X - target.X, 0, start.Z - target.Z)
        if back.Magnitude > stop then
            back = back.Unit * stop * 0.8
        end
        local direct = Vector3.new(target.X + back.X, start.Y, target.Z + back.Z)
        local blocker = obstacle(start, direct)

        if not blocker and math.abs(target.Y - start.Y) < 6 then
            points = {direct}
        else
            local route = findRoute(start, target)
            if not route then
                print("[jobfarm] no route, blocked by " .. (blocker and blocker:GetFullName() or "height"))
                return false
            end
            points = {}
            for i = 2, #route do
                points[#points + 1] = route[i].Position + Vector3.new(0, height, 0)
            end
            local last = points[#points]
            if last then
                local final = Vector3.new(direct.X, last.Y, direct.Z)
                if not obstacle(last, final) then
                    points[#points + 1] = final
                end
            end
        end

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
        drawLine(start, points, height)
        for i, point in ipairs(points) do
            if not glide(root, point, deadline) then
                break
            end
            if lineParts[i] then -- ลบช่วงที่ผ่านแล้ว
                lineParts[i]:Destroy()
                lineParts[i] = nil
            end
        end
        clearLine()

        noclip:Disconnect()
        for part in pairs(saved) do
            part.CanCollide = true
        end
        if not root.Parent then
            return false
        end
        root.AssemblyLinearVelocity = Vector3.zero
        return flat(root.Position, target) <= stop + 5
    end

    local function takeJob()
        local p = findPrompt("Take the job")
        if not p then
            print("[jobfarm] hire prompt not found")
            return false
        end
        local pos = promptPos(p)
        if pos then
            local arrived = flyTo(pos, 2, 60)
            print("[jobfarm] hire spot arrived=" .. tostring(arrived))
        end
        settleOnGround()
        for _ = 1, 4 do
            if not running then
                return false
            end
            firePrompt(p, true)
            local t = os.clock()
            while os.clock() - t < 1.5 and not working() do
                task.wait(0.1)
            end
            if working() then
                print("[jobfarm] job taken")
                return true
            end
        end
        print("[jobfarm] take job failed")
        return false
    end

    local function grab()
        local p = findPrompt("Grab a box")
        if not p then
            print("[jobfarm] grab prompt not found")
            return false
        end
        flyTo(promptPos(p), 3, 40)
        settleOnGround()
        local misses = 0
        while running and misses < 3 do
            if boxCount() >= (jobState.capacity or 1) then
                break
            end
            local before = boxCount()
            firePrompt(p)
            local t = os.clock()
            while os.clock() - t < 1.2 and boxCount() <= before do
                task.wait(0.1)
            end
            if boxCount() > before then
                misses = 0
            else
                misses = misses + 1
            end
        end
        print("[jobfarm] carrying " .. boxCount() .. "/" .. (jobState.capacity or 1))
        return boxCount() > 0 or hasBox()
    end

    local function deliver()
        local t = os.clock()
        while running and not (jobState.instruction == "job_do_shelf" or jobState.instruction == "job_do_shelf_many") and os.clock() - t < 3 do
            task.wait(0.1)
        end
        local limit = DELIVER_BASE + DELIVER_PER_BOX
        local lastProgress = os.clock()
        local lastCount = boxCount()
        local lastSpot = nil
        while running and (boxCount() > 0 or hasBox()) and os.clock() - lastProgress < limit do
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
                    flyTo(spot, 1.2, 40)
                    settleOnGround()
                end
            end
            if boxCount() < lastCount then
                stats.placed = stats.placed + (lastCount - boxCount())
                lastCount = boxCount()
                lastProgress = os.clock()
                print("[jobfarm] placed, left " .. lastCount)
            end
            task.wait(0.2)
        end
        if not lastSpot then
            print("[jobfarm] no target position, instruction=" .. tostring(jobState.instruction))
        end
        return boxCount() == 0 and not hasBox()
    end

    local function findATMs()
        local node = workspace:FindFirstChild("Town")
        node = node and node:FindFirstChild("Publico")
        node = node and node:FindFirstChild("Cajeros")
        local list = {}
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (node and root) then
            return list
        end
        for _, d in ipairs(node:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.Parent.Name == "ATMSpot" and promptPos(d) then
                list[#list + 1] = d
            end
        end
        local from = root.Position
        table.sort(list, function(a, b)
            return (promptPos(a) - from).Magnitude < (promptPos(b) - from).Magnitude
        end)
        return list
    end

    local function deposit()
        if not AUTO_DEPOSIT or not cash or os.clock() < nextDeposit then
            return
        end
        if math.floor(cash - KEEP_CASH) < math.max(MIN_DEPOSIT, 1) then
            return
        end
        nextDeposit = os.clock() + 60 -- ถ้าพลาด รอก่อนค่อยลองใหม่
        local atms = findATMs()
        for i = 1, math.min(#atms, 3) do
            if not running then
                return
            end
            local p = atms[i]
            if flyTo(promptPos(p), 3, 60) then
                settleOnGround()
                bankOpened = false
                firePrompt(p, true)
                local t = os.clock()
                while not bankOpened and os.clock() - t < 3 do
                    task.wait(0.1)
                end
                if bankOpened then
                    local amount = math.floor(cash - KEEP_CASH)
                    local ok, err = pcall(function()
                        return remotes.Request:InvokeServer("bank.transfer", {amount = amount, op = "deposit"})
                    end)
                    task.wait(0.5)
                    if ok and cash <= KEEP_CASH + 1 then
                        nextDeposit = 0
                        print("[jobfarm] deposited " .. amount)
                    else
                        print("[jobfarm] deposit not confirmed " .. tostring(err))
                    end
                    return
                end
                print("[jobfarm] bank screen did not open")
            end
        end
        print("[jobfarm] deposit failed, ATMs found " .. #atms)
    end

    local function stopAll()
        running = false
        stats.running = false
        for _, c in ipairs(conns) do
            c:Disconnect()
        end
        conns = {}
        for part, info in pairs(doorParts) do
            part.CanCollide = info[1]
            info[2]:Destroy()
        end
        doorParts = {}
        clearLine()
    end
    env.jobfarm = {stop = stopAll}

    task.spawn(function()
        local fails = 0
        local done = 0
        while running do
            if not working() then
                takeJob()
            end
            local carrying = boxCount() > 0 or hasBox()
            if not carrying or boxCount() < (jobState.capacity or 1) then
                grab()
            end
            local ok = boxCount() > 0 or hasBox()
            if ok then
                ok = deliver()
            end
            if ok then
                done = done + 1
                stats.rounds = stats.rounds + 1
                fails = 0
                print("[jobfarm] delivered batch " .. done)
                deposit()
            else
                fails = fails + 1
                if running then
                    stats.missed = stats.missed + boxCount()
                end
                print("[jobfarm] fail " .. fails .. "/" .. MAX_FAILS .. " boxes=" .. boxCount() .. " working=" .. tostring(working()))
                if fails >= MAX_FAILS then
                    stopAll()
                    print("[jobfarm] stopped after repeated failures")
                end
            end
            task.wait(0.3)
        end
    end)

    print("[jobfarm] running, getgenv().jobfarm.stop() to stop")
    stats.running = true
end

local JOBS = {["Minimarket (6-SEVEN)"] = startFarm} -- เพิ่มงานใหม่ตรงนี้
local selected = "Minimarket (6-SEVEN)"

local function stopFarm()
    local farm = getgenv().jobfarm
    if farm then
        farm.stop()
    end
end

local FarmTab = MainSection:Tab({ Title = "Auto Farm :", Icon = "briefcase" })

FarmTab:Dropdown({
    Title = "เลือกงาน",
    Values = {"Minimarket (6-SEVEN)"},
    Value = selected,
    Callback = function(value)
        if value ~= selected then
            stopFarm()
            selected = value
        end
    end,
})

FarmTab:Toggle({
    Title = "เริ่มออโต้ฟาร์ม",
    Value = false,
    Callback = function(on)
        if on then
            task.spawn(JOBS[selected])
        else
            stopFarm()
        end
    end,
})

local function money(v)
    return v and ("$" .. math.floor(v)) or "รอข้อมูลจากเกม"
end

local incomeBtn = FarmTab:Button({Title = "รายได้", Desc = "-", Callback = function() end})
local bankBtn = FarmTab:Button({Title = "ATM Bank", Desc = "-", Callback = function() end})
local boxBtn = FarmTab:Button({Title = "กล่อง", Desc = "-", Callback = function() end})

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            incomeBtn:SetDesc("ได้รอบนี้: " .. money(stats.earned) .. " | เงินสด: " .. money(stats.cash))
            bankBtn:SetDesc("ในธนาคาร: " .. money(stats.bank))
            boxBtn:SetDesc("ถือได้ " .. stats.capacity .. " กล่อง | วางแล้ว " .. stats.placed
                .. " | พลาด " .. stats.missed .. " | สำเร็จ " .. stats.rounds .. " รอบ"
                .. (stats.running and " | กำลังทำงาน" or " | หยุดอยู่"))
        end)
    end
end)
end
