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
local LocalPlayer = Players.LocalPlayer

local REPO_OWNER = "yisanll"
local REPO_NAME = "XI-PRO"
local REPO_BRANCH = "main"
local RAW_BASE = "https://raw.githubusercontent.com/" .. REPO_OWNER .. "/" .. REPO_NAME .. "/" .. REPO_BRANCH .. "/"

local SCRIPTS = {
    { name = "真实家庭防御", file = "真实家庭防御.luau" },
    { name = "不要停止", file = "不要停止.luau" },
    { name = "躲避", file = "躲避.luau" },
    { name = "根深蒂固", file = "根深蒂固.luau" },
    { name = "生存于杀手", file = "生存于杀手.luau" },
    { name = "战争大亨", file = "战争大亨.luau" }
}

local function mirrorUrls(url)
    local path = url:gsub("^https://raw%.githubusercontent%.com/", "")
    return {
        url,
        "https://ghproxy.net/https://raw.githubusercontent.com/" .. path,
        "https://gh-proxy.com/https://raw.githubusercontent.com/" .. path,
        "https://ghfast.top/https://raw.githubusercontent.com/" .. path,
        "https://raw.gitmirror.com/" .. path
    }
end

local function fetchText(url)
    for _, u in ipairs(mirrorUrls(url)) do
        local ok, body = pcall(function()
            return game:HttpGet(u)
        end)
        if ok and type(body) == "string" and #body > 0 then
            return body
        end
    end
    return nil
end

local MENU_TAB = Window:Tab({
    Title = "脚本菜单",
    Icon = "layout-grid",
})

MENU_TAB:Paragraph({
    Title = "QQ群",
    Desc = "主群：1132882132\n备用：290979784",
})

local function openScript(name, file)
    local url = RAW_BASE .. file
    task.spawn(function()
        local src = fetchText(url)
        if not src then
            WindUI:Notify({ Title = "下载失败", Content = name, Duration = 2 })
            return
        end
        local chunk, err = loadstring(src)
        if not chunk then
            WindUI:Notify({ Title = "语法错误", Content = name, Duration = 2 })
            return
        end
        local ok = pcall(chunk)
        if ok then
            WindUI:Notify({ Title = "已加载", Content = name, Duration = 1 })
        else
            WindUI:Notify({ Title = "运行出错", Content = name, Duration = 2 })
        end
    end)
end

for _, item in ipairs(SCRIPTS) do
    pcall(function()
        MENU_TAB:Button({
            Title = item.name,
            Icon = "download",
            Callback = function()
                openScript(item.name, item.file)
            end
        })
    end)
end

Window:SelectTab(1)

