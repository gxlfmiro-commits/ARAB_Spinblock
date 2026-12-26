-- ESP + Fix Lag | ดึงจาก Script_ALL มาทำเป็นสคริปต์เดี่ยว รันแล้วขึ้นเลย
-- ESP: ชื่อ / ระยะ / เลือด / ของ (การ์ดไอเทม) + ไฮไลท์เหลืองล้วน (ปิดโครงกระดูกกับรูปโปรไฟล์)
-- ปิด ESP: getgenv().EspStop()  |  ปิด Fix Lag และคืนค่า: getgenv().FixLagRestore()
if not game:IsLoaded() then game.Loaded:Wait() end

local EspTab, ConfigTab = nil, nil -- โหมดเดี่ยว: ไม่มี UI ของฮับ

local okES, errES = pcall(function()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local CoreGui = game:GetService("CoreGui")
    local RS = game:GetService("ReplicatedStorage")
    local ContentProvider = game:GetService("ContentProvider")
    local LP = Players.LocalPlayer
    local UITab = EspTab
    local SHRINK = 1.5
    local CFG = {
        On = (UITab == nil), Name = true, Health = true, Distance = true, Skeleton = false, Items = true, Highlight = true,
        MaxDist = 2000,
        NameSize = 7,
        DistSize = 6,
        HpTextSize = 6,
        BarW = 42,
        BarH = 4,
        HpDrain = 4,
        HpRise = 8,
        MaxItems = 3,
        CardW = 14,
        CardH = 14,
        CardGap = 3,
        Profile = false,
        AvatarSize = 22,
        SkelThick = 1.5,
        SkelDist = 800,
    }
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    env.EspGen = (env.EspGen or 0) + 1
    local GEN = env.EspGen
    if env.EspGui then pcall(function() env.EspGui:Destroy() end) end
    if env.EspConn then pcall(function() env.EspConn:Disconnect() end) end
    if env.EspRemoving then pcall(function() env.EspRemoving:Disconnect() end) end
    local okU, ui = pcall(function() return gethui and gethui() end)
    local gui = Instance.new("ScreenGui")
    gui.Name = "EspGui"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 900
    gui.Parent = (okU and ui) or CoreGui
    env.EspGui = gui
    for _, r in ipairs({ (okU and ui) or CoreGui, CoreGui }) do
        local old = r and r:FindFirstChild("EspHighlights")
        if old then pcall(function() old:Destroy() end) end
    end
    local hlFolder = Instance.new("Folder")
    hlFolder.Name = "EspHighlights"
    hlFolder.Parent = gui.Parent
    local YELLOW = Color3.fromRGB(255, 255, 0)
    local hlAllowed, hlTimer, HL_CAP = {}, 0, 31 -- Roblox แสดง Highlight พร้อมกันได้สูงสุด 31 อัน
    local WHITE = Color3.new(1, 1, 1)
    local LOCK_RED = Color3.fromRGB(255, 120, 130)
    local NAME_RED = Color3.fromRGB(255, 45, 45)
    local EXCL_GREEN = Color3.fromRGB(80, 255, 120)
    local SKEL_RED = Color3.fromRGB(255, 50, 50)
    local AVATAR_RED = Color3.fromRGB(255, 50, 50)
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
    local function getItems(char, player)
        local out, seen = {}, {}
        local function add(tool)
            if #out >= CFG.MaxItems then return end
            if tool.Name == "Fists" then return end
            local info = getWeaponInfo(tool)
            if not info or not info.ImageId or info.ImageId == "" then return end
            if ImageOK[info.ImageId] ~= true then return end
            local dk = tostring(info.ImageId) .. "|" .. tostring(info.Name)
            if seen[dk] then return end
            seen[dk] = true
            out[#out + 1] = { img = info.ImageId, color = RARITY_COLORS[info.Rarity] or UNKNOWN_BG, name = tostring(info.Name or "") }
        end
        for _, c in ipairs(char:GetChildren()) do
            if #out >= CFG.MaxItems then break end
            if c:IsA("Tool") then add(c) end
        end
        if #out < CFG.MaxItems then
            local backpack = player:FindFirstChildOfClass("Backpack")
            if backpack then
                for _, c in ipairs(backpack:GetChildren()) do
                    if #out >= CFG.MaxItems then break end
                    if c:IsA("Tool") then add(c) end
                end
            end
        end
        return out
    end
    local objs = {}
    local function label(size)
        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.Code
        t.TextSize = size or 13
        t.TextColor3 = Color3.new(1, 1, 1)
        t.TextStrokeTransparency = 0.3
        t.AnchorPoint = Vector2.new(0.5, 0.5)
        t.Size = UDim2.fromOffset(160, 16)
        t.Visible = false
        t.Parent = gui
        return t
    end
    local function frame(color)
        local f = Instance.new("Frame")
        f.BorderSizePixel = 0
        f.BackgroundColor3 = color or Color3.new(1, 1, 1)
        f.Visible = false
        f.Active = false
        f.Parent = gui
        return f
    end
    local function itemCard()
        local card = Instance.new("Frame")
        card.AnchorPoint = Vector2.new(0.5, 0.5)
        card.Size = UDim2.fromOffset(CFG.CardW, CFG.CardH)
        card.BackgroundColor3 = Color3.new(1, 1, 1)
        card.BackgroundTransparency = 0.05
        card.BorderSizePixel = 0
        card.Visible = false
        card.Active = false
        card.Parent = gui
        Instance.new("UICorner", card).CornerRadius = UDim.new(1, 0)
        local stroke = Instance.new("UIStroke", card)
        stroke.Color = UNKNOWN_BG
        stroke.Thickness = 2
        stroke.Transparency = 0
        local img = Instance.new("ImageLabel")
        img.BackgroundTransparency = 1
        img.AnchorPoint = Vector2.new(0.5, 0.5)
        img.Position = UDim2.fromScale(0.5, 0.5)
        img.Size = UDim2.new(1, -4, 1, -4)
        img.ScaleType = Enum.ScaleType.Fit
        img.Image = ""
        img.Parent = card
        Instance.new("UICorner", img).CornerRadius = UDim.new(1, 0)
        return { card = card, img = img, stroke = stroke, lastImg = nil }
    end
    local function newObj(p)
        local o = {
            name = label(CFG.NameSize), dist = label(CFG.DistSize), hpText = label(CFG.HpTextSize),
            hpBack = frame(Color3.fromRGB(235, 235, 240)),
            hpFill = frame(Color3.fromRGB(190, 255, 205)),
            items = {}, bones = {},
        }
        for i = 1, 18 do
            local f = Instance.new("Frame")
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.BorderSizePixel = 0
            f.BackgroundColor3 = WHITE
            f.BackgroundTransparency = 0
            f.Active = false
            f.Visible = false
            f.ZIndex = 2
            f.Parent = gui
            Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
            local fs = Instance.new("UIStroke", f)
            fs.Color = Color3.new(0, 0, 0)
            fs.Thickness = 1
            fs.Transparency = 0.5
            o.bones[i] = f
        end
        local ring = Instance.new("Frame")
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.BackgroundTransparency = 1
        ring.BorderSizePixel = 0
        ring.Active = false
        ring.Visible = false
        ring.ZIndex = 2
        ring.Parent = gui
        Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
        local ringStroke = Instance.new("UIStroke", ring)
        ringStroke.Color = WHITE
        ringStroke.Thickness = 1.5
        o.ring, o.ringStroke = ring, ringStroke
        local av = Instance.new("ImageLabel")
        av.AnchorPoint = Vector2.new(0.5, 0.5)
        av.Size = UDim2.fromOffset(CFG.AvatarSize, CFG.AvatarSize)
        av.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
        av.BackgroundTransparency = 0.2
        av.BorderSizePixel = 0
        av.ScaleType = Enum.ScaleType.Crop
        av.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(p.UserId)
        av.Visible = false
        av.Active = false
        av.Parent = gui
        Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)
        local avStroke = Instance.new("UIStroke", av)
        avStroke.Color, avStroke.Thickness = WHITE, 2
        o.av, o.avStroke = av, avStroke
        o.hpBack.BackgroundTransparency = 0.5
        o.hpBack.ZIndex = 2
        o.hpFill.ZIndex = 3
        o.name.TextStrokeTransparency = 0
        o.hpText.TextStrokeTransparency = 0
        o.hpText.Size = UDim2.fromOffset(90, 10)
        o.hpText.TextColor3 = Color3.fromRGB(225, 255, 230)
        for i = 1, CFG.MaxItems do o.items[i] = itemCard() end
        local hl = Instance.new("Highlight")
        hl.FillColor, hl.OutlineColor = YELLOW, YELLOW
        hl.FillTransparency, hl.OutlineTransparency = 0, 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled = false
        hl.Parent = hlFolder
        o.hl = hl
        return o
    end
    local function partOf(char, n)
        local x = char:FindFirstChild(n)
        return (x and x:IsA("BasePart")) and x or nil
    end
    local function joint(p, name)
        if not p then return nil end
        local a = p:FindFirstChild(name)
        return (a and a:IsA("Attachment")) and a.WorldPosition or p.Position
    end
    local function boneList(char)
        local B = {}
        local function add(a, b)
            if a and b then B[#B + 1] = a B[#B + 1] = b end
        end
        local head = partOf(char, "Head")
        local headBase = head and (head.Position - head.CFrame.UpVector * (head.Size.Y * 0.5))
        local ut = partOf(char, "UpperTorso")
        if ut then
            local lt = partOf(char, "LowerTorso")
            local neck, waist = joint(ut, "NeckRigAttachment"), joint(ut, "WaistRigAttachment")
            add(headBase, neck)
            add(neck, waist)
            for _, s in ipairs({ "Left", "Right" }) do
                local sh = joint(ut, s .. "ShoulderRigAttachment")
                local el = joint(partOf(char, s .. "UpperArm"), s .. "ElbowRigAttachment")
                local wr = joint(partOf(char, s .. "LowerArm"), s .. "WristRigAttachment")
                local hand = partOf(char, s .. "Hand")
                add(neck, sh) add(sh, el) add(el, wr) add(wr, hand and hand.Position)
                local hip = joint(lt, s .. "HipRigAttachment")
                local kn = joint(partOf(char, s .. "UpperLeg"), s .. "KneeRigAttachment")
                local an = joint(partOf(char, s .. "LowerLeg"), s .. "AnkleRigAttachment")
                local foot = partOf(char, s .. "Foot")
                add(waist, hip) add(hip, kn) add(kn, an) add(an, foot and foot.Position)
            end
        else
            local torso = partOf(char, "Torso")
            if torso then
                local up, h = torso.CFrame.UpVector, torso.Size.Y / 2
                local neck, pelvis = torso.Position + up * h, torso.Position - up * h
                add(headBase, neck)
                add(neck, pelvis)
                for _, s in ipairs({ "Left", "Right" }) do
                    local arm, leg = partOf(char, s .. " Arm"), partOf(char, s .. " Leg")
                    if arm then
                        local u, ah = arm.CFrame.UpVector, arm.Size.Y / 2
                        add(neck, arm.Position + u * ah) add(arm.Position + u * ah, arm.Position - u * ah)
                    end
                    if leg then
                        local u, lh = leg.CFrame.UpVector, leg.Size.Y / 2
                        add(pelvis, leg.Position + u * lh) add(leg.Position + u * lh, leg.Position - u * lh)
                    end
                end
            end
        end
        return B
    end
    local function hideBones(o)
        if o.bonesOn then
            o.bonesOn = false
            for _, f in ipairs(o.bones) do f.Visible = false end
            o.ring.Visible = false
        end
    end
    local function drawSkeleton(o, char, cam, color, dist)
        local pts = boneList(char)
        if o.boneColor ~= color then
            o.boneColor = color
            for _, f in ipairs(o.bones) do f.BackgroundColor3 = color end
            o.ringStroke.Color = color
        end
        o.bonesOn = true
        local thick = CFG.SkelThick * math.clamp(45 / math.max(dist, 1), 1, 2)
        for i = 1, #o.bones do
            local f = o.bones[i]
            local a, b = pts[i * 2 - 1], pts[i * 2]
            local drawn = false
            if a and b then
                local pa, pb = cam:WorldToViewportPoint(a), cam:WorldToViewportPoint(b)
                if pa.Z > 0 and pb.Z > 0 then
                    local dx, dy = pb.X - pa.X, pb.Y - pa.Y
                    f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + thick, thick)
                    f.Position = UDim2.fromOffset((pa.X + pb.X) / 2, (pa.Y + pb.Y) / 2)
                    f.Rotation = math.deg(math.atan2(dy, dx))
                    drawn = true
                end
            end
            f.Visible = drawn
        end
        local head = char:FindFirstChild("Head")
        local ringOn = false
        if head and head:IsA("BasePart") then
            local hc = cam:WorldToViewportPoint(head.Position)
            if hc.Z > 0 then
                local topP = cam:WorldToViewportPoint(head.Position + head.CFrame.UpVector * (head.Size.Y * 0.5))
                local d = math.clamp(math.abs(topP.Y - hc.Y) * 2, 4, 120)
                o.ring.Size = UDim2.fromOffset(d, d)
                o.ring.Position = UDim2.fromOffset(hc.X, hc.Y)
                o.ringStroke.Thickness = math.clamp(thick, 1, 3)
                ringOn = true
            end
        end
        o.ring.Visible = ringOn
    end
    local function hide(o)
        o.name.Visible, o.dist.Visible, o.hpText.Visible = false, false, false
        o.hl.Enabled = false
        o.hpBack.Visible, o.hpFill.Visible = false, false
        hideBones(o)
        o.av.Visible = false
        o.shown = nil
        for _, it in ipairs(o.items) do it.card.Visible = false end
    end
    local function destroyObj(p)
        local o = objs[p]
        if not o then return end
        for _, k in ipairs({ "name", "dist", "hpText", "hpBack", "hpFill", "av", "ring", "hl" }) do pcall(function() o[k]:Destroy() end) end
        for _, f in ipairs(o.bones) do pcall(function() f:Destroy() end) end
        for _, it in ipairs(o.items) do
            pcall(function() it.card:Destroy() end)
        end
        objs[p] = nil
    end

    local function update(dt)
        if GEN ~= env.EspGen then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local lockedChar = env.AimLockedChar
        local excluded = env.AimExcluded
        hlTimer = hlTimer + (dt or 0)
        if hlTimer >= 0.25 then
            hlTimer = 0
            local cand = {}
            for _, q in ipairs(Players:GetPlayers()) do
                local r = q ~= LP and q.Character and q.Character:FindFirstChild("HumanoidRootPart")
                if r then
                    local d = (r.Position - cam.CFrame.Position).Magnitude
                    if d <= CFG.MaxDist then cand[#cand + 1] = { q, d } end
                end
            end
            table.sort(cand, function(a, b) return a[2] < b[2] end)
            table.clear(hlAllowed)
            for i = 1, math.min(#cand, HL_CAP) do hlAllowed[cand[i][1]] = true end
        end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                local o = objs[p]
                if not o then
                    if not CFG.On then continue end
                    o = newObj(p)
                    objs[p] = o
                end
                local char = p.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local head = char and char:FindFirstChild("Head")
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if CFG.On and hum and head and root and hum.Health > 0 then
                    local dist = (root.Position - cam.CFrame.Position).Magnitude
                    local rsp, on = cam:WorldToViewportPoint(root.Position)
                    if on and dist <= CFG.MaxDist then
                        local top = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 1.2, 0))
                        local bot = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
                        local cx = rsp.X
                        local isLocked = (lockedChar == char)
                        local isExcluded = excluded ~= nil and excluded[p.Name] == true
                        if CFG.Highlight and hlAllowed[p] then
                            if o.hl.Adornee ~= char then o.hl.Adornee = char end
                            o.hl.Enabled = true
                        else
                            o.hl.Enabled = false
                        end
                        local y = top.Y - 3
                        o.dist.Visible = CFG.Distance
                        if CFG.Distance then
                            o.dist.Text = math.floor(dist) .. " studs"
                            o.dist.Position = UDim2.fromOffset(cx, y - 3)
                            y = y - 7
                        end
                        local show = CFG.Health
                        o.hpBack.Visible, o.hpFill.Visible, o.hpText.Visible = show, show, show
                        if show then
                            local maxH = hum.MaxHealth
                            local target
                            if maxH ~= maxH or maxH == math.huge or maxH <= 0 then
                                target = o.shown or 1
                            else
                                target = math.clamp(hum.Health / maxH, 0, 1)
                            end
                            if o.shown == nil then o.shown = target end
                            local step = math.min(dt or 0.016, 0.1)
                            local speed = target < o.shown and CFG.HpDrain or CFG.HpRise
                            o.shown = o.shown + (target - o.shown) * (1 - math.exp(-speed * step))
                            if math.abs(target - o.shown) < 0.002 then o.shown = target end
                            local ratio = o.shown
                            local pct = math.floor(ratio * 100 + 0.5)
                            o.hpText.Text = (pct >= 100 and "FULL " or "") .. "(" .. pct .. "/100)"
                            o.hpText.Position = UDim2.fromOffset(cx, y - 3)
                            y = y - 6
                            local x0 = cx - CFG.BarW / 2
                            o.hpBack.Position = UDim2.fromOffset(x0, y - CFG.BarH)
                            o.hpBack.Size = UDim2.fromOffset(CFG.BarW, CFG.BarH)
                            o.hpFill.Position = UDim2.fromOffset(x0, y - CFG.BarH)
                            o.hpFill.Size = UDim2.fromOffset(CFG.BarW * ratio, CFG.BarH)
                            o.hpFill.BackgroundColor3 = Color3.fromHSV(ratio * 0.33, 0.5, 1)
                            y = y - CFG.BarH - 2
                        end
                        o.name.Visible = CFG.Name
                        if CFG.Name then
                            o.name.Text = p.DisplayName
                            o.name.TextColor3 = isLocked and NAME_RED or (isExcluded and EXCL_GREEN or WHITE)
                            o.name.Position = UDim2.fromOffset(cx, y - 4)
                        end
                        if CFG.Profile then
                            local ay = (CFG.Name and (y - 10) or (y - 1)) - CFG.AvatarSize / 2
                            o.av.Position = UDim2.fromOffset(cx, ay)
                            o.avStroke.Color = isLocked and AVATAR_RED or WHITE
                            o.av.Visible = true
                        else
                            o.av.Visible = false
                        end
                        if CFG.Skeleton and dist <= CFG.SkelDist then
                            drawSkeleton(o, char, cam, isLocked and SKEL_RED or (isExcluded and EXCL_GREEN or WHITE), dist)
                        else
                            hideBones(o)
                        end
                        if CFG.Items then
                            local ok, items = pcall(getItems, char, p)
                            if not ok then items = {} end
                            local n = #items
                            local itemsY = bot.Y + CFG.CardH / 2 + 2
                            local totalW = n * CFG.CardW + (n - 1) * CFG.CardGap
                            for i = 1, CFG.MaxItems do
                                local it, data = o.items[i], items[i]
                                if data then
                                    if it.lastImg ~= data.img then
                                        it.img.Image = data.img
                                        it.lastImg = data.img
                                    end
                                    it.stroke.Color = data.color
                                    local x = cx - totalW / 2 + CFG.CardW / 2 + (i - 1) * (CFG.CardW + CFG.CardGap)
                                    it.card.Position = UDim2.fromOffset(x, itemsY)
                                    it.card.Visible = true
                                else
                                    it.card.Visible = false
                                end
                            end
                        else
                            for _, it in ipairs(o.items) do it.card.Visible = false end
                        end
                    else
                        hide(o)
                    end
                else
                    hide(o)
                end
            end
        end
    end
    env.EspConn = RunService.RenderStepped:Connect(function(dt)
        local ok, err = pcall(update, dt)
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
        pcall(function() hlFolder:Destroy() end)
        env.EspStop = nil
    end
    _G.EspConfig = CFG
    print("[ESP] เปิดแล้ว (ปิดด้วย getgenv().EspStop())")
end)
if not okES then warn("[ESP] " .. tostring(errES)) end

local okFL, errFL = pcall(function()
    local Lighting = game:GetService("Lighting")

    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    -- คืนค่าจากบล็อกเก่า/รอบก่อนถ้าโหลดซ้ำ
    for _, k in ipairs({ "FixLagRestore", "RemoveTexRestore" }) do
        if env[k] then pcall(env[k]) end
    end
    for _, k in ipairs({ "FixLagConns", "RemoveTexConns" }) do
        for _, c in ipairs(env[k] or {}) do pcall(function() c:Disconnect() end) end
    end

    local POST_FX = { "BloomEffect", "BlurEffect", "DepthOfFieldEffect", "SunRaysEffect" }
    local EMITTERS = { "ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles" }

    local on, token = false, 0
    local conns = {}
    env.FixLagConns = conns

    -- เก็บเฉพาะชิ้นส่วนที่สคริปต์เป็นคนเปลี่ยน (key อ่อน ไม่ค้างหน่วยความจำ)
    local enOrig = setmetatable({}, { __mode = "k" })    -- Enabled เดิม = true
    local shOrig = setmetatable({}, { __mode = "k" })    -- CastShadow เดิม = true
    local rfOrig = setmetatable({}, { __mode = "k" })    -- Reflectance เดิม
    local fxOrig = setmetatable({}, { __mode = "k" })    -- โพสต์เอฟเฟกต์ที่เดิมเปิดอยู่
    local decalOrig = setmetatable({}, { __mode = "k" }) -- Decal/Texture: Transparency เดิม
    local saOrig = setmetatable({}, { __mode = "k" })    -- SurfaceAppearance: Parent เดิม
    local meshOrig = setmetatable({}, { __mode = "k" })  -- MeshPart: TextureID เดิม
    local specOrig = setmetatable({}, { __mode = "k" })  -- SpecialMesh: TextureId เดิม
    local saved = {}

    local function isEmitter(i)
        for _, n in ipairs(EMITTERS) do
            if i:IsA(n) then return true end
        end
        return false
    end

    -- ตัวละคร = โมเดลที่มี Humanoid (ผู้เล่น + NPC รวมเสื้อผ้า/อุปกรณ์สวมใส่)
    local function isCharacter(i)
        local m = i:FindFirstAncestorOfClass("Model")
        while m do
            if m:FindFirstChildOfClass("Humanoid") then return true end
            local p = m.Parent
            m = p and p:FindFirstAncestorOfClass("Model") or nil
        end
        return false
    end

    local function applyOne(i)
        -- ลดแลค: พาร์ติเคิล/เงา/เงาสะท้อน (ทุกชิ้น)
        if isEmitter(i) then
            if i.Enabled then
                enOrig[i] = true
                i.Enabled = false
            end
            return
        end
        if i:IsA("BasePart") then
            if i.CastShadow then
                shOrig[i] = true
                i.CastShadow = false
            end
            if i.Reflectance > 0 then
                rfOrig[i] = i.Reflectance
                i.Reflectance = 0
            end
        end

        -- ซ่อน Texture: ข้ามตัวละคร
        local isDecal = i:IsA("Decal") or i:IsA("Texture")
        local isSA = i:IsA("SurfaceAppearance")
        local isMesh = i:IsA("MeshPart")
        local isSpec = i:IsA("SpecialMesh")
        if not (isDecal or isSA or isMesh or isSpec) then return end
        if isCharacter(i) then return end

        if isDecal then
            if i.Transparency < 1 then
                decalOrig[i] = i.Transparency
                i.Transparency = 1
            end
        elseif isSA then
            if i.Parent then
                saOrig[i] = i.Parent
                i.Parent = nil
            end
        elseif isMesh then
            if i.TextureID ~= "" then
                meshOrig[i] = i.TextureID
                i.TextureID = ""
            end
        elseif isSpec then
            if i.TextureId ~= "" then
                specOrig[i] = i.TextureId
                i.TextureId = ""
            end
        end
    end

    local function enable()
        token = token + 1
        local tk = token

        -- แสง/กราฟิก
        saved.shadows = Lighting.GlobalShadows
        Lighting.GlobalShadows = false
        for _, e in ipairs(Lighting:GetChildren()) do
            for _, n in ipairs(POST_FX) do
                if e:IsA(n) and e.Enabled then
                    fxOrig[e] = true
                    e.Enabled = false
                end
            end
        end
        pcall(function()
            local r = settings().Rendering
            saved.quality = r.QualityLevel
            r.QualityLevel = Enum.QualityLevel.Level01
        end)
        pcall(function()
            local t = workspace.Terrain
            saved.water = { t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance }
            t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance = 0, 0, 0
        end)

        -- ของที่เกมสร้างเพิ่มทีหลัง
        conns[#conns + 1] = workspace.DescendantAdded:Connect(function(i)
            if on then pcall(applyOne, i) end
        end)

        -- ของที่มีอยู่แล้ว: ทำเป็นก้อน ๆ กันจอค้าง
        task.spawn(function()
            local list = workspace:GetDescendants()
            for n = 1, #list do
                if token ~= tk or not on then return end
                pcall(applyOne, list[n])
                if n % 400 == 0 then task.wait() end
            end
        end)
    end

    local function disable()
        token = token + 1
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        table.clear(conns)

        pcall(function()
            if saved.shadows ~= nil then Lighting.GlobalShadows = saved.shadows end
        end)
        for e in pairs(fxOrig) do
            if e.Parent then pcall(function() e.Enabled = true end) end
        end
        table.clear(fxOrig)
        pcall(function()
            if saved.quality then settings().Rendering.QualityLevel = saved.quality end
        end)
        pcall(function()
            local w = saved.water
            if w then
                local t = workspace.Terrain
                t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance = w[1], w[2], w[3]
            end
        end)

        local pending = {}
        for i in pairs(enOrig) do pending[#pending + 1] = { i, "Enabled", true } end
        for i in pairs(shOrig) do pending[#pending + 1] = { i, "CastShadow", true } end
        for i, v in pairs(rfOrig) do pending[#pending + 1] = { i, "Reflectance", v } end
        for i, v in pairs(decalOrig) do pending[#pending + 1] = { i, "Transparency", v } end
        for i, v in pairs(meshOrig) do pending[#pending + 1] = { i, "TextureID", v } end
        for i, v in pairs(specOrig) do pending[#pending + 1] = { i, "TextureId", v } end
        local saList = {}
        for i, p in pairs(saOrig) do saList[#saList + 1] = { i, p } end
        table.clear(enOrig)
        table.clear(shOrig)
        table.clear(rfOrig)
        table.clear(decalOrig)
        table.clear(meshOrig)
        table.clear(specOrig)
        table.clear(saOrig)
        saved = {}

        task.spawn(function()
            for n = 1, #pending do
                local p = pending[n]
                if p[1].Parent then pcall(function() p[1][p[2]] = p[3] end) end
                if n % 400 == 0 then task.wait() end
            end
            for n = 1, #saList do
                local s, par = saList[n][1], saList[n][2]
                -- คืนเฉพาะที่พาร์ทเดิมยังอยู่ในเกม
                if par and par.Parent then pcall(function() s.Parent = par end) end
                if n % 400 == 0 then task.wait() end
            end
        end)
    end

    local function setFixLag(v)
        v = v and true or false
        if on == v then return end
        on = v
        if on then enable() else disable() end
    end
    env.FixLagRestore = function() setFixLag(false) end
    _G.FixLag = setFixLag
    setFixLag(true) -- รันเดี่ยว: เปิดทันที ปิดด้วย getgenv().FixLagRestore()

    if ConfigTab then
        local okUI, uiErr = pcall(function()
            ConfigTab:Toggle({
                Title = "🧹 Fix Lag + Remove Textures",
                Desc = "ลดกราฟิก ปิดเงา/เอฟเฟกต์/พาร์ติเคิล ทำน้ำนิ่ง และซ่อน Texture ทั้งแมพ (ยกเว้นตัวละคร) | ปิดแล้วคืนค่าเดิมทั้งหมด",
                Flag = "FixLag",
                Value = false,
                Callback = setFixLag,
            })
        end)
        if not okUI then warn("[FixLag] สร้าง UI ไม่ได้: " .. tostring(uiErr)) end
    end
end)
if not okFL then warn("[FixLag] " .. tostring(errFL)) end
