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
    Title = "V1.06",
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
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local lplr = LocalPlayer

getgenv().AutoLootTeleport = false
getgenv().KillAll = false
getgenv().AutoBreakFree = false
getgenv().ESP_Enabled = false 

local autoEscEnabled = false
local lastTeleportTime = 0
local cooldownDuration = 50
local autoRescueEnabled = false
local autoHealOthersEnabled = false

local function findFirstPart(parent)
    if parent:IsA("BasePart") then
        return parent
    end
    for _, child in ipairs(parent:GetChildren()) do
        local part = findFirstPart(child)
        if part then
            return part
        end
    end
    return nil
end

local function getInstancePosition(instance)
    if not instance then return nil end
    if instance:IsA("BasePart") then
        return instance.Position
    elseif instance:IsA("Model") then
        return instance:GetPivot().Position
    elseif instance:IsA("Folder") then
        local part = findFirstPart(instance)
        if part then
            return part.Position
        end
    end
    return nil
end

local function getCFrame(instance)
    if instance:IsA("BasePart") then
        return instance.CFrame
    elseif instance:IsA("Attachment") then
        return instance.WorldCFrame
    elseif instance:IsA("Model") then
        return instance:GetPivot()
    end
    return nil
end

local function isWounded(character)
    if not character then return false end
    for _, obj in ipairs(character:GetDescendants()) do
        if obj:IsA("BillboardGui") and obj.Enabled == true then
            local textLabel = obj:FindFirstChildOfClass("TextLabel", true)
            if textLabel and textLabel.Visible == true and string.find(string.upper(textLabel.Text), "HELP") then
                return true
            end
        end
    end
    if character == LocalPlayer.Character then
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if playerGui then
            for _, obj in ipairs(playerGui:GetDescendants()) do
                if obj:IsA("BillboardGui") and obj.Enabled == true and obj.Adornee and obj.Adornee:IsDescendantOf(character) then
                    local textLabel = obj:FindFirstChildOfClass("TextLabel", true)
                    if textLabel and textLabel.Visible == true and string.find(string.upper(textLabel.Text), "HELP") then
                        return true
                    end
                end
            end
        end
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.PlatformStand == true and humanoid.WalkSpeed <= 4 then
        return true
    end

    for name, value in pairs(character:GetAttributes()) do
        local nameLower = string.lower(name)
        if (string.find(nameLower, "wound") or string.find(nameLower, "down")) and value == true then
            return true
        end
    end
    
    return false
end

local function isSelfDowned()
    return isWounded(LocalPlayer.Character)
end

local function isSelfHealthy()
    local character = LocalPlayer.Character
    if not character then return false end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return false end
    return not isWounded(character)
end

local function isTargetDowned(player)
    return isWounded(player.Character)
end

local function getActiveMap()
    for _, child in ipairs(Workspace:GetChildren()) do
        local exits = child:FindFirstChild("Exits")
        if exits and (exits:IsA("Folder") or exits:IsA("Model")) then
            return child
        end
    end
    return nil
end

local function isPlayerInMap(player, activeMap)
    local character = player.Character
    if not character then return false end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local mapPos = getInstancePosition(activeMap)
    if not mapPos then return false end
    
    local distanceToMap = (root.Position - mapPos).Magnitude
    local nearMap = (distanceToMap < 2500)
    local farFromLobby = true
    local lobby = Workspace:FindFirstChild("_Lobby")
    if lobby then
        local lobbyPos = getInstancePosition(lobby)
        if lobbyPos then
            local distanceToLobby = (root.Position - lobbyPos).Magnitude
            if distanceToLobby < 250 then
                farFromLobby = false
            end
        end
    end
    
    return nearMap and farFromLobby
end

local function isLocalPlayerInGame()
    local activeMap = getActiveMap()
    if not activeMap then return false end
    return isPlayerInMap(LocalPlayer, activeMap)
end

local function findRandomLoot()
    local loots = {}
    for _, child in ipairs(Workspace:GetChildren()) do
        local lootSpawns = child:FindFirstChild("LootSpawns")
        if lootSpawns then
            for _, item in ipairs(lootSpawns:GetChildren()) do
                local success, pivot = pcall(function()
                    return item:GetPivot()
                end)
                if success and pivot then
                    table.insert(loots, pivot.Position)
                end
            end
        end
    end
    if #loots > 0 then
        return loots[math.random(1, #loots)]
    end
    return nil
end

local function findRescueTarget(activeMap)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            
            if root and humanoid and humanoid.Health > 0 then
                if not isTargetDowned(player) and isPlayerInMap(player, activeMap) then
                    return root
                end
            end
        end
    end
    return nil
end

local function findDownedTeammate(activeMap)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            
            if root and humanoid and humanoid.Health > 0 then
                if isTargetDowned(player) and isPlayerInMap(player, activeMap) then
                    return player, root
                end
            end
        end
    end
    return nil, nil
end

local function checkExitGatewayExists()
    for _, mapFolder in ipairs(Workspace:GetChildren()) do
        local exits = mapFolder:FindFirstChild("Exits")
        if exits and (exits:IsA("Folder") or exits:IsA("Model")) then
            for _, exitGateway in ipairs(exits:GetChildren()) do
                if exitGateway.Name == "ExitGateway" then
                    local trigger = exitGateway:FindFirstChild("Trigger")
                    if trigger then
                        local node = trigger:FindFirstChild("WorldNotificationNode")
                        if node then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

local function shouldInterruptLoot()
    if not isLocalPlayerInGame() then return false end

    if isSelfDowned() then
        return true
    end

    if autoRescueEnabled and isSelfDowned() then
        local activeMap = getActiveMap()
        if activeMap and findRescueTarget(activeMap) then
            return true
        end
    end

    if autoHealOthersEnabled and isSelfHealthy() then
        local activeMap = getActiveMap()
        if activeMap then
            local targetPlayer, targetRoot = findDownedTeammate(activeMap)
            if targetPlayer and targetRoot then
                return true
            end
        end
    end

    if autoEscEnabled then
        local currentTime = os.clock()
        if (currentTime - lastTeleportTime >= cooldownDuration) and checkExitGatewayExists() then
            return true
        end
    end

    return false
end

local function ApplyESP(plr)
    if plr == lplr then return end

    local function update()
        local char = plr.Character
        if not char then return end
        
        local highlight = char:FindFirstChild("TaffyHighlight")
        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.Name = "TaffyHighlight"
            highlight.Parent = char
        end
        highlight.FillColor = Color3.fromRGB(255, 50, 50)
        highlight.FillTransparency = 0.6
        highlight.OutlineTransparency = 0.2
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Enabled = getgenv().ESP_Enabled

        local nameTag = char:FindFirstChild("TaffyNameTag")
        if not nameTag then
            nameTag = Instance.new("BillboardGui")
            nameTag.Name = "TaffyNameTag"
            nameTag.Size = UDim2.new(0, 100, 0, 30)
            nameTag.AlwaysOnTop = true
            nameTag.Value = true
            nameTag.StudsOffset = Vector3.new(0, 2.2, 0)
            
            local textLabel = Instance.new("TextLabel")
            textLabel.Parent = nameTag
            textLabel.BackgroundTransparency = 1
            textLabel.Size = UDim2.new(1, 0, 1, 0)
            textLabel.Font = Enum.Font.GothamMedium
            textLabel.TextColor3 = Color3.new(1, 1, 1)
            textLabel.TextSize = 10
            textLabel.TextStrokeTransparency = 0.3
            textLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
            
            nameTag.Parent = char
        end
        
        local label = nameTag:FindFirstChildOfClass("TextLabel")
        if label then
            local myRoot = lplr.Character and lplr.Character:FindFirstChild("HumanoidRootPart")
            local targetRoot = char:FindFirstChild("HumanoidRootPart")
            local dist = (myRoot and targetRoot) and math.floor((targetRoot.Position - myRoot.Position).Magnitude) or 0
            
            label.Text = plr.Name .. " [" .. dist .. "m]"
            label.Visible = getgenv().ESP_Enabled
        end
    end

    task.spawn(function()
        while plr and plr.Parent do
            pcall(update)
            task.wait(0.5)
        end
    end)
end

for _, player in pairs(Players:GetPlayers()) do ApplyESP(player) end
Players.PlayerAdded:Connect(ApplyESP)

local function teleportToPosition(position)
    local char = lplr.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    hrp.CFrame = CFrame.new(position)
end

local function teleportToNode()
    local character = LocalPlayer.Character
    if not character then return false end
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return false end

    for _, mapFolder in ipairs(Workspace:GetChildren()) do
        local exits = mapFolder:FindFirstChild("Exits")
        if exits and (exits:IsA("Folder") or exits:IsA("Model")) then
            for _, exitGateway in ipairs(exits:GetChildren()) do
                if exitGateway.Name == "ExitGateway" then
                    local trigger = exitGateway:FindFirstChild("Trigger")
                    if trigger then
                        local node = trigger:FindFirstChild("WorldNotificationNode")
                        if node then
                            local targetCFrame = getCFrame(node)
                            if targetCFrame then
                                rootPart.CFrame = targetCFrame
                                return true
                            end
                        end
                    end
                end
            end
        end
    end
    return false
end

Workspace.ChildAdded:Connect(function(child)
    if child:FindFirstChild("Exits") then
        lastTeleportTime = 0
    end
end)

local CombatTab = Window:Tab({ Title = '功能', Icon = 'swords' })
Window:SelectTab(1)

CombatTab:Toggle({
    Title = "自动拾取",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        getgenv().AutoLootTeleport = state
        if state then
            task.spawn(function()
                while getgenv().AutoLootTeleport do
                    while getgenv().AutoLootTeleport and (shouldInterruptLoot() or not isLocalPlayerInGame()) do
                        task.wait(0.5)
                    end
                    if not getgenv().AutoLootTeleport then break end

                    local targetPos = findRandomLoot()
                    if targetPos then
                        teleportToPosition(targetPos)
                        task.wait(0.1)
                    else
                        task.wait(0.5)
                    end
                end
            end)
        end
    end
})

CombatTab:Toggle({
    Title = "全部击杀",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        getgenv().KillAll = state
        if state then
            task.spawn(function()
                while getgenv().KillAll do
                    local knife = lplr.Character and lplr.Character:FindFirstChild("Knife")
                    local event = knife and knife:FindFirstChild("KnifeSlashEvent")
                    if event then event:FireServer() end
                    task.wait(0.1)
                end
            end)
            task.spawn(function()
                while getgenv().KillAll do
                    for _, targetPlayer in ipairs(Players:GetPlayers()) do
                        if not getgenv().KillAll then break end
                        if targetPlayer ~= lplr and targetPlayer.Character then
                            local rootPart = lplr.Character and lplr.Character:FindFirstChild("HumanoidRootPart")
                            local targetRoot = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
                            if rootPart and targetRoot then rootPart.CFrame = targetRoot.CFrame * CFrame.new(0, 2, 0); task.wait(0.5) end
                        end
                    end
                    task.wait(0.1)
                end
            end)
        end
    end
})

CombatTab:Toggle({
    Title = "自动挣脱",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        getgenv().AutoBreakFree = state
        if state then
            task.spawn(function()
                local breakFreeEvent = ReplicatedStorage:FindFirstChild("BreakFree")
                while getgenv().AutoBreakFree do
                    if breakFreeEvent then breakFreeEvent:FireServer() end
                    task.wait(0.1)
                end
            end)
        end
    end
})

CombatTab:Toggle({
    Title = "自动逃生",
    Type = "Checkbox",
    Value = false,
    Callback = function(State)
        autoEscEnabled = State
    end
})

CombatTab:Toggle({
    Title = "自动呼救",
    Type = "Checkbox",
    Value = false,
    Callback = function(State)
        autoRescueEnabled = State
    end
})

CombatTab:Toggle({
    Title = "自动救队友",
    Type = "Checkbox",
    Value = false,
    Callback = function(State)
        autoHealOthersEnabled = State
    end
})

local speedEnabled = false
local speedValue = 16

local function applyWalkSpeed()
    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = speedEnabled and speedValue or 16
        end
    end
end

LocalPlayer.CharacterAdded:Connect(function(char)
    local humanoid = char:WaitForChild("Humanoid", 5)
    if humanoid then
        task.wait(0.5)
        if speedEnabled then
            humanoid.WalkSpeed = speedValue
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if speedEnabled then
            applyWalkSpeed()
        end
    end
end)

CombatTab:Toggle({
    Title = "启用加速",
    Type = "Checkbox",
    Value = false,
    Callback = function(State)
        speedEnabled = State
        applyWalkSpeed()
    end
})

CombatTab:Slider({
    Title = "移动速度",
    Step = 1,
    Value = {
        Min = 16,
        Max = 200,
        Default = 16,
    },
    Callback = function(Value)
        speedValue = Value
        if speedEnabled then
            applyWalkSpeed()
        end
    end
})

CombatTab:Toggle({
    Title = "透视",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        getgenv().ESP_Enabled = state
    end
})

task.spawn(function()
    while true do
        task.wait(0.5)
        if autoEscEnabled and isLocalPlayerInGame() then
            local currentTime = os.clock()
            if currentTime - lastTeleportTime >= cooldownDuration then
                local success = teleportToNode()
                if success then
                    lastTeleportTime = os.clock()
                end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if autoRescueEnabled and isSelfDowned() and isLocalPlayerInGame() then
            local activeMap = getActiveMap()
            if activeMap then
                local targetRoot = findRescueTarget(activeMap)
                if targetRoot then
                    local myChar = LocalPlayer.Character
                    if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                        rootPart = myChar:FindFirstChild("HumanoidRootPart")
                        if rootPart then
                            rootPart.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 2)
                        end
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if autoHealOthersEnabled and isSelfHealthy() and isLocalPlayerInGame() then
            local activeMap = getActiveMap()
            if activeMap then
                local targetPlayer, targetRoot = findDownedTeammate(activeMap)
                if targetPlayer and targetRoot then
                    local myChar = LocalPlayer.Character
                    if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                        rootPart = myChar:FindFirstChild("HumanoidRootPart")
                        while autoHealOthersEnabled and isSelfHealthy() and targetPlayer.Parent and isTargetDowned(targetPlayer) and isLocalPlayerInGame() do
                            if rootPart then
                                rootPart.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 0.5)
                            end
                            task.wait(0.15)
                        end
                    end
                end
            end
        end
    end
end)