-- ╔══════════════════════════════════════════════════════╗
-- ║        Adopt Me — Visual Pet Spawner v2.0           ║
-- ║        Works via pet model cloning + nametag        ║
-- ╚══════════════════════════════════════════════════════╝

local Players           = game:GetService("Players")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local Workspace         = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

-- ══════════════════════════════════════
--  PET DATABASE
-- ══════════════════════════════════════
local PETS = {
    -- COMMON
    { name="Dog",           rarity="Common",     emoji="🐶", color=Color3.fromRGB(180,140,100) },
    { name="Cat",           rarity="Common",     emoji="🐱", color=Color3.fromRGB(200,160,120) },
    { name="Chicken",       rarity="Common",     emoji="🐔", color=Color3.fromRGB(220,200,80)  },
    { name="Otter",         rarity="Common",     emoji="🦦", color=Color3.fromRGB(130,100,70)  },
    { name="Robin",         rarity="Common",     emoji="🐦", color=Color3.fromRGB(200,80,60)   },
    -- UNCOMMON
    { name="Elephant",      rarity="Uncommon",   emoji="🐘", color=Color3.fromRGB(160,160,180) },
    { name="Bunny",         rarity="Uncommon",   emoji="🐰", color=Color3.fromRGB(230,210,200) },
    { name="Panda",         rarity="Uncommon",   emoji="🐼", color=Color3.fromRGB(60,60,60)    },
    { name="Pig",           rarity="Uncommon",   emoji="🐷", color=Color3.fromRGB(255,180,180) },
    -- RARE
    { name="Unicorn",       rarity="Rare",       emoji="🦄", color=Color3.fromRGB(200,130,255) },
    { name="Dragon",        rarity="Rare",       emoji="🐉", color=Color3.fromRGB(80,180,80)   },
    { name="Dodo",          rarity="Rare",       emoji="🦕", color=Color3.fromRGB(100,180,220) },
    { name="Flamingo",      rarity="Rare",       emoji="🦩", color=Color3.fromRGB(255,150,180) },
    -- ULTRA-RARE
    { name="Frost Dragon",  rarity="Ultra-Rare", emoji="❄️", color=Color3.fromRGB(140,220,255) },
    { name="Shadow Dragon", rarity="Ultra-Rare", emoji="🖤", color=Color3.fromRGB(40,0,60)     },
    { name="Bat Dragon",    rarity="Ultra-Rare", emoji="🦇", color=Color3.fromRGB(80,40,100)   },
    { name="Neon Dragon",   rarity="Ultra-Rare", emoji="🌈", color=Color3.fromRGB(255,100,200) },
    -- LEGENDARY
    { name="Golden Dragon", rarity="Legendary",  emoji="👑", color=Color3.fromRGB(255,200,0)   },
    { name="Diamond Dragon",rarity="Legendary",  emoji="💎", color=Color3.fromRGB(180,240,255) },
    { name="Evil Unicorn",  rarity="Legendary",  emoji="🌙", color=Color3.fromRGB(100,0,150)   },
    { name="Giraffe",       rarity="Legendary",  emoji="🦒", color=Color3.fromRGB(220,180,80)  },
    { name="Parrot",        rarity="Legendary",  emoji="🦜", color=Color3.fromRGB(80,200,80)   },
    { name="Owl",           rarity="Legendary",  emoji="🦉", color=Color3.fromRGB(140,110,60)  },
}

local RARITY_COLORS = {
    ["Common"]     = Color3.fromRGB(160,160,160),
    ["Uncommon"]   = Color3.fromRGB(80,200,80),
    ["Rare"]       = Color3.fromRGB(80,130,255),
    ["Ultra-Rare"] = Color3.fromRGB(200,60,255),
    ["Legendary"]  = Color3.fromRGB(255,200,0),
}

-- ══════════════════════════════════════
--  SPAWNED PET TRACKER
-- ══════════════════════════════════════
local spawnedPets = {}

-- ══════════════════════════════════════
--  HELPERS
-- ══════════════════════════════════════
local function Tween(obj, props, t, style, dir)
    TweenService:Create(obj,
        TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props):Play()
end
local function Corner(r, p)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = p
end
local function Stroke(col, th, p)
    local s = Instance.new("UIStroke"); s.Color = col; s.Thickness = th; s.Parent = p
end
local function Pad(t, b, l, r, p)
    local v = Instance.new("UIPadding")
    v.PaddingTop=UDim.new(0,t); v.PaddingBottom=UDim.new(0,b)
    v.PaddingLeft=UDim.new(0,l); v.PaddingRight=UDim.new(0,r)
    v.Parent = p
end
local function VList(gap, p)
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, gap); l.SortOrder = Enum.SortOrder.LayoutOrder
    l.FillDirection = Enum.FillDirection.Vertical; l.Parent = p
end
local function HList(gap, p)
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, gap); l.SortOrder = Enum.SortOrder.LayoutOrder
    l.FillDirection = Enum.FillDirection.Horizontal; l.Parent = p
end

-- ══════════════════════════════════════
--  PET SPAWNER CORE
-- ══════════════════════════════════════
local function SpawnVisualPet(petData, neonMode, flyMode)
    local char = LocalPlayer.Character
    if not char then return nil, "No character found" end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, "No HumanoidRootPart" end

    -- ── Model ──
    local petModel = Instance.new("Model")
    petModel.Name = "VisualPet_" .. petData.name

    -- Body sphere
    local body = Instance.new("Part")
    body.Name = "PetBody"
    body.Size = Vector3.new(2.8, 2.8, 2.8)
    body.Shape = Enum.PartType.Ball
    body.Color = neonMode and Color3.fromRGB(255,220,0) or petData.color
    body.Material = neonMode and Enum.Material.Neon or Enum.Material.SmoothPlastic
    body.Anchored = false
    body.CanCollide = false
    body.CastShadow = true
    body.Parent = petModel

    -- Eyes helper
    local function MakeEye(ox, oy, oz)
        local e = Instance.new("Part")
        e.Size = Vector3.new(0.5,0.5,0.5)
        e.Shape = Enum.PartType.Ball
        e.Color = Color3.fromRGB(10,10,10)
        e.Material = Enum.Material.SmoothPlastic
        e.Anchored = false; e.CanCollide = false
        e.Parent = petModel
        local w = Instance.new("WeldConstraint"); w.Part0=body; w.Part1=e; w.Parent=body
        e.CFrame = body.CFrame * CFrame.new(ox,oy,oz)
    end
    MakeEye(-0.5, 0.5, -1.2)
    MakeEye( 0.5, 0.5, -1.2)

    -- Nose
    local nose = Instance.new("Part")
    nose.Size = Vector3.new(0.35,0.25,0.25)
    nose.Shape = Enum.PartType.Ball
    nose.Color = Color3.fromRGB(220,80,120)
    nose.Material = Enum.Material.SmoothPlastic
    nose.Anchored = false; nose.CanCollide = false
    nose.Parent = petModel
    local nw = Instance.new("WeldConstraint"); nw.Part0=body; nw.Part1=nose; nw.Parent=body
    nose.CFrame = body.CFrame * CFrame.new(0, 0.1, -1.35)

    petModel.PrimaryPart = body

    -- ── BillboardGui nametag ──
    local bb = Instance.new("BillboardGui")
    bb.Adornee = body
    bb.Size = UDim2.new(0,170,0,56)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = false
    bb.Parent = petModel

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1,0,1,0)
    bg.BackgroundColor3 = Color3.fromRGB(15,10,30)
    bg.BackgroundTransparency = 0.1
    bg.BorderSizePixel = 0
    bg.Parent = bb
    Corner(9, bg)
    local rarCol = RARITY_COLORS[petData.rarity] or Color3.fromRGB(200,200,200)
    Stroke(rarCol, 2, bg)

    local el = Instance.new("TextLabel")
    el.Size = UDim2.new(0,32,1,0); el.Position = UDim2.new(0,4,0,0)
    el.BackgroundTransparency=1; el.Text=petData.emoji; el.TextSize=22
    el.Font=Enum.Font.GothamBold; el.TextXAlignment=Enum.TextXAlignment.Center
    el.TextYAlignment=Enum.TextYAlignment.Center; el.Parent=bg

    local nl = Instance.new("TextLabel")
    nl.Size=UDim2.new(1,-40,0,24); nl.Position=UDim2.new(0,38,0,4)
    nl.BackgroundTransparency=1
    nl.Text=(neonMode and "✨ " or "")..petData.name
    nl.TextSize=13; nl.Font=Enum.Font.GothamBold
    nl.TextColor3=Color3.fromRGB(255,255,255)
    nl.TextXAlignment=Enum.TextXAlignment.Left; nl.Parent=bg

    local rl = Instance.new("TextLabel")
    rl.Size=UDim2.new(1,-40,0,16); rl.Position=UDim2.new(0,38,0,28)
    rl.BackgroundTransparency=1; rl.Text=petData.rarity
    rl.TextSize=10; rl.Font=Enum.Font.GothamSemibold
    rl.TextColor3=rarCol; rl.TextXAlignment=Enum.TextXAlignment.Left; rl.Parent=bg

    -- ── Place near player ──
    local spawnOffset = Vector3.new(math.random(-4,4), flyMode and 7 or 3, math.random(-6,-2))
    petModel:SetPrimaryPartCFrame(hrp.CFrame * CFrame.new(spawnOffset))
    petModel.Parent = Workspace

    -- ── Physics movers ──
    local bp = Instance.new("BodyPosition")
    bp.MaxForce = Vector3.new(1e5,1e5,1e5); bp.P=3500; bp.D=250; bp.Parent=body

    local bg2 = Instance.new("BodyGyro")
    bg2.MaxTorque=Vector3.new(1e5,1e5,1e5); bg2.P=3500; bg2.D=250; bg2.Parent=body

    local bobPhase  = math.random() * math.pi * 2
    local bobTimer  = 0
    local baseOff   = Vector3.new(
        math.random(-3,3)*0.8,
        flyMode and 6.5 or 2.8,
        math.random(-5,-2)
    )

    -- ── Neon pulse ──
    local neonConn
    if neonMode then
        local neonCols = {
            Color3.fromRGB(255,80,80), Color3.fromRGB(80,255,80),
            Color3.fromRGB(80,80,255), Color3.fromRGB(255,220,0),
            Color3.fromRGB(255,80,255), Color3.fromRGB(80,255,255),
        }
        local ci, last = 1, 0
        neonConn = RunService.Heartbeat:Connect(function()
            local now = tick()
            if now - last >= 0.28 then
                last = now
                ci = ci % #neonCols + 1
                body.Color = neonCols[ci]
            end
        end)
    end

    -- ── Follow loop ──
    local followConn
    followConn = RunService.Heartbeat:Connect(function(dt)
        bobTimer = bobTimer + dt
        local c = LocalPlayer.Character
        if not c then return end
        local root = c:FindFirstChild("HumanoidRootPart")
        if not root then return end

        local bob = math.sin(bobTimer * 2.2 + bobPhase) * 0.55
        local target = root.CFrame:PointToWorldSpace(baseOff + Vector3.new(0, bob, 0))
        bp.Position = target

        local vel = body.AssemblyLinearVelocity
        if vel.Magnitude > 0.8 then
            bg2.CFrame = CFrame.lookAt(body.Position, body.Position + Vector3.new(vel.X,0,vel.Z))
        end
    end)

    local entry = {
        model=petModel, body=body,
        conn=followConn, neonConn=neonConn,
        petData=petData,
    }
    table.insert(spawnedPets, entry)
    return entry, nil
end

local function DespawnAll()
    for _, e in ipairs(spawnedPets) do
        if e.conn     then e.conn:Disconnect()     end
        if e.neonConn then e.neonConn:Disconnect() end
        pcall(function() e.model:Destroy() end)
    end
    spawnedPets = {}
end

-- ══════════════════════════════════════
--  GUI
-- ══════════════════════════════════════
if PlayerGui:FindFirstChild("PetSpawnerGui") then
    PlayerGui:FindFirstChild("PetSpawnerGui"):Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PetSpawnerGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local PW, PH, TH = 384, 560, 46
local isMinimized = false
local selectedRarity = "All"
local neonMode, flyMode = false, false
local searchText = ""

-- ── Main ──
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0,PW,0,PH)
Main.Position = UDim2.new(0.5,-PW/2, 0.5,-PH/2)
Main.BackgroundColor3 = Color3.fromRGB(16,12,28)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = ScreenGui
Corner(16, Main)
Stroke(Color3.fromRGB(90,60,160), 2, Main)

-- Drop shadow
local Shad = Instance.new("ImageLabel")
Shad.AnchorPoint = Vector2.new(0.5,0.5)
Shad.BackgroundTransparency = 1
Shad.Position = UDim2.new(0.5,0,0.5,14)
Shad.Size = UDim2.new(1,60,1,60)
Shad.ZIndex = 0
Shad.Image = "rbxassetid://5554236805"
Shad.ImageColor3 = Color3.fromRGB(0,0,0)
Shad.ImageTransparency = 0.65
Shad.ScaleType = Enum.ScaleType.Slice
Shad.SliceCenter = Rect.new(23,23,277,277)
Shad.Parent = Main

-- ── TitleBar ──
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1,0,0,TH)
TitleBar.BackgroundColor3 = Color3.fromRGB(28,16,56)
TitleBar.BorderSizePixel = 0
TitleBar.ZIndex = 3
TitleBar.Parent = Main
Corner(16, TitleBar)

local TFix = Instance.new("Frame")  -- covers lower rounded corners
TFix.Size=UDim2.new(1,0,0.5,0); TFix.Position=UDim2.new(0,0,0.5,0)
TFix.BackgroundColor3=Color3.fromRGB(28,16,56); TFix.BorderSizePixel=0; TFix.ZIndex=3; TFix.Parent=TitleBar

local IconLbl = Instance.new("TextLabel")
IconLbl.Size=UDim2.new(0,36,1,0); IconLbl.Position=UDim2.new(0,10,0,0)
IconLbl.BackgroundTransparency=1; IconLbl.Text="🐾"; IconLbl.TextSize=24
IconLbl.Font=Enum.Font.GothamBold; IconLbl.TextXAlignment=Enum.TextXAlignment.Center
IconLbl.TextYAlignment=Enum.TextYAlignment.Center; IconLbl.ZIndex=4; IconLbl.Parent=TitleBar

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size=UDim2.new(1,-140,0,22); TitleLbl.Position=UDim2.new(0,52,0,5)
TitleLbl.BackgroundTransparency=1; TitleLbl.Text="Pet Spawner"
TitleLbl.TextSize=16; TitleLbl.Font=Enum.Font.GothamBold
TitleLbl.TextColor3=Color3.fromRGB(255,255,255)
TitleLbl.TextXAlignment=Enum.TextXAlignment.Left; TitleLbl.ZIndex=4; TitleLbl.Parent=TitleBar

local SubLbl = Instance.new("TextLabel")
SubLbl.Size=UDim2.new(1,-140,0,14); SubLbl.Position=UDim2.new(0,52,0,26)
SubLbl.BackgroundTransparency=1; SubLbl.Text="Adopt Me Visual Spawner"
SubLbl.TextSize=10; SubLbl.Font=Enum.Font.Gotham
SubLbl.TextColor3=Color3.fromRGB(160,120,255)
SubLbl.TextXAlignment=Enum.TextXAlignment.Left; SubLbl.ZIndex=4; SubLbl.Parent=TitleBar

-- Minimize
local MinBtn = Instance.new("TextButton")
MinBtn.Size=UDim2.new(0,30,0,30); MinBtn.Position=UDim2.new(1,-38,0.5,-15)
MinBtn.BackgroundColor3=Color3.fromRGB(55,35,100); MinBtn.BorderSizePixel=0
MinBtn.Text="─"; MinBtn.TextSize=16; MinBtn.Font=Enum.Font.GothamBold
MinBtn.TextColor3=Color3.fromRGB(200,170,255); MinBtn.ZIndex=5; MinBtn.Parent=TitleBar
Corner(8, MinBtn)

MinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        MinBtn.Text = "+"
        Tween(Main, {Size=UDim2.new(0,PW,0,TH)}, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    else
        MinBtn.Text = "─"
        Tween(Main, {Size=UDim2.new(0,PW,0,PH)}, 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end
end)

-- ── Body container ──
local Body = Instance.new("Frame")
Body.Size=UDim2.new(1,0,1,-TH); Body.Position=UDim2.new(0,0,0,TH)
Body.BackgroundTransparency=1; Body.Parent=Main
VList(6, Body); Pad(8,8,10,10, Body)

-- ── Search ──
local SearchFrame = Instance.new("Frame")
SearchFrame.Size=UDim2.new(1,0,0,34)
SearchFrame.BackgroundColor3=Color3.fromRGB(28,20,50)
SearchFrame.BorderSizePixel=0; SearchFrame.LayoutOrder=0; SearchFrame.Parent=Body
Corner(10, SearchFrame); Stroke(Color3.fromRGB(70,45,130), 1, SearchFrame)

local SIcon = Instance.new("TextLabel")
SIcon.Size=UDim2.new(0,30,1,0); SIcon.BackgroundTransparency=1
SIcon.Text="🔍"; SIcon.TextSize=14; SIcon.Font=Enum.Font.GothamBold
SIcon.TextXAlignment=Enum.TextXAlignment.Center
SIcon.TextYAlignment=Enum.TextYAlignment.Center; SIcon.Parent=SearchFrame

local SearchBox = Instance.new("TextBox")
SearchBox.Size=UDim2.new(1,-34,1,0); SearchBox.Position=UDim2.new(0,30,0,0)
SearchBox.BackgroundTransparency=1
SearchBox.PlaceholderText="Search pets..."; SearchBox.PlaceholderColor3=Color3.fromRGB(100,75,160)
SearchBox.Text=""; SearchBox.TextSize=13; SearchBox.Font=Enum.Font.Gotham
SearchBox.TextColor3=Color3.fromRGB(220,210,255)
SearchBox.TextXAlignment=Enum.TextXAlignment.Left; SearchBox.ClearTextOnFocus=false
SearchBox.Parent=SearchFrame

-- ── Options (Neon / Fly) ──
local OptionsRow = Instance.new("Frame")
OptionsRow.Size=UDim2.new(1,0,0,30); OptionsRow.BackgroundTransparency=1
OptionsRow.LayoutOrder=1; OptionsRow.Parent=Body
HList(8, OptionsRow)

local function MakeChip(label, lo, onToggle)
    local chip = Instance.new("TextButton")
    chip.Size=UDim2.new(0,112,1,0)
    chip.BackgroundColor3=Color3.fromRGB(32,24,58)
    chip.BorderSizePixel=0; chip.Text="○  "..label
    chip.TextSize=12; chip.Font=Enum.Font.GothamSemibold
    chip.TextColor3=Color3.fromRGB(140,115,200)
    chip.LayoutOrder=lo; chip.Parent=OptionsRow
    Corner(20, chip); Stroke(Color3.fromRGB(65,45,110), 1, chip)
    local on=false
    chip.MouseButton1Click:Connect(function()
        on=not on
        if on then
            chip.Text="● "..label
            Tween(chip,{BackgroundColor3=Color3.fromRGB(105,55,210)})
            chip.TextColor3=Color3.fromRGB(255,255,255)
        else
            chip.Text="○  "..label
            Tween(chip,{BackgroundColor3=Color3.fromRGB(32,24,58)})
            chip.TextColor3=Color3.fromRGB(140,115,200)
        end
        onToggle(on)
    end)
end
MakeChip("✨ Neon", 1, function(v) neonMode=v end)
MakeChip("🌬️ Fly",  2, function(v) flyMode=v  end)

-- ── Rarity filter ──
local FilterRow = Instance.new("Frame")
FilterRow.Size=UDim2.new(1,0,0,28); FilterRow.BackgroundTransparency=1
FilterRow.LayoutOrder=2; FilterRow.Parent=Body
HList(4, FilterRow)

local rarities = {"All","Common","Uncommon","Rare","Ultra-Rare","Legendary"}
local filterBtns = {}

local function RebuildCards() end -- forward ref

local function SetFilter(r)
    selectedRarity=r
    for _, fb in ipairs(filterBtns) do
        local sel = fb.tag==r
        Tween(fb.btn,{BackgroundColor3=sel and Color3.fromRGB(110,60,210) or Color3.fromRGB(28,20,52)})
        fb.btn.TextColor3=sel and Color3.fromRGB(255,255,255) or Color3.fromRGB(130,110,190)
    end
    RebuildCards()
end

for i, r in ipairs(rarities) do
    local w = r=="All" and 36 or r=="Ultra-Rare" and 72 or 66
    local btn = Instance.new("TextButton")
    btn.Size=UDim2.new(0,w,1,0)
    btn.BackgroundColor3= r=="All" and Color3.fromRGB(110,60,210) or Color3.fromRGB(28,20,52)
    btn.BorderSizePixel=0; btn.Text=r; btn.TextSize=9; btn.Font=Enum.Font.GothamSemibold
    btn.TextColor3= r=="All" and Color3.fromRGB(255,255,255) or Color3.fromRGB(130,110,190)
    btn.LayoutOrder=i; btn.Parent=FilterRow
    Corner(20, btn)
    table.insert(filterBtns,{btn=btn,tag=r})
    btn.MouseButton1Click:Connect(function() SetFilter(r) end)
end

-- ── Status + Count (forward declared so pet cards can reference them) ──
local StatusLbl, CountLbl

-- ── Pet Grid scroll ──
local GridScroll = Instance.new("ScrollingFrame")
GridScroll.Size=UDim2.new(1,0,0,288)
GridScroll.CanvasSize=UDim2.new(0,0,0,0); GridScroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
GridScroll.BackgroundTransparency=1; GridScroll.BorderSizePixel=0
GridScroll.ScrollBarThickness=3; GridScroll.ScrollBarImageColor3=Color3.fromRGB(100,65,190)
GridScroll.LayoutOrder=3; GridScroll.Parent=Body

local PetGrid = Instance.new("Frame")
PetGrid.Size=UDim2.new(1,0,0,0); PetGrid.AutomaticSize=Enum.AutomaticSize.Y
PetGrid.BackgroundTransparency=1; PetGrid.Parent=GridScroll

local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize=UDim2.new(0,84,0,94)
gridLayout.CellPadding=UDim2.new(0,6,0,6)
gridLayout.SortOrder=Enum.SortOrder.LayoutOrder
gridLayout.Parent=PetGrid
Pad(4,4,4,4, PetGrid)

local petCards = {}

RebuildCards = function()
    for _, c in ipairs(petCards) do pcall(function() c:Destroy() end) end
    petCards = {}

    local filter = searchText:lower()

    for _, pet in ipairs(PETS) do
        if selectedRarity~="All" and pet.rarity~=selectedRarity then continue end
        if filter~="" and not pet.name:lower():find(filter,1,true) then continue end

        local rc = RARITY_COLORS[pet.rarity] or Color3.fromRGB(160,160,160)

        local card = Instance.new("Frame")
        card.Size=UDim2.new(0,84,0,94)
        card.BackgroundColor3=Color3.fromRGB(24,18,46)
        card.BorderSizePixel=0; card.Parent=PetGrid
        Corner(12, card); Stroke(rc, 1.5, card)
        table.insert(petCards, card)

        -- emoji
        local em = Instance.new("TextLabel")
        em.Size=UDim2.new(1,0,0,40); em.Position=UDim2.new(0,0,0,6)
        em.BackgroundTransparency=1; em.Text=pet.emoji
        em.TextSize=28; em.Font=Enum.Font.GothamBold
        em.TextXAlignment=Enum.TextXAlignment.Center; em.Parent=card

        -- name
        local nm = Instance.new("TextLabel")
        nm.Size=UDim2.new(1,-4,0,14); nm.Position=UDim2.new(0,2,0,48)
        nm.BackgroundTransparency=1; nm.Text=pet.name
        nm.TextSize=9; nm.Font=Enum.Font.GothamBold
        nm.TextColor3=Color3.fromRGB(220,210,255)
        nm.TextXAlignment=Enum.TextXAlignment.Center
        nm.TextTruncate=Enum.TextTruncate.AtEnd; nm.Parent=card

        -- rarity line
        local rl = Instance.new("Frame")
        rl.Size=UDim2.new(0.7,0,0,3); rl.Position=UDim2.new(0.15,0,0,65)
        rl.BackgroundColor3=rc; rl.BorderSizePixel=0; rl.Parent=card
        Corner(99, rl)

        -- Spawn button
        local sb = Instance.new("TextButton")
        sb.Size=UDim2.new(1,-10,0,18); sb.Position=UDim2.new(0,5,0,71)
        sb.BackgroundColor3=rc; sb.BorderSizePixel=0
        sb.Text="+ Spawn"; sb.TextSize=10; sb.Font=Enum.Font.GothamBold
        sb.TextColor3=Color3.fromRGB(255,255,255); sb.Parent=card
        Corner(8, sb)

        local petRef = pet
        sb.MouseButton1Click:Connect(function()
            local entry, err = SpawnVisualPet(petRef, neonMode, flyMode)
            if err then
                StatusLbl.Text = "❌ "..err
                StatusLbl.TextColor3 = Color3.fromRGB(255,80,80)
            else
                StatusLbl.Text = "✅ Spawned "..(neonMode and "✨ " or "")..petRef.name
                StatusLbl.TextColor3 = Color3.fromRGB(100,255,160)
                CountLbl.Text = "Following pets: "..#spawnedPets
                local orig=rc
                Tween(sb,{BackgroundColor3=Color3.fromRGB(60,220,110)})
                task.delay(0.5,function() Tween(sb,{BackgroundColor3=orig}) end)
            end
        end)

        -- hover
        local ib = Instance.new("TextButton")
        ib.Size=UDim2.new(1,0,1,0); ib.BackgroundTransparency=1
        ib.Text=""; ib.ZIndex=2; ib.Parent=card
        ib.MouseEnter:Connect(function() Tween(card,{BackgroundColor3=Color3.fromRGB(38,28,72)}) end)
        ib.MouseLeave:Connect(function() Tween(card,{BackgroundColor3=Color3.fromRGB(24,18,46)}) end)
        ib.MouseButton1Click:Connect(function()
            local entry, err = SpawnVisualPet(petRef, neonMode, flyMode)
            if err then
                StatusLbl.Text="❌ "..err; StatusLbl.TextColor3=Color3.fromRGB(255,80,80)
            else
                StatusLbl.Text="✅ Spawned "..(neonMode and "✨ " or "")..petRef.name
                StatusLbl.TextColor3=Color3.fromRGB(100,255,160)
                CountLbl.Text="Following pets: "..#spawnedPets
            end
        end)
    end
end

-- ── Bottom bar ──
local BottomFrame = Instance.new("Frame")
BottomFrame.Size=UDim2.new(1,0,0,84)
BottomFrame.BackgroundColor3=Color3.fromRGB(20,14,38)
BottomFrame.BorderSizePixel=0; BottomFrame.LayoutOrder=4; BottomFrame.Parent=Body
Corner(12, BottomFrame); Stroke(Color3.fromRGB(55,38,100),1, BottomFrame)
Pad(8,8,10,10, BottomFrame)

StatusLbl = Instance.new("TextLabel")
StatusLbl.Size=UDim2.new(1,0,0,18); StatusLbl.Position=UDim2.new(0,0,0,0)
StatusLbl.BackgroundTransparency=1; StatusLbl.Text="🐾 Pick a pet and hit Spawn!"
StatusLbl.TextSize=11; StatusLbl.Font=Enum.Font.GothamSemibold
StatusLbl.TextColor3=Color3.fromRGB(170,145,255)
StatusLbl.TextXAlignment=Enum.TextXAlignment.Left
StatusLbl.TextTruncate=Enum.TextTruncate.AtEnd; StatusLbl.Parent=BottomFrame

CountLbl = Instance.new("TextLabel")
CountLbl.Size=UDim2.new(1,0,0,14); CountLbl.Position=UDim2.new(0,0,0,22)
CountLbl.BackgroundTransparency=1; CountLbl.Text="Following pets: 0"
CountLbl.TextSize=10; CountLbl.Font=Enum.Font.Gotham
CountLbl.TextColor3=Color3.fromRGB(110,90,170)
CountLbl.TextXAlignment=Enum.TextXAlignment.Left; CountLbl.Parent=BottomFrame

local DespBtn = Instance.new("TextButton")
DespBtn.Size=UDim2.new(1,0,0,30); DespBtn.Position=UDim2.new(0,0,0,46)
DespBtn.BackgroundColor3=Color3.fromRGB(180,38,58); DespBtn.BorderSizePixel=0
DespBtn.Text="🗑️  Despawn All Pets"; DespBtn.TextSize=12; DespBtn.Font=Enum.Font.GothamBold
DespBtn.TextColor3=Color3.fromRGB(255,255,255); DespBtn.Parent=BottomFrame
Corner(8, DespBtn)

DespBtn.MouseEnter:Connect(function() Tween(DespBtn,{BackgroundColor3=Color3.fromRGB(220,55,75)}) end)
DespBtn.MouseLeave:Connect(function() Tween(DespBtn,{BackgroundColor3=Color3.fromRGB(180,38,58)}) end)
DespBtn.MouseButton1Click:Connect(function()
    DespawnAll()
    CountLbl.Text="Following pets: 0"
    StatusLbl.Text="🗑️ All pets despawned."
    StatusLbl.TextColor3=Color3.fromRGB(255,160,80)
end)

-- ── Search wiring ──
SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    searchText=SearchBox.Text
    RebuildCards()
end)

-- Initial build
RebuildCards()

-- ══════════════════════════════════════
--  DRAGGING
-- ══════════════════════════════════════
local dragging, dragInput, dragStart, startPos

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1
    or input.UserInputType==Enum.UserInputType.Touch then
        dragging=true; dragStart=input.Position; startPos=Main.Position
        input.Changed:Connect(function()
            if input.UserInputState==Enum.UserInputState.End then dragging=false end
        end)
    end
end)
TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseMovement
    or input.UserInputType==Enum.UserInputType.Touch then dragInput=input end
end)
UserInputService.InputChanged:Connect(function(input)
    if input==dragInput and dragging then
        local d=input.Position-dragStart
        Main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,
                                startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end)

-- ══════════════════════════════════════
--  ENTRY ANIMATION
-- ══════════════════════════════════════
Main.BackgroundTransparency=1
Main.Position=UDim2.new(0.5,-PW/2, 0.5,-(PH/2+20))
Tween(Main,{BackgroundTransparency=0,Position=UDim2.new(0.5,-PW/2,0.5,-PH/2)},
    0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

print("🐾 Adopt Me Pet Spawner v2.0 loaded!")
