local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- [ WEB-APP THEME CONSTANTS ]
local THEME = {
    Background = Color3.fromRGB(15, 17, 26),
    Sidebar = Color3.fromRGB(20, 22, 34),
    CardBg = Color3.fromRGB(26, 28, 42),
    Accent = Color3.fromRGB(65, 130, 245),
    AccentHover = Color3.fromRGB(85, 150, 255),
    TextTitle = Color3.fromRGB(240, 240, 245),
    TextSub = Color3.fromRGB(160, 165, 180),
    Outline = Color3.fromRGB(40, 45, 60),
    CloseRed = Color3.fromRGB(255, 95, 95)
}

-- [ PERSISTENCE STATE ]
local State = {
    Speed = 16,
    SpeedPerm = false,
    Jump = 50,
    JumpPerm = false
}

-- [ BUG FIX LOOP ]
RunService.Heartbeat:Connect(function()
    local char = Players.LocalPlayer and Players.LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if State.SpeedPerm and hum.WalkSpeed ~= State.Speed then
                hum.WalkSpeed = State.Speed
            end
            if State.JumpPerm then
                hum.UseJumpPower = true
                if hum.JumpPower ~= State.Jump then
                    hum.JumpPower = State.Jump
                end
            end
        end
    end
end)

-- [ UI HELPER FRAMEWORK ]
local function Create(className, props)
    local inst = Instance.new(className)
    for k, v in pairs(props) do
        inst[k] = v
    end
    return inst
end

local function Tween(obj, props, duration, style, direction)
    local tInfo = TweenInfo.new(
        duration or 0.3,
        style or Enum.EasingStyle.Quint,
        direction or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(obj, tInfo, props)
    tween:Play()
    return tween
end

-- [ MASTER GUI SETUP ]
local function ResolveParentGui()
    if gethui then
        local ok, res = pcall(gethui)
        if ok and res then return res end
    end
    local okCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
    if okCore and coreGui then
        local testOk = pcall(function()
            local folder = Instance.new("Folder")
            folder.Parent = coreGui
            folder:Destroy()
        end)
        if testOk then return coreGui end
    end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local ParentGui = ResolveParentGui()

local ScreenGui = Create("ScreenGui", {
    Name = "IgdddjdvddhySystem_Premium_Final",
    DisplayOrder = 999999,
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    Enabled = true,
    Parent = ParentGui
})

-- [ NOTIFICATION SYSTEM ]
local function ShowNotification(title, content)
    local Alert = Create("Frame", {
        Size = UDim2.new(0, 300, 0, 150),
        Position = UDim2.new(0.5, -150, 0.5, -75),
        BackgroundColor3 = THEME.CardBg,
        ZIndex = 999999,
        Parent = ScreenGui
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = Alert })
    Create("UIStroke", { Color = THEME.CloseRed, Thickness = 2, Parent = Alert })

    Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 40),
        Position = UDim2.new(0, 0, 0, 10),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = THEME.CloseRed,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        ZIndex = 1000000,
        Parent = Alert
    })
    Create("TextLabel", {
        Size = UDim2.new(1, -40, 0, 50),
        Position = UDim2.new(0, 20, 0, 50),
        BackgroundTransparency = 1,
        Text = content,
        TextColor3 = THEME.TextTitle,
        Font = Enum.Font.Gotham,
        TextSize = 14,
        TextWrapped = true,
        ZIndex = 1000000,
        Parent = Alert
    })

    local CloseBtn = Create("TextButton", {
        Size = UDim2.new(0, 100, 0, 30),
        Position = UDim2.new(0.5, -50, 0.8, -15),
        BackgroundColor3 = THEME.Outline,
        Text = "Understand",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        ZIndex = 1000000,
        Parent = Alert
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = CloseBtn })

    CloseBtn.MouseButton1Click:Connect(function()
        Alert:Destroy()
    end)
end

-- [ CUSTOM UNIVERSAL COMPONENTS ]
local function CreateSlider(parent, title, min, max, initial, callback)
    local startVal = math.clamp(initial or min, min, max)
    local initRatio = (max > min) and ((startVal - min) / (max - min)) or 0

    local Container = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 60),
        BackgroundColor3 = THEME.CardBg,
        Parent = parent
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Container })
    Create("UIStroke", { Color = THEME.Outline, Thickness = 1, Parent = Container })

    Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.new(0, 10, 0, 5),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = THEME.TextTitle,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Container
    })

    local SliderBg = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 6),
        Position = UDim2.new(0, 10, 0, 40),
        BackgroundColor3 = THEME.Background,
        Parent = Container
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = SliderBg })

    local SliderFill = Create("Frame", {
        Size = UDim2.new(initRatio, 0, 1, 0),
        BackgroundColor3 = THEME.Accent,
        Parent = SliderBg
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = SliderFill })

    local ValueText = Create("TextLabel", {
        Size = UDim2.new(0, 80, 0, 20),
        Position = UDim2.new(1, -90, 0, 5),
        BackgroundTransparency = 1,
        Text = tostring(startVal),
        TextColor3 = THEME.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = Container
    })

    local dragging = false
    SliderBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local relativeX = math.clamp((input.Position.X - SliderBg.AbsolutePosition.X) / SliderBg.AbsoluteSize.X, 0, 1)
            Tween(SliderFill, { Size = UDim2.new(relativeX, 0, 1, 0) }, 0.1)
            local val = math.floor(min + (max - min) * relativeX)
            ValueText.Text = tostring(val)
            callback(val)
        end
    end)
end

local function CreateToggle(parent, text, initial, callback)
    local Container = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 45),
        BackgroundColor3 = THEME.CardBg,
        Parent = parent
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Container })
    Create("UIStroke", { Color = THEME.Outline, Thickness = 1, Parent = Container })

    Create("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        Position = UDim2.new(0, 15, 0, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = THEME.TextTitle,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Container
    })

    local ToggleBtn = Create("TextButton", {
        Size = UDim2.new(0, 40, 0, 20),
        Position = UDim2.new(1, -55, 0.5, -10),
        BackgroundColor3 = initial and THEME.Accent or THEME.Outline,
        Text = "",
        Parent = Container
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ToggleBtn })

    local state = initial
    ToggleBtn.MouseButton1Click:Connect(function()
        state = not state
        Tween(ToggleBtn, { BackgroundColor3 = state and THEME.Accent or THEME.Outline }, 0.2)
        callback(state)
    end)
end

local HubWindow = Create("Frame", {
    Size = UDim2.new(0, 600, 0, 400),
    Position = UDim2.new(0.5, -300, 0.5, -200),
    BackgroundColor3 = THEME.Background,
    ClipsDescendants = true,
    Visible = false,
    Parent = ScreenGui
})
Create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = HubWindow })
Create("UIStroke", { Color = THEME.Outline, Thickness = 1, Parent = HubWindow })

-- [ TOP BAR ]
local TopBar = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 45),
    BackgroundColor3 = THEME.Sidebar,
    BorderSizePixel = 0,
    Active = true,
    Selectable = true,
    Parent = HubWindow
})
Create("UIStroke", { Color = THEME.Outline, Thickness = 1, Parent = TopBar })
Create("TextLabel", {
    Size = UDim2.new(1, -150, 1, 0),
    Position = UDim2.new(0, 20, 0, 0),
    BackgroundTransparency = 1,
    Text = "IGD DASHBOARD",
    TextColor3 = THEME.TextTitle,
    Font = Enum.Font.GothamBlack,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = TopBar
})

-- [ CONTROL BUTTONS ]
local BtnContainer = Create("Frame", {
    Size = UDim2.new(0, 120, 1, 0),
    Position = UDim2.new(1, -120, 0, 0),
    BackgroundTransparency = 1,
    Parent = TopBar
})
Create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    Padding = UDim.new(0, 5),
    Parent = BtnContainer
})

local function CreateTopBtn(text, color, cb)
    local b = Create("TextButton", {
        Size = UDim2.new(0, 35, 1, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        Parent = BtnContainer
    })
    b.MouseButton1Click:Connect(cb)
end

local min = false
local expanded = false
CreateTopBtn("-", Color3.new(1, 1, 1), function()
    min = not min
    local targetW = expanded and 800 or 600
    local targetH = min and 45 or (expanded and 500 or 400)
    Tween(HubWindow, {
        Size = UDim2.new(0, targetW, 0, targetH),
        Position = UDim2.new(0.5, -targetW / 2, 0.5, -targetH / 2)
    }, 0.3)
end)
CreateTopBtn("[]", Color3.new(1, 1, 1), function()
    expanded = not expanded
    local targetW = expanded and 800 or 600
    local targetH = min and 45 or (expanded and 500 or 400)
    Tween(HubWindow, {
        Size = UDim2.new(0, targetW, 0, targetH),
        Position = UDim2.new(0.5, -targetW / 2, 0.5, -targetH / 2)
    }, 0.3)
end)
CreateTopBtn("X", THEME.CloseRed, function()
    ScreenGui:Destroy()
end)

-- [ MOBILE & DESKTOP DRAG LOGIC ]
local dragging, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = HubWindow.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        HubWindow.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- [ SIDEBAR SYSTEM ]
local Sidebar = Create("Frame", {
    Size = UDim2.new(0, 160, 1, -45),
    Position = UDim2.new(0, 0, 0, 45),
    BackgroundColor3 = THEME.Sidebar,
    BorderSizePixel = 0,
    Parent = HubWindow
})
Create("UIStroke", { Color = THEME.Outline, Thickness = 1, Parent = Sidebar })
Create("UIListLayout", {
    Padding = UDim.new(0, 5),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = Sidebar
})
Create("UIPadding", { PaddingTop = UDim.new(0, 15), Parent = Sidebar })

local ContentViewer = Create("Frame", {
    Size = UDim2.new(1, -160, 1, -45),
    Position = UDim2.new(0, 160, 0, 45),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    Parent = HubWindow
})
local PageLayout = Create("UIPageLayout", {
    EasingStyle = Enum.EasingStyle.Quint,
    TweenTime = 0.5,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = ContentViewer
})

local tabs = {}
local function SelectTab(id)
    local target = tabs[id]
    if not target then return end
    PageLayout:JumpTo(target.Page)
    for tId, data in pairs(tabs) do
        local active = (tId == id)
        Tween(data.Indicator, { Size = UDim2.new(0, 3, active and 0.6 or 0, 0) }, 0.3)
        Tween(data.Label, { TextColor3 = active and THEME.TextTitle or THEME.TextSub }, 0.3)
        Tween(data.BtnBg, { BackgroundTransparency = active and 0.8 or 1 }, 0.3)
    end
end

local function AddTab(id, name, order)
    local Btn = Create("TextButton", {
        Size = UDim2.new(0.85, 0, 0, 38),
        BackgroundTransparency = 1,
        Text = "",
        LayoutOrder = order,
        Parent = Sidebar
    })
    local BtnBg = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = THEME.CardBg,
        BackgroundTransparency = 1,
        Parent = Btn
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = BtnBg })
    local Indicator = Create("Frame", {
        Size = UDim2.new(0, 3, 0, 0),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = THEME.Accent,
        Parent = BtnBg
    })
    Create("TextLabel", {
        Size = UDim2.new(1, -30, 1, 0),
        Position = UDim2.new(0, 15, 0, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = THEME.TextSub,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = BtnBg
    })

    local Page = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ScrollBarThickness = 2,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        BorderSizePixel = 0,
        LayoutOrder = order,
        Parent = ContentViewer
    })
    Create("UIPadding", {
        PaddingTop = UDim.new(0, 20),
        PaddingLeft = UDim.new(0, 20),
        PaddingRight = UDim.new(0, 20),
        PaddingBottom = UDim.new(0, 20),
        Parent = Page
    })
    Create("UIListLayout", { Padding = UDim.new(0, 10), Parent = Page })

    tabs[id] = {
        BtnBg = BtnBg,
        Indicator = Indicator,
        Label = BtnBg:FindFirstChildOfClass("TextLabel"),
        Page = Page
    }
    Btn.MouseButton1Click:Connect(function()
        SelectTab(id)
    end)
    return Page
end

local ScriptsTab = AddTab("Scripts", "Scripts Library", 1)
local UpdatesTab = AddTab("Updates", "Changelog", 2)
local UniversalTab = AddTab("Universal", "Universal", 3)
SelectTab("Scripts")

-- [ CHANGELOG CONTENT ]
local LogCard = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 75),
    BackgroundColor3 = THEME.CardBg,
    Parent = UpdatesTab
})
Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = LogCard })
Create("UIStroke", { Color = THEME.Outline, Thickness = 1, Parent = LogCard })
Create("TextLabel", {
    Size = UDim2.new(1, -24, 1, -16),
    Position = UDim2.new(0, 12, 0, 8),
    BackgroundTransparency = 1,
    Text = "v1.0 - Igdddjdvddhy Hub dashboard ready with Scripts Library, Changelog, and Universal controls.",
    TextColor3 = THEME.TextSub,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = LogCard
})

-- [ UNIVERSAL TAB CONTENT ]
CreateSlider(UniversalTab, "Speed Changer (Max 100k)", 16, 100000, State.Speed, function(v)
    State.Speed = v
    local char = Players.LocalPlayer and Players.LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = v
    end
end)

CreateToggle(UniversalTab, "Perm Speed (Respawn)", State.SpeedPerm, function(v)
    State.SpeedPerm = v
end)

CreateSlider(UniversalTab, "Jump Changer (Max 500)", 50, 500, State.Jump, function(v)
    State.Jump = v
    local char = Players.LocalPlayer and Players.LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = v
    end
end)

CreateToggle(UniversalTab, "Perm Jump (Respawn)", State.JumpPerm, function(v)
    State.JumpPerm = v
end)

for i = 1, 30 do
    CreateToggle(UniversalTab, "Universal Setting #" .. i, false, function() end)
end

-- [ SCRIPT CARDS ]
local function CreateScriptCard(parent, titleText, descText, actionCallback, needsVerify, imageId)
    local hasBanner = imageId ~= nil and imageId ~= ""
    local cardHeight = hasBanner and 150 or 80
    local textYOffset = hasBanner and 85 or 15
    local btnYOffset = hasBanner and 95 or 22.5

    local Card = Create("Frame", {
        Size = UDim2.new(1, 0, 0, cardHeight),
        BackgroundColor3 = THEME.CardBg,
        Parent = parent
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Card })
    Create("UIStroke", { Color = THEME.Outline, Thickness = 1, Parent = Card })

    if hasBanner then
        local BannerFrame = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 70),
            BackgroundColor3 = THEME.Background,
            Parent = Card
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = BannerFrame })
        Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxthumb://type=Asset&id=" .. tostring(imageId) .. "&w=420&h=420",
            ScaleType = Enum.ScaleType.Crop,
            Parent = BannerFrame
        })
    end

    Create("TextLabel", {
        Size = UDim2.new(1, -120, 0, 20),
        Position = UDim2.new(0, 15, 0, textYOffset),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = THEME.TextTitle,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Card
    })
    Create("TextLabel", {
        Size = UDim2.new(1, -120, 0, 30),
        Position = UDim2.new(0, 15, 0, textYOffset + 22),
        BackgroundTransparency = 1,
        Text = descText,
        TextColor3 = THEME.TextSub,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Card
    })

    local ActionBtn = Create("TextButton", {
        Size = UDim2.new(0, 90, 0, 35),
        Position = UDim2.new(1, -105, 0, btnYOffset),
        BackgroundColor3 = THEME.Accent,
        Text = "Execute",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        Parent = Card
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = ActionBtn })

    ActionBtn.MouseButton1Click:Connect(function()
        if needsVerify then
            ShowNotification("Verification Required", titleText .. " is pending verification before execution.")
            return
        end
        if actionCallback then
            actionCallback()
        end
    end)
end

CreateScriptCard(ScriptsTab, "99 Nights in the Forest", "Protocol pending verification.", function()
    warn("99 Nights Executed")
end, true, "110140847664051")

CreateScriptCard(ScriptsTab, "Animal Hospital Auto-Farm", "Automatically handles patient care.", function()
    warn("Animal Hospital Auto-Farm triggered")
end, false, "107876556793466")

CreateScriptCard(ScriptsTab, "Nullscape [DOOM IN BLOOM]", "Advanced farming and utility.", function()
    ShowNotification("WARNING", "This game contains anti-cheat, and may catch you.")
end, false, "130389521818179")

-- [ SHOW UI ]
task.spawn(function()
    task.wait(1.0)
    HubWindow.Visible = true
    HubWindow.Size = UDim2.new(0, 0, 0, 0)
    Tween(HubWindow, { Size = UDim2.new(0, 600, 0, 400) }, 0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end)
