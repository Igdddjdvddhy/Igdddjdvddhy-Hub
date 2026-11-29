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
-- UI CONSTRUCTION & STYLING
--------------------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "IgdddjdvddhyHub_NPCPanel"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

-- Main Window Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 520, 0, 350)
MainFrame.Position = UDim2.new(0.5, -260, 0.5, -175)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Floating Gray Outer Border
local OuterStroke = Instance.new("UIStroke")
OuterStroke.Color = Color3.fromRGB(115, 120, 130)
OuterStroke.Thickness = 2
OuterStroke.Transparency = 0.25
OuterStroke.Parent = MainFrame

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

-- Main Content Container (Left = Toggles, Right = Actions)
local ContentContainer = Instance.new("Frame")
ContentContainer.Name = "ContentContainer"
ContentContainer.Size = UDim2.new(1, -24, 1, -54)
ContentContainer.Position = UDim2.new(0, 12, 0, 48)
ContentContainer.BackgroundTransparency = 1
ContentContainer.Parent = MainFrame

-- Left Column (Switchers)
local LeftColumn = Instance.new("Frame")
LeftColumn.Name = "LeftColumn"
LeftColumn.Size = UDim2.new(0.48, -6, 1, 0)
LeftColumn.BackgroundColor3 = Color3.fromRGB(23, 26, 34)
LeftColumn.BorderSizePixel = 0
LeftColumn.Parent = ContentContainer

local LeftCorner = Instance.new("UICorner")
LeftCorner.CornerRadius = UDim.new(0, 8)
LeftCorner.Parent = LeftColumn

local LeftLayout = Instance.new("UIListLayout")
LeftLayout.Padding = UDim.new(0, 10)
LeftLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
LeftLayout.Parent = LeftColumn

local LeftPadding = Instance.new("UIPadding")
LeftPadding.PaddingTop = UDim.new(0, 12)
LeftPadding.PaddingLeft = UDim.new(0, 10)
LeftPadding.PaddingRight = UDim.new(0, 10)
LeftPadding.Parent = LeftColumn

-- Right Column (Action Buttons)
local RightColumn = Instance.new("ScrollingFrame")
RightColumn.Name = "RightColumn"
RightColumn.Size = UDim2.new(0.52, -6, 1, 0)
RightColumn.Position = UDim2.new(0.48, 6, 0, 0)
RightColumn.BackgroundColor3 = Color3.fromRGB(23, 26, 34)
RightColumn.BorderSizePixel = 0
RightColumn.ScrollBarThickness = 3
RightColumn.ScrollBarImageColor3 = Color3.fromRGB(90, 100, 120)
RightColumn.CanvasSize = UDim2.new(0, 0, 0, 320)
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
    Container.Size = UDim2.new(1, 0, 0, 68)
    Container.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
    Container.BorderSizePixel = 0
    Container.Parent = parent

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Container

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -68, 1, -12)
    Label.Position = UDim2.new(0, 10, 0, 6)
    Label.BackgroundTransparency = 1
    Label.Text = labelText
    Label.TextColor3 = Color3.fromRGB(220, 225, 235)
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 12
    Label.TextWrapped = true
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Container

    local SwitchBg = Instance.new("TextButton")
    SwitchBg.Size = UDim2.new(0, 44, 0, 22)
    SwitchBg.Position = UDim2.new(1, -54, 0.5, -11)
    SwitchBg.BackgroundColor3 = Color3.fromRGB(55, 60, 72)
    SwitchBg.Text = ""
    SwitchBg.AutoButtonColor = false
    SwitchBg.Parent = Container

    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(1, 0)
    SwitchCorner.Parent = SwitchBg

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 16, 0, 16)
    Knob.Position = UDim2.new(0, 3, 0.5, -8)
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
        local targetPos = isOn and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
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
-- DRAGGING & COOL APPEAR ANIMATION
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

-- Cool Appear Animation (Scale + Fade + Position Pop)
local UIScale = Instance.new("UIScale")
UIScale.Scale = 0.75
UIScale.Parent = MainFrame

MainFrame.BackgroundTransparency = 1
OuterStroke.Transparency = 1
MainFrame.Position = UDim2.new(0.5, -260, 0.5, -140)

TweenService:Create(UIScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
TweenService:Create(MainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
    BackgroundTransparency = 0,
    Position = UDim2.new(0.5, -260, 0.5, -175)
}):Play()
TweenService:Create(OuterStroke, TweenInfo.new(0.4), {Transparency = 0.25}):Play()

--------------------------------------------------------------------------------
-- NPC TARGETING & NETWORK OWNERSHIP CORE
--------------------------------------------------------------------------------
local function IsValidNPC(model)
    if not model or not model:IsA("Model") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if model == LocalPlayer.Character then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    return (hum ~= nil and hum.Health > 0 and root ~= nil)
end

local function SetSelectedNPC(npcModel)
    if SelectionHighlight then
        SelectionHighlight:Destroy()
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
Mouse.Button1Down:Connect(function()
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
end)

-- Continuous Simulation Radius & Network Claim Loop
RunService.Heartbeat:Connect(function()
    if NetworkClaimLoopEnabled then
        pcall(function()
            if sethiddenproperty then
                sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
                sethiddenproperty(LocalPlayer, "MaxSimulationRadius", math.huge)
            end
        end)

        if SelectedNPC and SelectedNPC.Parent then
            local root = SelectedNPC:FindFirstChild("HumanoidRootPart") or SelectedNPC.PrimaryPart
            if root then
                for _, part in ipairs(SelectedNPC:GetDescendants()) do
                    if part:IsA("BasePart") and not part.Anchored then
                        part.Velocity = Vector3.new(part.Velocity.X, part.Velocity.Y + 0.01, part.Velocity.Z)
                    end
                end
            end
        end
    end
end)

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
    local hum = SelectedNPC:FindFirstChildOfClass("Humanoid")
    local root = SelectedNPC:FindFirstChild("HumanoidRootPart")
    if hum then
        hum.Jump = true
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
    if root and not root.Anchored then
        root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 55, root.AssemblyLinearVelocity.Z)
    end
end)

-- 2. Make that NPC sit (Classic Roblox sit animation)
CreateActionButton(RightColumn, "make that npc to sit", nil, function()
    if not SelectedNPC then return end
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

-- 3. KILL THAT NPC
CreateActionButton(RightColumn, "KILL THAT NPC", Color3.fromRGB(145, 38, 45), function()
    if not SelectedNPC then return end
    local hum = SelectedNPC:FindFirstChildOfClass("Humanoid")
    local root = SelectedNPC:FindFirstChild("HumanoidRootPart")
    if hum then
        hum.Health = 0
        hum:ChangeState(Enum.HumanoidStateType.Dead)
    end
    if root and not root.Anchored then
        root.CFrame = CFrame.new(root.Position.X, Workspace.FallenPartsDestroyHeight - 50, root.Position.Z)
    end
end)

-- 4. Butcher Simulator ^q^ Wiki Button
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

-- 5. Make that NPC follow you
local FollowBtn
FollowBtn = CreateActionButton(RightColumn, "make that npc to follow you", nil, function()
    FollowLoopEnabled = not FollowLoopEnabled
    FollowBtn.Text = FollowLoopEnabled and "following you (click to stop)" or "make that npc to follow you"
    FollowBtn.BackgroundColor3 = FollowLoopEnabled and Color3.fromRGB(45, 115, 75) or Color3.fromRGB(35, 42, 56)

    if FollowLoopEnabled then
        task.spawn(function()
            while FollowLoopEnabled and SelectedNPC and SelectedNPC.Parent do
                local hum = SelectedNPC:FindFirstChildOfClass("Humanoid")
                local myChar = LocalPlayer.Character
                local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
                if hum and myRoot then
                    hum:MoveTo(myRoot.Position - (myRoot.CFrame.LookVector * 4))
                end
                task.wait(0.15)
            end
        end)
    end
end)

-- 6. Control that NPC (Swap character control; freeze original body)
local ControlBtn
ControlBtn = CreateActionButton(RightColumn, "control that npc", Color3.fromRGB(45, 85, 145), function()
    if not ControllingNPC then
        if not SelectedNPC then return end
        local npcHum = SelectedNPC:FindFirstChildOfClass("Humanoid")
        local myChar = LocalPlayer.Character
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

        if npcHum and myChar and myHum and myRoot then
            ControllingNPC = true
            OriginalCharacter = myChar

            myRoot.Anchored = true
            myHum.WalkSpeed = 0
            myHum.JumpPower = 0

            LocalPlayer.Character = SelectedNPC
            Camera.CameraSubject = npcHum

            Connections.ControlLoop = RunService.RenderStepped:Connect(function()
                if not ControllingNPC or not SelectedNPC or not SelectedNPC.Parent then return end
                npcHum:Move(myHum.MoveDirection, false)
            end)

            Connections.JumpInput = UserInputService.JumpRequest:Connect(function()
                if ControllingNPC and npcHum then
                    npcHum.Jump = true
                end
            end)

            ControlBtn.Text = "stop controlling npc"
            ControlBtn.BackgroundColor3 = Color3.fromRGB(165, 95, 35)
        end
    else
        ControllingNPC = false
        if Connections.ControlLoop then Connections.ControlLoop:Disconnect() end
        if Connections.JumpInput then Connections.JumpInput:Disconnect() end

        if OriginalCharacter and OriginalCharacter.Parent then
            local origHum = OriginalCharacter:FindFirstChildOfClass("Humanoid")
            local origRoot = OriginalCharacter:FindFirstChild("HumanoidRootPart")
            if origRoot then origRoot.Anchored = false end
            if origHum then
                origHum.WalkSpeed = 16
                origHum.JumpPower = 50
                Camera.CameraSubject = origHum
            end
            LocalPlayer.Character = OriginalCharacter
        end

        ControlBtn.Text = "control that npc"
        ControlBtn.BackgroundColor3 = Color3.fromRGB(45, 85, 145)
    end
end)
