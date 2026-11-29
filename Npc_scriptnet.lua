--[[
    Igdddjdvddhy Hub — NPC Panel (npc_panel.lua)
    Built for client-side execution in Delta
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera

-- State Variables
local SelectedNPC = nil
local SelectionHighlight = nil
local DoubleClickEnabled = false
local NetworkClaimLoopEnabled = false
local FollowLoopEnabled = false
local ControllingNPC = false
local KillAllInProgress = false
local FollowToken = 0

-- Tracking connections & original character state
local Connections = {}
local OriginalCharacter = nil
local LastClickTime = 0
local LastClickedTarget = nil

-- Safe GUI Parent
local GuiParent = (gethui and gethui()) or game:GetService("CoreGui")

-- Clean up previous instances if re-executed
if GuiParent:FindFirstChild("IgdddjdvddhyHub_NPCPanel") then
    GuiParent.IgdddjdvddhyHub_NPCPanel:Destroy()
end

--------------------------------------------------------------------------------
-- HELPER FUNCTIONS
--------------------------------------------------------------------------------
local function SafeDisconnect(conn)
    if conn then
        pcall(function()
            conn:Disconnect()
        end)
    end
    return nil
end

local function ClaimOwnershipOnModel(model)
    if not model or not model.Parent then return end
    pcall(function()
        if typeof(sethiddenproperty) == "function" then
            sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
            sethiddenproperty(LocalPlayer, "MaxSimulationRadius", math.huge)
        end
        if typeof(setsimulationradius) == "function" then
            setsimulationradius(math.huge, math.huge)
        end
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") and not part.Anchored then
                if typeof(sethiddenproperty) == "function" then
                    pcall(sethiddenproperty, part, "NetworkOwnershipRule", Enum.NetworkOwnership.Manual)
                end
            end
        end
    end)
end

local function StopControlMode(controlBtn)
    ControllingNPC = false
    Connections.ControlLoop = SafeDisconnect(Connections.ControlLoop)
    Connections.JumpInput = SafeDisconnect(Connections.JumpInput)

    pcall(function()
        if OriginalCharacter and OriginalCharacter.Parent then
            local origHum = OriginalCharacter:FindFirstChildOfClass("Humanoid")
            local origRoot = OriginalCharacter:FindFirstChild("HumanoidRootPart")
            if origRoot then
                origRoot.Anchored = false
            end
            if origHum then
                origHum.WalkSpeed = 16
                origHum.JumpPower = 50
                if Workspace.CurrentCamera then
                    Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
                    Workspace.CurrentCamera.CameraSubject = origHum
                end
            end
            LocalPlayer.Character = OriginalCharacter
        else
            local myChar = LocalPlayer.Character
            local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
            local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if myRoot then myRoot.Anchored = false end
            if myHum and Workspace.CurrentCamera then
                myHum.WalkSpeed = 16
                myHum.JumpPower = 50
                Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
                Workspace.CurrentCamera.CameraSubject = myHum
            end
        end
    end)

    OriginalCharacter = nil
    if controlBtn then
        controlBtn.Text = "control that npc"
        controlBtn.BackgroundColor3 = Color3.fromRGB(45, 85, 145)
    end
end

local function ShowBottomRightToast(titleText, bodyText)
    local ToastGui = Instance.new("ScreenGui")
    ToastGui.Name = "IgdddjdvddhyHub_ExecuteToast"
    ToastGui.ResetOnSpawn = false
    ToastGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ToastGui.Parent = GuiParent

    local ToastFrame = Instance.new("Frame")
    ToastFrame.Size = UDim2.new(0, 270, 0, 74)
    ToastFrame.Position = UDim2.new(1, 290, 1, -92)
    ToastFrame.BackgroundColor3 = Color3.fromRGB(20, 23, 30)
    ToastFrame.BorderSizePixel = 0
    ToastFrame.Parent = ToastGui

    local ToastCorner = Instance.new("UICorner")
    ToastCorner.CornerRadius = UDim.new(0, 10)
    ToastCorner.Parent = ToastFrame

    local ToastStroke = Instance.new("UIStroke")
    ToastStroke.Color = Color3.fromRGB(65, 165, 255)
    ToastStroke.Thickness = 1.6
    ToastStroke.Parent = ToastFrame

    local ToastTitle = Instance.new("TextLabel")
    ToastTitle.Size = UDim2.new(1, -18, 0, 24)
    ToastTitle.Position = UDim2.new(0, 10, 0, 8)
    ToastTitle.BackgroundTransparency = 1
    ToastTitle.Text = titleText
    ToastTitle.TextColor3 = Color3.fromRGB(110, 225, 155)
    ToastTitle.Font = Enum.Font.FredokaOne
    ToastTitle.TextSize = 15
    ToastTitle.TextXAlignment = Enum.TextXAlignment.Left
    ToastTitle.Parent = ToastFrame

    local ToastBody = Instance.new("TextLabel")
    ToastBody.Size = UDim2.new(1, -18, 0, 32)
    ToastBody.Position = UDim2.new(0, 10, 0, 32)
    ToastBody.BackgroundTransparency = 1
    ToastBody.Text = bodyText
    ToastBody.TextColor3 = Color3.fromRGB(230, 236, 248)
    ToastBody.Font = Enum.Font.GothamMedium
    ToastBody.TextSize = 12
    ToastBody.TextWrapped = true
    ToastBody.TextXAlignment = Enum.TextXAlignment.Left
    ToastBody.TextYAlignment = Enum.TextYAlignment.Top
    ToastBody.Parent = ToastFrame

    TweenService:Create(
        ToastFrame,
        TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        { Position = UDim2.new(1, -284, 1, -92) }
    ):Play()

    task.delay(4.5, function()
        if ToastFrame and ToastFrame.Parent then
            local outTween = TweenService:Create(
                ToastFrame,
                TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                { Position = UDim2.new(1, 290, 1, -92) }
            )
            outTween:Play()
            outTween.Completed:Wait()
        end
        if ToastGui and ToastGui.Parent then
            ToastGui:Destroy()
        end
    end)
end

--------------------------------------------------------------------------------
-- UI CONSTRUCTION & STYLING
--------------------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "IgdddjdvddhyHub_NPCPanel"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

-- White Flash Overlay for KILL ALL NPCS. BOOM
local WhiteFlashOverlay = Instance.new("Frame")
WhiteFlashOverlay.Name = "WhiteFlashOverlay"
WhiteFlashOverlay.Size = UDim2.fromScale(1, 1)
WhiteFlashOverlay.Position = UDim2.fromScale(0, 0)
WhiteFlashOverlay.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
WhiteFlashOverlay.BackgroundTransparency = 1
WhiteFlashOverlay.BorderSizePixel = 0
WhiteFlashOverlay.Visible = false
WhiteFlashOverlay.ZIndex = 100
WhiteFlashOverlay.Parent = ScreenGui

-- Top-Middle Intro Banner ("Pasted From rblxscripts.net")
local IntroBanner = Instance.new("Frame")
IntroBanner.Name = "IntroBanner"
IntroBanner.Size = UDim2.new(0, 320, 0, 68)
IntroBanner.Position = UDim2.new(0.5, -160, 0, -90) -- Starts hidden above screen
IntroBanner.BackgroundColor3 = Color3.fromRGB(20, 23, 30)
IntroBanner.BorderSizePixel = 0
IntroBanner.Visible = false
IntroBanner.ZIndex = 50
IntroBanner.Parent = ScreenGui

local IntroCorner = Instance.new("UICorner")
IntroCorner.CornerRadius = UDim.new(0, 10)
IntroCorner.Parent = IntroBanner

local IntroStroke = Instance.new("UIStroke")
IntroStroke.Color = Color3.fromRGB(115, 120, 130)
IntroStroke.Thickness = 1.8
IntroStroke.Transparency = 0.2
IntroStroke.Parent = IntroBanner

local IntroTitle = Instance.new("TextLabel")
IntroTitle.Size = UDim2.new(1, -20, 0, 24)
IntroTitle.Position = UDim2.new(0, 10, 0, 8)
IntroTitle.BackgroundTransparency = 1
IntroTitle.Text = "Pasted From rblxscripts.net"
IntroTitle.TextColor3 = Color3.fromRGB(100, 185, 255)
IntroTitle.Font = Enum.Font.FredokaOne
IntroTitle.TextSize = 16
IntroTitle.ZIndex = 51
IntroTitle.Parent = IntroBanner

local IntroSub = Instance.new("TextLabel")
IntroSub.Size = UDim2.new(1, -20, 0, 26)
IntroSub.Position = UDim2.new(0, 10, 0, 34)
IntroSub.BackgroundTransparency = 1
IntroSub.Text = "You grabbed this script from rblxscripts.net — enjoy!"
IntroSub.TextColor3 = Color3.fromRGB(225, 232, 245)
IntroSub.Font = Enum.Font.GothamMedium
IntroSub.TextSize = 12
IntroSub.TextWrapped = true
IntroSub.ZIndex = 51
IntroSub.Parent = IntroBanner

-- Main Window Frame (Starts hidden until IntroBanner finishes)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 520, 0, 350)
MainFrame.Position = UDim2.new(0.5, -260, 0.5, -140)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
MainFrame.BackgroundTransparency = 1
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Floating Gray Outer Border
local OuterStroke = Instance.new("UIStroke")
OuterStroke.Color = Color3.fromRGB(115, 120, 130)
OuterStroke.Thickness = 2
OuterStroke.Transparency = 1
OuterStroke.Parent = MainFrame

local UIScale = Instance.new("UIScale")
UIScale.Scale = 0.75
UIScale.Parent = MainFrame

-- Top Bar (Draggable)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 12)
TopCorner.Parent = TopBar

local TopCover = Instance.new("Frame")
TopCover.Size = UDim2.new(1, 0, 0, 12)
TopCover.Position = UDim2.new(0, 0, 1, -12)
TopCover.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
TopCover.BorderSizePixel = 0
TopCover.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -140, 1, 0)
TitleLabel.Position = UDim2.new(0, 16, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Igdddjdvddhy hub — NPC panel"
TitleLabel.TextColor3 = Color3.fromRGB(240, 244, 255)
TitleLabel.Font = Enum.Font.FredokaOne
TitleLabel.TextSize = 18
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

-- Target Status Badge
local TargetBadge = Instance.new("TextLabel")
TargetBadge.Size = UDim2.new(0, 130, 0, 24)
TargetBadge.Position = UDim2.new(1, -142, 0.5, -12)
TargetBadge.BackgroundColor3 = Color3.fromRGB(35, 40, 52)
TargetBadge.Text = "Target: None"
TargetBadge.TextColor3 = Color3.fromRGB(160, 170, 190)
TargetBadge.Font = Enum.Font.GothamSemibold
TargetBadge.TextSize = 12
TargetBadge.TextTruncate = Enum.TextTruncate.AtEnd
TargetBadge.Parent = TopBar

local BadgeCorner = Instance.new("UICorner")
BadgeCorner.CornerRadius = UDim.new(0, 6)
BadgeCorner.Parent = TargetBadge

-- Main Content Container (Left = Tabs + Toggles, Right = Active Tab Content)
local ContentContainer = Instance.new("Frame")
ContentContainer.Name = "ContentContainer"
ContentContainer.Size = UDim2.new(1, -24, 1, -74)
ContentContainer.Position = UDim2.new(0, 12, 0, 48)
ContentContainer.BackgroundTransparency = 1
ContentContainer.Parent = MainFrame

-- Left Column (Tabs + Switchers)
local LeftColumn = Instance.new("Frame")
LeftColumn.Name = "LeftColumn"
LeftColumn.Size = UDim2.new(0.42, -6, 1, 0)
LeftColumn.BackgroundColor3 = Color3.fromRGB(23, 26, 34)
LeftColumn.BorderSizePixel = 0
LeftColumn.Parent = ContentContainer

local LeftCorner = Instance.new("UICorner")
LeftCorner.CornerRadius = UDim.new(0, 8)
LeftCorner.Parent = LeftColumn

local LeftLayout = Instance.new("UIListLayout")
LeftLayout.Padding = UDim.new(0, 7)
LeftLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
LeftLayout.Parent = LeftColumn

local LeftPadding = Instance.new("UIPadding")
LeftPadding.PaddingTop = UDim.new(0, 8)
LeftPadding.PaddingLeft = UDim.new(0, 8)
LeftPadding.PaddingRight = UDim.new(0, 8)
LeftPadding.Parent = LeftColumn

local function MakeLeftTabButton(text)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 26)
    btn.BackgroundColor3 = Color3.fromRGB(35, 40, 52)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(205, 212, 226)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 11
    btn.AutoButtonColor = false
    btn.Parent = LeftColumn

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn

    return btn
end

local NpcPanelsTabBtn = MakeLeftTabButton("NPC panels")
local UpdateLogsTabBtn = MakeLeftTabButton("Update logs")
local AllScriptsTabBtn = MakeLeftTabButton("Our ALL Scripts")

-- Right Column (NPC Panels Action Buttons)
local RightColumn = Instance.new("ScrollingFrame")
RightColumn.Name = "RightColumn"
RightColumn.Size = UDim2.new(0.58, -6, 1, 0)
RightColumn.Position = UDim2.new(0.42, 6, 0, 0)
RightColumn.BackgroundColor3 = Color3.fromRGB(23, 26, 34)
RightColumn.BorderSizePixel = 0
RightColumn.ScrollBarThickness = 3
RightColumn.ScrollBarImageColor3 = Color3.fromRGB(90, 100, 120)
RightColumn.CanvasSize = UDim2.new(0, 0, 0, 380)
RightColumn.Parent = ContentContainer

local RightCorner = Instance.new("UICorner")
RightCorner.CornerRadius = UDim.new(0, 8)
RightCorner.Parent = RightColumn

local RightLayout = Instance.new("UIListLayout")
RightLayout.Padding = UDim.new(0, 8)
RightLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
RightLayout.Parent = RightColumn

local RightPadding = Instance.new("UIPadding")
RightPadding.PaddingTop = UDim.new(0, 12)
RightPadding.PaddingBottom = UDim.new(0, 12)
RightPadding.PaddingLeft = UDim.new(0, 10)
RightPadding.PaddingRight = UDim.new(0, 10)
RightPadding.Parent = RightColumn

-- Right Column (Update Logs Tab)
local UpdateLogsFrame = Instance.new("ScrollingFrame")
UpdateLogsFrame.Name = "UpdateLogsFrame"
UpdateLogsFrame.Size = UDim2.new(0.58, -6, 1, 0)
UpdateLogsFrame.Position = UDim2.new(0.42, 6, 0, 0)
UpdateLogsFrame.BackgroundColor3 = Color3.fromRGB(23, 26, 34)
UpdateLogsFrame.BorderSizePixel = 0
UpdateLogsFrame.ScrollBarThickness = 3
UpdateLogsFrame.ScrollBarImageColor3 = Color3.fromRGB(90, 100, 120)
UpdateLogsFrame.CanvasSize = UDim2.new(0, 0, 0, 300)
UpdateLogsFrame.Visible = false
UpdateLogsFrame.Parent = ContentContainer

local LogsFrameCorner = Instance.new("UICorner")
LogsFrameCorner.CornerRadius = UDim.new(0, 8)
LogsFrameCorner.Parent = UpdateLogsFrame

local UpdateLogsLabel = Instance.new("TextLabel")
UpdateLogsLabel.Size = UDim2.new(1, -20, 1, -20)
UpdateLogsLabel.Position = UDim2.new(0, 10, 0, 10)
UpdateLogsLabel.BackgroundTransparency = 1
UpdateLogsLabel.TextColor3 = Color3.fromRGB(225, 230, 240)
UpdateLogsLabel.Font = Enum.Font.Gotham
UpdateLogsLabel.TextSize = 13
UpdateLogsLabel.TextWrapped = true
UpdateLogsLabel.TextXAlignment = Enum.TextXAlignment.Left
UpdateLogsLabel.TextYAlignment = Enum.TextYAlignment.Top
UpdateLogsLabel.RichText = true
UpdateLogsLabel.Text = [[<b><font color="#65A5FF" size="15">V1.0</font></b>
Description: released

<b><font color="#65A5FF" size="15">V1.1.1</font></b>
Description: Added NPC panels, Update logs, and Our ALL Scripts tabs, added KILL ALL NPCS. sky-circle boom sequence, improved follow/control loop safety and camera/character recovery, and added the 5-second switching footer across all tabs.]]
UpdateLogsLabel.Parent = UpdateLogsFrame

-- Right Column (Our ALL Scripts Tab)
local AllScriptsFrame = Instance.new("Frame")
AllScriptsFrame.Name = "AllScriptsFrame"
AllScriptsFrame.Size = UDim2.new(0.58, -6, 1, 0)
AllScriptsFrame.Position = UDim2.new(0.42, 6, 0, 0)
AllScriptsFrame.BackgroundColor3 = Color3.fromRGB(23, 26, 34)
AllScriptsFrame.BorderSizePixel = 0
AllScriptsFrame.Visible = false
AllScriptsFrame.Parent = ContentContainer

local AllScriptsCorner = Instance.new("UICorner")
AllScriptsCorner.CornerRadius = UDim.new(0, 8)
AllScriptsCorner.Parent = AllScriptsFrame

local AllScriptsPad = Instance.new("UIPadding")
AllScriptsPad.PaddingTop = UDim.new(0, 12)
AllScriptsPad.PaddingBottom = UDim.new(0, 12)
AllScriptsPad.PaddingLeft = UDim.new(0, 10)
AllScriptsPad.PaddingRight = UDim.new(0, 10)
AllScriptsPad.Parent = AllScriptsFrame

local ScriptLaunchBtn = Instance.new("TextButton")
ScriptLaunchBtn.Size = UDim2.new(1, 0, 0, 44)
ScriptLaunchBtn.Position = UDim2.new(0, 0, 0, 0)
ScriptLaunchBtn.BackgroundColor3 = Color3.fromRGB(35, 42, 56)
ScriptLaunchBtn.Text = "Script: Igdddjdvddhy Hub — SUPPORTED GAMES — ALL"
ScriptLaunchBtn.TextColor3 = Color3.fromRGB(245, 248, 255)
ScriptLaunchBtn.Font = Enum.Font.GothamSemibold
ScriptLaunchBtn.TextSize = 12
ScriptLaunchBtn.TextWrapped = true
ScriptLaunchBtn.Parent = AllScriptsFrame

local ScriptBtnCorner = Instance.new("UICorner")
ScriptBtnCorner.CornerRadius = UDim.new(0, 7)
ScriptBtnCorner.Parent = ScriptLaunchBtn

local ScriptBtnStroke = Instance.new("UIStroke")
ScriptBtnStroke.Color = Color3.fromRGB(80, 90, 110)
ScriptBtnStroke.Thickness = 1
ScriptBtnStroke.Transparency = 0.5
ScriptBtnStroke.Parent = ScriptLaunchBtn

local ConfirmBox = Instance.new("Frame")
ConfirmBox.Name = "ConfirmBox"
ConfirmBox.Size = UDim2.new(1, 0, 0, 146)
ConfirmBox.Position = UDim2.new(0, 0, 0, 56)
ConfirmBox.BackgroundColor3 = Color3.fromRGB(29, 33, 43)
ConfirmBox.BorderSizePixel = 0
ConfirmBox.Visible = false
ConfirmBox.Parent = AllScriptsFrame

local ConfirmCorner = Instance.new("UICorner")
ConfirmCorner.CornerRadius = UDim.new(0, 8)
ConfirmCorner.Parent = ConfirmBox

local ConfirmStroke = Instance.new("UIStroke")
ConfirmStroke.Color = Color3.fromRGB(115, 120, 130)
ConfirmStroke.Thickness = 1.2
ConfirmStroke.Transparency = 0.3
ConfirmStroke.Parent = ConfirmBox

local ConfirmLabel = Instance.new("TextLabel")
ConfirmLabel.Size = UDim2.new(1, -16, 0, 76)
ConfirmLabel.Position = UDim2.new(0, 8, 0, 8)
ConfirmLabel.BackgroundTransparency = 1
ConfirmLabel.Text = "Are you sure to execute this script?\nNPC panel Will disappear if you want to execute."
ConfirmLabel.TextColor3 = Color3.fromRGB(240, 244, 255)
ConfirmLabel.Font = Enum.Font.GothamSemibold
ConfirmLabel.TextSize = 12
ConfirmLabel.TextWrapped = true
ConfirmLabel.Parent = ConfirmBox

local YesBtn = Instance.new("TextButton")
YesBtn.Size = UDim2.new(0.48, -4, 0, 34)
YesBtn.Position = UDim2.new(0, 10, 1, -46)
YesBtn.BackgroundColor3 = Color3.fromRGB(45, 135, 85)
YesBtn.Text = "Yes"
YesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
YesBtn.Font = Enum.Font.FredokaOne
YesBtn.TextSize = 14
YesBtn.Parent = ConfirmBox

local YesCorner = Instance.new("UICorner")
YesCorner.CornerRadius = UDim.new(0, 6)
YesCorner.Parent = YesBtn

local NoBtn = Instance.new("TextButton")
NoBtn.Size = UDim2.new(0.48, -4, 0, 34)
NoBtn.Position = UDim2.new(0.52, 0, 1, -46)
NoBtn.BackgroundColor3 = Color3.fromRGB(165, 50, 58)
NoBtn.Text = "No"
NoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NoBtn.Font = Enum.Font.FredokaOne
NoBtn.TextSize = 14
NoBtn.Parent = ConfirmBox

local NoCorner = Instance.new("UICorner")
NoCorner.CornerRadius = UDim.new(0, 6)
NoCorner.Parent = NoBtn

local ExecutingHubHandoff = false

ScriptLaunchBtn.MouseButton1Click:Connect(function()
    if ExecutingHubHandoff then return end
    ConfirmLabel.Text = "Are you sure to execute this script?\nNPC panel Will disappear if you want to execute."
    YesBtn.Visible = true
    NoBtn.Visible = true
    ConfirmBox.Visible = true
end)

NoBtn.MouseButton1Click:Connect(function()
    if ExecutingHubHandoff then return end
    ConfirmBox.Visible = false
end)

YesBtn.MouseButton1Click:Connect(function()
    if ExecutingHubHandoff then return end
    ExecutingHubHandoff = true
    ConfirmLabel.Text = "thanks"
    YesBtn.Visible = false
    NoBtn.Visible = false

    task.spawn(function()
        task.wait(0.5)
        if ScreenGui and ScreenGui.Parent then
            ScreenGui:Destroy()
        end

        task.wait(2)
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/Igdddjdvddhy/Igdddjdvddhy-Hub/refs/heads/main/hub.lua"))()
        end)

        task.wait(3)
        ShowBottomRightToast("Executed Successfully!", "Script is executed and is ready to go.")
    end)
end)

local function SwitchLeftTab(tabKey)
    RightColumn.Visible = (tabKey == "NPC")
    UpdateLogsFrame.Visible = (tabKey == "LOGS")
    AllScriptsFrame.Visible = (tabKey == "SCRIPTS")

    local tabs = {
        { btn = NpcPanelsTabBtn, active = (tabKey == "NPC") },
        { btn = UpdateLogsTabBtn, active = (tabKey == "LOGS") },
        { btn = AllScriptsTabBtn, active = (tabKey == "SCRIPTS") },
    }

    for _, item in ipairs(tabs) do
        item.btn.BackgroundColor3 = item.active and Color3.fromRGB(65, 165, 255) or Color3.fromRGB(35, 40, 52)
        item.btn.TextColor3 = item.active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 212, 226)
    end
end

NpcPanelsTabBtn.MouseButton1Click:Connect(function()
    SwitchLeftTab("NPC")
end)

UpdateLogsTabBtn.MouseButton1Click:Connect(function()
    SwitchLeftTab("LOGS")
end)

AllScriptsTabBtn.MouseButton1Click:Connect(function()
    SwitchLeftTab("SCRIPTS")
end)

-- Bottom Footer Across All Tabs (Switches 5 seconds after MainFrame appears)
local FooterLabel = Instance.new("TextLabel")
FooterLabel.Name = "FooterLabel"
FooterLabel.Size = UDim2.new(1, -24, 0, 20)
FooterLabel.Position = UDim2.new(0, 12, 1, -23)
FooterLabel.BackgroundTransparency = 1
FooterLabel.Text = "you can get the script in GitHub or discord or in the scriptblox!"
FooterLabel.TextColor3 = Color3.fromRGB(165, 176, 196)
FooterLabel.Font = Enum.Font.GothamMedium
FooterLabel.TextSize = 11
FooterLabel.TextTruncate = Enum.TextTruncate.AtEnd
FooterLabel.Parent = MainFrame

--------------------------------------------------------------------------------
-- WIKI OVERLAY PANEL (butcher simulator ^q^)
--------------------------------------------------------------------------------
local WikiFrame = Instance.new("Frame")
WikiFrame.Name = "WikiFrame"
WikiFrame.Size = UDim2.new(1, 0, 1, 0)
WikiFrame.Position = UDim2.new(1, 0, 0, 0) -- Hidden off-right initially
WikiFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
WikiFrame.BorderSizePixel = 0
WikiFrame.ZIndex = 10
WikiFrame.Parent = MainFrame

local WikiTop = Instance.new("Frame")
WikiTop.Size = UDim2.new(1, 0, 0, 42)
WikiTop.BackgroundColor3 = Color3.fromRGB(28, 22, 26)
WikiTop.BorderSizePixel = 0
WikiTop.ZIndex = 11
WikiTop.Parent = WikiFrame

local WikiTitle = Instance.new("TextLabel")
WikiTitle.Size = UDim2.new(1, -60, 1, 0)
WikiTitle.Position = UDim2.new(0, 16, 0, 0)
WikiTitle.BackgroundTransparency = 1
WikiTitle.Text = "Game Wiki: butcher simulator ^q^"
WikiTitle.TextColor3 = Color3.fromRGB(255, 110, 110)
WikiTitle.Font = Enum.Font.FredokaOne
WikiTitle.TextSize = 18
WikiTitle.TextXAlignment = Enum.TextXAlignment.Left
WikiTitle.ZIndex = 12
WikiTitle.Parent = WikiTop

local CloseWikiBtn = Instance.new("TextButton")
CloseWikiBtn.Size = UDim2.new(0, 30, 0, 30)
CloseWikiBtn.Position = UDim2.new(1, -38, 0.5, -15)
CloseWikiBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
CloseWikiBtn.Text = "X"
CloseWikiBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseWikiBtn.Font = Enum.Font.FredokaOne
CloseWikiBtn.TextSize = 16
CloseWikiBtn.ZIndex = 12
CloseWikiBtn.Parent = WikiTop

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseWikiBtn

local WikiScroll = Instance.new("ScrollingFrame")
WikiScroll.Size = UDim2.new(1, -24, 1, -54)
WikiScroll.Position = UDim2.new(0, 12, 0, 48)
WikiScroll.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
WikiScroll.BorderSizePixel = 0
WikiScroll.ScrollBarThickness = 4
WikiScroll.CanvasSize = UDim2.new(0, 0, 0, 420)
WikiScroll.ZIndex = 11
WikiScroll.Parent = WikiFrame

local WikiScrollCorner = Instance.new("UICorner")
WikiScrollCorner.CornerRadius = UDim.new(0, 8)
WikiScrollCorner.Parent = WikiScroll

local WikiText = Instance.new("TextLabel")
WikiText.Size = UDim2.new(1, -20, 1, -20)
WikiText.Position = UDim2.new(0, 10, 0, 10)
WikiText.BackgroundTransparency = 1
WikiText.TextColor3 = Color3.fromRGB(225, 230, 240)
WikiText.Font = Enum.Font.Gotham
WikiText.TextSize = 13
WikiText.TextWrapped = true
WikiText.TextYAlignment = Enum.TextYAlignment.Top
WikiText.TextXAlignment = Enum.TextXAlignment.Left
WikiText.ZIndex = 12
WikiText.RichText = true
WikiText.Text = [[<b><font color="#FF7777" size="16">OVERVIEW & CORE LOOP</font></b>
In <b>butcher simulator ^q^</b>, players enter an arena/abattoir environment populated with roaming NPCs and rival players. Your objective is to eliminate NPCs, harvest drops/meat resources, sell them at drop-off zones for currency, and upgrade your loadout.

<b><font color="#FF7777" size="16">WHY NPCs ARE EASY TO KILL HERE</font></b>
• <b>Client-Simulated Hitboxes & Network Ownership:</b> Many roaming NPCs yield network ownership to nearby clients, meaning local velocity, positioning, and humanoid state changes replicate rapidly.
• <b>Low Base MaxHealth / Unanchored Rigs:</b> Standard fodder NPCs use default unanchored Humanoid rigs without server-side anti-void checks.

<b><font color="#FF7777" size="16">WEAPONS & PROGRESSION TIERS</font></b>
• <b>Starter Cleaver:</b> Fast swing speed, short reach, low base damage.
• <b>Serrated Machete / Butcher Knife:</b> Mid-tier reach with higher critical multiplier on backstabs.
• <b>Heavy Meat Hook / Bone Saw:</b> High knockback and bleed/burst damage for tankier NPC spawns.
• <b>Chainsaw / Power Tools (Endgame):</b> Rapid multi-hit tick rate capable of shredding high-HP targets instantly.]]
WikiText.Parent = WikiScroll

--------------------------------------------------------------------------------
-- UI COMPONENT BUILDERS
--------------------------------------------------------------------------------
local function CreateSwitcher(parent, labelText, callback)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, 0, 0, 54)
    Container.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
    Container.BorderSizePixel = 0
    Container.Parent = parent

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Container

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -60, 1, -8)
    Label.Position = UDim2.new(0, 8, 0, 4)
    Label.BackgroundTransparency = 1
    Label.Text = labelText
    Label.TextColor3 = Color3.fromRGB(220, 225, 235)
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 11
    Label.TextWrapped = true
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Container

    local SwitchBg = Instance.new("TextButton")
    SwitchBg.Size = UDim2.new(0, 42, 0, 20)
    SwitchBg.Position = UDim2.new(1, -48, 0.5, -10)
    SwitchBg.BackgroundColor3 = Color3.fromRGB(55, 60, 72)
    SwitchBg.Text = ""
    SwitchBg.AutoButtonColor = false
    SwitchBg.Parent = Container

    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(1, 0)
    SwitchCorner.Parent = SwitchBg

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 14, 0, 14)
    Knob.Position = UDim2.new(0, 3, 0.5, -7)
    Knob.BackgroundColor3 = Color3.fromRGB(200, 205, 215)
    Knob.BorderSizePixel = 0
    Knob.Parent = SwitchBg

    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = Knob

    local isOn = false
    SwitchBg.MouseButton1Click:Connect(function()
        isOn = not isOn
        local targetBg = isOn and Color3.fromRGB(65, 165, 255) or Color3.fromRGB(55, 60, 72)
        local targetPos = isOn and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        local targetKnob = isOn and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 205, 215)

        TweenService:Create(SwitchBg, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = targetBg}):Play()
        TweenService:Create(Knob, TweenInfo.new(0.2, Enum.EasingStyle.Back), {Position = targetPos, BackgroundColor3 = targetKnob}):Play()
        callback(isOn)
    end)
end

local function CreateActionButton(parent, text, accentColor, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 36)
    Btn.BackgroundColor3 = accentColor or Color3.fromRGB(35, 42, 56)
    Btn.Text = text
    Btn.TextColor3 = Color3.fromRGB(245, 248, 255)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 13
    Btn.AutoButtonColor = false
    Btn.Parent = parent

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 7)
    Corner.Parent = Btn

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(80, 90, 110)
    Stroke.Thickness = 1
    Stroke.Transparency = 0.5
    Stroke.Parent = Btn

    Btn.MouseEnter:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {BackgroundColor3 = Btn.BackgroundColor3:Lerp(Color3.new(1,1,1), 0.12)}):Play()
    end)
    Btn.MouseLeave:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {BackgroundColor3 = accentColor or Color3.fromRGB(35, 42, 56)}):Play()
    end)
    Btn.MouseButton1Click:Connect(function()
        local origSize = Btn.Size
        TweenService:Create(Btn, TweenInfo.new(0.08), {Size = UDim2.new(0.96, 0, 0, 34)}):Play()
        task.delay(0.08, function()
            TweenService:Create(Btn, TweenInfo.new(0.12), {Size = origSize}):Play()
        end)
        callback()
    end)

    return Btn
end

--------------------------------------------------------------------------------
-- DRAGGING & INTRO BANNER -> MAIN PANEL APPEAR SEQUENCE
--------------------------------------------------------------------------------
local dragging, dragInput, dragStart, startPos

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- Startup Sequence:
-- 1) Wait 2 seconds -> slide IntroBanner down from top middle
-- 2) Hold 3 seconds -> slide IntroBanner back up -> pop in MainFrame
task.spawn(function()
    task.wait(2)
    if not ScreenGui or not ScreenGui.Parent then return end

    IntroBanner.Visible = true
    local slideDown = TweenService:Create(
        IntroBanner,
        TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        { Position = UDim2.new(0.5, -160, 0, 16) }
    )
    slideDown:Play()
    slideDown.Completed:Wait()

    task.wait(3)
    if not ScreenGui or not ScreenGui.Parent then return end

    local slideUp = TweenService:Create(
        IntroBanner,
        TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        { Position = UDim2.new(0.5, -160, 0, -90) }
    )
    slideUp:Play()
    slideUp.Completed:Wait()
    IntroBanner.Visible = false

    -- Reveal MainFrame with Scale + Fade + Position Pop animation
    MainFrame.Visible = true
    TweenService:Create(UIScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
    TweenService:Create(MainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0,
        Position = UDim2.new(0.5, -260, 0.5, -175)
    }):Play()
    TweenService:Create(OuterStroke, TweenInfo.new(0.4), {Transparency = 0.25}):Play()

    task.delay(5, function()
        if FooterLabel and FooterLabel.Parent then
            FooterLabel.Text = "Check ALL OF OUR scripts in GitHub! But.. there’s only one script so…"
        end
    end)
end)

--------------------------------------------------------------------------------
-- NPC TARGETING & NETWORK OWNERSHIP CORE
--------------------------------------------------------------------------------
local function IsValidNPC(model)
    if not model or not model:IsA("Model") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if model == LocalPlayer.Character or model == OriginalCharacter then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    return (hum ~= nil and hum.Health > 0 and root ~= nil)
end

local function FindAllValidNPCs()
    local list = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and IsValidNPC(obj) then
            table.insert(list, obj)
        end
    end
    return list
end

local function KillSingleNPC(npcModel)
    if not npcModel or not npcModel.Parent then return end
    ClaimOwnershipOnModel(npcModel)
    pcall(function()
        local hum = npcModel:FindFirstChildOfClass("Humanoid")
        local root = npcModel:FindFirstChild("HumanoidRootPart") or npcModel.PrimaryPart
        if hum then
            hum.Health = 0
            hum:ChangeState(Enum.HumanoidStateType.Dead)
        end
        if root and not root.Anchored then
            root.CFrame = CFrame.new(root.Position.X, Workspace.FallenPartsDestroyHeight - 50, root.Position.Z)
        end
    end)
end

local function SetSelectedNPC(npcModel)
    if SelectionHighlight then
        pcall(function() SelectionHighlight:Destroy() end)
        SelectionHighlight = nil
    end

    SelectedNPC = npcModel
    if SelectedNPC then
        TargetBadge.Text = "Target: " .. SelectedNPC.Name
        TargetBadge.TextColor3 = Color3.fromRGB(100, 220, 140)

        SelectionHighlight = Instance.new("Highlight")
        SelectionHighlight.FillColor = Color3.fromRGB(65, 165, 255)
        SelectionHighlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        SelectionHighlight.FillTransparency = 0.65
        SelectionHighlight.OutlineTransparency = 0.1
        SelectionHighlight.Parent = SelectedNPC
    else
        TargetBadge.Text = "Target: None"
        TargetBadge.TextColor3 = Color3.fromRGB(160, 170, 190)
    end
end

-- Double-Click Selection Listener
table.insert(Connections, Mouse.Button1Down:Connect(function()
    if not DoubleClickEnabled then return end
    local target = Mouse.Target
    if not target then return end

    local model = target:FindFirstAncestorOfClass("Model")
    if IsValidNPC(model) then
        local now = tick()
        if LastClickedTarget == model and (now - LastClickTime) <= 0.4 then
            SetSelectedNPC(model)
            LastClickedTarget = nil
        else
            LastClickedTarget = model
            LastClickTime = now
        end
    end
end))

-- Continuous Simulation Radius & Network Claim Loop
table.insert(Connections, RunService.Heartbeat:Connect(function()
    if SelectedNPC and not SelectedNPC.Parent then
        SetSelectedNPC(nil)
    end

    if NetworkClaimLoopEnabled then
        ClaimOwnershipOnModel(SelectedNPC)
        if SelectedNPC and SelectedNPC.Parent then
            pcall(function()
                for _, part in ipairs(SelectedNPC:GetDescendants()) do
                    if part:IsA("BasePart") and not part.Anchored then
                        part.AssemblyLinearVelocity = Vector3.new(part.AssemblyLinearVelocity.X, part.AssemblyLinearVelocity.Y + 0.01, part.AssemblyLinearVelocity.Z)
                    end
                end
            end)
        end
    end
end))

--------------------------------------------------------------------------------
-- LEFT SIDE SWITCHERS
--------------------------------------------------------------------------------
CreateSwitcher(LeftColumn, "double click npcs to select them", function(state)
    DoubleClickEnabled = state
end)

CreateSwitcher(LeftColumn, "keep going until the owner loses the network", function(state)
    NetworkClaimLoopEnabled = state
end)

--------------------------------------------------------------------------------
-- RIGHT SIDE ACTION BUTTONS
--------------------------------------------------------------------------------

-- 1. Make that NPC jump
CreateActionButton(RightColumn, "make that npc to jump", nil, function()
    if not SelectedNPC then return end
    ClaimOwnershipOnModel(SelectedNPC)
    pcall(function()
        local hum = SelectedNPC:FindFirstChildOfClass("Humanoid")
        local root = SelectedNPC:FindFirstChild("HumanoidRootPart") or SelectedNPC.PrimaryPart
        if hum then
            hum.Sit = false
            hum.Jump = true
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
        if root and not root.Anchored then
            root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 55, root.AssemblyLinearVelocity.Z)
        end
    end)
end)

-- 2. Make that NPC sit (Classic Roblox sit animation)
CreateActionButton(RightColumn, "make that npc to sit", nil, function()
    if not SelectedNPC then return end
    ClaimOwnershipOnModel(SelectedNPC)
    pcall(function()
        local hum = SelectedNPC:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Sit = not hum.Sit
            local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
            local sitAnim = Instance.new("Animation")
            sitAnim.AnimationId = "rbxassetid://2506281703"
            local track = animator:LoadAnimation(sitAnim)
            if hum.Sit then
                track:Play()
            else
                for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
                    if t.Animation.AnimationId == "rbxassetid://2506281703" then
                        t:Stop()
                    end
                end
            end
        end
    end)
end)

-- 3. KILL THAT NPC
CreateActionButton(RightColumn, "KILL THAT NPC", Color3.fromRGB(145, 38, 45), function()
    if not SelectedNPC then return end
    KillSingleNPC(SelectedNPC)
end)

-- 4. KILL ALL NPCS. (Big white circle on you -> fast up to sky -> 3s shake -> BOOM + white flash + sound 140278004623742)
CreateActionButton(RightColumn, "KILL ALL NPCS.", Color3.fromRGB(175, 42, 52), function()
    if KillAllInProgress then return end
    KillAllInProgress = true

    task.spawn(function()
        local ok, err = pcall(function()
            local allNpcs = FindAllValidNPCs()
            local refChar = OriginalCharacter or LocalPlayer.Character
            local myRoot = refChar and (refChar:FindFirstChild("HumanoidRootPart") or refChar.PrimaryPart)
            local startPos = myRoot and myRoot.Position or (Camera and Camera.CFrame.Position) or Vector3.new(0, 10, 0)
            local skyPos = startPos + Vector3.new(0, 135, 0)

            local bigWhiteCircle = Instance.new("Part")
            bigWhiteCircle.Name = "Igdddjdvddhy_BigWhiteCircle"
            bigWhiteCircle.Shape = Enum.PartType.Cylinder
            bigWhiteCircle.Material = Enum.Material.Neon
            bigWhiteCircle.Color = Color3.fromRGB(255, 255, 255)
            bigWhiteCircle.Anchored = true
            bigWhiteCircle.CanCollide = false
            bigWhiteCircle.CastShadow = false
            bigWhiteCircle.Size = Vector3.new(1.5, 44, 44)
            bigWhiteCircle.CFrame = CFrame.new(startPos.X, startPos.Y - 1.5, startPos.Z) * CFrame.Angles(0, 0, math.rad(90))
            bigWhiteCircle.Parent = Workspace

            local riseTween = TweenService:Create(
                bigWhiteCircle,
                TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { CFrame = CFrame.new(skyPos) * CFrame.Angles(0, 0, math.rad(90)) }
            )
            riseTween:Play()
            riseTween.Completed:Wait()

            local elapsed = 0
            while elapsed < 3 do
                local dt = RunService.RenderStepped:Wait()
                elapsed += dt

                if bigWhiteCircle.Parent then
                    bigWhiteCircle.CFrame = CFrame.new(
                        skyPos + Vector3.new(
                            math.random(-35, 35) * 0.12,
                            math.random(-20, 20) * 0.08,
                            math.random(-35, 35) * 0.12
                        )
                    ) * CFrame.Angles(0, 0, math.rad(90))
                end

                if Workspace.CurrentCamera then
                    Workspace.CurrentCamera.CFrame = Workspace.CurrentCamera.CFrame * CFrame.new(
                        math.random(-8, 8) * 0.06,
                        math.random(-8, 8) * 0.06,
                        math.random(-8, 8) * 0.06
                    )
                end
            end

            local boomSound = Instance.new("Sound")
            boomSound.Name = "Igdddjdvddhy_BoomEffect"
            boomSound.SoundId = "rbxassetid://140278004623742"
            boomSound.Volume = 3
            boomSound.Parent = Workspace
            pcall(function()
                boomSound:Play()
            end)

            WhiteFlashOverlay.Visible = true
            WhiteFlashOverlay.BackgroundTransparency = 0

            for _, npc in ipairs(allNpcs) do
                KillSingleNPC(npc)
            end

            pcall(function()
                bigWhiteCircle:Destroy()
            end)

            local flashTween = TweenService:Create(
                WhiteFlashOverlay,
                TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { BackgroundTransparency = 1 }
            )
            flashTween:Play()
            flashTween.Completed:Wait()
            WhiteFlashOverlay.Visible = false

            task.delay(3, function()
                pcall(function()
                    boomSound:Destroy()
                end)
            end)
        end)

        if not ok then
            warn("KILL ALL NPCS. error:", err)
            WhiteFlashOverlay.Visible = false
        end
        KillAllInProgress = false
    end)
end)

-- 5. Butcher Simulator ^q^ Wiki Button
CreateActionButton(RightColumn, "butcher simulator ^q^", Color3.fromRGB(85, 45, 95), function()
    TweenService:Create(WikiFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0)
    }):Play()
end)

CloseWikiBtn.MouseButton1Click:Connect(function()
    TweenService:Create(WikiFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
        Position = UDim2.new(1, 0, 0, 0)
    }):Play()
end)

-- 6. Make that NPC follow you
local FollowBtn
FollowBtn = CreateActionButton(RightColumn, "make that npc to follow you", nil, function()
    FollowLoopEnabled = not FollowLoopEnabled
    FollowToken += 1
    local activeToken = FollowToken

    FollowBtn.Text = FollowLoopEnabled and "following you (click to stop)" or "make that npc to follow you"
    FollowBtn.BackgroundColor3 = FollowLoopEnabled and Color3.fromRGB(45, 115, 75) or Color3.fromRGB(35, 42, 56)

    if FollowLoopEnabled then
        task.spawn(function()
            while FollowLoopEnabled and FollowToken == activeToken and SelectedNPC and SelectedNPC.Parent do
                ClaimOwnershipOnModel(SelectedNPC)
                pcall(function()
                    local hum = SelectedNPC:FindFirstChildOfClass("Humanoid")
                    local refChar = OriginalCharacter or LocalPlayer.Character
                    local myRoot = refChar and (refChar:FindFirstChild("HumanoidRootPart") or refChar.PrimaryPart)
                    if hum and myRoot then
                        hum:MoveTo(myRoot.Position - (myRoot.CFrame.LookVector * 4))
                    end
                end)
                task.wait(0.15)
            end

            if FollowToken == activeToken then
                FollowLoopEnabled = false
                FollowBtn.Text = "make that npc to follow you"
                FollowBtn.BackgroundColor3 = Color3.fromRGB(35, 42, 56)
            end
        end)
    end
end)

-- 7. Control that NPC (Swap character control; freeze original body)
local ControlBtn
ControlBtn = CreateActionButton(RightColumn, "control that npc", Color3.fromRGB(45, 85, 145), function()
    if not ControllingNPC then
        if not SelectedNPC or not SelectedNPC.Parent then return end
        local npcHum = SelectedNPC:FindFirstChildOfClass("Humanoid")
        local myChar = LocalPlayer.Character
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar.PrimaryPart)

        if npcHum and myChar and myHum and myRoot then
            StopControlMode(nil)
            ClaimOwnershipOnModel(SelectedNPC)

            ControllingNPC = true
            OriginalCharacter = myChar

            pcall(function()
                myRoot.Anchored = true
                myHum.WalkSpeed = 0
                myHum.JumpPower = 0
                LocalPlayer.Character = SelectedNPC
                if Workspace.CurrentCamera then
                    Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
                    Workspace.CurrentCamera.CameraSubject = npcHum
                end
            end)

            Connections.ControlLoop = RunService.RenderStepped:Connect(function()
                if not ControllingNPC then return end
                if not SelectedNPC or not SelectedNPC.Parent then
                    StopControlMode(ControlBtn)
                    return
                end
                local activeHum = SelectedNPC:FindFirstChildOfClass("Humanoid")
                local activeRoot = SelectedNPC:FindFirstChild("HumanoidRootPart") or SelectedNPC.PrimaryPart
                if not activeHum or activeHum.Health <= 0 or not activeRoot then
                    StopControlMode(ControlBtn)
                    return
                end
                ClaimOwnershipOnModel(SelectedNPC)
                pcall(function()
                    activeHum:Move(myHum.MoveDirection, false)
                end)
            end)

            Connections.JumpInput = UserInputService.JumpRequest:Connect(function()
                if ControllingNPC and SelectedNPC and SelectedNPC.Parent then
                    local activeHum = SelectedNPC:FindFirstChildOfClass("Humanoid")
                    if activeHum then
                        activeHum.Jump = true
                    end
                end
            end)

            ControlBtn.Text = "stop controlling npc"
            ControlBtn.BackgroundColor3 = Color3.fromRGB(165, 95, 35)
        end
    else
        StopControlMode(ControlBtn)
    end
end)

-- Cleanup on GUI Destroy
table.insert(Connections, ScreenGui.Destroying:Connect(function()
    FollowLoopEnabled = false
    FollowToken += 1
    NetworkClaimLoopEnabled = false
    StopControlMode(nil)
    if SelectionHighlight then
        pcall(function() SelectionHighlight:Destroy() end)
        SelectionHighlight = nil
    end
    for _, conn in pairs(Connections) do
        SafeDisconnect(conn)
    end
end))
