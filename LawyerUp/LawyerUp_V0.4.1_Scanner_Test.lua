--!nolint UnknownGlobal
-- LawyerUp V0.4.2 | Gemini-powered case and trial answer assistant
-- Preserves the uploaded V0.2 scanner, option parser, GUI, history, settings, and extension hooks.
-- Sends detected text to a separate Cloudflare Worker; the Gemini API key remains server-side.
-- Local heuristic ranking remains available as an offline fallback.
-- Auto Answer is disabled in this recommendation-only scanner test build.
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
local HttpService = game:GetService("HttpService")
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
local TAB_ORDER = {"Dashboard", "Case Reader", "History", "Gemini AI", "Settings"}

local state = {
    autoScan = true,
    showPointer = true,
    autoAnswer = false,
    useGemini = false,
    geminiWorkerUrl = "",
    geminiToken = "",
    running = true,
    minConfidence = 85,   -- Gemini support estimate gate for Auto Answer
    scanInterval = 1.5    -- seconds between automatic scans
}

local activeRequest = nil
local runScan
local geminiCache = {}
local geminiCacheOrder = {}

local currentAnalysis = nil
local lastAutoSignature = nil
local lastTextSig, lastCaseRoot
local casePanelName = ""
local lastQuestionSig = nil
local lastEntry = nil
local history = {}
local historyCounter = 0
local hooks = {onResult = {}}

-- Worker credentials and the AI switch define which responses are still valid.
local function resetAnalysis()
    activeRequest = nil
    currentAnalysis = nil
    lastTextSig = nil
    table.clear(geminiCache)
    table.clear(geminiCacheOrder)
    if runScan then runScan(true, not state.autoScan) end
end

-- Executor HTTP bridge. The Gemini API key never enters this client script;
-- only the separate Worker URL and its access token are kept in this session.
local function requestWorker(method, path, payload)
    local requestFn = nil
    if type(request) == "function" then
        requestFn = request
    elseif type(http_request) == "function" then
        requestFn = http_request
    elseif type(syn) == "table" and type(syn.request) == "function" then
        requestFn = syn.request
    elseif type(http) == "table" and type(http.request) == "function" then
        requestFn = http.request
    end
    if not requestFn then return false, "This executor did not expose request/http_request." end
    local base = tostring(state.geminiWorkerUrl or ""):gsub("%s+", ""):gsub("/+$", "")
    if not base:match("^https://") then return false, "Enter the HTTPS URL of your LawyerUp Cloudflare Worker." end
    if type(state.geminiToken) ~= "string" or #state.geminiToken < 24 then
        return false, "Enter the LAWYERUP_TOKEN value in the Gemini AI tab."
    end
    local options = {
        Url = base .. path,
        Method = method,
        Headers = {Authorization = "Bearer " .. state.geminiToken,
            ["Content-Type"] = "application/json", Accept = "application/json"}
    }
    if payload ~= nil then
        local encodeOk, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
        if not encodeOk then return false, "Could not encode request: " .. tostring(encoded) end
        options.Body = encoded
    end
    local callOk, response = pcall(requestFn, options)
    if not callOk then return false, "HTTP request failed: " .. tostring(response), 0 end
    if type(response) ~= "table" then return false, "Executor returned an invalid HTTP response." end
    local status = tonumber(response.StatusCode or response.Status or response.status_code or response.status) or 0
    local responseBody = response.Body or response.body or ""
    if status < 200 or status >= 300 then
        local detail = "HTTP " .. tostring(status)
        if type(responseBody) == "string" and responseBody ~= "" then
            local decodeOk, decoded = pcall(function() return HttpService:JSONDecode(responseBody) end)
            if decodeOk and type(decoded) == "table" and type(decoded.error) == "string" then
                detail = decoded.error .. " (HTTP " .. tostring(status) .. ")"
            end
        end
        return false, detail, status
    end
    if type(responseBody) ~= "string" or responseBody == "" then return false, "Worker returned an empty response." end
    local decodeOk, decoded = pcall(function() return HttpService:JSONDecode(responseBody) end)
    if not decodeOk or type(decoded) ~= "table" then return false, "Worker returned invalid JSON." end
    return true, decoded
end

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
label(panel, "CASE + TRIAL ASSISTANT  /  LOCAL TEST V0.4.2", 19, 36, 430, 15, 10, C.muted, true)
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
label(answerCard, "STRONGEST DETECTED ANSWER", 13, 9, 320, 18, 10, C.muted, true)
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
label(reader, "Visible prompt, evidence and choices from the active case panel.", 3, 28, 455, 30, 11, C.muted, false).TextWrapped = true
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
label(settings, "Auto Answer is disabled in this scanner test build.", 3, 28, 455, 25, 11, C.muted, false)

local switchRefresh = {}
local switchTitles = {}
local function setSwitch(stateKey, value)
    if stateKey == "autoAnswer" then
        state.autoAnswer = false
        footer.Text = "Auto Answer is disabled in this scanner test build."
        return
    end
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
addSwitch(settings, "Auto Answer", 166, "autoAnswer", "Disabled for this scanner test build.")
addSlider(settings, 218, "Auto Answer minimum confidence", 85, 100, 1, "minConfidence", function(v)
    return string.format("%d%%", v)
end)
label(settings, "Case panel name (optional)", 8, 265, 435, 18, 12, C.text, true)
local casePanelBox = make("TextBox", settings, {
    Position = UDim2.fromOffset(8, 286), Size = UDim2.fromOffset(442, 28),
    Text = "", PlaceholderText = "Exact case or trial container name", ClearTextOnFocus = false,
    BackgroundColor3 = C.panel, TextColor3 = C.text, TextSize = 12, Font = Enum.Font.Code
})
connect(casePanelBox.FocusLost, function()
    local name = casePanelBox.Text:match("^%s*(.-)%s*$")
    if name ~= casePanelName then
        casePanelName = name
        resetAnalysis()
    end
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
-- GEMINI AI CONNECTION
-- ============================================================
local geminiPage = createPage("Gemini AI")
label(geminiPage, "Gemini reasoning connection", 2, 0, 455, 26, 18, C.text, true)
label(geminiPage, "Connect to your separate LawyerUp Cloudflare Worker.", 3, 28, 455, 24, 11, C.muted, false)
label(geminiPage, "CLOUDFLARE WORKER URL", 3, 61, 450, 16, 10, C.muted, true)
local workerUrlBox = make("TextBox", geminiPage, {
    Position = UDim2.fromOffset(3, 81), Size = UDim2.fromOffset(451, 34),
    BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderColor3 = C.muted,
    PlaceholderText = "https://your-lawyerup-worker.workers.dev", Text = state.geminiWorkerUrl,
    TextSize = 11, Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false, BorderSizePixel = 0
})
round(workerUrlBox, 6); outline(workerUrlBox)
make("UIPadding", workerUrlBox, {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 7)})
connect(workerUrlBox.FocusLost, function()
    local url = workerUrlBox.Text:gsub("%s+", "")
    if url ~= state.geminiWorkerUrl then
        state.geminiWorkerUrl = url
        state.geminiToken = ""
        resetAnalysis()
    end
end)
label(geminiPage, "WORKER ACCESS TOKEN  /  LAWYERUP_TOKEN", 3, 127, 450, 16, 10, C.muted, true)
local tokenBox = make("TextBox", geminiPage, {
    Position = UDim2.fromOffset(3, 147), Size = UDim2.fromOffset(365, 34),
    BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderColor3 = C.muted,
    PlaceholderText = "Paste your Worker token here", Text = "", TextSize = 11,
    Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false, BorderSizePixel = 0, TextTransparency = 1
})
round(tokenBox, 6); outline(tokenBox)
make("UIPadding", tokenBox, {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 7)})
connect(tokenBox.FocusLost, function()
    if tokenBox.Text ~= "" and tokenBox.Text ~= state.geminiToken then
        state.geminiToken = tokenBox.Text
        resetAnalysis()
    end
    tokenBox.Text = ""
end)
local tokenVisible = false
local showToken = button(geminiPage, "SHOW", 375, 147, 79, 34, nil)
connect(showToken.Activated, function()
    tokenVisible = not tokenVisible
    tokenBox.TextTransparency = tokenVisible and 0 or 1
    showToken.Text = tokenVisible and "HIDE" or "SHOW"
end)
local geminiStateLabel = label(geminiPage, "AI ANALYSIS: OFF  /  LOCAL TEST", 3, 190, 450, 20, 10, C.amber, true)
local testGeminiButton = button(geminiPage, "TEST GEMINI CONNECTION", 3, 218, 205, 35, nil)
testGeminiButton.BackgroundColor3 = C.cyanDark
testGeminiButton.TextColor3 = C.cyan
connect(testGeminiButton.Activated, function()
    if not state.geminiWorkerUrl:match("^https://") or #state.geminiToken < 24 then
        geminiStateLabel.Text = "Add the Worker URL and token first."
        geminiStateLabel.TextColor3 = C.amber
        return
    end
    geminiStateLabel.Text = "TESTING WORKER CONNECTION..."
    geminiStateLabel.TextColor3 = C.amber
    task.spawn(function()
        local ok, response = requestWorker("GET", "/health")
        if ok and response.ok == true and response.provider == "gemini" then
            if response.apiKeyConfigured ~= true then
                geminiStateLabel.Text = "WORKER REACHABLE  /  GEMINI API KEY MISSING"
                geminiStateLabel.TextColor3 = C.amber
                footer.Text = "Set GEMINI_API_KEY in the Worker secrets, then test again."
                return
            end
            geminiStateLabel.Text = "CONNECTED  /  " .. tostring(response.model or "Gemini")
            geminiStateLabel.TextColor3 = C.green
            footer.Text = "Gemini Worker connection successful. New questions will use AI reasoning."
        else
            local detail = ok and "Worker responded but did not identify as Gemini." or tostring(response)
            geminiStateLabel.Text = "CONNECTION FAILED  /  " .. detail:sub(1, 55)
            geminiStateLabel.TextColor3 = C.red
        end
    end)
end)
local toggleGeminiButton = button(geminiPage, "TURN AI ANALYSIS ON", 220, 218, 234, 35, nil)
connect(toggleGeminiButton.Activated, function()
    state.useGemini = not state.useGemini
    toggleGeminiButton.Text = state.useGemini and "TURN AI ANALYSIS OFF" or "TURN AI ANALYSIS ON"
    geminiStateLabel.Text = state.useGemini and "AI ANALYSIS: ON" or "AI ANALYSIS: OFF"
    geminiStateLabel.TextColor3 = state.useGemini and C.green or C.muted
    resetAnalysis()
end)
local geminiNote = label(geminiPage,
    "Your Gemini API key stays inside Cloudflare Worker secrets. This script keeps only the Worker URL and separate access token for this session. A request is sent only when a new question is detected; Auto Answer is disabled in this test build.",
    3, 267, 450, 74, 11, C.muted, false)
geminiNote.TextWrapped = true
geminiNote.TextYAlignment = Enum.TextYAlignment.Top
local privacyNote = label(geminiPage,
    "Free-tier note: Google may use submitted prompts to improve its products. Only send game scenario text; do not send private or confidential information.",
    3, 351, 450, 54, 10, C.amber, false)
privacyNote.TextWrapped = true
privacyNote.TextYAlignment = Enum.TextYAlignment.Top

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
    return object:IsA("TextLabel") or object:IsA("TextButton")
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

local defaultCaseNames = {
    case = true, casegui = true, casepanel = true, caseframe = true, caseui = true, casescreen = true,
    trial = true, trialgui = true, trialpanel = true, trialframe = true, trialui = true, trialscreen = true
}

local function caseRoot(object)
    local parent = object.Parent
    while parent and parent ~= playerGui do
        if parent:IsA("ScreenGui") or parent:IsA("Frame") or parent:IsA("ScrollingFrame") or parent:IsA("CanvasGroup") then
            local name = parent.Name
            if casePanelName ~= "" and name == casePanelName then return parent end
            if casePanelName == "" and defaultCaseNames[name:lower()] then return parent end
        end
        parent = parent.Parent
    end
end

-- Collect the old named roots AND their enclosing screen. The screen fallback
-- is only accepted later when the two-page case layout is recognized.
local function collectEntries()
    if cacheDirty then rebuildTextCache() end
    local groups, screens = {}, {}
    local function insert(map, root, entry)
        if not root then return end
        map[root] = map[root] or {}
        table.insert(map[root], entry)
    end
    for _, object in ipairs(textObjects) do
        if object.Parent and isVisibleInTree(object) then
            local value = safeObjectText(object)
            local position, size = object.AbsolutePosition, object.AbsoluteSize
            if value ~= "" and size.X > 0 and size.Y > 0 then
                local entry = {object = object, text = value, x = position.X,
                    y = position.Y, w = size.X, h = size.Y}
                local root = caseRoot(object)
                insert(groups, root, entry)
                if casePanelName == "" then
                    insert(screens, object:FindFirstAncestorOfClass("ScreenGui"), entry)
                end
            end
        end
    end
    return groups, screens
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

local function detectOptions(entries, root)
    -- Group text entries by their nearest three ancestors so answer rows can be found cheaply.
    local groups = {}
    for _, entry in ipairs(entries) do
        local cursor = entry.object.Parent
        local level = 0
        while cursor and cursor ~= root.Parent and level < 3 do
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
                while cursor and cursor ~= root.Parent and level < 3 do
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

-- Detect the two-page layout by visible content, not a guessed instance name.
-- Restrict answer parsing to the question column. Evidence A/B/C is never
-- passed to the option parser for this layout.
local function splitCaseLayout(entries)
    local facts, evidence, turns = nil, nil, {}
    local function normalized(text)
        return cleanText(text:gsub("<[^>]+>", "")):lower()
    end
    for _, entry in ipairs(entries) do
        local lower = normalized(entry.text)
        if lower == "statement of facts" then facts = entry end
        if lower == "evidence on file" then evidence = entry end
        if lower:find("your turn", 1, true) then turns[#turns + 1] = entry end
    end
    local left = facts or evidence
    if not left then return nil, false end
    local right, notes, turn, firstChoice = {}, {}, nil, nil
    local leftEdge = left.x + math.max(24, left.w * 0.25)
    for _, entry in ipairs(entries) do
        if entry.x > leftEdge then
            right[#right + 1] = entry
            local letter = parseBadge(entry.text) or parseMarked(entry.text)
            if letter == "A" and (not firstChoice or entry.y < firstChoice.y) then
                firstChoice = entry
            end
        end
    end
    for _, entry in ipairs(turns) do
        if entry.x > leftEdge and (not firstChoice or entry.y < firstChoice.y) then
            if not turn or entry.y > turn.y then turn = entry end
        end
    end
    local anchor = turn or firstChoice
    local candidates = {}
    local starters = {"what", "which", "who", "when", "where", "why", "how",
        "should", "does", "did", "is", "can", "would", "ask", "choose", "select",
        "identify", "determine", "establish", "explain", "decide", "pick"}
    for _, entry in ipairs(right) do
        local lower = normalized(entry.text)
        local first = lower:match("^(%a+)")
        local cue = false
        for _, word in ipairs(starters) do
            if first == word then cue = true break end
        end
        local question = lower:find("?", 1, true) ~= nil
        local before = not anchor or entry.y + entry.h * 0.5 <= anchor.y + math.max(8, anchor.h * 0.25)
        local sameColumn = not anchor or math.abs(entry.x - anchor.x) <= math.max(100, entry.w, anchor.w)
        if #lower >= 12 and not parseBadge(entry.text) and not parseMarked(entry.text)
            and (question or cue) and before and sameColumn then
            local score = (question and 60 or 0) + (cue and 35 or 0)
            if anchor then
                score = score + 25 - math.min(25, math.abs(anchor.y-entry.y-entry.h) / math.max(1, anchor.h * 3))
            end
            candidates[#candidates + 1] = {entry = entry, score = score}
        end
    end
    table.sort(candidates, function(a,b)
        if a.score == b.score then return a.entry.y < b.entry.y end
        return a.score > b.score
    end)
    notes[#notes + 1] = "Question-column text objects: " .. #right
    notes[#notes + 1] = "Question anchor: " .. (turn and "Your turn" or firstChoice and "Option A" or "not found")
    notes[#notes + 1] = "Question candidates: " .. #candidates
    for i = 1, math.min(5,#candidates) do
        notes[#notes + 1] = string.format("Candidate %d: %s (%.0f)", i, candidates[i].entry.text, candidates[i].score)
    end
    local best = candidates[1]
    local second = candidates[2]
    if not best or (second and best.entry.text ~= second.entry.text and best.score-second.score < 8) then
        if best then notes[#notes + 1] = "Question candidates ambiguous; no guess made." end
        if anchor then
            local nearby = {}
            for _, entry in ipairs(right) do
                if entry.y < anchor.y and #entry.text >= 4 then nearby[#nearby+1] = entry end
            end
            table.sort(nearby,function(a,b) return a.y>b.y end)
            for i=1,math.min(8,#nearby) do notes[#notes+1]="Before anchor: "..nearby[i].text:sub(1,160) end
        end
        return nil, true, notes
    end
    local prompt = best.entry
    local boundary = (left.x + prompt.x) / 2
    local choices, context = {}, {}
    for _, entry in ipairs(entries) do
        if entry.x < boundary then
            context[#context + 1] = entry
        elseif entry ~= prompt and entry.y >= prompt.y + math.max(1, prompt.h * 0.5) then
            choices[#choices + 1] = entry
        end
    end
    return {prompt = prompt, choices = choices, context = context}, true, notes
end

-- Handles badges and their text even when they are not close in the object tree.
local function detectLayoutOptions(layout, root)
    local entries = layout.choices
    local byLetter = {}
    local function offer(letter, body, badge, bodyEntry, quality)
        if letter ~= "A" and letter ~= "B" and letter ~= "C" then return end
        if #body < 2 then return end
        local current = byLetter[letter]
        if current and current.quality >= quality then return end
        byLetter[letter] = {letter = letter, text = body,
            source = bodyEntry.object, target = nearestButton(bodyEntry.object) or nearestButton(badge.object),
            used = {badge.text, bodyEntry.text}, y = badge.y + badge.h/2,
            x = badge.x, h = badge.h, quality = quality}
    end
    for _, entry in ipairs(entries) do
        local letter, body = parseMarked(entry.text)
        if not letter and nearestButton(entry.object) then
            letter, body = entry.text:match("^([A-F])%s+(.+)$")
        end
        if letter then offer(letter, body, entry, entry, 1000) end
        local badge = parseBadge(entry.text)
        if badge then
            local cy = entry.y + entry.h/2
            for _, other in ipairs(entries) do
                local otherCy = other.y + other.h/2
                local dy = math.abs(otherCy - cy)
                local dx = other.x - entry.x
                if other ~= entry and dx > 0 and dx <= math.max(180, entry.w * 5)
                    and dy <= math.max(12, entry.h * 0.6)
                    and not parseBadge(other.text) and not parseMarked(other.text)
                    and #other.text >= 3 then
                    offer(badge, other.text, entry, other, 100 - dy - dx * 0.04)
                end
            end
        end
    end
    local a, b, c = byLetter.A, byLetter.B, byLetter.C
    if a and b and c and a.y < b.y and b.y < c.y
        and math.abs(a.x-b.x) <= math.max(35, a.h)
        and math.abs(a.x-c.x) <= math.max(35, a.h) then
        return {a, b, c}
    end
    local old = detectOptions(entries, root)
    if #old == 3 and old[1].letter == "A" and old[2].letter == "B" and old[3].letter == "C" then
        return old
    end
    return {}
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

local function choosePrompt(lines, usedSet)
    for _, line in ipairs(lines) do
        local lower = string.lower(line)
        if not usedSet[line] and (lower:match("^ask%s") or lower:match("^question%s") or lower:match("^interview%s")) then
            return line
        end
    end

    local best = ""
    for _, line in ipairs(lines) do
        if not usedSet[line] and line:find("?", 1, true) and #line > #best then
            best = line
        end
    end
    return best
end

-- Case text used for scoring excludes the prompt and the answer rows themselves, so a
-- longer answer is not rewarded just for sharing words with its own text.
local function buildContext(lines, usedSet, prompt)
    local parts = {}
    for _, line in ipairs(lines) do
        if not usedSet[line] and line ~= prompt then
            parts[#parts + 1] = line
        end
    end
    return table.concat(parts, "\n")
end

local function plural(count)
    return count == 1 and "" or "s"
end

local function rankOptions(prompt, context, options)
    local promptWords = tokenSet(prompt)
    local contextWords = tokenSet(context)
    local promptLower = string.lower(prompt)
    local ranked = {}
    local firstFacts = containsAny(promptLower, {"establish", "find out", "clarify", "confirm"})
        and containsAny(promptLower, {"first", "initial", "begin"})

    local pickupPrompt = promptLower:find("pickup", 1, true) or promptLower:find("pick up", 1, true)
    local conditionPrompt = containsAny(promptLower, {"condition", "damage", "damaged", "broken"})
    local promisePrompt = containsAny(promptLower, {"promise", "promised", "advertised", "listing"})

    for _, option in ipairs(options) do
        local optionLower = string.lower(option.text)
        local score, notes = 0, {}
        local promptHits, contextHits = 0, 0

        for word in pairs(tokenSet(option.text)) do
            if promptWords[word] then promptHits = promptHits + 1 end
            if contextWords[word] then contextHits = contextHits + 1 end
        end
        if promptHits > 0 then
            score = score + promptHits * 3
            notes[#notes + 1] = string.format("shares %d key word%s with the question (+%d)", promptHits, plural(promptHits), promptHits * 3)
        end
        if contextHits > 0 then
            score = score + contextHits
            notes[#notes + 1] = string.format("shares %d key word%s with the case text (+%d)", contextHits, plural(contextHits), contextHits)
        end

        if firstFacts then
            if containsAny(optionLower, {"which ", "what ", "when ", "where ", "who ", "how did "}) then
                score = score + 5
                notes[#notes + 1] = "establishes basic case facts (+5)"
            end
            if containsAny(optionLower, {"last saw", "last seen", "missing", "happened", "took place"}) then
                score = score + 5
                notes[#notes + 1] = "clarifies the incident or timeline (+5)"
            end
        end

        -- Domain hints for common evidence/interview wording.
        if pickupPrompt then
            if containsAny(optionLower, {"collect", "collected", "picked up", "pickup", "when you got", "at collection"}) then
                score = score + 6
                notes[#notes + 1] = "matches the pickup wording (+6)"
            end
            if containsAny(optionLower, {"see", "inside", "inspect", "look", "open", "view", "check"}) then
                score = score + 2
                notes[#notes + 1] = "mentions seeing or inspecting the item (+2)"
            end
        end
        if conditionPrompt then
            if containsAny(optionLower, {"condition", "damage", "damaged", "broken", "working", "resist"}) then
                score = score + 4
                notes[#notes + 1] = "matches the condition or damage wording (+4)"
            end
        end
        if promisePrompt then
            if containsAny(optionLower, {"listing", "advertised", "promise", "promised", "seller", "said", "claimed"}) then
                score = score + 4
                notes[#notes + 1] = "matches the listing or promise wording (+4)"
            end
        end

        ranked[#ranked + 1] = {
            letter = option.letter,
            text = option.text,
            target = option.target,
            source = option.source,
            score = score,
            notes = notes
        }
    end

    table.sort(ranked, function(a, b)
        if a.score == b.score then return a.letter < b.letter end
        return a.score > b.score
    end)

    local best, second = ranked[1], ranked[2]
    if not best then return nil end

    local lead = best.score - (second and second.score or 0)
    local confidence = math.floor(math.clamp(45 + best.score * 4 + lead * 3, 25, 94) + 0.5)

    local reason
    if #best.notes == 0 then
        reason = "No wording in this choice matched the question or case text, so treat it as a guess."
    else
        reason = "This choice " .. table.concat(best.notes, "; ", 1, math.min(#best.notes, 3)) .. "."
    end
    reason = reason .. string.format("  Lead over the next choice: %d pt%s.", lead, plural(lead))

    local signature = {prompt}
    for _, option in ipairs(options) do
        signature[#signature + 1] = option.letter .. ":" .. option.text
    end

    return {
        prompt = prompt,
        options = options,
        ranked = ranked,
        best = best,
        lead = lead,
        confidence = confidence,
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

local function renderEmpty(lines, message)
    activeRequest = nil
    currentAnalysis = nil
    lastAutoSignature = nil
    lastQuestionSig = nil
    lastEntry = nil

    answerLetter.Text = "—"
    answerText.Text = message or "No answer choices detected."
    scoreText.Text = "The current screen may use image-based text or a different UI layout."
    explanation.Text = "Open Case Reader for scan diagnostics. Image-only text is not readable by this build."
    for _, row in ipairs(choiceRows) do
        row.row.Visible = false
    end
    marker.Visible = false
    rawTextBox.Text = #lines > 0 and table.concat(lines, "\n") or "No active case panel selected."
    setStatus("WAITING", C.amber)
    footer.Text = message or "Scan complete: no answer choices detected."
end

local function renderAnalysis(analysis, lines)
    local best = analysis.best
    currentAnalysis = analysis

    answerLetter.Text = best.letter
    answerText.Text = best.text
    if analysis.ai then
        scoreText.Text = string.format("GEMINI AI SUPPORT ESTIMATE  /  %d%%  /  %s",
            analysis.confidence, analysis.reliable and "STRONG SUPPORT" or "MANUAL REVIEW")
    else
        scoreText.Text = string.format("LOCAL HEURISTIC  /  SCORE %d  /  LEAD %d PT%s",
            analysis.best.score, analysis.lead, analysis.lead == 1 and "" or "S")
    end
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
            row.score.Text = analysis.ai and (isBest and "AI PICK" or "ALT")
                or string.format("%d pt%s", item.score, item.score == 1 and "" or "s")
            row.score.TextColor3 = isBest and C.cyan or C.muted
        else
            row.row.Visible = false
        end
    end

    local preview = {}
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
    setStatus(analysis.ai and "GEMINI AI" or (analysis.lead <= 1 and "UNCERTAIN" or "LOCAL"), analysis.ai and C.green or (analysis.lead <= 1 and C.amber or C.muted))
    if not state.autoAnswer then
        footer.Text = "Scan complete: option " .. best.letter .. " is the current recommendation."
    end

    for _, hook in ipairs(hooks.onResult) do
        local ok, err = pcall(hook, analysis)
        if not ok then
            warn("[LawyerUp] onResult hook failed: " .. tostring(err))
        end
    end
end

-- ============================================================
-- GEMINI ANALYSIS
-- ============================================================
local function scheduleGeminiAnalysis(analysis, lines, context, force)
    if not state.useGemini then return end
    if state.geminiWorkerUrl == "" or #state.geminiToken < 24 then
        geminiStateLabel.Text = "AI ANALYSIS: ON  /  WORKER NOT CONFIGURED"
        geminiStateLabel.TextColor3 = C.amber
        return
    end

    local signature = analysis.aiSignature or analysis.questionSig
    local cached = geminiCache[signature]
    if not activeRequest or activeRequest.signature ~= signature then
        activeRequest = {signature = signature, attempts = 0}
    end
    local requestState = activeRequest
    if requestState.pending then return end
    if not cached and not force and requestState.attempts > 0
        and (not requestState.retryAt or os.clock() < requestState.retryAt) then return end
    if not cached then
        if force then requestState.attempts = 0 end
        requestState.attempts = requestState.attempts + 1
        requestState.pending = true
        requestState.retryAt = nil
        geminiStateLabel.Text = "AI ANALYSIS: REQUESTING GEMINI..."
        geminiStateLabel.TextColor3 = C.amber
        footer.Text = "Gemini is evaluating the case facts and every detected answer choice."
    end

    local function applyResult(result)
        local selected = nil
        for _, option in ipairs(analysis.options) do
            if option.letter == tostring(result.bestLetter or ""):upper() then
                selected = option
                break
            end
        end
        if not selected then return false, "Gemini returned a choice that is not on this screen." end
        local ordered = {selected}
        for _, item in ipairs(analysis.ranked) do
            if item.letter ~= selected.letter then ordered[#ordered + 1] = item end
        end
        analysis.ranked = ordered
        analysis.best = selected
        analysis.ai = true
        analysis.confidence = math.clamp(tonumber(result.confidence) or 0, 0, 100)
        analysis.aiEvidence = type(result.supportingFacts) == "table" and result.supportingFacts or {}
        analysis.aiUncertainty = tostring(result.uncertainty or "")
        analysis.reliable = result.needsManualReview ~= true and analysis.confidence >= 85 and #analysis.aiEvidence > 0
        local parts = {"Gemini: " .. tostring(result.rationale or "No rationale returned.")}
        if #analysis.aiEvidence > 0 then parts[#parts + 1] = "Scenario support: " .. table.concat(analysis.aiEvidence, "; ") end
        if analysis.aiUncertainty ~= "" then parts[#parts + 1] = "Uncertainty: " .. analysis.aiUncertainty end
        analysis.reason = table.concat(parts, "  ")
        return true
    end

    if cached then
        local applied, applyError = applyResult(cached)
        if applied and currentAnalysis == analysis then
            renderAnalysis(analysis, lines)
        elseif not applied then
            geminiStateLabel.Text = "AI RESULT INVALID  /  " .. tostring(applyError):sub(1, 55)
        end
        return
    end

    task.spawn(function()
        local promptLower = string.lower(analysis.prompt or "")
        local joined = promptLower .. " " .. string.lower(context or "")
        local mode = (joined:find("trial", 1, true) or joined:find("judge", 1, true)
            or joined:find("courtroom", 1, true) or joined:find("plaintiff", 1, true)) and "TRIAL" or "CASE"
        local payloadOptions = {}
        for _, option in ipairs(analysis.options) do
            payloadOptions[#payloadOptions + 1] = {letter = option.letter, text = option.text}
        end
        local ok, response, status = requestWorker("POST", "/analyze", {
            mode = mode, prompt = analysis.prompt or "", context = context or "", options = payloadOptions
        })
        if requestState ~= activeRequest or not state.useGemini or not state.running then return end
        requestState.pending = false
        -- A manual scan may have rebuilt the same question while the request was pending.
        analysis = currentAnalysis
        if not analysis or analysis.aiSignature ~= signature then return end
        if not ok then
            local transient = status == 0 or status == 408 or status == 429 or (status and status >= 500)
            if transient and requestState.attempts < 3 then
                local delay = status == 429 and 60 or 5 * requestState.attempts
                requestState.retryAt = os.clock() + delay
            end
            setStatus("AI ERROR", C.red)
            footer.Text = "Gemini unavailable: " .. tostring(response):sub(1, 140) .. "  Local fallback remains visible."
            geminiStateLabel.Text = "AI REQUEST FAILED  /  " .. tostring(response):sub(1, 65)
            geminiStateLabel.TextColor3 = C.red
            return
        end
        if response.ok ~= true or type(response.result) ~= "table" then
            geminiStateLabel.Text = "AI RESPONSE INVALID  /  TRY AGAIN"
            geminiStateLabel.TextColor3 = C.red
            return
        end
        geminiCache[signature] = response.result
        geminiCacheOrder[#geminiCacheOrder + 1] = signature
        if #geminiCacheOrder > 8 then
            local expired = table.remove(geminiCacheOrder, 1)
            geminiCache[expired] = nil
        end
        local applied, applyError = applyResult(response.result)
        if not applied then
            geminiStateLabel.Text = "AI RESULT INVALID  /  " .. tostring(applyError):sub(1, 55)
            geminiStateLabel.TextColor3 = C.red
            return
        end
        if currentAnalysis == analysis then
            geminiStateLabel.Text = "GEMINI READY  /  " .. tostring(response.model or "Gemini")
            geminiStateLabel.TextColor3 = C.green
            renderAnalysis(analysis, lines)
            if not analysis.reliable then
                footer.Text = "Gemini recommends " .. analysis.best.letter .. " but marks this scenario for manual review."
            else
                footer.Text = "Gemini recommends option " .. analysis.best.letter .. " (" .. analysis.confidence .. "% support estimate)."
            end
        end
    end)
end

-- ============================================================
-- SCANNING
-- ============================================================
runScan = function(force, localOnly)
    if not screen.Parent then return end
    if force then cacheDirty = true end

    local rebuilt = cacheDirty
    local root, entries, options, selectedPrompt
    local named, screens = collectEntries()
    local diagnostics, recognized, promptFound = {}, false, false
    local candidates = casePanelName ~= "" and named or screens
    for candidate, group in pairs(candidates) do
        local layout, looksLikeCase, layoutNotes = splitCaseLayout(group)
        if looksLikeCase then
            recognized = true
            diagnostics[#diagnostics + 1] = "Case container: " .. candidate.Name
            for _, note in ipairs(layoutNotes or {}) do diagnostics[#diagnostics + 1] = note end
            if layout then
                promptFound = true
                diagnostics[#diagnostics + 1] = "Question: " .. layout.prompt.text
                diagnostics[#diagnostics + 1] = "Question-column text objects: " .. #layout.choices
                local choices = detectLayoutOptions(layout, candidate)
                if #choices == 3 then
                    if root then
                        lastTextSig = nil
                        renderEmpty(diagnostics, "Multiple case panels matched. Select one in Settings.")
                        return
                    end
                    root, options, selectedPrompt = candidate, choices, layout.prompt.text
                    entries = {}
                    for _, entry in ipairs(layout.context) do entries[#entries + 1] = entry end
                    entries[#entries + 1] = layout.prompt
                    for _, entry in ipairs(layout.choices) do entries[#entries + 1] = entry end
                end
            else
                diagnostics[#diagnostics + 1] = "Facts/evidence found, but no question identified."
            end
        end
    end
    -- Retain V0.4's named-panel behavior for other layouts only. Never mix the
    -- evidence labels into options when the two-page format was recognized.
    if not root and not recognized then
        for candidate, group in pairs(named) do
            local choices = detectOptions(group, candidate)
            if #choices >= 2 then
                if root then
                    lastTextSig = nil
                    renderEmpty({}, "Multiple case panels are visible. Select one by name in Settings.")
                    return
                end
                root, entries, options = candidate, group, choices
            end
        end
    end
    if not root then
        lastTextSig = nil
        local screenCount, textCount = 0, 0
        for _, group in pairs(candidates) do
            screenCount = screenCount + 1
            textCount = textCount + #group
        end
        diagnostics[#diagnostics + 1] = string.format("Visible text objects: %d across %d candidate containers", textCount, screenCount)
        renderEmpty(diagnostics, recognized and (promptFound and "Question found, but A/B/C could not be verified. See Case Reader." or "Case found, but question not verified. See Case Reader.")
            or "Case layout not found. See Case Reader for scan diagnostics.")
        return
    end
    sortByPosition(entries)
    local texts = {}
    for index, entry in ipairs(entries) do
        texts[index] = entry.text
    end
    local textSig = table.concat(texts, "\n")

    -- Nothing changed on screen: only keep the pointer in place.
    local retryDue = activeRequest and activeRequest.retryAt and os.clock() >= activeRequest.retryAt
    if not force and not rebuilt and not retryDue and root == lastCaseRoot and textSig == lastTextSig then
        if currentAnalysis then updatePointer(currentAnalysis.best) end
        return
    end
    lastTextSig, lastCaseRoot = textSig, root

    local lines, seen = {}, {}
    for _, entry in ipairs(entries) do
        if not seen[entry.text] then
            seen[entry.text] = true
            lines[#lines + 1] = entry.text
        end
    end

    local usedSet = {}
    for _, option in ipairs(options) do
        for _, text in ipairs(option.used) do
            usedSet[text] = true
        end
    end
    local prompt = selectedPrompt or choosePrompt(lines, usedSet)
    if prompt == "" then
        lastTextSig = nil
        renderEmpty(lines, "Question not verified. See Case Reader.")
        return
    end
    local context = buildContext(lines, usedSet, prompt)
    local analysis = rankOptions(prompt, context, options)
    if not analysis then
        renderEmpty(lines)
        return
    end
    -- Include the surrounding case facts in the cache identity. The same prompt and
    -- answer choices can require a different answer when the case record changes.
    analysis.aiSignature = analysis.questionSig .. "|CONTEXT|" .. tostring(context or "")
    renderAnalysis(analysis, lines)
    if not localOnly then scheduleGeminiAnalysis(analysis, lines, context, force) end
    if localOnly then lastTextSig = nil end
end

-- ============================================================
-- AUTO ANSWER
-- ============================================================
-- Recommendation-only scanner build: no synthetic clicks.
local function attemptAutoAnswer()
    return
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
footer.Text = "Ready. Automatic scanning is ON; Auto Answer is disabled."
print("[LawyerUp V0.4.2] Loaded. " .. keyName(CONFIG.menuKey) .. " toggles the menu. Local mode by default; Auto Answer is disabled in this test build.")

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
