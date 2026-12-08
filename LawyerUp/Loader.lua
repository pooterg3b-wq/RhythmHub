-- Lawyer Up V0.1 diagnostic loader
-- Paste this single loader into Chimera.
-- It checks the HTTP and dynamic-load stages and reports the exact failure stage.

local URL = "https://raw.githubusercontent.com/pooterg3b-wq/RhythmHub/main/LawyerUp/LawyerUp.lua"

local function report(message)
    warn("[LawyerUp Loader] " .. tostring(message))
end

-- Stage 1: Verify the executor exposes the HTTP method used by this loader.
if type(game.HttpGet) ~= "function" then
    report("HTTP stage unavailable: game:HttpGet is not exposed by this executor.")
    return
end

-- Stage 2: Download the published script.
local fetchOk, sourceOrError = pcall(function()
    return game:HttpGet(URL)
end)

if not fetchOk then
    report("Download failed: " .. tostring(sourceOrError))
    return
end

local source = sourceOrError
if type(source) ~= "string" or #source < 100 then
    report("Download returned empty or invalid text. Check the GitHub raw URL or network access.")
    return
end

-- Stage 3: Verify dynamic compilation is available.
if type(loadstring) ~= "function" then
    report("Compile stage unavailable: loadstring is nil. This executor must enable or support dynamic Lua compilation.")
    return
end

-- Stage 4: Compile the downloaded source safely.
local compileOk, chunkOrError, compileError = pcall(function()
    return loadstring(source)
end)

if not compileOk then
    report("Compiler threw an error: " .. tostring(chunkOrError))
    return
end

local chunk = chunkOrError
if type(chunk) ~= "function" then
    report("Compilation failed: " .. tostring(compileError or "loadstring returned no function"))
    return
end

-- Stage 5: Run the script and report runtime errors rather than a bare nil call.
local runOk, runError = pcall(chunk)
if not runOk then
    report("Script runtime error: " .. tostring(runError))
    return
end

report("Script started. If the GUI is not visible, check the runtime messages above.")
