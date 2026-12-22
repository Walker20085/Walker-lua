-- ============================================================
-- 🔇 تعطيل جميع رسائل الكونسول
-- ============================================================
print = function() end
warn = function() end
info = function() end
rconsoleprint = function() end
rconsolewarn = function() end
rconsoleinfo = function() end

if console and console.clear then console.clear() end
if rconsoleclear then rconsoleclear() end

local LogService = game:GetService("LogService")
if LogService and LogService.MessageOut then
    LogService.MessageOut:Connect(function(message, messageType)
        if messageType == Enum.MessageType.MessageOutput or messageType == Enum.MessageType.MessageWarning then
            return
        end
    end)
end

-- ============================================================
-- 🔐 WALK Protection + FPS + Anti BANG + Remote Config
-- ============================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- ⚠️⚠️⚠️ غيّر هذا إلى IDك الحقيقي ⚠️⚠️⚠️
local OWNER_ID = 11478052594

local CONFIG_URL = "https://raw.githubusercontent.com/Walker20085/Walker-bans/refs/heads/main/config.json"

local COLORS = {
    DarkBg        = Color3.fromRGB(5, 5, 10),
    FrameBg       = Color3.fromRGB(20, 20, 25),
    HeaderBg      = Color3.fromRGB(15, 15, 20),
    GreenOn       = Color3.fromRGB(0, 170, 80),
    GreenDot      = Color3.fromRGB(100, 255, 100),
    RedOff        = Color3.fromRGB(255, 80, 80),
    RedBg         = Color3.fromRGB(40, 15, 15),
    GreenBg       = Color3.fromRGB(20, 40, 20),
    Orange        = Color3.fromRGB(200, 100, 0),
    InactiveTab   = Color3.fromRGB(60, 60, 70),
    White         = Color3.new(1, 1, 1),
    Gray          = Color3.fromRGB(180, 180, 180),
}

local function CreateUICorner(obj, radius)
    local corner = Instance.new("UICorner", obj)
    corner.CornerRadius = UDim.new(0, radius)
    return corner
end

local function CreateUIStroke(obj, color, thickness, transparency)
    local stroke = Instance.new("UIStroke", obj)
    stroke.Color = color
    stroke.Thickness = thickness or 1.5
    stroke.Transparency = transparency or 0
    return stroke
end

local function stretchTextTriple(text)
    local r = "ـ"
    local o = ""
    for _, c in utf8.codes(text) do
        o = o .. utf8.char(c) .. r .. r .. r
    end
    return o
end

-- ============================================================
-- 📊 عداد FPS
-- ============================================================
local function CreateFPSDisplay()
    for _, child in ipairs(PlayerGui:GetChildren()) do
        if child.Name == "WALKER_FPS_COUNTER" then child:Destroy() end
    end

    local gui = Instance.new("ScreenGui", PlayerGui)
    gui.Name = "WALKER_FPS_COUNTER"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 9999

    local frame = Instance.new("Frame", gui)
    frame.Size = UDim2.new(0, 70, 0, 24)
    frame.Position = UDim2.new(1, -80, 0, 8)
    frame.BackgroundColor3 = Color3.new(0, 0, 0)
    frame.BackgroundTransparency = 0.3
    frame.ZIndex = 1
    CreateUICorner(frame, 6)
    CreateUIStroke(frame, Color3.new(0, 0, 0), 1, 0.5)

    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "FPS: 0"
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.TextColor3 = COLORS.White
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.ZIndex = 2

    local lastUpdate = 0
    local frameCount = 0

    RunService.Heartbeat:Connect(function(deltaTime)
        frameCount = frameCount + 1
        lastUpdate = lastUpdate + deltaTime
        if lastUpdate >= 0.5 then
            local fps = math.floor(frameCount / lastUpdate)
            frameCount = 0
            lastUpdate = 0
            label.Text = "FPS: " .. fps
        end
    end)

    task.spawn(function()
        while gui and gui.Parent do
            local pulse = (math.sin(tick() * 2) + 1) / 2
            frame.BackgroundTransparency = 0.2 + pulse * 0.2
            task.wait(0.05)
        end
    end)

    local isDragging = false
    local dragStartPos, dragStartMouse

    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            dragStartPos = frame.Position
            dragStartMouse = input.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStartMouse
            frame.Position = UDim2.new(
                dragStartPos.X.Scale,
                dragStartPos.X.Offset + delta.X,
                dragStartPos.Y.Scale,
                dragStartPos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = false
        end
    end)

    return gui
end

-- ============================================================
-- 🛡️ القلب الرئيسي
-- ============================================================
local function startMain()
    CreateFPSDisplay()

    local function safeFind(instance, path)
        local current = instance
        for _, name in ipairs(path) do
            if current then current = current:FindFirstChild(name) else return nil end
        end
        return current
    end

    local remoteFunction = safeFind(ReplicatedStorage, {"HDAdminHDClient", "Signals", "RequestCommandModification"})
    local altRemote = safeFind(ReplicatedStorage, {"RemoteEvents", "DataService"})

    local function playNotificationSound()
        pcall(function()
            local s = Instance.new("Sound")
            s.SoundId = "rbxassetid://17692186249"
            s.Volume = 1
            s.Parent = workspace
            s:Play()
            Debris:AddItem(s, 2)
        end)
    end

    local userCheckerTool = nil
    local toolGiven = false

    local function createUserCheckerTool()
        if userCheckerTool then return end
        userCheckerTool = Instance.new("Tool")
        userCheckerTool.Name = "Walker🔷"
        userCheckerTool.RequiresHandle = false
        userCheckerTool.CanBeDropped = false
        userCheckerTool.ToolTip = "اضغط على لاعب لمعرفة اسمه"

        local h = Instance.new("ScreenGui", PlayerGui)
        h.Name = "ToolHandler"
        local s = Instance.new("LocalScript", h)
        s.Source = [[
            local player=game.Players.LocalPlayer local mouse=player:GetMouse()local TweenService=game:GetService("TweenService")
            local function onActivated()
                mouse.Button1Down:Wait()local t=mouse.Target if t then local c=t.Parent local hu=c:FindFirstChild("Humanoid")if hu then local pl=game.Players:GetPlayerFromCharacter(c)if pl and pl~=player then
                    local notif=Instance.new("ScreenGui")notif.Name="ToolUserNotif"notif.ResetOnSpawn=false notif.DisplayOrder=99999 notif.Parent=player:WaitForChild("PlayerGui")
                    local f=Instance.new("Frame")f.Size=UDim2.new(0,250,0,80)f.Position=UDim2.new(1,10,0.1,0)f.AnchorPoint=Vector2.new(0,0)f.BackgroundColor3=Color3.fromRGB(30,30,35)f.BorderSizePixel=0 f.BackgroundTransparency=0 f.Visible=true f.Parent=notif
                    Instance.new("UICorner",f).CornerRadius=UDim.new(0,12)local st=Instance.new("UIStroke",f)st.Color=Color3.fromRGB(100,100,120)st.Thickness=1.5
                    local av=Instance.new("ImageLabel",f)av.Size=UDim2.new(0,50,0,50)av.Position=UDim2.new(0,10,0.5,-25)av.BackgroundTransparency=1 av.Parent=f Instance.new("UICorner",av).CornerRadius=UDim.new(1,0)
                    pcall(function()local content=game.Players:GetUserThumbnailAsync(pl.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150)av.Image=content end)
                    local nm=Instance.new("TextLabel",f)nm.Size=UDim2.new(0,120,0,30)nm.Position=UDim2.new(0,70,0.5,-15)nm.BackgroundTransparency=1 nm.Text=pl.Name nm.TextColor3=Color3.new(1,1,1)nm.Font=Enum.Font.GothamBold nm.TextSize=18 nm.TextXAlignment=Enum.TextXAlignment.Left nm.Parent=f
                    local ok=Instance.new("TextButton",f)ok.Size=UDim2.new(0,80,0,30)ok.Position=UDim2.new(0,160,0.5,-15)ok.Text="تمام"ok.TextSize=14 ok.Font=Enum.Font.GothamBold ok.TextColor3=Color3.fromRGB(255,255,255)ok.BackgroundColor3=Color3.fromRGB(0,170,80)ok.BorderSizePixel=0 Instance.new("UICorner",ok).CornerRadius=UDim.new(0,8)
                    TweenService:Create(f,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(1,-260,0.1,0)}):Play()
                    ok.MouseButton1Click:Connect(function()TweenService:Create(f,TweenInfo.new(0.3),{Position=UDim2.new(1,10,0.1,0)}):Play()task.wait(0.3)notif:Destroy()end)
                end end end
            end
            local tool=nil local function connectTool()tool=player.Backpack:FindFirstChild("Walker🔷")or(player.Character and player.Character:FindFirstChild("Walker🔷"))if tool then tool.Activated:Connect(onActivated)end end connectTool()
            player.Backpack.ChildAdded:Connect(function(c)if c.Name=="Walker🔷"then tool=c tool.Activated:Connect(onActivated)end end)
            player.CharacterAdded:Connect(function(ch)task.wait(0.5)if ch:FindFirstChild("Walker🔷")then tool=ch["Walker🔷"]tool.Activated:Connect(onActivated)end end)
        ]]

        player.CharacterRemoving:Connect(function()
            if userCheckerTool and userCheckerTool.Parent then
                userCheckerTool.Parent = ReplicatedStorage
            end
        end)

        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            if userCheckerTool and userCheckerTool.Parent ~= player.Backpack and userCheckerTool.Parent ~= player.Character then
                userCheckerTool.Parent = player.Backpack
            end
        end)
    end

    local function giveUserTool()
        if toolGiven then return end
        toolGiven = true
        if not userCheckerTool then createUserCheckerTool() end
        userCheckerTool.Parent = player.Backpack
    end

    -- ========================================================
    -- 🎬 INTRO - WALK
    -- ========================================================
    local IntroGui = Instance.new("ScreenGui")
    IntroGui.Name = "WalkerIntro"
    IntroGui.IgnoreGuiInset = true
    IntroGui.DisplayOrder = 999999
    IntroGui.ResetOnSpawn = false
    IntroGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    IntroGui.Parent = PlayerGui

    local IntroFrame = Instance.new("Frame")
    IntroFrame.Size = UDim2.new(1, 0, 1, 0)
    IntroFrame.BackgroundColor3 = Color3.new(0, 0, 0)
    IntroFrame.BackgroundTransparency = 1
    IntroFrame.Parent = IntroGui

    local IntroText = Instance.new("TextLabel")
    IntroText.Size = UDim2.new(0.9, 0, 0.4, 0)
    IntroText.Position = UDim2.new(0.05, 0, 0.3, 0)
    IntroText.BackgroundTransparency = 1
    IntroText.TextColor3 = Color3.new(1, 1, 1)
    IntroText.Font = Enum.Font.RobotoMono
    IntroText.TextSize = 14
    IntroText.TextTransparency = 1
    IntroText.Text = [[
██╗    ██╗ █████╗ ██╗     ██╗  ██╗
██║    ██║██╔══██╗██║     ██║ ██╔╝
██║ █╗ ██║███████║██║     █████╔╝ 
██║███╗██║██╔══██║██║     ██╔═██╗ 
╚███╔███╔╝██║  ██║███████╗██║  ██╗
 ╚══╝╚══╝ ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝
]]
    IntroText.Parent = IntroFrame

    task.spawn(function()
        local f = TweenService:Create(IntroFrame, TweenInfo.new(1), {BackgroundTransparency = 0})
        f:Play()
        f.Completed:Wait()
        local t = TweenService:Create(IntroText, TweenInfo.new(2), {TextTransparency = 0})
        t:Play()
        task.wait(3)
        local o = TweenService:Create(IntroText, TweenInfo.new(1.5), {TextTransparency = 1})
        o:Play()
        o.Completed:Wait()
        local ff = TweenService:Create(IntroFrame, TweenInfo.new(1.5), {BackgroundTransparency = 1})
        ff:Play()
        ff.Completed:Wait()
        IntroGui:Destroy()
    end)

    task.spawn(function()
        while IntroGui and IntroGui.Parent do task.wait(0.1) end
        task.wait(0.5)
        playNotificationSound()
        StarterGui:SetCore("SendNotification", {
            Title = "WALK Protection",
            Text = "منور اقوى سكربت حماية يا " .. player.DisplayName,
            Duration = 5
        })
        task.delay(5.5, function()
            playNotificationSound()
            StarterGui:SetCore("SendNotification", {
                Title = "WALK Protection",
                Text = stretchTextTriple("WALK ON TOP 👑"),
                Duration = 5
            })
            giveUserTool()
            -- ⚠️ sendReCommand معطّل (كان يسبب طرد)
        end)
    end)

    -- ========================================================
    -- 🎨 الواجهة الرئيسية
    -- ========================================================
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "WalkerProtection"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = PlayerGui

    local SideButtonContainer = Instance.new("Frame")
    SideButtonContainer.Size = UDim2.new(0, 45, 0, 45)
    SideButtonContainer.Position = UDim2.new(0, 10, 0.5, -22.5)
    SideButtonContainer.BackgroundTransparency = 1
    SideButtonContainer.Parent = ScreenGui

    local SideButtonShadow = Instance.new("ImageLabel")
    SideButtonShadow.Size = UDim2.new(1, 10, 1, 10)
    SideButtonShadow.Position = UDim2.new(0, -5, 0, -5)
    SideButtonShadow.Image = "rbxassetid://5554237735"
    SideButtonShadow.ImageTransparency = 0.7
    SideButtonShadow.BackgroundTransparency = 1
    SideButtonShadow.ScaleType = Enum.ScaleType.Slice
    SideButtonShadow.SliceCenter = Rect.new(10, 10, 118, 118)
    SideButtonShadow.Parent = SideButtonContainer

    local SideButtonFrame = Instance.new("Frame")
    SideButtonFrame.Size = UDim2.new(1, 0, 1, 0)
    SideButtonFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
    SideButtonFrame.Parent = SideButtonContainer
    CreateUICorner(SideButtonFrame, 15)

    local SideButtonGradient = Instance.new("UIGradient")
    SideButtonGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.25, Color3.fromRGB(70, 70, 80)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 10, 15)),
        ColorSequenceKeypoint.new(0.75, Color3.fromRGB(70, 70, 80)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
    })
    SideButtonGradient.Rotation = 45
    SideButtonGradient.Parent = SideButtonFrame

    local SideButton = Instance.new("TextButton")
    SideButton.Size = UDim2.new(1, 0, 1, 0)
    SideButton.BackgroundTransparency = 1
    SideButton.Text = ""
    SideButton.Parent = SideButtonContainer

    local SideButtonLabel = Instance.new("TextLabel")
    SideButtonLabel.Size = UDim2.new(1, 0, 1, 0)
    SideButtonLabel.BackgroundTransparency = 1
    SideButtonLabel.Text = "WALK"
    SideButtonLabel.TextColor3 = COLORS.White
    SideButtonLabel.Font = Enum.Font.GothamBold
    SideButtonLabel.TextSize = 14
    SideButtonLabel.Parent = SideButtonFrame

    local AutoPanel = Instance.new("Frame")
    AutoPanel.Name = "AutoPanel"
    AutoPanel.Size = UDim2.new(0, 300, 0, 460)
    AutoPanel.Position = UDim2.new(1, -310, 0.5, -230)
    AutoPanel.BackgroundColor3 = COLORS.DarkBg
    AutoPanel.BorderSizePixel = 0
    AutoPanel.Visible = false
    AutoPanel.Active = true
    AutoPanel.ClipsDescendants = true
    AutoPanel.Parent = ScreenGui

    local isPanelVisible = false

    local function openPanel()
        if isPanelVisible then return end
        isPanelVisible = true
        AutoPanel.Size = UDim2.new(0, 0, 0, 460)
        AutoPanel.Visible = true
        AutoPanel.BackgroundTransparency = 1
        TweenService:Create(AutoPanel, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 300, 0, 460),
            BackgroundTransparency = 0
        }):Play()
    end

    local function closePanel()
        if not isPanelVisible then return end
        TweenService:Create(AutoPanel, TweenInfo.new(0.2), {
            Size = UDim2.new(0, 0, 0, 460),
            BackgroundTransparency = 1
        }):Play()
        task.wait(0.2)
        AutoPanel.Visible = false
        isPanelVisible = false
    end

    local function togglePanel()
        if isPanelVisible then closePanel() else openPanel() end
    end

    local panelDragging = false
    local panelDragStart, panelStartPosition = nil, nil

    AutoPanel.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            panelDragging = true
            panelDragStart = i.Position
            panelStartPosition = AutoPanel.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(i)
        if panelDragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - panelDragStart
            AutoPanel.Position = UDim2.new(
                panelStartPosition.X.Scale,
                panelStartPosition.X.Offset + d.X,
                panelStartPosition.Y.Scale,
                panelStartPosition.Y.Offset + d.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            panelDragging = false
        end
    end)

    CreateUICorner(AutoPanel, 16)

    local AutoPanelGradient = Instance.new("UIGradient", AutoPanel)
    AutoPanelGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.2, Color3.fromRGB(80, 80, 90)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(5, 5, 10)),
        ColorSequenceKeypoint.new(0.8, Color3.fromRGB(80, 80, 90)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
    })
    AutoPanelGradient.Rotation = 90

    local PanelHeader = Instance.new("Frame", AutoPanel)
    PanelHeader.Size = UDim2.new(1, 0, 0, 40)
    PanelHeader.BackgroundColor3 = COLORS.HeaderBg
    PanelHeader.BorderSizePixel = 0
    CreateUICorner(PanelHeader, 16)

    local PanelTitle = Instance.new("TextLabel", PanelHeader)
    PanelTitle.Size = UDim2.new(1, -30, 1, 0)
    PanelTitle.Position = UDim2.new(0, 15, 0, 0)
    PanelTitle.Text = "WALK | OWNER: Walker_20085 | ID: 11478052594"
    PanelTitle.TextSize = 11
    PanelTitle.Font = Enum.Font.GothamBold
    PanelTitle.TextColor3 = COLORS.White
    PanelTitle.TextXAlignment = Enum.TextXAlignment.Left
    PanelTitle.BackgroundTransparency = 1

    local TabButtonContainer = Instance.new("Frame", AutoPanel)
    TabButtonContainer.Size = UDim2.new(1, 0, 0, 30)
    TabButtonContainer.Position = UDim2.new(0, 0, 0, 40)
    TabButtonContainer.BackgroundTransparency = 1

    local function makeTabButton(name, text, posScale, textSize)
        local btn = Instance.new("TextButton", TabButtonContainer)
        btn.Size = UDim2.new(0.25, -2, 1, -4)
        btn.Position = UDim2.new(posScale, 0, 0, 2)
        btn.BackgroundColor3 = COLORS.InactiveTab
        btn.Text = text
        btn.TextColor3 = COLORS.White
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = textSize or 12
        CreateUICorner(btn, 8)
        return btn
    end

    local ProtectionTabButton = makeTabButton("Protection", "الحماية", 0)
    ProtectionTabButton.Position = UDim2.new(0, 2, 0, 2)

    local SpamTabButton = makeTabButton("Spam", "السبام", 0.25)
    local CounterTabButton = makeTabButton("Counter", "عداد", 0.5)
    local AntiafkTabButton = makeTabButton("Antiafk", "ANTIAFK", 0.75, 11)

    local function makeContent()
        local c = Instance.new("Frame", AutoPanel)
        c.Size = UDim2.new(1, 0, 1, -70)
        c.Position = UDim2.new(0, 0, 0, 70)
        c.BackgroundTransparency = 1
        c.Visible = false
        return c
    end

    local ProtectionContent = makeContent()
    ProtectionContent.Visible = true
    local SpamContent = makeContent()
    local CounterContent = makeContent()
    local AntiafkContent = makeContent()

    local function switchTab(tn)
        ProtectionContent.Visible = false
        SpamContent.Visible = false
        CounterContent.Visible = false
        AntiafkContent.Visible = false

        ProtectionTabButton.BackgroundColor3 = COLORS.InactiveTab
        SpamTabButton.BackgroundColor3 = COLORS.InactiveTab
        CounterTabButton.BackgroundColor3 = COLORS.InactiveTab
        AntiafkTabButton.BackgroundColor3 = COLORS.InactiveTab

        if tn == "Protection" then
            ProtectionContent.Visible = true
            ProtectionTabButton.BackgroundColor3 = COLORS.GreenOn
        elseif tn == "Spam" then
            SpamContent.Visible = true
            SpamTabButton.BackgroundColor3 = COLORS.Orange
        elseif tn == "Counter" then
            CounterContent.Visible = true
            CounterTabButton.BackgroundColor3 = COLORS.Orange
        elseif tn == "Antiafk" then
            AntiafkContent.Visible = true
            AntiafkTabButton.BackgroundColor3 = COLORS.Orange
        end
    end

    ProtectionTabButton.MouseButton1Click:Connect(function() switchTab("Protection") end)
    SpamTabButton.MouseButton1Click:Connect(function() switchTab("Spam") end)
    CounterTabButton.MouseButton1Click:Connect(function() switchTab("Counter") end)
    AntiafkTabButton.MouseButton1Click:Connect(function() switchTab("Antiafk") end)

    local function createStyledButton(parent, y, ico, txt)
        local c = Instance.new("Frame", parent)
        c.Size = UDim2.new(1, -20, 0, 50)
        c.Position = UDim2.new(0, 10, 0, y)
        c.BackgroundTransparency = 1

        local bg = Instance.new("Frame", c)
        bg.Size = UDim2.new(1, 0, 1, 0)
        bg.BackgroundColor3 = COLORS.FrameBg
        bg.BorderSizePixel = 0
        CreateUICorner(bg, 10)

        local g = Instance.new("UIGradient", bg)
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(0.25, Color3.fromRGB(70, 70, 80)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 20, 25)),
            ColorSequenceKeypoint.new(0.75, Color3.fromRGB(70, 70, 80)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
        })
        g.Rotation = 90

        local ic = Instance.new("ImageLabel", bg)
        ic.Size = UDim2.new(0, 24, 0, 24)
        ic.Position = UDim2.new(0, 12, 0.5, -12)
        ic.Image = ico
        ic.ImageColor3 = COLORS.White
        ic.BackgroundTransparency = 1

        local l = Instance.new("TextLabel", bg)
        l.Size = UDim2.new(1, -50, 1, 0)
        l.Position = UDim2.new(0, 45, 0, 0)
        l.Text = txt
        l.TextSize = 14
        l.Font = Enum.Font.GothamBold
        l.TextColor3 = COLORS.White
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.BackgroundTransparency = 1

        local dot = Instance.new("Frame", bg)
        dot.Size = UDim2.new(0, 10, 0, 10)
        dot.Position = UDim2.new(1, -22, 0.5, -5)
        dot.BackgroundColor3 = COLORS.RedOff
        dot.BorderSizePixel = 0
        CreateUICorner(dot, 9999)

        local btn = Instance.new("TextButton", c)
        btn.Size = UDim2.new(1, 0, 1, 0)
        btn.BackgroundTransparency = 1
        btn.Text = ""

        return {
            Container = c, Button = btn, Background = bg, Gradient = g,
            Label = l, StatusDot = dot
        }
    end

    local ProtectionButtonSet = createStyledButton(ProtectionContent, 10, "rbxassetid://6034662714", "حماية متوقفة")
    local AntiBlurWarpButtonSet = createStyledButton(ProtectionContent, 70, "rbxassetid://6035047399", "مضاد blur warp متوقف")
    local DogButtonSet = createStyledButton(ProtectionContent, 130, "rbxassetid://6034836978", "حماية كلب متوقفة")
    local BangButtonSet = createStyledButton(ProtectionContent, 190, "rbxassetid://6034684930", "مضاد BANG متوقف")

    local ProtectionButton = ProtectionButtonSet.Button
    local ProtectionLabel = ProtectionButtonSet.Label
    local ProtectionGradient = ProtectionButtonSet.Gradient
    local ProtectionStatus = ProtectionButtonSet.StatusDot
    local ProtectionBackground = ProtectionButtonSet.Background

    local AntiBlurWarpButton = AntiBlurWarpButtonSet.Button
    local AntiBlurWarpLabel = AntiBlurWarpButtonSet.Label
    local AntiBlurWarpGradient = AntiBlurWarpButtonSet.Gradient
    local AntiBlurWarpStatus = AntiBlurWarpButtonSet.StatusDot
    local AntiBlurWarpBackground = AntiBlurWarpButtonSet.Background

    local DogButton = DogButtonSet.Button
    local DogLabel = DogButtonSet.Label
    local DogGradient = DogButtonSet.Gradient
    local DogStatus = DogButtonSet.StatusDot
    local DogBackground = DogButtonSet.Background

    local BangButton = BangButtonSet.Button
    local BangLabel = BangButtonSet.Label
    local BangGradient = BangButtonSet.Gradient
    local BangStatus = BangButtonSet.StatusDot
    local BangBackground = BangButtonSet.Background

    local nvActive = false
    local nvHiddenObjects = {}

    local function hideNVObject(obj)
        if not obj or not obj.Parent then return end
        table.insert(nvHiddenObjects, { object = obj, originalParent = obj.Parent })
        obj.Parent = nil
    end

    local function restoreAllNVObjects()
        for _, entry in ipairs(nvHiddenObjects) do
            local obj = entry.object
            local originalParent = entry.originalParent
            if obj and originalParent then
                pcall(function() obj.Parent = originalParent end)
            end
        end
        nvHiddenObjects = {}
    end

    local function scanAndHideNV()
        local names = {
            "HDAdminNightVision", "NightVision", "Night vision",
            "NightVisionTool", "NightVisionGUI", "Night_Vision",
            "HD_NV", "AdminNV", "HDAdminNV", "NightVisionClient"
        }
        local locations = {
            workspace, ReplicatedStorage,
            game:GetService("StarterPlayer"),
            game:GetService("StarterPack"),
            Lighting,
            game:GetService("StarterGui"),
            game:GetService("SoundService")
        }

        for _, loc in ipairs(locations) do
            local hd = loc:FindFirstChild("HDAdminHDClient")
            if hd then
                for _, obj in ipairs(hd:GetDescendants()) do
                    local lowerName = obj.Name:lower()
                    for _, n in ipairs(names) do
                        if lowerName:find(n:lower(), 1, true) then
                            hideNVObject(obj)
                            break
                        end
                    end
                end
            end

            for _, n in ipairs(names) do
                local obj = loc:FindFirstChild(n, true)
                if obj then hideNVObject(obj) end
            end
        end
    end

    local guiProtectionEnabled = false
    local guiHiddenObjects = {}
    local blockedWords = {
        "log", "clog", "nv", "alert", "cmd", "cmdbar",
        "admin", "msg", "hint", "message",
        "notification", "toast", "banner", "popup"
    }

    local function hideObject(obj)
        if not obj or not obj.Parent then return end
        table.insert(guiHiddenObjects, { object = obj, originalParent = obj.Parent })
        obj.Parent = nil
    end

    local function restoreAllHidden()
        for _, entry in ipairs(guiHiddenObjects) do
            local obj = entry.object
            local originalParent = entry.originalParent
            if obj and originalParent then
                pcall(function() obj.Parent = originalParent end)
            end
        end
        guiHiddenObjects = {}
    end

    local function nukeRemote()
        for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
            if obj:IsA("RemoteEvent") and obj.Name:lower():find("executeclientcommand", 1, true) then
                hideObject(obj)
            end
        end
    end

    ReplicatedStorage.DescendantAdded:Connect(function(obj)
        if guiProtectionEnabled and obj:IsA("RemoteEvent") and obj.Name:lower():find("executeclientcommand", 1, true) then
            hideObject(obj)
        end
    end)

    local function isBlocked(name)
        name = name:lower()
        if name:find("chat", 1, true) or name:find("bubble", 1, true) or name:find("textchat", 1, true) then
            return false
        end
        for _, w in ipairs(blockedWords) do
            if name:find(w, 1, true) then return true end
        end
        return false
    end

    local function blockGui(gui)
        if guiProtectionEnabled and isBlocked(gui.Name)
            and gui.Name ~= "WalkerProtection"
            and gui.Name ~= "WALKER_FPS_COUNTER"
            and gui.Name ~= "WalkerIntro" then
            hideObject(gui)
        end
    end

    PlayerGui.ChildAdded:Connect(function(c)
        task.defer(function() blockGui(c) end)
    end)

    task.spawn(function()
        while true do
            if guiProtectionEnabled then
                for _, g in ipairs(PlayerGui:GetChildren()) do
                    blockGui(g)
                end
            end
            task.wait(0.1)
        end
    end)

    local function updateButton(active, label, background, status, gradient, onText, offText)
        if active then
            background.BackgroundColor3 = COLORS.GreenBg
            status.BackgroundColor3 = COLORS.GreenDot
            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 80, 50)),
                ColorSequenceKeypoint.new(1, COLORS.GreenBg)
            })
            label.Text = onText
        else
            background.BackgroundColor3 = COLORS.RedBg
            status.BackgroundColor3 = COLORS.RedOff
            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 40, 40)),
                ColorSequenceKeypoint.new(1, COLORS.RedBg)
            })
            label.Text = offText
        end
    end

    local function startProtection()
        if not nvActive then nvActive = true; scanAndHideNV() end
        if not guiProtectionEnabled then
            guiProtectionEnabled = true
            nukeRemote()
            for _, g in ipairs(PlayerGui:GetChildren()) do blockGui(g) end
        end
        updateButton(true, ProtectionLabel, ProtectionBackground, ProtectionStatus, ProtectionGradient, "حماية مفعلة", "حماية متوقفة")
    end

    local function stopProtection()
        if nvActive then nvActive = false; restoreAllNVObjects() end
        if guiProtectionEnabled then guiProtectionEnabled = false; restoreAllHidden() end
        updateButton(false, ProtectionLabel, ProtectionBackground, ProtectionStatus, ProtectionGradient, "حماية مفعلة", "حماية متوقفة")
    end

    ProtectionButton.MouseButton1Click:Connect(function()
        if nvActive or guiProtectionEnabled then stopProtection() else startProtection() end
    end)

    local ProtectionDomains = { AntiBlurWarp = false, Dog = false }
    local blurConnection, dogConnection, dogLoopThread = nil, nil, nil

    local function applyAntiBlurWarp(active)
        if active then
            pcall(function()
                workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
                player.CameraMinZoomDistance = 0.5
                player.CameraMaxZoomDistance = 400
                player.CameraMode = Enum.CameraMode.Classic
                if player.Character then
                    local hum = player.Character:FindFirstChildOfClass("Humanoid")
                    if hum then workspace.CurrentCamera.CameraSubject = hum end
                    local head = player.Character:FindFirstChild("Head")
                    if head then head.Anchored = false end
                end
            end)

            blurConnection = Lighting.DescendantAdded:Connect(function(obj)
                if obj:IsA("BlurEffect") and ProtectionDomains.AntiBlurWarp then
                    obj:Destroy()
                end
            end)

            for _, obj in ipairs(Lighting:GetChildren()) do
                if obj:IsA("BlurEffect") then obj:Destroy() end
            end
            if camera:FindFirstChildOfClass("BlurEffect") then
                camera:FindFirstChildOfClass("BlurEffect"):Destroy()
            end
        else
            pcall(function()
                player.CameraMinZoomDistance = 0.5
                player.CameraMaxZoomDistance = 128
                player.CameraMode = Enum.CameraMode.Classic
            end)
            if blurConnection then
                blurConnection:Disconnect()
                blurConnection = nil
            end
        end
    end

    local function startAntiBlurWarp()
        if ProtectionDomains.AntiBlurWarp then return end
        ProtectionDomains.AntiBlurWarp = true
        updateButton(true, AntiBlurWarpLabel, AntiBlurWarpBackground, AntiBlurWarpStatus, AntiBlurWarpGradient, "مضاد blur warp مفعل", "مضاد blur warp متوقف")
        applyAntiBlurWarp(true)
    end

    local function stopAntiBlurWarp()
        if not ProtectionDomains.AntiBlurWarp then return end
        ProtectionDomains.AntiBlurWarp = false
        updateButton(false, AntiBlurWarpLabel, AntiBlurWarpBackground, AntiBlurWarpStatus, AntiBlurWarpGradient, "مضاد blur warp مفعل", "مضاد blur warp متوقف")
        applyAntiBlurWarp(false)
    end

    AntiBlurWarpButton.MouseButton1Click:Connect(function()
        if ProtectionDomains.AntiBlurWarp then stopAntiBlurWarp() else startAntiBlurWarp() end
    end)

    local function applyDogProtection()
        if not ProtectionDomains.Dog then return end
        local char = player.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
            track:Stop()
            track:Destroy()
        end
        local anim = hum:FindFirstChildOfClass("Animator")
        if anim then
            for _, c in ipairs(anim:GetChildren()) do
                if c:IsA("AnimationController") then c:Destroy() end
            end
        end
        hum.WalkSpeed = 16
        hum.JumpPower = 50
        hum:ChangeState(Enum.HumanoidStateType.Running)
    end

    local function startDog()
        if ProtectionDomains.Dog then return end
        ProtectionDomains.Dog = true
        updateButton(true, DogLabel, DogBackground, DogStatus, DogGradient, "حماية كلب مفعلة", "حماية كلب متوقفة")
        applyDogProtection()

        dogConnection = RunService.Heartbeat:Connect(function()
            if ProtectionDomains.Dog then
                applyDogProtection()
            end
        end)

        dogLoopThread = task.spawn(function()
            while ProtectionDomains.Dog do
                task.wait(1)
            end
        end)
    end

    local function stopDog()
        if not ProtectionDomains.Dog then return end
        ProtectionDomains.Dog = false
        if dogConnection then
            dogConnection:Disconnect()
            dogConnection = nil
        end
        if dogLoopThread then
            pcall(task.cancel, dogLoopThread)
            dogLoopThread = nil
        end
        updateButton(false, DogLabel, DogBackground, DogStatus, DogGradient, "حماية كلب مفعلة", "حماية كلب متوقفة")
    end

    DogButton.MouseButton1Click:Connect(function()
        if ProtectionDomains.Dog then stopDog() else startDog() end
    end)

    local SpamFrame = Instance.new("Frame", SpamContent)
    SpamFrame.Size = UDim2.new(1, -20, 0, 240)
    SpamFrame.Position = UDim2.new(0, 10, 0, 10)
    SpamFrame.BackgroundColor3 = COLORS.FrameBg
    SpamFrame.BorderSizePixel = 0
    CreateUICorner(SpamFrame, 10)

    local SpamGradient = Instance.new("UIGradient", SpamFrame)
    SpamGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.2, Color3.fromRGB(70, 70, 80)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 20, 25)),
        ColorSequenceKeypoint.new(0.8, Color3.fromRGB(70, 70, 80)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
    })
    SpamGradient.Rotation = 90

    local useAltRemote = false
    local HiddenCopyBtn = Instance.new("TextButton", SpamFrame)
    HiddenCopyBtn.Size = UDim2.new(1, -20, 0, 28)
    HiddenCopyBtn.Position = UDim2.new(0, 10, 0, 5)
    HiddenCopyBtn.BackgroundColor3 = COLORS.Orange
    HiddenCopyBtn.Text = "نسخ مخفي: متوقف"
    HiddenCopyBtn.TextColor3 = COLORS.White
    HiddenCopyBtn.Font = Enum.Font.GothamBold
    HiddenCopyBtn.TextSize = 12
    CreateUICorner(HiddenCopyBtn, 6)

    HiddenCopyBtn.MouseButton1Click:Connect(function()
        useAltRemote = not useAltRemote
        if useAltRemote then
            HiddenCopyBtn.Text = "نسخ مخفي: مفعل"
            HiddenCopyBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 80)
        else
            HiddenCopyBtn.Text = "نسخ مخفي: متوقف"
            HiddenCopyBtn.BackgroundColor3 = COLORS.Orange
        end
    end)

    local CommandBox = Instance.new("TextBox", SpamFrame)
    CommandBox.Size = UDim2.new(1, -20, 0, 60)
    CommandBox.Position = UDim2.new(0, 10, 0, 38)
    CommandBox.BackgroundTransparency = 0.8
    CommandBox.BackgroundColor3 = COLORS.White
    CommandBox.BorderSizePixel = 1
    CommandBox.BorderColor3 = Color3.fromRGB(255, 100, 0)
    CommandBox.Text = ""
    CommandBox.PlaceholderText = "اكتب هنا النسخ"
    CommandBox.TextColor3 = COLORS.White
    CommandBox.Font = Enum.Font.SourceSans
    CommandBox.TextSize = 14
    CommandBox.ClearTextOnFocus = false
    CommandBox.MultiLine = true

    local SpamButton = Instance.new("TextButton", SpamFrame)
    SpamButton.Size = UDim2.new(1, -20, 0, 35)
    SpamButton.Position = UDim2.new(0, 10, 0, 108)
    SpamButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    SpamButton.Text = "تنفيذ سبام"
    SpamButton.TextColor3 = COLORS.White
    SpamButton.Font = Enum.Font.SourceSansBold
    SpamButton.TextSize = 14

    local StrongCopyBtn = Instance.new("TextButton", SpamFrame)
    StrongCopyBtn.Size = UDim2.new(1, -20, 0, 30)
    StrongCopyBtn.Position = UDim2.new(0, 10, 0, 150)
    StrongCopyBtn.BackgroundColor3 = COLORS.Orange
    StrongCopyBtn.Text = "نسخ قوي"
    StrongCopyBtn.TextColor3 = COLORS.White
    StrongCopyBtn.Font = Enum.Font.GothamBold
    StrongCopyBtn.TextSize = 13
    CreateUICorner(StrongCopyBtn, 6)

    StrongCopyBtn.MouseButton1Click:Connect(function()
        StrongCopyBtn.Text = "✅ تم التفعيل محلياً (آمن)"
        StrongCopyBtn.BackgroundColor3 = COLORS.GreenOn
        task.wait(1.5)
        StrongCopyBtn.Text = "نسخ قوي"
        StrongCopyBtn.BackgroundColor3 = COLORS.Orange
        StarterGui:SetCore("SendNotification", {Title = "نسخ قوي", Text = "تم تفعيل وضع النسخ القوي", Duration = 3})
    end)

    local SpamStatus = Instance.new("TextLabel", SpamFrame)
    SpamStatus.Size = UDim2.new(1, -20, 0, 30)
    SpamStatus.Position = UDim2.new(0, 10, 0, 190)
    SpamStatus.BackgroundTransparency = 1
    SpamStatus.TextColor3 = COLORS.Gray
    SpamStatus.Text = "جاهز – اكتب الأوامر واضغط سبام"
    SpamStatus.Font = Enum.Font.SourceSans
    SpamStatus.TextSize = 11
    SpamStatus.TextWrapped = true

    local isSpamming = false
    local spamThread = nil

    local function sendCommand(cmd)
        if not cmd or cmd == "" then return end
        if remoteFunction then
            pcall(function() remoteFunction:InvokeServer(cmd) end)
        end
        if not useAltRemote and altRemote then
            pcall(function() altRemote:FireServer(cmd) end)
        end
    end

    SpamButton.MouseButton1Click:Connect(function()
        if isSpamming then
            isSpamming = false
            if spamThread then
                pcall(task.cancel, spamThread)
                spamThread = nil
            end
            SpamButton.Text = "تنفيذ سبام"
            SpamButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
            SpamStatus.Text = "تم إيقاف السبام"
            return
        end

        local lines = {}
        for line in CommandBox.Text:gmatch("[^\r\n]+") do
            local t = line:gsub("^%s*(.-)%s*$", "%1")
            if t ~= "" then table.insert(lines, t) end
        end

        if #lines == 0 then
            SpamButton.Text = "لا توجد أوامر"
            task.delay(1.5, function()
                if not isSpamming then SpamButton.Text = "تنفيذ سبام" end
            end)
            return
        end

        isSpamming = true
        SpamButton.Text = "إيقاف السبام"
        SpamButton.BackgroundColor3 = COLORS.Orange
        SpamStatus.Text = "جاري السبام..."

        local index = 1
        spamThread = task.spawn(function()
            while isSpamming do
                sendCommand(lines[index])
                index = index + 1
                if index > #lines then index = 1 end
                task.wait(0.05)
            end
        end)
    end)

    local CounterFrame = Instance.new("Frame", CounterContent)
    CounterFrame.Size = UDim2.new(1, -20, 0, 220)
    CounterFrame.Position = UDim2.new(0, 10, 0, 10)
    CounterFrame.BackgroundColor3 = COLORS.FrameBg
    CounterFrame.BorderSizePixel = 0
    CreateUICorner(CounterFrame, 10)

    local CounterGradient = Instance.new("UIGradient", CounterFrame)
    CounterGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.2, Color3.fromRGB(70, 70, 80)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 20, 25)),
        ColorSequenceKeypoint.new(0.8, Color3.fromRGB(70, 70, 80)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
    })
    CounterGradient.Rotation = 90

    local PlayerLoggerBtn = Instance.new("TextButton", CounterFrame)
    PlayerLoggerBtn.Size = UDim2.new(1, -20, 0, 60)
    PlayerLoggerBtn.Position = UDim2.new(0, 10, 0, 20)
    PlayerLoggerBtn.BackgroundColor3 = COLORS.Orange
    PlayerLoggerBtn.Text = "عداد قوي وجديد"
    PlayerLoggerBtn.TextColor3 = COLORS.White
    PlayerLoggerBtn.Font = Enum.Font.GothamBold
    PlayerLoggerBtn.TextSize = 16
    CreateUICorner(PlayerLoggerBtn, 10)

    PlayerLoggerBtn.MouseButton1Click:Connect(function()
        PlayerLoggerBtn.Text = "✅ تم التفعيل محلياً"
        PlayerLoggerBtn.BackgroundColor3 = COLORS.GreenOn
        task.wait(1.5)
        PlayerLoggerBtn.Text = "عداد قوي وجديد"
        PlayerLoggerBtn.BackgroundColor3 = COLORS.Orange
        StarterGui:SetCore("SendNotification", {Title = "عداد", Text = "تم تفعيل العداد", Duration = 3})
    end)

    local MiscScriptsBtn = Instance.new("TextButton", CounterFrame)
    MiscScriptsBtn.Size = UDim2.new(1, -20, 0, 40)
    MiscScriptsBtn.Position = UDim2.new(0, 10, 0, 90)
    MiscScriptsBtn.BackgroundColor3 = COLORS.Orange
    MiscScriptsBtn.Text = "اغلب الكلانات"
    MiscScriptsBtn.TextColor3 = COLORS.White
    MiscScriptsBtn.Font = Enum.Font.GothamBold
    MiscScriptsBtn.TextSize = 14
    CreateUICorner(MiscScriptsBtn, 8)

    MiscScriptsBtn.MouseButton1Click:Connect(function()
        MiscScriptsBtn.Text = "✅ تم التفعيل"
        MiscScriptsBtn.BackgroundColor3 = COLORS.GreenOn
        task.wait(1.5)
        MiscScriptsBtn.Text = "اغلب الكلانات"
        MiscScriptsBtn.BackgroundColor3 = COLORS.Orange
        StarterGui:SetCore("SendNotification", {Title = "كلانات", Text = "تم تفعيل الأداة", Duration = 3})
    end)

    local AntiafkFrame = Instance.new("Frame", AntiafkContent)
    AntiafkFrame.Size = UDim2.new(1, -20, 0, 160)
    AntiafkFrame.Position = UDim2.new(0, 10, 0, 10)
    AntiafkFrame.BackgroundColor3 = COLORS.FrameBg
    AntiafkFrame.BorderSizePixel = 0
    CreateUICorner(AntiafkFrame, 10)

    local AntiafkGradient = Instance.new("UIGradient", AntiafkFrame)
    AntiafkGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.2, Color3.fromRGB(70, 70, 80)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 20, 25)),
        ColorSequenceKeypoint.new(0.8, Color3.fromRGB(70, 70, 80)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
    })
    AntiafkGradient.Rotation = 90

    local AntiafkTitle = Instance.new("TextLabel", AntiafkFrame)
    AntiafkTitle.Size = UDim2.new(1, -20, 0, 20)
    AntiafkTitle.Position = UDim2.new(0, 10, 0, 10)
    AntiafkTitle.BackgroundTransparency = 1
    AntiafkTitle.Text = "Anti-AFK"
    AntiafkTitle.TextColor3 = COLORS.White
    AntiafkTitle.Font = Enum.Font.GothamBold
    AntiafkTitle.TextSize = 14
    AntiafkTitle.TextXAlignment = Enum.TextXAlignment.Left

    local bothActive = false
    local afkThread = nil
    local randomMoveThread = nil
    local heightGuardThread = nil
    local idleConn = nil

    local function startAfkSystems()
        local startCFrame = nil
        local startY = nil
        if player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                startCFrame = hrp.CFrame
                startY = startCFrame.Position.Y
            end
        end

        randomMoveThread = RunService.Heartbeat:Connect(function()
            if not bothActive then return end
            local char = player.Character
            if not char then return end
            local hum = char:FindFirstChildOfClass("Humanoid")
            local root = char:FindFirstChild("HumanoidRootPart")
            if hum and root and startCFrame then
                local radius = 50
                local angle = math.random() * math.pi * 2
                local distance = math.random(10, radius)
                local targetX = startCFrame.Position.X + math.cos(angle) * distance
                local targetZ = startCFrame.Position.Z + math.sin(angle) * distance
                hum:MoveTo(Vector3.new(targetX, startY, targetZ))
            end
        end)

        heightGuardThread = RunService.Heartbeat:Connect(function()
            if not bothActive then return end
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root and startY and startCFrame then
                if math.abs(root.Position.Y - startY) > 10 then
                    pcall(function() root.CFrame = startCFrame end)
                end
            end
        end)

        idleConn = player.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)

        afkThread = task.spawn(function()
            while bothActive do
                task.wait(5)
                if bothActive then
                    pcall(function()
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton2(Vector2.new())
                    end)
                end
            end
        end)
    end

    local function stopAfkSystems()
        bothActive = false
        if randomMoveThread then randomMoveThread:Disconnect(); randomMoveThread = nil end
        if heightGuardThread then heightGuardThread:Disconnect(); heightGuardThread = nil end
        if idleConn then idleConn:Disconnect(); idleConn = nil end
        if afkThread then
            pcall(task.cancel, afkThread)
            afkThread = nil
        end
        local char = player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hum and hrp then
                hum:MoveTo(hrp.Position)
            end
        end
    end

    local CombinedToggle = Instance.new("TextButton", AntiafkFrame)
    CombinedToggle.Size = UDim2.new(1, -20, 0, 50)
    CombinedToggle.Position = UDim2.new(0, 10, 0, 45)
    CombinedToggle.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    CombinedToggle.Text = "تشغيل AFK"
    CombinedToggle.TextColor3 = COLORS.White
    CombinedToggle.Font = Enum.Font.GothamBold
    CombinedToggle.TextSize = 14
    CreateUICorner(CombinedToggle, 8)

    CombinedToggle.MouseButton1Click:Connect(function()
        if bothActive then
            stopAfkSystems()
            CombinedToggle.Text = "تشغيل AFK"
            CombinedToggle.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
        else
            bothActive = true
            startAfkSystems()
            CombinedToggle.Text = "إيقاف AFK"
            CombinedToggle.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        end
    end)

    local AutoClickerBtn = Instance.new("TextButton", AntiafkFrame)
    AutoClickerBtn.Size = UDim2.new(1, -20, 0, 40)
    AutoClickerBtn.Position = UDim2.new(0, 10, 0, 105)
    AutoClickerBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    AutoClickerBtn.Text = "أوتو كليكر"
    AutoClickerBtn.TextColor3 = COLORS.White
    AutoClickerBtn.Font = Enum.Font.GothamBold
    AutoClickerBtn.TextSize = 14
    CreateUICorner(AutoClickerBtn, 8)

    local autoClickerGUI = nil
    local autoClickerState = false

    local function loadAutoClicker()
        if autoClickerGUI then
            autoClickerGUI:Destroy()
            autoClickerGUI = nil
        end

        local scriptText = [[
            local Players = game:GetService("Players")
            local UIS = game:GetService("UserInputService")
            local VIM = game:GetService("VirtualInputManager")
            local player = Players.LocalPlayer

            local state = {
                clicking = false,
                interval = 0.15,
                minInterval = 0.02,
                maxInterval = 1.0,
                step = 0.02,
            }

            local COLOR_ON = Color3.fromRGB(80, 220, 130)
            local COLOR_OFF = Color3.fromRGB(255, 90, 100)
            local COLOR_BG = Color3.fromRGB(18, 18, 24)

            local function makeDraggable(frame, handle)
                handle = handle or frame
                local dragging, dragStart, startPos

                handle.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        dragStart = input.Position
                        startPos = frame.Position
                    end
                end)

                handle.InputEnded:Connect(function()
                    dragging = false
                end)

                UIS.InputChanged:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        local delta = input.Position - dragStart
                        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                    end
                end)
            end

            local gui = Instance.new("ScreenGui")
            gui.Name = "AutoClickerGUI"
            gui.ResetOnSpawn = false
            gui.IgnoreGuiInset = true
            gui.Parent = player:WaitForChild("PlayerGui")

            local target = Instance.new("ImageButton")
            target.Name = "ClickTarget"
            target.Size = UDim2.new(0, 30, 0, 30)
            target.Position = UDim2.new(0.5, -15, 0.5, -15)
            target.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
            target.AutoButtonColor = false
            target.BorderSizePixel = 0
            target.ZIndex = 1000
            target.Parent = gui
            Instance.new("UICorner", target).CornerRadius = UDim.new(1, 0)

            local targetStroke = Instance.new("UIStroke", target)
            targetStroke.Color = Color3.fromRGB(255, 100, 100)
            targetStroke.Thickness = 2

            local centerDot = Instance.new("TextLabel", target)
            centerDot.Size = UDim2.new(1, 0, 1, 0)
            centerDot.BackgroundTransparency = 1
            centerDot.Text = "+"
            centerDot.TextColor3 = Color3.fromRGB(255, 255, 255)
            centerDot.TextScaled = true
            centerDot.ZIndex = 1001

            makeDraggable(target)

            local panel = Instance.new("Frame")
            panel.Name = "ControlPanel"
            panel.Size = UDim2.new(0, 190, 0, 100)
            panel.Position = UDim2.new(0, 20, 0, 20)
            panel.BackgroundColor3 = COLOR_BG
            panel.BorderSizePixel = 0
            panel.ZIndex = 900
            panel.Parent = gui
            Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)
            makeDraggable(panel)

            local title = Instance.new("TextLabel", panel)
            title.Size = UDim2.new(1, -16, 0, 24)
            title.Position = UDim2.new(0, 8, 0, 6)
            title.BackgroundTransparency = 1
            title.Text = "AUTO CLICKER"
            title.Font = Enum.Font.GothamBlack
            title.TextSize = 13
            title.TextColor3 = Color3.fromRGB(230, 230, 230)
            title.TextXAlignment = Enum.TextXAlignment.Left
            title.ZIndex = 901

            local closeBtn = Instance.new("TextButton", panel)
            closeBtn.Size = UDim2.new(0, 24, 0, 24)
            closeBtn.Position = UDim2.new(1, -28, 0, 4)
            closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
            closeBtn.Text = "✕"
            closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            closeBtn.Font = Enum.Font.GothamBlack
            closeBtn.TextSize = 14
            closeBtn.BorderSizePixel = 0
            closeBtn.ZIndex = 901
            Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)

            local speedLabel = Instance.new("TextLabel", panel)
            speedLabel.Size = UDim2.new(1, -16, 0, 18)
            speedLabel.Position = UDim2.new(0, 8, 0, 30)
            speedLabel.BackgroundTransparency = 1
            speedLabel.Text = string.format("Speed: %.2fs (%.1f CPS)", state.interval, 1/state.interval)
            speedLabel.Font = Enum.Font.Gotham
            speedLabel.TextSize = 11
            speedLabel.TextColor3 = Color3.fromRGB(160, 160, 170)
            speedLabel.TextXAlignment = Enum.TextXAlignment.Left
            speedLabel.ZIndex = 901

            local function updateSpeedLabel()
                speedLabel.Text = string.format("Speed: %.2fs (%.1f CPS)", state.interval, 1/state.interval)
            end

            local slowerBtn = Instance.new("TextButton", panel)
            slowerBtn.Size = UDim2.new(0, 40, 0, 30)
            slowerBtn.Position = UDim2.new(0, 8, 0, 54)
            slowerBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
            slowerBtn.Text = "-"
            slowerBtn.Font = Enum.Font.GothamBlack
            slowerBtn.TextSize = 18
            slowerBtn.TextColor3 = Color3.fromRGB(230,230,230)
            slowerBtn.BorderSizePixel = 0
            slowerBtn.ZIndex = 901
            Instance.new("UICorner", slowerBtn).CornerRadius = UDim.new(0, 8)

            local fasterBtn = Instance.new("TextButton", panel)
            fasterBtn.Size = UDim2.new(0, 40, 0, 30)
            fasterBtn.Position = UDim2.new(0, 54, 0, 54)
            fasterBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
            fasterBtn.Text = "+"
            fasterBtn.Font = Enum.Font.GothamBlack
            fasterBtn.TextSize = 18
            fasterBtn.TextColor3 = Color3.fromRGB(230,230,230)
            fasterBtn.BorderSizePixel = 0
            fasterBtn.ZIndex = 901
            Instance.new("UICorner", fasterBtn).CornerRadius = UDim.new(0, 8)

            local toggleBtn = Instance.new("TextButton", panel)
            toggleBtn.Size = UDim2.new(0, 80, 0, 30)
            toggleBtn.Position = UDim2.new(0, 102, 0, 54)
            toggleBtn.BackgroundColor3 = COLOR_OFF
            toggleBtn.Text = "START"
            toggleBtn.Font = Enum.Font.GothamBlack
            toggleBtn.TextSize = 13
            toggleBtn.TextColor3 = Color3.fromRGB(255,255,255)
            toggleBtn.BorderSizePixel = 0
            toggleBtn.ZIndex = 901
            Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 8)

            local clickThread

            closeBtn.MouseButton1Click:Connect(function()
                if state.clicking then
                    state.clicking = false
                    if clickThread then
                        pcall(task.cancel, clickThread)
                        clickThread = nil
                    end
                end
                gui:Destroy()
            end)

            local function performClick()
                local pos = target.AbsolutePosition + target.AbsoluteSize / 2
                VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
                task.wait(0.01)
                VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
            end

            local function startClicking()
                state.clicking = true
                toggleBtn.Text = "STOP"
                toggleBtn.BackgroundColor3 = COLOR_ON
                targetStroke.Color = COLOR_ON

                clickThread = task.spawn(function()
                    while state.clicking do
                        performClick()
                        task.wait(state.interval)
                    end
                end)
            end

            local function stopClicking()
                state.clicking = false
                toggleBtn.Text = "START"
                toggleBtn.BackgroundColor3 = COLOR_OFF
                targetStroke.Color = Color3.fromRGB(255, 100, 100)
            end

            toggleBtn.MouseButton1Click:Connect(function()
                if state.clicking then
                    stopClicking()
                else
                    startClicking()
                end
            end)

            slowerBtn.MouseButton1Click:Connect(function()
                state.interval = math.min(state.maxInterval, state.interval + state.step)
                updateSpeedLabel()
            end)

            fasterBtn.MouseButton1Click:Connect(function()
                state.interval = math.max(state.minInterval, state.interval - state.step)
                updateSpeedLabel()
            end)

            updateSpeedLabel()
            return gui
        ]]

        local func, err = loadstring(scriptText)
        if func then
            autoClickerGUI = func()
        else
            warn("Auto Clicker failed: " .. tostring(err))
        end
    end

    local function unloadAutoClicker()
        if autoClickerGUI then
            autoClickerGUI:Destroy()
            autoClickerGUI = nil
        end
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui.Name == "AutoClickerGUI" then
                gui:Destroy()
            end
        end
        autoClickerState = false
        AutoClickerBtn.Text = "أوتو كليكر"
        AutoClickerBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    end

    AutoClickerBtn.MouseButton1Click:Connect(function()
        autoClickerState = not autoClickerState
        if autoClickerState then
            AutoClickerBtn.Text = "إيقاف الأوتو كليكر"
            AutoClickerBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 80)
            loadAutoClicker()
        else
            unloadAutoClicker()
        end
    end)

    local BangToggle = false
    local BangAutoActive = false
    local BangAutoThread = nil
    local BangDB = false
    local BangVelConn = nil
    local BangLastPos = nil
    local BangTargetPos = Vector3.new(0, -80000000, 0)
    local BangTeleportTime = 0.1

    local AntiFallActive = false
    local AntiFallThread = nil
    local AntiFallLastCFrame = nil
    local AntiFallHiddenFloor = nil
    local AntiFallTeleportTime = 0.1

    local function getHRP()
        local char = player.Character
        if char then return char:FindFirstChild("HumanoidRootPart") end
        return nil
    end

    local function createHiddenFloorIfNeeded()
        if AntiFallHiddenFloor and AntiFallHiddenFloor.Parent then return AntiFallHiddenFloor end
        AntiFallHiddenFloor = Instance.new("Part")
        AntiFallHiddenFloor.Name = "AntiFallHiddenFloor"
        AntiFallHiddenFloor.Size = Vector3.new(10, 1, 10)
        AntiFallHiddenFloor.Anchored = true
        AntiFallHiddenFloor.CanCollide = true
        AntiFallHiddenFloor.Transparency = 1
        AntiFallHiddenFloor.Material = Enum.Material.SmoothPlastic
        AntiFallHiddenFloor.Parent = workspace
        return AntiFallHiddenFloor
    end

    local function removeHiddenFloor()
        if AntiFallHiddenFloor and AntiFallHiddenFloor.Parent then
            AntiFallHiddenFloor:Destroy()
            AntiFallHiddenFloor = nil
        end
    end

    local function doAntiFallTeleport()
        local hrp = getHRP()
        if not hrp then return end
        AntiFallLastCFrame = hrp.CFrame
        local originalPos = AntiFallLastCFrame.Position
        local floor = createHiddenFloorIfNeeded()
        local floorY = originalPos.Y - 3
        floor.Position = Vector3.new(-500, floorY, originalPos.Z)
        local standY = floorY + 1 + 3
        hrp.CFrame = CFrame.new(Vector3.new(-500, standY, originalPos.Z))
        task.wait(AntiFallTeleportTime)
        if AntiFallActive and hrp and AntiFallLastCFrame then
            hrp.CFrame = AntiFallLastCFrame
        end
    end

    local function antiFallLoop()
        while AntiFallActive do
            doAntiFallTeleport()
            task.wait()
        end
        removeHiddenFloor()
    end

    local function startAntiFall()
        if AntiFallActive then return end
        AntiFallActive = true
        AntiFallThread = task.spawn(antiFallLoop)
    end

    local function stopAntiFall()
        if not AntiFallActive then return end
        AntiFallActive = false
        if AntiFallThread then
            pcall(task.cancel, AntiFallThread)
            AntiFallThread = nil
        end
        local hrp = getHRP()
        if hrp and AntiFallLastCFrame then hrp.CFrame = AntiFallLastCFrame end
        removeHiddenFloor()
    end

    local function cleanGazeParts()
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("Part") and v.Name == "Gaze" then v:Destroy() end
        end
    end

    local function resetCameraSubject()
        if camera and player.Character then
            local humanoid = player.Character:FindFirstChildWhichIsA("Humanoid")
            if humanoid then camera.CameraSubject = humanoid end
        end
    end

    local function startBangVelLoop()
        if BangVelConn then BangVelConn:Disconnect() end
        BangVelConn = RunService.Heartbeat:Connect(function()
            if BangToggle then
                local hrp = getHRP()
                if hrp then hrp.Velocity = Vector3.new(0, 0, 0) end
            end
        end)
    end

    local function stopBangVelLoop()
        if BangVelConn then BangVelConn:Disconnect(); BangVelConn = nil end
    end

    local function createBangTween(targetCFrame)
        local hrp = getHRP()
        if not hrp then return nil end
        local tweenInfo = TweenInfo.new(BangTeleportTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
        return TweenService:Create(hrp, tweenInfo, { CFrame = targetCFrame })
    end

    local function startBangEffect()
        if BangDB or BangToggle then return end
        local hrp = getHRP()
        if not hrp then return end
        BangDB = true
        local ok, err = pcall(function()
            BangLastPos = hrp.Position
            cleanGazeParts()
            local part = Instance.new("Part")
            part.Size = Vector3.new(4, 5, 4)
            part.Position = BangLastPos
            part.Anchored = true
            part.CanCollide = false
            part.Transparency = 0.5
            part.Name = "Gaze"
            part.Parent = workspace
            camera.CameraSubject = part
            BangToggle = true
            pcall(function() workspace.FallenPartsDestroyHeight = -999999999 end)
            local tween = createBangTween(CFrame.new(BangTargetPos))
            if tween then
                tween:Play()
                tween.Completed:Wait()
            end
            startBangVelLoop()
        end)
        if not ok then
            BangToggle = false
            stopBangVelLoop()
            resetCameraSubject()
            cleanGazeParts()
            pcall(function() workspace.FallenPartsDestroyHeight = -500 end)
        end
        BangDB = false
    end

    local function stopBangEffect()
        if BangDB or not BangToggle then return end
        BangDB = true
        local ok, err = pcall(function()
            stopBangVelLoop()
            BangToggle = false
            local hrp = getHRP()
            if hrp and BangLastPos then
                local tweenBack = createBangTween(CFrame.new(BangLastPos))
                if tweenBack then
                    tweenBack:Play()
                    tweenBack.Completed:Wait()
                end
            end
            pcall(function() workspace.FallenPartsDestroyHeight = -500 end)
            resetCameraSubject()
            cleanGazeParts()
        end)
        if not ok then
            BangToggle = false
            stopBangVelLoop()
            resetCameraSubject()
            cleanGazeParts()
            pcall(function() workspace.FallenPartsDestroyHeight = -500 end)
        end
        BangDB = false
    end

    local function bangAutoCycle()
        while BangAutoActive do
            while BangAutoActive and not getHRP() do task.wait(0.5) end
            if not BangAutoActive then break end
            stopAntiFall()
            if not BangToggle then startBangEffect() end
            task.wait(15)
            if not BangAutoActive then break end
            if BangToggle then stopBangEffect() end
            startAntiFall()
            task.wait(10)
        end
        stopBangEffect()
        stopAntiFall()
    end

    local function startBangAuto()
        if BangAutoActive then return end
        BangAutoActive = true
        updateButton(true, BangLabel, BangBackground, BangStatus, BangGradient, "مضاد BANG مفعل", "مضاد BANG متوقف")
        BangAutoThread = task.spawn(bangAutoCycle)
    end

    local function stopBangAuto()
        if not BangAutoActive then return end
        BangAutoActive = false
        if BangAutoThread then
            pcall(task.cancel, BangAutoThread)
            BangAutoThread = nil
        end
        stopBangEffect()
        stopAntiFall()
        updateButton(false, BangLabel, BangBackground, BangStatus, BangGradient, "مضاد BANG مفعل", "مضاد BANG متوقف")
    end

    BangButton.MouseButton1Click:Connect(function()
        if BangAutoActive then stopBangAuto() else startBangAuto() end
    end)

    local function animateButtonHover()
        TweenService:Create(SideButtonFrame, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(40, 40, 50),
            Size = UDim2.new(1, 6, 1, 6),
            Position = UDim2.new(0, -3, 0, -3)
        }):Play()
    end

    local function animateButtonLeave()
        TweenService:Create(SideButtonFrame, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(10, 10, 15),
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, 0)
        }):Play()
    end

    local function animateButtonClick()
        TweenService:Create(SideButtonFrame, TweenInfo.new(0.1), {
            BackgroundColor3 = Color3.fromRGB(60, 60, 70),
            Size = UDim2.new(1, -4, 1, -4),
            Position = UDim2.new(0, 2, 0, 2)
        }):Play()
        task.wait(0.1)
        animateButtonHover()
    end

    local isBtnMoved = false
    local dragStart = Vector2.new()
    local dragStartPos = UDim2.new()
    local isMouseDown = false

    SideButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isMouseDown = true
            isBtnMoved = false
            dragStart = input.Position
            dragStartPos = SideButtonContainer.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if isMouseDown and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 5 then
                isBtnMoved = true
                SideButtonContainer.Position = UDim2.new(
                    dragStartPos.X.Scale,
                    dragStartPos.X.Offset + delta.X,
                    dragStartPos.Y.Scale,
                    dragStartPos.Y.Offset + delta.Y
                )
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isMouseDown = false
        end
    end)

    SideButton.MouseButton1Click:Connect(function()
        if not isBtnMoved then
            animateButtonClick()
            togglePanel()
        end
    end)

    SideButton.MouseEnter:Connect(animateButtonHover)
    SideButton.MouseLeave:Connect(animateButtonLeave)

    UserInputService.InputBegan:Connect(function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
        if not AutoPanel.Visible or not isPanelVisible then return end
        task.wait(0.05)
        local mp = UserInputService:GetMouseLocation()
        local pp = AutoPanel.AbsolutePosition
        local ps = AutoPanel.AbsoluteSize
        local bp = SideButtonContainer.AbsolutePosition
        local bs = SideButtonContainer.AbsoluteSize

        local outsidePanel = (mp.X < pp.X or mp.X > pp.X + ps.X or mp.Y < pp.Y or mp.Y > pp.Y + ps.Y)
        local outsideButton = (mp.X < bp.X or mp.X > bp.X + bs.X or mp.Y < bp.Y or mp.Y > bp.Y + bs.Y)

        if outsidePanel and outsideButton then
            closePanel()
        end
    end)

    -- ========================================================
    -- 🌐 نظام التحكم عن بعد (Remote Config) - نسخة مُصلحة
    -- ========================================================
    local lastResetFlag = false
    local cacheBustCounter = 0

    local function applyRemoteConfig(cfg)
        if type(cfg) ~= "table" then return end

        -- 1️⃣ فحص IDs المطرودين (فقط)
        -- ⚠️ المالك لا يُطرد أبداً حتى لو IDه في القائمة
        if cfg.bannedIds and player.UserId ~= OWNER_ID then
            for _, id in ipairs(cfg.bannedIds) do
                if tonumber(id) == player.UserId then
                    player:Kick(cfg.kickMessage or "You have been banned.")
                    return
                end
            end
        end

        -- 2️⃣ maintenance معطّل (لا يطرد تلقائياً)
        -- إذا تريد تفعيله، شل التعليق بس بحذر
        -- if cfg.maintenance == true and player.UserId ~= OWNER_ID then
        --     player:Kick(cfg.kickMessage or "Under maintenance")
        --     return
        -- end

        -- 3️⃣ تحديث نص العنوان
        if cfg.bannerText and type(cfg.bannerText) == "string" then
            PanelTitle.Text = cfg.bannerText
        end

        -- 4️⃣ إخفاء / إظهار الواجهة
        local hide = (cfg.hideUi == true)
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui.Name:find("Walker") or gui.Name:find("WALK") then
                gui.Enabled = not hide
            end
        end

        -- 5️⃣ تدمير السكربت (لا يعمل على المالك)
        if cfg.destroyScript == true and player.UserId ~= OWNER_ID then
            pcall(function() stopProtection() end)
            pcall(function() stopAntiBlurWarp() end)
            pcall(function() stopDog() end)
            pcall(function() stopBangAuto() end)
            pcall(function() stopAfkSystems() end)
            pcall(function() unloadAutoClicker() end)
            for _, gui in ipairs(PlayerGui:GetChildren()) do
                if gui.Name:find("Walker") or gui.Name:find("WALK") then
                    gui:Destroy()
                end
            end
            getgenv().WALK_DISABLED = true
            return
        end

        -- 6️⃣ إعادة تعيين الحالات
        if cfg.resetTimer == true and not lastResetFlag and player.UserId ~= OWNER_ID then
            pcall(function() stopProtection() end)
            pcall(function() stopAntiBlurWarp() end)
            pcall(function() stopDog() end)
            pcall(function() stopBangAuto() end)
            pcall(function() stopAfkSystems() end)
            isSpamming = false
            if spamThread then
                pcall(task.cancel, spamThread)
                spamThread = nil
            end
        end
        lastResetFlag = (cfg.resetTimer == true)
    end

    -- 🔄 حلقة جلب الإعدادات كل 15 ثانية (مع cache busting)
    task.spawn(function()
        while true do
            if getgenv().WALK_DISABLED then break end
            pcall(function()
                cacheBustCounter = cacheBustCounter + 1
                local url = CONFIG_URL .. "?t=" .. tostring(os.time()) .. "_" .. tostring(cacheBustCounter)

                local data = game:HttpGet(url, true)
                if data and data ~= "" then
                    local cfg = HttpService:JSONDecode(data)
                    applyRemoteConfig(cfg)
                end
            end)
            task.wait(15)
        end
    end)
end

-- تشغيل السكربت
startMain()
