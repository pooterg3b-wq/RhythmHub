-- LawyerUp V0.1 | Experimental case-answer assistant
-- Reads visible TextLabel/TextButton/TextBox content under PlayerGui.
-- It does not OCR text baked into images or make server-side requests.
-- Recommendation scoring is a lightweight heuristic and must be verified in-game.
-- Auto Answer is OFF by default and only activates a detected GuiButton.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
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
label(panel, "CASE ANSWER ASSISTANT  /  EXPERIMENTAL V0.1", 19, 36, 390, 15, 10, C.muted, true)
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
connect(UserInputService.InputChanged, function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)
connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local state = {
    autoScan = true,
    showPointer = true,
    autoAnswer = false,
    running = true
}
local currentResult = nil
local lastAutoSignature = nil
local lastScanText = ""

local nav = frame(panel, 14, 68, 154, 350, C.sidebar)
round(nav, 7)
local content = frame(panel, 178, 68, 498, 350, C.sidebar)
round(content, 7)
local footer = label(panel, "Waiting for the first scan.", 17, 429, 655, 26, 11, C.muted)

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

for index, name in ipairs({"Dashboard", "Case Reader", "Settings"}) do
    local tabName = name
    local tab = button(nav, string.format("%02d   %s", index, tabName), 8, 9 + (index - 1) * 43, 138, 35, function()
        selectTab(tabName)
    end)
    tab.TextXAlignment = Enum.TextXAlignment.Left
    make("UIPadding", tab, {PaddingLeft = UDim.new(0, 10)})
    tabButtons[tabName] = tab
end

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
local scoreText = label(answerCard, "No result yet", 13, 83, 430, 19, 10, C.muted, false)

local explanationCard = frame(home, 2, 198, 458, 63, C.panel)
round(explanationCard, 7)
label(explanationCard, "WHY THIS CHOICE", 12, 7, 300, 16, 9, C.muted, true)
local explanation = label(explanationCard, "A short explanation will appear after a scan.", 12, 24, 432, 32, 11, C.text, false)
explanation.TextWrapped = true

local scanButton = button(home, "SCAN CURRENT CASE", 2, 275, 220, 36, nil)
scanButton.BackgroundColor3 = C.cyanDark
scanButton.TextColor3 = C.cyan

local reader = createPage("Case Reader")
label(reader, "Detected case text", 2, 0, 450, 26, 18, C.text, true)
label(reader, "This is the text the scanner can currently see in PlayerGui.", 3, 28, 455, 30, 11, C.muted, false).TextWrapped = true
local rawTextBox = make("TextLabel", reader, {
    Position = UDim2.fromOffset(2, 66),
    Size = UDim2.fromOffset(456, 245),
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

local settings = createPage("Settings")
label(settings, "Assistant settings", 2, 0, 450, 26, 18, C.text, true)
label(settings, "Auto Answer stays OFF until you enable it.", 3, 28, 455, 25, 11, C.muted, false)

local switchRows = {}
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
    connect(toggle.Activated, function()
        state[stateKey] = not state[stateKey]
        refresh()
        if stateKey == "autoAnswer" and state.autoAnswer then
            -- The next scan performs the selection after a fresh result is available.
            lastAutoSignature = nil
        end
        footer.Text = textValue .. (state[stateKey] and " enabled." or " disabled.")
    end)
    switchRows[stateKey] = refresh
    refresh()
end

addSwitch(settings, "Automatic scanning", 66, "autoScan", "Check visible game text every two seconds.")
addSwitch(settings, "Best-answer pointer", 116, "showPointer", "Place a small marker beside the recommended choice.")
addSwitch(settings, "Auto Answer", 166, "autoAnswer", "Select a detected clickable answer. OFF by default.")
local note = label(settings, "Reader limitation: text inside images, textures, or rendered video cannot be read by this UI-text scanner.", 3, 224, 450, 54, 11, C.amber, false)
note.TextWrapped = true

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

local function parseOptionText(value)
    local text = cleanText(value)
    local letter, body

    letter, body = text:match("^%s*%(([A-F])%)%s*(.+)$")
    if not letter then letter, body = text:match("^%s*([A-F])%)%s*(.+)$") end
    if not letter then letter, body = text:match("^%s*([A-F])%.%s*(.+)$") end
    if not letter then letter, body = text:match("^%s*([A-F])%:%s*(.+)$") end
    if not letter then letter, body = text:match("^%s*([A-F])%-%s*(.+)$") end
    if not letter then letter, body = text:match("^%s*([A-F])%s+(.+)$") end

    if letter and body and #body >= 4 then
        return letter, cleanText(body)
    end
    return nil, nil
end

local function collectContainerText(container)
    local parts = {}
    local ownText = safeObjectText(container)
    if ownText ~= "" then table.insert(parts, ownText) end

    for _, child in ipairs(container:GetDescendants()) do
        if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
            local value = safeObjectText(child)
            if value ~= "" then table.insert(parts, value) end
        end
    end
    return table.concat(parts, " ")
end

local function collectVisibleText()
    local lines = {}
    local seen = {}
    local nodes = {}

    for _, object in ipairs(playerGui:GetDescendants()) do
        if object ~= screen and not object:IsDescendantOf(screen)
            and (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox"))
            and isVisibleInTree(object) then
            local value = safeObjectText(object)
            if value ~= "" and not seen[value] then
                seen[value] = true
                table.insert(lines, value)
                table.insert(nodes, {text = value, object = object})
            end
        end
    end
    return lines, nodes
end

local function collectOptions()
    local found = {}

    local function remember(letter, body, target, source)
        if not letter or not body then return end
        local previous = found[letter]
        if not previous or (not previous.target and target) or #body > #previous.text then
            found[letter] = {
                letter = letter,
                text = body,
                target = target or (previous and previous.target),
                source = source or (previous and previous.source)
            }
        end
    end

    for _, object in ipairs(playerGui:GetDescendants()) do
        if object ~= screen and not object:IsDescendantOf(screen) and isVisibleInTree(object) then
            if object:IsA("GuiButton") then
                local combined = collectContainerText(object)
                local letter, body = parseOptionText(combined)
                remember(letter, body, object, object)
            end

            if object:IsA("TextLabel") or object:IsA("TextButton") then
                local value = safeObjectText(object)
                local letter, body = parseOptionText(value)
                if letter then
                    remember(letter, body, nearestButton(object), object)
                end
            end

            -- Many quiz layouts use a Frame containing a letter badge and a separate text label.
            if object:IsA("Frame") then
                local combined = collectContainerText(object)
                local letter, body = parseOptionText(combined)
                if letter then
                    remember(letter, body, nearestButton(object), object)
                end
            end
        end
    end

    local options = {}
    for _, option in pairs(found) do
        table.insert(options, option)
    end
    table.sort(options, function(a, b) return a.letter < b.letter end)
    return options
end

local STOP_WORDS = {
    a=true, an=true, ["and"]=true, are=true, as=true, at=true, be=true, been=true,
    but=true, by=true, could=true, did=true, do=true, does=true, for=true,
    from=true, had=true, has=true, have=true, he=true, her=true, him=true,
    his=true, how=true, i=true, in=true, into=true, is=true, it=true, its=true,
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
    for word in string.lower(value):gmatch("[%a%d]+") do
        word = stem(word)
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

local function choosePrompt(lines, options)
    local optionTexts = {}
    for _, option in ipairs(options) do
        optionTexts[option.text] = true
    end

    for _, line in ipairs(lines) do
        local lower = string.lower(line)
        if not optionTexts[line] and (lower:match("^ask%s") or lower:match("^question%s") or lower:match("^interview%s")) then
            return line
        end
    end

    local best = ""
    for _, line in ipairs(lines) do
        if not optionTexts[line] and line:find("?", 1, true) and #line > #best then
            best = line
        end
    end
    return best
end

local function rankOptions(prompt, caseText, options)
    local promptWords = tokenSet(prompt)
    local caseWords = tokenSet(caseText)
    local ranked = {}

    for _, option in ipairs(options) do
        local optionWords = tokenSet(option.text)
        local score = 0

        for word in pairs(optionWords) do
            if promptWords[word] then score = score + 3 end
            if caseWords[word] then score = score + 1 end
        end

        local promptLower = string.lower(prompt)
        local optionLower = string.lower(option.text)

        -- Domain hints for common evidence/interview wording.
        if promptLower:find("pickup", 1, true) or promptLower:find("pick up", 1, true) then
            if containsAny(optionLower, {"collect", "collected", "picked up", "pickup", "when you got", "at collection"}) then
                score = score + 6
            end
            if containsAny(optionLower, {"see", "inside", "inspect", "look", "open", "view", "check"}) then
                score = score + 2
            end
        end

        if containsAny(promptLower, {"condition", "damage", "damaged", "broken"}) then
            if containsAny(optionLower, {"condition", "damage", "damaged", "broken", "working", "resist"}) then
                score = score + 4
            end
        end

        if containsAny(promptLower, {"promise", "promised", "advertised", "listing"}) then
            if containsAny(optionLower, {"listing", "advertised", "promise", "promised", "seller", "said", "claimed"}) then
                score = score + 4
            end
        end

        table.insert(ranked, {
            letter = option.letter,
            text = option.text,
            target = option.target,
            source = option.source,
            score = score
        })
    end

    table.sort(ranked, function(a, b)
        if a.score == b.score then return a.letter < b.letter end
        return a.score > b.score
    end)

    local best = ranked[1]
    local second = ranked[2]
    if not best then return nil end

    local margin = best.score - (second and second.score or 0)
    local heuristicMatch = math.clamp(45 + best.score * 4 + margin * 3, 25, 94)
    local reason = "This choice has the strongest wording overlap with the prompt and case text."
    if (string.lower(prompt):find("pickup", 1, true) or string.lower(prompt):find("pick up", 1, true))
        and containsAny(best.text, {"collect", "collected", "picked up", "when you got", "see", "inside", "inspect"}) then
        reason = "It directly addresses what the client saw or checked when collecting the item."
    end

    best.heuristicMatch = heuristicMatch
    best.margin = margin
    best.reason = reason
    return best
end

local function updatePointer(result)
    marker.Visible = false
    if not state.showPointer or not result then return end

    local target = result.target or result.source
    if not target or not target.Parent then return end
    local ok, position, size = pcall(function()
        return target.AbsolutePosition, target.AbsoluteSize
    end)
    if not ok then return end

    local x = math.max(8, position.X - 91)
    local y = math.max(8, position.Y + math.max(0, (size.Y - 25) / 2))
    marker.Position = UDim2.fromOffset(x, y)
    marker.Visible = true
end

local function attemptAutoAnswer(result, prompt)
    if not state.autoAnswer or not result then return end
    if result.heuristicMatch < 68 or result.margin < 1 then
        footer.Text = "Auto Answer skipped: the heuristic match was not strong enough."
        return
    end
    if not result.target or not result.target:IsA("GuiButton") then
        footer.Text = "Auto Answer could not find a clickable answer button for " .. result.letter .. "."
        return
    end

    local signature = prompt .. "|" .. result.letter .. "|" .. result.text
    if signature == lastAutoSignature then return end
    lastAutoSignature = signature

    local ok = pcall(function()
        result.target:Activate()
    end)
    if ok then
        footer.Text = "Auto Answer activated option " .. result.letter .. "."
    else
        footer.Text = "Auto Answer failed to activate the detected button."
    end
end

local function runScan()
    if not screen.Parent then return end
    statusBadge.Text = "SCANNING"
    statusBadge.TextColor3 = C.amber

    local lines, nodes = collectVisibleText()
    local options = collectOptions()
    local prompt = choosePrompt(lines, options)
    local caseText = table.concat(lines, "\n")

    local preview = {}
    for _, line in ipairs(lines) do
        table.insert(preview, line)
    end
    if #options > 0 then
        table.insert(preview, "")
        table.insert(preview, "DETECTED CHOICES")
        for _, option in ipairs(options) do
            table.insert(preview, option.letter .. ") " .. option.text)
        end
    end

    lastScanText = table.concat(preview, "\n")
    rawTextBox.Text = lastScanText ~= "" and lastScanText or "No visible text was found in PlayerGui."

    if #options == 0 then
        currentResult = nil
        answerLetter.Text = "—"
        answerText.Text = "No answer choices detected."
        scoreText.Text = "The current screen may use image-based text or a different UI layout."
        explanation.Text = "The first build only reads Roblox text objects. It cannot OCR text embedded in images."
        marker.Visible = false
        statusBadge.Text = "WAITING"
        statusBadge.TextColor3 = C.amber
        footer.Text = "Scan complete: no answer choices detected."
        return
    end

    local result = rankOptions(prompt, caseText, options)
    currentResult = result

    if result then
        answerLetter.Text = result.letter
        answerText.Text = result.text
        scoreText.Text = string.format("HEURISTIC MATCH  /  %d%%  /  NOT AN AI CERTAINTY SCORE", result.heuristicMatch)
        explanation.Text = result.reason
        updatePointer(result)
        attemptAutoAnswer(result, prompt)
        statusBadge.Text = "RESULT"
        statusBadge.TextColor3 = C.green
        if not state.autoAnswer then
            footer.Text = "Scan complete: option " .. result.letter .. " is the current recommendation."
        end
    else
        currentResult = nil
        answerLetter.Text = "—"
        answerText.Text = "Could not rank the detected choices."
        scoreText.Text = "No usable result"
        explanation.Text = "Check that the choices are visible and readable to the game client."
        marker.Visible = false
        statusBadge.Text = "CHECK UI"
        statusBadge.TextColor3 = C.amber
        footer.Text = "Scan complete: choices were found but not ranked."
    end
end

connect(scanButton.Activated, runScan)

-- A small keybind makes the panel easy to hide/show.
local menuKey = Enum.KeyCode.RightShift
connect(UserInputService.InputBegan, function(input, processed)
    if processed or UserInputService:GetFocusedTextBox() then return end
    if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == menuKey then
        panel.Visible = not panel.Visible
    end
end)

connect(panel:GetPropertyChangedSignal("Visible"), function()
    if not panel.Visible then marker.Visible = false end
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

selectTab("Dashboard")
footer.Text = "Ready. Automatic scanning is ON; Auto Answer is OFF."
print("[LawyerUp V0.1] Loaded. Right Shift toggles the menu. Auto Answer is OFF by default.")

task.spawn(function()
    while state.running and screen.Parent do
        if state.autoScan then
            local ok, err = pcall(runScan)
            if not ok then
                statusBadge.Text = "ERROR"
                statusBadge.TextColor3 = C.red
                footer.Text = "Scan error: " .. tostring(err)
            end
        end
        task.wait(2)
    end
end)
