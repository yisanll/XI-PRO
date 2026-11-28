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
    Title = "V1.00",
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
local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = {
    Enabled = false,
    Distance = 500,
    Interval = 0.1,
    TargetLocation = "Head",
    Trail = true
}

local function GetNil(Name, DebugId)
    for _, Object in getnilinstances() do
        if Object.Name == Name and Object:GetDebugId() == DebugId then
            return Object
        end
    end
    return nil
end

local NilCache = {}
local lastTrailAt = 0

local function GetNilCached(name, debugId)
    local cached = NilCache[debugId]
    if cached and cached.Parent then
        return cached
    end
    local obj = GetNil(name, debugId)
    if obj then
        NilCache[debugId] = obj
    end
    return obj
end

local function GetCurrentTool()
    local character = LocalPlayer.Character
    if not character then return nil end
    
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then
            return child
        end
    end
    return nil
end

local function GetToolStats(tool)
    if not tool then return nil, nil end
    
    local ammoCapacity = tool:FindFirstChild("AmmoCapacity")
    
    local ammoValue = ammoCapacity and ammoCapacity.Value or 5
    local fireValue = 0.001
    
    return ammoValue, fireValue
end

local function GetToolParts(tool)
    if not tool then return nil, nil, nil end
    
    local hold = tool:FindFirstChild("Hold")
    local sounds = hold and hold:FindFirstChild("Sounds")
    local meleeTrail = hold and hold:FindFirstChild("MeleeTrail")
    
    return hold, sounds, meleeTrail
end

local function IsPlayerAlive(player)
    if not player then return false end
    local character = player.Character
    if not character then return false end
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return false end
    return humanoid.Health > 0
end

local function IsCollidableObstacle(hitPart)
    if not hitPart then return false end
    if not hitPart.CanCollide then
        return false
    end
    local character = hitPart:FindFirstAncestorOfClass("Model")
    if character and character:FindFirstChildOfClass("Humanoid") then
        return false
    end
    return true
end

local function HasCover(startPos, endPos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, workspace.CurrentCamera}
    params.IgnoreWater = true
    
    local direction = (endPos - startPos)
    local distance = direction.Magnitude
    local rayResult = Workspace:Raycast(startPos, direction, params)
    
    if rayResult then
        local hit = rayResult.Instance
        if IsCollidableObstacle(hit) then
            if rayResult.Distance < distance - 1 then
                return true
            end
        end
    end
    return false
end

local function IsTeammate(player)
    if player == LocalPlayer then return true end
    
    if LocalPlayer.Team and player.Team then
        if LocalPlayer.Team == player.Team then
            return true
        end
    end
    if LocalPlayer.TeamColor and player.TeamColor then
        if LocalPlayer.TeamColor == player.TeamColor then
            return true
        end
    end
    
    local teamKeys = {"Team", "Faction", "Side", "TeamName", "Gang"}
    
    for _, key in ipairs(teamKeys) do
        local pAttr1 = LocalPlayer:GetAttribute(key)
        local pAttr2 = player:GetAttribute(key)
        if pAttr1 and pAttr2 and pAttr1 == pAttr2 then
            return true
        end
        
        if LocalPlayer.Character and player.Character then
            local cAttr1 = LocalPlayer.Character:GetAttribute(key)
            local cAttr2 = player.Character:GetAttribute(key)
            if cAttr1 and cAttr2 and cAttr1 == cAttr2 then
                return true
            end
        end
    end
    
    for _, key in ipairs(teamKeys) do
        local v1 = LocalPlayer:FindFirstChild(key)
        local v2 = player:FindFirstChild(key)
        if v1 and v2 and v1.Value == v2.Value then
            return true
        end
        
        local ls1 = LocalPlayer:FindFirstChild("leaderstats")
        local ls2 = player:FindFirstChild("leaderstats")
        if ls1 and ls2 then
            local lsv1 = ls1:FindFirstChild(key)
            local lsv2 = ls2:FindFirstChild(key)
            if lsv1 and lsv2 and lsv1.Value == lsv2.Value then
                return true
            end
        end
        
        if LocalPlayer.Character and player.Character then
            local cv1 = LocalPlayer.Character:FindFirstChild(key)
            local cv2 = player.Character:FindFirstChild(key)
            if cv1 and cv2 and cv1.Value == cv2.Value then
                return true
            end
        end
    end
    
    return false
end

local function GetExposedPart(targetChar, currentPos)
    local priorityList = {}
    
    if Config.TargetLocation == "Head" then
        priorityList = {
            "Head",
            "UpperTorso", "LowerTorso", "Torso", "HumanoidRootPart",
            "LeftArm", "RightArm", "LeftHand", "RightHand",
            "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"
        }
    else
        priorityList = {
            "UpperTorso", "LowerTorso", "Torso", "HumanoidRootPart",
            "LeftArm", "RightArm", "LeftHand", "RightHand",
            "LeftLeg", "RightLeg", "LeftFoot", "RightFoot",
            "Head"
        }
    end

    for _, partName in ipairs(priorityList) do
        local part = targetChar:FindFirstChild(partName)
        if part and part:IsA("BasePart") then
            if not HasCover(currentPos, part.Position) then
                return part
            end
        end
    end
    
    return nil
end

local function GetBestEnemy()
    local character = LocalPlayer.Character
    if not character then return nil, nil, nil end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return nil, nil, nil end
    
    local currentPos = rootPart.Position
    local bestTarget = nil
    local bestDistance = Config.Distance
    local bestPos = nil
    local bestVelocity = nil
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then
            continue
        end
        
        if not IsPlayerAlive(player) then
            continue
        end
        
        if IsTeammate(player) then
            continue
        end
        
        local targetChar = player.Character
        if not targetChar then continue end
        
        local enemyRoot = targetChar:FindFirstChild("HumanoidRootPart")
        if not enemyRoot then continue end
        
        local distance = (currentPos - enemyRoot.Position).Magnitude
        if distance > Config.Distance then
            continue
        end
        
        local exposedPart = GetExposedPart(targetChar, currentPos)
        if not exposedPart then
            continue
        end
        
        if distance < bestDistance then
            bestDistance = distance
            bestTarget = player
            bestPos = exposedPart.Position
            bestVelocity = enemyRoot.Velocity
        end
    end
    
    return bestTarget, bestPos, bestDistance, bestVelocity
end

local function GetTargetPositions()
    local target, targetPos, distance, velocity = GetBestEnemy()
    
    if target and targetPos then
        local predictTime = distance / 2000
        local predictedPos = targetPos + (velocity * predictTime)
        return predictedPos, predictedPos + Vector3.new(0, 0.3, 0), true
    end
    
    return nil, nil, false
end

local function CreateBulletTrail(startPos, endPos, color)
    color = color or Color3.fromRGB(0, 140, 255)
    local holder = Instance.new("Part")
    holder.Name = "BulletTrailHolder"
    holder.Anchored = true
    holder.CanCollide = false
    holder.CanQuery = false
    holder.CanTouch = false
    holder.Transparency = 1
    holder.Size = Vector3.new(0, 0, 0)
    holder.CFrame = CFrame.new(startPos)
    holder.Parent = workspace.CurrentCamera

    local attachment0 = Instance.new("Attachment")
    attachment0.Position = Vector3.new(0, 0, 0)
    attachment0.Parent = holder

    local attachment1 = Instance.new("Attachment")
    attachment1.Position = endPos - startPos
    attachment1.Parent = holder

    local beam = Instance.new("Beam")
    beam.Attachment0 = attachment0
    beam.Attachment1 = attachment1
    
    beam.Width0 = 0.04
    beam.Width1 = 0.04
    
    beam.LightEmission = 1
    beam.LightInfluence = 0
    
    beam.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, color),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(245, 250, 255)),
        ColorSequenceKeypoint.new(1, color)
    })
    
    beam.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(1, 0.4)
    })
    
    beam.Parent = holder

    local numberVal = Instance.new("NumberValue")
    numberVal.Value = 0.04
    local connection
    connection = numberVal.Changed:Connect(function(val)
        if beam and beam.Parent then
            beam.Width0 = val
            beam.Width1 = val
        else
            connection:Disconnect()
        end
    end)

    local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tween = TweenService:Create(numberVal, tweenInfo, {Value = 0})
    tween:Play()
    
    tween.Completed:Connect(function()
        connection:Disconnect()
        numberVal:Destroy()
        holder:Destroy()
    end)
end

local function FireShootEvent()
    local ShootEvent = ReplicatedStorage:FindFirstChild("ServerEvents")
    if ShootEvent then
        ShootEvent = ShootEvent:FindFirstChild("Shoot")
    end
    if not ShootEvent then return end
    
    local tool = GetCurrentTool()
    if not tool then return end
    
    local pos1, pos2, hasTarget = GetTargetPositions()
    if not hasTarget then return end
    
    if not IsPlayerAlive(LocalPlayer) then return end
    if not LocalPlayer.Character then return end
    
    local hold, sounds, meleeTrail = GetToolParts(tool)
    if not hold then return end
    
    local ammoCapacity, fireDelay = GetToolStats(tool)
    
    local camera = workspace.CurrentCamera
    if Config.Trail and camera then
        local now = os.clock()
        if now - lastTrailAt > 0.25 then
            lastTrailAt = now
            local localHead = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head")
            local origin = localHead and localHead.Position or camera.CFrame.Position
            CreateBulletTrail(origin, pos1)
        end
    end
    
    local shootArgs = {
        currentShots = 1,
        LoadedAnimations = true,
        hapticLeftTrigger = false,
        animationList = {
            boltCycleAnimation = GetNilCached("boltCycle", "0_2701986"),
            runAnimation = GetNilCached("run", "0_2701989"),
            aimAnimation = GetNilCached("aim", "0_2701983"),
            aimFireAnimation = GetNilCached("aimFire", "0_2701985"),
            meleeAnimation = GetNilCached("melee", "0_2701988"),
            hipFireAnimation = GetNilCached("hipFire", "0_2701987"),
            reloadAnimation = GetNilCached("reload", "0_2701984"),
            equipAnimation = GetNilCached("equip", "0_2701982")
        },
        Sounds = sounds,
        Character = LocalPlayer.Character,
        clientCanFire = true,
        handleAction = function(arg1, arg2, arg3)
            return
        end,
        LoadedEvents = true,
        Tool = tool,
        hapticRightTrigger = false,
        actionBinds = {
            Shoot = {true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2},
            Melee = {true, Enum.UserInputType.MouseButton3, Enum.KeyCode.V, Enum.KeyCode.ButtonB},
            Aim = {true, Enum.UserInputType.MouseButton2, Enum.KeyCode.Q, Enum.KeyCode.ButtonL2},
            Perspective = {true, Enum.KeyCode.E, Enum.KeyCode.ButtonR3},
            Reload = {true, Enum.KeyCode.R, Enum.KeyCode.ButtonX}
        },
        isVibrationSupported = true,
        meleeTrail = meleeTrail,
        Player = LocalPlayer,
        hapticLeftHand = false,
        RecoilPattern = {
            {ammoCapacity, fireDelay, -1, 0, -0},
            {ammoCapacity, fireDelay, -1, 0, 0},
            {ammoCapacity, fireDelay, 0, 0}
        },
        Cycle = true,
        resetBool = {
            meleeHoldRepeat = false,
            shootHoldRepeat = false
        },
        hapticLarge = true,
        Camera = workspace.Camera,
        lastClick = tick(),
        hapticRightHand = false,
        hapticSmall = true,
        Tracer = true,
        TracerColor = Color3.fromRGB(0, 0, 255),
        TracerColour = Color3.fromRGB(0, 0, 255),
        BulletColor = Color3.fromRGB(0, 0, 255)
    }
    
    pcall(function()
        ShootEvent:FireServer(shootArgs, pos1, true, 1, {}, pos2)
    end)
end

local killLoopConnection = nil

local function StartKillLoop()
    if killLoopConnection then return end
    killLoopConnection = task.spawn(function()
        while Config.Enabled do
            pcall(FireShootEvent)
            task.wait(Config.Interval)
        end
    end)
end

local function StopKillLoop()
    if killLoopConnection then
        task.cancel(killLoopConnection)
        killLoopConnection = nil
    end
end

local function OnKillStateChanged(state)
    Config.Enabled = state
    if state then
        StartKillLoop()
    else
        StopKillLoop()
    end
end

local AimAssistConfig = {
    Enabled = false,
    Smoothness = 0.3,
    FOV = 90,
    TeamFilter = true,
    TargetPart = "Head",
    ShowFOV = true,
    FilterWalls = true
}

local FOVCircleGui = nil
local FOVCircleFrame = nil

local function CreateFOVCircle()
    if FOVCircleGui then
        FOVCircleGui:Destroy()
        FOVCircleGui = nil
        FOVCircleFrame = nil
    end
    
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not playerGui then return end
    
    FOVCircleGui = Instance.new("ScreenGui")
    FOVCircleGui.Name = "Aero_FOV_Gui"
    FOVCircleGui.ResetOnSpawn = false
    FOVCircleGui.Parent = playerGui
    
    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.new(1, 0, 1, 0)
    container.BackgroundTransparency = 1
    container.Parent = FOVCircleGui
    
    FOVCircleFrame = Instance.new("Frame")
    FOVCircleFrame.Name = "FOVCircle"
    FOVCircleFrame.BackgroundTransparency = 1
    FOVCircleFrame.Size = UDim2.new(0, 200, 0, 200)
    FOVCircleFrame.Position = UDim2.new(0.5, -100, 0.5, -100)
    FOVCircleFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    FOVCircleFrame.Parent = container
    FOVCircleFrame.Visible = false
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = FOVCircleFrame
    
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = 0.5
    stroke.Parent = FOVCircleFrame
    
    return FOVCircleFrame
end

local function UpdateFOVCircle()
    if not FOVCircleFrame then
        CreateFOVCircle()
    end
    
    if FOVCircleFrame then
        FOVCircleFrame.Visible = AimAssistConfig.Enabled and AimAssistConfig.ShowFOV
        
        local camera = workspace.CurrentCamera
        if camera then
            local viewportSize = camera.ViewportSize
            local fovScale = AimAssistConfig.FOV / 120
            local size = math.clamp(viewportSize.X * 0.12 * fovScale, 30, 600)
            FOVCircleFrame.Size = UDim2.new(0, size, 0, size)
            FOVCircleFrame.Position = UDim2.new(0.5, -size/2, 0.5, -size/2)
        end
    end
end

local function GetTargetPartPosition(targetChar)
    local partName = AimAssistConfig.TargetPart
    local part = targetChar:FindFirstChild(partName)
    
    if part and part:IsA("BasePart") then
        return part.Position
    end
    
    local fallbacks = {"Head", "HumanoidRootPart", "UpperTorso", "Torso"}
    for _, name in ipairs(fallbacks) do
        local p = targetChar:FindFirstChild(name)
        if p and p:IsA("BasePart") then
            return p.Position
        end
    end
    return nil
end

local function GetAimTarget()
    local character = LocalPlayer.Character
    if not character then return nil, nil end
    
    local camera = workspace.CurrentCamera
    if not camera then return nil, nil end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return nil, nil end
    
    local currentPos = rootPart.Position
    local viewportSize = camera.ViewportSize
    local centerX = viewportSize.X / 2
    local centerY = viewportSize.Y / 2
    
    local fovThreshold = (AimAssistConfig.FOV / 120) * 0.45
    
    local bestTarget = nil
    local bestScore = math.huge
    local bestPosition = nil
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not IsPlayerAlive(player) then continue end
        
        if AimAssistConfig.TeamFilter and IsTeammate(player) then
            continue
        end
        
        local targetChar = player.Character
        if not targetChar then continue end
        
        local targetPos = GetTargetPartPosition(targetChar)
        if not targetPos then continue end
        
        local distance3D = (currentPos - targetPos).Magnitude
        if distance3D > Config.Distance then
            continue
        end
        
        if AimAssistConfig.FilterWalls and HasCover(currentPos, targetPos) then
            continue
        end
        
        local screenPos, onScreen = camera:WorldToViewportPoint(targetPos)
        if not onScreen then continue end
        
        local dx = screenPos.X - centerX
        local dy = screenPos.Y - centerY
        local distFromCenter = math.sqrt(dx * dx + dy * dy)
        local maxDimension = math.max(viewportSize.X, viewportSize.Y)
        local normalizedDist = distFromCenter / maxDimension
        
        if normalizedDist > fovThreshold then
            continue
        end
        
        local score = distance3D * 0.3 + normalizedDist * 500
        
        if score < bestScore then
            bestScore = score
            bestTarget = player
            bestPosition = targetPos
        end
    end
    
    return bestTarget, bestPosition
end

local function SmoothAim(targetPos)
    if not targetPos then return end
    
    local camera = workspace.CurrentCamera
    if not camera then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local cameraPos = camera.CFrame.Position
    local targetCFrame = CFrame.lookAt(cameraPos, targetPos)
    
    local smoothFactor = math.clamp(AimAssistConfig.Smoothness, 0.05, 1)
    if smoothFactor >= 1 then
        camera.CFrame = targetCFrame
    else
        local currentCFrame = camera.CFrame
        local lerpCFrame = currentCFrame:Lerp(targetCFrame, smoothFactor)
        camera.CFrame = lerpCFrame
    end
end

task.spawn(function()
    while true do
        task.wait()
        
        if AimAssistConfig.Enabled then
            pcall(function()
                local target, targetPos = GetAimTarget()
                if target and targetPos then
                    SmoothAim(targetPos)
                end
            end)
        end
        
        UpdateFOVCircle()
    end
end)

game:GetService("RunService").RenderStepped:Connect(function()
    if AimAssistConfig.Enabled and AimAssistConfig.ShowFOV then
        UpdateFOVCircle()
    end
end)

local ESPConfig = {
    Enabled = false,
    TeamFilter = true,
    ShowNames = true,
    ShowDistance = true,
    ShowBox = true,
    ShowVisibility = true,
    
    EnemyColor = Color3.fromRGB(255, 30, 30),
    TeamColor = Color3.fromRGB(30, 255, 30)
}

local function ClearESP(character)
    if not character then return end
    local existingHighlight = character:FindFirstChild("Aero_ESP_Highlight")
    if existingHighlight then existingHighlight:Destroy() end
    local head = character:FindFirstChild("Head")
    if head then
        local existingGui = head:FindFirstChild("Aero_ESP_Gui")
        if existingGui then existingGui:Destroy() end
    end
end

local function ApplyESP(player)
    if player == LocalPlayer then return end
    
    local character = player.Character
    if not character then return end
    if not IsPlayerAlive(player) then
        ClearESP(character)
        return
    end

    local isTeam = IsTeammate(player)
    if ESPConfig.TeamFilter and isTeam then
        ClearESP(character)
        return
    end

    local espColor = isTeam and ESPConfig.TeamColor or ESPConfig.EnemyColor

    if ESPConfig.ShowBox then
        local highlight = character:FindFirstChild("Aero_ESP_Highlight")
        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.Name = "Aero_ESP_Highlight"
            highlight.Parent = character
        end
        highlight.FillColor = espColor
        highlight.FillTransparency = 0.5
        highlight.OutlineColor = espColor
        highlight.OutlineTransparency = 0
        highlight.Enabled = ESPConfig.Enabled
    else
        local existingHighlight = character:FindFirstChild("Aero_ESP_Highlight")
        if existingHighlight then existingHighlight:Destroy() end
    end

    local head = character:FindFirstChild("Head")
    if head and (ESPConfig.ShowNames or ESPConfig.ShowDistance or ESPConfig.ShowVisibility) then
        local gui = head:FindFirstChild("Aero_ESP_Gui")
        local textLabel
        if not gui then
            gui = Instance.new("BillboardGui")
            gui.Name = "Aero_ESP_Gui"
            gui.Adornee = head
            gui.Size = UDim2.new(0, 150, 0, 35)
            gui.StudsOffset = Vector3.new(0, 2.8, 0)
            gui.AlwaysOnTop = true
            
            textLabel = Instance.new("TextLabel")
            textLabel.Name = "Label"
            textLabel.BackgroundTransparency = 1
            textLabel.Size = UDim2.new(1, 0, 1, 0)
            textLabel.Font = Enum.Font.SourceSansBold
            textLabel.TextSize = 9
            textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            textLabel.TextStrokeTransparency = 0.3
            textLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
            textLabel.RichText = true
            textLabel.Parent = gui
            gui.Parent = head
        else
            textLabel = gui:FindFirstChild("Label")
        end

        if textLabel then
            textLabel.TextSize = 9
            textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            textLabel.Visible = ESPConfig.Enabled

            local visibleStr = ""
            if ESPConfig.ShowVisibility then
                local camera = workspace.CurrentCamera
                local localChar = LocalPlayer.Character
                local localHead = localChar and localChar:FindFirstChild("Head")
                local startPos = camera and camera.CFrame.Position or (localHead and localHead.Position)
                
                if startPos then
                    local isObstructed = HasCover(startPos, head.Position)
                    if isObstructed then
                        visibleStr = '<font size="8" color="#ff3030">Invisible</font>\n'
                    else
                        visibleStr = '<font size="8" color="#30ff6a">Visible</font>\n'
                    end
                end
            end

            local nameStr = ESPConfig.ShowNames and player.Name or ""
            local distStr = ""
            if ESPConfig.ShowDistance and LocalPlayer.Character then
                local myHrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local targetHrp = character:FindFirstChild("HumanoidRootPart")
                if myHrp and targetHrp then
                    local distance = (myHrp.Position - targetHrp.Position).Magnitude
                    distStr = string.format(" [%dM]", math.floor(distance))
                end
            end
            textLabel.Text = visibleStr .. nameStr .. distStr
        end
    else
        if head then
            local existingGui = head:FindFirstChild("Aero_ESP_Gui")
            if existingGui then existingGui:Destroy() end
        end
    end
end

RunService.RenderStepped:Connect(function()
    if not ESPConfig.Enabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Character then
                ClearESP(player.Character)
            end
        end
        return
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            ApplyESP(player)
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    if player.Character then
        ClearESP(player.Character)
    end
end)

local Tab = Window:Tab({
    Title = "主要功能",
    Icon = "sparkles",
    Locked = false,
})
Window:SelectTab(1)

Tab:Toggle({
    Title = "静默自瞄（击杀循环）",
    Type = "Checkbox",
    Value = Config.Enabled,
    Callback = OnKillStateChanged
})

Tab:Dropdown({
    Title = "目标部位",
    Values = { "头部", "身体" },
    Value = "头部",
    Multi = false,
    AllowNone = false,
    Callback = function(selected)
        local selection = type(selected) == "table" and selected[1] or selected
        if selection == "头部" then
            Config.TargetLocation = "Head"
        elseif selection == "身体" then
            Config.TargetLocation = "Torso"
        end
    end
})

Tab:Slider({
    Title = "射击距离",
    Step = 10,
    Value = {
        Min = 50,
        Max = 1000,
        Default = Config.Distance,
    },
    Callback = function(value)
        Config.Distance = value
    end
})

Tab:Slider({
    Title = "射击间隔",
    Step = 0.05,
    Value = {
        Min = 0.05,
        Max = 3.00,
        Default = Config.Interval,
    },
    Callback = function(value)
        Config.Interval = value
    end
})

Tab:Toggle({
    Title = "弹道特效",
    Type = "Checkbox",
    Value = Config.Trail,
    Callback = function(state)
        Config.Trail = state
    end
})

local AutoReloadConfig = {
    Enabled = true,
    ReloadThreshold = 0,
    Reloading = false
}

local lastMaxAmmo = nil
local AmmoSlider = nil

local ammoLabelCache = nil

local function ParseAmmoText(text)
    if type(text) ~= "string" then
        return nil, nil
    end
    local a, b = text:match("(%d+)%s*[/／]%s*(%d+)")
    if a and b then
        local cur, max = tonumber(a), tonumber(b)
        if cur and max and max <= 500 and cur <= max then
            return cur, max
        end
    end
    return nil, nil
end

local CapacityNames = {
    AmmoCapacity = true,
    AmmoMax = true,
    MaxAmmo = true,
    MagazineSize = true,
    MagSize = true,
    AmmoMaxCapacity = true,
    clipSize = true,
    ClipSize = true
}

local function GetCapacityFromTool(tool)
    if not tool then
        return nil
    end
    for name in pairs(CapacityNames) do
        local v = tool:FindFirstChild(name, true)
        if v and (v:IsA("NumberValue") or v:IsA("IntValue")) then
            return v.Value
        end
    end
    for _, d in ipairs(tool:GetDescendants()) do
        if (d:IsA("NumberValue") or d:IsA("IntValue")) then
            local lower = d.Name:lower()
            if lower:find("capacity") or lower:find("max") and lower:find("ammo") or lower:find("mag") then
                if not lower:find("current") then
                    return d.Value
                end
            end
        end
    end
    return nil
end

local function GetAmmoFromTool(tool)
    if not tool then
        return nil, nil
    end
    local capacity = GetCapacityFromTool(tool)
    for _, key in ipairs({ "Ammo", "CurrentAmmo", "AmmoValue", "ammo", "AmmoCount" }) do
        local v = tool:GetAttribute(key)
        if type(v) == "number" then
            return v, capacity or v
        end
    end
    for _, d in ipairs(tool:GetDescendants()) do
        if (d:IsA("NumberValue") or d:IsA("IntValue")) then
            local lower = d.Name:lower()
            if lower:find("ammo") and not lower:find("cap") and not lower:find("max") and not lower:find("mag") then
                return d.Value, capacity or d.Value
            end
        end
    end
    return nil, nil
end

local function GetAmmoDataFromUI()
    if ammoLabelCache and ammoLabelCache.Parent and ammoLabelCache.Visible then
        local cur, max = ParseAmmoText(ammoLabelCache.Text)
        if cur then
            return cur, max
        end
    end
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if playerGui then
        for _, gui in ipairs(playerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Enabled then
                for _, label in ipairs(gui:GetDescendants()) do
                    if label:IsA("TextLabel") and label.Visible then
                        local cur, max = ParseAmmoText(label.Text)
                        if cur then
                            ammoLabelCache = label
                            return cur, max
                        end
                    end
                end
            end
        end
    end
    return nil, nil
end

local function FindReloadRemote()
    local rs = ReplicatedStorage
    local candidates = {
        function()
            local folder = rs:FindFirstChild("ServerEvents")
            return folder and folder:FindFirstChild("Reload")
        end,
        function()
            local folder = rs:FindFirstChild("Events")
            return folder and folder:FindFirstChild("Reload")
        end,
        function()
            for _, d in ipairs(rs:GetDescendants()) do
                if d:IsA("RemoteEvent") and d.Name:lower():find("reload") then
                    return d
                end
            end
            return nil
        end
    }
    for _, fn in ipairs(candidates) do
        local ok, remote = pcall(fn)
        if ok and remote then
            return remote
        end
    end
    return nil
end

local function ExecuteAutoReload(tool)
    local ReloadEvent = FindReloadRemote()
    if not ReloadEvent then return end

    local _, sounds, meleeTrail = GetToolParts(tool)
    
    local reloadArgs = {
        {
            resetBool = {
                meleeHoldRepeat = false,
                shootHoldRepeat = false
            },
            LoadedAnimations = true,
            animationList = {
                equipAnimation = GetNilCached("equip", "0_2701982") or Instance.new("Animation"),
                runAnimation = GetNilCached("run", "0_2701989") or Instance.new("Animation"),
                boltCycleAnimation = GetNilCached("boltCycle", "0_2701986") or Instance.new("Animation"),
                aimFireAnimation = GetNilCached("aimFire", "0_2701985") or Instance.new("Animation"),
                meleeAnimation = GetNilCached("melee", "0_2701988") or Instance.new("Animation"),
                reloadAnimation = GetNilCached("reload", "0_2701984") or Instance.new("Animation"),
                hipFireAnimation = GetNilCached("hipFire", "0_2701987") or Instance.new("Animation"),
                aimAnimation = GetNilCached("aim", "0_2701983") or Instance.new("Animation")
            },
            Sounds = sounds,
            clientCanFire = true,
            LoadedEvents = true,
            Tool = tool,
            isVibrationSupported = false,
            RepeatCount = 1,
            actionBinds = {
                Shoot = {true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2},
                Melee = {true, Enum.UserInputType.MouseButton3, Enum.KeyCode.V, Enum.KeyCode.ButtonB},
                Aim = {true, Enum.UserInputType.MouseButton2, Enum.KeyCode.Q, Enum.KeyCode.ButtonL2},
                Perspective = {true, Enum.KeyCode.E, Enum.KeyCode.ButtonR3},
                Reload = {true, Enum.KeyCode.R, Enum.KeyCode.ButtonX}
            },
            meleeTrail = meleeTrail,
            Repeats = 0,
            RecoilPattern = {
                {1, 10, -1, 0.77, -0.1},
                {6, 5, -1, 0.77, -0.6666666666666666},
                {11, 5, -1, 0.77, 0.6666666666666666}
            },
            Camera = workspace.CurrentCamera,
            Cycle = false,
            Player = LocalPlayer,
            currentShots = 1,
            lastClick = tick(),
            Character = LocalPlayer.Character,
            handleAction = function() end
        }
    }

    local invoked = pcall(function()
        ReloadEvent:InvokeServer(unpack(reloadArgs))
    end)
    if not invoked then
        pcall(function()
            ReloadEvent:FireServer(unpack(reloadArgs))
        end)
    end
end

local lastReloadAt = 0
task.spawn(function()
    while true do
        task.wait(0.2)

        local tool = GetCurrentTool()
        local currentAmmo, maxAmmo = GetAmmoFromTool(tool)
        if not currentAmmo then
            currentAmmo, maxAmmo = GetAmmoDataFromUI()
        end

        if maxAmmo then
            if maxAmmo ~= lastMaxAmmo then
                lastMaxAmmo = maxAmmo
                if AmmoSlider then
                    pcall(function()
                        AmmoSlider:SetMax(maxAmmo)
                        if AutoReloadConfig.ReloadThreshold > maxAmmo then
                            AutoReloadConfig.ReloadThreshold = maxAmmo
                            AmmoSlider:Set(maxAmmo)
                        end
                    end)
                end
            end
        end

        if AutoReloadConfig.Enabled and tool and currentAmmo then
            if currentAmmo <= AutoReloadConfig.ReloadThreshold and os.clock() - lastReloadAt > 2 then
                lastReloadAt = os.clock()
                ExecuteAutoReload(tool)
            end
        end
    end
end)

Tab:Toggle({
    Title = "自动换弹",
    Type = "Checkbox",
    Value = AutoReloadConfig.Enabled,
    Callback = function(state)
        AutoReloadConfig.Enabled = state
    end
})

AmmoSlider = Tab:Slider({
    Title = "换弹阈值",
    Step = 1,
    Value = {
        Min = 0,
        Max = 5,
        Default = AutoReloadConfig.ReloadThreshold,
    },
    Callback = function(value)
        AutoReloadConfig.ReloadThreshold = value
    end
})

local ESPTab = Window:Tab({
    Title = "透视",
    Icon = "sparkles",
    Locked = false,
})

ESPTab:Toggle({
    Title = "启用透视",
    Type = "Checkbox",
    Value = ESPConfig.Enabled,
    Callback = function(state)
        ESPConfig.Enabled = state
    end
})

ESPTab:Toggle({
    Title = "显示可见状态",
    Type = "Checkbox",
    Value = ESPConfig.ShowVisibility,
    Callback = function(state)
        ESPConfig.ShowVisibility = state
    end
})

ESPTab:Toggle({
    Title = "队伍过滤",
    Type = "Checkbox",
    Value = ESPConfig.TeamFilter,
    Callback = function(state)
        ESPConfig.TeamFilter = state
    end
})

ESPTab:Toggle({
    Title = "显示名字",
    Type = "Checkbox",
    Value = ESPConfig.ShowNames,
    Callback = function(state)
        ESPConfig.ShowNames = state
    end
})

ESPTab:Toggle({
    Title = "显示距离",
    Type = "Checkbox",
    Value = ESPConfig.ShowDistance,
    Callback = function(state)
        ESPConfig.ShowDistance = state
    end
})

ESPTab:Toggle({
    Title = "高亮描边（方框）",
    Type = "Checkbox",
    Value = ESPConfig.ShowBox,
    Callback = function(state)
        ESPConfig.ShowBox = state
    end
})

local AimTab = Window:Tab({
    Title = "自瞄",
    Icon = "crosshair",
    Locked = false,
})

AimTab:Toggle({
    Title = "启用自瞄",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        AimAssistConfig.Enabled = state
        if not state and FOVCircleFrame then
            FOVCircleFrame.Visible = false
        else
            UpdateFOVCircle()
        end
    end
})

AimTab:Slider({
    Title = "平滑度",
    Step = 0.05,
    Value = {
        Min = 0.05,
        Max = 1.00,
        Default = AimAssistConfig.Smoothness,
    },
    Callback = function(value)
        AimAssistConfig.Smoothness = value
    end
})

AimTab:Slider({
    Title = "视野大小",
    Step = 5,
    Value = {
        Min = 10,
        Max = 180,
        Default = AimAssistConfig.FOV,
    },
    Callback = function(value)
        AimAssistConfig.FOV = value
        UpdateFOVCircle()
    end
})

AimTab:Dropdown({
    Title = "目标部位",
    Values = {"Head", "HumanoidRootPart", "UpperTorso", "Torso"},
    Value = "Head",
    Multi = false,
    AllowNone = false,
    Callback = function(selected)
        local selection = type(selected) == "table" and selected[1] or selected
        AimAssistConfig.TargetPart = selection
    end
})

AimTab:Toggle({
    Title = "队伍过滤",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        AimAssistConfig.TeamFilter = state
    end
})

AimTab:Toggle({
    Title = "墙体检测",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        AimAssistConfig.FilterWalls = state
    end
})

AimTab:Toggle({
    Title = "显示视野圈",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        AimAssistConfig.ShowFOV = state
        if not state and FOVCircleFrame then
            FOVCircleFrame.Visible = false
        else
            UpdateFOVCircle()
        end
    end
})