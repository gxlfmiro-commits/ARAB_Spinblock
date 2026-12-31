do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local CoreGui = game:GetService("CoreGui")
    local RS = game:GetService("ReplicatedStorage")
    local SP = game:GetService("StarterPack")
    local ContentProvider = game:GetService("ContentProvider")
    local TextService = game:GetService("TextService")
    local TweenService = game:GetService("TweenService")
    local LP = Players.LocalPlayer
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    if env.EspStop then pcall(env.EspStop) end
    if env.ItemEspStop then pcall(env.ItemEspStop) end
    if env.EspConn then pcall(function() env.EspConn:Disconnect() end) end
    if env.EspRemoving then pcall(function() env.EspRemoving:Disconnect() end) end
    if env.EspGui then pcall(function() env.EspGui:Destroy() end) end
    pcall(function() RunService:UnbindFromRenderStep("EspUpdate") end)
    env.EspGen = (env.EspGen or 0) + 1
    local GEN = env.EspGen
    local function container()
        if typeof(gethui) == "function" then
            local ok, h = pcall(gethui)
            if ok and h then return h end
        end
        local ok = pcall(function() return CoreGui.Name end)
        if ok then return CoreGui end
        return LP:WaitForChild("PlayerGui")
    end
    local host = container()
    for _, r in ipairs({ host, CoreGui }) do
        for _, n in ipairs({ "EspGui", "ItemEsp", "EspHighlights" }) do
            pcall(function()
                local old = r:FindFirstChild(n)
                if old then old:Destroy() end
            end)
        end
    end
    local conns = {}
    local function listen(signal, fn)
        local c = signal:Connect(fn)
        conns[#conns + 1] = c
        return c
    end
    local function new(class, parent, props)
        local inst = Instance.new(class)
        if props then
            for k, v in pairs(props) do inst[k] = v end
        end
        inst.Parent = parent
        return inst
    end
    local function R(x) return math.floor(x + 0.5) end
    local C = Color3.fromRGB
    local GROUPS = {
        { C(255, 70, 70), {
            "AK47", "AUG", "AWP", "Anaconda", "C9", "Crossbow", "Double Barrel", "Draco", "G3", "Glock",
            "Hunting Rifle", "M16", "M24", "M249", "MP5", "Marlin", "P226", "RPG", "Remington", "Sawnoff",
            "Skorpion", "Uzi", "Firework Launcher", "Pumpkin Launcher", "Snowball RPG", "Taser",
        } },
        { C(255, 150, 40), {
            "Grenade", "Molotov", "Fire Cracker", "Pumpkin Bomb", "Snowball", "Jerry Can",
        } },
        { C(180, 110, 255), {
            "AxeForWork", "Barbed Baseball Bat", "Baseball Bat", "baseball_bat", "Metal Baseball Bat", "Bottle",
            "Bowling Pin", "Brick", "Butcher Knife", "Chair Leg", "Cinder Block", "Combat Axe", "Crowbar",
            "Dumbbell Plate", "Frying Pan", "Hammer", "Machette", "Metal Pipe", "Nailed Wooden Board",
            "Pool Cue", "Rock", "Rolling Pin", "Rusty Shovel", "Shank", "Shovel", "Sledge Hammer",
            "Switchblade", "Tactical Axe", "Tactical Knife", "Wooden Board", "Wrench", "Glass",
            "Mop", "Bronze Mop", "Silver Mop", "Gold Mop", "Diamond Mop",
        } },
        { C(80, 230, 120), {
            "Bandage", "Blood Bag", "Emergency Care Kit", "First Aid Kit", "Pain Relief",
        } },
        { C(80, 220, 230), {
            "Bull Energy", "Energy Bar Max", "Energy Shot", "Monster X", "Milkshake", "Pre Workout", "Soda Can",
            "Steak", "BronzeSteak", "SilverSteak", "GoldenSteak", "PlatinumSteak", "DiamondSteak",
        } },
        { C(70, 140, 255), {
            "Anglerfish", "Bass", "Coelacanth", "Dolphinfish", "Northern Pike", "Oarfish", "Perch", "Pufferfish",
            "Sailfish", "Salmon", "Shark", "Tuna",
            "FishingRodRegular", "FishingRodAdvanced", "FishingRodPro", "FishingRodUltimate",
        } },
        { C(150, 220, 60), {
            "CornSeeds", "PumpkinSeeds", "SunflowerSeeds", "TomatoSeeds", "GoldenPumpkinSeeds", "GoldenTomatoSeeds",
            "OrganicFertilizer", "RegularFertilizer", "RegularPot", "GoldenPot", "DiamondPot", "RegularSoil",
            "PremiumSoil", "WateringCan", "corn", "pumpkin", "tomato", "sunflower", "golden_pumpkin", "golden_tomato",
        } },
    }
    local TIERS = {
        { "bronze", C(205, 127, 50) },
        { "silver", C(200, 200, 210) },
        { "gold", C(255, 210, 40) },
        { "platinum", C(160, 225, 235) },
        { "diamond", C(110, 235, 255) },
    }
    local ICONS = {
        AK47 = "rbxassetid://124555430577178",
        AUG = "rbxassetid://83729841153733",
        AWP = "rbxassetid://126356167274927",
        Anaconda = "rbxassetid://132781174839844",
        C9 = "rbxassetid://79659079988022",
        Crossbow = "rbxassetid://89240642376715",
        ["Double Barrel"] = "rbxassetid://83625765638039",
        Draco = "rbxassetid://120937616266903",
        G3 = "rbxassetid://133411291398002",
        Glock = "rbxassetid://97846154366870",
        ["Hunting Rifle"] = "rbxassetid://81547704965153",
        M16 = "rbxassetid://74321352408872",
        M24 = "rbxassetid://73387965982603",
        M249 = "rbxassetid://80044343904275",
        MP5 = "rbxassetid://80501079489777",
        Marlin = "rbxassetid://80584296389897",
        P226 = "rbxassetid://92521100297776",
        RPG = "rbxassetid://138426000142807",
        Remington = "rbxassetid://101271375930409",
        Sawnoff = "rbxassetid://90588305892707",
        Skorpion = "rbxassetid://105318377951686",
        Uzi = "rbxassetid://109290695652338",
        ["Firework Launcher"] = "rbxassetid://88284317820274",
        ["Pumpkin Launcher"] = "rbxassetid://72785597058908",
        ["Snowball RPG"] = "rbxassetid://135566855708059",
        Taser = "rbxassetid://125681892349691",
        Grenade = "rbxassetid://91702588622611",
        Molotov = "rbxassetid://109158861273815",
        ["Fire Cracker"] = "rbxassetid://128001874506461",
        ["Pumpkin Bomb"] = "rbxassetid://114705247671595",
        Snowball = "rbxassetid://79271231731577",
        ["Jerry Can"] = "rbxassetid://99574878039842",
        AxeForWork = "rbxassetid://101111222312507",
        ["Barbed Baseball Bat"] = "rbxassetid://124187547787390",
        ["Baseball Bat"] = "rbxassetid://70390201507839",
        baseball_bat = "rbxassetid://110134574830272",
        ["Metal Baseball Bat"] = "rbxassetid://70685459891353",
        Bottle = "rbxassetid://94246149678829",
        ["Bowling Pin"] = "rbxassetid://113227782711081",
        Brick = "rbxassetid://91356488055288",
        ["Butcher Knife"] = "rbxassetid://85388477314759",
        ["Chair Leg"] = "rbxassetid://114469903068875",
        ["Cinder Block"] = "rbxassetid://78175722250105",
        ["Combat Axe"] = "rbxassetid://88977576372031",
        Crowbar = "rbxassetid://90424115101219",
        ["Dumbbell Plate"] = "rbxassetid://111826224581895",
        ["Frying Pan"] = "rbxassetid://89200286532524",
        Hammer = "rbxassetid://78007467805546",
        Machette = "rbxassetid://137560461839499",
        ["Metal Pipe"] = "rbxassetid://88009218092973",
        ["Nailed Wooden Board"] = "rbxassetid://133582084670866",
        ["Pool Cue"] = "rbxassetid://114421588409525",
        Rock = "rbxassetid://128247515942106",
        ["Rolling Pin"] = "rbxassetid://102775377780090",
        ["Rusty Shovel"] = "rbxassetid://92733711956764",
        Shank = "rbxassetid://73963170829473",
        Shovel = "rbxassetid://73431400264733",
        ["Sledge Hammer"] = "rbxassetid://93546683073527",
        Switchblade = "rbxassetid://93060515735865",
        ["Tactical Axe"] = "rbxassetid://128521472487967",
        ["Tactical Knife"] = "rbxassetid://138188463918911",
        ["Wooden Board"] = "rbxassetid://73302633976873",
        Wrench = "rbxassetid://78671837243529",
        Glass = "rbxassetid://122029753893958",
        Mop = "rbxassetid://71489031926594",
        ["Bronze Mop"] = "rbxassetid://82833205175515",
        ["Silver Mop"] = "rbxassetid://80263199623205",
        ["Gold Mop"] = "rbxassetid://126972994127039",
        ["Diamond Mop"] = "rbxassetid://116898350978149",
        Bandage = "rbxassetid://135140124942347",
        ["Blood Bag"] = "rbxassetid://111611935967999",
        ["Emergency Care Kit"] = "rbxassetid://78849150347629",
        ["First Aid Kit"] = "rbxassetid://128659636079830",
        ["Pain Relief"] = "rbxassetid://107457114125762",
        ["Bull Energy"] = "rbxassetid://92120615566345",
        ["Energy Bar Max"] = "rbxassetid://82121865653957",
        ["Energy Shot"] = "rbxassetid://82182210950828",
        ["Monster X"] = "rbxassetid://129744319386702",
        Milkshake = "rbxassetid://128458184181845",
        ["Pre Workout"] = "rbxassetid://88897865376026",
        ["Soda Can"] = "rbxassetid://117584200477883",
        Steak = "rbxassetid://95786995291233",
        BronzeSteak = "rbxassetid://73134560256016",
        SilverSteak = "rbxassetid://138714572747766",
        GoldenSteak = "rbxassetid://129264619893382",
        PlatinumSteak = "rbxassetid://129264619893382",
        DiamondSteak = "rbxassetid://78287367434025",
        Anglerfish = "rbxassetid://77399331266451",
        Bass = "rbxassetid://114561222896728",
        Coelacanth = "rbxassetid://88729813434410",
        Dolphinfish = "rbxassetid://108908875093688",
        ["Northern Pike"] = "rbxassetid://110648280997512",
        Oarfish = "rbxassetid://92559455671838",
        Perch = "rbxassetid://104338399262764",
        Pufferfish = "rbxassetid://100081831325441",
        Sailfish = "rbxassetid://102394127485648",
        Salmon = "rbxassetid://87917323524226",
        Shark = "rbxassetid://91773842249460",
        Tuna = "rbxassetid://71452026736657",
        FishingRodRegular = "rbxassetid://120270558984957",
        FishingRodAdvanced = "rbxassetid://94427395074184",
        FishingRodPro = "rbxassetid://106570831786716",
        FishingRodUltimate = "rbxassetid://75257833138570",
        CornSeeds = "rbxassetid://99549647180678",
        PumpkinSeeds = "rbxassetid://111362246268932",
        SunflowerSeeds = "rbxassetid://118660731306618",
        TomatoSeeds = "rbxassetid://80442497229024",
        GoldenPumpkinSeeds = "rbxassetid://103117195556423",
        GoldenTomatoSeeds = "rbxassetid://122690846515397",
        OrganicFertilizer = "rbxassetid://95082122023519",
        RegularFertilizer = "rbxassetid://113138762786432",
        RegularPot = "rbxassetid://106359480402687",
        GoldenPot = "rbxassetid://123770892561188",
        DiamondPot = "rbxassetid://122526796647541",
        RegularSoil = "rbxassetid://122514227919196",
        PremiumSoil = "rbxassetid://73811326167326",
        WateringCan = "rbxassetid://77319738963842",
        corn = "rbxassetid://96688476475221",
        pumpkin = "rbxassetid://111362246268932",
        tomato = "rbxassetid://97279929383417",
        sunflower = "rbxassetid://85562122567742",
        golden_pumpkin = "rbxassetid://103117195556423",
        golden_tomato = "rbxassetid://97279929383417",
        Lockpick = "rbxassetid://108640513128521",
        Dice = "rbxassetid://120816794952624",
        Jar = "rbxassetid://72827174779777",
        Mug = "rbxassetid://107172522182735",
        ["Spray Can"] = "rbxassetid://102803848703617",
        Barrel = "rbxassetid://126836346446393",
        Scope = "rbxassetid://106675514581226",
        Grip = "rbxassetid://108418063549509",
        Mag = "rbxassetid://105053488839125",
        Underbarrel = "rbxassetid://101780465653786",
    }
    local colorOf = {}
    for _, g in ipairs(GROUPS) do
        for _, n in ipairs(g[2]) do colorOf[n] = g[1] end
    end
    local function tierColor(name)
        local l = string.lower(name)
        for _, t in ipairs(TIERS) do
            if string.find(l, t[1], 1, true) then return t[2] end
        end
        return nil
    end
    local ITEMS = {}
    local RARITY_COLORS = {
        ["Omega"] = Color3.fromRGB(255, 60, 60),
        ["Legendary"] = Color3.fromRGB(255, 200, 40),
        ["Epic"] = Color3.fromRGB(170, 80, 255),
        ["Rare"] = Color3.fromRGB(70, 150, 255),
        ["Uncommon"] = Color3.fromRGB(90, 220, 110),
        ["Common"] = Color3.fromRGB(225, 225, 225),
        ["Basic"] = Color3.fromRGB(190, 190, 190),
        ["Advanced"] = Color3.fromRGB(90, 210, 120),
        ["Superior"] = Color3.fromRGB(90, 150, 255),
        ["Elite"] = Color3.fromRGB(210, 100, 255),
    }
    local RARITY_LIST = {
        Omega = { "AWP", "Anaconda", "M249", "Snowball RPG"
        },
        Legendary = { "AK47", "AUG", "Crossbow", "M16", "MP5", "RPG", "Remington", "Pumpkin Launcher", "Tactical Axe", "Tactical Knife",
        },
        Epic = { "Double Barrel", "Draco", "Skorpion", "Firework Launcher", "Grenade", "Molotov", "Pumpkin Bomb", "Machette", "Shovel", "First Aid Kit", "Energy Shot",
        },
        Rare = { "Glock", "Hunting Rifle", "M24", "P226", "Sawnoff", "Uzi", "Barbed Baseball Bat", "Metal Baseball Bat", "Butcher Knife", "Cinder Block", "Combat Axe", "Frying Pan", "Switchblade", "Wrench",
        "Switchblade", "Diamond Mop", "Blood Bag", "Emergency Care Kit",
        },
        Uncommon = { "C9", "G3", "Fire Cracker", "Baseball Bat", "Brick", "Crowbar", "Dumbbell Plate", "Hammer", "Metal Pipe", "Nailed Wooden Board", "Rusty Shovel", "Silver Mop", "Gold Mop", "Bull Energy",
        },
        Common = {  "Taser", "Snowball", "Jerry Can", "Bottle", "Bowling Pin", "Chair Leg", "Pool Cue", "Rock", "Rolling Pin", "Shank", "Wooden Board", "Glass", "Mop", "Bronze Mop", "Bandage", "Pain Relief",
        },
        Basic = { "Rifle Ammo" },
        Advanced = { "Pistol Ammo" },
        Superior = { "Shotgun Ammo", "Snowball Rockets" },
        Elite = { "Rocket Ammo" },
    }
    local RARITY = {}
    for rarity, names in pairs(RARITY_LIST) do
        for _, n in ipairs(names) do RARITY[n] = rarity end
    end
    local function rarityColor(name)
        local map = env.ItemRarityMap
        local r = (map and map[name]) or RARITY[name]
        return r and RARITY_COLORS[r] or nil
    end
    local DEFAULT_COLOR = Color3.fromRGB(200, 200, 200)
    local function colorFor(name, attrRarity, altName)
        local conf = ITEMS[name]
        local c = (conf and conf.color) or rarityColor(name)
        if not c and altName and altName ~= name then c = rarityColor(altName) end
        if not c and attrRarity then c = RARITY_COLORS[attrRarity] end
        return c or tierColor(name) or colorOf[name] or DEFAULT_COLOR
    end
    local ITEM = {
        SkipCash = true,
        IconSize = 21,
        RingSize = 27,
        PillH = 33,
        TextSize = 24,
        Range = 670,
        Enabled = true,
    }
    local itemRoot = new("Folder", host, { Name = "ItemEsp" })
    local itemGuis, itemConns, itemInfoCache = {}, {}, {}
    local itemRings = {}
    local seenMap
    local function findTool(name)
        local places = { LP:FindFirstChild("Backpack"), SP, RS }
        for i = 1, 3 do
            local p = places[i]
            if p then
                local t = p:FindFirstChild(name, true)
                if t and t:IsA("Tool") then return t end
            end
        end
        return nil
    end
    local function itemInfo(name)
        if env.ItemRarityMap ~= seenMap then
            seenMap = env.ItemRarityMap
            table.clear(itemInfoCache)
        end
        local c = itemInfoCache[name]
        if c then return c end
        local conf = ITEMS[name]
        c = { color = colorFor(name), icon = (conf and conf.icon) or ICONS[name] }
        if not c.icon then
            local tool = findTool(name)
            if tool and tool.TextureId ~= "" then c.icon = tool.TextureId end
        end
        itemInfoCache[name] = c
        return c
    end
    local function destroyItemGui(item)
        itemRings[item] = nil
        local g = itemGuis[item]
        if g then
            itemGuis[item] = nil
            g:Destroy()
        end
        local c = itemConns[item]
        if c then
            itemConns[item] = nil
            c:Disconnect()
        end
    end
    local function buildItem(item)
        if itemGuis[item] then return true end
        if not item.Parent then return "skip" end
        if ITEM.SkipCash and item:GetAttribute("CashValue") ~= nil then return "skip" end
        local name = item:GetAttribute("ItemName")
        if type(name) ~= "string" or name == "" then return false end
        local adornee = item:FindFirstChild("Handle") or item:FindFirstChildWhichIsA("BasePart", true)
            or (item:IsA("BasePart") and item) or nil
        if not adornee then return false end
        local data = itemInfo(name)
        local okT, ts = pcall(function()
            return TextService:GetTextSize(name, ITEM.TextSize, Enum.Font.GothamBold, Vector2.new(1000, 100))
        end)
        local textW = okT and ts.X or (#name * 9)
        local iconX = 6
        local textX = iconX + ITEM.IconSize + 5
        local pillW = math.clamp(math.floor(textW) + textX + 12, 90, 420)
        local gap = 6
        local gui = new("BillboardGui", nil, {
            Name = "Esp", Adornee = adornee, AlwaysOnTop = true, LightInfluence = 0, ResetOnSpawn = false,
            Enabled = ITEM.Enabled, MaxDistance = ITEM.Range,
            Size = UDim2.fromOffset(pillW + 8, 2 * (ITEM.RingSize / 2 + gap + ITEM.PillH) + 8),
        })
        local ring = new("Frame", gui, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(ITEM.RingSize, ITEM.RingSize),
            BackgroundColor3 = Color3.fromRGB(175, 85, 255), BackgroundTransparency = 0.85, BorderSizePixel = 0,
        })
        new("UICorner", ring, { CornerRadius = UDim.new(1, 0) })
        local ringStroke = new("UIStroke", ring, { Color = Color3.new(1, 1, 1), Thickness = 2 })
        new("UIGradient", ringStroke, {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(175, 85, 255)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(215, 170, 255)),
                ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
            }),
            Rotation = 45,
        })
        itemRings[item] = ring
        local pill = new("Frame", gui, {
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 0.5, -(ITEM.RingSize / 2 + gap)),
            Size = UDim2.fromOffset(pillW, ITEM.PillH),
            BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0, BorderSizePixel = 0,
        })
        new("UICorner", pill, { CornerRadius = UDim.new(1, 0) })
        local ps = new("UIStroke", pill, { Color = Color3.new(1, 1, 1), Thickness = 1 })
        new("UIGradient", ps, { Color = ColorSequence.new(data.color, Color3.new(1, 1, 1)), Rotation = 0 })
        local icon = new("ImageLabel", pill, {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, iconX, 0.5, 0),
            Size = UDim2.fromOffset(ITEM.IconSize, ITEM.IconSize),
            BackgroundColor3 = data.icon and Color3.fromRGB(28, 28, 32) or data.color,
            BackgroundTransparency = data.icon and 0 or 0.25,
            BorderSizePixel = 0, Image = data.icon or "", ScaleType = Enum.ScaleType.Fit,
        })
        new("UICorner", icon, { CornerRadius = UDim.new(1, 0) })
        new("UIStroke", icon, { Color = data.color, Thickness = 1.5 })
        if not data.icon then
            new("TextLabel", icon, {
                BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
                Text = string.upper(string.sub(name, 1, 1)), TextColor3 = Color3.new(1, 1, 1),
                Font = Enum.Font.GothamBold, TextSize = 14,
            })
        end
        new("TextLabel", pill, {
            BackgroundTransparency = 1, Position = UDim2.new(0, textX, 0, 0), Size = UDim2.new(1, -(textX + 9), 1, 0),
            Text = name, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = ITEM.TextSize,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        })
        gui.Parent = itemRoot
        itemGuis[item] = gui
        return true
    end
    local function trackItem(item)
        if itemConns[item] then return end
        itemConns[item] = item.AncestryChanged:Connect(function(_, parent)
            if not parent then destroyItemGui(item) end
        end)
        task.spawn(function()
            for _ = 1, 20 do
                if GEN ~= env.EspGen or not item.Parent then return end
                if buildItem(item) then return end
                task.wait(0.25)
            end
        end)
    end
    local function setItemEnabled(v)
        ITEM.Enabled = v and true or false
        for _, g in pairs(itemGuis) do g.Enabled = ITEM.Enabled end
    end
    task.spawn(function()
        local folder = workspace:WaitForChild("DroppedItems", 30)
        if not folder or GEN ~= env.EspGen then return end
        for _, it in ipairs(folder:GetChildren()) do trackItem(it) end
        listen(folder.ChildAdded, trackItem)
        listen(folder.ChildRemoved, destroyItemGui)
    end)
    local FEAT = true
    local CFG = {
        Name = FEAT, Health = FEAT, Distance = FEAT, Skeleton = FEAT, Profile = FEAT, Items = FEAT,
        NameSize = 11, DistSize = 9, HpTextSize = 9,
        BarW = 90, BarH = 6, HpDrain = 4, HpRise = 8,
        MaxItems = 3, CardW = 28, CardH = 28, CardGap = 8, ItemTextSize = 14,
        AvatarSize = 33, SkelThick = 1.5,
        TopOffset = 2.8,
        BottomOffset = 3.2,
        ItemRefresh = 0.25,
        SkelRefresh = 2,
    }
  local gui = new("ScreenGui", host, {
        Name = "EspGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 900,
    })
    env.EspGui = gui
    local WHITE = Color3.new(1, 1, 1)
    local NAME_RED = Color3.fromRGB(255, 45, 45)
    local EXCL_GREEN = Color3.fromRGB(80, 255, 120)
    local SKEL_RED = Color3.fromRGB(255, 50, 50)
    local AVATAR_RED = Color3.fromRGB(255, 50, 50)
    local TIERS = {
        { 100, "FULL", Color3.fromRGB(0, 220, 70) },
        { 90, "ALMOST FULL", Color3.fromRGB(130, 230, 40) },
        { 70, "HIGH", Color3.fromRGB(220, 225, 40) },
        { 50, "MEDIUM", Color3.fromRGB(255, 185, 30) },
        { 30, "LOW", Color3.fromRGB(255, 120, 30) },
        { 10, "CRITICAL", Color3.fromRGB(235, 50, 40) },
        { 1, "DANGER", Color3.fromRGB(130, 15, 15) },
        { 0, "DEAD", Color3.fromRGB(0, 0, 0) },
    }
    local function tierOf(pct)
        for _, t in ipairs(TIERS) do
            if pct >= t[1] then return t end
        end
        return TIERS[#TIERS]
    end
    local WeaponDB, ImageOK, ImageReq = {}, {}, {}
    local function preload(id)
        if type(id) ~= "string" or id == "" or ImageReq[id] then return end
        ImageReq[id] = true
        task.spawn(function()
            local okP = pcall(function()
                ContentProvider:PreloadAsync({ id }, function(_, status)
                    ImageOK[id] = (status == Enum.AssetFetchStatus.Success)
                end)
            end)
            if not okP and ImageOK[id] == nil then ImageOK[id] = false end
        end)
    end
    local function generateUniqueKey(tool)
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
    local registered = {}
    local function registerItems(folder)
        if not folder or registered[folder] then return end
        registered[folder] = true
        for _, tool in ipairs(folder:GetDescendants()) do
            if tool:IsA("Tool") then
                local key = generateUniqueKey(tool)
                if key then
                    local imageId = tool:GetAttribute("ImageId") or ICONS[tool.Name] or "rbxassetid://7072725737"
                    WeaponDB[key] = {
                        Name = tool:GetAttribute("DisplayName") or tool.Name,
                        Rarity = tool:GetAttribute("RarityName") or tool:GetAttribute("Rarity"),
                        ImageId = imageId,
                        ToolName = tool.Name,
                    }
                    preload(imageId)
                end
            end
        end
    end
    task.spawn(function()
        pcall(function()
            registerItems(RS:WaitForChild("Items", 5))
            registerItems(RS:FindFirstChild("ConsumableItemsInfo"))
            for _, obj in ipairs(RS:GetChildren()) do
                if obj:IsA("Folder") and (obj.Name:find("Weapon") or obj.Name:find("Item") or obj.Name:find("Tool")) then
                    registerItems(obj)
                end
            end
            registerItems(SP)
        end)
    end)
    local function getWeaponInfo(tool)
        local key = cachedKey(tool)
        local info = key and WeaponDB[key]
        if info then return info end
        local ic = ICONS[tool.Name]
        if ic then
            preload(ic)
            return { Name = tool.Name, ImageId = ic, ToolName = tool.Name }
        end
        return nil
    end
    local function collectItems(char, player, out)
        local n, seen = 0, {}
        local function add(tool)
            if n >= CFG.MaxItems or tool.Name == "Fists" then return end
            local info = getWeaponInfo(tool)
            if not info or not info.ImageId or info.ImageId == "" then return end
            if ImageOK[info.ImageId] ~= true then return end
            local dk = tostring(info.ImageId) .. "|" .. tostring(info.Name)
            if seen[dk] then return end
            seen[dk] = true
            n = n + 1
            out[n] = { img = info.ImageId, name = tostring(info.Name), color = colorFor(tool.Name, info.Rarity, info.Name) }
        end
        for _, c in ipairs(char:GetChildren()) do
            if n >= CFG.MaxItems then break end
            if c:IsA("Tool") then add(c) end
        end
        if n < CFG.MaxItems then
            local backpack = player:FindFirstChildOfClass("Backpack")
            if backpack then
                for _, c in ipairs(backpack:GetChildren()) do
                    if n >= CFG.MaxItems then break end
                    if c:IsA("Tool") then add(c) end
                end
            end
        end
        return n
    end
    local function newLabel(size, w, h, stroke)
        return new("TextLabel", gui, {
            BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = size, TextColor3 = WHITE,
            TextStrokeTransparency = stroke, AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(w, h), Visible = false,
        })
    end
    local function newCard()
        local card = new("Frame", gui, {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(CFG.CardW, CFG.CardH),
            BackgroundColor3 = WHITE, BackgroundTransparency = 0.05, BorderSizePixel = 0, Visible = false,
        })
        new("UICorner", card, { CornerRadius = UDim.new(1, 0) })
        local stroke = new("UIStroke", card, { Color = DEFAULT_COLOR, Thickness = 2 })
        local lbl = new("TextLabel", gui, {
            BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = CFG.ItemTextSize, TextColor3 = WHITE,
            TextStrokeTransparency = 0, AnchorPoint = Vector2.new(0.5, 0), Text = "",
            Size = UDim2.fromOffset(140, 16), TextXAlignment = Enum.TextXAlignment.Center, Visible = false,
        })
        local img = new("ImageLabel", card, {
            BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, -4, 1, -4), ScaleType = Enum.ScaleType.Fit, Image = "",
        })
        new("UICorner", img, { CornerRadius = UDim.new(1, 0) })
        return { card = card, img = img, stroke = stroke, label = lbl, lastImg = nil }
    end
    local objs = {}
    local function newTag(text, color, textColor)
        local okT, ts = pcall(function()
            return TextService:GetTextSize(text, 10, Enum.Font.GothamBold, Vector2.new(200, 50))
        end)
        local tw = okT and ts.X or (#text * 6)
        local f = new("Frame", gui, {
            AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(math.ceil(tw) + 21, 15),
            BackgroundColor3 = Color3.fromRGB(4, 10, 8), BackgroundTransparency = 0.1,
            BorderSizePixel = 0, Visible = false,
        })
        new("UICorner", f, { CornerRadius = UDim.new(0, 4) })
        new("UIStroke", f, { Color = color, Thickness = 1 })
        local dot = new("Frame", f, {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 5, 0.5, 0),
            Size = UDim2.fromOffset(6, 6), BackgroundColor3 = color, BorderSizePixel = 0,
        })
        new("UICorner", dot, { CornerRadius = UDim.new(1, 0) })
        new("TextLabel", f, {
            BackgroundTransparency = 1, Position = UDim2.new(0, 15, 0, 0), Size = UDim2.new(1, -20, 1, 0),
            Text = text, TextColor3 = textColor, Font = Enum.Font.GothamBold, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
        return f
    end
    local function newObj(p)
        local o = {
            name = newLabel(CFG.NameSize, 160, 16, 0),
            dist = newLabel(CFG.DistSize, 160, 16, 0.3),
            hpText = newLabel(CFG.HpTextSize, 170, 14, 0),
            hpBack = new("Frame", gui, {
                BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0),
                BackgroundTransparency = 0.1, ZIndex = 2, Visible = false,
            }),
            hpFill = new("Frame", gui, {
                BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(0, 220, 70), ZIndex = 3, Visible = false,
            }),
            safePill = newTag("SAFE ZONE", Color3.fromRGB(70, 230, 120), Color3.fromRGB(120, 255, 160)),
            downPill = newTag("DOWNED", Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 130, 130)),
            items = {}, bones = {}, px = {}, py = {}, pz = {},
            visible = false, itemT = 0, itemSig = "", itemN = 0, scale = 1,
            jitter = math.random() * 0.1,
        }
        o.hpText.TextColor3 = Color3.fromRGB(225, 255, 230)
        for i = 1, 18 do
            local f = new("Frame", gui, {
                AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, BackgroundColor3 = WHITE,
                ZIndex = 2, Visible = false,
            })
            o.bones[i] = f
        end
        o.av = new("ImageLabel", gui, {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(CFG.AvatarSize, CFG.AvatarSize),
            BackgroundColor3 = Color3.fromRGB(30, 30, 34), BackgroundTransparency = 0.2, BorderSizePixel = 0,
            ScaleType = Enum.ScaleType.Crop, Visible = false,
            Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(p.UserId),
        })
        new("UICorner", o.av, { CornerRadius = UDim.new(1, 0) })
        o.avStroke = new("UIStroke", o.av, { Color = WHITE, Thickness = 2 })
        for i = 1, CFG.MaxItems do o.items[i] = newCard() end
        return o
    end
    local function destroyObj(p)
        local o = objs[p]
        if not o then return end
        objs[p] = nil
        for _, k in ipairs({ "name", "dist", "hpText", "hpBack", "hpFill", "av", "safePill", "downPill" }) do
            pcall(function() o[k]:Destroy() end)
        end
        for _, f in ipairs(o.bones) do pcall(function() f:Destroy() end) end
        for _, it in ipairs(o.items) do pcall(function() it.card:Destroy() end) pcall(function() it.label:Destroy() end) end
    end
    local function partOf(char, n)
        local x = char:FindFirstChild(n)
        return (x and x:IsA("BasePart")) and x or nil
    end
    local function attOf(part, name)
        if not part then return nil end
        local a = part:FindFirstChild(name)
        if a and a:IsA("Attachment") then
            return function() return a.WorldPosition end
        end
        return function() return part.Position end
    end
    local function partPos(part)
        if not part then return nil end
        return function() return part.Position end
    end
    local function buildSkeleton(char)
        local pts, segs = {}, {}
        local function P(fn)
            if not fn then return nil end
            pts[#pts + 1] = fn
            return #pts
        end
        local function S(a, b)
            if a and b then
                segs[#segs + 1] = a
                segs[#segs + 1] = b
            end
        end
        local head = partOf(char, "Head")
        local iHead = head and P(function()
            return head.Position
        end) or nil
        local ut = partOf(char, "UpperTorso")
        if ut then
            local lt = partOf(char, "LowerTorso")
            local iNeck = P(attOf(ut, "NeckRigAttachment"))
            local iWaist = P(attOf(ut, "WaistRigAttachment"))
            S(iHead, iNeck)
            S(iNeck, iWaist)
            for _, s in ipairs({ "Left", "Right" }) do
                local iSh = P(attOf(ut, s .. "ShoulderRigAttachment"))
                local iEl = P(attOf(partOf(char, s .. "UpperArm"), s .. "ElbowRigAttachment"))
                local iWr = P(attOf(partOf(char, s .. "LowerArm"), s .. "WristRigAttachment"))
                local iHand = P(partPos(partOf(char, s .. "Hand")))
                S(iNeck, iSh) S(iSh, iEl) S(iEl, iWr) S(iWr, iHand)
                local iHip = P(attOf(lt, s .. "HipRigAttachment"))
                local iKn = P(attOf(partOf(char, s .. "UpperLeg"), s .. "KneeRigAttachment"))
                local iAn = P(attOf(partOf(char, s .. "LowerLeg"), s .. "AnkleRigAttachment"))
                local iFoot = P(partPos(partOf(char, s .. "Foot")))
                S(iWaist, iHip) S(iHip, iKn) S(iKn, iAn) S(iAn, iFoot)
            end
        else
            local torso = partOf(char, "Torso")
            if torso then
                local iNeck = P(function() return torso.Position + torso.CFrame.UpVector * (torso.Size.Y / 2) end)
                local iPelvis = P(function() return torso.Position - torso.CFrame.UpVector * (torso.Size.Y / 2) end)
                S(iHead, iNeck)
                S(iNeck, iPelvis)
                for _, s in ipairs({ "Left", "Right" }) do
                    local arm, leg = partOf(char, s .. " Arm"), partOf(char, s .. " Leg")
                    if arm then
                        local a1 = P(function() return arm.Position + arm.CFrame.UpVector * (arm.Size.Y / 2) end)
                        local a2 = P(function() return arm.Position - arm.CFrame.UpVector * (arm.Size.Y / 2) end)
                        S(iNeck, a1) S(a1, a2)
                    end
                    if leg then
                        local l1 = P(function() return leg.Position + leg.CFrame.UpVector * (leg.Size.Y / 2) end)
                        local l2 = P(function() return leg.Position - leg.CFrame.UpVector * (leg.Size.Y / 2) end)
                        S(iPelvis, l1) S(l1, l2)
                    end
                end
            end
        end
        return { pts = pts, segs = segs, char = char, built = os.clock() }
    end
    local function hideBones(o)
        if o.bonesOn then
            o.bonesOn = false
            for _, f in ipairs(o.bones) do f.Visible = false end
        end
    end
    local function drawSkeleton(o, char, head, cam, color, dist, now)
        local sk = o.skel
        if not sk or sk.char ~= char or now - sk.built > CFG.SkelRefresh then
            sk = buildSkeleton(char)
            o.skel = sk
        end
        if o.boneColor ~= color then
            o.boneColor = color
            for _, f in ipairs(o.bones) do f.BackgroundColor3 = color end
        end
        o.bonesOn = true
        local px, py, pz, pts = o.px, o.py, o.pz, sk.pts
        for i = 1, #pts do
            local v = cam:WorldToViewportPoint(pts[i]())
            px[i], py[i], pz[i] = v.X, v.Y, v.Z
        end
        local thick = CFG.SkelThick
        local segs, bones = sk.segs, o.bones
        for i = 1, #bones do
            local f = bones[i]
            local a, b = segs[i * 2 - 1], segs[i * 2]
            local drawn = false
            if a and b and pz[a] > 0 and pz[b] > 0 then
                local dx, dy = px[b] - px[a], py[b] - py[a]
                f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + thick, thick)
                f.Position = UDim2.fromOffset((px[a] + px[b]) / 2, (py[a] + py[b]) / 2)
                f.Rotation = math.deg(math.atan2(dy, dx))
                drawn = true
            end
            f.Visible = drawn
        end
    end
    local function hide(o)
        if not o.visible then return end
        o.visible = false
        o.name.Visible, o.dist.Visible, o.hpText.Visible = false, false, false
        o.hpBack.Visible, o.hpFill.Visible = false, false
        o.av.Visible = false
        o.safePill.Visible, o.downPill.Visible = false, false
        hideBones(o)
        o.shown = nil
        for _, it in ipairs(o.items) do it.card.Visible = false it.label.Visible = false end
    end
    local function drawPlayer(p, o, cam, dt, now, lockedChar, excluded)
        local char = p.Character
        if o.char ~= char then
            o.char, o.hum, o.root, o.head = char, nil, nil, nil
            o.shown, o.skel, o.itemT, o.lastPct = nil, nil, 0, nil
            local sc = 1
            if char then
                local okS, v = pcall(char.GetScale, char)
                if okS and type(v) == "number" and v > 0 then sc = v end
            end
            o.scale = sc
        end
        if not char then hide(o) return end
        local hum, root, head = o.hum, o.root, o.head
        if not (hum and hum.Parent and root and root.Parent and head and head.Parent) then
            hum = char:FindFirstChildOfClass("Humanoid")
            root = char:FindFirstChild("HumanoidRootPart")
            head = char:FindFirstChild("Head")
            o.hum, o.root, o.head = hum, root, head
        end
        if not (hum and root and head) then hide(o) return end
        local rpos = root.Position
        local rsp, on = cam:WorldToViewportPoint(rpos)
        if not on then hide(o) return end
        local sc = o.scale
        local dist = (rpos - cam.CFrame.Position).Magnitude
        local top = cam:WorldToViewportPoint(rpos + Vector3.new(0, CFG.TopOffset * sc, 0))
        local bot = cam:WorldToViewportPoint(rpos - Vector3.new(0, CFG.BottomOffset * sc, 0))
        local cx = R(rsp.X)
        local isLocked = (lockedChar == char)
        local isExcluded = excluded ~= nil and excluded[p.Name] == true
        o.visible = true
        local y = R(top.Y) - 3
        o.dist.Visible = CFG.Distance
        if CFG.Distance then
            local d = math.floor(dist)
            if o.lastDist ~= d then
                o.lastDist = d
                o.dist.Text = d .. " studs"
            end
            o.dist.Position = UDim2.fromOffset(cx, y - 4)
            y = y - 10
        end
        local showHp = CFG.Health
        o.hpBack.Visible, o.hpFill.Visible = showHp, showHp
        o.hpText.Visible = false
        if showHp then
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
            if pct ~= o.lastPct then
                o.lastPct = pct
                local tier = tierOf(pct)
                o.hpText.Text = tier[2] .. " (" .. pct .. "/100)"
                o.hpText.TextColor3 = tier[3]
                o.hpText.TextStrokeColor3 = pct <= 0 and WHITE or Color3.new(0, 0, 0)
                o.hpFill.BackgroundColor3 = tier[3]
            end
            if pct > 0 then
                o.hpText.Visible = true
                o.hpText.Position = UDim2.fromOffset(cx, y - 4)
                y = y - 9
            end
            local x0 = R(cx - CFG.BarW / 2)
            o.hpBack.Position = UDim2.fromOffset(x0, y - CFG.BarH)
            o.hpBack.Size = UDim2.fromOffset(CFG.BarW, CFG.BarH)
            o.hpFill.Position = UDim2.fromOffset(x0, y - CFG.BarH)
            o.hpFill.Size = UDim2.fromOffset(CFG.BarW * ratio, CFG.BarH)
            y = y - CFG.BarH - 3
        end
        o.name.Visible = CFG.Name
        if CFG.Name then
            if o.lastName ~= p.DisplayName then
                o.lastName = p.DisplayName
                o.name.Text = p.DisplayName
            end
            local nameCol = isLocked and NAME_RED or (isExcluded and EXCL_GREEN or WHITE)
            if o.nameCol ~= nameCol then
                o.nameCol = nameCol
                o.name.TextColor3 = nameCol
            end
            o.name.Position = UDim2.fromOffset(cx, y - 6)
        end
        if CFG.Profile then
            local ay = (CFG.Name and (y - 15) or (y - 2)) - CFG.AvatarSize / 2
            o.av.Position = UDim2.fromOffset(cx, R(ay))
            local avCol = isLocked and AVATAR_RED or WHITE
            if o.avCol ~= avCol then
                o.avCol = avCol
                o.avStroke.Color = avCol
            end
            o.av.Visible = true
        else
            o.av.Visible = false
        end
        local topY = CFG.Profile and (y - 15 - CFG.AvatarSize) or (y - 16)
        local isSafe = (p:GetAttribute("IsSafeZoneProtected") or char:FindFirstChildOfClass("ForceField")) and true or false
        local isDown = (char:GetAttribute("Downed") and hum.Health > 0) and true or false
        o.safePill.Visible = isSafe
        o.downPill.Visible = isDown
        local tx = R(cx + (CFG.Name and o.name.TextBounds.X or 0) / 2 + 6)
        if isSafe then
            o.safePill.Position = UDim2.fromOffset(tx, y - 6)
            tx = tx + o.safePill.Size.X.Offset + 4
        end
        if isDown then
            o.downPill.Position = UDim2.fromOffset(tx, y - 6)
        end
        if CFG.Skeleton then
            drawSkeleton(o, char, head, cam, isLocked and SKEL_RED or (isExcluded and EXCL_GREEN or WHITE), dist, now)
        else
            hideBones(o)
        end
        if CFG.Items then
            if now >= o.itemT then
                o.itemT = now + CFG.ItemRefresh + o.jitter
                local list = {}
                local okI, n = pcall(collectItems, char, p, list)
                if not okI then n = 0 end
                local parts = {}
                for i = 1, n do parts[i] = list[i].img .. tostring(list[i].color) .. list[i].name end
                local sigT = table.concat(parts, ";")
                if sigT ~= o.itemSig then
                    o.itemSig = sigT
                    o.itemN = n
                    for i = 1, CFG.MaxItems do
                        local it, data = o.items[i], list[i]
                        if data then
                            if it.lastImg ~= data.img then
                                it.img.Image = data.img
                                it.lastImg = data.img
                            end
                            it.stroke.Color = data.color
                            it.label.Text = data.name
                        end
                    end
                end
            end
            local n = o.itemN
            local itemsY = R(bot.Y) + CFG.CardH / 2 + 2
            local widths, totalW = {}, 0
            for i = 1, n do
                widths[i] = math.max(CFG.CardW, o.items[i].label.TextBounds.X)
                totalW = totalW + widths[i] + (i > 1 and CFG.CardGap or 0)
            end
            local x = cx - totalW / 2
            for i = 1, CFG.MaxItems do
                local it = o.items[i]
                if i <= n then
                    local mid = R(x + widths[i] / 2)
                    it.card.Position = UDim2.fromOffset(mid, itemsY)
                    it.label.Position = UDim2.fromOffset(mid, itemsY + CFG.CardH / 2 + 1)
                    it.card.Visible = true
                    it.label.Visible = true
                    x = x + widths[i] + CFG.CardGap
                else
                    it.card.Visible = false
                    it.label.Visible = false
                end
            end
        else
            for _, it in ipairs(o.items) do it.card.Visible = false it.label.Visible = false end
        end
    end
    local NEAR = {
        Enabled = true,
        Range = 70,
        Hysteresis = 5,
        Interval = 0.1,
        Side = "bars",
    }
    env.NearConfig = NEAR
    local function nearAccent(n)
        if n >= 4 then return Color3.fromRGB(255, 70, 70) end
        if n >= 2 then return Color3.fromRGB(255, 150, 40) end
        return Color3.fromRGB(255, 205, 60)
    end
    local nearCard = new("CanvasGroup", gui, {
        Name = "NearAlert", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(176, 40),
        BackgroundColor3 = Color3.fromRGB(8, 10, 12), BackgroundTransparency = 0.15,
        BorderSizePixel = 0, GroupTransparency = 1, Visible = false,
    })
    new("UICorner", nearCard, { CornerRadius = UDim.new(0, 10) })
    local nearStroke = new("UIStroke", nearCard, { Color = nearAccent(1), Thickness = 1.5 })
    local nearDot = new("Frame", nearCard, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 14, 0.5, 0),
        Size = UDim2.fromOffset(8, 8), BackgroundColor3 = nearAccent(1), BorderSizePixel = 0,
    })
    new("UICorner", nearDot, { CornerRadius = UDim.new(1, 0) })
    local nearNum = new("TextLabel", nearCard, {
        BackgroundTransparency = 1, Position = UDim2.new(0, 26, 0, 0), Size = UDim2.new(0, 28, 1, 0),
        Font = Enum.Font.GothamBlack, TextSize = 22, Text = "0", TextColor3 = nearAccent(1),
    })
    local nearScale = new("UIScale", nearNum, { Scale = 1 })
    local nearTitle = new("TextLabel", nearCard, {
        BackgroundTransparency = 1, Position = UDim2.new(0, 58, 0, 6), Size = UDim2.new(1, -64, 0, 14),
        Font = Enum.Font.GothamBold, TextSize = 12, Text = "PLAYER NEARBY", TextColor3 = WHITE,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local nearSub = new("TextLabel", nearCard, {
        BackgroundTransparency = 1, Position = UDim2.new(0, 58, 0, 21), Size = UDim2.new(1, -64, 0, 12),
        Font = Enum.Font.Gotham, TextSize = 10, Text = "", TextColor3 = Color3.fromRGB(170, 175, 180),
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local nearSet, nearCount, nearShown, nearTok, nearNext = {}, 0, false, 0, 0
    local TI_IN = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    local TI_OUT = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    local TI_FAST = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local function nearLayout()
        if NEAR.Side == "left" then
            nearCard.AnchorPoint = Vector2.new(0, 0)
            return UDim2.new(0.015, 0, 0.16, 0), -40
        end
        nearCard.AnchorPoint = Vector2.new(1, 0)
        return UDim2.new(0.949, 0, 0.165, 0), 40
    end
    local function nearShow()
        local final, dx = nearLayout()
        nearShown = true
        nearTok = nearTok + 1
        if not nearCard.Visible then
            nearCard.Position = final + UDim2.fromOffset(dx, 0)
            nearCard.GroupTransparency = 1
            nearCard.Visible = true
        end
        TweenService:Create(nearCard, TI_IN, { Position = final, GroupTransparency = 0 }):Play()
    end
    local function nearHide()
        local _, dx = nearLayout()
        nearShown = false
        nearTok = nearTok + 1
        local tok = nearTok
        local tw = TweenService:Create(nearCard, TI_OUT, {
            Position = nearCard.Position + UDim2.fromOffset(dx, 0), GroupTransparency = 1,
        })
        tw.Completed:Connect(function()
            if tok == nearTok then nearCard.Visible = false end
        end)
        tw:Play()
    end
    local function nearUpdate(dt, now, cam)
        if nearShown then
            nearDot.BackgroundTransparency = 0.5 - 0.45 * (math.sin(now * 7) * 0.5 + 0.5)
        end
        if now < nearNext then return end
        nearNext = now + NEAR.Interval
        if not NEAR.Enabled then
            if nearShown then
                nearSet, nearCount = {}, 0
                nearHide()
            end
            return
        end
        local me = LP.Character
        local mroot = me and me:FindFirstChild("HumanoidRootPart")
        local origin = mroot and mroot.Position or cam.CFrame.Position
        local cnt, set = 0, {}
        for p in pairs(objs) do
            local ch = p.Character
            local r = ch and ch:FindFirstChild("HumanoidRootPart")
            local h = ch and ch:FindFirstChildOfClass("Humanoid")
            if r and h and h.Health > 0 then
                local lim = NEAR.Range + (nearSet[p] and NEAR.Hysteresis or 0)
                if (r.Position - origin).Magnitude <= lim then
                    set[p] = true
                    cnt = cnt + 1
                end
            end
        end
        nearSet = set
        if cnt == nearCount then return end
        local prev = nearCount
        nearCount = cnt
        if cnt <= 0 then
            nearHide()
            return
        end
        local col = nearAccent(cnt)
        nearNum.Text = tostring(cnt)
        nearTitle.Text = cnt == 1 and "PLAYER NEARBY" or "PLAYERS NEARBY"
        nearSub.Text = "within " .. NEAR.Range .. " studs"
        TweenService:Create(nearStroke, TI_FAST, { Color = col }):Play()
        TweenService:Create(nearNum, TI_FAST, { TextColor3 = col }):Play()
        TweenService:Create(nearDot, TI_FAST, { BackgroundColor3 = col }):Play()
        if not nearShown then
            nearShow()
        end
        if prev > 0 then
            nearScale.Scale = 1.4
            TweenService:Create(nearScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
        end
    end
    local warned = false
    local function update(dt)
        if GEN ~= env.EspGen then return end
        local ang = (os.clock() * 120) % 360
        for _, r in pairs(itemRings) do r.Rotation = ang end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local now = os.clock()
        pcall(nearUpdate, dt, now, cam)
        local lockedChar, excluded = env.AimLockedChar, env.AimExcluded
        for p, o in pairs(objs) do
            local ok, err = pcall(drawPlayer, p, o, cam, dt, now, lockedChar, excluded)
            if not ok then
                hide(o)
                if not warned then
                    warned = true
                    warn("[ESP] error: " .. tostring(err))
                end
            end
        end
    end
    local function addPlayer(p)
        if p ~= LP and not objs[p] then objs[p] = newObj(p) end
    end
    for _, p in ipairs(Players:GetPlayers()) do addPlayer(p) end
    listen(Players.PlayerAdded, addPlayer)
    listen(Players.PlayerRemoving, destroyObj)
    _G.EspConfig = CFG
    RunService:BindToRenderStep("EspUpdate", Enum.RenderPriority.Camera.Value + 1, update)
    env.EspStop = function()
        env.EspGen = (env.EspGen or 0) + 1
        pcall(function() RunService:UnbindFromRenderStep("EspUpdate") end)
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        table.clear(conns)
        for _, c in pairs(itemConns) do pcall(function() c:Disconnect() end) end
        table.clear(itemConns)
        for p in pairs(objs) do destroyObj(p) end
        pcall(function() gui:Destroy() end)
        pcall(function() itemRoot:Destroy() end)
        env.EspGui = nil
        env.EspStop = nil
    end
    print("[ESP] เปิดแล้ว (หยุดด้วย getgenv().EspStop())")
end
