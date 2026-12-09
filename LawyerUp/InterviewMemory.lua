-- LawyerUp V1 rebuild: standalone practice reasoning module.
local Memory = {}
Memory.__index = Memory
local function normalize(s)
    return tostring(s or ""):lower():gsub("%s+", " "):match("^%s*(.-)%s*$")
end
local function tokens(s)
    local out = {}
    for word in normalize(s):gmatch("[%w]+") do
        if #word > 3 then out[word] = true end
    end
    return out
end
function Memory.new()
    return setmetatable({pages = {}, findings = {}, revision = 0, question = nil}, Memory)
end
function Memory:reset()
    self.pages = {}
    self.findings = {}
    self.question = nil
    self.revision += 1
end
function Memory:setPage(index, facts, evidence)
    assert(type(index) == "number" and index % 1 == 0 and index >= 1 and index <= 6, "Invalid page")
    local value = tostring(facts or "") .. "\n" .. tostring(evidence or "")
    if self.pages[index] ~= value then
        self.pages[index] = value
        self.revision += 1
    end
end
function Memory:confirmFinding(value)
    local key = normalize(value)
    if key ~= "" and not self.findings[key] then
        self.findings[key] = tostring(value)
        self.revision += 1
    end
end
function Memory:context()
    local parts = {}
    for i = 1, 6 do
        if self.pages[i] then table.insert(parts, self.pages[i]) end
    end
    local findings = {}
    for _, value in pairs(self.findings) do table.insert(findings, value) end
    table.sort(findings)
    for _, value in ipairs(findings) do table.insert(parts, value) end
    return table.concat(parts, "\n")
end
function Memory:setQuestion(prompt, choices)
    assert(type(choices) == "table" and #choices == 3, "Three choices required")
    local parts = {normalize(prompt)}
    for i = 1, 3 do
        assert(type(choices[i]) == "string" and normalize(choices[i]) ~= "", "Empty choice")
        table.insert(parts, normalize(choices[i]))
    end
    assert(parts[1] ~= "", "Empty question")
    local key = table.concat(parts, "\0")
    if not self.question or self.question.key ~= key then
        self.revision += 1
        self.question = {key = key, prompt = prompt, choices = table.clone(choices)}
    end
    return self.revision
end
function Memory:isCurrent(revision)
    return self.question ~= nil and self.revision == revision
end
function Memory:rank()
    if not self.question or normalize(self:context()) == "" then return nil, "Missing case or question" end
    local evidence = tokens(self:context())
    local prompt = tokens(self.question.prompt)
    local ranked = {}
    for i, choice in ipairs(self.question.choices) do
        local score, matches = 0, {}
        for word in pairs(tokens(choice)) do
            if evidence[word] then score += 2; table.insert(matches, word) end
            if prompt[word] then score += 1 end
        end
        table.sort(matches)
        table.insert(ranked, {index = i, text = choice, score = score, matches = matches})
    end
    table.sort(ranked, function(a,b) if a.score == b.score then return a.index < b.index end return a.score > b.score end)
    local best = ranked[1]
    local uncertain = best.score == 0 or best.score - ranked[2].score < 2
    return {revision = self.revision, ranked = ranked, recommended = not uncertain and best.index or nil,
        explanation = uncertain and "Insufficient separation; review evidence manually." or "Lexical relevance only; matched evidence terms: " .. table.concat(best.matches, ", "),
        source = "Local heuristic; not verified legal reasoning"}
end
return Memory
