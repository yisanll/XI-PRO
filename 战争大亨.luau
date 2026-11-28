local function loadAero()
    if type(readfile) == "function" then
        local ok, cached = pcall(function()
            return readfile("Aero_ui.lua")
        end)
        if ok and type(cached) == "string" and #cached > 1000 then
            local chunk = loadstring(cached)
            if chunk then
                local ok2, ui = pcall(chunk)
                if ok2 and type(ui) == "table" then
                    return ui
                end
            end
        end
    end
    local ok, remote = pcall(function()
        return game:HttpGet("https://raw.githubusercontent.com/Yisan886/Aero/refs/heads/main/ui.lua.txt")
    end)
    if ok and type(remote) == "string" and #remote > 1000 then
        local chunk = loadstring(remote)
        if chunk then
            local ok2, ui = pcall(chunk)
            if ok2 and type(ui) == "table" then
                return ui
            end
        end
    end
    return nil
end

local WindUI = loadAero()
if type(WindUI) ~= "table" then
    return
end

local THEME_NAME = "Xi Pro"

WindUI:AddTheme({
    Name = THEME_NAME,
    Accent = Color3.fromHex("#FFFFFF"),
    Background = Color3.fromHex("#FFFFFF"),
    Dialog = Color3.fromHex("#FFFFFF"),
    Outline = Color3.fromHex("#E4E4E7"),
    Text = Color3.fromHex("#18181B"),
    Placeholder = Color3.fromHex("#71717A"),
    Button = Color3.fromHex("#E4E4E7"),
    Icon = Color3.fromHex("#52525B"),
    Toggle = Color3.fromHex("#3F3F46"),
    ToggleBar = Color3.fromHex("#FFFFFF"),
    Checkbox = Color3.fromHex("#3F3F46"),
    CheckboxIcon = Color3.fromHex("#FFFFFF"),
    Slider = Color3.fromHex("#3F3F46"),
    SliderThumb = Color3.fromHex("#FFFFFF"),
})

local BACKGROUND_IMAGE = ""
if type(getcustomasset) == "function" then
    local okPath, path = pcall(getcustomasset, "XiProBg.png")
    if okPath and type(path) == "string" then
        BACKGROUND_IMAGE = path
    end
end

local Window = WindUI:CreateWindow({
    Title = "Xi Pro",
    Folder = "XiPro",
    SideBarWidth = 180,
    Background = BACKGROUND_IMAGE,
    BackgroundImageTransparency = 0.12,
    Theme = THEME_NAME,
    OpenButton = {
        Title = "打开脚本",
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 3,
        Enabled = true,
        Draggable = true,
        OnlyMobile = false,
        Scale = 0.9,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex("3F3F46")),
            ColorSequenceKeypoint.new(1, Color3.fromHex("71717A")),
        }),
    },
    Topbar = {
        Height = 44,
        ButtonsType = "Mac",
    },
})

Window:Tag({
    Title = "V1.03",
    Color = Color3.fromHex("00CED1"),
    Radius = 2,
})

Window:Tag({
    Title = "Yisan",
    Icon = "crown",
    Color = Color3.fromHex("FFD700"),
    Radius = 2,
})

local COLOR_SCHEMES = {
    ["Xi Pro"] = {
        ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex("E4E4E7")),
            ColorSequenceKeypoint.new(0.3, Color3.fromHex("A1A1AA")),
            ColorSequenceKeypoint.new(0.6, Color3.fromHex("52525B")),
            ColorSequenceKeypoint.new(1, Color3.fromHex("18181B")),
        }),
        "waves",
    },
}

local animationSpeed = 5

local function createRainbowBorder(window, colorScheme)
    local mainFrame = window.UIElements.Main
    if not mainFrame then return nil end
    local existingStroke = mainFrame:FindFirstChild("RainbowStroke")
    if existingStroke then existingStroke:Destroy() end
    if not mainFrame:FindFirstChildOfClass("UICorner") then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 16)
        corner.Parent = mainFrame
    end
    local rainbowStroke = Instance.new("UIStroke")
    rainbowStroke.Name = "RainbowStroke"
    rainbowStroke.Thickness = 1.5
    rainbowStroke.Transparency = 0.15
    rainbowStroke.Color = Color3.new(1, 1, 1)
    rainbowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rainbowStroke.LineJoinMode = Enum.LineJoinMode.Round
    rainbowStroke.Parent = mainFrame
    local glowEffect = Instance.new("UIGradient")
    glowEffect.Name = "GlowEffect"
    local schemeData = COLOR_SCHEMES[colorScheme or "Xi Pro"]
    glowEffect.Color = schemeData and schemeData[1] or COLOR_SCHEMES["Xi Pro"][1]
    glowEffect.Rotation = 0
    glowEffect.Parent = rainbowStroke
    local outerGlow = Instance.new("UIStroke")
    outerGlow.Name = "OuterGlow"
    outerGlow.Thickness = 8
    outerGlow.Transparency = 0.85
    outerGlow.Color = Color3.fromHex("A1A1AA")
    outerGlow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    outerGlow.Parent = mainFrame
    return rainbowStroke
end

local function startBorderAnimation(window, speed)
    local mainFrame = window.UIElements.Main
    if not mainFrame then return nil end
    local rainbowStroke = mainFrame:FindFirstChild("RainbowStroke")
    if not rainbowStroke then return nil end
    local glowEffect = rainbowStroke:FindFirstChild("GlowEffect")
    if not glowEffect then return nil end
    return game:GetService("RunService").Heartbeat:Connect(function()
        if not rainbowStroke or rainbowStroke.Parent == nil then return end
        glowEffect.Rotation = (tick() * speed * 10) % 360
    end)
end

local rainbowStroke = createRainbowBorder(Window, "Xi Pro")
if rainbowStroke then
    startBorderAnimation(Window, animationSpeed)
end

local Lighting = game:GetService("Lighting")
local TweenServiceBlur = game:GetService("TweenService")

local blur = Lighting:FindFirstChildOfClass("BlurEffect")
if not blur then
    blur = Instance.new("BlurEffect")
    blur.Size = 0
    blur.Parent = Lighting
end

task.spawn(function()
    local wasOpen = false
    while true do
        task.wait(0.1)
        local mainFrame = Window.UIElements and Window.UIElements.Main
        local isOpen = mainFrame and mainFrame.Visible or false
        if isOpen ~= wasOpen then
            wasOpen = isOpen
            TweenServiceBlur:Create(blur, TweenInfo.new(0.3), {
                Size = isOpen and 20 or 0
            }):Play()
        end
    end
end)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UIS = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

getgenv().YisanConfig = getgenv().YisanConfig or {
    AutoCrateSpeed = 50,
    FlyVehicleSpeed = 50,
    TargetFOV = 70,
    FOVLoop = nil,
    fly = false,
    FlyLoop = nil,
    walken = false,
    WalkConnection = nil,
    WalkLoop = nil,
    fastprox = nil,
    noclipConnection = nil,
    bulletTrackEnabled = false,
    bulletTrackTarget = "Head",
    SelectedTarget = nil,
    bulletTrackWhitelist = {},
    C_NPlayers = {},
    GunAuraEnabled = false,
    bypassDmg = false,
    AutoGetRPG = false,
    AutoKill = false,
    TurretKill = false,
    modWeapons = false,
    Yisanbox_ESP = false,
    Yisanname_ESP = false,
    Yisandis_ESP = false,
    Yisanhp_ESP = false,
    AutoCrateEnabled = false,
    AutoCollectMoney = false,
    AutoRebirth = false,
    AutoHoop = false,
    AutoBuy = false,
    autoRevive = false,
    block_Yisan = false,
    BlockCRAMHits = false,
    GlobalPlayerList = {},
    FlyGui = nil,
    KillCamSkipEnabled = false,
    explosionConnection1 = nil,
    explosionConnection2 = nil
}
local Config = getgenv().YisanConfig
local Invis_Enabled, Invis_Track, Invis_SavedCF = false, nil, nil
local Invis_Anim = Instance.new("Animation")
Invis_Anim.AnimationId = "rbxassetid://282574440"

local LF = {
    Enabled = false, SpinSpeed = 100, TimePosRatio = 0.5,
    Track1 = nil, Track2 = nil, Angle = 0,
    Anim1 = Instance.new("Animation"),
    Anim2 = Instance.new("Animation"),
    LastFFlagTime = 0,
}
LF.Anim1.AnimationId = "rbxassetid://215384594"
LF.Anim2.AnimationId = "rbxassetid://68339848"

local function DoLuanFeiLogic()
    if not LF.Enabled or Invis_Enabled then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local animator = hum:FindFirstChildOfClass("Animator") or hum
    if not LF.Track1 then
        pcall(function()
            LF.Track1 = animator:LoadAnimation(LF.Anim1)
            LF.Track1.Priority = Enum.AnimationPriority.Action4
        end)
    end
    if not LF.Track2 then
        pcall(function()
            LF.Track2 = animator:LoadAnimation(LF.Anim2)
            LF.Track2.Priority = Enum.AnimationPriority.Action4
            LF.Track2.Looped = true
        end)
    end
    if LF.Track1 then
        pcall(function()
            if not LF.Track1.IsPlaying then LF.Track1:Play() end
            LF.Track1:AdjustSpeed(0)
            LF.Track1.TimePosition = (LF.Track1.Length > 0 and LF.TimePosRatio * LF.Track1.Length) or LF.TimePosRatio
        end)
    end
    if LF.Track2 then
        pcall(function()
            if not LF.Track2.IsPlaying then LF.Track2:Play() end
            LF.Track2:AdjustSpeed(1)
        end)
    end
    LF.Angle += LF.SpinSpeed
end

local function ApplySpoofs()
    local now = tick()
    if LF.Enabled and now - LF.LastFFlagTime >= 1 then
        LF.LastFFlagTime = now
        pcall(setfflag, "S2PhysicsSenderRate", "99999999")
    end
    DoLuanFeiLogic()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local spoofed = false
    local realCF = hrp.CFrame
    local newCF = realCF
    if LF.Enabled and not Invis_Enabled then
        local smoothRotation = CFrame.Angles(
            math.rad(LF.Angle),
            math.rad(LF.Angle * 1.5),
            math.rad(LF.Angle * 0.8)
        )
        newCF = newCF * smoothRotation
        spoofed = true
    end
    if spoofed then
        hrp.CFrame = newCF
        RunService:BindToRenderStep("RestoreSpoofCFrame", 199, function()
            if char and hrp and hrp.Parent then hrp.CFrame = realCF end
            RunService:UnbindFromRenderStep("RestoreSpoofCFrame")
        end)
    end
end

local function DoInvisible()
    if not Invis_Enabled or LF.Enabled then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (hrp and hum and hum.Health > 0) then return end
    if not Invis_Track then
        local anim = hum:FindFirstChildOfClass("Animator") or hum
        pcall(function()
            Invis_Track = anim:LoadAnimation(Invis_Anim)
            Invis_Track.Priority = Enum.AnimationPriority.Action
        end)
    end
    if Invis_Track then
        pcall(function()
            if not Invis_Track.IsPlaying then Invis_Track:Play() end
            Invis_Track:AdjustSpeed(0)
            Invis_Track.TimePosition = 0.3
        end)
    end
    Invis_SavedCF = hrp.CFrame
    hrp.CFrame = Invis_SavedCF + Vector3.new(0, -2, 0)
end

RunService:BindToRenderStep("InvisFix", 199, function()
    if not Invis_Enabled or LF.Enabled then
        Invis_SavedCF = nil
        return
    end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp and Invis_SavedCF then hrp.CFrame = Invis_SavedCF; Invis_SavedCF = nil end
    if Invis_Track then pcall(function() Invis_Track:Stop() end) end
    if char then
        for _, p in ipairs(char:GetChildren()) do
            if p:IsA("BasePart") and (p.Name=="Head" or p.Name=="Torso" or p.Name:match("Arm") or p.Name:match("Leg")) then
                if p.Transparency ~= 0.5 then p.Transparency = 0.5 end
            end
        end
    end
end)

RunService:BindToRenderStep("LuanFeiAnimFix", 199, function()
    if LF.Enabled and not Invis_Enabled then
        if LF.Track1 then pcall(function() LF.Track1:Stop(0) end) end
        if LF.Track2 then pcall(function() LF.Track2:Stop(0) end) end
    end
end)

RunService.Heartbeat:Connect(function()
    ApplySpoofs()
    DoInvisible()
end)

local function isOwnVehicle(hitPart)
    if not hitPart then return false end
    local vehicleWorkspace = workspace:FindFirstChild("Game Systems") and workspace["Game Systems"]:FindFirstChild("Helicopter Workspace")
    if vehicleWorkspace and hitPart:IsDescendantOf(vehicleWorkspace) then
        return true
    end
    return false
end

local UnifiedOldNamecall
UnifiedOldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    if method == "FireServer" then
        if Config.block_Yisan and tostring(self) == "FDMG" then
            return nil
        end
        if Config.BlockCRAMHits and tostring(self) == "RegisterTurretHit" then
            local turretPart = args[1]
            local hitData = args[4]
            local hitPart = hitData and hitData["hitPart"]
            if turretPart and tostring(turretPart):find("CRAM") and isOwnVehicle(hitPart) then
                return nil
            end
        end
    end
    if method == "Raycast" and not checkcaller() then
        if Config.bulletTrackEnabled and Config.SelectedTarget then
            local origin = args[1]
            if typeof(origin) == "Vector3" then
                return {
                    Instance = Config.SelectedTarget,
                    Position = Config.SelectedTarget.Position,
                    Normal = (origin - Config.SelectedTarget.Position).Unit,
                    Material = Enum.Material.Plastic,
                    Distance = (Config.SelectedTarget.Position - origin).Magnitude
                }
            end
        end
    end
    return UnifiedOldNamecall(self, ...)
end)

local function UpdateGlobalPlayerList()
    local list = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(list, player.Name)
        end
    end
    Config.GlobalPlayerList = list
end

Players.PlayerAdded:Connect(UpdateGlobalPlayerList)
Players.PlayerRemoving:Connect(function(player)
    UpdateGlobalPlayerList()
    local eIndex = table.find(Config.bulletTrackWhitelist, player.Name)
    if eIndex then table.remove(Config.bulletTrackWhitelist, eIndex) end
    local fIndex = table.find(Config.C_NPlayers, player.Name)
    if fIndex then table.remove(Config.C_NPlayers, fIndex) end
end)
UpdateGlobalPlayerList()

local SilkscreenFont = Font.new("rbxassetid://12187371840")
local _YisanESP = {Rate_Active = 1/12, Rate_Idle = 1, ContentRate = 1/14, StrokeThickness = 0.8, DistOffset = Vector3.new(0, -5.5, 0), NameOffset = Vector3.new(0, 5, 0), VelocityThreshold = 0.5}
local LastVisualUpdate, LastContentUpdate = 0, 0
local BoxESP = {Boxes = {}, Conn = {} }
local espSets = { outline = true,  inline = true,  outCol = Color3.fromRGB(255,255,255),  inCol = Color3.fromRGB(0,0,0),  outAlpha = 0.5,  inAlpha = 0.2,  outSize = 0.1,  inSize = 0.05 }
local bodyParts = {
    "Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg",
    "UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","LeftHand",
    "RightUpperArm","RightLowerArm","RightHand",
    "LeftUpperLeg","LeftLowerLeg","LeftFoot",
    "RightUpperLeg","RightLowerLeg","RightFoot",
}

local function clearBoxes(p)
    if BoxESP.Boxes[p] then
        for _,b in pairs(BoxESP.Boxes[p]) do b:Destroy() end
        BoxESP.Boxes[p] = nil
    end
end

local function createAdorn(class, part, name, z, color, alpha, size)
    local a = Instance.new(class)
    a.Name = name; a.Adornee = part; a.AlwaysOnTop = true; a.ZIndex = z; a.Color3 = color; a.Transparency = alpha;
    local success, _ = pcall(function() a.Parent = CoreGui end)
    if not success then a.Parent = LocalPlayer:WaitForChild("PlayerGui") end
    if class == "BoxHandleAdornment" then
        a.Size = size
    else
        a.Height = size.Y; a.Radius = size.X; a.CFrame = CFrame.Angles(math.rad(90),0,0)
    end
    return a
end

local function Yisanprbox(p)
    clearBoxes(p)
    if not p or not Config.Yisanbox_ESP then return end
    local char = p.Character
    if p == LocalPlayer then return end
    if not char or not char:FindFirstChildOfClass("Humanoid") then return end
    BoxESP.Boxes[p] = {}
    for _, pn in pairs(bodyParts) do
        local obj = char:FindFirstChild(pn)
        if obj and obj:IsA("BasePart") then
            if obj.Name == "Head" then
                local s = (obj.Size.X/2) * 0.6
                if espSets.outline then table.insert(BoxESP.Boxes[p], createAdorn("CylinderHandleAdornment",obj,"out",-1,espSets.outCol,espSets.outAlpha,Vector2.new(s+espSets.outSize,obj.Size.Z+espSets.outSize))) end
                if espSets.inline  then table.insert(BoxESP.Boxes[p], createAdorn("CylinderHandleAdornment",obj,"in", 1,espSets.inCol, espSets.inAlpha, Vector2.new(s+espSets.inSize, obj.Size.Z+espSets.inSize)))  end
            else
                if espSets.outline then table.insert(BoxESP.Boxes[p], createAdorn("BoxHandleAdornment",obj,"out",-1,espSets.outCol,espSets.outAlpha,obj.Size+Vector3.new(espSets.outSize,espSets.outSize,espSets.outSize))) end
                if espSets.inline  then table.insert(BoxESP.Boxes[p], createAdorn("BoxHandleAdornment",obj,"in", 1,espSets.inCol, espSets.inAlpha, obj.Size+Vector3.new(espSets.inSize, espSets.inSize, espSets.inSize)))  end
            end
        end
    end
end

local function GetCustomTag(char, tagName)
    local tag = char:FindFirstChild(tagName)
    if not tag then
        local head = char:FindFirstChild("Head")
        local root = char:FindFirstChild("HumanoidRootPart")
        local adorn = head or root
        if not adorn then return nil end
        tag = Instance.new("BillboardGui")
        tag.Name = tagName; tag.AlwaysOnTop = true; tag.Size = UDim2.new(0, 200, 0, 36)
        tag.StudsOffset = Vector3.new(0, 0.6, 0)
        local nameL = Instance.new("TextLabel"); nameL.Name = "L"; nameL.BackgroundTransparency = 1
        nameL.Size = UDim2.new(1, 0, 0.5, 0); nameL.Position = UDim2.new(0, 0, 0, 0)
        nameL.TextColor3 = Color3.new(1,1,1); nameL.FontFace = SilkscreenFont; nameL.TextSize = 7
        local s1 = Instance.new("UIStroke"); s1.Thickness = _YisanESP.StrokeThickness; s1.Color = Color3.new(0,0,0); s1.Parent = nameL
        nameL.Parent = tag
        local distL = Instance.new("TextLabel"); distL.Name = "DL"; distL.BackgroundTransparency = 1
        distL.Size = UDim2.new(1, 0, 0.5, 0); distL.Position = UDim2.new(0, 0, 0.5, 0)
        distL.TextColor3 = Color3.fromRGB(200, 200, 200); distL.FontFace = SilkscreenFont; distL.TextSize = 7
        local s2 = Instance.new("UIStroke"); s2.Thickness = _YisanESP.StrokeThickness; s2.Color = Color3.new(0,0,0); s2.Parent = distL
        distL.Parent = tag
        local hpTag = Instance.new("BillboardGui")
        hpTag.Name = "Yisan_HP"; hpTag.AlwaysOnTop = true; hpTag.Size = UDim2.new(0, 60, 0, 20)
        hpTag.StudsOffset = Vector3.new(-2.5, 0, 0)
        local hpL = Instance.new("TextLabel"); hpL.Name = "L"; hpL.BackgroundTransparency = 1; hpL.Size = UDim2.new(1,0,1,0)
        hpL.TextColor3 = Color3.new(1,1,1); hpL.FontFace = SilkscreenFont; hpL.TextSize = 7
        local sHP = Instance.new("UIStroke"); sHP.Thickness = _YisanESP.StrokeThickness; sHP.Color = Color3.new(0,0,0); sHP.Parent = hpL
        hpL.Parent = hpTag; hpTag.Parent = char; hpTag.Adornee = root
        tag.Parent = char; tag.Adornee = adorn
    end
    return tag
end

RunService.Heartbeat:Connect(function()
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local now = tick()
    if now - LastVisualUpdate >= ((myRoot.Velocity.Magnitude > _YisanESP.VelocityThreshold) and _YisanESP.Rate_Active or _YisanESP.Rate_Idle) then
        LastVisualUpdate = now
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local char = player.Character
                local hum = char:FindFirstChildOfClass("Humanoid")
                local alive = hum and hum.Health > 0
                local tag = GetCustomTag(char, "Yisan_Name")
                if tag then
                    local showName = Config.Yisanname_ESP and alive
                    local showDist = Config.Yisandis_ESP and alive
                    tag.Enabled = (showName or showDist)
                    if tag:FindFirstChild("L") then tag.L.Visible = showName end
                    if tag:FindFirstChild("DL") then tag.DL.Visible = showDist end
                end
                local hpTag = char:FindFirstChild("Yisan_HP")
                if hpTag then
                    local scaledHP = hum and math.ceil(hum.Health * (100/115)) or 0
                    local showHP = Config.Yisanhp_ESP and alive and scaledHP < 100
                    hpTag.Enabled = showHP
                    if showHP and hpTag:FindFirstChild("L") then hpTag.L.Text = tostring(scaledHP) end
                end
            end
        end
    end
    if now - LastContentUpdate >= _YisanESP.ContentRate then
        LastContentUpdate = now
        local myPos = myRoot.Position
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local char = player.Character
                local tag = char:FindFirstChild("Yisan_Name")
                if tag and tag.Enabled then
                    if tag.L.Visible then tag.L.Text = player.Name end
                    if tag.DL.Visible then
                        local tr = char:FindFirstChild("HumanoidRootPart")
                        if tr then tag.DL.Text = math.floor((myPos - tr.Position).Magnitude).."M" end
                    end
                end
            end
        end
    end
end)

local function onPlayerAdded(p)
    if p == LocalPlayer then return end
    BoxESP.Conn[p] = p.CharacterAdded:Connect(function()
        task.wait(0.5)
        if Config.Yisanbox_ESP then Yisanprbox(p) end
    end)
    if p.Character then Yisanprbox(p) end
end
for _, p in pairs(Players:GetPlayers()) do onPlayerAdded(p) end
BoxESP.Conn.M = Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(p)
    clearBoxes(p)
    if BoxESP.Conn[p] then BoxESP.Conn[p]:Disconnect(); BoxESP.Conn[p] = nil end
end)

local AuraEnabled = false
local AuraColor = Color3.fromRGB(129, 47, 47)
local HatEnabled = false
local HatSettings = {
    hatColor = Color3.fromRGB(27, 36, 121), lightColor = Color3.fromRGB(199, 161, 161),
    lightBrightness = 0, lightRange = 12, scale = Vector3.new(1.7, 1.1, 1.7),
}
local Chamsopen = false
local ChamsColor = Color3.fromRGB(255, 255, 255)
local ChamsMaterial = Enum.Material.ForceField
local OriginalProperties = {}

local function ApplyChams(character)
    if not character then return end
    for _, v in pairs(character:GetDescendants()) do
        if v:IsA("BasePart") then
            if not OriginalProperties[v] then OriginalProperties[v] = { Color = v.Color, Material = v.Material } end
            if Chamsopen then
                v.Material = ChamsMaterial
                v.Color = ChamsColor
            else
                local orig = OriginalProperties[v]
                if orig then v.Color = orig.Color; v.Material = orig.Material end
            end
        end
    end
end

local TailRingopen = false
local TailRingAttachment, TailRingEmitter, TailRingEmitterInner, TailRingSpinConnection, TailRingPart, TailRingPartInner, TailRingPartGhost, TailCore, TailGodBillboard, TailOrbitA, TailOrbitB
local TailGodParts, TailGodTrailParts = {}, {}

local function AttachAuraSafe(character)
    local torso = character and (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
    if not torso then return end
    for _, child in ipairs(torso:GetChildren()) do if child.Name == "AuraSafe" then child:Destroy() end end
    local container = Instance.new("Folder")
    container.Name = "AuraSafe"; container.Parent = torso
    local pointLight = Instance.new("PointLight")
    pointLight.Range = 5; pointLight.Brightness = 3; pointLight.Color = AuraColor; pointLight.Enabled = true; pointLight.Shadows = false; pointLight.Parent = container
    local glowAttach = Instance.new("Attachment")
    glowAttach.Name = "Glow"; glowAttach.CFrame = CFrame.new(0, 0, 0); glowAttach.Parent = container
    local particleGlow = Instance.new("ParticleEmitter")
    particleGlow.Acceleration = Vector3.new(0, 0, 0); particleGlow.Brightness = 1; particleGlow.Color = ColorSequence.new(AuraColor); particleGlow.Drag = 0; particleGlow.EmissionDirection = Enum.NormalId.Back; particleGlow.Enabled = true; particleGlow.FlipbookFramerate = NumberRange.new(1, 1); particleGlow.FlipbookLayout = Enum.ParticleFlipbookLayout.None; particleGlow.FlipbookMode = Enum.ParticleFlipbookMode.OneShot; particleGlow.Lifetime = NumberRange.new(1, 1); particleGlow.LightEmission = 1; particleGlow.LightInfluence = 1; particleGlow.LockedToPart = true; particleGlow.Orientation = Enum.ParticleOrientation.FacingCamera; particleGlow.Rate = 4; particleGlow.RotSpeed = NumberRange.new(0, 0); particleGlow.Rotation = NumberRange.new(0, 0); particleGlow.Shape = Enum.ParticleEmitterShape.Box; particleGlow.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward; particleGlow.ShapePartial = 1; particleGlow.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
    particleGlow.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 4.25), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 3.375)})
    particleGlow.Speed = NumberRange.new(0.001, 0.001); particleGlow.SpreadAngle = Vector2.new(0, 0); particleGlow.Squash = NumberSequence.new(0, 0); particleGlow.Texture = "rbxassetid://1075864321"; particleGlow.TimeScale = 1; particleGlow.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)}); particleGlow.VelocityInheritance = 0; particleGlow.WindAffectsDrag = false; particleGlow.ZOffset = -1; particleGlow.Parent = glowAttach
    local attach2Upper = Instance.new("Attachment")
    attach2Upper.Name = "2"; attach2Upper.CFrame = CFrame.new(0, 2.125, 0); attach2Upper.Parent = container
    local attach2Lower = Instance.new("Attachment")
    attach2Lower.Name = "2"; attach2Lower.CFrame = CFrame.new(0, -3, 0); attach2Lower.Parent = container
    local function makeBeam(tex, width, texLen, texSpeed)
        local b = Instance.new("Beam")
        b.Attachment0 = attach2Lower; b.Attachment1 = attach2Upper; b.Brightness = 1; b.Color = ColorSequence.new(AuraColor); b.CurveSize0 = 0; b.CurveSize1 = 0; b.Enabled = true; b.FaceCamera = true; b.LightEmission = 1; b.LightInfluence = 1; b.Segments = 10; b.Texture = tex; b.TextureLength = texLen; b.TextureMode = Enum.TextureMode.Stretch; b.TextureSpeed = texSpeed; b.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)}); b.Width0 = width; b.Width1 = width; b.ZOffset = 1; b.Parent = container
    end
    makeBeam("rbxassetid://7673945506", 6, 0.3, 2)
    makeBeam("http://www.roblox.com/asset/?id=6045867277", 5, 0.1, 1)
    makeBeam("rbxassetid://1849531275", 6, 0.1, 1)
    local topSymbolAttach = Instance.new("Attachment")
    topSymbolAttach.Name = "1TopSymbol"; topSymbolAttach.CFrame = CFrame.new(0, 5.75001049, 1) * CFrame.fromMatrix(Vector3.zero, Vector3.new(0, 0, -1), Vector3.new(-1, 0, 0), Vector3.new(0, 1, 0)); topSymbolAttach.Parent = container
    local bottomSymbolAttach = Instance.new("Attachment")
    bottomSymbolAttach.Name = "1BottomSymbol"; bottomSymbolAttach.CFrame = CFrame.new(0, -1.24998808, 1) * CFrame.fromMatrix(Vector3.zero, Vector3.new(0, 0, -1), Vector3.new(-1, 0, 0), Vector3.new(0, 1, 0)); bottomSymbolAttach.Parent = container
    local beamSymbol = Instance.new("Beam")
    beamSymbol.Attachment0 = topSymbolAttach; beamSymbol.Attachment1 = bottomSymbolAttach; beamSymbol.Brightness = 1; beamSymbol.Color = ColorSequence.new(AuraColor); beamSymbol.CurveSize0 = 0.5; beamSymbol.CurveSize1 = 0.5; beamSymbol.Enabled = true; beamSymbol.FaceCamera = false; beamSymbol.LightEmission = 1; beamSymbol.LightInfluence = 1; beamSymbol.Segments = 100; beamSymbol.Texture = "rbxassetid://8285797183"; beamSymbol.TextureLength = 1; beamSymbol.TextureMode = Enum.TextureMode.Stretch; beamSymbol.TextureSpeed = 0; beamSymbol.Transparency = NumberSequence.new(0, 0); beamSymbol.Width0 = 7; beamSymbol.Width1 = 7; beamSymbol.ZOffset = 0; beamSymbol.Parent = container
end

local function RemoveAuraSafe(character)
    local torso = character and (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
    if not torso then return end
    local aura = torso:FindFirstChild("AuraSafe")
    if aura then aura:Destroy() end
end

local function CreateHat(character)
    local head = character and character:FindFirstChild("Head")
    if not head then return end
    local old = character:FindFirstChild("ChinaHat")
    if old then old:Destroy() end
    local cone = Instance.new("Part")
    cone.Name = "ChinaHat"; cone.Size = Vector3.new(1, 1, 1); cone.Material = Enum.Material.Neon; cone.Transparency = 0.2; cone.Anchored = false; cone.CanCollide = false; cone.Color = HatSettings.hatColor
    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.FileMesh; mesh.MeshId = "rbxassetid://1033714"; mesh.Scale = HatSettings.scale; mesh.Parent = cone
    local weld = Instance.new("Weld")
    weld.Part0 = head; weld.Part1 = cone; weld.C0 = CFrame.new(0, 0.9, 0); weld.Parent = cone
    local light = Instance.new("PointLight")
    light.Color = HatSettings.lightColor; light.Brightness = HatSettings.lightBrightness; light.Range = HatSettings.lightRange; light.Shadows = true; light.Parent = cone
    cone.Parent = character
end

local function RemoveTailRing(character)
    if TailRingSpinConnection then TailRingSpinConnection:Disconnect(); TailRingSpinConnection = nil end
    local root = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso"))
    if root then
        local trailFolder = root:FindFirstChild("Yisan")
        if trailFolder then trailFolder:Destroy() end
    end
    TailRingAttachment = nil; TailRingEmitter = nil; TailRingEmitterInner = nil
    if TailRingPart then TailRingPart:Destroy(); TailRingPart = nil end
    if TailRingPartInner then TailRingPartInner:Destroy(); TailRingPartInner = nil end
    if TailRingPartGhost then TailRingPartGhost:Destroy(); TailRingPartGhost = nil end
    if TailCore then TailCore:Destroy(); TailCore = nil end
    if TailGodBillboard then TailGodBillboard:Destroy(); TailGodBillboard = nil end
    if TailOrbitA then TailOrbitA:Destroy(); TailOrbitA = nil end
    if TailOrbitB then TailOrbitB:Destroy(); TailOrbitB = nil end
    for _, p in ipairs(TailGodParts) do if p and p.Parent then p:Destroy() end end
    TailGodParts = {}
    for _, p in ipairs(TailGodTrailParts) do if p and p.Parent then p:Destroy() end end
    TailGodTrailParts = {}
end

local function CreateTailRing(character)
    local root = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso"))
    if not root then return end
    RemoveTailRing(character)
    local trailFolder = Instance.new("Folder")
    trailFolder.Name = "Yisan"; trailFolder.Parent = root
    local attLeft = Instance.new("Attachment")
    attLeft.Name = "TrailLeft"; attLeft.Position = Vector3.new(-0.7, -1.25, 1.05); attLeft.Parent = root
    local attRight = Instance.new("Attachment")
    attRight.Name = "TrailRight"; attRight.Position = Vector3.new(0.7, -1.25, 1.05); attRight.Parent = root
    local trailOuter = Instance.new("Trail")
    trailOuter.Name = "GodTrailOuter"; trailOuter.Attachment0 = attLeft; trailOuter.Attachment1 = attRight; trailOuter.Enabled = true; trailOuter.Lifetime = 0.85; trailOuter.MinLength = 0.02; trailOuter.LightEmission = 0.18; trailOuter.LightInfluence = 0; trailOuter.FaceCamera = true
    trailOuter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(0.4, 0.62), NumberSequenceKeypoint.new(1, 1)})
    trailOuter.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(72, 36, 36)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 62, 62)), ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 90, 90))})
    trailOuter.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.95), NumberSequenceKeypoint.new(0.4, 0.7), NumberSequenceKeypoint.new(1, 0)})
    trailOuter.Parent = trailFolder
    local trailInner = Instance.new("Trail")
    trailInner.Name = "GodTrailInner"; trailInner.Attachment0 = attLeft; trailInner.Attachment1 = attRight; trailInner.Enabled = true; trailInner.Lifetime = 0.55; trailInner.MinLength = 0.01; trailInner.LightEmission = 0.08; trailInner.LightInfluence = 0; trailInner.FaceCamera = true
    trailInner.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.3, 0.72), NumberSequenceKeypoint.new(1, 1)})
    trailInner.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(170, 125, 125)), ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 80, 80))})
    trailInner.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.5, 0.16), NumberSequenceKeypoint.new(1, 0)})
    trailInner.Parent = trailFolder
    TailRingAttachment = trailFolder
end

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if AuraEnabled then AttachAuraSafe(char) end
    if HatEnabled then CreateHat(char) end
    if Chamsopen then ApplyChams(char) end
    if TailRingopen then CreateTailRing(char) end
end)

local Positions = {
    ["Alpha"] = CFrame.new(-1197, 65, -4790), ["Bravo"] = CFrame.new(-220, 65, -4919), ["Charlie"] = CFrame.new(797, 65, -4740),
    ["Delta"] = CFrame.new(2044, 65, -3984), ["Echo"] = CFrame.new(2742, 65, -3031), ["Foxtrot"] = CFrame.new(3045, 65, -1788),
    ["Golf"] = CFrame.new(3376, 65, -562), ["Hotel"] = CFrame.new(3290, 65, 587), ["Juliet"] = CFrame.new(2955, 65, 1804),
    ["Kilo"] = CFrame.new(2569, 65, 2926), ["Lima"] = CFrame.new(989, 65, 3419), ["Omega"] = CFrame.new(-319, 65, 3932),
    ["Romeo"] = CFrame.new(-1479, 65, 3722), ["Sierra"] = CFrame.new(-2528, 65, 2549), ["Tango"] = CFrame.new(-3018, 65, 1503),
    ["Victor"] = CFrame.new(-3587, 65, 634), ["Yankee"] = CFrame.new(-3957, 65, -287), ["Zulu"] = CFrame.new(-4049, 65, -1334)
}
local BaseList = {"Alpha", "Bravo", "Charlie", "Delta", "Echo", "Foxtrot", "Golf", "Hotel", "Juliet", "Kilo", "Lima", "Omega", "Romeo", "Sierra", "Tango", "Victor", "Yankee", "Zulu"}
local sdBase = nil

local function TpBase(baseName)
    local position = Positions[baseName]
    if position then
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = position
        end
    end
end

local bulletTrackFOV = 50
local bulletTrackShowFOV = false
local BulletTrackFOVCircle = Drawing.new("Circle")
BulletTrackFOVCircle.Visible = false
BulletTrackFOVCircle.Thickness = 1
BulletTrackFOVCircle.Color = Color3.new(1, 1, 1)
BulletTrackFOVCircle.Filled = false
BulletTrackFOVCircle.Radius = bulletTrackFOV
BulletTrackFOVCircle.Position = Camera.ViewportSize / 2

task.spawn(function()
    while true do
        task.wait(0.1)
        if not Config.bulletTrackEnabled then
            Config.SelectedTarget = nil
            continue
        end
        local mousePos = Camera.ViewportSize / 2
        local closestTarget = nil
        local closestDistance = math.huge
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and not table.find(Config.bulletTrackWhitelist, player.Name) then
                local char = player.Character
                local hum = char:FindFirstChildOfClass("Humanoid")
                local root = char:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and root and not char:FindFirstChild("ForceField") then
                    local part = (Config.bulletTrackTarget == "Head") and char:FindFirstChild("Head") or root
                    if not part then continue end
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen or bulletTrackFOV >= 400 then
                        local mag = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                        if mag <= bulletTrackFOV then
                            if mag < closestDistance then
                                closestDistance = mag
                                closestTarget = part
                            end
                        end
                    end
                end
            end
        end
        Config.SelectedTarget = closestTarget
    end
end)

RunService.RenderStepped:Connect(function()
    if bulletTrackShowFOV then
        BulletTrackFOVCircle.Position = Camera.ViewportSize / 2
        BulletTrackFOVCircle.Radius = bulletTrackFOV
    end
end)

local flySpeed = 100
local flyMultiplier = 5
local walkSpeed = 150
local walkMultiplier = 3

local kill_rb_player = 0.03
local kill_rb_shield = 0.03
local Yisan_kill_rpg_player = nil
local Yisan_kill_rpg_shield = nil
local Sniper_kill = false
local Sniper_Task = nil
local Yisan_zj_Kill = "AH-6 Littlebird"
local deathPosition = nil
local deathOrientation = nil
local respawnAtDeathPosition = false

local function setupDeathTracking()
    LocalPlayer.CharacterAdded:Connect(function(character)
        local humanoid = character:WaitForChild("Humanoid")
        humanoid.Died:Connect(function()
            local rootPart = character:FindFirstChild("HumanoidRootPart")
            if rootPart then
                deathPosition = rootPart.Position
                deathOrientation = rootPart.CFrame - rootPart.Position
            end
        end)
    end)
end
setupDeathTracking()

LocalPlayer.CharacterAdded:Connect(function(character)
    if respawnAtDeathPosition and deathPosition then
        local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5)
        if humanoidRootPart then
            task.wait(0.5)
            humanoidRootPart.CFrame = CFrame.new(deathPosition) * deathOrientation
            deathPosition = nil
            deathOrientation = nil
        end
    end
end)

local TabPlayer = Window:Tab({
    Title = "玩家",
    Icon = "user",
    Locked = false,
})
Window:SelectTab(1)

TabPlayer:Toggle({
    Title = "反自瞄",
    Type = "Checkbox",
    Value = false,
    Callback = function(v)
        LF.Enabled = v
        if not v then
            if LF.Track1 then pcall(function() LF.Track1:Stop(0) end) LF.Track1 = nil end
            if LF.Track2 then pcall(function() LF.Track2:Stop(0) end) LF.Track2 = nil end
            LF.Angle = 0
        end
    end
})

TabPlayer:Toggle({
    Title = "隐身",
    Type = "Checkbox",
    Value = false,
    Callback = function(v)
        Invis_Enabled = v
        if not v then
            if Invis_Track then pcall(function() Invis_Track:Stop() end) Invis_Track = nil end
            local char = LocalPlayer.Character
            if char then
                for _, p in ipairs(char:GetChildren()) do
                    if p:IsA("BasePart") and p.Transparency == 0.5 then
                        p.Transparency = 0
                    end
                end
            end
        end
    end
})

local antiFlingActive = false
local antiFlingConnection

local function startAntiFling()
    if antiFlingConnection then antiFlingConnection:Disconnect() end
    antiFlingConnection = game:GetService("RunService").Stepped:Connect(function()
        if not antiFlingActive then return end
        local char = game:GetService("Players").LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)
end

local function stopAntiFling()
    if antiFlingConnection then
        antiFlingConnection:Disconnect()
        antiFlingConnection = nil
    end
    local char = game:GetService("Players").LocalPlayer.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                part.CanCollide = true
            end
        end
    end
end

TabPlayer:Toggle({
    Title = "防滑",
    Type = "Checkbox",
    Value = false,
    Callback = function(v)
        antiFlingActive = v
        if v then
            startAntiFling()
        else
            stopAntiFling()
        end
    end
})

TabPlayer:Slider({
    Title = "视野范围",
    Step = 1,
    Value = {
        Min = 10,
        Max = 180,
        Default = 70,
    },
    Callback = function(v)
        Config.TargetFOV = v
        Camera.FieldOfView = v
        if not Config.FOVLoop then
            Config.FOVLoop = RunService.Heartbeat:Connect(function()
                if Camera then Camera.FieldOfView = Config.TargetFOV end
            end)
            LocalPlayer.CharacterAdded:Connect(function()
                task.wait(1)
                if Camera then Camera.FieldOfView = Config.TargetFOV end
            end)
        end
    end
})

TabPlayer:Toggle({
    Title = "穿墙",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        if state then
            Config.noclipConnection = RunService.Stepped:Connect(function()
                if LocalPlayer.Character then
                    for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end)
        else
            if Config.noclipConnection then
                Config.noclipConnection:Disconnect()
                Config.noclipConnection = nil
            end
            if LocalPlayer.Character then
                for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = true end
                end
            end
        end
    end
})

TabPlayer:Toggle({
    Title = "飞行开关",
    Type = "Checkbox",
    Value = false,
    Callback = function(bak)
        Config.fly = bak
        if bak then
            local controlModule = require(LocalPlayer.PlayerScripts:WaitForChild('PlayerModule'):WaitForChild("ControlModule"))
            local character = LocalPlayer.Character
            if not character or not character:FindFirstChild("HumanoidRootPart") then return end
            local function setupFlight(char)
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                if hrp:FindFirstChild("VelocityHandler") then hrp.VelocityHandler:Destroy() end
                if hrp:FindFirstChild("GyroHandler") then hrp.GyroHandler:Destroy() end
                local bv = Instance.new("BodyVelocity")
                bv.Name = "VelocityHandler"; bv.Parent = hrp; bv.MaxForce = Vector3.new(9e9, 9e9, 9e9); bv.Velocity = Vector3.new(0, 0, 0)
                local bg = Instance.new("BodyGyro")
                bg.Name = "GyroHandler"; bg.Parent = hrp; bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9); bg.P = 1000; bg.D = 50
                return bv, bg
            end
            setupFlight(character)
            Config.FlyLoop = RunService.RenderStepped:Connect(function()
                local currentCharacter = LocalPlayer.Character
                local hrp = currentCharacter and currentCharacter:FindFirstChild("HumanoidRootPart")
                if currentCharacter and hrp and hrp:FindFirstChild("VelocityHandler") and hrp:FindFirstChild("GyroHandler") and Config.fly then
                    currentCharacter.Humanoid.PlatformStand = true
                    hrp.GyroHandler.CFrame = Camera.CFrame
                    local direction = controlModule:GetMoveVector()
                    local actualSpeed = flySpeed * flyMultiplier
                    hrp.VelocityHandler.Velocity = Vector3.new()
                    if direction.X ~= 0 then hrp.VelocityHandler.Velocity += Camera.CFrame.RightVector * (direction.X * actualSpeed) end
                    if direction.Z ~= 0 then hrp.VelocityHandler.Velocity -= Camera.CFrame.LookVector * (direction.Z * actualSpeed) end
                    if UIS:IsKeyDown(Enum.KeyCode.Space) then hrp.VelocityHandler.Velocity += Vector3.new(0, actualSpeed/2, 0) end
                    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then hrp.VelocityHandler.Velocity -= Vector3.new(0, actualSpeed/2, 0) end
                end
            end)
        else
            if Config.FlyLoop then Config.FlyLoop:Disconnect() end
            local character = LocalPlayer.Character
            if character and character:FindFirstChild("HumanoidRootPart") then
                local hrp = character.HumanoidRootPart
                if hrp:FindFirstChild("VelocityHandler") then hrp.VelocityHandler:Destroy() end
                if hrp:FindFirstChild("GyroHandler") then hrp.GyroHandler:Destroy() end
                character.Humanoid.PlatformStand = false
            end
        end
    end
})

TabPlayer:Slider({
    Title = "飞行速度",
    Step = 1,
    Value = {
        Min = 1,
        Max = 100,
        Default = 5,
    },
    Callback = function(v) flyMultiplier = v end
})

TabPlayer:Toggle({
    Title = "移动速度开关",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.walken = state
        if state then
            local function updateWalkSpeed()
                local character = LocalPlayer.Character
                if character and character:FindFirstChild("Humanoid") then
                    character.Humanoid.WalkSpeed = walkSpeed * walkMultiplier
                end
            end
            updateWalkSpeed()
            Config.WalkConnection = LocalPlayer.CharacterAdded:Connect(function(newChar)
                task.wait(1)
                updateWalkSpeed()
            end)
            Config.WalkLoop = RunService.Heartbeat:Connect(function()
                if Config.walken then updateWalkSpeed() end
            end)
        else
            if Config.WalkConnection then Config.WalkConnection:Disconnect() end
            if Config.WalkLoop then Config.WalkLoop:Disconnect() end
            local character = LocalPlayer.Character
            if character and character:FindFirstChild("Humanoid") then
                character.Humanoid.WalkSpeed = 16
            end
        end
    end
})

TabPlayer:Slider({
    Title = "移动速度倍率",
    Step = 1,
    Value = {
        Min = 1,
        Max = 10,
        Default = 3,
    },
    Callback = function(v)
        walkMultiplier = v
        if Config.walken and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = walkSpeed * walkMultiplier
        end
    end
})

TabPlayer:Toggle({
    Title = "快速接近交互",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        if state then
            Config.fastprox = ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt) prompt.HoldDuration = 0.01 end)
            for _, prompt in pairs(workspace:GetDescendants()) do if prompt:IsA("ProximityPrompt") then prompt.HoldDuration = 0.01 end end
        else
            if Config.fastprox then Config.fastprox:Disconnect(); Config.fastprox = nil end
            for _, prompt in pairs(workspace:GetDescendants()) do if prompt:IsA("ProximityPrompt") then prompt.HoldDuration = 0.5 end end
        end
    end
})

TabPlayer:Toggle({
    Title = "瞬间接近交互",
    Type = "Checkbox",
    Value = false,
    Callback = function(value)
        if value then
            local ContextActions = game:GetService("Workspace")[LocalPlayer.Name].ContextActions
            local ContextMain = require(ContextActions.ContextMain)
            ContextMain:New({
                RobPlayerLength = 0.01, FixWallLength = 0.01, CrackSafeLength = 0.01,
                RobSafeLength = 0.01, RobRegisterLength = 0.01, PickCellLength = 0.01, SkinAnimalLength = 0.01
            }, 200, {}, {})
        end
    end
})

local TabVisual = Window:Tab({
    Title = "透视",
    Icon = "eye",
    Locked = false,
})

TabVisual:Toggle({
    Title = "方框透视",
    Type = "Checkbox",
    Value = false,
    Callback = function(v)
        Config.Yisanbox_ESP = v
        for _, p in pairs(Players:GetPlayers()) do
            if v then Yisanprbox(p) else clearBoxes(p) end
        end
    end
})

TabVisual:Toggle({
    Title = "名字透视",
    Type = "Checkbox",
    Value = false,
    Callback = function(v) Config.Yisanname_ESP = v end
})

TabVisual:Toggle({
    Title = "距离透视",
    Type = "Checkbox",
    Value = false,
    Callback = function(v) Config.Yisandis_ESP = v end
})

TabVisual:Toggle({
    Title = "血量透视",
    Type = "Checkbox",
    Value = false,
    Callback = function(v) Config.Yisanhp_ESP = v end
})

TabVisual:Toggle({
    Title = "自身高亮",
    Type = "Checkbox",
    Value = false,
    Callback = function(v)
        Chamsopen = v
        ApplyChams(LocalPlayer.Character)
    end
})

local TabTeleport = Window:Tab({
    Title = "传送",
    Icon = "map-pin",
    Locked = false,
})

TabTeleport:Dropdown({
    Title = "基地列表",
    Values = BaseList,
    Value = "",
    Callback = function(v)
        if typeof(v) == "table" then
            sdBase = v[1]
        else
            sdBase = v
        end
    end
})

TabTeleport:Button({
    Title = "传送到基地",
    Callback = function()
        if sdBase and sdBase ~= "" then
            TpBase(sdBase)
        else
            WindUI:Notify({
                Title = "提示",
                Content = "请先在下拉框中选择一个基地！",
                Duration = 3
            })
        end
    end
})

TabTeleport:Button({
    Title = "随机传送",
    Callback = function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local randomPos = Vector3.new(math.random(-500, 500), 100, math.random(-500, 500))
            LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(randomPos)
            WindUI:Notify({
                Title = "传送",
                Content = "随机传送成功！",
                Duration = 3
            })
        end
    end
})

TabTeleport:Button({
    Title = "靠近占领点",
    Callback = function()
        local pl = LocalPlayer.Character.HumanoidRootPart
        local Humanoid = LocalPlayer.Character.Humanoid
        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        task.wait(0.2)
        pl.CFrame = CFrame.new(-652.087158203125, 121.78434753417969, -1259.2510986328125)
    end
})

TabTeleport:Button({
    Title = "传送到占领点",
    Icon = "map-pin",
    Callback = function()
        local player = game:GetService("Players").LocalPlayer
        if player and player.Character then
            player.Character:PivotTo(CFrame.new(-509.57, 177.04, -1016.00))
        end
    end
})

TabTeleport:Toggle({
    Title = "自动抓取空投[配合无摔落伤害]",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.AutoAirDropEnabled = state
        if state then
            task.spawn(function()
                while Config.AutoAirDropEnabled do
                    task.wait(0.3)
                    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if not hrp then continue end
                    local airDropFolder = workspace:FindFirstChild("Game Systems") 
                        and workspace["Game Systems"]:FindFirstChild("Collectibles Workspace") 
                        and workspace["Game Systems"]["Collectibles Workspace"]:FindFirstChild("AirDrop")
                    local targetAirDrop = nil
                    if airDropFolder then
                        for _, obj in ipairs(airDropFolder:GetChildren()) do
                            if obj:IsA("Model") and obj:FindFirstChild("PromptPart") then
                                local prompt = obj.PromptPart:FindFirstChildOfClass("ProximityPrompt")
                                if prompt and prompt.Enabled then
                                    local owner = obj:GetAttribute("Owner")
                                    if owner and tostring(owner) == LocalPlayer.Name then continue end
                                    targetAirDrop = obj
                                    break
                                end
                            end
                        end
                    end
                    if not targetAirDrop then
                        task.wait(1)
                        continue
                    end
                    local originalPos = hrp.Position
                    local cratePos = targetAirDrop:GetPivot().Position
                    local distToCrate = (hrp.Position - cratePos).Magnitude
                    local speed = 100 
                    local tweenTimeToCrate = distToCrate / speed
                    local tweenInfoCrate = TweenInfo.new(tweenTimeToCrate, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
                    local tweenToCrate = TweenService:Create(hrp, tweenInfoCrate, {CFrame = CFrame.new(cratePos + Vector3.new(0, 1, 0))})
                    tweenToCrate:Play()
                    task.wait(tweenTimeToCrate + 0.1)
                    local stealPrompt = nil
                    for _, child in ipairs(targetAirDrop.PromptPart:GetChildren()) do
                        if child:IsA("ProximityPrompt") and child.Enabled then
                            stealPrompt = child
                            break
                        end
                    end
                    if stealPrompt then
                        stealPrompt.RequiresLineOfSight = false
                        fireproximityprompt(stealPrompt)
                        task.wait(0.5)
                    end
                    hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if not hrp or not Config.AutoAirDropEnabled then continue end
                    local distToOriginal = (hrp.Position - originalPos).Magnitude
                    local tweenTimeToOriginal = distToOriginal / speed
                    local tweenInfoOriginal = TweenInfo.new(tweenTimeToOriginal, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
                    local tweenToOriginal = TweenService:Create(hrp, tweenInfoOriginal, {CFrame = CFrame.new(originalPos)})
                    tweenToOriginal:Play()
                    task.wait(tweenTimeToOriginal + 0.1)
                end
            end)
        end
    end
})

local TabAimbot = Window:Tab({
    Title = "子弹追踪",
    Icon = "crosshair",
    Locked = false,
})

TabAimbot:Toggle({
    Title = "子弹追踪[总开关]",
    Type = "Checkbox",
    Value = false,
    Callback = function(v) Config.bulletTrackEnabled = v end
})

TabAimbot:Toggle({
    Title = "显示视野圈",
    Type = "Checkbox",
    Value = false,
    Callback = function(v)
        bulletTrackShowFOV = v
        BulletTrackFOVCircle.Visible = v
    end
})

TabAimbot:Dropdown({
    Title = "目标骨骼",
    Values = {"Head", "Body"},
    Value = "Head",
    Callback = function(v)
        if typeof(v) == "table" then
            Config.bulletTrackTarget = v[1]
        else
            Config.bulletTrackTarget = v
        end
    end
})

TabAimbot:Slider({
    Title = "视野圈半径",
    Step = 1,
    Value = {
        Min = 10,
        Max = 400,
        Default = 50,
    },
    Callback = function(v) bulletTrackFOV = v end
})

TabAimbot:Slider({
    Title = "视野圈粗细",
    Step = 0.5,
    Value = {
        Min = 0.5,
        Max = 5,
        Default = 1,
    },
    Callback = function(v) BulletTrackFOVCircle.Thickness = v end
})

local WhitelistDrop = TabAimbot:Dropdown({
    Title = "白名单",
    Values = Config.GlobalPlayerList,
    Value = {},
    Multi = true,
    AllowNone = true,
    Callback = function(v) Config.bulletTrackWhitelist = v or {} end
})

TabAimbot:Button({
    Title = "刷新玩家列表",
    Callback = function()
        UpdateGlobalPlayerList()
        if WhitelistDrop then
            pcall(function() WhitelistDrop:SetValues(Config.GlobalPlayerList) end)
            pcall(function() WhitelistDrop:UpdateValues(Config.GlobalPlayerList) end)
        end
    end
})

local TabKill = Window:Tab({
    Title = "战斗",
    Icon = "swords",
    Locked = false,
})

TabKill:Toggle({
    Title = "枪械击杀光环",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.GunAuraEnabled = state
        if state then
            task.spawn(function()
                local BFS = ReplicatedStorage:WaitForChild("BulletFireSystem")
                local FireGun = BFS:WaitForChild("FireGun")
                local BulletHit = BFS:WaitForChild("BulletHit")
                local function getWeapon() return LocalPlayer.Character:FindFirstChildOfClass("Tool") or LocalPlayer.Backpack:FindFirstChildOfClass("Tool") end
                while Config.GunAuraEnabled do
                    task.wait()
                    local weapon = getWeapon()
                    if not weapon then continue end
                    local function fireGunHit(part)
                        local char = LocalPlayer.Character
                        local tool = char and char:FindFirstChildOfClass("Tool")
                        if not tool or not ReplicatedStorage.Configurations.ACS_Guns:FindFirstChild(tool.Name) then return end
                        local s_model = char:FindFirstChild("S" .. tool.Name)
                        if not s_model then return end
                        local gunConfig = ReplicatedStorage.Configurations.ACS_Guns[tool.Name]
                        local settings = require(gunConfig.Settings)
                        local muzzle = s_model:FindFirstChild("SmokePart")
                        if not muzzle then return end
                        local origin = muzzle.Position
                        local hitPos = part.Position
                        local direction = (hitPos - origin).Unit
                        local distance = (hitPos - origin).Magnitude
                        local bulletPathInfo = { {origin, direction, distance}, {origin, direction, distance} }
                        local weaponData = { FireRate = settings.FireRate, MaxSpread = settings.MaxSpread or 0, Mode = settings.Mode, MaxRecoilPower = settings.MaxRecoilPower or 0, Distance = settings.Distance or 1000, BSpeed = settings.BSpeed or 2000 }
                        pcall(function()
                            FireGun:FireServer({direction}, tool, s_model, origin, false)
                            BulletHit:FireServer(tool, part, hitPos, bulletPathInfo, direction, weaponData)
                        end)
                    end
                    for _, target in ipairs(Players:GetPlayers()) do
                        if target ~= LocalPlayer and not table.find(Config.C_NPlayers, target.Name) then
                            local char = target.Character
                            if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChildOfClass("Humanoid") and char.Humanoid.Health > 0 and not char:FindFirstChildOfClass("ForceField") then
                                fireGunHit(char.HumanoidRootPart)
                            end
                        end
                    end
                    for _, tycoon in ipairs(workspace.Tycoon.Tycoons:GetChildren()) do
                        local po = tycoon:FindFirstChild("PurchasedObjects")
                        if tycoon:GetAttribute("Owner") ~= LocalPlayer.Name and po then
                            local bs = po:FindFirstChild("Base Shield")
                            local s3 = bs and bs:FindFirstChild("Shield") and bs.Shield:FindFirstChild("Shield3")
                            if s3 and s3.Transparency < 1 then fireGunHit(s3) end
                        end
                    end
                end
            end)
        end
    end
})

TabKill:Toggle({
    Title = "绕过伤害上报",
    Type = "Checkbox",
    Value = false,
    Callback = function(v)
        Config.bypassDmg = v
        if v then
            task.spawn(function()
                while Config.bypassDmg do
                    local char = game.Players.LocalPlayer.Character
                    if char and char:FindFirstChild("PreventFallDamageBindableEvent") then
                        char.PreventFallDamageBindableEvent:Fire(12e12)
                    end
                    task.wait(1)
                end
            end)
        end
    end
})

TabKill:Toggle({
    Title = "自动获取RPG",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.AutoGetRPG = state
        if state then
            task.spawn(function()
                while Config.AutoGetRPG do
                    local char = LocalPlayer.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local hasRPG = LocalPlayer.Backpack:FindFirstChild("RPG") or char:FindFirstChild("RPG")
                        if not hasRPG then
                            local initialCF = hrp.CFrame
                            local targetGiver = nil
                            local dist = math.huge
                            for _, tycoon in pairs(Workspace.Tycoon.Tycoons:GetChildren()) do
                                local giver = tycoon:FindFirstChild("PurchasedObjects") and tycoon.PurchasedObjects:FindFirstChild("RPG Giver")
                                if giver and giver:FindFirstChild("Prompt") then
                                    local p = giver:FindFirstChildWhichIsA("BasePart")
                                    if p then
                                        local d = (hrp.Position - p.Position).Magnitude
                                        if d < dist then dist = d; targetGiver = giver end
                                    end
                                end
                            end
                            if targetGiver then
                                hrp.CFrame = targetGiver:FindFirstChildWhichIsA("BasePart").CFrame + Vector3.new(3, 0, 0)
                                task.wait(0.3)
                                local prompt = targetGiver.Prompt:FindFirstChild("Weapon Giver")
                                if prompt then fireproximityprompt(prompt) end
                                task.wait(0.2)
                                hrp.CFrame = initialCF
                            end
                        end
                    end
                    task.wait(1)
                end
            end)
        end
    end
})

TabKill:Toggle({
    Title = "RPG炸弹[玩家]",
    Desc = "需要先派出一个",
    Type = "Checkbox",
    Value = false,
    Callback = function(t)
        if t then
            local RocketSystem = ReplicatedStorage:WaitForChild("RocketSystem")
            local Events = RocketSystem:WaitForChild("Events")
            local RocketHit = Events:WaitForChild("RocketHit")
            local function Yisan_Rpg_Player()
                local char = LocalPlayer.Character
                if not char then return end
                local rpg = char:FindFirstChild("RPG") or LocalPlayer.Backpack:FindFirstChild("RPG")
                local root = char:FindFirstChild("HumanoidRootPart")
                if not rpg or not root then return end
                local origin = root.Position
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr == LocalPlayer then continue end
                    if table.find(Config.C_NPlayers, plr.Name) then continue end
                    local e_char = plr.Character
                    if not e_char then continue end
                    local e_root = e_char:FindFirstChild("HumanoidRootPart")
                    if not e_root then continue end
                    local label = LocalPlayer.Name .. "Rocket" .. math.random(1000, 9999)
                    local hitArgs = {
                        {
                            Normal = Vector3.new(0, 1, 0),
                            HitPart = e_root,
                            Origin = origin,
                            Player = LocalPlayer,
                            Position = e_root.Position,
                            Vehicle = rpg,
                            Label = label,
                            Weapon = rpg
                        }
                    }
                    pcall(function() RocketHit:FireServer(unpack(hitArgs)) end)
                end
            end
            Yisan_kill_rpg_player = task.spawn(function()
                while t do
                    task.wait(kill_rb_player)
                    task.spawn(Yisan_Rpg_Player)
                end
            end)
        else
            if Yisan_kill_rpg_player then task.cancel(Yisan_kill_rpg_player); Yisan_kill_rpg_player = nil end
        end
    end
})

TabKill:Toggle({
    Title = "RPG炸弹[护盾]",
    Desc = "需要先派出一个",
    Type = "Checkbox",
    Value = false,
    Callback = function(t)
        if t then
            local RocketSystem = ReplicatedStorage:WaitForChild("RocketSystem")
            local Events = RocketSystem:WaitForChild("Events")
            local RocketHit = Events:WaitForChild("RocketHit")
            local TycoonsFolder = workspace:WaitForChild("Tycoon"):WaitForChild("Tycoons")
            local function Yisan_Rpg_Shield()
                local char = LocalPlayer.Character
                if not char then return end
                local rpg = char:FindFirstChild("RPG") or LocalPlayer.Backpack:FindFirstChild("RPG")
                local root = char:FindFirstChild("HumanoidRootPart")
                if not rpg or not root then return end
                local origin = root.Position
                for _, tycoon in ipairs(TycoonsFolder:GetChildren()) do
                    local owner = tycoon:FindFirstChild("Owner")
                    if not owner or owner.Value == LocalPlayer then continue end
                    local purchased = tycoon:FindFirstChild("PurchasedObjects")
                    if not purchased then continue end
                    local shield = purchased:FindFirstChild("Base Shield")
                    if not shield then continue end
                    local model = shield:FindFirstChild("Shield")
                    if not model then continue end
                    local target = model:FindFirstChild("Shield4")
                    if not target then continue end
                    local label = LocalPlayer.Name .. "Rocket" .. math.random(1000, 9999)
                    local hitArgs = {
                        {
                            Normal = Vector3.new(0, 1, 0),
                            HitPart = target,
                            Origin = origin,
                            Player = LocalPlayer,
                            Position = target.Position,
                            Vehicle = rpg,
                            Label = label,
                            Weapon = rpg
                        }
                    }
                    pcall(function() RocketHit:FireServer(unpack(hitArgs)) end)
                end
            end
            Yisan_kill_rpg_shield = task.spawn(function()
                while t do
                    task.wait(kill_rb_shield)
                    task.spawn(Yisan_Rpg_Shield)
                end
            end)
        else
            if Yisan_kill_rpg_shield then task.cancel(Yisan_kill_rpg_shield); Yisan_kill_rpg_shield = nil end
        end
    end
})

TabKill:Slider({
    Title = "玩家炸弹速度",
    Step = 0.01,
    Value = {
        Min = 0,
        Max = 0.5,
        Default = 0.03,
    },
    Callback = function(v) kill_rb_player = v end
})

TabKill:Slider({
    Title = "护盾炸弹速度",
    Step = 0.01,
    Value = {
        Min = 0,
        Max = 0.5,
        Default = 0.03,
    },
    Callback = function(v) kill_rb_shield = v end
})

TabKill:Toggle({
    Title = "爆炸狙击全图击杀[玩家]",
    Type = "Checkbox",
    Value = false,
    Callback = function(t)
        Sniper_kill = t
        if t then
            Sniper_Task = task.spawn(function()
                local ACS = ReplicatedStorage:WaitForChild("ACS_Engine", 9e9)
                local ACSEvents = ACS:WaitForChild("Events", 9e9)
                local HeadRot = ACSEvents:WaitForChild("HeadRot", 9e9)
                local Equip = ACSEvents:WaitForChild("Equip", 9e9)
                local ServerGunAnim = ACSEvents:WaitForChild("ServerGunAnim", 9e9)
                local BulletFire = ReplicatedStorage:WaitForChild("BulletFireSystem", 9e9)
                local FireGun = BulletFire:WaitForChild("FireGun", 9e9)
                local BulletHit = BulletFire:WaitForChild("BulletHit", 9e9)
                local function GetWeapon()
                    local char = LocalPlayer.Character
                    if not char then return nil, nil end
                    return char:FindFirstChild("Explosive Sniper"), char:FindFirstChild("SExplosive Sniper")
                end
                local headRotArgs = { [1] = CFrame.new(0, -0.5, 0, -0.99999994, -0.000355609198, 0.000148594947, 3.36991093e-08, 0.385472864, 0.922719181, -0.000385406747, 0.922719121, -0.385472834) }
                local equipArgs = { [1] = nil, [2] = { ["VPunchBase"] = 5.75; ["Ammo"] = 3; ["Mode"] = "Bolt-Action"; ["ExplosiveHit"] = true; ["DamageMultiplier"] = 9; ["ExplosionDamage"] = 80; } }
                task.spawn(function()
                    while Sniper_kill and task.wait(1) do
                        local w = GetWeapon()
                        if w then equipArgs[1] = w; pcall(function() Equip:FireServer(unpack(equipArgs)) end); break end
                    end
                end)
                task.spawn(function()
                    while Sniper_kill and task.wait(0.12) do
                        local char = LocalPlayer.Character
                        local root = char and char:FindFirstChild("HumanoidRootPart")
                        local Weapon, SWeapon = GetWeapon()
                        if not root or not Weapon or not SWeapon then continue end
                        pcall(function() HeadRot:FireServer(unpack(headRotArgs)) end)
                        for _, plr in ipairs(Players:GetPlayers()) do
                            if plr == LocalPlayer then continue end
                            if table.find(Config.C_NPlayers, plr.Name) then continue end
                            local eChar = plr.Character
                            local eRoot = eChar and eChar:FindFirstChild("HumanoidRootPart")
                            local eHum = eChar and eChar:FindFirstChild("Humanoid")
                            if eRoot and eHum and eHum.Health > 0 then
                                local targetPos = eRoot.Position
                                local dir = (targetPos - root.Position).Unit
                                local dist = (targetPos - root.Position).Magnitude
                                local hitPart = eChar:FindFirstChild("Head") or eChar:FindFirstChild("Torso") or eRoot
                                local fireArgs = { [1] = {dir}, [2] = Weapon, [3] = SWeapon, [4] = targetPos, [5] = false }
                                pcall(function() FireGun:FireServer(unpack(fireArgs)) end)
                                local animArgs = { [1] = 1, [2] = { ["ShootPos"] = CFrame.new(0,0,0.25,1,0,0,0,1,0,0,0,1); }, [3] = Weapon }
                                pcall(function() ServerGunAnim:FireServer(unpack(animArgs)) end)
                                local hitArgs = { [1] = Weapon, [2] = hitPart, [3] = targetPos, [4] = { {root.Position, dir, dist}, {root.Position, dir, dist} }, [5] = dir, [6] = { ["Mode"] = "Bolt-Action"; ["MaxSpread"] = 100; ["MaxRecoilPower"] = 1; ["Distance"] = 8000; ["BSpeed"] = 3000; ["FireRate"] = 60; } }
                                pcall(function() BulletHit:FireServer(unpack(hitArgs)) end)
                            end
                        end
                    end
                end)
            end)
        else
            if Sniper_Task then task.cancel(Sniper_Task); Sniper_Task = nil end
        end
    end
})

TabKill:Dropdown({
    Title = "选择载具",
    Values = { "AH-6 Littlebird", "Humvee TOW-II", "Gurkha MPV", "M4 Sherman [Shells]", "M4 Sherman [Bullets]", "USS Zumwalt", "PG-02" },
    Value = "AH-6 Littlebird",
    Callback = function(v)
        if typeof(v) == "table" then
            Yisan_zj_Kill = v[1]
        else
            Yisan_zj_Kill = v
        end
    end
})

TabKill:Toggle({
    Title = "载具击杀光环",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.AutoKill = state
        if state then
            task.spawn(function()
                while Config.AutoKill do
                    task.wait(0.08)
                    if Yisan_zj_Kill == "AH-6 Littlebird" then
                        task.spawn(function()
                            local BulletFireSystem = ReplicatedStorage:WaitForChild("BulletFireSystem", 9e9)
                            local TurretSystem = ReplicatedStorage:WaitForChild("TurretSystem", 9e9)
                            pcall(function()
                                local sys = workspace:WaitForChild("Game Systems", 9e9)
                                local heliWorkspace = sys:WaitForChild("Helicopter Workspace", 9e9)
                                local heli = heliWorkspace:WaitForChild("AH-6 Littlebird", 9e9)
                                local turrets = heli:WaitForChild("Misc", 9e9):WaitForChild("Turrets", 9e9)
                                local weapons = turrets:WaitForChild("AH Weapons", 9e9)
                                local miniguns = weapons:WaitForChild("Miniguns", 9e9)
                                local smoke1 = miniguns:WaitForChild("SmokePart1", 9e9)
                                local smoke2 = miniguns:WaitForChild("SmokePart2", 9e9)
                                local soundPart = turrets:WaitForChild("SoundPart", 9e9)
                                for _, enemy in ipairs(Players:GetPlayers()) do
                                    if enemy ~= LocalPlayer and not table.find(Config.C_NPlayers, enemy.Name) and enemy.Character then
                                        local head = enemy.Character:FindFirstChild("Head")
                                        local hum = enemy.Character:FindFirstChild("Humanoid")
                                        if head and hum and hum.Health > 0 then
                                            local targetPos = head.Position
                                            local dir1 = (targetPos - smoke1.Position).Unit
                                            local dir2 = (targetPos - smoke2.Position).Unit
                                            local StorageP = workspace:FindFirstChild("LocalPartStorage") or workspace
                                            BulletFireSystem.FireTurret:FireServer(heli, miniguns, smoke1, smoke1.Position, dir1, targetPos, { { {LocalPlayer.Character, miniguns, StorageP} } })
                                            BulletFireSystem.FireTurret:FireServer(heli, miniguns, smoke2, smoke2.Position, dir2, targetPos, { { {LocalPlayer.Character, miniguns, StorageP} } })
                                            BulletFireSystem.RegisterTurretHit:FireServer(miniguns, smoke1, heli, { normal = Vector3.new(0, 1, 0), hitPart = head, origin = smoke1.Position, hitPoint = targetPos, direction = dir1 }, {OverheatCount = 70, CooldownTime = 4, BulletSpread = 1, FireRate = 1500})
                                            BulletFireSystem.RegisterTurretHit:FireServer(miniguns, smoke2, heli, { normal = Vector3.new(0, 1, 0), hitPart = head, origin = smoke2.Position, hitPoint = targetPos, direction = dir2 }, {OverheatCount = 70, CooldownTime = 4, BulletSpread = 1, FireRate = 1500})
                                            TurretSystem.ShootLoop:FireServer(soundPart, false)
                                        end
                                    end
                                end
                            end)
                        end)
                    elseif Yisan_zj_Kill == "Humvee TOW-II" then
                        task.spawn(function()
                            local BFS = ReplicatedStorage:WaitForChild("BulletFireSystem")
                            local TS = ReplicatedStorage:WaitForChild("TurretSystem")
                            pcall(function()
                                local vws = workspace:FindFirstChild("Game Systems"):FindFirstChild("Vehicle Workspace")
                                local humvee = vws:FindFirstChild("Humvee TOW-II")
                                local weapons = humvee.Misc.Turrets["Humvee TOW Weapons"]
                                local turret = weapons["Mid Turret"]
                                local smokePart = turret.SmokePart
                                for _, enemy in ipairs(Players:GetPlayers()) do
                                    if enemy ~= LocalPlayer and not table.find(Config.C_NPlayers, enemy.Name) and enemy.Character then
                                        local head = enemy.Character:FindFirstChild("Head")
                                        local hum = enemy.Character:FindFirstChild("Humanoid")
                                        if head and hum and hum.Health > 0 then
                                            local targetPos = head.Position
                                            local originPos = smokePart.Position
                                            local direction = (targetPos - originPos).Unit
                                            TS.TurretAim:FireServer(targetPos, humvee, weapons)
                                            BFS.FireTurret:FireServer(humvee, turret, smokePart, originPos, direction, targetPos, {{LocalPlayer.Character, turret, workspace:FindFirstChild("LocalPartStorage") or workspace}})
                                            BFS.RegisterTurretHit:FireServer(turret, smokePart, humvee, { normal = Vector3.new(0.4436, 0.0007, 0.8961), hitPart = head, origin = originPos, hitPoint = targetPos, direction = direction }, { OverheatCount = 70, CooldownTime = 3.5, BulletSpread = 0, FireRate = 600 })
                                        end
                                    end
                                end
                            end)
                        end)
                    elseif Yisan_zj_Kill == "Gurkha MPV" then
                        task.spawn(function()
                            local BFS = ReplicatedStorage:WaitForChild("BulletFireSystem")
                            local TS = ReplicatedStorage:WaitForChild("TurretSystem")
                            pcall(function()
                                local vehicleWS = workspace:WaitForChild("Game Systems"):WaitForChild("Vehicle Workspace")
                                local vehicle = vehicleWS:WaitForChild("Gurkha MPV")
                                local turret = vehicle.Misc.Turrets["Rotating Turret"]
                                local smokePart = turret.SmokePart
                                for _, enemy in ipairs(Players:GetPlayers()) do
                                    if enemy ~= LocalPlayer and not table.find(Config.C_NPlayers, enemy.Name) and enemy.Character then
                                        local head, hum = enemy.Character:FindFirstChild("Head"), enemy.Character:FindFirstChild("Humanoid")
                                        if head and hum and hum.Health > 0 then
                                            local targetPos = head.Position
                                            local originPos = smokePart.Position
                                            local direction = (targetPos - originPos).Unit
                                            TS.TurretAim:FireServer(targetPos, vehicle, turret)
                                            BFS.FireTurret:FireServer(vehicle, turret, smokePart, originPos, direction, targetPos, { { {LocalPlayer.Character, turret, workspace:FindFirstChild("LocalPartStorage") or workspace} } })
                                            BFS.RegisterTurretHit:FireServer(turret, smokePart, vehicle, {normal = Vector3.new(0, 1, 0), hitPart = head, origin = originPos, hitPoint = targetPos, direction = direction}, {OverheatCount = 45, CooldownTime = 3, BulletSpread = 0, FireRate = 500})
                                        end
                                    end
                                end
                            end)
                        end)
                    elseif Yisan_zj_Kill == "M4 Sherman [Shells]" then
                        task.spawn(function()
                            local TurretAim = ReplicatedStorage:WaitForChild("TurretSystem"):WaitForChild("TurretAim")
                            local FireTurret = ReplicatedStorage:WaitForChild("BulletFireSystem"):WaitForChild("FireTurret")
                            local RegisterTurretHit = ReplicatedStorage:WaitForChild("BulletFireSystem"):WaitForChild("RegisterTurretHit")
                            local ChangePitch = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TankRemotes"):WaitForChild("ChangePitch")
                            local function getSherman()
                                return pcall(function()
                                    local sys = workspace["Game Systems"]
                                    local tank = sys["Tank Workspace"]["M4 Sherman"]
                                    local weapons = tank.Misc.Turrets["Sherman Weapons"]
                                    local turret = weapons["Mounted Turret1"]
                                    local smoke = turret.SmokePart
                                    return tank, weapons, turret, smoke
                                end)
                            end
                            local ok, tank, weapons, turret, smoke = getSherman()
                            if ok then
                                pcall(function() ChangePitch:FireServer(0.6) end)
                                for _, enemy in ipairs(Players:GetPlayers()) do
                                    if enemy ~= LocalPlayer and not table.find(Config.C_NPlayers, enemy.Name) and enemy.Character then
                                        local head, hum = enemy.Character:FindFirstChild("Head"), enemy.Character:FindFirstChild("Humanoid")
                                        if head and hum and hum.Health > 0 then
                                            local targetPos = head.Position
                                            local originPos = smoke.Position
                                            local direction = (targetPos - originPos).Unit
                                            task.spawn(function()
                                                pcall(function()
                                                    TurretAim:FireServer(targetPos, tank, weapons); task.wait(0.01)
                                                    FireTurret:FireServer(tank, turret, smoke, originPos, direction, targetPos, { { LocalPlayer.Character, turret, workspace:FindFirstChild("LocalPartStorage") or workspace } }, true)
                                                    RegisterTurretHit:FireServer(turret, smoke, tank, { normal = Vector3.new(0.0154, 0.9999, 0.0046), hitPart = head, origin = originPos, hitPoint = targetPos, direction = direction }, { OverheatCount = 1, CooldownTime = 10, BulletSpread = 0.05, FireRate = 18 })
                                                end)
                                            end)
                                        end
                                    end
                                end
                            end
                        end)
                    elseif Yisan_zj_Kill == "M4 Sherman [Bullets]" then
                        task.spawn(function()
                            local BFS = ReplicatedStorage:WaitForChild("BulletFireSystem")
                            local TS = ReplicatedStorage:WaitForChild("TurretSystem")
                            pcall(function()
                                local sherman = workspace:FindFirstChild("Game Systems") and workspace["Game Systems"]:FindFirstChild("Tank Workspace") and workspace["Game Systems"]["Tank Workspace"]:FindFirstChild("M4 Sherman")
                                if not sherman then return end
                                local wep = sherman.Misc.Turrets["Sherman Weapons"]
                                local t1, s1 = wep["Mid Turret"], wep["Mid Turret"].SmokePart
                                local t2, s2 = wep["Mounted Turret2"], wep["Mounted Turret2"].SmokePart
                                for _, enemy in ipairs(Players:GetPlayers()) do
                                    if enemy ~= LocalPlayer and not table.find(Config.C_NPlayers, enemy.Name) and enemy.Character then
                                        local head, hum = enemy.Character:FindFirstChild("Head"), enemy.Character:FindFirstChild("Humanoid")
                                        if head and hum and hum.Health > 0 then
                                            local targetPos = head.Position
                                            local origin1 = s1.Position
                                            local dir1 = (targetPos - origin1).Unit
                                            TS.TurretAim:FireServer(targetPos, sherman, wep)
                                            BFS.FireTurret:FireServer(sherman, t1, s1, origin1, dir1, targetPos, {{LocalPlayer.Character, t1, workspace:FindFirstChild("LocalPartStorage") or workspace}})
                                            BFS.RegisterTurretHit:FireServer(t1, s1, sherman, {normal = Vector3.new(0,1,0), hitPart = head, origin = origin1, hitPoint = targetPos, direction = dir1}, {OverheatCount = 70, CooldownTime = 4, BulletSpread = 0.3, FireRate = 550})
                                            local origin2 = s2.Position
                                            local dir2 = (targetPos - origin2).Unit
                                            TS.TurretAim:FireServer(targetPos, sherman, wep)
                                            BFS.FireTurret:FireServer(sherman, t2, s2, origin2, dir2, targetPos, {{LocalPlayer.Character, t2, workspace:FindFirstChild("LocalPartStorage") or workspace}})
                                            BFS.RegisterTurretHit:FireServer(t2, s2, sherman, {normal = Vector3.new(0,1,0), hitPart = head, origin = origin2, hitPoint = targetPos, direction = dir2}, {OverheatCount = 40, CooldownTime = 4, BulletSpread = 0.5, FireRate = 550})
                                        end
                                    end
                                end
                            end)
                        end)
                    elseif Yisan_zj_Kill == "USS Zumwalt" then
                        task.spawn(function()
                            local TurretAim = ReplicatedStorage:WaitForChild("TurretSystem", 9e9):WaitForChild("TurretAim", 9e9)
                            local HeadRot = ReplicatedStorage:WaitForChild("ACS_Engine", 9e9):WaitForChild("Events", 9e9):WaitForChild("HeadRot", 9e9)
                            local ChangePitch = ReplicatedStorage:WaitForChild("Remotes", 9e9):WaitForChild("BoatRemotes", 9e9):WaitForChild("ChangePitch", 9e9)
                            local FireTurret = ReplicatedStorage:WaitForChild("BulletFireSystem", 9e9):WaitForChild("FireTurret", 9e9)
                            local RegisterTurretHit = ReplicatedStorage:WaitForChild("BulletFireSystem", 9e9):WaitForChild("RegisterTurretHit", 9e9)
                            pcall(function()
                                local Zumwalt = workspace:WaitForChild("Game Systems", 9e9):WaitForChild("Boat Workspace", 9e9):WaitForChild("USS Zumwalt", 9e9)
                                local Weapons = Zumwalt:WaitForChild("Turrets", 9e9):WaitForChild("Zumwalt Weapons", 9e9)
                                local Cannon1 = Weapons:WaitForChild("Cannon1", 9e9)
                                local Cannon2 = Weapons:WaitForChild("Cannon2", 9e9)
                                local Smoke1 = Cannon1:WaitForChild("SmokePart", 9e9)
                                local Smoke2 = Cannon2:WaitForChild("SmokePart", 9e9)
                                local headRotArgs = { [1] = CFrame.new(0, -0.5, 0, -1, 0, -8.74227766e-08, -8.74227766e-08, -4.37113883e-08, 1, -3.82137093e-15, 1, 4.37113883e-08) }
                                local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                                if root then
                                    pcall(function() HeadRot:FireServer(unpack(headRotArgs)) end)
                                    pcall(function() ChangePitch:FireServer(0.6) end)
                                    pcall(function() TurretAim:FireServer(root.Position, Zumwalt, Weapons) end)
                                    for _, enemy in ipairs(Players:GetPlayers()) do
                                        if enemy ~= LocalPlayer and not table.find(Config.C_NPlayers, enemy.Name) and enemy.Character then
                                            local eRoot, eHum = enemy.Character:FindFirstChild("HumanoidRootPart"), enemy.Character:FindFirstChild("Humanoid")
                                            if eRoot and eHum and eHum.Health > 0 then
                                                local targetPos = eRoot.Position
                                                local dir = (targetPos - root.Position).Unit
                                                local origin = root.Position + Vector3.new(0, 15, 0)
                                                local fire1Args = { Zumwalt, Cannon1, Smoke1, origin, dir, targetPos, { { LocalPlayer.Character, Cannon1, workspace:WaitForChild("LocalPartStorage", 9e9), { LocalPlayer.Character }, Zumwalt } } }
                                                pcall(function() FireTurret:FireServer(unpack(fire1Args)) end)
                                                local fire2Args = { Zumwalt, Cannon2, Smoke2, origin, dir, targetPos, { { LocalPlayer.Character, Cannon2, workspace:WaitForChild("LocalPartStorage", 9e9) } } }
                                                pcall(function() FireTurret:FireServer(unpack(fire2Args)) end)
                                                local hitArgs = { Cannon1, Smoke1, Zumwalt, { normal = Vector3.new(0, 1, 0), hitPart = eRoot, origin = origin, hitPoint = targetPos, direction = dir }, { OverheatCount = 12, CooldownTime = 7, BulletSpread = 0.1, FireRate = 75 } }
                                                pcall(function() RegisterTurretHit:FireServer(unpack(hitArgs)) end)
                                            end
                                        end
                                    end
                                end
                            end)
                        end)
                    elseif Yisan_zj_Kill == "PG-02" then
                        task.spawn(function()
                            local BFS = ReplicatedStorage:WaitForChild("BulletFireSystem")
                            local TS = ReplicatedStorage:WaitForChild("TurretSystem")
                            local HeadRot = ReplicatedStorage:WaitForChild("ACS_Engine"):WaitForChild("Events"):WaitForChild("HeadRot")
                            local ChangePitch = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("BoatRemotes"):WaitForChild("ChangePitch")
                            pcall(function()
                                local boatWorkspace = workspace:FindFirstChild("Game Systems") and workspace["Game Systems"]:FindFirstChild("Boat Workspace")
                                local pg02 = boatWorkspace and boatWorkspace:FindFirstChild("PG-02")
                                if not pg02 then return end
                                local weapons = pg02.Turrets["PG Weapons"]
                                local turret = weapons["Mounted Minigun"]
                                local smokePart = turret.SmokePart
                                for _, enemy in ipairs(Players:GetPlayers()) do
                                    if enemy ~= LocalPlayer and not table.find(Config.C_NPlayers, enemy.Name) and enemy.Character then
                                        local head, hum = enemy.Character:FindFirstChild("Head"), enemy.Character:FindFirstChild("Humanoid")
                                        if head and hum and hum.Health > 0 then
                                            local targetPos = head.Position
                                            local originPos = smokePart.Position
                                            local direction = (targetPos - originPos).Unit
                                            pcall(function() TS.TurretAim:FireServer(targetPos, pg02, weapons) end)
                                            pcall(function() HeadRot:FireServer(CFrame.new(0, -0.5, 0, -1, 0, -8.74227766e-08, -8.74227766e-08, -4.37113883e-08, 1, -3.82137093e-15, 1, 4.37113883e-08)) end)
                                            pcall(function() TS.ShootLoop:FireServer(smokePart, false) end)
                                            pcall(function() ChangePitch:FireServer(0.6) end)
                                            pcall(function() BFS.FireTurret:FireServer( pg02, turret, smokePart, originPos, direction, targetPos, {{LocalPlayer.Character, turret, workspace.LocalPartStorage}} ) end)
                                            pcall(function() BFS.RegisterTurretHit:FireServer( turret, smokePart, pg02, { normal = Vector3.new(0.970605, 0, -0.240678), hitPart = head, origin = originPos, hitPoint = targetPos, direction = direction }, { OverheatCount = 110, CooldownTime = 5, BulletSpread = 0.5, FireRate = 1200 } ) end)
                                        end
                                    end
                                end
                            end)
                        end)
                    end
                end
            end)
        end
    end
})

TabKill:Toggle({
    Title = "基地炮塔击杀光环",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.TurretKill = state
        if state then
            task.spawn(function()
                local BulletFireSystem = ReplicatedStorage:WaitForChild("BulletFireSystem")
                local RegisterTurretHit = BulletFireSystem:WaitForChild("RegisterTurretHit")
                local FireTurret = BulletFireSystem:WaitForChild("FireTurret")
                local function getMyCRAM()
                    return pcall(function()
                        local tycoons = workspace:FindFirstChild("Tycoon") and workspace.Tycoon:FindFirstChild("Tycoons")
                        local myTycoon = nil
                        if tycoons then
                            for _, tc in ipairs(tycoons:GetChildren()) do
                                local own = tc:FindFirstChild("Owner")
                                if own and (own.Value == LocalPlayer or own.Value == LocalPlayer.Name or tostring(own.Value) == LocalPlayer.Name) then myTycoon = tc; break end
                            end
                        end
                        if not myTycoon then return nil end
                        local CRAM_Model = myTycoon:WaitForChild("PurchasedObjects"):WaitForChild("CRAM"):WaitForChild("CRAM")
                        local SmokePart = CRAM_Model:WaitForChild("SmokePart")
                        local PlayerChar = LocalPlayer.Character or workspace:FindFirstChild(tostring(LocalPlayer.UserId))
                        local LocalPartStorage = workspace:FindFirstChild("LocalPartStorage") or workspace
                        return CRAM_Model, CRAM_Model, SmokePart, PlayerChar, LocalPartStorage
                    end)
                end
                while Config.TurretKill do
                    task.wait(0.1)
                    local success, CRAM, weapons, SmokePart, PlayerChar, LocalPartStorage = getMyCRAM()
                    if not success or not CRAM then continue end
                    for _, enemy in ipairs(Players:GetPlayers()) do
                        if enemy ~= LocalPlayer and not table.find(Config.C_NPlayers, enemy.Name) and enemy.Character then
                            local head, hum = enemy.Character:FindFirstChild("Head"), enemy.Character:FindFirstChild("Humanoid")
                            if head and hum and hum.Health > 0 then
                                local targetPos = head.Position
                                local originPos = SmokePart.Position
                                local direction = (targetPos - originPos).Unit
                                task.spawn(function()
                                    pcall(function()
                                        FireTurret:FireServer(CRAM, CRAM, SmokePart, originPos, direction, targetPos, {{PlayerChar, CRAM, LocalPartStorage}})
                                        RegisterTurretHit:FireServer(CRAM, SmokePart, CRAM, { ["normal"] = Vector3.new(1, 0, 0), ["hitPart"] = head, ["origin"] = originPos, ["hitPoint"] = targetPos, ["direction"] = direction }, { ["OverheatCount"] = 150, ["CooldownTime"] = 4, ["BulletSpread"] = 0.8, ["FireRate"] = 1000 })
                                    end)
                                end)
                            end
                        end
                    end
                end
            end)
        end
    end
})

TabKill:Toggle({
    Title = "显示汽车飞行界面",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        if state then
            if Config.FlyGui then Config.FlyGui:Destroy() end
            local ScreenGui = Instance.new("ScreenGui")
            Config.FlyGui = ScreenGui
            ScreenGui.Name = "YisanFlyGui"
            local success, _ = pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
            if not success then ScreenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui") end
            ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            local function getHRP()
                local char = game.Players.LocalPlayer.Character
                if char then return char:FindFirstChild("HumanoidRootPart") end
                return nil
            end
            local W = Instance.new("TextButton")
            local S = Instance.new("TextButton")
            local Fly = Instance.new("TextButton")
            local unfly = Instance.new("TextButton")
            local StopFly = Instance.new("TextButton")
            unfly.Name = "unfly"; unfly.Parent = ScreenGui; unfly.BackgroundColor3 = Color3.fromRGB(0, 0, 0); unfly.Position = UDim2.new(0.694387913, 0, 0.181818187, 0); unfly.Size = UDim2.new(0, 72, 0, 50); unfly.Font = Enum.Font.SourceSans; unfly.Text = "关闭"; unfly.TextColor3 = Color3.fromRGB(170, 0, 255); unfly.TextScaled = true; unfly.MouseButton1Down:Connect(function()
                local hrp = getHRP()
                if hrp then
                    if hrp:FindFirstChildOfClass("BodyVelocity") then hrp:FindFirstChildOfClass("BodyVelocity"):Destroy() end
                    if hrp:FindFirstChildOfClass("BodyGyro") then hrp:FindFirstChildOfClass("BodyGyro"):Destroy() end
                end
            end)
            StopFly.Name = "Stop Fly"; StopFly.Parent = ScreenGui; StopFly.BackgroundColor3 = Color3.fromRGB(0, 0, 0); StopFly.Position = UDim2.new(0.695689976, 0, 0.0213903747, 0); StopFly.Size = UDim2.new(0, 71, 0, 50); StopFly.Font = Enum.Font.SourceSans; StopFly.Text = "停止"; StopFly.TextColor3 = Color3.fromRGB(170, 0, 255); StopFly.TextScaled = true; StopFly.MouseButton1Down:Connect(function()
                local hrp = getHRP()
                if hrp then hrp.Anchored = true end
            end)
            Fly.Name = "Fly"; Fly.Parent = ScreenGui; Fly.BackgroundColor3 = Color3.fromRGB(0, 0, 0); Fly.Position = UDim2.new(0.588797748, 0, 0.0213903747, 0); Fly.Size = UDim2.new(0, 66, 0, 50); Fly.Font = Enum.Font.SourceSans; Fly.Text = "飞行"; Fly.TextColor3 = Color3.fromRGB(170, 0, 127); Fly.TextScaled = true; Fly.MouseButton1Down:Connect(function()
                local hrp = getHRP()
                if hrp then
                    local BV = Instance.new("BodyVelocity", hrp)
                    local BG = Instance.new("BodyGyro", hrp)
                    BG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); BG.D = 5000; BG.P = 50000; BG.CFrame = workspace.CurrentCamera.CFrame
                    BV.MaxForce = Vector3.new(math.huge, math.huge, math.huge); BV.Velocity = Vector3.new(0, 0, 0)
                end
            end)
            W.Name = "W"; W.Parent = ScreenGui; W.BackgroundColor3 = Color3.fromRGB(0, 0, 0); W.Position = UDim2.new(0.161668837, 0, 0.601604283, 0); W.Size = UDim2.new(0, 58, 0, 50); W.Font = Enum.Font.SourceSans; W.Text = "↑"; W.TextColor3 = Color3.fromRGB(255, 255, 255); W.TextScaled = true; W.MouseButton1Down:Connect(function()
                local hrp = getHRP()
                if hrp then
                    hrp.Anchored = false
                    if hrp:FindFirstChildOfClass("BodyVelocity") then hrp:FindFirstChildOfClass("BodyVelocity"):Destroy() end
                    if hrp:FindFirstChildOfClass("BodyGyro") then hrp:FindFirstChildOfClass("BodyGyro"):Destroy() end
                    task.wait(0.1)
                    local BV = Instance.new("BodyVelocity", hrp)
                    local BG = Instance.new("BodyGyro", hrp)
                    BG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); BG.D = 50000; BG.P = 50000; BG.CFrame = workspace.CurrentCamera.CFrame
                    BV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    BV.Velocity = workspace.CurrentCamera.CFrame.LookVector * Config.FlyVehicleSpeed
                end
            end)
            S.Name = "S"; S.Parent = ScreenGui; S.BackgroundColor3 = Color3.fromRGB(0, 0, 0); S.Position = UDim2.new(0.161668837, 0, 0.735294104, 0); S.Size = UDim2.new(0, 58, 0, 50); S.Font = Enum.Font.SourceSans; S.Text = "↓"; S.TextColor3 = Color3.fromRGB(255, 255, 255); S.TextScaled = true; W.MouseButton1Down:Connect(function()
                local hrp = getHRP()
                if hrp then
                    hrp.Anchored = false
                    if hrp:FindFirstChildOfClass("BodyVelocity") then hrp:FindFirstChildOfClass("BodyVelocity"):Destroy() end
                    if hrp:FindFirstChildOfClass("BodyGyro") then hrp:FindFirstChildOfClass("BodyGyro"):Destroy() end
                    task.wait(0.1)
                    local BV = Instance.new("BodyVelocity", hrp)
                    local BG = Instance.new("BodyGyro", hrp)
                    BG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); BG.D = 5000; BG.P = 50000; BG.CFrame = workspace.CurrentCamera.CFrame
                    BV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    BV.Velocity = workspace.CurrentCamera.CFrame.LookVector * -Config.FlyVehicleSpeed
                end
            end)
        else
            if Config.FlyGui then Config.FlyGui:Destroy(); Config.FlyGui = nil end
        end
    end
})

TabKill:Slider({
    Title = "汽车飞行速度",
    Step = 1,
    Value = {
        Min = 50,
        Max = 200,
        Default = 50,
    },
    Callback = function(v) Config.FlyVehicleSpeed = v end
})

local TabAuto = Window:Tab({
    Title = "自动",
    Icon = "cpu",
    Locked = false,
})

TabAuto:Slider({
    Title = "偷取零件速度",
    Step = 1,
    Value = {
        Min = 50,
        Max = 100,
        Default = 50,
    },
    Callback = function(v) Config.AutoCrateSpeed = v end
})

TabAuto:Toggle({
    Title = "自动偷取零件[配合无摔落伤害]",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.AutoCrateEnabled = state
        if state then
            task.spawn(function()
                while Config.AutoCrateEnabled do
                    task.wait(0.3)
                    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if not hrp then continue end
                    local partCrateFolder = workspace:FindFirstChild("Game Systems") and workspace["Game Systems"]:FindFirstChild("Collectibles Workspace") and workspace["Game Systems"]["Collectibles Workspace"]:FindFirstChild("PartCrate")
                    local targetCrate = nil
                    if partCrateFolder then
                        for _, crate in ipairs(partCrateFolder:GetChildren()) do
                            if crate:IsA("Model") and crate:FindFirstChild("PromptPart") then
                                local prompt = crate.PromptPart:FindFirstChildOfClass("ProximityPrompt")
                                if prompt and prompt.Enabled then
                                    local owner = crate:GetAttribute("Owner")
                                    if owner and tostring(owner) == LocalPlayer.Name then continue end
                                    targetCrate = crate
                                    break
                                end
                            end
                        end
                    end
                    if not targetCrate then
                        task.wait(1)
                        continue
                    end
                    local collector = nil
                    local TycoonsFolder = workspace:WaitForChild("Tycoon"):WaitForChild("Tycoons")
                    for _, tc in next, TycoonsFolder:GetChildren() do
                        local ownerVal = tc:FindFirstChild("Owner")
                        local isMyTycoon = (tc:GetAttribute("Owner") == LocalPlayer.Name) 
                            or (ownerVal and (ownerVal.Value == LocalPlayer or tostring(ownerVal.Value) == LocalPlayer.Name))
                            
                        if isMyTycoon then
                            local pth = tc:FindFirstChild("Essentials") and tc.Essentials:FindFirstChild("Oil Collector")
                            if pth then
                                collector = pth:FindFirstChild("CratePromptPart") 
                                    or (pth:FindFirstChild("Persistant") and pth.Persistant:FindFirstChild("CratePromptPart"))
                                    or (pth:FindFirstChild("Persistent") and pth.Persistent:FindFirstChild("CratePromptPart"))
                            end
                            if collector then break end
                        end
                    end
                    
                    if not collector then
                        task.wait(2)
                        continue
                    end
                    local cratePos = targetCrate:GetPivot().Position
                    local distToCrate = (hrp.Position - cratePos).Magnitude
                    local tweenTimeToCrate = distToCrate / Config.AutoCrateSpeed
                    local tweenInfoCrate = TweenInfo.new(tweenTimeToCrate, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
                    
                    local tweenToCrate = TweenService:Create(hrp, tweenInfoCrate, {CFrame = CFrame.new(cratePos + Vector3.new(0, 1, 0))})
                    tweenToCrate:Play()
                    task.wait(tweenTimeToCrate + 0.1)
                    local stealPrompt = nil
                    for _, child in ipairs(targetCrate.PromptPart:GetChildren()) do
                        if child:IsA("ProximityPrompt") and child.Enabled then
                            stealPrompt = child
                            break
                        end
                    end
                    
                    if stealPrompt then
                        stealPrompt.RequiresLineOfSight = false
                        fireproximityprompt(stealPrompt)
                        task.wait(0.5)
                    end
                    hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if not hrp or not Config.AutoCrateEnabled then continue end
                    local distToCollector = (hrp.Position - collector.Position).Magnitude
                    local tweenTimeToCollector = distToCollector / Config.AutoCrateSpeed
                    local tweenInfoCollector = TweenInfo.new(tweenTimeToCollector, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
                    
                    local tweenToCollector = TweenService:Create(hrp, tweenInfoCollector, {CFrame = CFrame.new(collector.Position + Vector3.new(0, 1, 0))})
                    tweenToCollector:Play()
                    task.wait(tweenTimeToCollector + 0.1)
                    local prompt = nil
                    if collector:FindFirstChild("SellPrompt") and collector.SellPrompt.Enabled then
                        prompt = collector.SellPrompt
                    elseif collector:FindFirstChild("ExtractPrompt") and collector.ExtractPrompt.Enabled then
                        prompt = collector.ExtractPrompt
                    else
                        for _, child in ipairs(collector:GetChildren()) do
                            if child:IsA("ProximityPrompt") and child.Enabled then
                                prompt = child
                                break
                            end
                        end
                    end
                    
                    if prompt then 
                        prompt.RequiresLineOfSight = false
                        fireproximityprompt(prompt)
                        task.wait(0.5)
                    end
                end
            end)
        end
    end
})

TabAuto:Toggle({
    Title = "自动收集现金",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.AutoCollectMoney = state
        if state then
            task.spawn(function()
                local TycoonsFolder = Workspace:WaitForChild("Tycoon"):WaitForChild("Tycoons")
                local RandomNum = Random.new()
                while Config.AutoCollectMoney do
                    task.wait(0.05)
                    local character = LocalPlayer.Character
                    if not character then continue end
                    local rootPart = character:FindFirstChild("HumanoidRootPart")
                    if not rootPart then continue end
                    for _, tycoon in ipairs(TycoonsFolder:GetChildren()) do
                        local owner = tycoon:FindFirstChild("Owner")
                        if owner and owner.Value == LocalPlayer then
                            local collector = tycoon:FindFirstChild("Essentials") and tycoon.Essentials:FindFirstChild("CollectorParts") and tycoon.Essentials.CollectorParts:FindFirstChild("Collector")
                            if collector and collector:IsA("Part") then
                                local offset = Vector3.new(RandomNum:NextNumber(-1, 1), RandomNum:NextNumber(-0.5, 0.5), RandomNum:NextNumber(-1, 1))
                                collector.Position = rootPart.Position + offset
                                local itemText = collector:FindFirstChild("UI") and collector.UI:FindFirstChild("BillboardGui") and collector.UI.BillboardGui:FindFirstChild("Item")
                                if itemText then itemText.Visible = false end
                            end
                        end
                    end
                end
            end)
        end
    end
})

TabAuto:Toggle({
    Title = "自动转生",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.AutoRebirth = state
        if state then
            task.spawn(function()
                while Config.AutoRebirth do
                    task.wait(1)
                    pcall(function()
                        game:GetService("ReplicatedStorage"):WaitForChild("Packages", 9e9):WaitForChild("Knit", 9e9):WaitForChild("Services", 9e9):WaitForChild("BaseService", 9e9):WaitForChild("RF", 9e9):WaitForChild("RequestRebirth", 9e9):InvokeServer()
                    end)
                end
            end)
        end
    end
})

TabAuto:Toggle({
    Title = "AH-6自动盘旋刷取",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.AutoHoop = state
        if state then
            task.spawn(function()
                local PlaneChecker = ReplicatedStorage.Remotes.PlaneChecker
                local hoopsFolder = workspace["Game Systems"].Hoops
                while Config.AutoHoop do
                    local plane = workspace["Game Systems"]["Helicopter Workspace"]:FindFirstChild("AH-6 Littlebird")
                    local root = plane and (plane.PrimaryPart or plane:FindFirstChild("MainPart") or plane:FindFirstChildWhichIsA("BasePart"))
                    if root then
                        for _, hoop in pairs(hoopsFolder:GetChildren()) do hoop:PivotTo(root.CFrame) end
                        PlaneChecker:FireServer()
                    end
                    task.wait(0.05)
                end
            end)
        end
    end
})

TabAuto:Toggle({
    Title = "自动建造",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.AutoBuy = state
        local function getMyTycoon()
            local tyf = workspace:WaitForChild("Tycoon"):WaitForChild("Tycoons")
            for _, tc in next, tyf:GetChildren() do
                local own = tc:FindFirstChild("Owner")
                if own and (own.Value == LocalPlayer or own.Value == LocalPlayer.Name or tostring(own.Value) == LocalPlayer.Name) then return tc end
            end
            return nil
        end
        local function isPurchasable(prt)
            if not prt or not prt:IsA("BasePart") then return false end
            local c = prt.Color
            return math.floor(c.R * 255 + 0.5) == 0 and math.floor(c.G * 255 + 0.5) == 255 and math.floor(c.B * 255 + 0.5) == 0
        end
        task.spawn(function()
            while Config.AutoBuy do
                task.wait(0.1)
                local chr = LocalPlayer.Character
                local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
                if not hrp then continue end
                local mty = getMyTycoon()
                if not mty then task.wait(2); continue end
                local ubf = mty:FindFirstChild("UnpurchasedButtons")
                if not ubf then continue end
                for _, btn in next, ubf:GetChildren() do
                    if not Config.AutoBuy then break end
                    local neo = btn:FindFirstChild("Neon")
                    if neo and isPurchasable(neo) and not btn:FindFirstChild("Mission") then
                        local targetPart = btn:FindFirstChild("Gradient") or neo
                        hrp.CFrame = targetPart.CFrame * CFrame.new(0, 1, 0)
                        task.wait(0.2)
                    end
                end
            end
        end)
    end
})

TabAuto:Toggle({
    Title = "自动复活",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.autoRevive = state
        if state then
            local REVIVE_PROMPT_TAG = "RevivePromptTag"
            for _, prompt in ipairs(workspace:GetDescendants()) do if prompt.Name == "RevivePrompt" then CollectionService:AddTag(prompt, REVIVE_PROMPT_TAG) end end
            workspace.DescendantAdded:Connect(function(descendant) if descendant.Name == "RevivePrompt" then CollectionService:AddTag(descendant, REVIVE_PROMPT_TAG) end end)
            local function triggerPrompt(prompt) if prompt.Parent then fireproximityprompt(prompt) end end
            task.spawn(function()
                while Config.autoRevive do
                    local tagged = CollectionService:GetTagged(REVIVE_PROMPT_TAG)
                    for _, prompt in ipairs(tagged) do task.spawn(triggerPrompt, prompt) end
                    task.wait()
                end
            end)
        end
    end
})

local TabWeapon = Window:Tab({
    Title = "武器修改",
    Icon = "wrench",
    Locked = false,
})

TabWeapon:Toggle({
    Title = "瞬间换弹/切枪且不减速",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        Config.modWeapons = state
        if state then
            local ACS = game:GetService("ReplicatedStorage").Configurations.ACS_Guns
            for _, GunFolder in pairs(ACS:GetChildren()) do
                local AnimModule = GunFolder:FindFirstChild("Animations")
                if not AnimModule then continue end
                local Anim = require(AnimModule)
                Anim.ReloadAnim = function() end
                Anim.ChamberAnim = function() end
                Anim.ChamberBKAnim = function() end
                Anim.EquipAnim = function(p1, p2, p3) Anim.IdleAnim(p1, p2, p3) end
                Anim.SprintAnim = function(p1, p2, p3) Anim.IdleAnim(p1, p2, p3) end
            end
        end
    end
})

local TabMisc = Window:Tab({
    Title = "杂项",
    Icon = "cog",
    Locked = false,
})

TabMisc:Toggle({
    Title = "无摔落伤害",
    Type = "Checkbox",
    Value = false,
    Callback = function(v) Config.block_Yisan = v end
})

TabMisc:Button({
    Title = "移除所有门",
    Callback = function()
        for _,v in pairs(workspace.Tycoon.Tycoons:GetChildren()) do
            for _,y in pairs(v.PurchasedObjects:GetChildren()) do
                if(y.Name:find("Door") or y.Name:find("Gate")) then y:Destroy() end
            end
        end
    end
})

TabMisc:Toggle({
    Title = "在死亡位置重生",
    Type = "Checkbox",
    Value = false,
    Callback = function(v) respawnAtDeathPosition = v end
})

TabMisc:Toggle({
    Title = "跳过死亡镜头",
    Type = "Checkbox",
    Value = false,
    Callback = function(kan)
        Config.KillCamSkipEnabled = kan
        local KillCamSkipEvent = ReplicatedStorage.Remotes:WaitForChild("KillCamSkipEvent")
        task.spawn(function()
            while Config.KillCamSkipEnabled do
                pcall(function() KillCamSkipEvent:FireServer() end)
                task.wait(0.4)
            end
        end)
    end
})

TabMisc:Toggle({
    Title = "免疫CRAM伤害",
    Type = "Checkbox",
    Value = false,
    Callback = function(v) Config.BlockCRAMHits = v end
})

TabMisc:Button({
    Title = "移除外观护甲与头盔",
    Callback = function()
        local character = LocalPlayer.Character
        for _, child in pairs(character:GetChildren()) do
            if child:IsA("Accessory") then
                child:Destroy()
            elseif child:IsA("BasePart") then
                if child.Name:find("Armor") then
                    if child:FindFirstChild("Mesh") then child.Mesh:Destroy() end
                elseif child.Name:find("Helmet") then
                    child:Destroy()
                end
            end
        end
    end
})

TabMisc:Button({
    Title = "重置角色",
    Callback = function()
        if LocalPlayer.Character then LocalPlayer.Character:BreakJoints() end
    end
})

TabMisc:Button({
    Title = "清除雾气",
    Callback = function()
        game.Lighting.FogStart = 3276634343
        game.Lighting.FogEnd = 3276734343
    end
})

TabMisc:Button({
    Title = "移除爆炸狙击特效",
    Callback = function()
        local v1 = ReplicatedStorage:WaitForChild("Remotes")
        if v1:FindFirstChild("ExplosionEffect") then Config.explosionConnection1 = v1.ExplosionEffect.OnClientEvent:Connect(function() end) end
        if v1:FindFirstChild("ExplosionEffectLocal") then Config.explosionConnection2 = v1.ExplosionEffectLocal.Event:Connect(function() end) end
        WindUI:Notify({
        })
    end
})