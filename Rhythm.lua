-- Rhythm System V3 | experimental configurable autoplay prototype
-- No remote loaders. Live game and Chimera input compatibility are unverified.
-- V21: configurable keyboard shortcuts with session persistence; preserves V20 note engine and hover help.
-- Auto calibration on startup; see Keybinds for shortcuts. Default menu: RightShift.
-- Preset percentages are intended timing choices, not scores.
print("[Rhythm V21] Initializing...")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local keys = {Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.B, Enum.KeyCode.N}
local vk = {0x58, 0x43, 0x56, 0x42, 0x4E}
local names = {"X", "C", "V", "B", "N"}
local colors = {Color3.fromRGB(112,185,109), Color3.fromRGB(231,92,88), Color3.fromRGB(232,194,78), Color3.fromRGB(100,178,228), Color3.fromRGB(238,151,72)}
local rng = Random.new()
local presets = {
    Perfect = {100,0,0,0,0},
    Legit = {90,6,2,1,1},
    Casual = {30,25,25,12,8},
}
local assist={smart=false,easy=3.5,peak=10,chaos=100,useRatios=false,
    ratios={55,26,11,5,3}, lastPreset="Perfect",
    times={},first=1,last=0,nps=0,capacity=256}
function assist.record(now)
    while assist.first<=assist.last and now-assist.times[(assist.first-1)%assist.capacity+1]>1 do
        assist.first=assist.first+1
    end
    assist.last=assist.last+1
    if assist.last-assist.first>=assist.capacity then assist.first=assist.last-assist.capacity+1 end
    assist.times[(assist.last-1)%assist.capacity+1]=now
    assist.nps=assist.last-assist.first+1
end
function assist.rates(mode)
    return (assist.useRatios or mode=="Custom") and assist.ratios or presets[mode]
end
function assist.adjust(index,value)
    value=math.clamp(math.floor(value+0.5),0,100)
    local old=100-assist.ratios[index]
    local left=100-value
    local used=0
    local lastOther=index==5 and 4 or 5
    for i=1,5 do
        if i~=index and i~=lastOther then
            local v=math.floor(left*(old>0 and assist.ratios[i]/old or 0.25))
            assist.ratios[i]=v; used=used+v
        end
    end
    assist.ratios[lastOther]=left-used
    assist.ratios[index]=value
end
local mode, offset, enabled, detector = "Perfect", 0, false, "Auto"
function assist.select(nextMode)
    mode=nextMode
    assist.useRatios=nextMode=="Custom"
    if not assist.useRatios then assist.lastPreset=nextMode end
end
function assist.editRatio(index,value)
    if mode~="Custom" then
        assist.ratios=table.clone(presets[mode])
        assist.select("Custom")
    end
    assist.adjust(index,value)
end
local shapeMatch = false
local template, targets, tracked, active, candidates = nil, {}, {}, {}, {}
local connections, watchers = {}, {}
local inputBackend, inputError = nil, nil
local stats = {attempts=0, skipped=0, late=0, overlap=0, holds=0, completed=0, expired=0, gaps=0, recalibrations=0, tailFallback=0}
local lastStatus = "Armed: waiting for lane labels."
local armed, autoLanes = true, true
local laneSource, labelCache, nextCalibrate, layoutMisses = "Waiting", {}, 0, 0
local layoutDirty = true
local proposedLayout, proposalCount, proposalSource = nil, 0, nil
local lastActivity = 0
local lastLaneEvidence = 0
local lastFrameTime = 0
local MAX_FRAME_GAP = 0.035
local longestGap, detectorRetries, consecutiveErrors = 0, 0, 0
local lastDetectorWarning = 0
local HOLD_RELEASE_PAD = 0.012
local startTracking, calibrateAuto
local frameId, releasedFrame = 0, {}
local laneHits = {0,0,0,0,0}
local refreshUI, stop, unload
local alive = true
local autoScan = true
local pool = {}
local poolIndex, poolKind = {}, {}
local promoted, retryAt, retired = {}, {}, {}
local seenScratch = {}
local nextCleanup = 0
local trackMs, peakWorkMs, trackedCount = 0, 0, 0
local sampledCount, deferredCount = 0, 0
local frameCamera, frameInset
local timing = {frameCadence=0.008, inputLookahead=0.004, queueHorizon=0.055}
function timing.cadence(dt)
    -- Treat a long freeze as a gap, not the new ordinary frame interval.
    if dt>0.050 then return end
    local interval=math.clamp(dt,0.002,0.0333)
    local weight=interval>timing.frameCadence and 0.55 or 0.20
    timing.frameCadence=timing.frameCadence+(interval-timing.frameCadence)*weight
    timing.inputLookahead=math.clamp(timing.frameCadence*0.50,0.0015,0.014)
    timing.queueHorizon=math.clamp(timing.frameCadence*5,0.045,0.095)
end
local seedLists = {}
local seedTail = 0
local cursor, remainingScan, nextSweep = 1, 0, 0
local priority, priorityHead, priorityTail = {}, 1, 0
local nextDiscovery = 0
local nextTracking, lastTracking = 0, 0
local scanChecked, scanMs = 0, 0
local TRACK_INTERVAL = 1/120
local DISCOVERY_BUDGET = 0.00038
local MIN_DISCOVERY_BUDGET = 0.00020
local DISCOVERY_LIMIT = 96
local beginDiscovery
local clearDiscovery
local movingCount, visibleCount = 0, 0
local lastHit = {}
local pending, laneSpeed = {}, {}
local HOLD_RATIO = 2.1
local HOLD_MAX_SECONDS = 60
local TAP_SECONDS = 0.004
local MAX_PENDING_AGE = 0.085
local laneGap = 65
-- Session-local evidence. Do not assume a game-specific object hierarchy.
local filter = {roots={}, visibility={}, source=nil, root=nil, lastGUI=0,
    evidence={}, rejected=0, worldSkipped=0, mismatches=0, duplicates=0,
    labelRoot=nil, cameraCF=nil, characterRoots={}, characterCache={}, colorCache={}, starQueued=0}
filter.hues={0.32,0.00,0.145,0.57,0.078}
-- Shared cyan is a recognized color, not a sixth lane. Screenshot samples
-- (76,194,212) and (92,134,140) both have hue near 0.522.
filter.sharedCyan=6
filter.starUntil=0
function filter.hueLane(r,g,b,star)
    local hi,lo=math.max(r,g,b),math.min(r,g,b)
    local d=hi-lo
    if hi<0.09 or d<0.045 or d/hi<0.18 then return nil end
    local h
    if hi==r then h=((g-b)/d)%6 elseif hi==g then h=(b-r)/d+2 else h=(r-g)/d+4 end
    h=h/6
    -- Keep the ordinary blue reference (0.57) and green separate. Use lane
    -- geometry for this narrow aqua range even during palette transitions.
    if h>=0.478 and h<=0.550 then return filter.sharedCyan end
    -- During confirmed Starstrike, allow nearby transitional aqua hues, but
    -- retain ordinary blue (reference hue .57) and all normal lane colors.
    if star and h>=0.467 and h<=0.558 then return filter.sharedCyan end
    if d<0.055 or d/hi<0.26 then return nil end
    local refs=filter.hues
    local best,dist,second=nil,1,1
    for i=1,5 do
        local x=math.abs(h-refs[i]); x=math.min(x,1-x)
        if x<dist then second=dist; best,dist=i,x elseif x<second then second=x end
    end
    -- Ambiguous hues are not grounds for rejecting a note.
    if dist>0.105 or second-dist<0.018 then return nil end
    return best
end
function filter.readColor(o,kind,star)
    local c
    if kind=="3D" then c=o.Color
    else
        if (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.ImageTransparency<0.95 then
            c=o.ImageColor3
            local i=filter.hueLane(c.R,c.G,c.B,star)
            if i then return i end
        end
        if o.BackgroundTransparency<0.95 then c=o.BackgroundColor3 else c=nil end
    end
    if c then return filter.hueLane(c.R,c.G,c.B,star) end
end
function filter.colorLane(o,kind,fresh)
    local now=os.clock()
    local entry=filter.colorCache[o]
    local star=now<filter.starUntil
    if not fresh and entry and now<entry.untilTime and entry.star==star then return entry.lane end
    local lane=filter.readColor(o,kind,star)
    if not entry then entry={}; filter.colorCache[o]=entry end
    entry.lane=lane; entry.star=star; entry.untilTime=now+0.075
    return lane
end
function filter.guiRoot(o)
    local root=filter.roots[o]
    if root and root.Parent then return root end
    root=o:FindFirstAncestorWhichIsA("ScreenGui")
    if root then filter.roots[o]=root end
    return root
end
function filter.isCharacter(o)
    local known=filter.characterCache[o]
    if known~=nil then return known end
    local p=o.Parent; local result=false
    while p and p~=workspace do
        if filter.characterRoots[p] or (p:IsA("Model") and p:FindFirstChildOfClass("Humanoid")) then result=true; break end
        p=p.Parent
    end
    filter.characterCache[o]=result
    return result
end
function filter.reset()
    table.clear(filter.roots); table.clear(filter.visibility); table.clear(filter.evidence)
    table.clear(filter.characterCache); table.clear(filter.characterRoots); table.clear(filter.colorCache)
    for _,p in ipairs(Players:GetPlayers()) do if p.Character then filter.characterRoots[p.Character]=true end end
    filter.source=nil; filter.root=nil; filter.lastGUI=0
    filter.rejected=0; filter.worldSkipped=0; filter.mismatches=0; filter.duplicates=0; filter.starQueued=0; filter.starUntil=0
end
function filter.allowed(o,kind,now)
    if detector~="Auto" then return true end
    if kind=="3D" then
        if filter.source=="GUI" then return false end
        return not filter.isCharacter(o)
    end
    local root=filter.guiRoot(o)
    return root~=nil and (filter.source~="GUI" or root==filter.root)
end
function filter.match(o,kind,lane,fresh)
    local color=filter.colorLane(o,kind,fresh)
    if color and color~=filter.sharedCyan and color~=lane then filter.mismatches=filter.mismatches+1; return false end
    -- Automatic world detection accepts colored parts only. Explicit 3D mode
    -- remains available for texture-colored or neutral parts.
    if detector=="Auto" and kind=="3D" and not color then return false end
    return true,color
end

local scanStatus = "Waiting for lanes"
local lastUI = 0
local startedAt = os.clock()
local frameCount, heartbeatAt, fps = 0, os.clock(), 0
local keySeen = {}
local testState = "Not tested"
local runtimeError = nil

-- Remove a previous copy cleanly, if its executor exposes a shared environment.
local env = _G
pcall(function() if type(getgenv) == "function" then env = getgenv() end end)
local binds={order={"Menu","Assist","Capture","Lane","Secondary","Reset","Unload"},
    defaults={Menu=Enum.KeyCode.RightShift,Assist=Enum.KeyCode.F6,Capture=Enum.KeyCode.F4,Lane=Enum.KeyCode.F7,Secondary=Enum.KeyCode.F8,Reset=Enum.KeyCode.F9,Unload=Enum.KeyCode.F10},
    labels={Menu="Open / close menu",Assist="Toggle Note Assist",Capture="Manual note capture",Lane="Manual lane capture",Secondary="Secondary assist toggle",Reset="Reset calibration",Unload="Unload RhythmHub"},
    values={}, buttons={}, dynamic={}, message="Click a binding, then press a keyboard key."}
function binds.allowed(k)
    if not k or k==Enum.KeyCode.Unknown or k==Enum.KeyCode.Escape then return false end
    for _,laneKey in ipairs(keys) do if k==laneKey then return false end end
    return true
end
function binds.save()
    local saved={}
    for _,id in ipairs(binds.order) do saved[id]=binds.values[id].Name end
    env.RhythmHubKeybinds=saved
end
function binds.restore()
    local saved=env.RhythmHubKeybinds
    local proposed,used={},{}
    if type(saved)=="table" then
        for _,id in ipairs(binds.order) do
            local ok,k=pcall(function() return Enum.KeyCode[saved[id]] end)
            if not ok or not binds.allowed(k) or used[k] then proposed=nil; break end
            proposed[id]=k; used[k]=true
        end
    else proposed=nil end
    binds.values=proposed or table.clone(binds.defaults)
end
function binds.name(id)
    return binds.values[id].Name
end
function binds.begin(id)
    binds.waiting=id
    binds.message="Press a key for "..binds.labels[id]..". Esc cancels."
    if refreshUI then refreshUI() end
end
function binds.assign(k)
    local id=binds.waiting
    if not id then return end
    if k==Enum.KeyCode.Escape then
        binds.waiting=nil; binds.message="Binding cancelled."
    elseif not binds.allowed(k) then
        binds.message="Choose another key. X/C/V/B/N are reserved for notes."
    else
        for other,value in pairs(binds.values) do
            if other~=id and value==k then
                binds.message=k.Name.." is already assigned to "..binds.labels[other].."."
                return
            end
        end
        binds.values[id]=k; binds.waiting=nil
        binds.message=binds.labels[id].." assigned to "..k.Name.."."
        binds.save()
    end
end
binds.restore()
if type(env.RhythmV3V2Unload) == "function" then pcall(env.RhythmV3V2Unload) end
if type(env.RhythmV3V3Unload) == "function" then pcall(env.RhythmV3V3Unload) end
if type(env.RhythmV3V4Unload) == "function" then pcall(env.RhythmV3V4Unload) end
if type(env.RhythmV3V5Unload) == "function" then pcall(env.RhythmV3V5Unload) end
if type(env.RhythmV3V6Unload) == "function" then pcall(env.RhythmV3V6Unload) end
if type(env.RhythmV3V7Unload) == "function" then pcall(env.RhythmV3V7Unload) end
if type(env.RhythmV3V8Unload) == "function" then pcall(env.RhythmV3V8Unload) end
if type(env.RhythmV3V9Unload) == "function" then pcall(env.RhythmV3V9Unload) end
if type(env.RhythmV3V10Unload) == "function" then pcall(env.RhythmV3V10Unload) end
if type(env.RhythmV3V11Unload) == "function" then pcall(env.RhythmV3V11Unload) end
if type(env.RhythmV3V12Unload) == "function" then pcall(env.RhythmV3V12Unload) end
if type(env.RhythmV3V13Unload) == "function" then pcall(env.RhythmV3V13Unload) end
if type(env.RhythmV3V14Unload) == "function" then pcall(env.RhythmV3V14Unload) end
if type(env.RhythmV3V15Unload) == "function" then pcall(env.RhythmV3V15Unload) end
if type(env.RhythmV3V16Unload) == "function" then pcall(env.RhythmV3V16Unload) end
if type(env.RhythmV3V17Unload) == "function" then pcall(env.RhythmV3V17Unload) end
if type(env.RhythmV3V18Unload) == "function" then pcall(env.RhythmV3V18Unload) end
if type(env.RhythmV3V19Unload) == "function" then pcall(env.RhythmV3V19Unload) end
if type(env.RhythmV3V20Unload) == "function" then pcall(env.RhythmV3V20Unload) end
if type(env.RhythmV3V21Unload) == "function" then pcall(env.RhythmV3V21Unload) end
local VIM
pcall(function() VIM = game:GetService("VirtualInputManager") end)
local kp, kr = nil, nil
pcall(function() kp = keypress or env.keypress; kr = keyrelease or env.keyrelease end)
local function send(lane, down)
    local ok, err
    if inputBackend == "executor" then ok, err = pcall(down and kp or kr,vk[lane])
    elseif inputBackend == "virtual" then ok, err = pcall(VIM.SendKeyEvent,VIM,down,keys[lane],false,game)
    else
        if VIM then ok,err=pcall(VIM.SendKeyEvent,VIM,down,keys[lane],false,game) end
        if ok then inputBackend = "virtual" else
            ok,err=pcall(down and kp or kr,vk[lane])
            if ok then inputBackend = "executor" end
        end
    end
    if not ok then inputError = tostring(err); return false end
    return true
end
local function releaseAll()
    for lane in pairs(active) do send(lane, false) end
    table.clear(active)
end
local function status(s)
    lastStatus = s
    if refreshUI then refreshUI() end
end
stop = function(s,keepArmed)
    if not keepArmed then armed=false end
    enabled = false
    if clearDiscovery then clearDiscovery() end
    releaseAll()
    table.clear(tracked)
    table.clear(lastHit)
    table.clear(pending); table.clear(laneSpeed); table.clear(releasedFrame)
    status(s or "Autoplay disabled.")
end
local function mouse()
    return UIS:GetMouseLocation() - GuiService:GetGuiInset()
end
local function visibleGui(o)
    if o==playerGui then return true end
    if not o then return false end
    local known=filter.visibility[o]
    if known~=nil then return known end
    local result=not (o:IsA("GuiObject") and not o.Visible)
        and not (o:IsA("LayerCollector") and not o.Enabled) and visibleGui(o.Parent)
    filter.visibility[o]=result
    return result
end
local function screenGui(o)
    return filter.guiRoot(o)
end
local function guiGeometry(o)
    if not o.Parent or not visibleGui(o) then return end
    local sg = screenGui(o)
    if not sg or sg.Name == "RhythmV3V21Panel" then return end
    local p, sz = o.AbsolutePosition, o.AbsoluteSize
    if sg.IgnoreGuiInset then p = p - (frameInset or GuiService:GetGuiInset()) end
    if sz.X < 2 or sz.Y < 2 then return end
    return p + sz/2, sz
end
local function worldGeometry(o)
    local camera = frameCamera or workspace.CurrentCamera
    if not camera or not o.Parent or not o:IsA("BasePart") or o.Transparency >= 0.98 then return end
    local pos=o.Position
    local p, on = camera:WorldToScreenPoint(pos)
    if p.Z <= 0 then return end
    local cameraCF=filter.cameraCF or camera.CFrame
    local right,up=cameraCF.RightVector,cameraCF.UpVector
    local cf, s = o.CFrame, o.Size
    local r,u,l=cf.RightVector,cf.UpVector,cf.LookVector
    local ex=(math.abs(right:Dot(r))*s.X+math.abs(right:Dot(u))*s.Y+math.abs(right:Dot(l))*s.Z)/2
    local ey=(math.abs(up:Dot(r))*s.X+math.abs(up:Dot(u))*s.Y+math.abs(up:Dot(l))*s.Z)/2
    local a = camera:WorldToScreenPoint(pos + right*ex)
    local b = camera:WorldToScreenPoint(pos + up*ey)
    return Vector2.new(p.X,p.Y), Vector2.new(math.max(2,2*math.abs(a.X-p.X)), math.max(2,2*math.abs(b.Y-p.Y)))
end
local function geometry(o)
    if not template then return end
    if template.kind == "GUI" then return guiGeometry(o) end
    return worldGeometry(o)
end
local function closeSize(a,b,ratio)
    return a >= b/ratio and a <= b*ratio
end
local function isCandidate(o)
    if not template or o.ClassName ~= template.class then return false end
    if not shapeMatch and o.Name ~= template.name then return false end
    if template.kind == "GUI" then return o:IsA("GuiObject") end
    if not o:IsA("BasePart") then return false end
    local a,b=o.Size,template.worldSize
    return closeSize(a.X,b.X,2) and closeSize(a.Y,b.Y,40) and closeSize(a.Z,b.Z,2)
end
local function disconnectWatchers()
    for _,c in ipairs(watchers) do c:Disconnect() end
    table.clear(watchers)
    table.clear(candidates)
end
local function rebuildCandidates()
    disconnectWatchers()
    if not template or not template.root or not template.root.Parent then return end
    local root = template.root
    for _,o in ipairs(root:GetDescendants()) do if isCandidate(o) then candidates[o]=true end end
    table.insert(watchers,root.DescendantAdded:Connect(function(o) if isCandidate(o) then candidates[o]=true end end))
    table.insert(watchers,root.DescendantRemoving:Connect(function(o) candidates[o]=nil end))
end
local function captureGUI(p)
    local best, bestScore
    -- Use absolute screen coordinates corrected individually for ScreenGui insets.
    local list = playerGui:GetDescendants()
    for _,o in ipairs(list) do
        if o:IsA("GuiObject") then
            local center,s = guiGeometry(o)
            if center and s.X>=7 and s.Y>=7 and s.X<=160 and s.Y<=160 then
                local d = p-center
                if math.abs(d.X)<=s.X/2+3 and math.abs(d.Y)<=s.Y/2+3 then
                    local score = d.Magnitude + math.abs(s.X-s.Y)*0.4 + math.abs(s.X-30)*0.2
                    if not bestScore or score<bestScore then best,bestScore=o,score end
                end
            end
        end
    end
    return best
end
local function captureWorld(p)
    local camera = workspace.CurrentCamera
    if not camera then return end
    local best,bestScore
    -- One-time screen projection scan also finds non-queryable note parts.
    for _,o in ipairs(workspace:GetDescendants()) do
        if o:IsA("BasePart") then
            local center,s = worldGeometry(o)
            if center and s.X>=5 and s.Y>=5 and s.X<=160 and s.Y<=160 then
                local d = p-center
                if math.abs(d.X)<=s.X/2+4 and math.abs(d.Y)<=s.Y/2+4 then
                    local score=d.Magnitude+math.abs(s.X-s.Y)*0.4+math.abs(s.X-30)*0.2
                    if not bestScore or score<bestScore then best,bestScore=o,score end
                end
            end
        end
    end
    return best
end
local function capture()
    stop("Looking for the note under your cursor...")
    table.clear(filter.visibility)
    local p=mouse()
    local o,kind
    if detector ~= "3D" then o=captureGUI(p); if o then kind="GUI" end end
    if not o and detector ~= "GUI" then o=captureWorld(p); if o then kind="3D" end end
    if not o then template=nil; autoScan=true; status("No manual note found. Enable automatic scan instead."); return end
    local center,size
    if kind=="GUI" then center,size=guiGeometry(o) else center,size=worldGeometry(o) end
    if not center then status("Note disappeared. Try "..binds.name("Capture").." again."); return end
    local root=o.Parent
    -- Include sibling lanes when they are nested under a common container.
    if root and root.Parent and root.Parent~=game and root.Parent~=playerGui then root=root.Parent end
    if kind=="GUI" then
        -- The ScreenGui catches notes under different lane folders.
        root=screenGui(o) or root
    end
    autoScan=false
    template={kind=kind,name=o.Name,class=o.ClassName,root=root,size=size,worldSize=kind=="3D" and o.Size or nil}
    rebuildCandidates()
    local count=0; for _ in pairs(candidates) do count=count+1 end
    status("Captured "..kind.." note: "..o.Name.." ("..count.." matches).")
end
local function saveManualLayout()
    local cam=workspace.CurrentCamera
    if not cam or #targets~=5 then return end
    local v=cam.ViewportSize; local inset=GuiService:GetGuiInset()
    if v.X<=0 or v.Y<=0 then return end
    local saved={}
    for i=1,5 do saved[i]={x=(targets[i].X+inset.X)/v.X,y=(targets[i].Y+inset.Y)/v.Y} end
    env.RhythmV3SavedLanes=saved
end
local function captureLane()
    if autoLanes then autoLanes=false; table.clear(targets); laneSource="Manual" end
    if #targets>=5 then status("All five lanes calibrated. "..binds.name("Reset").." resets."); return end
    stop()
    table.insert(targets,mouse())
    if #targets==5 then
        laneGap=math.huge
        for i=2,5 do laneGap=math.min(laneGap,math.abs(targets[i].X-targets[i-1].X)) end
        if laneGap<12 then status("Lane positions overlap. "..binds.name("Reset").." to reset."); return end
        saveManualLayout()
        status("Five lanes set and saved for auto calibration. Enable: auto-discover notes.")
    else status("Next hit circle: "..names[#targets+1].." ("..binds.name("Lane")..")") end
end
local function reset()
    stop(); disconnectWatchers(); template=nil; table.clear(targets)
    for k in pairs(stats) do stats[k]=0 end
    longestGap,detectorRetries,consecutiveErrors=0,0,0
    autoScan=true; if clearDiscovery then clearDiscovery() end; movingCount=0; visibleCount=0
    autoLanes=true; laneSource="Waiting"; layoutDirty=true; nextCalibrate=0; layoutMisses=0
    proposedLayout, proposalCount, proposalSource=nil,0,nil
    lastActivity,lastLaneEvidence=0,0
    for i=1,5 do laneHits[i]=0 end
    armed=true; status("Reset. Waiting for automatic lane detection.")
end
startTracking=function()
    if #targets~=5 or laneGap<12 then return end
    table.clear(tracked); table.clear(lastHit); table.clear(pending); table.clear(laneSpeed); table.clear(releasedFrame); inputError=nil; enabled=true
    movingCount=0; visibleCount=0; runtimeError=nil; consecutiveErrors=0
    if not template then autoScan=true end
    nextTracking,lastTracking=0,0
    if autoScan then beginDiscovery() end
    status(autoScan and "Scanning for downward-moving notes..." or "Manual detector active.")
end
local function toggle()
    if armed or enabled then stop(); return end
    armed=true
    if #targets==5 and laneGap>=12 then startTracking()
    else nextCalibrate=0; status("Armed: waiting for the five lane labels.") end
end
-- Cache text objects only; never rescan the 3D map for calibration.
local keyIndex={X=1,C=2,V=3,B=4,N=5}
local colorIndex={GREEN=1,RED=2,YELLOW=3,BLUE=4,ORANGE=5}
local function cacheLabel(o)
    if (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) and not o:FindFirstAncestor("RhythmV3V21Panel") then labelCache[o]=true end
end
local function labelPoint(o)
    if not o.Parent then return end
    local ok,c,sz=pcall(guiGeometry,o)
    if ok and c and sz then return c,sz end
end
local function pickLayout(groups)
    local best,bestScore
    -- Start/end pairs define an evenly spaced five-key row, then choose nearest middle labels.
    for _,first in ipairs(groups[1]) do
        for _,last in ipairs(groups[5]) do
            local gap=(last.p.X-first.p.X)/4
            if gap>=12 and math.abs(first.p.Y-last.p.Y)<=gap*0.35 then
                local row={first}; local score=math.abs(first.p.Y-last.p.Y); local good=true
                for i=2,4 do
                    local expected=first.p.X+gap*(i-1); local chosen,dist
                    for _,v in ipairs(groups[i]) do
                        local dx=math.abs(v.p.X-expected); local dy=math.abs(v.p.Y-first.p.Y)
                        if dx<gap*0.25 and dy<gap*0.35 then
                            local d=dx+dy
                            if not dist or d<dist then chosen,dist=v,d end
                        end
                    end
                    if not chosen then good=false; break end
                    row[i]=chosen; score=score+dist
                end
                if good then
                    row[5]=last; score=score/gap
                    -- Prefer a common ScreenGui and labels in the lower half of the screen.
                    local cam=workspace.CurrentCamera
                    if cam and first.p.Y<cam.ViewportSize.Y*0.45 then score=score+1 end
                    for i=2,5 do if row[i].root~=first.root then score=score+0.5 end end
                    if not bestScore or score<bestScore then best,bestScore=row,score end
                end
            end
        end
    end
    return best
end
local function layoutNear(a,b,tolerance)
    if not a or not b or #a~=5 or #b~=5 then return false end
    for i=1,5 do if (a[i]-b[i]).Magnitude>tolerance then return false end end
    return true
end
local function busy(now)
    if lastActivity>0 and now-lastActivity<4 then return true end
    for _ in pairs(active) do return true end
    for _,q in pairs(pending) do if #q>0 then return true end end
    return false
end
local function setLayout(new,source,force)
    local gap=(new[5].X-new[1].X)/4
    if gap<12 then return end
    local now=os.clock()
    local tolerance=math.max(5,gap*0.12)
    local changed=not layoutNear(targets,new,tolerance)
    if not changed then
        proposedLayout,proposalCount,proposalSource=nil,0,nil
        if source=="Key labels" or (source=="Color labels (estimated)" and (laneSource=="Viewport estimate" or laneSource=="Saved layout")) then
            -- A real label row should replace an approximate row when safe.
            if not enabled or not busy(now) then targets=new; laneGap=gap; laneSource=source end
        end
        if armed and not enabled then startTracking() end
        return
    end
    if #targets==5 and not force then
        -- Do not destroy live note queues because a label pulses or disappears.
        if not layoutNear(proposedLayout,new,tolerance) or proposalSource~=source then
            proposedLayout,proposalCount,proposalSource=new,1,source
        else proposalCount=proposalCount+1 end
        if proposalCount<3 or (enabled and busy(now)) then return end
    end
    proposedLayout,proposalCount,proposalSource=nil,0,nil
    if enabled then stop("Stable lane layout changed; recalibrating.",true); stats.recalibrations=stats.recalibrations+1 end
    targets=new; laneGap=gap; laneSource=source
    status("Five lanes found automatically ("..source..").")
    if armed and not enabled then startTracking() end
end
-- Fallback uses the last verified manual calibration, or the previous recording.
-- It is a screen estimate, not proof that a rhythm interface is present.
local function viewportFallback(force)
    local cam=workspace.CurrentCamera
    if not cam then return end
    local v=cam.ViewportSize; local inset=GuiService:GetGuiInset()
    if v.X<200 or v.Y<150 then return end
    local new={}
    local saved=env.RhythmV3SavedLanes
    local valid=type(saved)=="table" and #saved==5
    if valid then
        for i=1,5 do
            local a=saved[i]
            if type(a)~="table" or type(a.x)~="number" or type(a.y)~="number" or not (a.x>0 and a.x<1 and a.y>0 and a.y<1) or (i>1 and a.x<=saved[i-1].x) then valid=false; break end
            new[i]=Vector2.new(v.X*a.x-inset.X,v.Y*a.y-inset.Y)
        end
    end
    if not valid then
        for i=1,5 do new[i]=Vector2.new(v.X*(0.5+(i-3)*0.0345)-inset.X,v.Y*0.763-inset.Y) end
    end
    setLayout(new,valid and "Saved layout" or "Viewport estimate",force)
end
calibrateAuto=function(now)
    if not autoLanes or now<nextCalibrate then return end
    nextCalibrate=now+(#targets==5 and 1.5 or 0.2)
    -- Do not traverse the label cache or score layouts during active music.
    if enabled and #targets==5 and busy(now) then return end
    if layoutDirty then
        layoutDirty=false
        for _,o in ipairs(playerGui:GetDescendants()) do cacheLabel(o) end
    end
    local groups, colorGroups = {{},{},{},{},{}}, {{},{},{},{},{}}
    for o in pairs(labelCache) do
        if not o.Parent then labelCache[o]=nil else
            local txt=string.upper(string.gsub(string.gsub(o.Text or "","<[^>]*>",""),"%s+",""))
            local i=keyIndex[txt] or colorIndex[txt]
            if i then
                local c,sz=labelPoint(o)
                if c and sz.X<250 and sz.Y<150 then
                    local g=keyIndex[txt] and groups or colorGroups
                    if #g[i]<24 then g[i][#g[i]+1]={p=c,root=screenGui(o),o=o,txt=txt} end
                end
            end
        end
    end
    local row=pickLayout(groups)
    if row then
        local new={}
        for i=1,5 do new[i]=row[i].p end
        layoutMisses=0; lastLaneEvidence=now; filter.labelRoot=row[1].root; setLayout(new,"Key labels"); return
    end
    -- Color labels sit below the hit circles; infer the row only when all five agree.
    row=pickLayout(colorGroups)
    if row then
        local new={}; local gap=(row[5].p.X-row[1].p.X)/4
        for i=1,5 do new[i]=row[i].p-Vector2.new(0,gap*0.70) end
        layoutMisses=0; lastLaneEvidence=now; filter.labelRoot=row[1].root; setLayout(new,"Color labels (estimated)"); return
    end
    layoutMisses=layoutMisses+1
    if #targets==5 and (laneSource=="Viewport estimate" or laneSource=="Saved layout") and not busy(now) then
        viewportFallback(false)
        return
    end
    if #targets<5 and armed and layoutMisses>=5 then
        viewportFallback(true)
        return
    end
    -- Missing labels are not reliable evidence of a song ending. Keep the last
    -- usable layout and tracking state until a different stable row is found.
    if #targets==5 then proposedLayout,proposalCount,proposalSource=nil,0,nil end
end
local function chooseTiming(now)
    assist.record(now)
    local p=assist.rates(mode)
    if mode=="Perfect" and not assist.useRatios then return false,0 end
    local shift=0
    if assist.smart then
        shift=p[1]*0.45*math.clamp((assist.nps-assist.easy)/math.max(0.1,assist.peak-assist.easy),0,1)*assist.chaos/100
    end
    local n=rng:NextNumber(0,100)
    local perfect=p[1]-shift
    local great=perfect+p[2]+shift*0.58
    local good=great+p[3]+shift*0.24
    local ok=good+p[4]+shift*0.11
    if n<perfect then return false,0 end
    if n>=ok then return true,0 end
    local sign=rng:NextInteger(0,1)==0 and -1 or 1
    if n<great then return false,rng:NextNumber(15,30)*sign end
    if n<good then return false,rng:NextNumber(32,60)*sign end
    return false,rng:NextNumber(68,105)*sign
end
local function nearestLane(x)
    local best,dist=nil,math.huge
    for i,t in ipairs(targets) do local d=math.abs(x-t.X); if d<dist then best,dist=i,d end end
    if best and dist<=math.max(12,math.min(60,laneGap*0.44)) then return best end
end
local function releaseLane(lane,completed)
    local a=active[lane]
    if not a then return true end
    if not send(lane,false) then stop("Release failed: "..tostring(inputError)); return false end
    active[lane]=nil; releasedFrame[lane]=frameId
    if completed and a.hold then stats.completed=stats.completed+1 end
    return true
end
local function press(lane,h,now)
    if active[lane] then return false end
    if not send(lane,true) then stop("Input failed: "..tostring(inputError)); return false end
    local tailTime=(h.sampleTime or now)+math.max(0,(targets[lane].Y-h.trailing)/math.max(h.speed,1))
    tailTime=math.max(now+TAP_SECONDS,tailTime)
    active[lane]={owner=h.o,hold=h.hold,pressed=now,pressFrame=frameId,untilTime=now+TAP_SECONDS,
        tailTime=math.min(now+HOLD_MAX_SECONDS,tailTime), hardEnd=now+HOLD_MAX_SECONDS,
        lastTail=h.trailing, lastTailMotion=now, tailSample=h.sampleTime or now, tailSpeed=h.speed,
        initialTailTime=tailTime, tailConfirmed=0, lastSeen=now}
    stats.attempts=stats.attempts+1; laneHits[lane]=laneHits[lane]+1; lastActivity=now
    if h.hold then stats.holds=stats.holds+1 end
    return true
end
-- Automatic discovery uses the calibrated lane spacing as its scale reference.
-- No note names, mouse capture, or game-specific hierarchy required.
-- Seed the index once per activation, then maintain it with descendant events.
-- Initial enumeration and filtering/projection run in short slices.
clearDiscovery=function()
    table.clear(pool); table.clear(poolIndex); table.clear(poolKind)
    table.clear(promoted); table.clear(retryAt); table.clear(retired); table.clear(seenScratch); table.clear(seedLists); table.clear(priority)
    seedTail=0; nextCleanup=0; trackMs=0; peakWorkMs=0; trackedCount=0; sampledCount=0; deferredCount=0
    priorityHead,priorityTail,nextDiscovery=1,0,0
    cursor,remainingScan,nextSweep=1,0,0
    scanChecked,scanMs=0,0
    filter.reset()
end
local function addPool(o,kind,urgent)
    if poolIndex[o] or not o.Parent then return end
    if kind=="GUI" then
        if detector=="3D" or not o:IsA("GuiObject") or o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then return end
        if o:FindFirstAncestor("RhythmV3V21Panel") then return end
    elseif detector=="GUI" or not o:IsA("BasePart") then return
    elseif detector=="Auto" and (filter.isCharacter(o) or not filter.colorLane(o,"3D")) then
        filter.worldSkipped=filter.worldSkipped+1; filter.characterCache[o]=nil; filter.colorCache[o]=nil; return
    end
    pool[#pool+1]=o; poolIndex[o]=#pool; poolKind[o]=kind
    if urgent and not (kind=="3D" and filter.source=="GUI") then priorityTail=priorityTail+1; priority[priorityTail]=o end
end
local function removePool(o)
    local i=poolIndex[o]
    if i then
        local last=pool[#pool]
        pool[i]=last; pool[#pool]=nil
        if last~=o then poolIndex[last]=i end
        poolIndex[o]=nil; poolKind[o]=nil
        -- Revisit the swapped slot on the next discovery slice.
        if i<cursor then cursor=i end
    end
    promoted[o]=nil; retryAt[o]=nil; retired[o]=nil
    filter.roots[o]=nil; filter.visibility[o]=nil; filter.characterCache[o]=nil; filter.colorCache[o]=nil
    if autoScan then
        local q=tracked[o]; local a=q and active[q.lane]
        if not (a and a.owner==o and a.hold) then tracked[o]=nil end
    end
end
beginDiscovery=function()
    clearDiscovery()
    -- Queue roots, not a synchronous full-world snapshot. Expand one node at a time.
    if detector~="GUI" then seedTail=seedTail+1; seedLists[seedTail]={kind="3D",root=workspace} end
    if detector~="3D" then seedTail=seedTail+1; seedLists[seedTail]={kind="GUI",root=playerGui} end
end
local function autoGeometry(o)
    if poolKind[o]=="GUI" then return guiGeometry(o) end
    return worldGeometry(o)
end
local function plausible(c,s)
    if not c or not s or s.X<laneGap*0.18 or s.X>laneGap*0.73 or s.Y<laneGap*0.13 or s.Y>laneGap*40 then return end
    local lane=nearestLane(c.X)
    if lane and math.abs(c.X-targets[lane].X)<=laneGap*0.32 then
        local half=s.Y>s.X*HOLD_RATIO and s.Y/2 or 0
        if c.Y+half>=targets[lane].Y-laneGap*15 and c.Y-half<=targets[lane].Y+laneGap*2 then return lane end
    end
end
local function cheapPosition(o)
    if not o.Parent then return end
    if poolKind[o]=="GUI" then
        if not o.Visible then return end
        local s=o.AbsoluteSize
        if s.X<laneGap*0.18 or s.X>laneGap*0.73 or s.Y<laneGap*0.13 or s.Y>laneGap*40 then return end
        local p=o.AbsolutePosition+s/2
        local root=filter.guiRoot(o)
        if root and root.IgnoreGuiInset then p=p-(frameInset or GuiService:GetGuiInset()) end
        return p.X,p.Y
    end
    if o.Transparency>=0.98 then return end
    local cam=frameCamera or workspace.CurrentCamera
    if not cam then return end
    local p,on=cam:WorldToScreenPoint(o.Position)
    if p.Z<=0 then return end
    return p.X,p.Y
end
local function tryPromote(o,now)
    if not poolIndex[o] or promoted[o] or (retryAt[o] and retryAt[o]>now) then return end
    local kind=poolKind[o]
    if not filter.allowed(o,kind,now) then return end
    local x,y=cheapPosition(o)
    if not x then return end
    local spent=retired[o]
    if spent then
        -- Recycled note instances can re-enter from above; ordinary played notes cannot.
        if y>=spent-laneGap*0.50 then return end
        retired[o]=nil
    end
    local lane=nearestLane(x)
    if lane and y>=targets[lane].Y-laneGap*36-50 and y<=targets[lane].Y+laneGap*22+50 then
        if not filter.match(o,kind,lane) then retryAt[o]=now+0.15; return end
        local c,s=autoGeometry(o)
        local verified=plausible(c,s)
        if verified and verified==lane then promoted[o]=now; retryAt[o]=nil end
    end
end
local function discover(now,budget)
    local began=os.clock()
    budget=budget or DISCOVERY_BUDGET
    local checked=0
    -- New objects are evaluated ahead of background scenery.
    while priorityHead<=priorityTail and checked<80 and (checked==0 or os.clock()-began<budget*0.7) do
        local o=priority[priorityHead]; priority[priorityHead]=nil; priorityHead=priorityHead+1
        checked=checked+1; if o then tryPromote(o,now) end
    end
    if priorityHead>priorityTail then
        priorityHead,priorityTail=1,0
    elseif priorityHead>4096 and priorityHead>priorityTail/2 then
        -- Compact incrementally using the built-in table move, only for small backlogs.
        local n=priorityTail-priorityHead+1
        if n<=512 then
            table.move(priority,priorityHead,priorityTail,1)
            for i=priorityHead,priorityTail do priority[i]=nil end
            priorityHead,priorityTail=1,n
        end
    end
    -- Walk the hierarchy incrementally. A root's direct children are fetched once.
    -- Alternate discovery with tracking; no full GetDescendants allocation mid-song.
    while seedTail>0 and checked<100 and (checked==0 or os.clock()-began<budget*0.85) do
        local list=seedLists[seedTail]
        if list.kind=="3D" and filter.source=="GUI" then break end
        if not list.items then
            list.items=list.root:GetChildren(); list.root=nil; list.index=1; checked=checked+1
        else
            local o=list.items[list.index]
            if not o then
                seedLists[seedTail]=nil; seedTail=seedTail-1
            else
                list.index=list.index+1; checked=checked+1
                if o.Parent then
                    addPool(o,list.kind); tryPromote(o,now)
                    -- Depth-first walk keeps only a few parent lists alive.
                    if not (list.kind=="3D" and detector=="Auto" and o:IsA("Model") and (filter.characterRoots[o] or o:FindFirstChildOfClass("Humanoid"))) then
                        seedTail=seedTail+1; seedLists[seedTail]={kind=list.kind,root=o}
                    end
                end
            end
        end
    end
    if seedTail==0 then table.clear(seedLists) end
    if remainingScan<=0 and now>=nextSweep then
        remainingScan=#pool; nextSweep=now+0.025
    end
    while remainingScan>0 and #pool>0 and checked<DISCOVERY_LIMIT and (checked==0 or os.clock()-began<budget) do
        if cursor>#pool then cursor=1 end
        local o=pool[cursor]; cursor=cursor+1
        remainingScan=remainingScan-1; checked=checked+1
        tryPromote(o,now)
    end
    scanChecked=scanChecked+checked
    scanMs=scanMs*0.9+(os.clock()-began)*1000*0.1
end
-- A pending note is retained until it can receive an input or its deadline expires.
-- Queue per note; separate down/up edges across rendered frames.
function filter.observe(o,q,now)
    if detector~="Auto" or poolKind[o]~="GUI" then return end
    local root=filter.guiRoot(o)
    if not root then return end
    if filter.source=="GUI" then
        if root==filter.root then filter.lastGUI=now end
        return
    end
    if q.sourceCounted then return end
    local color=filter.colorLane(o,"GUI")
    if color~=q.lane and color~=filter.sharedCyan and root~=filter.labelRoot then return end
    q.sourceCounted=true
    local ev=filter.evidence[root]
    if not ev or now-ev.t>1.5 then ev={n=0,lanes={},t=now}; filter.evidence[root]=ev end
    ev.n=ev.n+1; ev.lanes[q.lane]=true; ev.t=now
    local n=0; for _ in pairs(ev.lanes) do n=n+1 end
    if ev.n>=3 and (n>=2 or root==filter.labelRoot) then
        filter.source="GUI"; filter.root=root; filter.lastGUI=now
        -- Invalidate only queued inputs from the competing source; never clear lane layout.
        for _,list in pairs(pending) do
            for _,h in ipairs(list) do
                if poolKind[h.o]~="GUI" or filter.guiRoot(h.o)~=root then h.q.hit=true; h.q.pendingHit=nil end
            end
        end
    end
end
local function queueHit(o,q,lane,hold,trailing,speed,remaining,now)
    if q.hit or q.queued then return end
    if autoScan then
        local matched,color=filter.match(o,poolKind[o],lane,true)
        if not matched then filter.rejected=filter.rejected+1; return end
        if color==filter.sharedCyan then
            filter.starQueued=filter.starQueued+1
            if lane~=4 or now<filter.starUntil then filter.starUntil=now+0.85 end
        end
    end
    q.queued=true
    if q.skip then q.hit=true; stats.skipped=stats.skipped+1; return end
    local list=pending[lane]
    if not list then list={}; pending[lane]=list end
    local due=now+remaining/math.max(speed,1)
    local h={o=o,q=q,hold=hold,trailing=trailing,speed=speed,due=due,
        deadline=math.max(now+0.025,due+MAX_PENDING_AGE),sampleTime=now}
    local i=#list+1
    while i>1 and list[i-1].due>h.due do list[i]=list[i-1]; i=i-1 end
    list[i]=h; q.pendingHit=h
    if #list>1 then stats.overlap=stats.overlap+1 end
end
local function dispatch(now,lead)
    for lane=1,5 do
        if not enabled then return end
        local list=pending[lane]
        local a=active[lane]
        while list and list[1] and (list[1].deadline<now or list[1].q.hit) do
            local h=table.remove(list,1)
            if not h.q.hit then stats.expired=stats.expired+1; h.q.hit=true end
            h.q.pendingHit=nil
        end
        local h=list and list[1]
        if a and not a.hold and frameId>a.pressFrame and (now>=a.untilTime or (h and h.due<=now+0.012)) then
            if not releaseLane(lane,false) then return end
            a=nil
            -- A queued rapid note can be sent after the up event, but never during a sustain.
        end
        if h and not a and releasedFrame[lane]~=frameId and h.due<=now+(lead or timing.inputLookahead) then
            table.remove(list,1)
            if press(lane,h,now) then
                h.q.hit=true; h.q.pendingHit=nil; lastHit[lane]=now
                if now>h.due then stats.late=stats.late+1 end
            end
        end
    end
end
function timing.reviseDue(q,estimated,now)
    local h=q.pendingHit
    if not h or q.hit then return end
    -- Do not keep postponing notes already within the next input frame.
    if h.due<=now+timing.inputLookahead then return end
    local change=math.clamp(estimated-h.due,-0.025,0.025)
    if math.abs(change)<0.001 then return end
    h.due=h.due+change*0.55
    h.deadline=h.due+MAX_PENDING_AGE
    local list=pending[q.lane]
    if not list then return end
    for i=1,#list do
        if list[i]==h then
            while i>1 and list[i-1].due>h.due do list[i]=list[i-1]; i=i-1 end
            while i<#list and list[i+1].due<h.due do list[i]=list[i+1]; i=i+1 end
            list[i]=h; break
        end
    end
end
local function sampleNote(o,c,s,lane,now,dt,seen)
    seen[o]=true; visibleCount=visibleCount+1
    local hold=s.Y>s.X*HOLD_RATIO
    local leading=c.Y+(hold and s.Y/2 or 0)
    local trailing=c.Y-(hold and s.Y/2 or 0)
    local a=active[lane]
    local q=tracked[o]
    if not q or q.lane~=lane or (q.leading and leading<q.leading-laneGap*0.55 and not (a and a.owner==o and a.hold)) then
        if q and q.pendingHit then q.hit=true; q.pendingHit=nil end
        q={lane=lane,moves=0,travel=0}; tracked[o]=q
    end
    local sampleDt=q.sampleTime and math.max(now-q.sampleTime,0.001) or math.max(dt,0.001)
    q.sampleTime=now
    -- The front and tail can change independently when the game clips a held note.
    local dy=q.leading and leading-q.leading or 0
    local dx=q.x and math.abs(c.X-q.x) or 0
    if dy>0.08 and dy<laneGap*math.max(2,sampleDt*75) and dx<laneGap*0.12 then
        q.moves=q.moves+1; q.travel=q.travel+dy
        local motionDt=q.lastMotion and math.max(now-q.lastMotion,0.001) or sampleDt
        local v=dy/motionDt
        q.lastMotion=now; q.speed=q.speed and (q.speed*0.6+v*0.4) or v
        if q.moves>=2 and q.travel>=laneGap*0.055 then
            local prev=laneSpeed[lane]
            if prev then prev.v=prev.v*0.8+q.speed*0.2; prev.t=now else laneSpeed[lane]={v=q.speed,t=now} end
        end
    elseif dy< -math.max(1,laneGap*0.025) or dx>laneGap*0.16 then
        q.moves=0; q.travel=0; q.speed=nil; q.lastMotion=nil
    end
    if q.jitter==nil then q.jitter=0 end
    local speed=q.speed or 0
    if hold and speed>0 then q.sustain=true end
    if q.pendingHit and not q.hit then
        local h=q.pendingHit
        -- Keep an established sustain even if its head/body graphic is clipped.
        if hold or not h.hold then
            h.trailing=trailing; h.sampleTime=now
            if speed>0 then h.speed=speed end
        end
        if hold then h.hold=true end
    end
    local raw=targets[lane].Y-leading
    local remaining=raw-speed*(offset-q.jitter)/1000
    local prior=laneSpeed[lane]
    local quick=q.moves>=1 and q.travel>=laneGap*0.035 and prior and now-prior.t<0.75
        and speed>=prior.v*0.45 and speed<=prior.v*2.2 and math.abs(raw)<laneGap*0.8
    local isMoving=(q.moves>=2 and q.travel>=laneGap*0.055 or quick) and speed>0
    q.confirmed=isMoving
    if isMoving then
        if q.skip==nil then
            q.skip,q.jitter=chooseTiming(now)
            remaining=raw-speed*(offset-q.jitter)/1000
        end
        filter.observe(o,q,now)
        movingCount=movingCount+1; lastActivity=now
        local lead=speed*timing.queueHorizon
        if q.queued and not q.hit and dy>=0 then timing.reviseDue(q,now+remaining/math.max(speed,1),now) end
        local lateWindow=math.min(laneGap*2.5,math.max(4,speed*0.065,speed*math.min(sampleDt*2.5,0.090)))
        local crossed=q.remaining and q.remaining>lead and remaining<=lead
        local near=remaining<=lead and remaining>=-lateWindow
        if not q.hit and not q.queued and dy>=0 and (near or (crossed and remaining>=-lateWindow)) then
            queueHit(o,q,lane,hold,trailing,speed,remaining,now)
        end
    end
    if a and a.owner==o and a.hold then
        a.lastSeen=now
        -- A clipped/hidden body is not evidence that its tail has arrived.
        -- Accept only geometrically plausible tail movement against the predicted rate.
        local tail=trailing
        local elapsed=math.max(now-a.tailSample,0.001)
        local v=math.max(a.tailSpeed or speed,1)
        local expected=a.lastTail+v*elapsed
        local plausibleTail=hold and math.abs(tail-expected)<=math.max(laneGap*0.22,v*elapsed*0.7)
        if plausibleTail then
            local d=tail-a.lastTail
            if d>0.05 then
                local measured=d/elapsed
                if measured>=v*0.45 and measured<=v*2 then
                    a.tailSpeed=v*0.85+measured*0.15
                    a.lastTail=tail; a.tailSample=now; a.lastTailMotion=now
                    a.tailConfirmed=a.tailConfirmed+1
                    local estimate=now+(targets[lane].Y-tail)/a.tailSpeed
                    -- Bound abrupt ETA corrections; avoid premature release due to shrinking graphics.
                    local correction=math.clamp(estimate-a.tailTime,-0.035,0.12)
                    a.tailTime=math.min(a.hardEnd,a.tailTime+correction*0.35)
                    if tail>=targets[lane].Y and now>=a.initialTailTime-0.045 and a.tailConfirmed>=2 then
                        a.tailTime=math.min(a.tailTime,now)
                    end
                end
            end
        end
    end
    q.y,q.x,q.leading,q.remaining=c.Y,c.X,leading,remaining
    return q
end
local function finishStep(now,seen)
    if now>=nextCleanup then
        nextCleanup=now+0.10
        for o,q in pairs(tracked) do
            if not seen[o] then
                local a=active[q.lane]
                if not (a and a.owner==o and a.hold) and (not o.Parent or now-(q.sampleTime or 0)>0.18) then tracked[o]=nil end
            end
        end
    end
    for lane,a in pairs(active) do
        if a.hold and (now>=a.hardEnd or now>=a.tailTime+HOLD_RELEASE_PAD) then
            if not seen[a.owner] or now-a.lastTailMotion>0.12 then stats.tailFallback=stats.tailFallback+1 end
            if not releaseLane(lane,true) then return end
        end
    end
    if now-lastUI>1.0 and enabled then
        lastUI=now
        if movingCount>0 then lastStatus="Tracking: "..movingCount.." moving / "..visibleCount.." visible"
        elseif visibleCount>0 then lastStatus="Scanning: "..visibleCount.." objects; no confirmed motion"
        else lastStatus="No note objects found. Try GUI/3D or check lane positions." end
        if refreshUI then refreshUI() end
    end
end
-- Predict only the next *observation*, never a hit, from the last observed motion.
-- Keep near notes and sustain owners on the fast path.  A frame gap invalidates
-- deferred observations, so a stalled frame cannot leave stale sleep deadlines.
local function sampleDelay(q,now,dt)
    if not q or not q.confirmed or not q.speed or q.speed<=0 then return 0 end
    local raw=targets[q.lane].Y-q.leading
    local jitterLead=math.max(0,offset-(q.jitter or 0))/1000
    local eta=raw/q.speed-jitterLead
    local guard=timing.queueHorizon+math.max(0.012,timing.frameCadence*2)
    if q.pendingHit then eta=q.pendingHit.due-now; guard=math.max(0.025,timing.frameCadence*2) end
    if eta<=guard then return 0 end
    return math.min(0.085,math.max(0,(eta-guard)*0.45))
end
local function stepAuto(dt)
    local now=os.clock(); local seen=seenScratch; table.clear(seen)
    if filter.source=="GUI" and (not filter.root or not filter.root.Parent or now-filter.lastGUI>5) then
        filter.source=nil; filter.root=nil; table.clear(filter.evidence)
    end
    visibleCount=0; movingCount=0; trackedCount=0; sampledCount=0; deferredCount=0
    local gap=dt>MAX_FRAME_GAP
    for o,promotedAt in pairs(promoted) do
        if not enabled then return end
        trackedCount=trackedCount+1
        local old=tracked[o]
        local owner=old and active[old.lane]
        local holding=owner and owner.owner==o and owner.hold
        local allowed=holding or filter.allowed(o,poolKind[o],now)
        if not allowed then
            if old and old.pendingHit then old.hit=true; old.pendingHit=nil end
            promoted[o]=nil; tracked[o]=nil; retryAt[o]=now+0.25
        end
        local defer=old and not holding and not old.hit and old.nextSample and now<old.nextSample and o.Parent
        -- After a gap, do not force every distant object through expensive geometry.
        -- Wake only notes that could be close to the judgement line now.
        if defer and gap and old.confirmed and old.speed and old.speed>0 then
            local eta=(targets[old.lane].Y-old.leading)/old.speed-(now-(old.sampleTime or now))
            if eta<=timing.queueHorizon+timing.frameCadence*2 then defer=false end
        end
        if not allowed then
            -- Source no longer belongs to the active interface.
        elseif defer then
            seen[o]=true; visibleCount=visibleCount+1; deferredCount=deferredCount+1
            if old.confirmed then movingCount=movingCount+1 end
        else
            sampledCount=sampledCount+1
            local c,s=autoGeometry(o)
            local recycled=old and c and s and old.leading and
                c.Y+(s.Y>s.X*HOLD_RATIO and s.Y/2 or 0)<old.leading-laneGap*0.55
            if old and old.hit and not recycled and not holding then
                if c then retired[o]=c.Y else local _,y=cheapPosition(o); if y then retired[o]=y end end
                promoted[o]=nil; retryAt[o]=nil; tracked[o]=nil
            else
                local lane=plausible(c,s)
                if c and s and holding then lane=old.lane end
                if lane and not holding then
                    local match=filter.match(o,poolKind[o],lane,recycled or (old and old.lane~=lane))
                    -- A confirmed note cannot change lanes simply because the camera moves.
                    if not match or (old and old.confirmed and old.lane~=lane and not recycled) then
                        if old and old.pendingHit then old.hit=true; old.pendingHit=nil end
                        if old then tracked[o]=nil end
                        filter.rejected=filter.rejected+1; lane=nil
                    end
                end
                if lane then
                    local q=sampleNote(o,c,s,lane,now,dt,seen)
                    local a=active[lane]
                    -- Stationary candidates cost real geometry calls too. Recheck
                    -- briefly later, except near the judgement line or when queued.
                    local delay=sampleDelay(q,now,dt)
                    if not q.confirmed and q.moves==0 and math.abs(targets[lane].Y-q.leading)>laneGap*1.5
                        and not q.queued and not (a and a.owner==o) then
                        delay=0.020
                    end
                    q.nextSample=now+delay
                    if now-(q.lastMotion or promotedAt)>0.65 and not (a and a.owner==o) and not (q.queued and not q.hit) then
                        promoted[o]=nil; retryAt[o]=now+0.12; seen[o]=nil
                    end
                elseif not holding then
                    promoted[o]=nil; retryAt[o]=now+0.06
                end
            end
        end
    end
    if enabled then finishStep(now,seen) end
end
local function step(dt)
    if enabled and autoScan then stepAuto(dt); return end
    if not enabled or not template then return end
    if not template.root or not template.root.Parent then stop("Note container changed; recapture with "..binds.name("Capture").."."); return end
    local now=os.clock(); local seen=seenScratch; table.clear(seen); visibleCount=0; movingCount=0
    for o in pairs(candidates) do
        if not enabled then return end
        local c,s=geometry(o)
        if c and s and closeSize(s.X,template.size.X,2.1) and s.Y<=laneGap*40 then
            local lane=nearestLane(c.X)
            local q=tracked[o]; local a=q and active[q.lane]
            if a and a.owner==o and a.hold then lane=q.lane end
            if lane then sampleNote(o,c,s,lane,now,dt,seen) end
        end
    end
    if enabled then finishStep(now,seen) end
end

-- GUI: black/red compact tabbed settings.
local function make(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props or {}) do o[k]=v end
    o.Parent=parent; return o
end
local palette={bg=Color3.fromRGB(11,11,13),card=Color3.fromRGB(16,16,19),text=Color3.fromRGB(231,229,232),muted=Color3.fromRGB(147,144,152),accent=Color3.fromRGB(109,18,30),red=Color3.fromRGB(198,29,49),border=Color3.fromRGB(43,40,45)}
local screen=make("ScreenGui",playerGui,{Name="RhythmV3V21Panel",ResetOnSpawn=false,IgnoreGuiInset=false,DisplayOrder=1000,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local panel=make("Frame",screen,{Size=UDim2.fromOffset(506,480),Position=UDim2.fromOffset(18,80),BackgroundColor3=palette.bg,BorderSizePixel=0,Active=true})
local ui={tabs={},pages={},modes={},sliders={},lanes={}}
function ui.stroke(o,color)
    return make("UIStroke",o,{Color=color or palette.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
ui.stroke(panel)
-- One shared tooltip, positioned only on mouse enter. No render-step work.
ui.help={
    ["–"]="Hide the panel without changing the current Note Assist state.",
    ["×"]="Unload RhythmHub, release active keys and disconnect its listeners.",
    RHYTHMHUB="Show or hide the panel. This badge reports runtime state and FPS.",
    ["◇ Rhythm"]="Open Note Assist, mode selection, density settings and judgment ratios.",
    ["◇ Highway"]="Open timing offset, detector and lane calibration controls.",
    ["◇ Diagnostics"]="View tracking workload, FPS, frame gaps, input and Starstrike status.",
    ["◇ Preference"]="Reset settings or calibration, hide the panel, or unload.",
    ["◇ Keybinds"]="Customize every keyboard shortcut, including the menu key.",
    ["Keyboard Shortcuts"]="Click a binding and press a keyboard key. Esc cancels. Note keys are reserved.",
    ["Reset keybinds"]="Restore all default shortcuts, including RightShift for the menu.",
    ["Enable Note Assist"]="Turn automatic note input on or off. It waits for lanes when needed.",
    ["Assist Hotkey"]="The keyboard shortcut that toggles Note Assist.",
    ["[F6]"]="Click and press a keyboard key to bind Note Assist. Esc cancels.",
    ["Assist Mode"]="Choose a fixed judgment preset or your saved Custom ratios.",
    Legit="Targets 90% Perfect, 6% Great, 2% Good, 1% OK and 1% Miss before density adjustment.",
    Perfect="Targets 100% Perfect with no intentional timing variation. Actual ratings may differ.",
    Casual="Targets 30% Perfect, 25% Great, 25% Good, 12% OK and 8% Miss before density adjustment.",
    Custom="Restore your saved custom judgment ratios. Editing a preset slider also switches to Custom.",
    ["Smart Judgment (Density)"]="Adjusts non-Perfect timing targets based on recent recognized notes per second.",
    ["Easy Ceiling (NPS)"]="Density at or below which Smart Judgment leaves the selected ratios unchanged.",
    ["Dense Peak (NPS)"]="Density at which Smart Judgment reaches its maximum configured adjustment.",
    ["Dense Chaos Scale"]="Strength of the density adjustment. At 0%, it has no effect.",
    ["Use Judgment Sliders"]="Switch to saved Custom ratios, or return to the last named preset.",
    ["Timing Offset (ms)"]="Shift scheduled input timing. Positive values hit earlier; negative values hit later.",
    ["Detect: Auto"]="Cycle Auto, GUI-only and 3D-only recognition. Changing this restarts detection.",
    ["Auto lanes / recalibrate"]="Request automatic detection of the five lane positions.",
    ["Estimate lanes / F7 backup"]="Estimate lane positions from the viewport. The manual lane shortcut is configurable in Keybinds.",
    ["Manual note capture [F4]"]="Capture a moving note manually if automatic recognition cannot find it.",
    ["Test X input"]="Pause assist and send a test X press to check the input backend.",
    ["Reset judgment settings"]="Restore default custom ratios and density controls; select Perfect.",
    ["Reset calibration [F9]"]="Clear lane calibration and tracking; restart automatic calibration.",
    ["Hide panel [F5]"]="Hide the settings panel without unloading the script.",
    ["Unload [F10]"]="Stop assist and remove the GUI and its event connections.",
    ["Note Assist"]="Settings for enabling assist and selecting a timing judgment mode.",
    ["Judgment Ratios"]="The five timing targets sum to 100%. Drag a bar to edit Custom ratios.",
    ["Timing & Sustains"]="Input timing, note detection, lane calibration and hold support.",
    ["Live diagnostics"]="Performance and recognition counters; these are not confirmed game scores.",
    Preferences="Settings reset, panel visibility and unload controls.",
    ["Targets only; actual game ratings may vary."]="Percentages describe chosen timing targets, not guaranteed score results.",
    ["Automatic holds, rapid taps and Starstrike"]="These recognition features are already included and remain enabled.",
    ["F8 is a secondary assist toggle."]="The secondary assist shortcut can be changed in Keybinds.",
}
ui.judgmentHelp={
    Perfect="Share of notes targeted at the exact timing point.",
    Great="Share targeted with a small timing offset (15–30 ms).",
    Good="Share targeted with a moderate timing offset (32–60 ms).",
    OK="Share targeted with a larger timing offset (68–105 ms).",
    Miss="Share intentionally skipped by the selected timing profile.",
}
ui.tooltip=make("TextLabel",screen,{Name="RhythmHelp",Visible=false,Active=false,Selectable=false,BackgroundColor3=palette.bg,BorderSizePixel=0,TextColor3=palette.text,TextSize=12,Font=Enum.Font.Code,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,Size=UDim2.fromOffset(304,54),ZIndex=100})
ui.stroke(ui.tooltip,palette.red)
make("UIPadding",ui.tooltip,{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8),PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,4)})
function ui.hideHint()
    ui.hovered=nil; ui.tooltip.Visible=false
end
function ui.hint(o,description)
    if not description then return end
    table.insert(connections,o.MouseEnter:Connect(function()
        if not alive then return end
        local origin=screen.AbsolutePosition
        local bounds=screen.AbsoluteSize
        local pos=o.AbsolutePosition-origin
        local width=math.max(1,math.min(304,bounds.X-8))
        local height=54
        local x=math.clamp(pos.X,4,math.max(4,bounds.X-width-4))
        local y=pos.Y+o.AbsoluteSize.Y+4
        if y+height>bounds.Y then y=math.max(4,pos.Y-height-4) end
        ui.hovered=o
        ui.tooltip.Text=description
        ui.tooltip.Size=UDim2.fromOffset(width,height)
        ui.tooltip.Position=UDim2.fromOffset(x,y)
        ui.tooltip.Visible=true
    end))
    table.insert(connections,o.MouseLeave:Connect(function()
        if ui.hovered==o then ui.hideHint() end
    end))
end
table.insert(connections,panel:GetPropertyChangedSignal("Visible"):Connect(function()
    ui.hideHint()
    if not panel.Visible and binds.waiting then binds.waiting=nil; binds.message="Binding cancelled." end
end))
function ui.label(parent,text,x,y,w,h,size,color)
    local l=make("TextLabel",parent,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=size or 13,TextColor3=color or palette.text,TextXAlignment=Enum.TextXAlignment.Left})
    if ui.help[text] then ui.hint(l,ui.help[text]) end
    return l
end
function ui.button(parent,text,x,y,w,h,callback)
    local b=make("TextButton",parent,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=palette.card,BorderSizePixel=0,Font=Enum.Font.Code,TextSize=13,TextColor3=palette.text,AutoButtonColor=true})
    ui.stroke(b)
    table.insert(connections,b.Activated:Connect(callback)); ui.hint(b,ui.help[text]); return b
end
local title=ui.label(panel,"RHYTHMHUB  /  V21",12,0,405,34,15); title.Active=true
ui.hint(title,"Drag this title bar to move the RhythmHub panel.")
ui.button(panel,"–",442,5,25,24,function() panel.Visible=false end)
ui.button(panel,"×",473,5,25,24,function() unload() end)
local show=ui.button(screen,"RHYTHMHUB",18,12,280,25,function() panel.Visible=not panel.Visible; if refreshUI then refreshUI() end end)
local function refreshDiagnostics()
    if not alive then return end
    local state=runtimeError and "ERROR" or (enabled and (movingCount>0 and "TRACKING" or "SCANNING") or (armed and "ARMED" or "OFF"))
    show.Text="V21 | "..state.." | "..fps.." FPS"
    show.TextColor3=runtimeError and palette.red or palette.text
    if not panel.Visible then return end
    ui.status.Text=state.." | "..fps.." FPS | "..#targets.."/5 lanes"
    ui.diagnostic.Text=string.format("State: %s\nFPS: %d\nLanes: %d/5 (%s)\nMoving: %d / %d\nHits: %d | Skips: %d\nHolds: %d/%d | Expired: %d\nTrack: %.2f ms | Peak: %.1f ms\nWorst gap: %.0f ms (%d)\nRetries: %d | Rejects: %d\nStarstrike: %s | Cyan: %d\nInput: %s\n%s",state,fps,#targets,filter.source or laneSource,movingCount,trackedCount,stats.attempts,stats.skipped,stats.completed,stats.holds,stats.expired,trackMs,peakWorkMs,longestGap,stats.gaps,detectorRetries,filter.mismatches,os.clock()<filter.starUntil and "ACTIVE" or "Normal",filter.starQueued,testState,lastStatus)
end
make("Frame",panel,{Position=UDim2.fromOffset(143,35),Size=UDim2.fromOffset(1,437),BackgroundColor3=palette.border,BorderSizePixel=0})
function ui.selectTab(name)
    ui.hideHint()
    for n,p in pairs(ui.pages) do p.Visible=n==name; ui.tabs[n].BackgroundColor3=n==name and palette.accent or palette.bg end
end
function ui.page(name,index,height)
    local p=make("ScrollingFrame",panel,{Position=UDim2.fromOffset(153,42),Size=UDim2.fromOffset(344,402),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=palette.red,CanvasSize=UDim2.fromOffset(0,height),ScrollingDirection=Enum.ScrollingDirection.Y,Visible=false})
    ui.pages[name]=p
    table.insert(connections,p:GetPropertyChangedSignal("CanvasPosition"):Connect(ui.hideHint))
    ui.tabs[name]=ui.button(panel,"◇ "..name,8,43+(index-1)*36,127,30,function() ui.selectTab(name) end)
    ui.tabs[name].TextXAlignment=Enum.TextXAlignment.Left
    return p
end
function ui.section(p,name,y)
    local l=ui.label(p,name,2,y,326,22,13)
    l.TextColor3=palette.muted
    make("Frame",p,{Position=UDim2.fromOffset(2,y+22),Size=UDim2.fromOffset(326,1),BackgroundColor3=palette.border,BorderSizePixel=0})
end
function ui.check(p,name,y,callback)
    local b=ui.button(p,"",2,y,326,25,callback)
    b.TextXAlignment=Enum.TextXAlignment.Left
    local mark=make("Frame",b,{Position=UDim2.fromOffset(306,5),Size=UDim2.fromOffset(14,14),BackgroundColor3=palette.bg,BorderSizePixel=0})
    ui.stroke(mark,palette.red)
    local inner=make("Frame",mark,{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(8,8),BackgroundColor3=palette.red,BorderSizePixel=0})
    b.Text="  "..name
    ui.hint(b,ui.help[name])
    return inner
end
function ui.slider(p,name,y,lo,hi,step,read,write,format)
    local b=make("TextButton",p,{Text="",Position=UDim2.fromOffset(2,y),Size=UDim2.fromOffset(326,22),BackgroundColor3=palette.bg,BorderSizePixel=0,AutoButtonColor=false,Active=true})
    ui.stroke(b)
    ui.hint(b,ui.judgmentHelp[name] or ui.help[name])
    local fill=make("Frame",b,{Size=UDim2.fromScale(0,1),BackgroundColor3=palette.accent,BorderSizePixel=0})
    local l=ui.label(b,name,6,0,239,22,12); l.ZIndex=3
    local v=ui.label(b,"",242,0,77,22,12); v.TextXAlignment=Enum.TextXAlignment.Right; v.ZIndex=3
    local function update(x)
        local n=lo+(hi-lo)*math.clamp((x-b.AbsolutePosition.X)/math.max(1,b.AbsoluteSize.X),0,1)
        write(math.clamp(math.floor(n/step+0.5)*step,lo,hi))
        if refreshUI then refreshUI() end
    end
    table.insert(connections,b.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 then ui.dragSlider=update; update(input.Position.X) end
    end))
    table.insert(ui.sliders,function()
        local n=read()
        fill.Size=UDim2.fromScale(math.clamp((n-lo)/(hi-lo),0,1),1)
        v.Text=string.format(format,n)
    end)
end
table.insert(connections,UIS.InputChanged:Connect(function(i)
    if ui.dragSlider and i.UserInputType==Enum.UserInputType.MouseMovement then ui.dragSlider(i.Position.X) end
end))
table.insert(connections,UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then ui.dragSlider=nil end
end))
do
    local p=ui.page("Rhythm",1,492)
    ui.section(p,"Note Assist",0)
    ui.enabledMark=ui.check(p,"Enable Note Assist",29,toggle)
    ui.label(p,"Assist Hotkey",6,60,220,24,12)
    ui.hotkey=ui.button(p,"[F6]",210,60,118,23,function() binds.begin("Assist") end)
    ui.label(p,"Assist Mode",6,87,318,19,12)
    for i,n in ipairs({"Legit","Perfect","Casual","Custom"}) do
        local m=n
        ui.modes[n]=ui.button(p,n,2+(i-1)*82,110,80,24,function() assist.select(m); status("Mode: "..m.." (new notes)") end)
    end
    ui.smartMark=ui.check(p,"Smart Judgment (Density)",145,function() assist.smart=not assist.smart; refreshUI() end)
    ui.slider(p,"Easy Ceiling (NPS)",177,0.5,15,0.5,function() return assist.easy end,function(v) assist.easy=math.min(v,assist.peak-0.5) end,"%.1f")
    ui.slider(p,"Dense Peak (NPS)",205,1,25,0.5,function() return assist.peak end,function(v) assist.peak=math.max(v,assist.easy+0.5) end,"%.1f")
    ui.slider(p,"Dense Chaos Scale",233,0,100,1,function() return assist.chaos end,function(v) assist.chaos=v end,"%d%%")
    ui.section(p,"Judgment Ratios",260)
    ui.ratioMark=ui.check(p,"Use Judgment Sliders",289,function() assist.select(mode=="Custom" and assist.lastPreset or "Custom"); refreshUI() end)
    for i,n in ipairs({"Perfect","Great","Good","OK","Miss"}) do
        local j=i
        ui.slider(p,n,321+(i-1)*28,0,100,1,function() return assist.rates(mode)[j] end,function(v) assist.editRatio(j,v) end,"%d%%")
    end
    ui.label(p,"Targets only; actual game ratings may vary.",4,464,325,20,11,palette.muted)
end
do
    local p=ui.page("Highway",2,330)
    ui.section(p,"Timing & Sustains",0)
    ui.slider(p,"Timing Offset (ms)",31,-200,200,5,function() return offset end,function(v) offset=v end,"%+d")
    ui.detector=ui.button(p,"Detect: Auto",2,64,326,28,function()
        detector=detector=="Auto" and "GUI" or (detector=="GUI" and "3D" or "Auto")
        stop("Detector changed. Rescanning.",true); disconnectWatchers(); template=nil; autoScan=true; if armed and #targets==5 then startTracking() end; refreshUI()
    end)
    ui.button(p,"Auto lanes / recalibrate",2,100,326,28,function()
        if not autoLanes then reset() else nextCalibrate=0; layoutDirty=true; layoutMisses=0; status("Searching for lane labels.") end
    end)
    binds.dynamic.estimate=ui.button(p,"Estimate lanes / F7 backup",2,136,326,28,function() viewportFallback(true) end)
    binds.dynamic.capture=ui.button(p,"Manual note capture [F4]",2,172,326,28,capture)
    for i=1,5 do
        local l=ui.label(p,names[i],5+(i-1)*65,213,63,25,12,colors[i]); ui.lanes[i]=l
        ui.hint(l,"Lane "..names[i]..": OK means calibrated; HOLD means a sustained input is active.")
    end
    ui.label(p,"Automatic holds, rapid taps and Starstrike",4,249,325,21,11,palette.muted)
end
do
    local p=ui.page("Diagnostics",3,400)
    ui.section(p,"Live diagnostics",0)
    ui.diagnostic=ui.label(p,"",4,29,326,300,12); ui.diagnostic.TextYAlignment=Enum.TextYAlignment.Top; ui.diagnostic.TextWrapped=true
    ui.hint(ui.diagnostic,"Track/Peak measure script workload; Worst gap measures interruptions. Hits count attempted inputs.")
    ui.button(p,"Test X input",2,340,326,29,function()
        stop(); inputError=nil; inputBackend=nil; testState="Testing X..."
        if send(1,true) then
            testState="X sent via "..tostring(inputBackend).."; verify in game"
            task.delay(0.10,function() if alive then send(1,false) end end)
            status(testState)
        else inputBackend=nil; testState="FAILED: "..tostring(inputError); status(testState) end
    end)
end
do
    local p=ui.page("Preference",4,310)
    ui.section(p,"Preferences",0)
    ui.button(p,"Reset judgment settings",2,32,326,28,function()
        assist.ratios={55,26,11,5,3}; assist.smart=false; assist.easy=3.5; assist.peak=10; assist.chaos=100; assist.select("Perfect"); refreshUI()
    end)
    binds.dynamic.reset=ui.button(p,"Reset calibration [F9]",2,70,326,28,reset)
    binds.dynamic.menu=ui.button(p,"Hide panel [F5]",2,108,326,28,function() panel.Visible=false end)
    binds.dynamic.unload=ui.button(p,"Unload [F10]",2,146,326,28,function() unload() end)
    binds.dynamic.secondary=ui.label(p,"F8 is a secondary assist toggle.",4,190,326,20,12,palette.muted)
end
do
    local p=ui.page("Keybinds",5,388)
    ui.section(p,"Keyboard Shortcuts",0)
    for i,id in ipairs(binds.order) do
        local action=id
        local y=30+(i-1)*34
        local l=ui.label(p,binds.labels[id],5,y,195,27,12)
        ui.hint(l,"Click the binding to assign a new key for "..binds.labels[id]..".")
        local b=ui.button(p,"",207,y,121,27,function() binds.begin(action) end)
        ui.hint(b,"Press any available keyboard key, including Shift, Ctrl, letters or numbers. Esc cancels.")
        binds.buttons[id]=b
    end
    ui.button(p,"Reset keybinds",2,272,326,28,function()
        binds.values=table.clone(binds.defaults); binds.waiting=nil; binds.message="Default shortcuts restored."; binds.save(); refreshUI()
    end)
    binds.notice=ui.label(p,"",4,309,322,58,12,palette.muted)
    binds.notice.TextWrapped=true; binds.notice.TextYAlignment=Enum.TextYAlignment.Top
end
ui.status=ui.label(panel,"",10,451,484,22,12,palette.muted)
ui.hint(ui.status,"Live assist state, approximate FPS and number of calibrated lanes.")
ui.selectTab("Rhythm")
refreshUI=function()
    if not alive then return end
    if panel.Visible then
        ui.enabledMark.Visible=armed
        ui.smartMark.Visible=assist.smart
        ui.ratioMark.Visible=assist.useRatios or mode=="Custom"
        ui.hotkey.Text=binds.waiting=="Assist" and "[Press key]" or "["..binds.name("Assist").."]"
        for id,b in pairs(binds.buttons) do
            b.Text=binds.waiting==id and "[Press key]" or "["..binds.name(id).."]"
            b.BackgroundColor3=binds.waiting==id and palette.accent or palette.card
        end
        binds.notice.Text=binds.message
        binds.dynamic.estimate.Text="Estimate lanes / "..binds.name("Lane").." backup"
        binds.dynamic.capture.Text="Manual note capture ["..binds.name("Capture").."]"
        binds.dynamic.reset.Text="Reset calibration ["..binds.name("Reset").."]"
        binds.dynamic.menu.Text="Hide panel ["..binds.name("Menu").."]"
        binds.dynamic.unload.Text="Unload ["..binds.name("Unload").."]"
        binds.dynamic.secondary.Text=binds.name("Secondary").." is a secondary assist toggle."
        for n,b in pairs(ui.modes) do b.BackgroundColor3=n==mode and palette.accent or palette.card end
        for _,f in ipairs(ui.sliders) do f() end
        ui.detector.Text="Detect: "..detector
        for i,b in ipairs(ui.lanes) do b.Text=names[i]..(active[i] and active[i].hold and " HOLD" or (targets[i] and " OK" or "")) end
    end
    refreshDiagnostics()
end
-- Drag by title bar; configured menu shortcut toggles visibility.
local dragStart,dragPos,dragging
local function connect(signal,callback) table.insert(connections,signal:Connect(callback)) end
connect(title.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true; dragStart=input.Position; dragPos=panel.Position end
end)
connect(UIS.InputChanged,function(input)
    if dragging and input.UserInputType==Enum.UserInputType.MouseMovement then
        local d=input.Position-dragStart
        panel.Position=UDim2.new(dragPos.X.Scale,dragPos.X.Offset+d.X,dragPos.Y.Scale,dragPos.Y.Offset+d.Y)
    end
end)
connect(UIS.InputEnded,function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
unload=function()
    if not alive then return end
    stop(); alive=false; disconnectWatchers()
    for _,c in ipairs(connections) do c:Disconnect() end
    screen:Destroy()
    if env.RhythmV3V21Unload==unload then env.RhythmV3V21Unload=nil end
end
env.RhythmV3V21Unload=unload
connect(UIS.InputBegan,function(input,processed)
    if input.UserInputType~=Enum.UserInputType.Keyboard or UIS:GetFocusedTextBox() then return end
    local k=input.KeyCode
    if binds.waiting then
        binds.assign(k); refreshUI()
        return
    end
    for i,code in ipairs(keys) do if k==code and not keySeen[names[i]] then keySeen[names[i]]=true; refreshDiagnostics() end end
    if k==binds.values.Menu then panel.Visible=not panel.Visible; refreshUI()
    elseif k==binds.values.Capture then capture()
    elseif k==binds.values.Lane then captureLane()
    elseif k==binds.values.Assist or k==binds.values.Secondary then toggle()
    elseif k==binds.values.Reset then reset()
    elseif k==binds.values.Unload then unload() end
end)
connect(playerGui.DescendantAdded,function(o)
    cacheLabel(o)
    if enabled and autoScan then addPool(o,"GUI",true) end
end)
connect(workspace.DescendantAdded,function(o)
    if enabled and autoScan then addPool(o,"3D",true) end
end)
connect(playerGui.DescendantRemoving,function(o) labelCache[o]=nil; removePool(o) end)
connect(workspace.DescendantRemoving,removePool)
local function update(now,dt)
    frameCamera=workspace.CurrentCamera; frameInset=GuiService:GetGuiInset()
    filter.cameraCF=frameCamera and frameCamera.CFrame or nil
    table.clear(filter.visibility)
    timing.cadence(dt)
    -- Process existing due inputs before geometry/discovery work.
    if dt<=MAX_FRAME_GAP then dispatch(now) end
    if not enabled then return end
    -- Track at up to 120 Hz; at ordinary low frame rates, sample every frame.
    if now>=nextTracking or dt>=TRACK_INTERVAL then
        local elapsed=lastTracking>0 and now-lastTracking or dt
        lastTracking=now
        if nextTracking==0 or now-nextTracking>TRACK_INTERVAL then nextTracking=now+TRACK_INTERVAL
        else nextTracking=nextTracking+TRACK_INTERVAL end
        local began=os.clock()
        step(elapsed)
        trackMs=trackMs*0.9+(os.clock()-began)*1000*0.1
    end
    if enabled then dispatch(os.clock(),0) end
    if enabled and autoScan and now>=nextDiscovery then
        -- Slow frames reduce the discovery budget, never suspend it entirely.
        nextDiscovery=now+math.min(1/120,timing.frameCadence)
        -- Preserve prompt discovery for new objects while reducing broad scans.
        local budget=(dt>=0.020 or trackMs>1.5) and MIN_DISCOVERY_BUDGET or DISCOVERY_BUDGET
        if priorityHead<=priorityTail then budget=math.max(budget,0.00035) end
        discover(os.clock(),budget)
    end
end
connect(RunService.RenderStepped,function(dt)
    frameCount=frameCount+1; frameId=frameId+1
    local now=os.clock()
    if now-heartbeatAt>=0.5 then
        fps=math.floor(frameCount/math.max(0.001,now-heartbeatAt)+0.5)
        frameCount=0; heartbeatAt=now
        if not enabled then refreshDiagnostics() end
    end
    if lastFrameTime>0 and now-lastFrameTime>MAX_FRAME_GAP then
        stats.gaps=stats.gaps+1
        longestGap=math.max(longestGap,(now-lastFrameTime)*1000)
    end
    lastFrameTime=now
    local workStart=os.clock()
    if enabled then
        local ok,err=pcall(update,now,dt)
        if not ok then
            detectorRetries=detectorRetries+1; consecutiveErrors=consecutiveErrors+1
            runtimeError=tostring(err)
            lastStatus="Detector retry: "..runtimeError
            if now-lastDetectorWarning>=2 then
                lastDetectorWarning=now; warn("[Rhythm V21] "..runtimeError)
            end
            -- Do not clear the layout/queues for a one-off geometry error.
            -- Repeated faults are surfaced and stopped rather than spinning forever.
            if consecutiveErrors>=12 then frameCamera=nil; frameInset=nil; filter.cameraCF=nil; stop("Repeated detector error: "..runtimeError); return end
        else
            consecutiveErrors=0; runtimeError=nil
        end
    end
    if not enabled then table.clear(filter.visibility) end
    local calOk,calErr=pcall(calibrateAuto,now)
    if not calOk then
        -- Keep the last usable lane layout on transient calibration errors.
        nextCalibrate=now+1; lastStatus="Calibration retry: "..tostring(calErr)
        layoutMisses=layoutMisses+1
        if autoLanes and armed and #targets<5 and layoutMisses>=5 then pcall(viewportFallback,true) end
    end
    peakWorkMs=math.max(peakWorkMs,(os.clock()-workStart)*1000)
    frameCamera=nil; frameInset=nil; filter.cameraCF=nil
end)
refreshUI()
print("[Rhythm V21] Loaded. Live GUI and diagnostics ready. See Keybinds for current shortcuts.")
