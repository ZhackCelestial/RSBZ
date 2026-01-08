local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local selectedSpeed = 16

local screenGui
local frame
local showButton
local sliderFrame

-- draggable ТОЛЬКО для кнопки K
local function makeDraggable(gui)
    local dragging = false
    local dragStart
    local startPos

    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = gui.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            gui.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function applySpeed()
    local hum = player.Character and player.Character:FindFirstChild("Humanoid")
    if hum then
        hum.WalkSpeed = selectedSpeed
    end
end

local function createGUI()
    if screenGui then screenGui:Destroy() end

    screenGui = Instance.new("ScreenGui")
    screenGui.ResetOnSpawn = true
    screenGui.Parent = game.CoreGui

    -- MAIN FRAME (НЕ двигается)
    frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 240, 0, 200)
    frame.Position = UDim2.new(0.5, -120, 0.5, -100)
    frame.BackgroundColor3 = Color3.fromRGB(120, 0, 0)
    frame.Parent = screenGui
    Instance.new("UICorner", frame)
    Instance.new("UIStroke", frame)

    -- "-"
    local hideButton = Instance.new("TextButton")
    hideButton.Size = UDim2.new(0,25,0,25)
    hideButton.Position = UDim2.new(1,-30,0,5)
    hideButton.Text = "-"
    hideButton.TextScaled = true
    hideButton.BackgroundTransparency = 1
    hideButton.TextColor3 = Color3.new(1,1,1)
    hideButton.Parent = frame

    hideButton.MouseButton1Click:Connect(function()
        applySpeed()
        frame.Visible = false
        showButton.Visible = true
    end)

    -- AUTO FILL (бывший Speed Run)
    local autoFillButton = Instance.new("TextButton")
    autoFillButton.Size = UDim2.new(0,180,0,35)
    autoFillButton.Position = UDim2.new(0.5,-90,0,35)
    autoFillButton.Text = "Auto Fill"
    autoFillButton.TextScaled = true
    autoFillButton.BackgroundColor3 = Color3.fromRGB(160,0,0)
    autoFillButton.TextColor3 = Color3.new(1,1,1)
    autoFillButton.Parent = frame
    Instance.new("UICorner", autoFillButton)

    -- WalkSpeed
    local walkButton = Instance.new("TextButton")
    walkButton.Size = UDim2.new(0,180,0,35)
    walkButton.Position = UDim2.new(0.5,-90,0,75)
    walkButton.Text = "WalkSpeed"
    walkButton.TextScaled = true
    walkButton.BackgroundColor3 = Color3.fromRGB(180,0,0)
    walkButton.TextColor3 = Color3.new(1,1,1)
    walkButton.Parent = frame
    Instance.new("UICorner", walkButton)

    -- SLIDER
    sliderFrame = Instance.new("Frame")
    sliderFrame.Size = UDim2.new(0,180,0,40)
    sliderFrame.Position = UDim2.new(0.5,-90,0,120)
    sliderFrame.BackgroundTransparency = 1
    sliderFrame.Visible = false
    sliderFrame.Parent = frame

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1,0,0,6)
    bar.Position = UDim2.new(0,0,0.5,-3)
    bar.BackgroundColor3 = Color3.fromRGB(80,0,0)
    bar.Parent = sliderFrame
    Instance.new("UICorner", bar)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0,14,0,14)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.Parent = sliderFrame
    Instance.new("UICorner", knob)

    local valueText = Instance.new("TextLabel")
    valueText.Size = UDim2.new(1,0,0,18)
    valueText.Position = UDim2.new(0,0,-0.6,0)
    valueText.BackgroundTransparency = 1
    valueText.TextColor3 = Color3.new(1,1,1)
    valueText.TextScaled = true
    valueText.Text = "Speed: 16"
    valueText.Parent = sliderFrame

    local draggingSlider = false

    local function setSliderFromX(x)
        local rel = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0, 1
        )
        knob.Position = UDim2.new(rel, -7, 0.5, -7)
        selectedSpeed = math.floor(16 + rel * (500 - 16))
        valueText.Text = "Speed: "..selectedSpeed
    end

    for _,obj in ipairs({bar, knob}) do
        obj.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
                draggingSlider = true
                setSliderFromX(i.Position.X)
            end
        end)
    end

    UIS.InputChanged:Connect(function(i)
        if draggingSlider and (i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch) then
            setSliderFromX(i.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = false
        end
    end)

    walkButton.MouseButton1Click:Connect(function()
        sliderFrame.Visible = not sliderFrame.Visible
    end)

    -- логика Auto Fill (вернул)
    autoFillButton.MouseButton1Click:Connect(function()
        local char = player.Character
        if not char then return end

        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChild("Humanoid")
        if not hrp or not hum then return end

        local startPos = hrp.Position
        hum.WalkSpeed = 400

        local positions = {
            Vector3.new(351.79, 6.58, -34.86),
            Vector3.new(152.68, 6.58, 310.7),
            Vector3.new(-247.67, 6.58, 312.26),
            Vector3.new(-446.95, 6.58, -35.06),
            Vector3.new(-247.31, 6.58, -382.75),
            Vector3.new(153.48, 6.58, -383.42),
        }

        for _, pos in ipairs(positions) do
            hrp.CFrame = CFrame.new(pos)
            task.wait(0.2)
        end

        hum.WalkSpeed = 16
        hrp.CFrame = CFrame.new(startPos)
    end)

    -- кнопка K (ЕДИНСТВЕННАЯ draggable)
    showButton = Instance.new("TextButton")
    showButton.Size = UDim2.new(0,30,0,30)
    showButton.Position = UDim2.new(0,10,0.5,-15)
    showButton.Text = "K"
    showButton.TextScaled = true
    showButton.BackgroundColor3 = Color3.fromRGB(120,0,0)
    showButton.TextColor3 = Color3.new(1,1,1)
    showButton.Visible = false
    showButton.Parent = screenGui
    Instance.new("UICorner", showButton)

    showButton.MouseButton1Click:Connect(function()
        frame.Visible = true
        showButton.Visible = false
    end)

    makeDraggable(showButton)
end

createGUI()
