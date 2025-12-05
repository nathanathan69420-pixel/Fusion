-- FusionUI Library v1.0
-- Complete hybrid of Rayfield and Obsidian UI libraries

local FusionUI = {}
FusionUI.__index = FusionUI
FusionUI.Version = "1.0.0"

-- Services
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Theme System (Unified)
FusionUI.Themes = {
    Dark = {
        Main = Color3.fromRGB(30, 30, 40),
        Secondary = Color3.fromRGB(45, 45, 55),
        Tertiary = Color3.fromRGB(60, 60, 70),
        Accent = Color3.fromRGB(0, 170, 255),
        Text = Color3.fromRGB(255, 255, 255),
        SubText = Color3.fromRGB(200, 200, 200),
        Success = Color3.fromRGB(85, 255, 85),
        Warning = Color3.fromRGB(255, 200, 0),
        Error = Color3.fromRGB(255, 85, 85)
    },
    Light = {
        Main = Color3.fromRGB(240, 240, 245),
        Secondary = Color3.fromRGB(220, 220, 230),
        Tertiary = Color3.fromRGB(200, 200, 210),
        Accent = Color3.fromRGB(0, 120, 215),
        Text = Color3.fromRGB(30, 30, 30),
        SubText = Color3.fromRGB(100, 100, 100),
        Success = Color3.fromRGB(0, 200, 0),
        Warning = Color3.fromRGB(255, 150, 0),
        Error = Color3.fromRGB(255, 50, 50)
    },
    Midnight = {  -- Rayfield-inspired dark theme
        Main = Color3.fromRGB(20, 20, 30),
        Secondary = Color3.fromRGB(35, 35, 45),
        Tertiary = Color3.fromRGB(50, 50, 60),
        Accent = Color3.fromRGB(100, 150, 255),
        Text = Color3.fromRGB(240, 240, 240),
        SubText = Color3.fromRGB(180, 180, 180),
        Success = Color3.fromRGB(100, 255, 100),
        Warning = Color3.fromRGB(255, 220, 100),
        Error = Color3.fromRGB(255, 100, 100)
    }
}

local currentTheme = FusionUI.Themes.Dark
local windows = {}
local notifications = {}
local keybinds = {}

-- Utility Functions
local function createCorner(radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    return corner
end

local function createStroke(color, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = thickness
    return stroke
end

local function tween(object, properties, duration, easingStyle, easingDirection)
    local tweenInfo = TweenInfo.new(duration or 0.2, easingStyle or Enum.EasingStyle.Quad, easingDirection or Enum.EasingDirection.Out)
    local tween = TweenService:Create(object, tweenInfo, properties)
    tween:Play()
    return tween
end

-- WINDOW SYSTEM (Rayfield structure + Obsidian design)
function FusionUI:CreateWindow(options)
    options = options or {}
    local window = {
        Title = options.Title or "Fusion UI",
        Size = options.Size or UDim2.new(0, 550, 0, 450),
        Position = options.Position or UDim2.new(0.5, -275, 0.5, -225),
        Theme = options.Theme or "Dark",
        Tabs = {},
        Elements = {},
        Minimized = false,
        Hidden = false
    }
    
    setmetatable(window, self)
    
    -- Main Container
    window.MainFrame = Instance.new("Frame")
    window.MainFrame.Name = window.Title .. "_Window"
    window.MainFrame.Size = window.Size
    window.MainFrame.Position = window.Position
    window.MainFrame.BackgroundColor3 = currentTheme.Main
    window.MainFrame.BorderSizePixel = 0
    window.MainFrame.ClipsDescendants = true
    createCorner(8).Parent = window.MainFrame
    createStroke(currentTheme.Tertiary, 1).Parent = window.MainFrame
    
    -- Title Bar
    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 40)
    titleBar.BackgroundColor3 = currentTheme.Secondary
    titleBar.BorderSizePixel = 0
    titleBar.ZIndex = 2
    
    local titleCorner = createCorner(8)
    titleCorner.CornerRadius = UDim.new(0, 8)
    titleCorner.Parent = titleBar
    
    -- Title Text
    local titleText = Instance.new("TextLabel")
    titleText.Text = window.Title
    titleText.Font = Enum.Font.GothamSemibold
    titleText.TextSize = 16
    titleText.TextColor3 = currentTheme.Text
    titleText.BackgroundTransparency = 1
    titleText.Size = UDim2.new(1, -120, 1, 0)
    titleText.Position = UDim2.new(0, 15, 0, 0)
    titleText.TextXAlignment = Enum.TextXAlignment.Left
    titleText.ZIndex = 3
    
    -- Window Controls (Minimize, Close)
    local controlsFrame = Instance.new("Frame")
    controlsFrame.Size = UDim2.new(0, 60, 1, 0)
    controlsFrame.Position = UDim2.new(1, -60, 0, 0)
    controlsFrame.BackgroundTransparency = 1
    
    local minimizeBtn = Instance.new("TextButton")
    minimizeBtn.Text = "_"
    minimizeBtn.Font = Enum.Font.GothamBold
    minimizeBtn.TextSize = 18
    minimizeBtn.TextColor3 = currentTheme.Text
    minimizeBtn.BackgroundTransparency = 1
    minimizeBtn.Size = UDim2.new(0, 30, 1, 0)
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Text = "×"
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 20
    closeBtn.TextColor3 = currentTheme.Text
    closeBtn.BackgroundTransparency = 1
    closeBtn.Size = UDim2.new(0, 30, 1, 0)
    closeBtn.Position = UDim2.new(0, 30, 0, 0)
    
    -- Button hover effects
    for _, btn in pairs({minimizeBtn, closeBtn}) do
        btn.MouseEnter:Connect(function()
            btn.TextColor3 = currentTheme.Accent
        end)
        btn.MouseLeave:Connect(function()
            btn.TextColor3 = currentTheme.Text
        end)
    end
    
    minimizeBtn.MouseButton1Click:Connect(function()
        window:Minimize()
    end)
    
    closeBtn.MouseButton1Click:Connect(function()
        window:Hide()
    end)
    
    -- Draggable window (Rayfield feature)
    local dragging = false
    local dragInput, dragStart, startPos
    
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = window.MainFrame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    titleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            window.MainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    -- Tab Container (Obsidian style tabs)
    window.TabContainer = Instance.new("Frame")
    window.TabContainer.Name = "TabContainer"
    window.TabContainer.Size = UDim2.new(1, 0, 0, 45)
    window.TabContainer.Position = UDim2.new(0, 0, 0, 40)
    window.TabContainer.BackgroundColor3 = currentTheme.Main
    window.TabContainer.BorderSizePixel = 0
    
    local tabListLayout = Instance.new("UIListLayout")
    tabListLayout.FillDirection = Enum.FillDirection.Horizontal
    tabListLayout.Padding = UDim.new(0, 0)
    tabListLayout.Parent = window.TabContainer
    
    -- Content Area
    window.ContentFrame = Instance.new("ScrollingFrame")
    window.ContentFrame.Name = "Content"
    window.ContentFrame.Size = UDim2.new(1, -20, 1, -105)
    window.ContentFrame.Position = UDim2.new(0, 10, 0, 95)
    window.ContentFrame.BackgroundTransparency = 1
    window.ContentFrame.BorderSizePixel = 0
    window.ContentFrame.ScrollBarThickness = 5
    window.ContentFrame.ScrollBarImageColor3 = currentTheme.Tertiary
    window.ContentFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    
    local contentListLayout = Instance.new("UIListLayout")
    contentListLayout.Padding = UDim.new(0, 8)
    contentListLayout.Parent = window.ContentFrame
    
    contentListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        window.ContentFrame.CanvasSize = UDim2.new(0, 0, 0, contentListLayout.AbsoluteContentSize.Y + 20)
    end)
    
    -- Assemble window
    minimizeBtn.Parent = controlsFrame
    closeBtn.Parent = controlsFrame
    controlsFrame.Parent = titleBar
    titleText.Parent = titleBar
    titleBar.Parent = window.MainFrame
    window.TabContainer.Parent = window.MainFrame
    window.ContentFrame.Parent = window.MainFrame
    
    window.MainFrame.Parent = options.Parent or game:GetService("CoreGui")
    table.insert(windows, window)
    
    -- Window Methods
    function window:AddTab(name, icon)
        local tab = {
            Name = name,
            Icon = icon,
            Elements = {}
        }
        
        local tabButton = Instance.new("TextButton")
        tabButton.Text = icon and (icon .. " " .. name) or name
        tabButton.Font = Enum.Font.Gotham
        tabButton.TextSize = 14
        tabButton.TextColor3 = currentTheme.SubText
        tabButton.BackgroundColor3 = currentTheme.Main
        tabButton.BorderSizePixel = 0
        tabButton.Size = UDim2.new(0, 100, 1, 0)
        tabButton.AutoButtonColor = false
        
        local tabIndicator = Instance.new("Frame")
        tabIndicator.Size = UDim2.new(1, 0, 0, 3)
        tabIndicator.Position = UDim2.new(0, 0, 1, -3)
        tabIndicator.BackgroundColor3 = currentTheme.Accent
        tabIndicator.BorderSizePixel = 0
        tabIndicator.Visible = false
        tabIndicator.Parent = tabButton
        
        tabButton.MouseEnter:Connect(function()
            if not tabButton.Selected then
                tween(tabButton, {TextColor3 = currentTheme.Text})
            end
        end)
        
        tabButton.MouseLeave:Connect(function()
            if not tabButton.Selected then
                tween(tabButton, {TextColor3 = currentTheme.SubText})
            end
        end)
        
        tabButton.MouseButton1Click:Connect(function()
            window:SwitchTab(tab)
        end)
        
        tabButton.Parent = window.TabContainer
        tab.Button = tabButton
        
        if #window.Tabs == 0 then
            window:SwitchTab(tab)
        end
        
        table.insert(window.Tabs, tab)
        return tab
    end
    
    function window:SwitchTab(targetTab)
        for _, tab in pairs(window.Tabs) do
            if tab.Button then
                tab.Button.Selected = (tab == targetTab)
                if tab.Button.Selected then
                    tween(tab.Button, {TextColor3 = currentTheme.Accent})
                    tab.Button.TabIndicator.Visible = true
                    window.CurrentTab = tab
                    
                    -- Clear and show tab content
                    for _, element in pairs(window.Elements) do
                        if element.Tab == tab then
                            element.Instance.Visible = true
                        else
                            element.Instance.Visible = false
                        end
                    end
                else
                    tween(tab.Button, {TextColor3 = currentTheme.SubText})
                    tab.Button.TabIndicator.Visible = false
                end
            end
        end
    end
    
    function window:Minimize()
        window.Minimized = not window.Minimized
        if window.Minimized then
            tween(window.MainFrame, {Size = UDim2.new(window.Size.X.Scale, window.Size.X.Offset, 0, 40)})
            window.TabContainer.Visible = false
            window.ContentFrame.Visible = false
        else
            tween(window.MainFrame, {Size = window.Size})
            window.TabContainer.Visible = true
            window.ContentFrame.Visible = true
        end
    end
    
    function window:Hide()
        window.Hidden = true
        tween(window.MainFrame, {Position = UDim2.new(1.5, 0, window.MainFrame.Position.Y.Scale, window.MainFrame.Position.Y.Offset)})
    end
    
    function window:Show()
        window.Hidden = false
        tween(window.MainFrame, {Position = window.Position})
    end
    
    function window:Destroy()
        window.MainFrame:Destroy()
        for i, w in pairs(windows) do
            if w == window then
                table.remove(windows, i)
                break
            end
        end
    end
    
    return window
end

-- BUTTON (Hybrid: Obsidian design + Rayfield callbacks)
function FusionUI:CreateButton(options)
    options = options or {}
    local button = {
        Text = options.Text or "Button",
        Callback = options.Callback or function() end,
        Size = options.Size or UDim2.new(1, -20, 0, 40),
        Parent = options.Parent,
        Tab = options.Tab
    }
    
    local buttonFrame = Instance.new("Frame")
    buttonFrame.Size = button.Size
    buttonFrame.BackgroundColor3 = currentTheme.Secondary
    buttonFrame.BorderSizePixel = 0
    buttonFrame.ClipsDescendants = true
    createCorner(6).Parent = buttonFrame
    
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, currentTheme.Secondary),
        ColorSequenceKeypoint.new(1, currentTheme.Tertiary)
    })
    gradient.Rotation = 90
    gradient.Parent = buttonFrame
    
    local buttonText = Instance.new("TextLabel")
    buttonText.Text = button.Text
    buttonText.Font = Enum.Font.GothamMedium
    buttonText.TextSize = 14
    buttonText.TextColor3 = currentTheme.Text
    buttonText.BackgroundTransparency = 1
    buttonText.Size = UDim2.new(1, 0, 1, 0)
    buttonText.Parent = buttonFrame
    
    local hoverOverlay = Instance.new("Frame")
    hoverOverlay.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    hoverOverlay.BackgroundTransparency = 0.9
    hoverOverlay.Size = UDim2.new(1, 0, 1, 0)
    hoverOverlay.Visible = false
    hoverOverlay.Parent = buttonFrame
    
    local stroke = createStroke(currentTheme.Accent, 1)
    stroke.Transparency = 0.7
    stroke.Parent = buttonFrame
    
    -- Interaction
    local debounce = false
    buttonFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not debounce then
            debounce = true
            
            -- Click animation
            tween(buttonFrame, {Size = UDim2.new(button.Size.X.Scale, button.Size.X.Offset - 4, 0, button.Size.Y.Offset - 4)})
            tween(stroke, {Transparency = 0})
            
            -- Execute callback
            task.spawn(button.Callback)
            
            task.wait(0.1)
            tween(buttonFrame, {Size = button.Size})
            tween(stroke, {Transparency = 0.7})
            
            debounce = false
        end
    end)
    
    buttonFrame.MouseEnter:Connect(function()
        hoverOverlay.Visible = true
        tween(buttonFrame, {BackgroundColor3 = currentTheme.Tertiary})
    end)
    
    buttonFrame.MouseLeave:Connect(function()
        hoverOverlay.Visible = false
        tween(buttonFrame, {BackgroundColor3 = currentTheme.Secondary})
    end)
    
    if button.Parent then
        buttonFrame.Parent = button.Parent
    end
    
    button.Instance = buttonFrame
    return button
end

-- TOGGLE (Rayfield functionality + Obsidian design)
function FusionUI:CreateToggle(options)
    options = options or {}
    local toggle = {
        Text = options.Text or "Toggle",
        Default = options.Default or false,
        Callback = options.Callback or function(value) end,
        Flag = options.Flag,  -- Rayfield-style save flag
        Parent = options.Parent,
        Tab = options.Tab
    }
    
    local toggleFrame = Instance.new("Frame")
    toggleFrame.Size = UDim2.new(1, -20, 0, 30)
    toggleFrame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel")
    label.Text = toggle.Text
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextColor3 = currentTheme.Text
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -60, 1, 0)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = toggleFrame
    
    -- Toggle Switch
    local switch = Instance.new("Frame")
    switch.Size = UDim2.new(0, 50, 0, 25)
    switch.Position = UDim2.new(1, -50, 0, 2)
    switch.BackgroundColor3 = currentTheme.Secondary
    switch.BorderSizePixel = 0
    createCorner(12).Parent = switch
    
    local toggleCircle = Instance.new("Frame")
    toggleCircle.Size = UDim2.new(0, 21, 0, 21)
    toggleCircle.Position = UDim2.new(0, 2, 0, 2)
    toggleCircle.BackgroundColor3 = currentTheme.Text
    toggleCircle.BorderSizePixel = 0
    createCorner(10).Parent = toggleCircle
    
    toggleCircle.Parent = switch
    switch.Parent = toggleFrame
    
    local state = toggle.Default
    
    local function updateToggle()
        if state then
            tween(toggleCircle, {Position = UDim2.new(1, -23, 0, 2)})
            tween(switch, {BackgroundColor3 = currentTheme.Accent})
        else
            tween(toggleCircle, {Position = UDim2.new(0, 2, 0, 2)})
            tween(switch, {BackgroundColor3 = currentTheme.Secondary})
        end
        toggle.Callback(state)
        
        -- Rayfield-style saving
        if toggle.Flag then
            pcall(function()
                -- Save to datastore or config
            end)
        end
    end
    
    switch.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            state = not state
            updateToggle()
        end
    end)
    
    updateToggle()
    
    if toggle.Parent then
        toggleFrame.Parent = toggle.Parent
    end
    
    toggle.Instance = toggleFrame
    toggle.Set = function(self, value)
        state = value
        updateToggle()
    end
    toggle.Get = function(self)
        return state
    end
    
    return toggle
end

-- SLIDER (Hybrid: Rayfield range + Obsidian visual)
function FusionUI:CreateSlider(options)
    options = options or {}
    local slider = {
        Text = options.Text or "Slider",
        Min = options.Min or 0,
        Max = options.Max or 100,
        Default = options.Default or 50,
        Callback = options.Callback or function(value) end,
        Parent = options.Parent,
        Tab = options.Tab
    }
    
    local sliderFrame = Instance.new("Frame")
    sliderFrame.Size = UDim2.new(1, -20, 0, 60)
    sliderFrame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel")
    label.Text = slider.Text
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextColor3 = currentTheme.Text
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, 20)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = sliderFrame
    
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Text = tostring(slider.Default)
    valueLabel.Font = Enum.Font.GothamMedium
    valueLabel.TextSize = 14
    valueLabel.TextColor3 = currentTheme.Accent
    valueLabel.BackgroundTransparency = 1
    valueLabel.Size = UDim2.new(0, 60, 0, 20)
    valueLabel.Position = UDim2.new(1, -60, 0, 0)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = sliderFrame
    
    -- Slider Track
    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, 0, 0, 8)
    track.Position = UDim2.new(0, 0, 0, 30)
    track.BackgroundColor3 = currentTheme.Secondary
    track.BorderSizePixel = 0
    createCorner(4).Parent = track
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = currentTheme.Accent
    fill.BorderSizePixel = 0
    createCorner(4).Parent = fill
    fill.Parent = track
    
    -- Slider Handle
    local handle = Instance.new("Frame")
    handle.Size = UDim2.new(0, 16, 0, 16)
    handle.Position = UDim2.new(0, 0, 0.5, -8)
    handle.BackgroundColor3 = currentTheme.Text
    handle.BorderSizePixel = 0
    createCorner(8).Parent = handle
    
    local handleStroke = createStroke(currentTheme.Accent, 2)
    handleStroke.Parent = handle
    handle.Parent = track
    
    track.Parent = sliderFrame
    
    local value = slider.Default
    local dragging = false
    
    local function updateSlider(newValue)
        value = math.clamp(newValue, slider.Min, slider.Max)
        local percent = (value - slider.Min) / (slider.Max - slider.Min)
        
        fill.Size = UDim2.new(percent, 0, 1, 0)
        handle.Position = UDim2.new(percent, -8, 0.5, -8)
        valueLabel.Text = tostring(math.floor(value))
        
        slider.Callback(value)
    end
    
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            
            local mousePos = UserInputService:GetMouseLocation()
            local trackPos = track.AbsolutePosition
            local trackSize = track.AbsoluteSize
            
            local relativeX = (mousePos.X - trackPos.X) / trackSize.X
            local newValue = slider.Min + (slider.Max - slider.Min) * relativeX
            
            updateSlider(newValue)
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = input.Position
            local trackPos = track.AbsolutePosition
            local trackSize = track.AbsoluteSize
            
            local relativeX = (mousePos.X - trackPos.X) / trackSize.X
            local newValue = slider.Min + (slider.Max - slider.Min) * relativeX
            
            updateSlider(newValue)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    updateSlider(slider.Default)
    
    if slider.Parent then
        sliderFrame.Parent = slider.Parent
    end
    
    slider.Instance = sliderFrame
    slider.Set = function(self, newValue)
        updateSlider(newValue)
    end
    slider.Get = function(self)
        return value
    end
    
    return slider
end

-- DROPDOWN (Rayfield functionality + Obsidian animation)
function FusionUI:CreateDropdown(options)
    options = options or {}
    local dropdown = {
        Text = options.Text or "Dropdown",
        Options = options.Options or {"Option 1", "Option 2", "Option 3"},
        Default = options.Default or options.Options[1],
        Callback = options.Callback or function(value) end,
        Parent = options.Parent,
        Tab = options.Tab
    }
    
    local dropdownFrame = Instance.new("Frame")
    dropdownFrame.Size = UDim2.new(1, -20, 0, 40)
    dropdownFrame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel")
    label.Text = dropdown.Text
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextColor3 = currentTheme.Text
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -40, 0, 20)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = dropdownFrame
    
    -- Dropdown button
    local dropdownButton = Instance.new("TextButton")
    dropdownButton.Text = dropdown.Default
    dropdownButton.Font = Enum.Font.Gotham
    dropdownButton.TextSize = 13
    dropdownButton.TextColor3 = currentTheme.Text
    dropdownButton.BackgroundColor3 = currentTheme.Secondary
    dropdownButton.BorderSizePixel = 0
    dropdownButton.Size = UDim2.new(1, 0, 0, 30)
    dropdownButton.Position = UDim2.new(0, 0, 0, 20)
    dropdownButton.AutoButtonColor = false
    createCorner(6).Parent = dropdownButton
    
    local arrow = Instance.new("TextLabel")
    arrow.Text = "▼"
    arrow.Font = Enum.Font.GothamBold
    arrow.TextSize = 12
    arrow.TextColor3 = currentTheme.SubText
    arrow.BackgroundTransparency = 1
    arrow.Size = UDim2.new(0, 30, 1, 0)
    arrow.Position = UDim2.new(1, -30, 0, 0)
    arrow.TextXAlignment = Enum.TextXAlignment.Center
    arrow.Parent = dropdownButton
    
    -- Dropdown list
    local listFrame = Instance.new("Frame")
    listFrame.Size = UDim2.new(1, 0, 0, 0)
    listFrame.Position = UDim2.new(0, 0, 1, 5)
    listFrame.BackgroundColor3 = currentTheme.Secondary
    listFrame.BorderSizePixel = 0
    listFrame.ClipsDescendants = true
    listFrame.Visible = false
    createCorner(6).Parent = listFrame
    
    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 1)
    listLayout.Parent = listFrame
    
    -- Create options
    for i, option in pairs(dropdown.Options) do
        local optionButton = Instance.new("TextButton")
        optionButton.Text = option
        optionButton.Font = Enum.Font.Gotham
        optionButton.TextSize = 13
        optionButton.TextColor3 = currentTheme.SubText
        optionButton.BackgroundColor3 = currentTheme.Secondary
        optionButton.BorderSizePixel = 0
        optionButton.Size = UDim2.new(1, 0, 0, 30)
        optionButton.AutoButtonColor = false
        
        optionButton.MouseEnter:Connect(function()
            tween(optionButton, {BackgroundColor3 = currentTheme.Tertiary, TextColor3 = currentTheme.Text})
        end)
        
        optionButton.MouseLeave:Connect(function()
            tween(optionButton, {BackgroundColor3 = currentTheme.Secondary, TextColor3 = currentTheme.SubText})
        end)
        
        optionButton.MouseButton1Click:Connect(function()
            dropdownButton.Text = option
            dropdown.Callback(option)
            dropdown:Toggle()
        end)
        
        optionButton.Parent = listFrame
    end
    
    listFrame.Parent = dropdownButton
    dropdownButton.Parent = dropdownFrame
    
    -- Dropdown methods
    function dropdown:Toggle()
        if listFrame.Visible then
            listFrame.Visible = false
            tween(listFrame, {Size = UDim2.new(1, 0, 0, 0)})
            tween(arrow, {Rotation = 0})
        else
            listFrame.Visible = true
            local height = math.min(#dropdown.Options * 31, 150)
            tween(listFrame, {Size = UDim2.new(1, 0, 0, height)})
            tween(arrow, {Rotation = 180})
        end
    end
    
    dropdownButton.MouseButton1Click:Connect(function()
        dropdown:Toggle()
    end)
    
    -- Close dropdown when clicking outside
    game:GetService("UserInputService").InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if listFrame.Visible then
                local mousePos = input.Position
                local absolutePos = listFrame.AbsolutePosition
                local absoluteSize = listFrame.AbsoluteSize
                
                if mousePos.X < absolutePos.X or mousePos.X > absolutePos.X + absoluteSize.X or
                   mousePos.Y < absolutePos.Y or mousePos.Y > absolutePos.Y + absoluteSize.Y then
                    dropdown:Toggle()
                end
            end
        end
    end)
    
    if dropdown.Parent then
        dropdownFrame.Parent = dropdown.Parent
    end
    
    dropdown.Instance = dropdownFrame
    dropdown.Set = function(self, value)
        if table.find(dropdown.Options, value) then
            dropdownButton.Text = value
            dropdown.Callback(value)
        end
    end
    dropdown.Get = function(self)
        return dropdownButton.Text
    end
    
    return dropdown
end

-- TEXTBOX (Hybrid input field)
function FusionUI:CreateTextBox(options)
    options = options or {}
    local textbox = {
        Text = options.Text or "Textbox",
        Placeholder = options.Placeholder or "Enter text...",
        Default = options.Default or "",
        Callback = options.Callback or function(value) end,
        Parent = options.Parent,
        Tab = options.Tab
    }
    
    local textboxFrame = Instance.new("Frame")
    textboxFrame.Size = UDim2.new(1, -20, 0, 60)
    textboxFrame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel")
    label.Text = textbox.Text
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextColor3 = currentTheme.Text
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, 20)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = textboxFrame
    
    local inputFrame = Instance.new("Frame")
    inputFrame.Size = UDim2.new(1, 0, 0, 35)
    inputFrame.Position = UDim2.new(0, 0, 0, 25)
    inputFrame.BackgroundColor3 = currentTheme.Secondary
    inputFrame.BorderSizePixel = 0
    createCorner(6).Parent = inputFrame
    
    local stroke = createStroke(currentTheme.Tertiary, 1)
    stroke.Parent = inputFrame
    
    local textBox = Instance.new("TextBox")
    textBox.Text = textbox.Default
    textBox.PlaceholderText = textbox.Placeholder
    textBox.Font = Enum.Font.Gotham
    textBox.TextSize = 14
    textBox.TextColor3 = currentTheme.Text
    textBox.BackgroundTransparency = 1
    textBox.Size = UDim2.new(1, -20, 1, 0)
    textBox.Position = UDim2.new(0, 10, 0, 0)
    textBox.TextXAlignment = Enum.TextXAlignment.Left
    textBox.ClearTextOnFocus = false
    
    textBox.Focused:Connect(function()
        tween(stroke, {Color = currentTheme.Accent, Transparency = 0})
    end)
    
    textBox.FocusLost:Connect(function()
        tween(stroke, {Color = currentTheme.Tertiary, Transparency = 0.5})
        textbox.Callback(textBox.Text)
    end)
    
    textBox.Parent = inputFrame
    inputFrame.Parent = textboxFrame
    
    if textbox.Parent then
        textboxFrame.Parent = textbox.Parent
    end
    
    textbox.Instance = textboxFrame
    textbox.Set = function(self, value)
        textBox.Text = value
        textbox.Callback(value)
    end
    textbox.Get = function(self)
        return textBox.Text
    end
    
    return textbox
end

-- KEYBIND (Rayfield-style keybinding)
function FusionUI:CreateKeybind(options)
    options = options or {}
    local keybind = {
        Text = options.Text or "Keybind",
        Default = options.Default or Enum.KeyCode.E,
        Callback = options.Callback or function(key) end,
        Parent = options.Parent,
        Tab = options.Tab
    }
    
    local keybindFrame = Instance.new("Frame")
    keybindFrame.Size = UDim2.new(1, -20, 0, 30)
    keybindFrame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel")
    label.Text = keybind.Text
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextColor3 = currentTheme.Text
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -100, 1, 0)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = keybindFrame
    
    local keyButton = Instance.new("TextButton")
    keyButton.Text = keybind.Default.Name
    keyButton.Font = Enum.Font.GothamMedium
    keyButton.TextSize = 13
    keyButton.TextColor3 = currentTheme.Text
    keyButton.BackgroundColor3 = currentTheme.Secondary
    keyButton.BorderSizePixel = 0
    keyButton.Size = UDim2.new(0, 80, 1, 0)
    keyButton.Position = UDim2.new(1, -80, 0, 0)
    keyButton.AutoButtonColor = false
    createCorner(6).Parent = keyButton
    
    local listening = false
    
    keyButton.MouseButton1Click:Connect(function()
        listening = true
        keyButton.Text = "..."
        keyButton.BackgroundColor3 = currentTheme.Accent
    end)
    
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if listening and not gameProcessed then
            local key = input.KeyCode
            if key ~= Enum.KeyCode.Unknown then
                keyButton.Text = key.Name
                keyButton.BackgroundColor3 = currentTheme.Secondary
                keybind.Callback(key)
                listening = false
                
                table.insert(keybinds, {
                    Key = key,
                    Callback = keybind.Callback
                })
            end
        end
    end)
    
    keyButton.Parent = keybindFrame
    
    if keybind.Parent then
        keybindFrame.Parent = keybind.Parent
    end
    
    keybind.Instance = keybindFrame
    keybind.Set = function(self, key)
        keyButton.Text = key.Name
        keybind.Callback(key)
    end
    keybind.Get = function(self)
        return keyButton.Text
    end
    
    return keybind
end

-- COLOR PICKER (Obsidian-style color selector)
function FusionUI:CreateColorPicker(options)
    options = options or {}
    local colorPicker = {
        Text = options.Text or "Color Picker",
        Default = options.Default or Color3.fromRGB(255, 255, 255),
        Callback = options.Callback or function(color) end,
        Parent = options.Parent,
        Tab = options.Tab
    }
    
    local colorFrame = Instance.new("Frame")
    colorFrame.Size = UDim2.new(1, -20, 0, 40)
    colorFrame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel")
    label.Text = colorPicker.Text
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextColor3 = currentTheme.Text
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -60, 1, 0)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = colorFrame
    
    local colorButton = Instance.new("TextButton")
    colorButton.Text = ""
    colorButton.BackgroundColor3 = colorPicker.Default
    colorButton.BorderSizePixel = 0
    colorButton.Size = UDim2.new(0, 30, 0, 30)
    colorButton.Position = UDim2.new(1, -30, 0.5, -15)
    colorButton.AutoButtonColor = false
    createCorner(6).Parent = colorButton
    createStroke(currentTheme.Text, 1).Parent = colorButton
    
    -- Color picker popup
    local popup = Instance.new("Frame")
    popup.Size = UDim2.new(0, 200, 0, 150)
    popup.Position = UDim2.new(1, 10, 0, 0)
    popup.BackgroundColor3 = currentTheme.Main
    popup.BorderSizePixel = 0
    popup.Visible = false
    popup.ZIndex = 10
    createCorner(8).Parent = popup
    createStroke(currentTheme.Tertiary, 1).Parent = popup
    
    local colorWheel = Instance.new("ImageLabel")
    colorWheel.Image = "rbxassetid://14204231522" -- Placeholder color wheel image
    colorWheel.Size = UDim2.new(0, 120, 0, 120)
    colorWheel.Position = UDim2.new(0, 10, 0, 10)
    colorWheel.BackgroundTransparency = 1
    colorWheel.ZIndex = 11
    
    local brightnessSlider = Instance.new("Frame")
    brightnessSlider.Size = UDim2.new(0, 20, 0, 120)
    brightnessSlider.Position = UDim2.new(0, 140, 0, 10)
    brightnessSlider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    brightnessSlider.BorderSizePixel = 0
    brightnessSlider.ZIndex = 11
    createCorner(4).Parent = brightnessSlider
    
    local brightnessGradient = Instance.new("UIGradient")
    brightnessGradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
    }
    brightnessGradient.Rotation = 0
    brightnessGradient.Parent = brightnessSlider
    
    popup.Parent = colorButton
    colorWheel.Parent = popup
    brightnessSlider.Parent = popup
    
    colorButton.MouseButton1Click:Connect(function()
        popup.Visible = not popup.Visible
    end)
    
    -- Close when clicking outside
    game:GetService("UserInputService").InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and popup.Visible then
            local mousePos = input.Position
            local absolutePos = popup.AbsolutePosition
            local absoluteSize = popup.AbsoluteSize
            
            if mousePos.X < absolutePos.X or mousePos.X > absolutePos.X + absoluteSize.X or
               mousePos.Y < absolutePos.Y or mousePos.Y > absolutePos.Y + absoluteSize.Y then
                popup.Visible = false
            end
        end
    end)
    
    colorButton.Parent = colorFrame
    
    if colorPicker.Parent then
        colorFrame.Parent = colorPicker.Parent
    end
    
    colorPicker.Instance = colorFrame
    colorPicker.Set = function(self, color)
        colorButton.BackgroundColor3 = color
        colorPicker.Callback(color)
    end
    colorPicker.Get = function(self)
        return colorButton.BackgroundColor3
    end
    
    return colorPicker
end

-- NOTIFICATION SYSTEM (Rayfield style + Obsidian animations)
function FusionUI:Notify(options)
    options = options or {}
    
    local notification = {
        Title = options.Title or "Notification",
        Message = options.Message or "",
        Duration = options.Duration or 5,
        Type = options.Type or "Info" -- Info, Success, Warning, Error
    }
    
    local notifFrame = Instance.new("Frame")
    notifFrame.Size = UDim2.new(0, 320, 0, 80)
    notifFrame.Position = UDim2.new(1, 330, 1, -90)
    notifFrame.BackgroundColor3 = currentTheme.Main
    notifFrame.BorderSizePixel = 0
    notifFrame.AnchorPoint = Vector2.new(1, 1)
    notifFrame.ZIndex = 100
    createCorner(8).Parent = notifFrame
    
    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 5, 1, 0)
    accentBar.BackgroundColor3 = currentTheme.Accent
    
    if notification.Type == "Success" then
        accentBar.BackgroundColor3 = currentTheme.Success
    elseif notification.Type == "Warning" then
        accentBar.BackgroundColor3 = currentTheme.Warning
    elseif notification.Type == "Error" then
        accentBar.BackgroundColor3 = currentTheme.Error
    end
    
    accentBar.Parent = notifFrame
    
    local title = Instance.new("TextLabel")
    title.Text = notification.Title
    title.Font = Enum.Font.GothamSemibold
    title.TextSize = 16
    title.TextColor3 = currentTheme.Text
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, -25, 0, 25)
    title.Position = UDim2.new(0, 15, 0, 8)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 101
    
    local icon = Instance.new("TextLabel")
    icon.Text = "ℹ"
    if notification.Type == "Success" then icon.Text = "✓"
    elseif notification.Type == "Warning" then icon.Text = "⚠"
    elseif notification.Type == "Error" then icon.Text = "✗" end
    
    icon.Font = Enum.Font.GothamBold
    icon.TextSize = 16
    icon.TextColor3 = accentBar.BackgroundColor3
    icon.BackgroundTransparency = 1
    icon.Size = UDim2.new(0, 20, 0, 20)
    icon.Position = UDim2.new(1, -25, 0, 10)
    icon.ZIndex = 101
    
    local message = Instance.new("TextLabel")
    message.Text = notification.Message
    message.Font = Enum.Font.Gotham
    message.TextSize = 13
    message.TextColor3 = currentTheme.SubText
    message.BackgroundTransparency = 1
    message.Size = UDim2.new(1, -20, 1, -35)
    message.Position = UDim2.new(0, 15, 0, 30)
    message.TextXAlignment = Enum.TextXAlignment.Left
    message.TextYAlignment = Enum.TextYAlignment.Top
    message.TextWrapped = true
    message.ZIndex = 101
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Text = "×"
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 20
    closeBtn.TextColor3 = currentTheme.SubText
    closeBtn.BackgroundTransparency = 1
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -30, 0, 0)
    closeBtn.ZIndex = 101
    
    closeBtn.MouseEnter:Connect(function()
        closeBtn.TextColor3 = currentTheme.Text
    end)
    
    closeBtn.MouseLeave:Connect(function()
        closeBtn.TextColor3 = currentTheme.SubText
    end)
    
    closeBtn.MouseButton1Click:Connect(function()
        tween(notifFrame, {Position = UDim2.new(1, 330, 1, -90)}):Wait()
        notifFrame:Destroy()
    end)
    
    title.Parent = notifFrame
    icon.Parent = notifFrame
    message.Parent = notifFrame
    closeBtn.Parent = notifFrame
    notifFrame.Parent = game:GetService("CoreGui")
    
    -- Slide in
    tween(notifFrame, {Position = UDim2.new(1, -10, 1, -90)})
    
    -- Auto dismiss
    if notification.Duration > 0 then
        task.delay(notification.Duration, function()
            tween(notifFrame, {Position = UDim2.new(1, 330, 1, -90)}):Wait()
            notifFrame:Destroy()
        end)
    end
    
    table.insert(notifications, notifFrame)
    return notifFrame
end

-- CONFIGURATION SYSTEM (Rayfield-style saving)
FusionUI.Configuration = {
    Folder = "FusionUI_Configs",
    AutoSave = true,
    Configs = {}
}

function FusionUI:SaveConfiguration(name)
    local config = {}
    
    for _, window in pairs(windows) do
        for _, element in pairs(window.Elements) do
            if element.Flag then
                config[element.Flag] = element.Get and element:Get() or element.Value
            end
        end
    end
    
    if not isfolder(FusionUI.Configuration.Folder) then
        makefolder(FusionUI.Configuration.Folder)
    end
    
    writefile(FusionUI.Configuration.Folder .. "/" .. name .. ".json", game:GetService("HttpService"):JSONEncode(config))
    FusionUI.Configuration.Configs[name] = config
    
    self:Notify{
        Title = "Configuration",
        Message = "Saved configuration: " .. name,
        Type = "Success",
        Duration = 3
    }
end

function FusionUI:LoadConfiguration(name)
    local path = FusionUI.Configuration.Folder .. "/" .. name .. ".json"
    
    if isfile(path) then
        local config = game:GetService("HttpService"):JSONDecode(readfile(path))
        
        for _, window in pairs(windows) do
            for _, element in pairs(window.Elements) do
                if element.Flag and config[element.Flag] then
                    if element.Set then
                        element:Set(config[element.Flag])
                    elseif element.Value then
                        element.Value = config[element.Flag]
                    end
                end
            end
        end
        
        FusionUI.Configuration.Configs[name] = config
        
        self:Notify{
            Title = "Configuration",
            Message = "Loaded configuration: " .. name,
            Type = "Success",
            Duration = 3
        }
        
        return true
    end
    
    return false
end

-- THEME MANAGEMENT
function FusionUI:SetTheme(themeName)
    if FusionUI.Themes[themeName] then
        currentTheme = FusionUI.Themes[themeName]
        
        -- Update all existing windows
        for _, window in pairs(windows) do
            -- Update window colors
            window.MainFrame.BackgroundColor3 = currentTheme.Main
            window.TitleBar.BackgroundColor3 = currentTheme.Secondary
            
            -- Update all elements would require tracking them
        end
        
        self:Notify{
            Title = "Theme",
            Message = "Switched to " .. themeName .. " theme",
            Duration = 3
        }
    end
end

-- INITIALIZATION FUNCTION
function FusionUI:Init(options)
    options = options or {}
    
    if options.Theme and FusionUI.Themes[options.Theme] then
        currentTheme = FusionUI.Themes[options.Theme]
    end
    
    self:Notify{
        Title = "FusionUI",
        Message = "Library initialized v" .. self.Version,
        Type = "Success",
        Duration = 3
    }
    
    return self
end

-- KEYBIND HANDLER
game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed then
        for _, keybind in pairs(keybinds) do
            if input.KeyCode == keybind.Key then
                keybind.Callback(keybind.Key)
            end
        end
    end
end)

return FusionUI
