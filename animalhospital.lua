--[[
    ╔══════════════════════════════════════════╗
    ║    H4LL0 W0RLD HUB | ANIMAL HOSPITAL   ║
    ║       Animal Hospital  •  v1.0          ║
    ║              KEYLESS                    ║
    ╚══════════════════════════════════════════╝
]]

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local Debris           = game:GetService("Debris")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local MarketplaceService=game:GetService("MarketplaceService")
local LocalPlayer      = Players.LocalPlayer
local Camera           = workspace.CurrentCamera

-- ENIGMA STYLE + H4LL0 HORROR RED THEME
local C = {
    BG        = Color3.fromRGB(14, 8, 8),
    BG2       = Color3.fromRGB(20, 10, 10),
    BG3       = Color3.fromRGB(26, 12, 12),
    Card      = Color3.fromRGB(30, 14, 14),
    Accent    = Color3.fromRGB(180, 20, 20),
    AccentDim = Color3.fromRGB(100, 10, 10),
    AccentGlow= Color3.fromRGB(220, 40, 40),
    ON        = Color3.fromRGB(180, 20, 20),
    OFF       = Color3.fromRGB(50, 20, 20),
    Text      = Color3.fromRGB(235, 210, 210),
    TextSub   = Color3.fromRGB(150, 100, 100),
    TextDim   = Color3.fromRGB(90, 55, 55),
    Border    = Color3.fromRGB(70, 25, 25),
    BorderAcc = Color3.fromRGB(120, 20, 20),
    Green     = Color3.fromRGB(50, 200, 120),
    Gold      = Color3.fromRGB(255, 200, 50),
    Purple    = Color3.fromRGB(168, 85, 247),
    Blue      = Color3.fromRGB(50, 150, 255),
    Cyan      = Color3.fromRGB(50, 200, 220),
    Pink      = Color3.fromRGB(255, 100, 150),
}

local Toggles = {
    AutoHeal    = false,
    AutoCoin    = false,
    AutoBuy     = false,
    AutoAdopt   = false,
    ESP         = false,
    SpeedHack   = false,
    Fly         = false,
    GodMode     = false,
    NoClip      = false,
    AntiAFK     = false,
    BoostFPS    = false,
}

local Settings = {
    WalkSpeed   = 16,
    FlySpeed    = 50,
    HealDelay   = 0.5,
    CoinDelay   = 0.3,
}

local Connections = {}
local Minimized   = false

local function New(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do pcall(function() obj[k]=v end) end
    if parent then obj.Parent=parent end
    return obj
end
local function Corner(p,r) return New("UICorner",{CornerRadius=UDim.new(0,r or 6)},p) end
local function Stroke(p,col,th) return New("UIStroke",{Color=col or C.Border,Thickness=th or 1},p) end
local function Tween(obj,props,t)
    pcall(function() TweenService:Create(obj,TweenInfo.new(t or 0.2,Enum.EasingStyle.Quart),props):Play() end)
end
local function GetChar()
    local char=LocalPlayer.Character
    if not char then return nil,nil,nil end
    return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end
local function StopAll()
    for k,c in pairs(Connections) do pcall(function() c:Disconnect() end); Connections[k]=nil end
end

-- Find remote by name pattern
local function FindRemotes(pattern)
    local found = {}
    for _,v in ipairs(ReplicatedStorage:GetDescendants()) do
        if (v:IsA("RemoteEvent") or v:IsA("RemoteFunction")) and v.Name:lower():find(pattern:lower()) then
            table.insert(found, v)
        end
    end
    return found
end

-- Find animals in workspace
local function FindAnimals()
    local animals = {}
    for _,obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") then
            local name = obj.Name:lower()
            if name:find("cat") or name:find("dog") or name:find("rabbit") or
               name:find("bird") or name:find("hamster") or name:find("animal") or
               name:find("pet") or name:find("patient") or name:find("sick") then
                table.insert(animals, obj)
            end
        end
    end
    return animals
end

-- Find coins in workspace
local function FindCoins()
    local coins = {}
    for _,obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local name = obj.Name:lower()
            if name:find("coin") or name:find("money") or name:find("cash") or
               name:find("dollar") or name:find("reward") or name:find("collect") then
                table.insert(coins, obj)
            end
        end
    end
    return coins
end

local function ClearESP()
    for _,obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BillboardGui") and (obj.Name=="AH_ESP" or obj.Name=="AH_AESP") then
            pcall(function() obj:Destroy() end)
        end
        if obj:IsA("Highlight") and obj.Name=="AH_HL" then
            pcall(function() obj:Destroy() end)
        end
    end
end

local function ApplyFeature(key, val)
    local char,hrp,hum = GetChar()

    -- AUTO HEAL
    if key=="AutoHeal" then
        if val then
            Connections.AutoHeal = RunService.Heartbeat:Connect(function()
                local _,hrp2,_ = GetChar()
                if not hrp2 then return end
                pcall(function()
                    -- Teleport ke animal sakit & heal
                    local animals = FindAnimals()
                    for _,animal in ipairs(animals) do
                        local root = animal.PrimaryPart or animal:FindFirstChildOfClass("BasePart")
                        if root then
                            local dist = (root.Position - hrp2.Position).Magnitude
                            if dist < 8 then
                                -- Fire heal remotes
                                for _,r in ipairs(FindRemotes("heal")) do pcall(function() r:FireServer(animal) end) end
                                for _,r in ipairs(FindRemotes("treat")) do pcall(function() r:FireServer(animal) end) end
                                for _,r in ipairs(FindRemotes("cure")) do pcall(function() r:FireServer(animal) end) end
                                -- Proximity prompts
                                for _,pp in ipairs(animal:GetDescendants()) do
                                    if pp:IsA("ProximityPrompt") then
                                        pcall(function() fireproximityprompt(pp) end)
                                    end
                                end
                            else
                                -- TP ke animal
                                hrp2.CFrame = CFrame.new(root.Position + Vector3.new(0,3,0))
                            end
                        end
                        task.wait(Settings.HealDelay)
                    end
                end)
            end)
        else
            if Connections.AutoHeal then pcall(function() Connections.AutoHeal:Disconnect() end); Connections.AutoHeal=nil end
        end

    -- AUTO COIN
    elseif key=="AutoCoin" then
        if val then
            Connections.AutoCoin = RunService.Heartbeat:Connect(function()
                local _,hrp2,_ = GetChar()
                if not hrp2 then return end
                pcall(function()
                    -- Collect coins
                    local coins = FindCoins()
                    for _,coin in ipairs(coins) do
                        local pos = coin:IsA("Model") and coin:GetPivot().Position or coin.Position
                        hrp2.CFrame = CFrame.new(pos + Vector3.new(0,2,0))
                        task.wait(Settings.CoinDelay)
                    end
                    -- Fire coin remotes
                    for _,r in ipairs(FindRemotes("collect")) do pcall(function() r:FireServer() end) end
                    for _,r in ipairs(FindRemotes("coin")) do pcall(function() r:FireServer() end) end
                    for _,r in ipairs(FindRemotes("money")) do pcall(function() r:FireServer() end) end
                    for _,r in ipairs(FindRemotes("earn")) do pcall(function() r:FireServer() end) end
                    -- Proximity prompts coins
                    for _,obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("ProximityPrompt") then
                            local act = obj.ActionText:lower()
                            if act:find("collect") or act:find("pick") or act:find("grab") then
                                pcall(function() fireproximityprompt(obj) end)
                            end
                        end
                    end
                end)
            end)
        else
            if Connections.AutoCoin then pcall(function() Connections.AutoCoin:Disconnect() end); Connections.AutoCoin=nil end
        end

    -- AUTO BUY (NO COIN NEEDED)
    elseif key=="AutoBuy" then
        if val then
            Connections.AutoBuy = RunService.Heartbeat:Connect(function()
                pcall(function()
                    -- Fire buy remotes dengan bypass coin
                    for _,r in ipairs(FindRemotes("buy")) do pcall(function() r:FireServer(true) end) end
                    for _,r in ipairs(FindRemotes("purchase")) do pcall(function() r:FireServer(true) end) end
                    for _,r in ipairs(FindRemotes("shop")) do pcall(function() r:FireServer(true) end) end
                    for _,r in ipairs(FindRemotes("equip")) do pcall(function() r:FireServer() end) end
                    -- Buy prompts
                    for _,obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("ProximityPrompt") then
                            local act = obj.ActionText:lower()
                            if act:find("buy") or act:find("purchase") or act:find("get") then
                                pcall(function() fireproximityprompt(obj) end)
                            end
                        end
                    end
                end)
            end)
        else
            if Connections.AutoBuy then pcall(function() Connections.AutoBuy:Disconnect() end); Connections.AutoBuy=nil end
        end

    -- AUTO ADOPT PET
    elseif key=="AutoAdopt" then
        if val then
            Connections.AutoAdopt = RunService.Heartbeat:Connect(function()
                pcall(function()
                    -- Fire adopt remotes
                    for _,r in ipairs(FindRemotes("adopt")) do pcall(function() r:FireServer() end) end
                    for _,r in ipairs(FindRemotes("rescue")) do pcall(function() r:FireServer() end) end
                    for _,r in ipairs(FindRemotes("take")) do pcall(function() r:FireServer() end) end
                    -- Adopt prompts
                    for _,obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("ProximityPrompt") then
                            local act = obj.ActionText:lower()
                            if act:find("adopt") or act:find("rescue") or act:find("take") then
                                pcall(function() fireproximityprompt(obj) end)
                            end
                        end
                    end
                end)
            end)
        else
            if Connections.AutoAdopt then pcall(function() Connections.AutoAdopt:Disconnect() end); Connections.AutoAdopt=nil end
        end

    -- ESP
    elseif key=="ESP" then
        if val then
            Connections.ESP = RunService.Heartbeat:Connect(function()
                local _,hrp2,_ = GetChar()
                -- Player ESP
                for _,plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character then
                        local root = plr.Character:FindFirstChild("HumanoidRootPart")
                        if root and not root:FindFirstChild("AH_ESP") then
                            pcall(function()
                                local dist = hrp2 and math.floor((root.Position-hrp2.Position).Magnitude) or 0
                                local bb = New("BillboardGui",{Name="AH_ESP",Size=UDim2.new(0,120,0,32),StudsOffset=Vector3.new(0,4,0),AlwaysOnTop=true},root)
                                New("TextLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="👤 "..plr.Name.."\n📏 "..dist.."m",TextColor3=C.AccentGlow,TextSize=11,Font=Enum.Font.GothamBold,TextWrapped=true},bb)
                                local hl = Instance.new("Highlight"); hl.Name="AH_HL"
                                hl.FillColor=Color3.fromRGB(180,20,20)
                                hl.OutlineColor=Color3.fromRGB(255,50,50)
                                hl.FillTransparency=0.5
                                hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
                                hl.Adornee=plr.Character; hl.Parent=plr.Character
                            end)
                        end
                    end
                end
                -- Animal ESP
                local animals = FindAnimals()
                for _,animal in ipairs(animals) do
                    local root = animal.PrimaryPart or animal:FindFirstChildOfClass("BasePart")
                    if root and not root:FindFirstChild("AH_AESP") then
                        pcall(function()
                            local dist = hrp2 and math.floor((root.Position-hrp2.Position).Magnitude) or 0
                            local bb = New("BillboardGui",{Name="AH_AESP",Size=UDim2.new(0,110,0,28),StudsOffset=Vector3.new(0,3,0),AlwaysOnTop=true},root)
                            New("TextLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="🐾 "..animal.Name.."\n📏 "..dist.."m",TextColor3=C.Pink,TextSize=10,Font=Enum.Font.GothamBold,TextWrapped=true},bb)
                            local hl = Instance.new("Highlight"); hl.Name="AH_HL"
                            hl.FillColor=Color3.fromRGB(255,100,150)
                            hl.OutlineColor=Color3.fromRGB(255,180,200)
                            hl.FillTransparency=0.5
                            hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
                            hl.Adornee=animal; hl.Parent=animal
                        end)
                    end
                end
            end)
        else
            if Connections.ESP then pcall(function() Connections.ESP:Disconnect() end); Connections.ESP=nil end
            ClearESP()
        end

    -- SPEED
    elseif key=="SpeedHack" then
        if hum then hum.WalkSpeed = val and Settings.WalkSpeed or 16 end

    -- FLY
    elseif key=="Fly" then
        if val then
            pcall(function()
                if not hrp then return end
                local bg=Instance.new("BodyGyro"); bg.MaxTorque=Vector3.new(1e9,1e9,1e9); bg.P=1e4; bg.Parent=hrp
                local bv=Instance.new("BodyVelocity"); bv.Velocity=Vector3.zero; bv.MaxForce=Vector3.new(1e9,1e9,1e9); bv.Parent=hrp
                Connections.Fly=RunService.Heartbeat:Connect(function()
                    local cam=workspace.CurrentCamera
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then bv.Velocity=cam.CFrame.LookVector*Settings.FlySpeed
                    elseif UserInputService:IsKeyDown(Enum.KeyCode.S) then bv.Velocity=-cam.CFrame.LookVector*Settings.FlySpeed
                    elseif UserInputService:IsKeyDown(Enum.KeyCode.A) then bv.Velocity=-cam.CFrame.RightVector*Settings.FlySpeed
                    elseif UserInputService:IsKeyDown(Enum.KeyCode.D) then bv.Velocity=cam.CFrame.RightVector*Settings.FlySpeed
                    elseif UserInputService:IsKeyDown(Enum.KeyCode.Space) then bv.Velocity=Vector3.new(0,Settings.FlySpeed,0)
                    elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then bv.Velocity=Vector3.new(0,-Settings.FlySpeed,0)
                    else bv.Velocity=Vector3.zero end
                    bg.CFrame=cam.CFrame
                end)
            end)
        else
            if Connections.Fly then pcall(function() Connections.Fly:Disconnect() end); Connections.Fly=nil end
            if hrp then for _,obj in ipairs(hrp:GetChildren()) do if obj:IsA("BodyGyro") or obj:IsA("BodyVelocity") then pcall(function() obj:Destroy() end) end end end
        end

    -- GOD MODE
    elseif key=="GodMode" then
        if val then
            Connections.GodMode=RunService.Heartbeat:Connect(function()
                local _,_,h=GetChar(); if h and h.Health<h.MaxHealth then h.Health=h.MaxHealth end
            end)
        else
            if Connections.GodMode then pcall(function() Connections.GodMode:Disconnect() end); Connections.GodMode=nil end
        end

    -- NOCLIP
    elseif key=="NoClip" then
        if val then
            Connections.NoClip=RunService.Stepped:Connect(function()
                local c=LocalPlayer.Character
                if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then pcall(function() p.CanCollide=false end) end end end
            end)
        else
            if Connections.NoClip then pcall(function() Connections.NoClip:Disconnect() end); Connections.NoClip=nil end
        end

    -- ANTI AFK
    elseif key=="AntiAFK" then
        if val then
            Connections.AntiAFK=RunService.Heartbeat:Connect(function()
                pcall(function() LocalPlayer:Move(Vector3.new(0,0,0)) end)
            end)
        else
            if Connections.AntiAFK then pcall(function() Connections.AntiAFK:Disconnect() end); Connections.AntiAFK=nil end
        end

    -- BOOST FPS
    elseif key=="BoostFPS" then
        if val then
            for _,obj in ipairs(workspace:GetDescendants()) do
                pcall(function()
                    if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
                        obj.Enabled=false
                    end
                end)
            end
        end
    end
end

-- ═══════════════════════════
--       LOADING SCREEN
-- ═══════════════════════════
local GUI=New("ScreenGui",{Name="H4ll0AnimalHospital",ResetOnSpawn=false,DisplayOrder=999,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},game.CoreGui)

local LoadScreen=New("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=C.BG,BorderSizePixel=0},GUI)

-- Grid lines
for i=1,25 do
    New("Frame",{Size=UDim2.new(0,1,1,0),Position=UDim2.new(i/25,0,0,0),BackgroundColor3=C.Border,BackgroundTransparency=0.88,BorderSizePixel=0},LoadScreen)
    New("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,i/25,0),BackgroundColor3=C.Border,BackgroundTransparency=0.88,BorderSizePixel=0},LoadScreen)
end

-- Load card
local LoadCard=New("Frame",{Size=UDim2.new(0,340,0,260),Position=UDim2.new(0.5,-170,0.5,-130),BackgroundColor3=C.BG2,BorderSizePixel=0},LoadScreen)
Corner(LoadCard,14); Stroke(LoadCard,C.Border,1)
New("Frame",{Size=UDim2.new(1,0,0,3),BackgroundColor3=C.Accent,BorderSizePixel=0},LoadCard)

local loadIcon=New("TextLabel",{Size=UDim2.new(0,60,0,60),Position=UDim2.new(0.5,-30,0,16),BackgroundTransparency=1,Text="🏥",TextSize=44,Font=Enum.Font.GothamBold},LoadCard)
task.spawn(function()
    while loadIcon and loadIcon.Parent do
        task.wait(math.random(2,5))
        loadIcon.TextTransparency=0.7; task.wait(0.08)
        loadIcon.TextTransparency=0; task.wait(0.08)
    end
end)

New("TextLabel",{Size=UDim2.new(1,0,0,22),Position=UDim2.new(0,0,0,84),BackgroundTransparency=1,Text="H4LL0 W0RLD HUB",TextColor3=C.Accent,TextSize=14,Font=Enum.Font.GothamBold},LoadCard)
New("TextLabel",{Size=UDim2.new(1,0,0,18),Position=UDim2.new(0,0,0,104),BackgroundTransparency=1,Text="ANIMAL HOSPITAL",TextColor3=C.Text,TextSize=12,Font=Enum.Font.GothamBold},LoadCard)
New("TextLabel",{Size=UDim2.new(1,0,0,16),Position=UDim2.new(0,0,0,122),BackgroundTransparency=1,Text="v1.0  •  KEYLESS",TextColor3=C.TextDim,TextSize=10,Font=Enum.Font.Gotham},LoadCard)

-- Progress bar
local pBarBG=New("Frame",{Size=UDim2.new(1,-40,0,8),Position=UDim2.new(0,20,0,156),BackgroundColor3=C.BG3,BorderSizePixel=0},LoadCard); Corner(pBarBG,4)
local pBarFill=New("Frame",{Size=UDim2.new(0,0,1,0),BackgroundColor3=C.Accent,BorderSizePixel=0},pBarBG); Corner(pBarFill,4)
local pPct=New("TextLabel",{Size=UDim2.new(1,0,0,16),Position=UDim2.new(0,0,0,170),BackgroundTransparency=1,Text="0%",TextColor3=C.Accent,TextSize=11,Font=Enum.Font.GothamBold},LoadCard)
local pStatus=New("TextLabel",{Size=UDim2.new(1,-20,0,16),Position=UDim2.new(0,10,0,188),BackgroundTransparency=1,Text="Initializing...",TextColor3=C.TextDim,TextXAlignment=Enum.TextXAlignment.Left,TextSize=10,Font=Enum.Font.Gotham},LoadCard)
New("TextLabel",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,0,214),BackgroundTransparency=1,Text="discord.gg/xCV9Tf4y5N",TextColor3=C.TextDim,TextSize=9,Font=Enum.Font.Gotham},LoadCard)

local function LoadStep(txt, pct)
    pStatus.Text=txt
    Tween(pBarFill,{Size=UDim2.new(pct,0,1,0)},0.5)
    local cur=tonumber(pPct.Text:match("%d+")) or 0
    local target=math.floor(pct*100)
    for i=cur,target,3 do pPct.Text=i.."%"; task.wait(0.01) end
    pPct.Text=target.."%"; task.wait(0.4)
end

-- ═══════════════════════════
--        MAIN GUI
-- ═══════════════════════════
local function BuildMain()
    for _,obj in ipairs(LoadScreen:GetDescendants()) do
        pcall(function()
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then Tween(obj,{TextTransparency=1},0.3) end
            if obj:IsA("Frame") then Tween(obj,{BackgroundTransparency=1},0.3) end
        end)
    end
    Tween(LoadScreen,{BackgroundTransparency=1},0.3)
    task.wait(0.5); LoadScreen:Destroy()

    local Win=New("Frame",{Size=UDim2.new(0,540,0,430),Position=UDim2.new(0.5,-270,0.5,-215),BackgroundColor3=C.BG,BorderSizePixel=0,Active=true},GUI)
    Corner(Win,12); Stroke(Win,C.Border,1)
    New("Frame",{Size=UDim2.new(1,0,0,2),BackgroundColor3=C.Accent,BorderSizePixel=0},Win)

    for i=1,18 do
        New("Frame",{Size=UDim2.new(0,1,1,0),Position=UDim2.new(i/18,0,0,0),BackgroundColor3=C.Border,BackgroundTransparency=0.94,BorderSizePixel=0,ZIndex=0},Win)
    end

    -- Drag
    local drag,dStart,dPos=false,nil,nil
    Win.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            drag=true; dStart=i.Position; dPos=Win.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
            local d=i.Position-dStart
            Win.Position=UDim2.new(dPos.X.Scale,dPos.X.Offset+d.X,dPos.Y.Scale,dPos.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=false end
    end)

    -- TopBar
    local Top=New("Frame",{Size=UDim2.new(1,0,0,44),BackgroundColor3=C.BG2,BorderSizePixel=0,ZIndex=5},Win)
    New("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,-1),BackgroundColor3=C.Border,BorderSizePixel=0,ZIndex=6},Top)
    New("TextLabel",{Size=UDim2.new(0,24,1,0),Position=UDim2.new(0,10,0,0),BackgroundTransparency=1,Text="🏥",TextSize=18,ZIndex=6},Top)
    New("TextLabel",{Size=UDim2.new(0,230,1,0),Position=UDim2.new(0,38,0,0),BackgroundTransparency=1,Text="H4ll0 W0rld Hub | Animal Hospital",TextColor3=C.Text,TextXAlignment=Enum.TextXAlignment.Left,TextSize=12,Font=Enum.Font.GothamBold,ZIndex=6},Top)

    -- Keyless badge
    local kbadge=New("Frame",{Size=UDim2.new(0,62,0,20),Position=UDim2.new(0,272,0.5,-10),BackgroundColor3=Color3.fromRGB(8,20,10),BorderSizePixel=0,ZIndex=6},Top)
    Corner(kbadge,5); Stroke(kbadge,C.Green,1)
    New("TextLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="✅ KEYLESS",TextColor3=C.Green,TextSize=9,Font=Enum.Font.GothamBold,ZIndex=7},kbadge)

    local MinBtn=New("TextButton",{Size=UDim2.new(0,26,0,22),Position=UDim2.new(1,-60,0.5,-11),BackgroundColor3=C.BG3,Text="─",TextColor3=C.TextSub,TextSize=13,Font=Enum.Font.GothamBold,BorderSizePixel=0,ZIndex=6},Top); Corner(MinBtn,5)
    local CloseBtn=New("TextButton",{Size=UDim2.new(0,26,0,22),Position=UDim2.new(1,-28,0.5,-11),BackgroundColor3=C.Accent,Text="✕",TextColor3=Color3.fromRGB(255,200,200),TextSize=11,Font=Enum.Font.GothamBold,BorderSizePixel=0,ZIndex=6},Top); Corner(CloseBtn,5)
    CloseBtn.MouseButton1Click:Connect(function() StopAll(); ClearESP(); Tween(Win,{Size=UDim2.new(0,540,0,0)},0.3); task.wait(0.35); GUI:Destroy() end)
    MinBtn.MouseButton1Click:Connect(function()
        Minimized=not Minimized
        if Minimized then Tween(Win,{Size=UDim2.new(0,540,0,44)},0.3); MinBtn.Text="□"
        else Tween(Win,{Size=UDim2.new(0,540,0,430)},0.3); MinBtn.Text="─" end
    end)

    -- ENIGMA TAB BAR
    local TabBar=New("Frame",{Size=UDim2.new(1,-24,0,34),Position=UDim2.new(0,12,0,52),BackgroundColor3=C.BG3,BorderSizePixel=0,ZIndex=5},Win)
    Corner(TabBar,8); Stroke(TabBar,C.Border,1)
    New("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,3)},TabBar)
    New("UIPadding",{PaddingLeft=UDim.new(0,3),PaddingRight=UDim.new(0,3),PaddingTop=UDim.new(0,3),PaddingBottom=UDim.new(0,3)},TabBar)

    local CA=New("Frame",{Size=UDim2.new(1,-24,1,-104),Position=UDim2.new(0,12,0,94),BackgroundTransparency=1,ClipsDescendants=true},Win)

    local Pages,TabBtns={},{}
    local function MakePage(name)
        local pg=New("ScrollingFrame",{Name=name,Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=C.Accent,CanvasSize=UDim2.new(0,0,0,0),Visible=false},CA)
        local ll=New("UIListLayout",{Padding=UDim.new(0,8)},pg)
        New("UIPadding",{PaddingTop=UDim.new(0,4)},pg)
        ll:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() pg.CanvasSize=UDim2.new(0,0,0,ll.AbsoluteContentSize.Y+16) end)
        Pages[name]=pg; return pg
    end
    local function SetTab(name)
        for n,pg in pairs(Pages) do pg.Visible=(n==name) end
        for n,btn in pairs(TabBtns) do
            if n==name then Tween(btn,{BackgroundColor3=C.Accent,TextColor3=Color3.fromRGB(255,200,200)},0.15)
            else Tween(btn,{BackgroundColor3=Color3.fromRGB(0,0,0),TextColor3=C.TextSub},0.15); btn.BackgroundTransparency=1 end
        end
    end
    for _,t in ipairs({{"Hospital","🏥"},{"Farm","💰"},{"Shop","🛒"},{"Player","🏃"},{"Visual","👁"},{"Settings","⚙"}}) do
        MakePage(t[1])
        local btn=New("TextButton",{Size=UDim2.new(1/#({"Hospital","Farm","Shop","Player","Visual","Settings"})-0.005,0,1,0),BackgroundTransparency=1,BackgroundColor3=Color3.fromRGB(0,0,0),Text=t[2].." "..t[1],TextColor3=C.TextSub,TextSize=10,Font=Enum.Font.GothamBold,BorderSizePixel=0},TabBar)
        Corner(btn,6); TabBtns[t[1]]=btn
        btn.MouseButton1Click:Connect(function() SetTab(t[1]) end)
    end

    -- Fix tab sizes
    for _,btn in ipairs(TabBar:GetChildren()) do
        if btn:IsA("TextButton") then
            btn.Size=UDim2.new(0,82,1,0)
        end
    end

    -- HELPERS
    local function Label(parent,txt,col)
        local f=New("Frame",{Size=UDim2.new(1,0,0,18),BackgroundTransparency=1},parent)
        New("TextLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text=txt,TextColor3=col or C.TextDim,TextXAlignment=Enum.TextXAlignment.Left,TextSize=10,Font=Enum.Font.GothamBold},f)
    end

    local function Toggle(parent,label,key,desc,col)
        local card=New("Frame",{Size=UDim2.new(1,0,0,desc and 54 or 42),BackgroundColor3=C.Card,BorderSizePixel=0},parent)
        Corner(card,8); Stroke(card,C.Border,1)
        New("TextLabel",{Size=UDim2.new(1,-70,0,20),Position=UDim2.new(0,12,0,6),BackgroundTransparency=1,Text=label,TextColor3=C.Text,TextXAlignment=Enum.TextXAlignment.Left,TextSize=12,Font=Enum.Font.GothamBold},card)
        if desc then New("TextLabel",{Size=UDim2.new(1,-70,0,16),Position=UDim2.new(0,12,0,26),BackgroundTransparency=1,Text=desc,TextColor3=C.TextDim,TextXAlignment=Enum.TextXAlignment.Left,TextSize=10,Font=Enum.Font.Gotham},card) end
        local onCol=col or C.ON
        local pill=New("TextButton",{Size=UDim2.new(0,44,0,22),Position=UDim2.new(1,-56,0.5,-11),BackgroundColor3=C.OFF,Text="",BorderSizePixel=0},card); Corner(pill,11)
        local dot=New("Frame",{Size=UDim2.new(0,16,0,16),Position=UDim2.new(0,3,0.5,-8),BackgroundColor3=Color3.fromRGB(200,180,180),BorderSizePixel=0},pill); Corner(dot,8)
        pill.MouseButton1Click:Connect(function()
            Toggles[key]=not Toggles[key]; local on=Toggles[key]
            Tween(pill,{BackgroundColor3=on and onCol or C.OFF},0.2)
            Tween(dot,{Position=on and UDim2.new(0,25,0.5,-8) or UDim2.new(0,3,0.5,-8)},0.2)
            if on then dot.BackgroundColor3=Color3.fromRGB(255,220,220) else dot.BackgroundColor3=Color3.fromRGB(200,180,180) end
            pcall(function() ApplyFeature(key,on) end)
        end)
    end

    local function Btn(parent,label,col,fn)
        local b=New("TextButton",{Size=UDim2.new(1,0,0,36),BackgroundColor3=col or C.Card,Text=label,TextColor3=col and Color3.fromRGB(255,200,200) or C.Text,TextSize=12,Font=Enum.Font.GothamBold,BorderSizePixel=0},parent)
        Corner(b,8); if not col then Stroke(b,C.Border,1) end
        b.MouseButton1Click:Connect(function() pcall(fn); b.BackgroundColor3=C.Green; task.wait(0.4); b.BackgroundColor3=col or C.Card end)
        return b
    end

    local function InputSlider(parent,label,min,max,def,fn,suffix)
        local card=New("Frame",{Size=UDim2.new(1,0,0,66),BackgroundColor3=C.Card,BorderSizePixel=0},parent); Corner(card,8); Stroke(card,C.Border,1)
        New("TextLabel",{Size=UDim2.new(0.6,0,0,20),Position=UDim2.new(0,12,0,6),BackgroundTransparency=1,Text=label,TextColor3=C.Text,TextXAlignment=Enum.TextXAlignment.Left,TextSize=12,Font=Enum.Font.GothamBold},card)
        local valBG=New("Frame",{Size=UDim2.new(0,72,0,24),Position=UDim2.new(1,-82,0,6),BackgroundColor3=C.BG3,BorderSizePixel=0},card); Corner(valBG,6); Stroke(valBG,C.Border,1)
        local valBox=New("TextBox",{Size=UDim2.new(1,-8,1,0),Position=UDim2.new(0,4,0,0),BackgroundTransparency=1,Text=tostring(def)..(suffix or ""),TextColor3=C.AccentGlow,TextXAlignment=Enum.TextXAlignment.Center,TextSize=11,Font=Enum.Font.GothamBold,ClearTextOnFocus=false},valBG)
        local track=New("Frame",{Size=UDim2.new(1,-24,0,6),Position=UDim2.new(0,12,0,40),BackgroundColor3=C.BG3,BorderSizePixel=0},card); Corner(track,3)
        local pct=(def-min)/(max-min)
        local fill=New("Frame",{Size=UDim2.new(pct,0,1,0),BackgroundColor3=C.Accent,BorderSizePixel=0},track); Corner(fill,3)
        local thumb=New("Frame",{Size=UDim2.new(0,14,0,14),Position=UDim2.new(pct,-7,0.5,-7),BackgroundColor3=Color3.fromRGB(255,200,200),BorderSizePixel=0},track); Corner(thumb,7)
        local sliding=false
        track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then sliding=true end end)
        UserInputService.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then sliding=false end end)
        UserInputService.InputChanged:Connect(function(i)
            if sliding and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
                local rel=math.clamp((i.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
                local v=math.floor(min+(max-min)*rel)
                valBox.Text=tostring(v)..(suffix or ""); fill.Size=UDim2.new(rel,0,1,0); thumb.Position=UDim2.new(rel,-7,0.5,-7)
                pcall(fn,v)
            end
        end)
        valBox.FocusLost:Connect(function()
            local v=tonumber(valBox.Text:match("[%d%.]+"))
            if v then
                v=math.clamp(v,min,max); local r=(v-min)/(max-min)
                fill.Size=UDim2.new(r,0,1,0); thumb.Position=UDim2.new(r,-7,0.5,-7)
                valBox.Text=tostring(v)..(suffix or ""); pcall(fn,v)
            end
        end)
    end

    -- ══════════════════════
    --   🏥 HOSPITAL TAB
    -- ══════════════════════
    local HP=Pages["Hospital"]
    Label(HP,"  AUTO HOSPITAL",C.Accent)

    -- Info card
    local infoCard=New("Frame",{Size=UDim2.new(1,0,0,64),BackgroundColor3=C.Card,BorderSizePixel=0},HP)
    Corner(infoCard,8); Stroke(infoCard,C.Accent,1.5)
    New("Frame",{Size=UDim2.new(0,3,1,0),BackgroundColor3=C.Accent,BorderSizePixel=0},infoCard)
    New("TextLabel",{Size=UDim2.new(1,-20,1,0),Position=UDim2.new(0,14,0,0),BackgroundTransparency=1,
        Text="🏥 Auto detect & heal semua animal sakit!\n🐾 ESP pink = animal | 🔴 ESP merah = player\n⚡ Auto teleport ke animal untuk heal lebih cepat!",
        TextColor3=C.TextSub,TextXAlignment=Enum.TextXAlignment.Left,TextSize=10,TextWrapped=true,Font=Enum.Font.Gotham},infoCard)

    Toggle(HP,"🏥 Auto Heal Animal","AutoHeal","Auto detect & heal semua animal sakit di map")
    InputSlider(HP,"⏱️ Heal Delay",0.1,3,0.5,function(v) Settings.HealDelay=v end,"s")
    Toggle(HP,"🐾 Auto Adopt Pet","AutoAdopt","Auto adopt/rescue animal yang bisa diadopsi")

    Btn(HP,"🏥 Heal All Nearby (1x)",C.Accent,function()
        local _,hrp2,_=GetChar(); if not hrp2 then return end
        local animals=FindAnimals()
        for _,animal in ipairs(animals) do
            local root=animal.PrimaryPart or animal:FindFirstChildOfClass("BasePart")
            if root and (root.Position-hrp2.Position).Magnitude<20 then
                for _,pp in ipairs(animal:GetDescendants()) do
                    if pp:IsA("ProximityPrompt") then pcall(function() fireproximityprompt(pp) end) end
                end
                for _,r in ipairs(FindRemotes("heal")) do pcall(function() r:FireServer(animal) end) end
            end
        end
    end)

    -- ══════════════════
    --   💰 FARM TAB
    -- ══════════════════
    local FP=Pages["Farm"]
    Label(FP,"  COIN FARM",C.Gold)
    Toggle(FP,"💰 Auto Collect Coin","AutoCoin","Auto collect semua coin & money di map",C.Gold)
    InputSlider(FP,"⏱️ Collect Delay",0.1,2,0.3,function(v) Settings.CoinDelay=v end,"s")

    Btn(FP,"💰 Collect All Coins Now",C.AccentDim,function()
        local _,hrp2,_=GetChar(); if not hrp2 then return end
        local coins=FindCoins()
        for _,coin in ipairs(coins) do
            local pos=coin:IsA("Model") and coin:GetPivot().Position or coin.Position
            hrp2.CFrame=CFrame.new(pos+Vector3.new(0,2,0)); task.wait(0.1)
        end
        for _,r in ipairs(FindRemotes("collect")) do pcall(function() r:FireServer() end) end
        for _,r in ipairs(FindRemotes("coin")) do pcall(function() r:FireServer() end) end
    end)

    -- Infinite money hack
    Btn(FP,"💸 Infinite Money (Hack)",Color3.fromRGB(50,150,50),function()
        pcall(function()
            local ls=LocalPlayer:FindFirstChild("leaderstats")
            if ls then
                for _,v in ipairs(ls:GetChildren()) do
                    if v:IsA("IntValue") or v:IsA("NumberValue") then
                        pcall(function() v.Value=999999 end)
                    end
                end
            end
            for _,r in ipairs(FindRemotes("money")) do pcall(function() r:FireServer(999999) end) end
            for _,r in ipairs(FindRemotes("cash")) do pcall(function() r:FireServer(999999) end) end
            for _,r in ipairs(FindRemotes("earn")) do pcall(function() r:FireServer(999999) end) end
        end)
    end)

    -- ══════════════════
    --   🛒 SHOP TAB
    -- ══════════════════
    local SP=Pages["Shop"]
    Label(SP,"  AUTO BUY",C.Purple)

    local shopInfo=New("Frame",{Size=UDim2.new(1,0,0,44),BackgroundColor3=C.Card,BorderSizePixel=0},SP)
    Corner(shopInfo,8); Stroke(shopInfo,C.Border,1)
    New("TextLabel",{Size=UDim2.new(1,-16,1,0),Position=UDim2.new(0,8,0,0),BackgroundTransparency=1,
        Text="🛒 Auto buy item dari shop tanpa butuh coin!\n🎭 Beli role/character (Agent, dll) gratis!",
        TextColor3=C.TextSub,TextXAlignment=Enum.TextXAlignment.Left,TextSize=10,TextWrapped=true,Font=Enum.Font.Gotham},shopInfo)

    Toggle(SP,"🛒 Auto Buy Item","AutoBuy","Auto beli semua item di shop (no coin needed!)",C.Purple)

    Btn(SP,"🎭 Buy All Roles/Characters",C.Purple,function()
        pcall(function()
            for _,r in ipairs(FindRemotes("role")) do pcall(function() r:FireServer() end) end
            for _,r in ipairs(FindRemotes("character")) do pcall(function() r:FireServer() end) end
            for _,r in ipairs(FindRemotes("agent")) do pcall(function() r:FireServer() end) end
            for _,r in ipairs(FindRemotes("class")) do pcall(function() r:FireServer() end) end
            for _,r in ipairs(FindRemotes("unlock")) do pcall(function() r:FireServer() end) end
            -- Proximity prompts role
            for _,obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") then
                    local act=obj.ActionText:lower()
                    if act:find("role") or act:find("agent") or act:find("class") or act:find("character") then
                        pcall(function() fireproximityprompt(obj) end)
                    end
                end
            end
        end)
    end)

    Btn(SP,"🛠️ Buy All Tools/Items",C.AccentDim,function()
        pcall(function()
            for _,r in ipairs(FindRemotes("buy")) do pcall(function() r:FireServer(true) end) end
            for _,r in ipairs(FindRemotes("tool")) do pcall(function() r:FireServer() end) end
            for _,r in ipairs(FindRemotes("item")) do pcall(function() r:FireServer() end) end
            for _,r in ipairs(FindRemotes("equip")) do pcall(function() r:FireServer() end) end
        end)
    end)

    -- ══════════════════
    --   🏃 PLAYER TAB
    -- ══════════════════
    local PP=Pages["Player"]
    Label(PP,"  MOVEMENT",C.Accent)
    Toggle(PP,"✈️ Fly","Fly","Terbang (WASD + Space + Shift)")
    InputSlider(PP,"✈️ Fly Speed",10,200,50,function(v) Settings.FlySpeed=v end,"")
    Toggle(PP,"🚫 NoClip","NoClip","Tembus tembok/objek")
    Toggle(PP,"🦺 God Mode","GodMode","HP selalu penuh",C.Green)
    Toggle(PP,"💤 Anti AFK","AntiAFK","Cegah kick AFK")
    Toggle(PP,"⚡ Speed Hack","SpeedHack","WalkSpeed custom")
    InputSlider(PP,"🏃 Walk Speed",16,300,16,function(v)
        Settings.WalkSpeed=v
        local _,_,hum=GetChar(); if hum and Toggles.SpeedHack then hum.WalkSpeed=v end
    end,"")

    Label(PP,"  TELEPORT",C.Accent)
    -- Player TP
    local tpCard=New("Frame",{Size=UDim2.new(1,0,0,96),BackgroundColor3=C.Card,BorderSizePixel=0},PP); Corner(tpCard,8); Stroke(tpCard,C.Border,1)
    New("TextLabel",{Size=UDim2.new(1,0,0,20),Position=UDim2.new(0,12,0,4),BackgroundTransparency=1,Text="🌀 Teleport to Player",TextColor3=C.Text,TextXAlignment=Enum.TextXAlignment.Left,TextSize=12,Font=Enum.Font.GothamBold},tpCard)
    local tpList=New("ScrollingFrame",{Size=UDim2.new(1,-20,0,48),Position=UDim2.new(0,10,0,26),BackgroundColor3=C.BG3,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=C.Accent,CanvasSize=UDim2.new(0,0,0,0)},tpCard); Corner(tpList,5)
    local tpLL=New("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4)},tpList); New("UIPadding",{PaddingLeft=UDim.new(0,4)},tpList)
    local function RefreshTP()
        for _,c in ipairs(tpList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for _,plr in ipairs(Players:GetPlayers()) do
            if plr~=LocalPlayer then
                local b=New("TextButton",{Size=UDim2.new(0,80,0,42),BackgroundColor3=C.BG3,Text=plr.Name,TextColor3=C.TextSub,TextSize=9,Font=Enum.Font.GothamBold,BorderSizePixel=0},tpList)
                Corner(b,5); Stroke(b,C.Border,1)
                b.MouseButton1Click:Connect(function()
                    if plr.Character then
                        local root=plr.Character:FindFirstChild("HumanoidRootPart")
                        local _,hrp2,_=GetChar()
                        if root and hrp2 then hrp2.CFrame=CFrame.new(root.Position+Vector3.new(3,0,0)) end
                    end
                end)
            end
        end
        tpLL:ApplyLayout(); tpList.CanvasSize=UDim2.new(0,tpLL.AbsoluteContentSize.X+10,0,0)
    end
    RefreshTP()
    Btn(tpCard,"🔄 Refresh",nil,RefreshTP)

    -- TP to Animal
    Btn(PP,"🐾 Teleport to Nearest Animal",C.AccentDim,function()
        local _,hrp2,_=GetChar(); if not hrp2 then return end
        local animals=FindAnimals()
        local nearest,dist=nil,math.huge
        for _,a in ipairs(animals) do
            local root=a.PrimaryPart or a:FindFirstChildOfClass("BasePart")
            if root then
                local d=(root.Position-hrp2.Position).Magnitude
                if d<dist then dist=d; nearest=root end
            end
        end
        if nearest then hrp2.CFrame=CFrame.new(nearest.Position+Vector3.new(0,3,0)) end
    end)

    -- ══════════════════
    --   👁 VISUAL TAB
    -- ══════════════════
    local VP=Pages["Visual"]
    Label(VP,"  ESP",C.Accent)
    Toggle(VP,"👁 Player & Animal ESP","ESP","🔴 Player | 🐾 Animal (pink) realtime",C.Accent)
    Label(VP,"  PERFORMANCE",C.Accent)
    Toggle(VP,"🚀 Boost FPS","BoostFPS","Matikan partikel & efek berat")
    Btn(VP,"☀️ Full Bright",C.AccentDim,function()
        local L=game:GetService("Lighting"); L.Brightness=10; L.ClockTime=14; L.FogEnd=1e6; L.GlobalShadows=false
    end)
    Btn(VP,"🌙 Reset Lighting",nil,function()
        local L=game:GetService("Lighting"); L.Brightness=1; L.ClockTime=14; L.FogEnd=100000; L.GlobalShadows=true
    end)

    -- ══════════════════
    --   ⚙ SETTINGS TAB
    -- ══════════════════
    local SETP=Pages["Settings"]
    Label(SETP,"  SERVER",C.Accent)
    Btn(SETP,"🔄 Rejoin Server",C.AccentDim,function()
        game:GetService("TeleportService"):Teleport(game.PlaceId,LocalPlayer)
    end)
    Btn(SETP,"🌐 Server Hop",C.AccentDim,function()
        pcall(function()
            local data=game:GetService("HttpService"):JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"))
            local servers={}
            for _,s in ipairs(data.data) do if s.playing<s.maxPlayers then table.insert(servers,s.id) end end
            if #servers>0 then game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId,servers[math.random(1,#servers)],LocalPlayer) end
        end)
    end)
    Label(SETP,"  ABOUT",C.Accent)
    local about=New("Frame",{Size=UDim2.new(1,0,0,76),BackgroundColor3=C.Card,BorderSizePixel=0},SETP)
    Corner(about,8); Stroke(about,C.Accent,1)
    New("Frame",{Size=UDim2.new(0,3,1,0),BackgroundColor3=C.Accent,BorderSizePixel=0},about)
    New("TextLabel",{Size=UDim2.new(1,-20,1,0),Position=UDim2.new(0,14,0,0),BackgroundTransparency=1,
        Text="🏥  H4ll0 W0rld Hub | Animal Hospital  v1.0\nGame   : Animal Hospital\nStatus : Keyless ✅\nDiscord: discord.gg/xCV9Tf4y5N",
        TextColor3=C.TextSub,TextXAlignment=Enum.TextXAlignment.Left,TextSize=10,TextWrapped=true,Font=Enum.Font.Gotham},about)

    local stopBtn=New("TextButton",{Size=UDim2.new(1,0,0,36),BackgroundColor3=C.Accent,Text="⛔  Stop All Features",TextColor3=Color3.fromRGB(255,200,200),TextSize=12,Font=Enum.Font.GothamBold,BorderSizePixel=0},SETP); Corner(stopBtn,8)
    stopBtn.MouseButton1Click:Connect(function()
        StopAll(); ClearESP()
        for k in pairs(Toggles) do Toggles[k]=false end
        stopBtn.Text="✅ All Stopped"; task.wait(2); stopBtn.Text="⛔  Stop All Features"
    end)

    SetTab("Hospital")
end

-- ═══════════════════════════
--      LOADING SEQUENCE
-- ═══════════════════════════
task.spawn(function()
    LoadStep("🏥 Initializing Hospital...", 0.15)
    LoadStep("🐾 Loading animal data...",   0.35)
    LoadStep("💉 Setting up heal system...",0.55)
    LoadStep("💰 Loading coin farm...",     0.72)
    LoadStep("🛒 Setting up shop...",       0.88)
    LoadStep("✅ Ready!",                    1.00)
    BuildMain()
end)
