-- ============================================================
-- By pooterg3b
-- Aim (R) + FOV (RGB) + Crosshair + Target Indicator + Macro (MMB)
-- Distance slider + Auto-click (LMB) when target within 3 studs
-- ============================================================

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local Workspace    = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local VIM          = game:GetService("VirtualInputManager")
local Camera       = Workspace.CurrentCamera
local LP           = Players.LocalPlayer

-- ============================================================
-- НАСТРОЙКИ
-- ============================================================
local TOGGLE_KEY   = Enum.KeyCode.R
local FIREWORK_KEY = Enum.UserInputType.MouseButton3  -- MMB
local FOV          = 250
local SMOOTH       = 0.12
local AIM_POINT    = "Center"
local BODY_HEIGHT  = 5.5 -- estimated full avatar height in studs for custom hitboxes
local MAX_DIST     = 500          -- будет меняться слайдером
local AUTO_CLICK_DIST = 3         -- радиус авто-клика (студов)
local RGB_SPEED    = 1.5
local SENS         = 1.0
-- Mouse input only; do not fight the game camera by writing its CFrame.
local AIM_DEADZONE = 3     -- pixels
local AIM_MAX_STEP = 10    -- relative mouse units per 60 Hz frame
local AIM_DEBUG    = true

-- Sword Practice: opt-in, explicitly identified NPC bots only.
local sword = {
    enabled = false, key = Enum.KeyCode.G, wtap = true, stap = true,
    spacing = true, strafe = true, timing = true, recovery = true,
    jumpReset = true, adaptiveAim = true,
    reach = 3, gap = 0.55, cooldown = 0.55, resetTime = 0.10,
    backTime = 0.12, strafeTime = 0.32, recoveryTime = 0.25,
}
local swordStatus
local stopSword
local swordKeyCapture = false

-- ============================================================
-- СОСТОЯНИЕ
-- ============================================================
local running = true
local connections = {}
local hue = 0
local aimEnabled = false
local cross_state = false
local fw_busy = false

local fovGui, fovCircle, fovStroke, targetDot
local crossGui, crossH, crossV, crossDot
local mainGui, mainFrame, aimBtn, fwBtn, unloadBtn, titleLabel

-- ============================================================
-- УТИЛИТЫ
-- ============================================================
local function add_conn(c)
    connections[#connections + 1] = c
    return c
end

local function disconnect_all()
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    connections = {}
end

local function tween(obj, props, dur)
    local t = TweenService:Create(obj, TweenInfo.new(dur or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- ============================================================
-- FOV КРУГ
-- ============================================================
local function make_fov()
    fovGui = Instance.new("ScreenGui")
    fovGui.Name = "ws_fov"
    fovGui.ResetOnSpawn = false
    fovGui.IgnoreGuiInset = true
    fovGui.Parent = game:GetService("CoreGui")

    fovCircle = Instance.new("Frame")
    fovCircle.Size = UDim2.new(0, FOV * 2, 0, FOV * 2)
    fovCircle.Position = UDim2.new(0.5, -FOV, 0.5, -FOV)
    fovCircle.BackgroundTransparency = 1
    fovCircle.BorderSizePixel = 0
    fovCircle.Parent = fovGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = fovCircle

    fovStroke = Instance.new("UIStroke")
    fovStroke.Thickness = 2
    fovStroke.Color = Color3.fromRGB(255, 0, 0)
    fovStroke.Transparency = 0.5
    fovStroke.Parent = fovCircle

    targetDot = Instance.new("Frame")
    targetDot.Size = UDim2.new(0, 10, 0, 10)
    targetDot.AnchorPoint = Vector2.new(0.5, 0.5)
    targetDot.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    targetDot.BorderSizePixel = 0
    targetDot.Visible = false
    targetDot.Parent = fovCircle
    local dCorner = Instance.new("UICorner")
    dCorner.CornerRadius = UDim.new(1, 0)
    dCorner.Parent = targetDot
    local dStroke = Instance.new("UIStroke")
    dStroke.Color = Color3.fromRGB(255, 255, 255)
    dStroke.Thickness = 1
    dStroke.Transparency = 0.3
    dStroke.Parent = targetDot
end

-- ============================================================
-- КРЕСТИК
-- ============================================================
local function make_cross()
    crossGui = Instance.new("ScreenGui")
    crossGui.Name = "ws_cross"
    crossGui.ResetOnSpawn = false
    crossGui.IgnoreGuiInset = true
    crossGui.Parent = game:GetService("CoreGui")

    crossH = Instance.new("Frame")
    crossH.Size = UDim2.new(0, 0, 0, 2)
    crossH.AnchorPoint = Vector2.new(0.5, 0.5)
    crossH.Position = UDim2.new(0.5, 0, 0.5, 0)
    crossH.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    crossH.BorderSizePixel = 0
    crossH.BackgroundTransparency = 0.3
    crossH.Visible = false
    crossH.Parent = crossGui

    local hGrad = Instance.new("UIGradient")
    hGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255)),
    })
    hGrad.Parent = crossH

    crossV = Instance.new("Frame")
    crossV.Size = UDim2.new(0, 2, 0, 0)
    crossV.AnchorPoint = Vector2.new(0.5, 0.5)
    crossV.Position = UDim2.new(0.5, 0, 0.5, 0)
    crossV.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    crossV.BorderSizePixel = 0
    crossV.BackgroundTransparency = 0.3
    crossV.Visible = false
    crossV.Parent = crossGui

    local vGrad = Instance.new("UIGradient")
    vGrad.Rotation = 90
    vGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255)),
    })
    vGrad.Parent = crossV

    crossDot = Instance.new("Frame")
    crossDot.Size = UDim2.new(0, 0, 0, 0)
    crossDot.AnchorPoint = Vector2.new(0.5, 0.5)
    crossDot.Position = UDim2.new(0.5, 0, 0.5, 0)
    crossDot.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    crossDot.BorderSizePixel = 0
    crossDot.Visible = false
    crossDot.Parent = crossGui
    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(1, 0)
    cCorner.Parent = crossDot
end

local function cross_set_active(state)
    if state then
        crossH.Visible = true
        crossV.Visible = true
        crossDot.Visible = true
        tween(crossH, { Size = UDim2.new(0, 18, 0, 2), BackgroundTransparency = 0 }, 0.15)
        tween(crossV, { Size = UDim2.new(0, 2, 0, 18), BackgroundTransparency = 0 }, 0.15)
        tween(crossDot, { Size = UDim2.new(0, 6, 0, 6) }, 0.15)
    else
        tween(crossH, { Size = UDim2.new(0, 0, 0, 2), BackgroundTransparency = 1 }, 0.15)
        tween(crossV, { Size = UDim2.new(0, 2, 0, 0), BackgroundTransparency = 1 }, 0.15)
        tween(crossDot, { Size = UDim2.new(0, 0, 0, 0) }, 0.15)
        task.delay(0.16, function()
            if running then
                crossH.Visible = false
                crossV.Visible = false
                crossDot.Visible = false
            end
        end)
    end
end

-- ============================================================
-- МАКРОС: 2 -> MouseButton2 (ПКМ) -> 1
-- ============================================================
local function do_firework()
    if fw_busy then return end
    fw_busy = true

    task.spawn(function()
        -- 1. Слот 2
        VIM:SendKeyEvent(true, Enum.KeyCode.Two, false, game)
        VIM:SendKeyEvent(false, Enum.KeyCode.Two, false, game)
        task.wait(0.1)

        -- 2. Клик MouseButton2 (правая кнопка мыши)
        if type(mouse2click) == "function" then
            mouse2click()
        else
            local mouse = LP:GetMouse()
            VIM:SendMouseButtonEvent(mouse.X, mouse.Y, 2, true, game, 0)  -- 2 = MouseButton2
            task.wait(0.05)
            VIM:SendMouseButtonEvent(mouse.X, mouse.Y, 2, false, game, 0)
        end
        task.wait(0.1)

        -- 3. Слот 1
        VIM:SendKeyEvent(true, Enum.KeyCode.One, false, game)
        VIM:SendKeyEvent(false, Enum.KeyCode.One, false, game)
        task.wait(0.1)

        fw_busy = false
    end)
end

-- ============================================================
-- GUI
-- ============================================================
local function make_gui()
    mainGui = Instance.new("ScreenGui")
    mainGui.Name = "AimHub"
    mainGui.ResetOnSpawn = false
    mainGui.IgnoreGuiInset = true
    mainGui.Parent = game:GetService("CoreGui")

    mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.fromOffset(510, 340)
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.Position = UDim2.fromScale(0.5, 0.5)
    mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = false
    mainFrame.ClipsDescendants = true
    mainFrame.Parent = mainGui

    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 12); corner.Parent = mainFrame
    local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(50, 50, 60); stroke.Thickness = 1; stroke.Transparency = 0.2; stroke.Parent = mainFrame

    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 26)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 16)),
    })
    gradient.Parent = mainFrame

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 50)
    header.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    header.BorderSizePixel = 0
    header.Parent = mainFrame
    local hCorner = Instance.new("UICorner"); hCorner.CornerRadius = UDim.new(0, 12); hCorner.Parent = header

    titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -120, 1, 0)
    titleLabel.Position = UDim2.new(0, 16, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "AIM HUB V2"
    titleLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 22
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = header

    local function round(obj, n)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, n)
        c.Parent = obj
    end

    local function label(parent, value, size, position, bounds, color)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Text = value
        l.TextSize = size
        l.Font = Enum.Font.Gotham
        l.TextColor3 = color or Color3.fromRGB(220, 220, 225)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Position = position
        l.Size = bounds
        l.Parent = parent
        return l
    end

    local function header_button(value, offset, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromOffset(32, 30)
        btn.Position = UDim2.new(1, offset, 0, 10)
        btn.BackgroundColor3 = Color3.fromRGB(33, 30, 34)
        btn.TextColor3 = Color3.fromRGB(240, 240, 245)
        btn.TextSize = 18
        btn.Font = Enum.Font.GothamBold
        btn.Text = value
        btn.Parent = header
        round(btn, 6)
        add_conn(btn.Activated:Connect(callback))
        return btn
    end

    local sidebar = Instance.new("Frame")
    sidebar.Position = UDim2.fromOffset(0, 51)
    sidebar.Size = UDim2.new(0, 145, 1, -51)
    sidebar.BackgroundColor3 = Color3.fromRGB(17, 17, 20)
    sidebar.BorderSizePixel = 0
    sidebar.Parent = mainFrame
    label(sidebar, "NAVIGATION", 10, UDim2.fromOffset(14, 8), UDim2.fromOffset(120, 20), Color3.fromRGB(150, 150, 160))

    local panel = Instance.new("Frame")
    panel.Position = UDim2.fromOffset(146, 51)
    panel.Size = UDim2.new(1, -146, 1, -51)
    panel.BackgroundTransparency = 1
    panel.Parent = mainFrame
    local pageTitle = label(panel, "Aim", 20, UDim2.fromOffset(14, 9), UDim2.new(1, -28, 0, 28))
    pageTitle.Font = Enum.Font.GothamBold
    local pages, tabs = {}, {}
    local activePage = "Aim"
    local function selectPage(name)
        activePage = name
        pageTitle.Text = name
        for key, page in pairs(pages) do
            page.Visible = key == name
            tabs[key].BackgroundColor3 = key == name and Color3.fromRGB(76, 30, 35) or Color3.fromRGB(25, 25, 30)
            tabs[key].TextColor3 = key == name and Color3.fromRGB(255, 125, 125) or Color3.fromRGB(210, 210, 220)
        end
    end

    for i, name in ipairs({"Aim", "Macros", "Sword Practice", "Settings"}) do
        local page = Instance.new("ScrollingFrame")
        page.Name = name .. "Page"
        page.Position = UDim2.fromOffset(4, 43)
        page.Size = UDim2.new(1, -8, 1, -53)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.CanvasSize = UDim2.fromOffset(0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.ScrollingDirection = Enum.ScrollingDirection.Y
        page.ScrollBarThickness = 3
        page.ScrollBarImageColor3 = Color3.fromRGB(210, 65, 75)
        page.Parent = panel
        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 8)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = page
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 6)
        pad.PaddingBottom = UDim.new(0, 12)
        pad.PaddingLeft = UDim.new(0, 10)
        pad.PaddingRight = UDim.new(0, 12)
        pad.Parent = page
        pages[name] = page

        local tab = Instance.new("TextButton")
        tab.Size = UDim2.new(1, -16, 0, 37)
        tab.Position = UDim2.fromOffset(8, 34 + (i - 1) * 43)
        tab.Text = name
        tab.TextSize = 13
        tab.Font = Enum.Font.GothamMedium
        tab.AutoButtonColor = false
        tab.Parent = sidebar
        round(tab, 6)
        tabs[name] = tab
        add_conn(tab.Activated:Connect(function() selectPage(name) end))
    end
    label(sidebar, "RIGHT SHIFT", 10, UDim2.new(0, 14, 1, -35), UDim2.fromOffset(120, 18), Color3.fromRGB(150, 150, 160))
    local accent = Instance.new("Frame")
    accent.BackgroundColor3 = Color3.fromRGB(210, 55, 65)
    accent.BorderSizePixel = 0
    accent.Size = UDim2.new(1, 0, 0, 2)
    accent.Position = UDim2.fromOffset(0, 49)
    accent.Parent = mainFrame

    local minimized = false
    local function setMinimized(value)
        minimized = value
        mainFrame.Size = UDim2.fromOffset(510, minimized and 50 or 340)
        sidebar.Visible = not minimized
        panel.Visible = not minimized
    end
    header_button("-", -78, function() setMinimized(not minimized) end)
    header_button("X", -40, function() mainFrame.Visible = false end)

    header.Active = true
    local moving, origin, startPos = false, nil, nil
    add_conn(header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            moving, origin, startPos = true, input.Position, mainFrame.Position
        end
    end))
    add_conn(UIS.InputChanged:Connect(function(input)
        if moving and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - origin
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    add_conn(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then moving = false end
    end))
    add_conn(UIS.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == Enum.KeyCode.RightShift then
            mainFrame.Visible = not mainFrame.Visible
        end
    end))

    local list = pages.Aim

    local function make_button(text, layoutOrder, onClick)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 36)
        btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
        btn.TextColor3 = Color3.fromRGB(220, 220, 225)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 13
        btn.Text = text
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.LayoutOrder = layoutOrder
        btn.AutoButtonColor = false
        btn.Parent = list
        local bCorner = Instance.new("UICorner"); bCorner.CornerRadius = UDim.new(0, 8); bCorner.Parent = btn
        local bPad = Instance.new("UIPadding"); bPad.PaddingLeft = UDim.new(0, 12); bPad.Parent = btn
        local bStroke = Instance.new("UIStroke"); bStroke.Color = Color3.fromRGB(50, 50, 60); bStroke.Thickness = 1; bStroke.Transparency = 0.4; bStroke.Parent = btn
        add_conn(btn.MouseEnter:Connect(function()
            if not btn:GetAttribute("active") then
                tween(btn, { BackgroundColor3 = Color3.fromRGB(38, 38, 46) }, 0.15)
                tween(bStroke, { Transparency = 0.2 }, 0.15)
            end
        end))
        add_conn(btn.MouseLeave:Connect(function()
            if btn:GetAttribute("active") then
                tween(btn, { BackgroundColor3 = Color3.fromRGB(45, 25, 25) }, 0.15)
            else
                tween(btn, { BackgroundColor3 = Color3.fromRGB(28, 28, 34) }, 0.15)
            end
            tween(bStroke, { Transparency = 0.4 }, 0.15)
        end))
        add_conn(btn.MouseButton1Click:Connect(onClick))
        return btn
    end

    local function toggle_button(btn, label, isOn)
        btn:SetAttribute("active", isOn)
        btn.Text = label .. ": " .. (isOn and "ON" or "OFF")
        btn.TextColor3 = isOn and Color3.fromRGB(255, 120, 120) or Color3.fromRGB(200, 200, 205)
        tween(btn, { BackgroundColor3 = isOn and Color3.fromRGB(45, 25, 25) or Color3.fromRGB(28, 28, 34) }, 0.15)
    end

    aimBtn = make_button("Aim (R): OFF", 1, function()
        aimEnabled = not aimEnabled
        toggle_button(aimBtn, "Aim (R)", aimEnabled)
    end)

    fwBtn = make_button("Firework (MMB): OFF", 2, function()
        fwBtn:SetAttribute("active", not fwBtn:GetAttribute("active"))
        toggle_button(fwBtn, "Firework (MMB)", fwBtn:GetAttribute("active"))
    end)

    fwBtn.Parent = pages.Macros

    -- FOV слайдер
    local sliderHolder = Instance.new("Frame")
    sliderHolder.Size = UDim2.new(1, 0, 0, 50)
    sliderHolder.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    sliderHolder.LayoutOrder = 3
    sliderHolder.Parent = list
    local shCorner = Instance.new("UICorner"); shCorner.CornerRadius = UDim.new(0, 8); shCorner.Parent = sliderHolder
    local shStroke = Instance.new("UIStroke"); shStroke.Color = Color3.fromRGB(50, 50, 60); shStroke.Thickness = 1; shStroke.Transparency = 0.4; shStroke.Parent = sliderHolder

    local sliderLabel = Instance.new("TextLabel")
    sliderLabel.Size = UDim2.new(1, -24, 0, 20)
    sliderLabel.Position = UDim2.new(0, 12, 0, 4)
    sliderLabel.BackgroundTransparency = 1
    sliderLabel.Text = "FOV: " .. FOV
    sliderLabel.TextColor3 = Color3.fromRGB(220, 220, 225)
    sliderLabel.Font = Enum.Font.Gotham
    sliderLabel.TextSize = 13
    sliderLabel.TextXAlignment = Enum.TextXAlignment.Left
    sliderLabel.Parent = sliderHolder

    local sliderTrack = Instance.new("Frame")
    sliderTrack.Size = UDim2.new(1, -24, 0, 6)
    sliderTrack.Position = UDim2.new(0, 12, 0, 32)
    sliderTrack.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    sliderTrack.BorderSizePixel = 0
    sliderTrack.Parent = sliderHolder
    local stCorner = Instance.new("UICorner"); stCorner.CornerRadius = UDim.new(1, 0); stCorner.Parent = sliderTrack

    local sliderFill = Instance.new("Frame")
    sliderFill.Size = UDim2.new((FOV - 50) / 450, 0, 1, 0)
    sliderFill.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderTrack
    local sfCorner = Instance.new("UICorner"); sfCorner.CornerRadius = UDim.new(1, 0); sfCorner.Parent = sliderFill

    local sliderBtn = Instance.new("TextButton")
    sliderBtn.Size = UDim2.new(1, 24, 0, 30)
    sliderBtn.Position = UDim2.new(0, -12, 0, -12)
    sliderBtn.BackgroundTransparency = 1
    sliderBtn.Text = ""
    sliderBtn.Parent = sliderTrack

    local dragging = false
    local function set_fov_from_x(mouseX)
        local rel = (mouseX - sliderTrack.AbsolutePosition.X) / sliderTrack.AbsoluteSize.X
        rel = math.clamp(rel, 0, 1)
        FOV = math.floor(50 + rel * 450)
        sliderFill.Size = UDim2.new(rel, 0, 1, 0)
        sliderLabel.Text = "FOV: " .. FOV
        if fovCircle then
            fovCircle.Size = UDim2.new(0, FOV * 2, 0, FOV * 2)
            fovCircle.Position = UDim2.new(0.5, -FOV, 0.5, -FOV)
        end
    end

    add_conn(sliderBtn.MouseButton1Down:Connect(function()
        dragging = true
        set_fov_from_x(UIS:GetMouseLocation().X)
    end))
    add_conn(UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            set_fov_from_x(input.Position.X)
        end
    end))
    add_conn(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end))

    -- DISTANCE слайдер
    local distHolder = Instance.new("Frame")
    distHolder.Size = UDim2.new(1, 0, 0, 50)
    distHolder.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    distHolder.LayoutOrder = 4
    distHolder.Parent = list
    local dCorner = Instance.new("UICorner"); dCorner.CornerRadius = UDim.new(0, 8); dCorner.Parent = distHolder
    local dStroke = Instance.new("UIStroke"); dStroke.Color = Color3.fromRGB(50, 50, 60); dStroke.Thickness = 1; dStroke.Transparency = 0.4; dStroke.Parent = distHolder

    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, -24, 0, 20)
    distLabel.Position = UDim2.new(0, 12, 0, 4)
    distLabel.BackgroundTransparency = 1
    distLabel.Text = "Distance: " .. MAX_DIST
    distLabel.TextColor3 = Color3.fromRGB(220, 220, 225)
    distLabel.Font = Enum.Font.Gotham
    distLabel.TextSize = 13
    distLabel.TextXAlignment = Enum.TextXAlignment.Left
    distLabel.Parent = distHolder

    local distTrack = Instance.new("Frame")
    distTrack.Size = UDim2.new(1, -24, 0, 6)
    distTrack.Position = UDim2.new(0, 12, 0, 32)
    distTrack.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    distTrack.BorderSizePixel = 0
    distTrack.Parent = distHolder
    local dtCorner = Instance.new("UICorner"); dtCorner.CornerRadius = UDim.new(1, 0); dtCorner.Parent = distTrack

    local distFill = Instance.new("Frame")
    distFill.Size = UDim2.new((MAX_DIST - 50) / 450, 0, 1, 0)
    distFill.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    distFill.BorderSizePixel = 0
    distFill.Parent = distTrack
    local dfCorner = Instance.new("UICorner"); dfCorner.CornerRadius = UDim.new(1, 0); dfCorner.Parent = distFill

    local distBtn = Instance.new("TextButton")
    distBtn.Size = UDim2.new(1, 24, 0, 30)
    distBtn.Position = UDim2.new(0, -12, 0, -12)
    distBtn.BackgroundTransparency = 1
    distBtn.Text = ""
    distBtn.Parent = distTrack

    local draggingDist = false
    local function set_dist_from_x(mouseX)
        local rel = (mouseX - distTrack.AbsolutePosition.X) / distTrack.AbsoluteSize.X
        rel = math.clamp(rel, 0, 1)
        MAX_DIST = math.floor(50 + rel * 450)
        distFill.Size = UDim2.new(rel, 0, 1, 0)
        distLabel.Text = "Distance: " .. MAX_DIST
    end

    add_conn(distBtn.MouseButton1Down:Connect(function()
        draggingDist = true
        set_dist_from_x(UIS:GetMouseLocation().X)
    end))
    add_conn(UIS.InputChanged:Connect(function(input)
        if draggingDist and input.UserInputType == Enum.UserInputType.MouseMovement then
            set_dist_from_x(input.Position.X)
        end
    end))
    add_conn(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingDist = false
        end
    end))

    -- Aim response slider; 12 preserves the previous default.
    local responseHolder = Instance.new("Frame")
    responseHolder.Size = UDim2.new(1, 0, 0, 60)
    responseHolder.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    responseHolder.LayoutOrder = 5
    responseHolder.Parent = list
    round(responseHolder, 8)
    local responseLabel = label(responseHolder, "", 13, UDim2.fromOffset(12, 4), UDim2.new(1, -24, 0, 22))
    local responseTrack = Instance.new("Frame")
    responseTrack.Size = UDim2.new(1, -24, 0, 6)
    responseTrack.Position = UDim2.fromOffset(12, 39)
    responseTrack.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    responseTrack.BorderSizePixel = 0
    responseTrack.Parent = responseHolder
    round(responseTrack, 4)
    local responseFill = Instance.new("Frame")
    responseFill.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    responseFill.BorderSizePixel = 0
    responseFill.Parent = responseTrack
    round(responseFill, 4)
    local responseHit = Instance.new("TextButton")
    responseHit.BackgroundTransparency = 1
    responseHit.Text = ""
    responseHit.Size = UDim2.new(1, 0, 0, 28)
    responseHit.Position = UDim2.fromOffset(0, -11)
    responseHit.Parent = responseTrack
    local function refreshResponse()
        local percent = math.round(SMOOTH * 100)
        responseLabel.Text = "Aim response: " .. percent .. "%" .. (percent == 100 and " (Snap)" or "")
        responseFill.Size = UDim2.new((percent - 1) / 99, 0, 1, 0)
    end
    local function setResponse(x)
        if responseTrack.AbsoluteSize.X <= 0 then return end
        local rel = math.clamp((x - responseTrack.AbsolutePosition.X) / responseTrack.AbsoluteSize.X, 0, 1)
        SMOOTH = math.round(1 + 99 * rel) / 100
        refreshResponse()
    end
    local responseDragging = false
    add_conn(responseHit.MouseButton1Down:Connect(function(x)
        responseDragging = true
        setResponse(x)
    end))
    add_conn(UIS.InputChanged:Connect(function(input)
        if responseDragging and input.UserInputType == Enum.UserInputType.MouseMovement then setResponse(input.Position.X) end
    end))
    add_conn(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then responseDragging = false end
    end))
    refreshResponse()
    local resetResponse = make_button("Reset response (12%)", 6, function()
        SMOOTH = 0.12
        refreshResponse()
    end)

    local aimPointOptions = {"Center", "Head", "Neck", "Chest", "Stomach", "Legs"}
    local aimPointIndex = 1
    local pointBtn
    pointBtn = make_button("Aim point: Center  >", 7, function()
        aimPointIndex = aimPointIndex % #aimPointOptions + 1
        AIM_POINT = aimPointOptions[aimPointIndex]
        pointBtn.Text = "Aim point: " .. AIM_POINT .. "  >"
    end)

    local heightHolder = Instance.new("Frame")
    heightHolder.Size = UDim2.new(1, 0, 0, 60)
    heightHolder.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    heightHolder.LayoutOrder = 8
    heightHolder.Parent = list
    round(heightHolder, 8)
    local heightLabel = label(heightHolder, "", 13, UDim2.fromOffset(12, 4), UDim2.new(1, -24, 0, 22))
    local heightTrack = Instance.new("Frame")
    heightTrack.Size = UDim2.new(1, -24, 0, 6)
    heightTrack.Position = UDim2.fromOffset(12, 39)
    heightTrack.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    heightTrack.BorderSizePixel = 0
    heightTrack.Parent = heightHolder
    round(heightTrack, 4)
    local heightFill = Instance.new("Frame")
    heightFill.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    heightFill.BorderSizePixel = 0
    heightFill.Parent = heightTrack
    round(heightFill, 4)
    local heightHit = Instance.new("TextButton")
    heightHit.BackgroundTransparency = 1
    heightHit.Text = ""
    heightHit.Size = UDim2.new(1, 0, 0, 28)
    heightHit.Position = UDim2.fromOffset(0, -11)
    heightHit.Parent = heightTrack
    local function refreshHeight()
        heightLabel.Text = string.format("Fallback body height: %.1f studs", BODY_HEIGHT)
        heightFill.Size = UDim2.new((BODY_HEIGHT - 2) / 10, 0, 1, 0)
    end
    local function setHeight(x)
        if heightTrack.AbsoluteSize.X <= 0 then return end
        local rel = math.clamp((x - heightTrack.AbsolutePosition.X) / heightTrack.AbsoluteSize.X, 0, 1)
        BODY_HEIGHT = math.round((2 + rel * 10) * 10) / 10
        refreshHeight()
    end
    local heightDragging = false
    add_conn(heightHit.MouseButton1Down:Connect(function(x)
        heightDragging = true
        setHeight(x)
    end))
    add_conn(UIS.InputChanged:Connect(function(input)
        if heightDragging and input.UserInputType == Enum.UserInputType.MouseMovement then setHeight(input.Position.X) end
    end))
    add_conn(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then heightDragging = false end
    end))
    refreshHeight()

    unloadBtn = make_button("UNLOAD", 5, function() unload() end)
    unloadBtn.TextColor3 = Color3.fromRGB(255, 80, 80)

    unloadBtn.Parent = pages.Settings
    local hint = label(pages.Settings, "Right Shift: show / hide menu\nTitle bar: drag window\nX: hide window | Unload: stop script", 12, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 66), Color3.fromRGB(175, 175, 185))
    hint.TextWrapped = true
    hint.LayoutOrder = 1
    -- Independent controls: changing a setting never starts combat.
    list = pages["Sword Practice"]
    local order = 0
    local function nextOrder() order += 1; return order end
    local function switch(field, title)
        local btn
        btn = make_button("", nextOrder(), function()
            sword[field] = not sword[field]
            toggle_button(btn, title, sword[field])
            if field == "enabled" and not sword.enabled and stopSword then stopSword() end
        end)
        toggle_button(btn, title, sword[field])
    end
    switch("enabled", "Sword practice (hold key)")
    local keyBtn
    keyBtn = make_button("Hold key: G (click to change)", nextOrder(), function()
        if stopSword then stopSword() end
        swordKeyCapture = true
        keyBtn.Text = "Press a keyboard key (Esc cancels)"
    end)
    add_conn(UIS.InputBegan:Connect(function(input)
        if not swordKeyCapture or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local key = input.KeyCode
        if key ~= Enum.KeyCode.Escape and key ~= Enum.KeyCode.Unknown and
            key ~= TOGGLE_KEY and key ~= Enum.KeyCode.RightShift and
            key ~= Enum.KeyCode.W and key ~= Enum.KeyCode.A and
            key ~= Enum.KeyCode.S and key ~= Enum.KeyCode.D and key ~= Enum.KeyCode.Space then
            sword.key = key
        end
        swordKeyCapture = false
        keyBtn.Text = "Hold key: " .. sword.key.Name .. " (click to change)"
    end))
    swordStatus = label(list, "OFF | NPC practice only", 12, UDim2.fromOffset(0,0), UDim2.new(1,0,0,40))
    swordStatus.TextWrapped = true
    swordStatus.LayoutOrder = nextOrder()
    switch("wtap", "W-tap / sprint reset")
    switch("stap", "S-tap / close-range reset")
    switch("spacing", "Adaptive spacing")
    switch("strafe", "Dynamic strafing")
    switch("timing", "Attack cooldown timing")
    switch("recovery", "Combo recovery")
    switch("jumpReset", "Incoming-hit jump reset")
    switch("adaptiveAim", "Adaptive aim smoothing")
    local editors = {}
    local function numberSetting(field, title, min, max, unit)
        local row = Instance.new("Frame")
        row.BackgroundColor3 = Color3.fromRGB(28,28,34)
        row.Size = UDim2.new(1,0,0,40)
        row.LayoutOrder = nextOrder()
        row.Parent = list
        round(row,8)
        label(row, title .. " (" .. unit .. ")", 12, UDim2.fromOffset(10,0), UDim2.new(1,-96,1,0))
        local box = Instance.new("TextBox")
        box.Size = UDim2.fromOffset(72,28)
        box.Position = UDim2.new(1,-80,0,6)
        box.BackgroundColor3 = Color3.fromRGB(44,44,52)
        box.TextColor3 = Color3.fromRGB(240,240,245)
        box.Font = Enum.Font.Gotham
        box.TextSize = 13
        box.ClearTextOnFocus = false
        box.Text = string.format("%.2f", sword[field])
        box.Parent = row
        round(box,5)
        editors[field] = box
        add_conn(box.FocusLost:Connect(function()
            local n = tonumber(box.Text)
            if n and n == n then sword[field] = math.clamp(n,min,max) end
            box.Text = string.format("%.2f", sword[field])
        end))
    end
    numberSetting("reach","Attack reach",1,8,"studs")
    numberSetting("gap","Spacing buffer",0.15,1.5,"studs")
    numberSetting("cooldown","Attack interval",0.15,2,"sec")
    numberSetting("resetTime","W-tap release",0.04,0.4,"sec")
    numberSetting("backTime","S-tap duration",0.04,0.4,"sec")
    numberSetting("strafeTime","Strafe interval",0.12,1.5,"sec")
    numberSetting("recoveryTime","Combo reset",0.10,1,"sec")
    make_button("Restore practice timings", nextOrder(), function()
        local defaults = {reach=3,gap=0.55,cooldown=0.55,resetTime=0.10,backTime=0.12,strafeTime=0.32,recoveryTime=0.25}
        for field, value in pairs(defaults) do
            sword[field] = value
            editors[field].Text = string.format("%.2f",value)
        end
    end)
    local note = label(list, "Hold the activation key near a practice Bot. Release to stop. Timings are starting estimates; actual game cooldown and sprint behavior may differ.", 12, UDim2.fromOffset(0,0), UDim2.new(1,0,0,70))
    note.TextWrapped = true
    note.LayoutOrder = nextOrder()
    selectPage("Aim")
end

-- ============================================================
-- АИМ
-- ============================================================
local targets = {}
local lastDiagnostic = {}
local refreshThread
local lockedTarget

local function report(key, message)
    if not AIM_DEBUG then return end
    local now = os.clock()
    if not lastDiagnostic[key] or now - lastDiagnostic[key] >= 5 then
        lastDiagnostic[key] = now
        warn("[Aim] " .. message)
    end
end

local function parse_name(text)
    local n = text:gsub("<[^>]*>", "")
    return (n:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function refresh()
    local updated = {}
    local count = 0
    local character = LP.Character
    -- Custom hitboxes can be nested inside folders or models.
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == "PlayerHitbox" and obj:IsA("BasePart")
            and not (character and obj:IsDescendantOf(character)) then
            local nametag = obj:FindFirstChild("nametag", true)
            if nametag then
                for _, lbl in ipairs(nametag:GetDescendants()) do
                    if lbl:IsA("TextLabel") then
                        local n = parse_name(lbl.Text)
                        if n ~= "" and not n:find("♥", 1, true) then
                            if n ~= LP.Name and n ~= LP.DisplayName then
                                updated[obj] = { part = obj, name = n }
                                count = count + 1
                            end
                            break
                        end
                    end
                end
            end
        end
    end
    -- Fall back to standard characters if no custom targets were recognized.
    if count == 0 then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LP and player.Character then
                local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                local root = player.Character:FindFirstChild("HumanoidRootPart")
                if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
                    updated[root] = { part = root, name = player.Name }
                    count = count + 1
                end
            end
        end
    end
    -- Practice-range fallback: match only explicitly named Bot objects.
    -- A visible nameplate is not proof of the underlying model structure.
    local botCount = 0
    local function addBot(part)
        if not part or not part:IsA("BasePart") or not part:IsDescendantOf(Workspace) then return end
        if character and part:IsDescendantOf(character) then return end
        local model = part:FindFirstAncestorWhichIsA("Model")
        if model and Players:GetPlayerFromCharacter(model) then return end
        if updated[part] then
            -- Only mark explicitly discovered NPCs, not standard player targets.
            if updated[part].name:lower() == "bot" then updated[part].practice = true end
            return
        end
        updated[part] = { part = part, name = "Bot", practice = true }
        count = count + 1
        botCount = botCount + 1
    end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name:lower() == "bot"
            and not Players:GetPlayerFromCharacter(obj) then
            local humanoid = obj:FindFirstChildOfClass("Humanoid")
            if not humanoid or humanoid.Health > 0 then
                addBot(obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                    or obj:FindFirstChild("Head"))
            end
        elseif obj:IsA("TextLabel") and parse_name(obj.Text):lower() == "bot" then
            local plate = obj:FindFirstAncestorWhichIsA("BillboardGui")
            if plate then
                local anchor = plate.Adornee or plate.Parent
                if anchor and anchor:IsA("Attachment") then anchor = anchor.Parent end
                if anchor and anchor:IsA("BasePart") then
                    local model = anchor:FindFirstAncestorWhichIsA("Model")
                    if not model or not Players:GetPlayerFromCharacter(model) then
                        local humanoid = model and model:FindFirstChildOfClass("Humanoid")
                        if not humanoid or humanoid.Health > 0 then
                            addBot(model and (model:FindFirstChild("HumanoidRootPart")
                                or model.PrimaryPart) or anchor)
                        end
                    end
                end
            end
        end
    end
    if aimEnabled and botCount > 0 then
        report("practiceBot", "Practice Bot fallback detected " .. botCount .. " target(s).")
    end
    targets = updated
    if aimEnabled and count == 0 then
        report("discovery", "No valid targets found in the workspace or player characters.")
    end
end

local function world_to_screen(pos)
    local sp, on = Camera:WorldToViewportPoint(pos)
    return Vector2.new(sp.X, sp.Y), on and sp.Z > 0
end

-- Resolve a rig's landmarks once per refresh when possible.
local rigCache = setmetatable({}, {__mode = "k"})
local function resolveRig(part)
    local model = part:FindFirstAncestorWhichIsA("Model")
    if model and model:FindFirstChildOfClass("Humanoid") then return model end
    local data = targets[part]
    if not data then return nil end
    local cached = rigCache[part]
    if cached and cached.data == data then return cached.model end
    local exact, display, displayCount
    displayCount = 0
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            if player.Name == data.name then exact = player; break end
            if player.DisplayName == data.name then display = player; displayCount = displayCount + 1 end
        end
    end
    local player = exact or (displayCount == 1 and display or nil)
    model = player and player.Character or nil
    local root = model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
    if not root or not root:IsA("BasePart") or (root.Position - part.Position).Magnitude > 4 then model = nil end
    rigCache[part] = {data = data, model = model}
    return model
end

local function aim_position(part)
    if AIM_POINT == "Center" then return part.Position, "hitbox center" end
    local model = resolveRig(part)
    if model and model.Parent then
        local function point(name)
            local p = model:FindFirstChild(name)
            return p and p:IsA("BasePart") and p.Position or nil
        end
        local head = point("Head")
        local chest = point("UpperTorso") or point("Torso")
        local stomach = point("LowerTorso") or point("HumanoidRootPart")
        local left = point("LeftUpperLeg") or point("Left Leg")
        local right = point("RightUpperLeg") or point("Right Leg")
        local pos
        if AIM_POINT == "Head" then pos = head
        elseif AIM_POINT == "Neck" and head and chest then pos = head:Lerp(chest, 0.45)
        elseif AIM_POINT == "Chest" then pos = chest
        elseif AIM_POINT == "Stomach" then pos = stomach
        elseif AIM_POINT == "Legs" then pos = left and right and (left + right) / 2 or left or right end
        if pos and (pos - part.Position).Magnitude <= math.max(5, BODY_HEIGHT) then
            return pos, "rig landmark"
        end
    end
    -- Custom hitbox is centered near the chest; don't assume its size is avatar height.
    local offsets = {Head = 0.30, Neck = 0.18, Chest = 0, Stomach = -0.15, Legs = -0.38}
    return part.Position + Vector3.new(0, BODY_HEIGHT * (offsets[AIM_POINT] or 0), 0), "height estimate"
end

local function find_target()
    local center = Camera.ViewportSize / 2
    -- Retain a valid target instead of switching on every frame.
    if aimEnabled and lockedTarget and targets[lockedTarget] and lockedTarget.Parent then
        local pos = aim_position(lockedTarget)
        local sp, on = world_to_screen(pos)
        if on and (pos - Camera.CFrame.Position).Magnitude <= MAX_DIST
            and (sp - center).Magnitude <= FOV then
            return lockedTarget
        end
    end
    local best, best_score = nil, math.huge
    for part in pairs(targets) do
        if part and part.Parent then
            local pos = aim_position(part)
            local d = (pos - Camera.CFrame.Position).Magnitude
            if d <= MAX_DIST then
                local sp, on = world_to_screen(pos)
                if on then
                    local fov_dist = (sp - center).Magnitude
                    if fov_dist <= FOV and fov_dist < best_score then
                        best = part
                        best_score = fov_dist
                    end
                end
            end
        end
    end
    return best
end

local function update_target_indicator(target)
    if not targetDot or not fovCircle then return end
    if not target then targetDot.Visible = false; return end
    local center = Camera.ViewportSize / 2
    local pos, source = aim_position(target)
    if aimEnabled then report("aim_point_" .. AIM_POINT .. "_" .. source, "Aim point: " .. AIM_POINT .. " (" .. source .. ").") end
    local sp, on = world_to_screen(pos)
    if not on then targetDot.Visible = false; return end
    local dx = sp.X - center.X
    local dy = sp.Y - center.Y
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist <= FOV then
        targetDot.Position = UDim2.new(0, FOV + dx, 0, FOV + dy)
        targetDot.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    else
        local ang = math.atan2(dy, dx)
        targetDot.Position = UDim2.new(0, FOV + math.cos(ang) * FOV, 0, FOV + math.sin(ang) * FOV)
        targetDot.BackgroundColor3 = Color3.fromRGB(255, 180, 60)
    end
    targetDot.Visible = true
end

local function aim_mouse(target, dt, responseOverride)
    local sp, on = world_to_screen(aim_position(target))
    if not on then return end
    if type(mousemoverel) ~= "function" then
        report("mouse", "Relative mouse input is unavailable; camera override is disabled.")
        return
    end
    local error = sp - Camera.ViewportSize / 2
    local magnitude = error.Magnitude
    if magnitude <= AIM_DEADZONE then return end
    local frameScale = math.clamp(dt * 60, 0, 2)
    local response = responseOverride or SMOOTH
    local alpha = 1 - (1 - math.clamp(response * SENS, 0, 1)) ^ frameScale
    local step
    if response >= 1 then
        step = error
    else
        local limit = AIM_MAX_STEP * math.max(0.2, response / 0.12)
        step = error.Unit * math.min((magnitude - AIM_DEADZONE) * alpha, limit * frameScale)
    end
    local dx = math.round(step.X)
    local dy = math.round(step.Y)
    if dx == 0 and dy == 0 then return end
    local ok, err = pcall(mousemoverel, dx, dy)
    if not ok then report("mouse", "Mouse movement failed: " .. tostring(err)) end
end

-- ============================================================
-- ГЛАВНЫЙ ЦИКЛ
-- ============================================================
local auto_click_cd = 0

-- Sword practice state machine. No new combat automation selects player characters.
local P = {keys={}, target=nil, lastAttack=-math.huge, lastJump=-math.huge,
    lastHealth=nil, botHealth=nil, pending=nil, combo=0, resetUntil=0,
    backUntil=0, recoverUntil=0, strafeUntil=0, side=1,
    jumpUntil=0, mouseUntil=0, mouseDown=false}
local function statusSword(value)
    if swordStatus and swordStatus.Text ~= value then swordStatus.Text = value end
end
local function keySword(key, down)
    if (P.keys[key] == true) == down then return end
    local ok, err = pcall(function() VIM:SendKeyEvent(down,key,false,game) end)
    if ok then P.keys[key] = down or nil
    else report("sword_input", tostring(err)) end
end
local function mouseSwordUp()
    if not P.mouseDown then return end
    local ok = pcall(function()
        local mouse = LP:GetMouse()
        VIM:SendMouseButtonEvent(mouse.X, mouse.Y, 0, false, game, 0)
    end)
    if ok then P.mouseDown = false end
end
stopSword = function()
    for _, key in ipairs({Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D,Enum.KeyCode.Space}) do
        keySword(key,false)
    end
    mouseSwordUp()
    P.target=nil; P.lastHealth=nil; P.botHealth=nil; P.pending=nil; P.combo=0
    P.resetUntil=0; P.backUntil=0; P.recoverUntil=0; P.strafeUntil=0; P.jumpUntil=0
    statusSword(sword.enabled and "READY | Hold " .. sword.key.Name or "OFF | NPC practice only")
end
local function validPractice(part)
    local data = part and targets[part]
    if not data or not data.practice or not part:IsDescendantOf(Workspace) then return false end
    local model = part:FindFirstAncestorWhichIsA("Model")
    if model and Players:GetPlayerFromCharacter(model) then return false end
    if LP.Character and part:IsDescendantOf(LP.Character) then return false end
    local h = model and model:FindFirstChildOfClass("Humanoid")
    return not h or h.Health > 0
end
local function practiceTarget(root)
    local maxRange = math.max(12, sword.reach + 8)
    if validPractice(P.target) and (P.target.Position-root.Position).Magnitude <= maxRange then
        return P.target
    end
    local best, bestDist = nil, maxRange
    for part in pairs(targets) do
        if validPractice(part) then
            local distance = (part.Position-root.Position).Magnitude
            local screen, visible = world_to_screen(aim_position(part))
            if distance <= bestDist and visible and (screen-Camera.ViewportSize/2).Magnitude <= FOV then
                best, bestDist = part,distance
            end
        end
    end
    return best
end
local function attackPractice(now)
    if P.mouseDown then return false end
    if type(mouse1click) == "function" then
        local ok, err = pcall(mouse1click)
        if not ok then report("sword_click",tostring(err)) end
        return ok
    end
    local ok, err = pcall(function()
        local mouse = LP:GetMouse()
        VIM:SendMouseButtonEvent(mouse.X,mouse.Y,0,true,game,0)
    end)
    if ok then P.mouseDown=true; P.mouseUntil=now+0.035
    else report("sword_click",tostring(err)) end
    return ok
end
local function practiceActive()
    return sword.enabled and not swordKeyCapture and not UIS:GetFocusedTextBox() and UIS:IsKeyDown(sword.key)
end
local function tickSword(dt)
    local now = os.clock()
    if P.mouseDown and now >= P.mouseUntil then mouseSwordUp() end
    local char=LP.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local humanoid=char and char:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health<=0 then stopSword(); return nil end
    local target=practiceTarget(root)
    if not target then stopSword(); statusSword("NO PRACTICE BOT IN RANGE"); return nil end
    local model=target:FindFirstAncestorWhichIsA("Model")
    local botHumanoid=model and model:FindFirstChildOfClass("Humanoid")
    local health=botHumanoid and botHumanoid.Health or nil
    local delta=target.Position-root.Position
    local distance=delta.Magnitude
    if target~=P.target then
        stopSword()
        P.target=target; P.botHealth=health; P.lastHealth=humanoid.Health
        P.lastAttack=-math.huge
    end

    -- A health decrease confirms a hit; custom NPCs without health use an
    -- explicitly unverified outward-motion proxy, never a guaranteed hit.
    if P.pending then
        local direction=P.pending.direction
        local away=direction and (target.Position-P.pending.position):Dot(direction) or 0
        local confirmed=health and P.pending.health and health<P.pending.health
        local proxy=not health and away>0.65 and now-P.pending.time<=0.40
        if confirmed or proxy then
            P.combo+=1
            if sword.wtap then P.resetUntil=now+sword.resetTime end
            if sword.stap and distance<sword.reach-sword.gap then P.backUntil=now+sword.backTime end
            P.pending=nil
        elseif now-P.pending.time>=0.40 then
            P.pending=nil; P.combo=0
            if sword.recovery then P.recoverUntil=now+sword.recoveryTime end
        end
    end
    if P.lastHealth and humanoid.Health<P.lastHealth then
        P.combo=0
        if sword.recovery then P.recoverUntil=now+sword.recoveryTime end
        if sword.jumpReset and humanoid.FloorMaterial~=Enum.Material.Air and now-P.lastJump>0.5 then
            P.jumpUntil=now+0.075; P.lastJump=now
        end
    end
    P.lastHealth=humanoid.Health; P.botHealth=health
    local screen,visible=world_to_screen(aim_position(target))
    local errorPixels=(screen-Camera.ViewportSize/2).Magnitude
    local aligned=visible and errorPixels<=math.max(8,math.min(FOV,25+40/math.max(distance,1)))
    local response=SMOOTH
    if sword.adaptiveAim and SMOOTH<1 then
        local speed=target.AssemblyLinearVelocity.Magnitude
        response=math.clamp(SMOOTH*(0.85+math.min(distance/sword.reach,2)*0.20+math.min(speed/30,0.55)),0.01,1)
    end
    if visible and errorPixels<=FOV then aim_mouse(target,dt,response) end

    local recovery=sword.recovery and now<P.recoverUntil
    local back=sword.stap and (now<P.backUntil or distance<sword.reach-sword.gap)
    local reset=sword.wtap and now<P.resetUntil
    local forward=sword.spacing and visible and errorPixels<=FOV and not back and not reset and not recovery
        and distance>sword.reach-sword.gap*0.5
    if recovery and distance<sword.reach then back=true; forward=false end
    if sword.spacing and not sword.stap and distance<sword.reach-sword.gap then back=true; forward=false end
    keySword(Enum.KeyCode.W,forward)
    keySword(Enum.KeyCode.S,back)
    if now>=P.strafeUntil then
        local lateral=delta:Dot(Camera.CFrame.RightVector)
        if math.abs(lateral)>0.45 then P.side=lateral>0 and -1 or 1 else P.side=-P.side end
        P.strafeUntil=now+sword.strafeTime
    end
    local strafe=sword.strafe and visible and errorPixels<=FOV and distance<=sword.reach+sword.gap and not recovery
    keySword(Enum.KeyCode.A,strafe and P.side<0)
    keySword(Enum.KeyCode.D,strafe and P.side>0)
    keySword(Enum.KeyCode.Space,sword.jumpReset and now<P.jumpUntil)

    -- Attack only with a clear line to an NPC, within calibrated reach.
    local clear=false
    if aligned and distance<=sword.reach and not recovery and not P.pending then
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={char}
        local ray=Workspace:Raycast(root.Position,delta,params)
        clear=not ray or ray.Instance==target or (model and ray.Instance:IsDescendantOf(model))
    end
    local interval=sword.timing and sword.cooldown or 0.15
    if clear and now-P.lastAttack>=interval and attackPractice(now) then
        P.lastAttack=now
        P.pending={time=now,health=health,position=target.Position,direction=distance>0 and delta.Unit or nil}
    end
    local mode=recovery and "RECOVER" or reset and "W-TAP" or back and "S-TAP" or distance>sword.reach and "APPROACH" or "ENGAGE"
    statusSword(string.format("%s | %.1f studs | %s %d",mode,distance,health and "Hits" or "Est. hits",P.combo))
    return target
end
add_conn(UIS.InputEnded:Connect(function(input)
    if input.KeyCode==sword.key then stopSword() end
end))
add_conn(UIS.WindowFocusReleased:Connect(function() stopSword() end))
add_conn(LP.CharacterRemoving:Connect(function() stopSword() end))

local function tick_aim(dt)
    if not running then return end
    Camera = Workspace.CurrentCamera
    if not Camera then return end
    hue = (hue + dt * RGB_SPEED) % 1
    if fovStroke then fovStroke.Color = Color3.fromHSV(hue, 1, 1) end
    if titleLabel and titleLabel:FindFirstChildOfClass("UIGradient") then
        local g = titleLabel:FindFirstChildOfClass("UIGradient")
        g.Rotation = (g.Rotation + dt * 60) % 360
    end
    local active = aimEnabled
    if active ~= cross_state then
        cross_state = active
        cross_set_active(active)
    end
    if fovStroke then
        fovStroke.Thickness = active and 3 or 2
        fovStroke.Transparency = active and 0 or 0.5
    end

    if practiceActive() then
        lockedTarget=nil
        local target=tickSword(dt)
        update_target_indicator(target)
        return -- prevent the original auto-click/aim loop fighting practice controls
    end
    if P.target or P.mouseDown or next(P.keys) then stopSword() end
    if not active then lockedTarget = nil end
    local target = find_target()
    if active then lockedTarget = target end
    if target then
        if active then
            aim_mouse(target, dt)
        end

        -- авто-клик ЛКМ, если цель в радиусе AUTO_CLICK_DIST
        local my_char = LP.Character
        local my_pos = my_char and my_char:FindFirstChild("HumanoidRootPart") and my_char.HumanoidRootPart.Position
        if active and my_pos then
            local target_pos = target.Position
            local dist = (target_pos - my_pos).Magnitude
            if dist <= AUTO_CLICK_DIST then
                -- кулдаун 0.1 сек, чтобы не спамить
                if tick() - auto_click_cd > 0.1 then
                    auto_click_cd = tick()
                    if type(mouse1click) == "function" then
                        mouse1click()
                    else
                        -- Schedule the synthetic click outside the render callback.
                        task.spawn(function()
                            local ok, err = pcall(function()
                                if not running or not aimEnabled then return end
                                local mouse = LP:GetMouse()
                                VIM:SendMouseButtonEvent(mouse.X, mouse.Y, 1, true, game, 0)
                                task.wait(0.05)
                                VIM:SendMouseButtonEvent(mouse.X, mouse.Y, 1, false, game, 0)
                            end)
                            if not ok then report("click_error", tostring(err)) end
                        end)
                    end
                end
            end
        end
    end
    if active and not target then
        report("selection", "Aim is ON, but no target passed the current FOV and distance filters.")
    end
    update_target_indicator(target)
end

-- ============================================================
-- UNLOAD
-- ============================================================
function unload()
    if stopSword then stopSword() end
    running = false
    if refreshThread then pcall(task.cancel, refreshThread) end
    disconnect_all()
    pcall(function() RunService:UnbindFromRenderStep("ws_aim") end)
    if fovGui then pcall(function() fovGui:Destroy() end) end
    if crossGui then pcall(function() crossGui:Destroy() end) end
    if mainGui then pcall(function() mainGui:Destroy() end) end
    print("[By sidrimxim11] unloaded.")
end

-- ============================================================
-- ЗАПУСК
-- ============================================================
make_fov()
make_cross()
make_gui()

add_conn(UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == TOGGLE_KEY then
        aimEnabled = not aimEnabled
        if aimBtn then
            aimBtn:SetAttribute("active", aimEnabled)
            aimBtn.Text = "Aim (R): " .. (aimEnabled and "ON" or "OFF")
            aimBtn.TextColor3 = aimEnabled and Color3.fromRGB(255, 120, 120) or Color3.fromRGB(200, 200, 205)
            tween(aimBtn, { BackgroundColor3 = aimEnabled and Color3.fromRGB(45, 25, 25) or Color3.fromRGB(28, 28, 34) }, 0.15)
        end
    end
end))

add_conn(UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == FIREWORK_KEY then
        if fwBtn and fwBtn:GetAttribute("active") then
            do_firework()
        end
    end
end))

refreshThread = task.spawn(function()
    while running do
        local ok, err = pcall(refresh)
        if not ok then report("refresh_error", tostring(err)) end
        task.wait(1)
    end
end)

RunService:BindToRenderStep("ws_aim", Enum.RenderPriority.Camera.Value + 1, function(dt)
    local ok, err = pcall(tick_aim, dt)
    if not ok then if stopSword then stopSword() end; report("render_error", tostring(err)) end
end)

print("[By sidrimxim11] loaded.")
