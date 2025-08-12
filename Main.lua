local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local ACCENT_COLOR = Color3.fromRGB(255, 193, 112) -- pastel orange
local ACCENT_COLOR_2 = Color3.fromRGB(255, 236, 158) -- pastel yellow
local PASTEL_RED = Color3.fromRGB(255, 180, 180)
local PASTEL_PINK = Color3.fromRGB(255, 192, 203)

local PastelPalette = {
    ACCENT_COLOR_2, -- pastel yellow
    ACCENT_COLOR,   -- pastel orange
    PASTEL_RED,     -- pastel red
    PASTEL_PINK     -- pastel pink
}

local function getPastelFromTime(baseTime, offset, speed)
    local cycleSpeed = speed or 0.4
    local t = (baseTime or tick()) * cycleSpeed + (offset or 0)
    local n = #PastelPalette
    local pos = t % n
    local idxA = math.floor(pos) + 1
    local idxB = (idxA % n) + 1
    local alpha = pos - math.floor(pos)
    return PastelPalette[idxA]:Lerp(PastelPalette[idxB], alpha)
end
local function tweenProperty(instance, duration, goalProps, easingStyle, easingDirection)
    local info = TweenInfo.new(duration or 0.2, easingStyle or Enum.EasingStyle.Quad, easingDirection or Enum.EasingDirection.Out)
    local tween = TweenService:Create(instance, info, goalProps)
    tween:Play()
    return tween
end
local cleanup -- forward declaration for top-bar Close button handler

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RAGZ"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

local blur = Instance.new("BlurEffect")
blur.Size = 0
blur.Parent = Lighting

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 480, 0, 360)
MainFrame.Position = UDim2.new(0, 200, 0, 150)
MainFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = true
MainFrame.Parent = ScreenGui
local DefaultWindowSize = MainFrame.Size

local Shadow = Instance.new("Frame")
Shadow.Name = "Shadow"
Shadow.Size = UDim2.new(1, 24, 1, 24)
Shadow.Position = UDim2.new(0, -12, 0, -12)
Shadow.BackgroundColor3 = Color3.new(0, 0, 0)
Shadow.BackgroundTransparency = 0.85
Shadow.BorderSizePixel = 0
Shadow.ZIndex = MainFrame.ZIndex - 1
Shadow.Parent = MainFrame

local function addCorner(frame, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = radius or UDim.new(0, 16)
    corner.Parent = frame
end
addCorner(MainFrame)
addCorner(Shadow)

local bgGradient = Instance.new("UIGradient")
bgGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 24, 18)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 12, 10))
})
bgGradient.Rotation = 90
bgGradient.Parent = MainFrame

local frameStroke = Instance.new("UIStroke")
frameStroke.Thickness = 1.5
frameStroke.Color = ACCENT_COLOR_2
frameStroke.Transparency = 0.82
frameStroke.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = Color3.fromRGB(24, 20, 16)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Text = "RAGZ"
Title.Size = UDim2.new(1, -120, 1, 0)
Title.Position = UDim2.new(0, 14, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = ACCENT_COLOR_2
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Size = UDim2.new(0, 36, 0, 28)
MinimizeButton.Position = UDim2.new(1, -84, 0.5, -14)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(36, 28, 18)
MinimizeButton.AutoButtonColor = false
MinimizeButton.Text = "—"
MinimizeButton.TextColor3 = ACCENT_COLOR_2
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.TextSize = 18
MinimizeButton.BorderSizePixel = 0
MinimizeButton.Parent = TopBar
addCorner(MinimizeButton, UDim.new(0, 8))

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 36, 0, 28)
CloseButton.Position = UDim2.new(1, -44, 0.5, -14)
CloseButton.BackgroundColor3 = Color3.fromRGB(48, 24, 20)
CloseButton.AutoButtonColor = false
CloseButton.Text = "×"
CloseButton.TextColor3 = Color3.fromRGB(255, 184, 164)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 18
CloseButton.BorderSizePixel = 0
CloseButton.Parent = TopBar
addCorner(CloseButton, UDim.new(0, 8))

local isMinimized = false
local function setMinimized(minimize)
    isMinimized = minimize
    if minimize then
        TabsFrame.Visible = false
        ContentFrame.Visible = false
        tweenProperty(MainFrame, 0.2, {Size = UDim2.new(DefaultWindowSize.X.Scale, DefaultWindowSize.X.Offset, 0, 56)})
        MinimizeButton.Text = "+"
    else
        TabsFrame.Visible = true
        ContentFrame.Visible = true
        tweenProperty(MainFrame, 0.2, {Size = DefaultWindowSize})
        MinimizeButton.Text = "—"
    end
end

MinimizeButton.MouseButton1Click:Connect(function()
    setMinimized(not isMinimized)
end)

CloseButton.MouseButton1Click:Connect(function()
    cleanup()
end)

local TabsFrame = Instance.new("Frame")
TabsFrame.Size = UDim2.new(0, 120, 1, -60)
TabsFrame.Position = UDim2.new(0, 10, 0, 60)
TabsFrame.BackgroundTransparency = 1
TabsFrame.Parent = MainFrame

local TabsLayout = Instance.new("UIListLayout")
TabsLayout.FillDirection = Enum.FillDirection.Vertical
TabsLayout.Padding = UDim.new(0, 8)
TabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabsLayout.Parent = TabsFrame

local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, -140, 1, -90)
ContentFrame.Position = UDim2.new(0, 130, 0, 60)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

addCorner(ContentFrame, UDim.new(0, 8))

local function createTabButton(name, posY)
    local btn = Instance.new("TextButton")
    btn.Text = name
    btn.Size = UDim2.new(1, -10, 0, 40)
    btn.Position = UDim2.new(0, 5, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(48, 40, 30)
    btn.BorderSizePixel = 0
    btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 18
    btn.AutoButtonColor = false
    btn.Parent = TabsFrame
    btn.LayoutOrder = math.floor(posY / 50) + 1
    btn:SetAttribute("ActiveTab", false)

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Color = ACCENT_COLOR_2
    stroke.Transparency = 0.9
    stroke.Parent = btn

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 4, 1, 0)
    indicator.Position = UDim2.new(0, -4, 0, 0)
    indicator.BackgroundColor3 = ACCENT_COLOR
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.Parent = btn
    addCorner(indicator, UDim.new(0, 4))

    btn.MouseEnter:Connect(function()
        tweenProperty(btn, 0.15, {BackgroundColor3 = Color3.fromRGB(56, 46, 34)})
    end)
    btn.MouseLeave:Connect(function()
        if btn:GetAttribute("ActiveTab") ~= true then
            tweenProperty(btn, 0.15, {BackgroundColor3 = Color3.fromRGB(48, 40, 30)})
        end
    end)

    return btn, indicator
end

local tabs = {}
local pages = {}

local function createPage(name)
    local page = Instance.new("Frame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = ContentFrame
    pages[name] = page
    return page
end

local currentPage = nil
local function switchPage(name)
    if currentPage then
        pages[currentPage].Visible = false
        local prev = tabs[currentPage]
        if prev then
            tweenProperty(prev.button, 0.15, {BackgroundColor3 = Color3.fromRGB(38, 38, 46)})
            if prev.indicator then prev.indicator.Visible = false end
            prev.active = false
            prev.button:SetAttribute("ActiveTab", false)
        end
    end
    currentPage = name
    pages[name].Visible = true
    local nextTab = tabs[name]
    if nextTab then
        tweenProperty(nextTab.button, 0.2, {BackgroundColor3 = ACCENT_COLOR})
        if nextTab.indicator then nextTab.indicator.Visible = true end
        nextTab.active = true
        nextTab.button:SetAttribute("ActiveTab", true)
    end
end

local function addToggleToPage(page, text, posY)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 38)
    frame.Position = UDim2.new(0, 0, 0, posY)
    frame.BackgroundTransparency = 1
    frame.Parent = page

    local label = Instance.new("TextLabel")
    label.Text = text
    label.Size = UDim2.new(0.8, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(240, 230, 210)
    label.Font = Enum.Font.Gotham
    label.TextSize = 20
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 50, 0, 28)
    toggle.Position = UDim2.new(0.85, 0, 0.12, 0)
    toggle.BackgroundColor3 = Color3.fromRGB(72, 60, 40)
    toggle.BorderSizePixel = 0
    toggle.Text = ""
    toggle.AutoButtonColor = false
    toggle.Parent = frame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 14)
    corner.Parent = toggle

    local toggleStroke = Instance.new("UIStroke")
    toggleStroke.Thickness = 1
    toggleStroke.Color = ACCENT_COLOR_2
    toggleStroke.Transparency = 0.8
    toggleStroke.Parent = toggle

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 24, 0, 24)
    knob.Position = UDim2.new(0, 2, 0, 2)
    knob.BackgroundColor3 = Color3.fromRGB(255, 247, 224)
    knob.BorderSizePixel = 0
    knob.Parent = toggle
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(0, 12)
    knobCorner.Parent = knob
    local knobStroke = Instance.new("UIStroke")
    knobStroke.Thickness = 1
    knobStroke.Color = Color3.fromRGB(0, 0, 0)
    knobStroke.Transparency = 0.9
    knobStroke.Parent = knob

    local toggled = false

    local function updateToggle()
        if toggled then
            tweenProperty(toggle, 0.15, {BackgroundColor3 = ACCENT_COLOR})
            tweenProperty(knob, 0.15, {Position = UDim2.new(1, -26, 0, 2), BackgroundColor3 = Color3.fromRGB(255, 252, 237)})
        else
            tweenProperty(toggle, 0.15, {BackgroundColor3 = Color3.fromRGB(72, 60, 40)})
            tweenProperty(knob, 0.15, {Position = UDim2.new(0, 2, 0, 2), BackgroundColor3 = Color3.fromRGB(255, 247, 224)})
        end
    end

    local event = Instance.new("BindableEvent")
    event.Name = "OnToggleChanged"
    event.Parent = frame

    toggle.MouseButton1Click:Connect(function()
        toggled = not toggled
        updateToggle()
        event:Fire(toggled)
    end)

    updateToggle()

    local function getValue()
        return toggled
    end

    return frame, event.Event, getValue
end

local function addSliderToPage(page, text, posY, minValue, maxValue, defaultValue)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 50)
    frame.Position = UDim2.new(0, 0, 0, posY)
    frame.BackgroundTransparency = 1
    frame.Parent = page

    local label = Instance.new("TextLabel")
    label.Text = text
    label.Size = UDim2.new(1, 0, 0, 25)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(240, 230, 210)
    label.Font = Enum.Font.Gotham
    label.TextSize = 18
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local sliderFrame = Instance.new("Frame")
    sliderFrame.Size = UDim2.new(1, 0, 0, 20)
    sliderFrame.Position = UDim2.new(0, 0, 0, 25)
    sliderFrame.BackgroundColor3 = Color3.fromRGB(60, 48, 34)
    sliderFrame.BorderSizePixel = 0
    sliderFrame.Parent = frame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = sliderFrame

    local sliderStroke = Instance.new("UIStroke")
    sliderStroke.Thickness = 1
    sliderStroke.Color = ACCENT_COLOR_2
    sliderStroke.Transparency = 0.9
    sliderStroke.Parent = sliderFrame

    local fillFrame = Instance.new("Frame")
    fillFrame.Size = UDim2.new(0, 0, 1, 0)
    fillFrame.Position = UDim2.new(0, 0, 0, 0)
    fillFrame.BackgroundColor3 = ACCENT_COLOR
    fillFrame.BorderSizePixel = 0
    fillFrame.Parent = sliderFrame
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 10)
    fillCorner.Parent = fillFrame

    local sliderButton = Instance.new("TextButton")
    sliderButton.Size = UDim2.new(0, 20, 1, 0)
    sliderButton.Position = UDim2.new(0, 0, 0, 0)
    sliderButton.BackgroundColor3 = Color3.fromRGB(255, 250, 235)
    sliderButton.BorderSizePixel = 0
    sliderButton.Text = ""
    sliderButton.AutoButtonColor = false
    sliderButton.Parent = sliderFrame

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 10)
    buttonCorner.Parent = sliderButton

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 60, 0, 20)
    valueLabel.Position = UDim2.new(1, 10, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.TextColor3 = Color3.fromRGB(240, 230, 210)
    valueLabel.Font = Enum.Font.Gotham
    valueLabel.TextSize = 16
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = frame

    local currentValue = defaultValue or minValue
    local isDragging = false

    local function updateSlider()
        local ratio = (currentValue - minValue) / (maxValue - minValue)
        sliderButton.Position = UDim2.new(ratio, 0, 0, 0)
        fillFrame.Size = UDim2.new(ratio, 0, 1, 0)
        valueLabel.Text = string.format("%.1f", currentValue)
    end

    local function setValue(value)
        currentValue = math.clamp(value, minValue, maxValue)
        updateSlider()
    end

    local event = Instance.new("BindableEvent")
    event.Name = "OnValueChanged"
    event.Parent = frame

    sliderButton.MouseButton1Down:Connect(function()
        isDragging = true
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and isDragging then
            local mousePos = UserInputService:GetMouseLocation()
            local sliderPos = sliderFrame.AbsolutePosition
            local sliderSize = sliderFrame.AbsoluteSize
            local relativeX = (mousePos.X - sliderPos.X) / sliderSize.X
            local newValue = minValue + (relativeX * (maxValue - minValue))
            setValue(newValue)
            event:Fire(currentValue)
        end
    end)

    updateSlider()

    local function getValue()
        return currentValue
    end

    return frame, event.Event, getValue
end

local function addKeySelectorToPage(page, text, posY, defaultKey)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 38)
    frame.Position = UDim2.new(0, 0, 0, posY)
    frame.BackgroundTransparency = 1
    frame.Parent = page

    local label = Instance.new("TextLabel")
    label.Text = text
    label.Size = UDim2.new(0.6, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(240, 230, 210)
    label.Font = Enum.Font.Gotham
    label.TextSize = 18
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local keyButton = Instance.new("TextButton")
    keyButton.Size = UDim2.new(0, 80, 0, 28)
    keyButton.Position = UDim2.new(0.7, 0, 0.12, 0)
    keyButton.BackgroundColor3 = Color3.fromRGB(60, 48, 34)
    keyButton.BorderSizePixel = 0
    keyButton.Text = defaultKey or "RMB"
    keyButton.TextColor3 = Color3.fromRGB(240, 230, 210)
    keyButton.Font = Enum.Font.Gotham
    keyButton.TextSize = 14
    keyButton.AutoButtonColor = false
    keyButton.Parent = frame

    local keyStroke = Instance.new("UIStroke")
    keyStroke.Thickness = 1
    keyStroke.Color = ACCENT_COLOR_2
    keyStroke.Transparency = 0.85
    keyStroke.Parent = keyButton

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = keyButton

    local currentKey = defaultKey or "RMB"
    local isListening = false

    local function updateKeyButton()
        keyButton.Text = currentKey
        if isListening then
            keyButton.BackgroundColor3 = ACCENT_COLOR
            keyButton.Text = "Press Key..."
        else
            keyButton.BackgroundColor3 = Color3.fromRGB(60, 48, 34)
            keyButton.Text = currentKey
        end
    end

    local event = Instance.new("BindableEvent")
    event.Name = "OnKeyChanged"
    event.Parent = frame

    keyButton.MouseButton1Click:Connect(function()
        isListening = true
        updateKeyButton()
        
        local connection
        connection = UserInputService.InputBegan:Connect(function(input, processed)
            if processed then return end
            
            local keyName = ""
            if input.UserInputType == Enum.UserInputType.Keyboard then
                keyName = input.KeyCode.Name
            elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                keyName = "LMB"
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                keyName = "RMB"
            elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
                keyName = "MMB"
            end
            
            if keyName ~= "" then
                currentKey = keyName
                isListening = false
                updateKeyButton()
                event:Fire(currentKey)
                connection:Disconnect()
            end
        end)
        
        -- Auto-cancel after 5 seconds
        task.wait(5)
        if isListening then
            isListening = false
            updateKeyButton()
            connection:Disconnect()
        end
    end)

    updateKeyButton()

    local function getValue()
        return currentKey
    end

    return frame, event.Event, getValue
end

local espBtn, espInd = createTabButton("ESP", 0)
tabs["ESP"] = {button = espBtn, indicator = espInd, active = false}
local aimBtn, aimInd = createTabButton("Aimbot", 50)
tabs["Aimbot"] = {button = aimBtn, indicator = aimInd, active = false}

local espPage = createPage("ESP")
local aimbotPage = createPage("Aimbot")

switchPage("ESP")

for name, tab in pairs(tabs) do
    if tab.button then
        tab.button.MouseButton1Click:Connect(function()
            switchPage(name)
        end)
    end
end

local toggles = {}
local sliders = {}
local keySelectors = {}

local function addToggle(name, page, posY)
    local frame, event, getter = addToggleToPage(page, name, posY)
    toggles[name] = {frame = frame, event = event, get = getter}
end

local function addSlider(name, page, posY, minValue, maxValue, defaultValue)
    local frame, event, getter = addSliderToPage(page, name, posY, minValue, maxValue, defaultValue)
    sliders[name] = {frame = frame, event = event, get = getter}
end

local function addKeySelector(name, page, posY, defaultKey)
    local frame, event, getter = addKeySelectorToPage(page, name, posY, defaultKey)
    keySelectors[name] = {frame = frame, event = event, get = getter}
end

local yPos = 0
addToggle("Rainbow Chams", espPage, yPos)
yPos = yPos + 44
addToggle("Hand Chams", espPage, yPos)
yPos = yPos + 44
addToggle("China Hat Chams", espPage, yPos)
yPos = yPos + 44

-- Aimbot tab controls
local aimbotYPos = 0
addToggle("Aimbot", aimbotPage, aimbotYPos)
aimbotYPos = aimbotYPos + 44
addToggle("FOV Circle", aimbotPage, aimbotYPos)
aimbotYPos = aimbotYPos + 44
addKeySelector("Aimbot Key", aimbotPage, aimbotYPos, "RMB")
aimbotYPos = aimbotYPos + 44
addSlider("Smoothness", aimbotPage, aimbotYPos, 1, 20, 5)
aimbotYPos = aimbotYPos + 54
addSlider("FOV Size", aimbotPage, aimbotYPos, 50, 500, 200)

local RainbowChamsEnabled = false
local HandChamsEnabled = false
local ChinaHatChamsEnabled = false
local AimbotEnabled = false
local FOVCircleEnabled = false
local AimbotSmoothness = 5
local AimbotKey = "RMB"
local FOVSize = 200

toggles["Rainbow Chams"].event:Connect(function(state)
    RainbowChamsEnabled = state
    if not state then clearChams() end
end)

toggles["Hand Chams"].event:Connect(function(state)
    HandChamsEnabled = state
    if not state then clearHandHighlights() end
end)

toggles["China Hat Chams"].event:Connect(function(state)
    ChinaHatChamsEnabled = state
    if not state then
        for _, lines in pairs(AllCones) do
            for _, line in ipairs(lines) do
                line.Visible = false
            end
        end
    end
end)

toggles["Aimbot"].event:Connect(function(state)
    AimbotEnabled = state
end)

toggles["FOV Circle"].event:Connect(function(state)
    FOVCircleEnabled = state
    if not state then
        for _, line in ipairs(Lines) do
            line.Visible = false
        end
    end
end)

keySelectors["Aimbot Key"].event:Connect(function(key)
    AimbotKey = key
end)

sliders["Smoothness"].event:Connect(function(value)
    AimbotSmoothness = value
end)

sliders["FOV Size"].event:Connect(function(value)
    FOVSize = value
end)

-- ==== Your original ESP code functions ====

local Chams = {}

local function getRainbowColor(time)
    return getPastelFromTime(time or tick(), 0, 0.5)
end

local function clearChams()
    for player, highlight in pairs(Chams) do
        if highlight and highlight.Parent then
            highlight:Destroy()
        end
    end
    table.clear(Chams)
end

local function applyCham(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char or Chams[player] then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "RainbowCham"
    highlight.Adornee = char
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = char
    Chams[player] = highlight
end

local WorkspaceViewModels = Workspace:FindFirstChild("ViewModels")
local firstPersonModel = WorkspaceViewModels and WorkspaceViewModels:FindFirstChild("FirstPerson")
local handHighlights = {}

local function getRainbowColorFast()
    return getPastelFromTime(tick(), 0, 0.8)
end

local function clearHandHighlights()
    for _, hl in ipairs(handHighlights) do
        if hl and hl.Parent then
            hl:Destroy()
        end
    end
    handHighlights = {}
end

local function applyHandHighlights()
    if not firstPersonModel then return end
    clearHandHighlights()
    for _, part in ipairs(firstPersonModel:GetDescendants()) do
        if part:IsA("BasePart") then
            local highlight = Instance.new("Highlight")
            highlight.Adornee = part
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.FillColor = getRainbowColorFast()
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.Parent = part
            table.insert(handHighlights, highlight)
        end
    end
end

local HeightAboveHead = 1.2
local ConeHeight = 0.6
local ConeRadius = 0.7
local Sides = 14
local Thickness = 1.5

local AllCones = {}

local function getRainbowColorSlow(speed)
    return getPastelFromTime(tick(), 0, speed or 0.25)
end

local function CreateConeForPlayer(player)
    local lines = {}
    for i = 1, Sides do
        local baseLine = Drawing.new("Line")
        baseLine.Thickness = Thickness
        baseLine.Visible = true
        table.insert(lines, baseLine)

        local sideLine = Drawing.new("Line")
        sideLine.Thickness = Thickness
        sideLine.Visible = true
        table.insert(lines, sideLine)

        local glowBase = Drawing.new("Line")
        glowBase.Thickness = Thickness * 2.5
        glowBase.Transparency = 0.3
        glowBase.Visible = true
        table.insert(lines, glowBase)

        local glowSide = Drawing.new("Line")
        glowSide.Thickness = Thickness * 2.5
        glowSide.Transparency = 0.3
        glowSide.Visible = true
        table.insert(lines, glowSide)
    end
    AllCones[player] = lines
end

Players.PlayerRemoving:Connect(function(player)
    if AllCones[player] then
        for _, line in ipairs(AllCones[player]) do
            line:Remove()
        end
        AllCones[player] = nil
    end
end)

local AimPart = "Head"
local IsAiming = false
local Segments = 64

local Lines = {}
for i = 1, Segments do
    local line = Drawing.new("Line")
    line.Thickness = 2
    line.Transparency = 1
    line.Visible = false
    Lines[i] = line
end

local function GetScreenCenter()
    local size = Camera.ViewportSize
    return Vector2.new(size.X / 2, size.Y / 2)
end

local function HSVtoRGB(h, s, v)
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p = v * (1 - s)
    local q = v * (1 - f * s)
    local t = v * (1 - (1 - f) * s)

    local r, g, b
    if i % 6 == 0 then r, g, b = v, t, p
    elseif i == 1 then r, g, b = q, v, p
    elseif i == 2 then r, g, b = p, v, t
    elseif i == 3 then r, g, b = p, q, v
    elseif i == 4 then r, g, b = t, p, v
    elseif i == 5 then r, g, b = v, p, q end

    return Color3.new(r, g, b)
end

local function GetClosestPlayer()
    local closest = nil
    local shortestDist = FOVSize
    local center = GetScreenCenter()

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local part = player.Character:FindFirstChild(AimPart)
            if part then
                local pos, visible = Camera:WorldToViewportPoint(part.Position)
                if visible then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        closest = part
                    end
                end
            end
        end
    end

    return closest
end

local function isAimbotKeyPressed(input)
    if AimbotKey == "RMB" then
        return input.UserInputType == Enum.UserInputType.MouseButton2
    elseif AimbotKey == "LMB" then
        return input.UserInputType == Enum.UserInputType.MouseButton1
    elseif AimbotKey == "MMB" then
        return input.UserInputType == Enum.UserInputType.MouseButton3
    else
        return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == AimbotKey
    end
end

UserInputService.InputBegan:Connect(function(input, gpe)
    if not gpe and isAimbotKeyPressed(input) then
        IsAiming = true
    end
end)

UserInputService.InputEnded:Connect(function(input, gpe)
    if not gpe and isAimbotKeyPressed(input) then
        IsAiming = false
    end
end)

local spinOffset = 0

RunService.RenderStepped:Connect(function()
    local t = tick()
    local center = UserInputService:GetMouseLocation()

    if RainbowChamsEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and not Chams[player] then
                applyCham(player)
            end
        end
        for player, highlight in pairs(Chams) do
            if player.Character and player.Character:FindFirstChild("RainbowCham") then
                local color = getRainbowColor(t)
                highlight.FillColor = color
                highlight.OutlineColor = Color3.new(1, 1, 1)
                highlight.FillTransparency = 0.2
                highlight.OutlineTransparency = 0
            else
                if highlight then highlight:Destroy() end
                Chams[player] = nil
            end
        end
    end

    if HandChamsEnabled then
        applyHandHighlights()
    end

    if ChinaHatChamsEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
                if not AllCones[player] then
                    CreateConeForPlayer(player)
                end

                local lines = AllCones[player]
                local headPos = player.Character.Head.Position + Vector3.new(0, HeightAboveHead, 0)
                local tip = headPos + Vector3.new(0, ConeHeight, 0)

                for i = 1, Sides do
                    local angle1 = math.rad((i / Sides) * 360)
                    local angle2 = math.rad(((i % Sides + 1) / Sides) * 360)

                    local point1 = headPos + Vector3.new(math.cos(angle1) * ConeRadius, 0, math.sin(angle1) * ConeRadius)
                    local point2 = headPos + Vector3.new(math.cos(angle2) * ConeRadius, 0, math.sin(angle2) * ConeRadius)

                    local screenP1, vis1 = Camera:WorldToViewportPoint(point1)
                    local screenP2, vis2 = Camera:WorldToViewportPoint(point2)
                    local screenTip, visTip = Camera:WorldToViewportPoint(tip)

                    local base = lines[(i - 1) * 4 + 1]
                    local side = lines[(i - 1) * 4 + 2]
                    local glowBase = lines[(i - 1) * 4 + 3]
                    local glowSide = lines[(i - 1) * 4 + 4]

                    if vis1 and vis2 and visTip then
                        local v1 = Vector2.new(screenP1.X, screenP1.Y)
                        local v2 = Vector2.new(screenP2.X, screenP2.Y)
                        local vTip = Vector2.new(screenTip.X, screenTip.Y)

                        base.From = v1
                        base.To = v2
                        base.Color = getRainbowColorSlow(0.5)
                        base.Visible = true

                        side.From = v1
                        side.To = vTip
                        side.Color = getRainbowColorSlow(0.5)
                        side.Visible = true

                        glowBase.From = v1
                        glowBase.To = v2
                        glowBase.Color = getRainbowColorSlow(0.5)
                        glowBase.Visible = true

                        glowSide.From = v1
                        glowSide.To = vTip
                        glowSide.Color = getRainbowColorSlow(0.5)
                        glowSide.Visible = true
                    else
                        base.Visible = false
                        side.Visible = false
                        glowBase.Visible = false
                        glowSide.Visible = false
                    end
                end
            elseif AllCones[player] then
                for _, line in ipairs(AllCones[player]) do
                    line.Visible = false
                end
            end
        end
    end

    if FOVCircleEnabled then
        spinOffset = (spinOffset + 1) % Segments
        local angleStep = math.pi * 2 / Segments

        for i = 1, Segments do
            local angle1 = angleStep * (i + spinOffset)
            local angle2 = angleStep * (i + 1 + spinOffset)

            local x1 = center.X + math.cos(angle1) * FOVSize
            local y1 = center.Y + math.sin(angle1) * FOVSize
            local x2 = center.X + math.cos(angle2) * FOVSize
            local y2 = center.Y + math.sin(angle2) * FOVSize

            local color = getPastelFromTime(tick(), i / Segments, 0.35)

            local line = Lines[i]
            line.From = Vector2.new(x1, y1)
            line.To = Vector2.new(x2, y2)
            line.Color = color
            line.Visible = true
        end
    else
        for _, line in ipairs(Lines) do
            line.Visible = false
        end
    end

    if AimbotEnabled and IsAiming then
        local target = GetClosestPlayer()
        if target then
            local screenPos = Camera:WorldToViewportPoint(target.Position)
            local mousePos = UserInputService:GetMouseLocation()
            local delta = Vector2.new(screenPos.X, screenPos.Y) - mousePos

            if mousemoverel then
                -- Apply smoothness to aimbot
                local smoothFactor = 1 / AimbotSmoothness
                mousemoverel(delta.X * smoothFactor, delta.Y * smoothFactor)
            end
        end
    end
end)

local dragging = false
local dragInput
local dragStart
local startPos

local function update(input)
    local delta = input.Position - dragStart
    MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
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
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

cleanup = function()
    clearChams()
    clearHandHighlights()
    for _, lines in pairs(AllCones) do
        for _, line in ipairs(lines) do
            line.Visible = false
            line:Remove()
        end
    end
    AllCones = {}

    if blur then
        pcall(function()
            blur:Destroy()
        end)
        blur = nil
    end

    -- no persistent render connection to clear here; RenderStepped connection ends with GUI

    if ScreenGui then
        ScreenGui:Destroy()
        ScreenGui = nil
    end
end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.F2 then
        if MainFrame then
            local willShow = not MainFrame.Visible
            if willShow then
                MainFrame.Visible = true
            end
            tweenProperty(blur, 0.2, {Size = willShow and 16 or 0})
            if not willShow then
                task.delay(0.2, function()
                    if MainFrame then
                        MainFrame.Visible = false
                    end
                end)
            end
        end
    elseif input.KeyCode == Enum.KeyCode.Delete then
        cleanup()
    end
end)
