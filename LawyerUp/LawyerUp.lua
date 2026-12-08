--!nolint UnknownGlobal
-- LawyerUp V0.3 | Trial-aware case-answer assistant
-- Reads visible TextLabel/TextButton/TextBox content under PlayerGui.
-- It does not OCR text baked into images or make server-side requests.
-- Ranking combines prompt relevance, case-fact support, and cautious trial-strategy cues. It remains heuristic, not a guaranteed answer.
-- Auto Answer is OFF by default and only activates a detected GuiButton.
--
-- V0.3 changes
--   * Detects trial screens and judge prompts that end with a colon rather than a question mark
--   * Adds trial-specific analysis for recognizing and correcting a known-wrong argument
--   * Uses weighted fact matching, intent cues, negative strategy cues, and stricter Auto Answer gates
--   * Shows whether the current screen is detected as CASE or TRIAL
--
-- V0.2 changes
--   * Sturdier option parser (no more phantom options, most specific element wins)
--   * Ranked list of every choice, with the reasons behind each score
--   * Change detection: only re-analyzes when the visible text changes
--   * Auto Answer confidence + lead sliders, and a click method that works
--     (GuiButton:Activate() does not exist; this uses firesignal when available)
--   * History tab with right/wrong marking and an accuracy tally
--   * Hotkeys and an adjustable scan interval
--   * Extension hooks: see "YOUR CUSTOM FEATURES" near the bottom

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local player = Players.LocalPlayer
if not player then
    warn("[LawyerUp] LocalPlayer unavailable.")
    return
end

local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("LawyerUp")
if old then
    old:Destroy()
end

local function make(className, parent, properties)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function color(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local C = {
    background = color(14, 19, 25),
    sidebar = color(18, 26, 33),
    panel = color(23, 33, 42),
    panel2 = color(28, 41, 51),
    border = color(48, 66, 77),
    text = color(236, 243, 246),
    muted = color(145, 164, 174),
    cyan = color(36, 211, 221),
    cyanDark = color(18, 77, 84),
    green = color(91, 215, 160),
    amber = color(236, 190, 92),
    red = color(237, 105, 105)
}

local screen = make("ScreenGui", playerGui, {
    Name = "LawyerUp",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 950,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})

local connections = {}
local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
    return connection
end

local function round(object, radius)
    make("UICorner", object, {CornerRadius = UDim.new(0, radius or 7)})
end

local function outline(object, strokeColor)
    make("UIStroke", object, {
        Color = strokeColor or C.border,
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    })
end

local function frame(parent, x, y, width, height, fill)
    return make("Frame", parent, {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = fill or C.panel,
        BorderSizePixel = 0
    })
end

local function label(parent, value, x, y, width, height, size, fill, bold)
    return make("TextLabel", parent, {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, height),
        BackgroundTransparency = 1,
        Text = value or "",
        TextColor3 = fill or C.text,
        TextSize = size or 13,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = false
    })
end

local function button(parent, value, x, y, width, height, callback)
    local object = make("TextButton", parent, {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = C.panel2,
        Text = value or "",
        TextColor3 = C.text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        BorderSizePixel = 0,
        AutoButtonColor = true
    })
    round(object, 6)
    outline(object)
    if callback then
        connect(object.Activated, callback)
    end
    return object
end

local function keyName(key)
    local ok, name = pcall(function()
        return key.Name
    end)
    if ok and name then return tostring(name) end
    return tostring(key)
end

-- ============================================================
-- CONFIGURATION
-- ============================================================
local CONFIG = {
    menuKey = Enum.KeyCode.RightShift,     -- show / hide the panel
    scanKey = Enum.KeyCode.Home,           -- scan right now
    autoAnswerKey = Enum.KeyCode.End,      -- toggle Auto Answer
    maxRowTexts = 4,                       -- most text objects an answer row may contain
    historyLimit = 40                      -- history entries kept in memory
}

-- Tabs shown in the sidebar. Add your own name here, then build it with createPage().
local TAB_ORDER = {"Dashboard", "Case Reader", "History", "Settings"}

local state = {
    autoScan = true,
    showPointer = true,
    autoAnswer = false,
    running = true,
    minConfidence = 80,   -- Auto Answer requires stronger heuristic support (not a probability)
    minLead = 4,          -- ...and at least this many points of lead over the runner-up
    scanInterval = 1.5    -- seconds between automatic scans
}

local currentAnalysis = nil
local lastAutoSignature = nil
local lastTextSig = nil
local lastQuestionSig = nil
local lastEntry = nil
local history = {}
local historyCounter = 0
local hooks = {onResult = {}}

-- ============================================================
-- PANEL
-- ============================================================
local panel = make("Frame", screen, {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(690, 474),
    BackgroundColor3 = C.background,
    BorderSizePixel = 0,
    Active = true,
    ClipsDescendants = true
})
round(panel, 10)
outline(panel, C.border)

local scale = make("UIScale", panel, {Scale = 1})
local function fitPanel()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    scale.Scale = math.max(0.35, math.min(1, (viewport.X - 24) / 690, (viewport.Y - 24) / 474))
end
fitPanel()

local viewportConnection
local function watchCamera()
    if viewportConnection then
        viewportConnection:Disconnect()
        viewportConnection = nil
    end
    local camera = workspace.CurrentCamera
    if camera then
        viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitPanel)
    end
    fitPanel()
end
connect(workspace:GetPropertyChangedSignal("CurrentCamera"), watchCamera)
watchCamera()

frame(panel, 0, 0, 690, 3, C.cyan)
label(panel, "LAWYER UP", 18, 10, 260, 27, 20, C.text, true)
label(panel, "CASE + TRIAL ANSWER ASSISTANT  /  EXPERIMENTAL V0.3", 19, 36, 430, 15, 10, C.muted, true)
local statusBadge = label(panel, "READY", 518, 16, 105, 20, 10, C.green, true)
statusBadge.TextXAlignment = Enum.TextXAlignment.Right

local minimize = button(panel, "–", 636, 11, 24, 25, function()
    panel.Visible = false
end)
minimize.TextSize = 17
local close = button(panel, "×", 663, 11, 22, 25, function()
    screen:Destroy()
end)
close.TextSize = 16

frame(panel, 0, 57, 690, 1, C.border)

local reopen = button(screen, "LAWYER UP  /  OPEN", 16, 16, 160, 30, function()
    panel.Visible = true
end)
reopen.Visible = false
connect(panel:GetPropertyChangedSignal("Visible"), function()
    reopen.Visible = not panel.Visible
end)

-- Dragging the title area moves the panel.
local dragging = false
local dragStart, startPosition
local titleHitbox = make("TextButton", panel, {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.fromOffset(505, 56),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    Active = true
})
connect(titleHitbox.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
    end
end)

-- Slider drags share one handler: the active slider's setter receives the pointer X.
local activeSetter = nil
connect(UserInputService.InputChanged, function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
    if activeSetter and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        activeSetter(input.Position.X)
    end
end)
connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        activeSetter = nil
    end
end)

local nav = frame(panel, 14, 68, 154, 350, C.sidebar)
round(nav, 7)
local content = frame(panel, 178, 68, 498, 350, C.sidebar)
round(content, 7)
local footer = label(panel, "Waiting for the first scan.", 17, 429, 655, 26, 11, C.muted)
footer.TextTruncate = Enum.TextTruncate.AtEnd

local pages = {}
local tabButtons = {}
local function createPage(name)
    local page = make("ScrollingFrame", content, {
        Name = name,
        Position = UDim2.fromOffset(12, 10),
        Size = UDim2.fromOffset(474, 330),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = C.cyan,
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false
    })
    make("UIPadding", page, {
        PaddingRight = UDim.new(0, 7),
        PaddingBottom = UDim.new(0, 10)
    })
    pages[name] = page
    return page
end

local function selectTab(name)
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
        local tab = tabButtons[pageName]
        if tab then
            tab.BackgroundColor3 = pageName == name and C.cyanDark or C.sidebar
            tab.TextColor3 = pageName == name and C.cyan or C.muted
        end
    end
end

for index, name in ipairs(TAB_ORDER) do
    local tabName = name
    local tab = button(nav, string.format("%02d   %s", index, tabName), 8, 9 + (index - 1) * 43, 138, 35, function()
        selectTab(tabName)
    end)
    tab.TextXAlignment = Enum.TextXAlignment.Left
    make("UIPadding", tab, {PaddingLeft = UDim.new(0, 10)})
    tabButtons[tabName] = tab
end

-- ============================================================
-- DASHBOARD PAGE
-- ============================================================
local home = createPage("Dashboard")
label(home, "Answer dashboard", 2, 0, 460, 27, 19, C.text, true)
label(home, "The assistant reads visible Roblox UI text and ranks detected choices.", 3, 29, 464, 34, 11, C.muted, false).TextWrapped = true

local answerCard = frame(home, 2, 72, 458, 116, C.panel)
round(answerCard, 8)
outline(answerCard)
label(answerCard, "STRONGEST DETECTED ANSWER", 13, 9, 300, 18, 10, C.muted, true)
local modeLabel = label(answerCard, "MODE: —", 333, 9, 112, 18, 9, C.amber, true)
modeLabel.TextXAlignment = Enum.TextXAlignment.Right
local answerLetter = label(answerCard, "—", 13, 30, 50, 48, 32, C.cyan, true)
local answerText = label(answerCard, "Scan the current case to find its answer choices.", 69, 29, 376, 54, 14, C.text, true)
answerText.TextWrapped = true
local scoreText = label(answerCard, "No result yet", 13, 83, 440, 19, 10, C.muted, false)

local explanationCard = frame(home, 2, 198, 458, 76, C.panel)
round(explanationCard, 7)
label(explanationCard, "WHY THIS CHOICE", 12, 7, 300, 16, 9, C.muted, true)
local explanation = label(explanationCard, "A short explanation will appear after a scan.", 12, 24, 432, 46, 11, C.text, false)
explanation.TextWrapped = true
explanation.TextYAlignment = Enum.TextYAlignment.Top

local scanButton = button(home, "SCAN NOW  (" .. keyName(CONFIG.scanKey) .. ")", 2, 284, 220, 36, nil)
scanButton.BackgroundColor3 = C.cyanDark
scanButton.TextColor3 = C.cyan

local choicesCard = frame(home, 2, 330, 458, 214, C.panel)
round(choicesCard, 8)
label(choicesCard, "ALL DETECTED CHOICES  /  RANKED", 13, 6, 400, 18, 10, C.muted, true)
local choiceRows = {}
for index = 1, 6 do
    local row = frame(choicesCard, 10, 28 + (index - 1) * 30, 438, 26, C.panel2)
    round(row, 5)
    local letterLabel = label(row, "", 8, 0, 22, 26, 13, C.cyan, true)
    local textLabel = label(row, "", 34, 0, 310, 26, 11, C.text, false)
    textLabel.TextTruncate = Enum.TextTruncate.AtEnd
    local scoreLabel = label(row, "", 346, 0, 86, 26, 11, C.muted, true)
    scoreLabel.TextXAlignment = Enum.TextXAlignment.Right
    row.Visible = false
    choiceRows[index] = {row = row, letter = letterLabel, text = textLabel, score = scoreLabel}
end

-- ============================================================
-- CASE READER PAGE
-- ============================================================
local reader = createPage("Case Reader")
label(reader, "Detected case text", 2, 0, 450, 26, 18, C.text, true)
label(reader, "This is the text the scanner can currently see in PlayerGui.", 3, 28, 455, 30, 11, C.muted, false).TextWrapped = true
local rawTextBox = make("TextLabel", reader, {
    Position = UDim2.fromOffset(2, 66),
    Size = UDim2.fromOffset(456, 245),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = C.panel,
    TextColor3 = C.text,
    TextSize = 11,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    Text = "No case text detected yet.",
    BorderSizePixel = 0
})
round(rawTextBox, 6)
make("UIPadding", rawTextBox, {
    PaddingTop = UDim.new(0, 9),
    PaddingBottom = UDim.new(0, 9),
    PaddingLeft = UDim.new(0, 9),
    PaddingRight = UDim.new(0, 9)
})

-- ============================================================
-- HISTORY PAGE
-- ============================================================
local historyPage = createPage("History")
label(historyPage, "Answer history", 2, 0, 450, 26, 18, C.text, true)
label(historyPage, "Mark each result to measure how accurate the assistant really is.", 3, 28, 455, 22, 11, C.muted, false)

local tallyCard = frame(historyPage, 2, 58, 458, 54, C.panel)
round(tallyCard, 7)
local tallyMain = label(tallyCard, "No marked answers yet.", 12, 6, 432, 20, 12, C.text, true)
local tallyAuto = label(tallyCard, "Auto Answer: nothing auto-answered yet.", 12, 28, 432, 18, 10, C.muted, false)

local exportButton = button(historyPage, "EXPORT TO CONSOLE", 2, 122, 160, 28, nil)
local clearButton = button(historyPage, "CLEAR HISTORY", 172, 122, 130, 28, nil)

local historyList = make("Frame", historyPage, {
    Position = UDim2.fromOffset(2, 160),
    Size = UDim2.fromOffset(458, 0),
    BackgroundTransparency = 1,
    AutomaticSize = Enum.AutomaticSize.Y
})
make("UIListLayout", historyList, {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder})
local historyEmpty = label(historyPage, "Nothing recorded yet. New questions appear here automatically.", 3, 162, 455, 22, 11, C.muted, false)

-- ============================================================
-- SETTINGS PAGE
-- ============================================================
local settings = createPage("Settings")
label(settings, "Assistant settings", 2, 0, 450, 26, 18, C.text, true)
label(settings, "Auto Answer stays OFF until you enable it.", 3, 28, 455, 25, 11, C.muted, false)

local switchRefresh = {}
local switchTitles = {}
local function setSwitch(stateKey, value)
    state[stateKey] = value
    local refresh = switchRefresh[stateKey]
    if refresh then refresh() end
    if stateKey == "autoAnswer" then
        -- Forget the last click so the current question can be answered after enabling.
        lastAutoSignature = nil
    end
    footer.Text = (switchTitles[stateKey] or stateKey) .. (value and " enabled." or " disabled.")
end

local function addSwitch(parent, textValue, y, stateKey, description)
    local row = frame(parent, 2, y, 458, 42, C.panel)
    round(row, 6)
    label(row, textValue, 11, 3, 340, 18, 12, C.text, true)
    label(row, description, 11, 21, 355, 15, 9, C.muted, false)
    local toggle = button(row, "", 407, 8, 39, 25, nil)
    toggle.AutoButtonColor = false
    local knob = make("Frame", toggle, {
        Position = UDim2.fromOffset(3, 4),
        Size = UDim2.fromOffset(17, 17),
        BackgroundColor3 = C.muted,
        BorderSizePixel = 0
    })
    round(knob, 9)
    local function refresh()
        toggle.BackgroundColor3 = state[stateKey] and C.cyanDark or C.panel2
        knob.BackgroundColor3 = state[stateKey] and C.cyan or C.muted
        knob.Position = UDim2.fromOffset(state[stateKey] and 19 or 3, 4)
    end
    switchRefresh[stateKey] = refresh
    switchTitles[stateKey] = textValue
    connect(toggle.Activated, function()
        setSwitch(stateKey, not state[stateKey])
    end)
    refresh()
end

local function addSlider(parent, y, title, minValue, maxValue, step, stateKey, format)
    local row = frame(parent, 2, y, 458, 46, C.panel)
    round(row, 6)
    label(row, title, 11, 4, 320, 18, 12, C.text, true)
    local valueLabel = label(row, "", 330, 4, 117, 18, 12, C.cyan, true)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    local track = frame(row, 11, 31, 436, 6, C.panel2)
    round(track, 3)
    local fill = frame(track, 0, 0, 0, 6, C.cyan)
    round(fill, 3)
    local hit = make("TextButton", row, {
        Position = UDim2.fromOffset(11, 22),
        Size = UDim2.fromOffset(436, 24),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false
    })

    local function show()
        local alpha = (state[stateKey] - minValue) / (maxValue - minValue)
        fill.Size = UDim2.new(math.clamp(alpha, 0, 1), 0, 1, 0)
        valueLabel.Text = format(state[stateKey])
    end
    local function setFromX(x)
        local width = math.max(1, track.AbsoluteSize.X)
        local alpha = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        local raw = minValue + alpha * (maxValue - minValue)
        state[stateKey] = math.clamp(math.floor(raw / step + 0.5) * step, minValue, maxValue)
        show()
    end
    connect(hit.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            activeSetter = setFromX
            setFromX(input.Position.X)
        end
    end)
    show()
end

addSwitch(settings, "Automatic scanning", 66, "autoScan", "Check visible game text on a timer (speed below).")
addSwitch(settings, "Best-answer pointer", 116, "showPointer", "Place a small marker beside the recommended choice.")
addSwitch(settings, "Auto Answer", 166, "autoAnswer", "Select the top choice when it clears both limits below.")
addSlider(settings, 218, "Auto Answer minimum match", 50, 95, 1, "minConfidence", function(v)
    return string.format("%d%%", v)
end)
addSlider(settings, 270, "Auto Answer minimum lead", 0, 10, 1, "minLead", function(v)
    return string.format("%d pt%s", v, v == 1 and "" or "s")
end)
addSlider(settings, 322, "Automatic scan interval", 0.5, 5, 0.5, "scanInterval", function(v)
    return string.format("%.1f s", v)
end)
local keybindNote = label(settings, "Hotkeys:  " .. keyName(CONFIG.menuKey) .. " shows or hides the panel,  "
    .. keyName(CONFIG.scanKey) .. " scans now,  " .. keyName(CONFIG.autoAnswerKey) .. " toggles Auto Answer.",
    3, 378, 450, 34, 11, C.muted, false)
keybindNote.TextWrapped = true
local limitNote = label(settings, "Reader limitation: text inside images, textures, or rendered video cannot be read by this UI-text scanner.",
    3, 416, 450, 40, 11, C.amber, false)
limitNote.TextWrapped = true

-- ============================================================
-- BEST-ANSWER POINTER
-- ============================================================
local marker = make("TextLabel", screen, {
    Name = "BestAnswerPointer",
    Size = UDim2.fromOffset(82, 25),
    BackgroundColor3 = C.cyanDark,
    Text = "BEST  ➜",
    TextColor3 = C.cyan,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 999
})
round(marker, 6)
outline(marker, C.cyan)

-- ============================================================
-- TEXT READING
-- ============================================================
local function cleanText(value)
    if type(value) ~= "string" then return "" end
    value = value:gsub("[%c]", " ")
    value = value:gsub("%s+", " ")
    return value:match("^%s*(.-)%s*$") or ""
end

local function isVisibleInTree(object)
    local cursor = object
    while cursor and cursor ~= playerGui do
        if cursor:IsA("GuiObject") and not cursor.Visible then
            return false
        end
        if cursor:IsA("ScreenGui") and not cursor.Enabled then
            return false
        end
        cursor = cursor.Parent
    end
    return cursor == playerGui
end

local function safeObjectText(object)
    local ok, value = pcall(function()
        return object.Text
    end)
    if ok then return cleanText(value) end
    return ""
end

local function nearestButton(object)
    local cursor = object
    while cursor and cursor ~= playerGui do
        if cursor:IsA("GuiButton") then return cursor end
        cursor = cursor.Parent
    end
    return nil
end

local function firstButtonBelow(container)
    for _, child in ipairs(container:GetDescendants()) do
        if child:IsA("GuiButton") and isVisibleInTree(child) then
            return child
        end
    end
    return nil
end

-- The text objects are cached and only rebuilt when something is added or removed.
local textObjects = {}
local cacheDirty = true

local function isTextObject(object)
    return object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")
end

local function rebuildTextCache()
    table.clear(textObjects)
    for _, object in ipairs(playerGui:GetDescendants()) do
        if isTextObject(object) and not object:IsDescendantOf(screen) then
            textObjects[#textObjects + 1] = object
        end
    end
    cacheDirty = false
end

connect(playerGui.DescendantAdded, function(object)
    if not object:IsDescendantOf(screen) then cacheDirty = true end
end)
connect(playerGui.DescendantRemoving, function(object)
    if not object:IsDescendantOf(screen) then cacheDirty = true end
end)

local function collectEntries()
    if cacheDirty then rebuildTextCache() end
    local entries = {}
    for _, object in ipairs(textObjects) do
        if object.Parent and isVisibleInTree(object) then
            local value = safeObjectText(object)
            if value ~= "" then
                local position = object.AbsolutePosition
                entries[#entries + 1] = {object = object, text = value, x = position.X, y = position.Y}
            end
        end
    end
    return entries
end

local function sortByPosition(list)
    table.sort(list, function(a, b)
        local rowA, rowB = math.floor(a.y / 10), math.floor(b.y / 10)
        if rowA ~= rowB then return rowA < rowB end
        if a.x ~= b.x then return a.x < b.x end
        return false
    end)
end

-- ============================================================
-- OPTION DETECTION
-- ============================================================
local MARKER_PATTERNS = {
    "^%(([A-F])%)%s*(.+)$",
    "^([A-F])%)%s*(.+)$",
    "^([A-F])%.%s*(.+)$",
    "^([A-F]):%s*(.+)$",
    "^([A-F])%-%s*(.+)$"
}

-- Text with an explicit marker such as "A) ...", "B. ..." or "(C) ...".
local function parseMarked(text)
    for _, pattern in ipairs(MARKER_PATTERNS) do
        local letter, body = text:match(pattern)
        if letter and body and #body >= 2 then
            return letter, cleanText(body)
        end
    end
    return nil, nil
end

-- A text object that is only a letter badge: "A", "A.", "A)", "(A)" or "A:".
local function parseBadge(text)
    return text:match("^%(?([A-F])[%.%):]?%)?$")
end

local function betterCandidate(a, b)
    if a.specificity ~= b.specificity then return a.specificity < b.specificity end
    if (a.target ~= nil) ~= (b.target ~= nil) then return a.target ~= nil end
    return #a.text > #b.text
end

local function detectOptions(entries)
    -- Group text entries by their nearest three ancestors so answer rows can be found cheaply.
    local groups = {}
    for _, entry in ipairs(entries) do
        local cursor = entry.object.Parent
        local level = 0
        while cursor and cursor ~= playerGui and level < 3 do
            local group = groups[cursor]
            if not group then
                group = {}
                groups[cursor] = group
            end
            group[#group + 1] = entry
            cursor = cursor.Parent
            level = level + 1
        end
    end

    local candidates = {}
    local function add(letter, body, source, target, specificity, used)
        candidates[#candidates + 1] = {
            letter = letter,
            text = body,
            source = source,
            target = target,
            specificity = specificity,
            used = used
        }
    end

    for _, entry in ipairs(entries) do
        local object, text = entry.object, entry.text
        local letter, body = parseMarked(text)
        if letter then
            local target = nearestButton(object)
            if not target then
                -- A transparent button sitting next to the label inside a small row.
                local parent = object.Parent
                local group = parent and groups[parent]
                if group and #group <= CONFIG.maxRowTexts then
                    for _, sibling in ipairs(parent:GetChildren()) do
                        if sibling:IsA("GuiButton") and isVisibleInTree(sibling) then
                            target = sibling
                            break
                        end
                    end
                end
            end
            add(letter, body, object, target, 1, {text})
        else
            local clickable = nearestButton(object)
            if clickable then
                -- Bare "A some answer" is only trusted when the text lives inside a button.
                local bareLetter, bareBody = text:match("^([A-F])%s+(.+)$")
                if bareLetter and #bareBody >= 2 then
                    add(bareLetter, bareBody, object, clickable, 2, {text})
                end
            end

            local badge = parseBadge(text)
            if badge then
                -- Letter badge plus a separate answer label inside the same small row.
                local cursor = object.Parent
                local level = 0
                while cursor and cursor ~= playerGui and level < 3 do
                    local group = groups[cursor]
                    if group and #group > CONFIG.maxRowTexts then
                        break
                    end
                    if group and #group >= 2 then
                        local others = {}
                        for _, other in ipairs(group) do
                            if other ~= entry then others[#others + 1] = other end
                        end
                        sortByPosition(others)
                        local parts, used = {}, {text}
                        for _, other in ipairs(others) do
                            parts[#parts + 1] = other.text
                            used[#used + 1] = other.text
                        end
                        local rowBody = cleanText(table.concat(parts, " "))
                        if #rowBody >= 2 then
                            local rowButton = nearestButton(cursor) or firstButtonBelow(cursor)
                            add(badge, rowBody, cursor, rowButton, 1 + #group, used)
                        end
                        break
                    end
                    cursor = cursor.Parent
                    level = level + 1
                end
            end
        end
    end

    -- The most specific candidate wins each letter.
    local bestByLetter = {}
    for _, candidate in ipairs(candidates) do
        local current = bestByLetter[candidate.letter]
        if not current or betterCandidate(candidate, current) then
            bestByLetter[candidate.letter] = candidate
        end
    end

    -- Real answer sets are consecutive letters (A, B, C...). Keep the longest run of at least two.
    local letters = {}
    for letter in pairs(bestByLetter) do
        letters[#letters + 1] = letter
    end
    table.sort(letters)

    local bestRun, run = {}, {}
    for _, letter in ipairs(letters) do
        if #run > 0 and letter:byte() == run[#run]:byte() + 1 then
            run[#run + 1] = letter
        else
            run = {letter}
        end
        if #run > #bestRun then bestRun = run end
    end
    if #bestRun < 2 then return {} end

    local options = {}
    for _, letter in ipairs(bestRun) do
        options[#options + 1] = bestByLetter[letter]
    end
    return options
end

-- ============================================================
-- RANKING
-- ============================================================
local STOP_WORDS = {
    a=true, an=true, ["and"]=true, are=true, as=true, at=true, be=true, been=true,
    but=true, by=true, could=true, did=true, ["do"]=true, does=true, ["for"]=true,
    from=true, had=true, has=true, have=true, he=true, her=true, him=true,
    his=true, how=true, i=true, ["in"]=true, into=true, is=true, it=true, its=true,
    me=true, my=true, of=true, on=true, ["or"]=true, our=true, she=true, that=true,
    the=true, their=true, them=true, there=true, these=true, they=true, this=true,
    to=true, was=true, we=true, were=true, what=true, when=true, where=true,
    which=true, who=true, why=true, will=true, with=true, would=true, you=true,
    your=true, ask=true, about=true
}

local function stem(word)
    if #word > 6 and word:sub(-3) == "ing" then
        word = word:sub(1, -4)
    elseif #word > 5 and word:sub(-2) == "ed" then
        word = word:sub(1, -3)
    elseif #word > 4 and word:sub(-1) == "s" then
        word = word:sub(1, -2)
    end
    if word == "collect" or word == "collected" or word == "collection" then return "collect" end
    if word == "cushion" or word == "cushions" then return "cushion" end
    if word == "picked" or word == "picking" then return "pick" end
    return word
end

local function tokenSet(value)
    local set = {}
    for raw in string.lower(value):gmatch("[%a%d]+") do
        local word = stem(raw)
        if #word >= 3 and not STOP_WORDS[word] then
            set[word] = true
        end
    end
    return set
end

local function containsAny(value, words)
    local lower = string.lower(value)
    for _, word in ipairs(words) do
        if lower:find(word, 1, true) then return true end
    end
    return false
end

local function detectScreenMode(lines, prompt)
    local joined = string.lower(table.concat(lines, " "))
    local hasJudge = joined:find("judge", 1, true) ~= nil
    local hasPlaintiff = joined:find("plaintiff", 1, true) ~= nil
    local hasDefence = joined:find("defence", 1, true) ~= nil or joined:find("defense", 1, true) ~= nil
    local hasTrialWord = joined:find("trial", 1, true) ~= nil or joined:find("courtroom", 1, true) ~= nil
    local promptLower = string.lower(prompt or "")
    local explicitTrialPrompt = containsAny(promptLower, {"mid-trial", "mid trial", "during the trial", "in court"})

    if explicitTrialPrompt or (hasJudge and (hasPlaintiff or hasDefence or hasTrialWord)) then
        return "TRIAL"
    end
    return "CASE"
end

local function choosePrompt(lines, usedSet, entries)
    local lineY = {}
    local viewportHeight = 0
    local camera = workspace.CurrentCamera
    if camera then viewportHeight = camera.ViewportSize.Y end

    for _, entry in ipairs(entries or {}) do
        if not lineY[entry.text] or entry.y > lineY[entry.text] then
            lineY[entry.text] = entry.y
        end
    end

    local best, bestScore = "", -1
    for _, line in ipairs(lines) do
        local lower = string.lower(line)
        local score = -1
        local y = lineY[line] or 0
        local isBottom = viewportHeight > 0 and y >= viewportHeight * 0.55
        local isPromptLead = lower:match("^ask%s") or lower:match("^question%s") or lower:match("^interview%s")
        local isTrialDialogue = lower:find("you:", 1, true) ~= nil
            or lower:find("mid%-trial") ~= nil
            or (line:sub(-1) == ":" and #line >= 28)

        if not usedSet[line] and #line >= 10 then
            if isPromptLead then
                score = 140 + math.min(#line, 180) / 20
            elseif line:find("?", 1, true) then
                score = 120 + math.min(#line, 180) / 20
            elseif isTrialDialogue then
                score = 130 + (isBottom and 18 or 0) + math.min(#line, 180) / 20
            elseif isBottom and containsAny(lower, {"you", "your", "should", "must", "need to", "what now", "what do"}) then
                score = 85 + math.min(#line, 180) / 20
            end
        end

        if score > bestScore then
            best, bestScore = line, score
        end
    end

    if bestScore < 0 then best = "" end
    return best, detectScreenMode(lines, best)
end

local function isInterfaceNoise(line)
    local lower = string.lower(cleanText(line))
    if lower == "plaintiff" or lower == "defence" or lower == "defense"
        or lower == "settle" or lower == "handbook" or lower == "case file"
        or lower == "question" or lower == "key facts" then
        return true
    end
    if lower:match("^%d+$") or lower:match("^%d+/%d+$") then return true end
    if lower:find(" is deciding", 1, true) then return true end
    if lower:match("^judge%s+[%w%-]+$") then return true end
    return false
end

-- Context excludes answer rows, the active prompt, and obvious courtroom HUD labels.
local function buildContext(lines, usedSet, prompt)
    local parts = {}
    for _, line in ipairs(lines) do
        if not usedSet[line] and line ~= prompt and not isInterfaceNoise(line) then
            parts[#parts + 1] = line
        end
    end
    return table.concat(parts, "\n")
end

local function plural(count)
    return count == 1 and "" or "s"
end

local function tokenFrequency(value)
    local frequency = {}
    for raw in string.lower(value or ""):gmatch("[%a%d]+") do
        local word = stem(raw)
        if #word >= 3 and not STOP_WORDS[word] then
            frequency[word] = (frequency[word] or 0) + 1
        end
    end
    return frequency
end

local function rankOptions(prompt, context, options, mode)
    local promptWords = tokenSet(prompt)
    local contextFrequency = tokenFrequency(context)
    local promptLower = string.lower(prompt or "")
    local ranked = {}

    local pickupPrompt = promptLower:find("pickup", 1, true) or promptLower:find("pick up", 1, true)
    local conditionPrompt = containsAny(promptLower, {"condition", "damage", "damaged", "broken"})
    local promisePrompt = containsAny(promptLower, {"promise", "promised", "advertised", "listing"})
    local correctionPrompt = containsAny(promptLower, {"wrong", "mistake", "incorrect", "false", "inaccurate"})
        and containsAny(promptLower, {"argument", "claim", "point", "realise", "realize", "own", "position", "response", "answer", "you"})
    local evidencePrompt = containsAny(promptLower, {"evidence", "prove", "proof", "support", "record", "log", "witness", "fact"})

    for _, option in ipairs(options) do
        local optionLower = string.lower(option.text)
        local optionWords = tokenSet(option.text)
        local score, notes = 0, {}
        local promptHits, contextHits, contextWeight = 0, 0, 0
        local strategySignals, strategyBonus = 0, 0

        -- Prompt matches are weighted more strongly than broad case-word overlap.
        for word in pairs(optionWords) do
            if promptWords[word] then promptHits = promptHits + 1 end
            local frequency = contextFrequency[word]
            if frequency then
                contextHits = contextHits + 1
                -- Rare, case-specific terms carry more information than repeated UI/filler terms.
                local weight = frequency == 1 and 3 or (frequency <= 3 and 2 or 1)
                contextWeight = contextWeight + weight
            end
        end
        if promptHits > 0 then
            local points = promptHits * 5
            score = score + points
            notes[#notes + 1] = string.format("matches %d key prompt term%s (+%d)", promptHits, plural(promptHits), points)
        end
        if contextHits > 0 then
            score = score + contextWeight
            notes[#notes + 1] = string.format("is supported by %d case term%s (+%d weighted points)", contextHits, plural(contextHits), contextWeight)
        end

        -- Existing evidence-question domain hints are retained and made more explicit.
        if pickupPrompt then
            if containsAny(optionLower, {"collect", "collected", "picked up", "pickup", "when you got", "at collection"}) then
                score = score + 6
                notes[#notes + 1] = "addresses the pickup timing (+6)"
            end
            if containsAny(optionLower, {"see", "inside", "inspect", "look", "open", "view", "check"}) then
                score = score + 2
                notes[#notes + 1] = "addresses what could be inspected (+2)"
            end
        end
        if conditionPrompt and containsAny(optionLower, {"condition", "damage", "damaged", "broken", "working", "resist"}) then
            score = score + 4
            notes[#notes + 1] = "addresses the condition or damage issue (+4)"
        end
        if promisePrompt and containsAny(optionLower, {"listing", "advertised", "promise", "promised", "seller", "said", "claimed"}) then
            score = score + 4
            notes[#notes + 1] = "addresses the representation or promise (+4)"
        end

        -- Trial reasoning: when the prompt says an argument is known to be wrong,
        -- correcting it openly is favored over doubling down or concealing the mistake.
        if correctionPrompt then
            if containsAny(optionLower, {"withdraw", "retract", "correct", "acknowledge", "admit", "concede", "clarify", "openly", "transparen", "honest", "accept the mistake"}) then
                local points = 10
                if containsAny(optionLower, {"openly", "transparen", "honest", "acknowledge", "admit"}) then points = points + 4 end
                score = score + points
                strategyBonus = strategyBonus + points
                strategySignals = strategySignals + 1
                notes[#notes + 1] = "corrects or acknowledges a known error rather than relying on it (+" .. points .. ")"
            end
            if containsAny(optionLower, {"double down", "hide", "conceal", "hope the judge", "doesn't notice", "does not notice", "pretend", "keep defending", "defend it longer", "ignore the mistake"}) then
                score = score - 11
                strategySignals = strategySignals + 1
                notes[#notes + 1] = "risks defending or concealing an argument the prompt says is wrong (-11)"
            elseif containsAny(optionLower, {"defend it", "keep arguing", "continue arguing"}) then
                score = score - 5
                notes[#notes + 1] = "continues relying on a disputed argument (-5)"
            end
        end

        -- When a prompt asks for evidentiary support, favor verifiable sources and
        -- discount speculation. This is a cue, not a substitute for legal analysis.
        if evidencePrompt then
            if containsAny(optionLower, {"evidence", "record", "log", "witness", "document", "specific fact", "show", "verify", "confirm"}) then
                score = score + 3
                notes[#notes + 1] = "points toward verifiable evidence (+3)"
            end
            if containsAny(optionLower, {"assume", "guess", "speculate", "invent", "make up"}) then
                score = score - 5
                notes[#notes + 1] = "relies on speculation rather than evidence (-5)"
            end
        end

        ranked[#ranked + 1] = {
            letter = option.letter,
            text = option.text,
            target = option.target,
            source = option.source,
            score = score,
            notes = notes,
            promptHits = promptHits,
            contextHits = contextHits,
            contextWeight = contextWeight,
            strategySignals = strategySignals,
            strategyBonus = strategyBonus
        }
    end

    table.sort(ranked, function(a, b)
        if a.score == b.score then return a.letter < b.letter end
        return a.score > b.score
    end)

    local best, second = ranked[1], ranked[2]
    if not best then return nil end

    local lead = best.score - (second and second.score or 0)
    local confidence = math.floor(math.clamp(
        32 + math.min(best.promptHits, 4) * 8 + math.min(best.contextWeight, 8) * 2
            + math.min(math.max(lead, 0), 10) * 3 + math.min(best.strategyBonus, 18)
            + ((correctionPrompt and best.strategyBonus > 0) and 8 or 0),
        20, 92) + 0.5)
    local reliable = prompt ~= "" and lead >= 2 and (
        best.promptHits >= 1 or best.contextWeight >= 2 or best.strategyBonus >= 6
    )

    local reason
    if #best.notes == 0 then
        reason = "No strong wording or case-fact support was found. Treat this ranking as low-confidence and verify it manually."
    else
        reason = "This choice " .. table.concat(best.notes, "; ", 1, math.min(#best.notes, 3)) .. "."
    end
    if not reliable then
        reason = reason .. " The available text does not clearly separate this choice from the alternatives."
    end
    reason = reason .. string.format(" Lead over the next choice: %d pt%s.", lead, plural(lead))

    local signature = {mode or "CASE", prompt}
    for _, option in ipairs(options) do
        signature[#signature + 1] = option.letter .. ":" .. option.text
    end

    return {
        prompt = prompt,
        mode = mode or "CASE",
        options = options,
        ranked = ranked,
        best = best,
        lead = lead,
        confidence = confidence,
        reliable = reliable,
        promptDetected = prompt ~= "",
        reason = reason,
        questionSig = table.concat(signature, "|")
    }
end

-- ============================================================
-- HISTORY
-- ============================================================
local historyRows = {}

local function updateTally()
    local right, wrong, autoRight, autoWrong, autoTotal = 0, 0, 0, 0, 0
    for _, entry in ipairs(history) do
        if entry.auto then autoTotal = autoTotal + 1 end
        if entry.mark == true then
            right = right + 1
            if entry.auto then autoRight = autoRight + 1 end
        elseif entry.mark == false then
            wrong = wrong + 1
            if entry.auto then autoWrong = autoWrong + 1 end
        end
    end

    local marked = right + wrong
    if marked == 0 then
        tallyMain.Text = "No marked answers yet."
    else
        tallyMain.Text = string.format("%d right  /  %d wrong  /  %d%% accuracy over %d marked",
            right, wrong, math.floor(right / marked * 100 + 0.5), marked)
    end

    local autoMarked = autoRight + autoWrong
    if autoTotal == 0 then
        tallyAuto.Text = "Auto Answer: nothing auto-answered yet."
    elseif autoMarked == 0 then
        tallyAuto.Text = string.format("Auto Answer: %d auto-answered, none marked yet.", autoTotal)
    else
        tallyAuto.Text = string.format("Auto Answer: %d of %d marked answers were right (%d auto-answered in total).",
            autoRight, autoMarked, autoTotal)
    end
end

local function rebuildHistory()
    for _, row in ipairs(historyRows) do
        row:Destroy()
    end
    historyRows = {}
    historyEmpty.Visible = #history == 0

    for index, entry in ipairs(history) do
        local row = frame(historyList, 0, 0, 458, 46, C.panel)
        row.LayoutOrder = index
        round(row, 6)
        label(row, string.format("#%d   %s   %s  /  %d%%%s", entry.id, entry.time, entry.letter, entry.confidence,
            entry.auto and "  /  AUTO" or ""), 10, 3, 320, 18, 11, C.cyan, true)
        local promptLabel = label(row, entry.prompt ~= "" and entry.prompt or "(no question text detected)", 10, 22, 320, 18, 10, C.muted, false)
        promptLabel.TextTruncate = Enum.TextTruncate.AtEnd

        local rightButton = button(row, "RIGHT", 336, 10, 52, 26, nil)
        local wrongButton = button(row, "WRONG", 394, 10, 52, 26, nil)
        rightButton.TextSize = 10
        wrongButton.TextSize = 10

        local function paint()
            rightButton.BackgroundColor3 = entry.mark == true and C.green or C.panel2
            rightButton.TextColor3 = entry.mark == true and C.background or C.text
            wrongButton.BackgroundColor3 = entry.mark == false and C.red or C.panel2
            wrongButton.TextColor3 = entry.mark == false and C.background or C.text
        end
        paint()

        -- These connections die with the row when it is destroyed.
        rightButton.Activated:Connect(function()
            if entry.mark == true then entry.mark = nil else entry.mark = true end
            paint()
            updateTally()
        end)
        wrongButton.Activated:Connect(function()
            if entry.mark == false then entry.mark = nil else entry.mark = false end
            paint()
            updateTally()
        end)

        historyRows[#historyRows + 1] = row
    end
    updateTally()
end

local function addHistory(analysis)
    historyCounter = historyCounter + 1
    local entry = {
        id = historyCounter,
        time = os.date("%H:%M:%S"),
        prompt = analysis.prompt,
        letter = analysis.best.letter,
        text = analysis.best.text,
        confidence = analysis.confidence,
        mark = nil,
        auto = false
    }
    table.insert(history, 1, entry)
    while #history > CONFIG.historyLimit do
        table.remove(history)
    end
    rebuildHistory()
    return entry
end

local function exportHistory()
    if #history == 0 then
        footer.Text = "History is empty; nothing to export."
        return
    end
    local lines = {"LawyerUp history (newest first)"}
    for _, entry in ipairs(history) do
        local mark = "unmarked"
        if entry.mark == true then mark = "RIGHT" elseif entry.mark == false then mark = "WRONG" end
        lines[#lines + 1] = string.format("#%d | %s | %s | %d%% | %s%s | %s | %s", entry.id, entry.time, entry.letter,
            entry.confidence, mark, entry.auto and " | auto" or "", entry.prompt, entry.text)
    end
    local text = table.concat(lines, "\n")
    print(text)
    local copied = false
    if type(setclipboard) == "function" then
        copied = pcall(setclipboard, text)
    end
    footer.Text = copied and "History copied to the clipboard and printed to the console." or "History printed to the console."
end

connect(exportButton.Activated, function()
    exportHistory()
end)
connect(clearButton.Activated, function()
    history = {}
    lastEntry = nil
    rebuildHistory()
    footer.Text = "History cleared."
end)

-- ============================================================
-- RENDERING
-- ============================================================
local function updatePointer(best)
    marker.Visible = false
    if not state.showPointer or not best then return end

    local target = best.target or best.source
    if not target or not target.Parent or not isVisibleInTree(target) then return end

    local ok, px, py = pcall(function()
        local position, size = target.AbsolutePosition, target.AbsoluteSize
        local inset = 0
        local gui = target:FindFirstAncestorOfClass("ScreenGui")
        if gui and not gui.IgnoreGuiInset then
            inset = GuiService:GetGuiInset().Y
        end
        return position.X, position.Y + inset + math.max(0, (size.Y - 25) / 2)
    end)
    if not ok then return end

    marker.Position = UDim2.fromOffset(math.max(8, px - 91), math.max(8, py))
    marker.Visible = true
end

local function setStatus(text, textColor)
    statusBadge.Text = text
    statusBadge.TextColor3 = textColor
end

local function renderEmpty(lines)
    currentAnalysis = nil
    modeLabel.Text = "MODE: —"
    modeLabel.TextColor3 = C.amber
    lastAutoSignature = nil
    lastQuestionSig = nil
    lastEntry = nil

    answerLetter.Text = "—"
    answerText.Text = "No answer choices detected."
    scoreText.Text = "The current screen may use image-based text or a different UI layout."
    explanation.Text = "This build only reads Roblox text objects. It cannot OCR text embedded in images."
    for _, row in ipairs(choiceRows) do
        row.row.Visible = false
    end
    marker.Visible = false
    rawTextBox.Text = #lines > 0 and table.concat(lines, "\n") or "No visible text was found in PlayerGui."
    setStatus("WAITING", C.amber)
    footer.Text = "Scan complete: no answer choices detected."
end

local function renderAnalysis(analysis, lines)
    local best = analysis.best
    currentAnalysis = analysis

    modeLabel.Text = "MODE: " .. (analysis.mode or "CASE")
    modeLabel.TextColor3 = analysis.mode == "TRIAL" and C.amber or C.muted
    answerLetter.Text = best.letter
    answerText.Text = best.text
    scoreText.Text = string.format("HEURISTIC MATCH  /  %d%%  /  LEAD %d PT%s  /  NOT AN AI CERTAINTY SCORE",
        analysis.confidence, analysis.lead, analysis.lead == 1 and "" or "S")
    explanation.Text = analysis.reason

    for index, row in ipairs(choiceRows) do
        local item = analysis.ranked[index]
        if item then
            local isBest = index == 1
            row.row.Visible = true
            row.row.BackgroundColor3 = isBest and C.cyanDark or C.panel2
            row.letter.Text = item.letter
            row.text.Text = item.text
            row.text.TextColor3 = isBest and C.text or C.muted
            row.score.Text = string.format("%d pt%s", item.score, item.score == 1 and "" or "s")
            row.score.TextColor3 = isBest and C.cyan or C.muted
        else
            row.row.Visible = false
        end
    end

    local preview = {"DETECTED MODE: " .. (analysis.mode or "CASE")}
    if analysis.prompt ~= "" then
        preview[#preview + 1] = "PROMPT: " .. analysis.prompt
        preview[#preview + 1] = ""
    end
    for _, line in ipairs(lines) do
        preview[#preview + 1] = line
    end
    preview[#preview + 1] = ""
    preview[#preview + 1] = "DETECTED CHOICES"
    for _, option in ipairs(analysis.options) do
        preview[#preview + 1] = option.letter .. ") " .. option.text .. (option.letter == best.letter and "   <- best" or "")
    end
    rawTextBox.Text = table.concat(preview, "\n")

    -- A new question gets a new history entry; the same question keeps its entry.
    if analysis.questionSig ~= lastQuestionSig then
        lastQuestionSig = analysis.questionSig
        lastEntry = addHistory(analysis)
    elseif lastEntry and not lastEntry.auto and lastEntry.mark == nil
        and (lastEntry.letter ~= best.letter or lastEntry.confidence ~= analysis.confidence) then
        lastEntry.letter = best.letter
        lastEntry.text = best.text
        lastEntry.confidence = analysis.confidence
        rebuildHistory()
    end
    analysis.entry = lastEntry

    updatePointer(best)
    setStatus(analysis.mode == "TRIAL" and "TRIAL" or "RESULT", analysis.mode == "TRIAL" and C.amber or C.green)
    if not state.autoAnswer then
        footer.Text = (analysis.mode == "TRIAL" and "Trial scan complete: " or "Scan complete: ") .. "option " .. best.letter .. " is the current recommendation."
    end

    for _, hook in ipairs(hooks.onResult) do
        local ok, err = pcall(hook, analysis)
        if not ok then
            warn("[LawyerUp] onResult hook failed: " .. tostring(err))
        end
    end
end

-- ============================================================
-- SCANNING
-- ============================================================
local function runScan(force)
    if not screen.Parent then return end
    if force then cacheDirty = true end

    local entries = collectEntries()
    local texts = {}
    for index, entry in ipairs(entries) do
        texts[index] = entry.text
    end
    local textSig = table.concat(texts, "\n")

    -- Nothing changed on screen: only keep the pointer in place.
    if not force and textSig == lastTextSig then
        if currentAnalysis then updatePointer(currentAnalysis.best) end
        return
    end
    lastTextSig = textSig

    local lines, seen = {}, {}
    for _, entry in ipairs(entries) do
        if not seen[entry.text] then
            seen[entry.text] = true
            lines[#lines + 1] = entry.text
        end
    end

    local options = detectOptions(entries)
    if #options == 0 then
        renderEmpty(lines)
        return
    end

    local usedSet = {}
    for _, option in ipairs(options) do
        for _, text in ipairs(option.used) do
            usedSet[text] = true
        end
    end
    local prompt, mode = choosePrompt(lines, usedSet, entries)
    local context = buildContext(lines, usedSet, prompt)
    local analysis = rankOptions(prompt, context, options, mode)
    if not analysis then
        renderEmpty(lines)
        return
    end
    renderAnalysis(analysis, lines)
end

-- ============================================================
-- AUTO ANSWER
-- ============================================================
-- GuiButton:Activate() does not exist in Roblox, so the click is emulated by firing the
-- same signals a real mouse click would fire. This needs an executor that provides firesignal.
local function clickButton(target)
    if type(firesignal) ~= "function" then
        return false, "this executor does not provide firesignal"
    end
    local firedClick = pcall(firesignal, target.MouseButton1Click)
    local firedActivated = pcall(firesignal, target.Activated)
    if firedClick or firedActivated then return true end
    return false, "firesignal failed on the detected button"
end

local function attemptAutoAnswer()
    local analysis = currentAnalysis
    if not state.autoAnswer or not analysis then return end
    if analysis.questionSig == lastAutoSignature then return end

    local best = analysis.best
    if not analysis.reliable then
        footer.Text = "Auto Answer paused: the ranking has insufficient supporting evidence. Review the recommendation manually."
        return
    end
    if analysis.confidence < state.minConfidence or analysis.lead < state.minLead then
        footer.Text = string.format("Auto Answer waiting: %d support score and %d pt lead are below your %d%% / %d pt limits.",
            analysis.confidence, analysis.lead, state.minConfidence, state.minLead)
        return
    end

    local target = best.target
    if not target or not target:IsA("GuiButton") or not target.Parent or not isVisibleInTree(target) then
        footer.Text = "Auto Answer could not find a clickable answer button for " .. best.letter .. "."
        return
    end

    lastAutoSignature = analysis.questionSig
    local ok, reason = clickButton(target)
    if ok then
        footer.Text = "Auto Answer activated option " .. best.letter .. "."
        local entry = analysis.entry
        if entry then
            entry.auto = true
            entry.letter = best.letter
            entry.text = best.text
            entry.confidence = analysis.confidence
            rebuildHistory()
        end
    else
        footer.Text = "Auto Answer could not click: " .. tostring(reason) .. "."
    end
end

local function scanNow()
    local ok, err = pcall(function()
        runScan(true)
        attemptAutoAnswer()
    end)
    if not ok then
        setStatus("ERROR", C.red)
        footer.Text = "Scan error: " .. tostring(err)
    end
end

connect(scanButton.Activated, function()
    scanNow()
end)

-- ============================================================
-- HOTKEYS
-- ============================================================
connect(UserInputService.InputBegan, function(input, processed)
    if processed or UserInputService:GetFocusedTextBox() then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

    if input.KeyCode == CONFIG.menuKey then
        panel.Visible = not panel.Visible
    elseif input.KeyCode == CONFIG.scanKey then
        scanNow()
    elseif input.KeyCode == CONFIG.autoAnswerKey then
        setSwitch("autoAnswer", not state.autoAnswer)
    end
end)

connect(screen.Destroying, function()
    state.running = false
    if viewportConnection then
        viewportConnection:Disconnect()
        viewportConnection = nil
    end
    for _, connection in ipairs(connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(connections)
end)

-- ============================================================
-- YOUR CUSTOM FEATURES
-- ============================================================
-- Run your own code whenever a new recommendation is produced. The analysis table has:
--   analysis.prompt, analysis.options, analysis.ranked (best first), analysis.best,
--   analysis.confidence, analysis.lead, analysis.reason, analysis.questionSig
-- Each ranked item has: letter, text, score, notes, target (the clickable button, if any).
--
-- table.insert(hooks.onResult, function(analysis)
--     print("Best answer:", analysis.best.letter, analysis.confidence .. "%")
-- end)
--
-- To add your own tab:
--   1. Add its name to TAB_ORDER near the top of this file.
--   2. Build its page here:
--        local mine = createPage("My Tab")
--        label(mine, "Hello", 2, 0, 300, 24, 16, C.text, true)
--      Helpers available: make, frame, label, button, round, outline, connect, and the C palette.
--   3. The shared settings live in the `state` table.

-- ============================================================
-- START
-- ============================================================
selectTab("Dashboard")
footer.Text = "Ready. Automatic scanning is ON; Auto Answer is OFF."
print("[LawyerUp V0.3] Loaded. " .. keyName(CONFIG.menuKey) .. " toggles the menu. Trial detection enabled; Auto Answer is OFF by default.")

task.spawn(function()
    while state.running and screen.Parent do
        if state.autoScan then
            local ok, err = pcall(function()
                runScan(false)
                attemptAutoAnswer()
            end)
            if not ok then
                setStatus("ERROR", C.red)
                footer.Text = "Scan error: " .. tostring(err)
            end
        end
        task.wait(state.scanInterval)
    end
end)