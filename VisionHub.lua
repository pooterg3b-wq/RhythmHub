-- VisionHub Universal V0.1 | UI-only concept.
-- This script creates a local settings interface. No screen capture, object
-- detection, character queries, overlays, simulated gameplay input or networking.
-- All feature controls are visual placeholders, not active game features.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
if not player then return end
local parent = player:WaitForChild("PlayerGui")
local old = parent:FindFirstChild("VisionHubPreview")
if old then old:Destroy() end

local function make(class, parentObject, props)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do obj[k]=v end
    obj.Parent=parentObject
    return obj
end
local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
local C = {bg=rgb(11,11,14),sidebar=rgb(15,15,19),card=rgb(20,20,25),
    border=rgb(46,42,50),text=rgb(239,237,242),muted=rgb(153,149,162),
    red=rgb(225,43,69),darkRed=rgb(65,19,30),soft=rgb(111,107,121)}
local screen=make("ScreenGui",parent,{Name="VisionHubPreview",ResetOnSpawn=false,
    IgnoreGuiInset=true,DisplayOrder=900,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local links={}
local function on(sig,fn)
    local c=sig:Connect(fn); table.insert(links,c); return c
end
local function round(o,n) make("UICorner",o,{CornerRadius=UDim.new(0,n or 5)}) end
local function border(o,color)
    return make("UIStroke",o,{Color=color or C.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function label(p,text,x,y,w,h,size,color,bold)
    return make("TextLabel",p,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundTransparency=1,TextColor3=color or C.text,TextSize=size or 13,
        Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center})
end
local function button(p,text,x,y,w,h,fn)
    local b=make("TextButton",p,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundColor3=C.card,TextColor3=C.text,Font=Enum.Font.GothamMedium,TextSize=12,
        BorderSizePixel=0,AutoButtonColor=true})
    round(b,5); border(b)
    if fn then on(b.Activated,fn) end
    return b
end
local function frame(p,x,y,w,h,color)
    return make("Frame",p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundColor3=color,BorderSizePixel=0})
end
local panel=make("Frame",screen,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
    Size=UDim2.fromOffset(700,484),BackgroundColor3=C.bg,BorderSizePixel=0,Active=true,ClipsDescendants=true})
round(panel,10); border(panel)
local scale=make("UIScale",panel,{Scale=1})
local function fit()
    local camera=workspace.CurrentCamera
    if camera then local v=camera.ViewportSize; scale.Scale=math.max(0.3,math.min(1,(v.X-24)/700,(v.Y-28)/484)) end
end
fit()
local viewportLink
local function watchCamera()
    if viewportLink then viewportLink:Disconnect(); viewportLink=nil end
    local camera=workspace.CurrentCamera
    if camera then viewportLink=camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end
    fit()
end
on(workspace:GetPropertyChangedSignal("CurrentCamera"),watchCamera)
watchCamera()

frame(panel,0,0,700,3,C.red)
local title=label(panel,"VISIONHUB",18,11,245,25,21,C.text,true)
title.Active=true
label(panel,"UNIVERSAL  /  INTERFACE PREVIEW",19,36,320,14,10,C.muted,true)
local badge=label(panel,"UI ONLY  •  V0.1",453,16,153,25,11,C.red,true)
badge.TextXAlignment=Enum.TextXAlignment.Right
local hide=button(panel,"–",620,12,30,30,function() panel.Visible=false end)
local close=button(panel,"×",658,12,30,30,function() screen:Destroy() end)
frame(panel,0,58,700,1,C.border)
frame(panel,0,59,164,366,C.sidebar)
frame(panel,163,59,1,366,C.border)
frame(panel,0,425,700,1,C.border)
local footer=label(panel,"Hover a control for a description.",15,431,670,29,11,C.muted)
footer.TextWrapped=true
local bottom=label(panel,"PREVIEW ONLY  •  No game features active",15,462,530,15,10,C.red,true)
local shortcut=label(panel,"RIGHT SHIFT",555,462,130,15,10,C.muted,true)
shortcut.TextXAlignment=Enum.TextXAlignment.Right
local reopen=button(screen,"VISIONHUB  /  OPEN",16,16,158,29,function() panel.Visible=true end)
reopen.Visible=false
on(panel:GetPropertyChangedSignal("Visible"),function() reopen.Visible=not panel.Visible end)

local function hint(o,description)
    on(o.MouseEnter,function() footer.Text=description end)
    on(o.MouseLeave,function() if footer.Text==description then footer.Text="Hover a control for a description." end end)
end
hint(hide,"Hide the preview without removing it. Use Right Shift or the open button to return.")
hint(close,"Destroy the preview and disconnect its interface listeners.")
hint(title,"Drag the title to move the menu.")
local dragStart,dragPos,dragging
on(title.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true; dragStart=input.Position; dragPos=panel.Position
    end
end)
local sliderDrag
on(UIS.InputChanged,function(input)
    if input.UserInputType~=Enum.UserInputType.MouseMovement then return end
    if dragging then
        local d=input.Position-dragStart
        panel.Position=UDim2.new(dragPos.X.Scale,dragPos.X.Offset+d.X,dragPos.Y.Scale,dragPos.Y.Offset+d.Y)
    elseif sliderDrag then sliderDrag(input.Position.X) end
end)
on(UIS.InputEnded,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false; sliderDrag=nil end
end)
local tabs,pages={},{}
local activePage
local function selectPage(name)
    activePage=name
    for n,p in pairs(pages) do
        p.Visible=n==name
        tabs[n].BackgroundColor3=n==name and C.darkRed or C.sidebar
        tabs[n].TextColor3=n==name and C.text or C.muted
    end
    footer.Text="Hover a control for a description."
end
local sections={"Overview","Detection","Tracking","Visuals","Parry Practice","Profiles","Keybinds","Performance","Settings"}
for i,name in ipairs(sections) do
    local n=name
    local b=button(panel,string.format("%02d   %s",i,name),9,70+(i-1)*37,145,32,function() selectPage(n) end)
    b.TextXAlignment=Enum.TextXAlignment.Left
    make("UIPadding",b,{PaddingLeft=UDim.new(0,8)})
    tabs[name]=b
    hint(b,"Open "..name.." preview settings.")
    local page=make("ScrollingFrame",panel,{Position=UDim2.fromOffset(180,70),Size=UDim2.fromOffset(507,346),
        CanvasSize=UDim2.fromOffset(0,346),BackgroundTransparency=1,BorderSizePixel=0,
        ScrollBarThickness=4,ScrollBarImageColor3=C.red,ScrollingDirection=Enum.ScrollingDirection.Y,Visible=false})
    pages[name]=page
end
local function heading(p,t,sub)
    label(p,t,2,0,490,27,20,C.text,true)
    local l=label(p,sub,3,28,490,29,12,C.muted); l.TextWrapped=true
end
local function group(p,t,y)
    label(p,t,3,y,480,20,11,C.muted,true)
    frame(p,3,y+22,488,1,C.border)
end
local function info(p,t,y)
    local l=label(p,t,3,y,487,42,12,C.muted); l.TextWrapped=true
end
local state={}
local refreshers={}
local function toggle(p,n,y,initial,description)
    state[n]=initial
    local b=button(p,"",3,y,488,32)
    local l=label(b,n,10,0,380,32,12)
    local track=frame(b,436,7,40,18,C.border); round(track,9)
    local knob=frame(track,2,2,14,14,C.muted); round(knob,7)
    local function refresh()
        track.BackgroundColor3=state[n] and C.darkRed or C.border
        knob.BackgroundColor3=state[n] and C.red or C.muted
        knob.Position=UDim2.fromOffset(state[n] and 24 or 2,2)
    end
    on(b.Activated,function() state[n]=not state[n]; refresh() end)
    hint(b,description.." Preview only."); refresh(); table.insert(refreshers,function() state[n]=initial; refresh() end)
end
local function choices(p,n,y,opts,initial,description)
    state[n]=initial
    label(p,n,3,y,488,19,12,C.muted)
    local bs={}
    local w=math.floor((488-(#opts-1)*5)/#opts)
    local function refresh()
        for v,b in pairs(bs) do b.BackgroundColor3=state[n]==v and C.darkRed or C.card end
    end
    for i,v in ipairs(opts) do
        local value=v
        bs[v]=button(p,v,3+(i-1)*(w+5),y+22,w,29,function() state[n]=value; refresh() end)
        hint(bs[v],description.." Preview only.")
    end
    refresh(); table.insert(refreshers,function() state[n]=initial; refresh() end)
end
local function slider(p,n,y,lo,hi,initial,suffix,description)
    state[n]=initial
    local l=label(p,n,3,y,375,20,12)
    local v=label(p,"",380,y,111,20,12,C.red,true); v.TextXAlignment=Enum.TextXAlignment.Right
    local b=button(p,"",3,y+23,488,15)
    b.AutoButtonColor=false
    local fill=frame(b,0,0,0,15,C.darkRed); round(fill,5)
    local function refresh()
        local value=state[n]
        fill.Size=UDim2.fromScale((value-lo)/(hi-lo),1)
        v.Text=tostring(value)..suffix
    end
    local function update(x)
        local f=math.clamp((x-b.AbsolutePosition.X)/math.max(1,b.AbsoluteSize.X),0,1)
        state[n]=math.floor(lo+(hi-lo)*f+0.5); refresh()
    end
    on(b.InputBegan,function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 then sliderDrag=update; update(input.Position.X) end
    end)
    hint(b,description.." Preview only."); hint(l,description)
    refresh(); table.insert(refreshers,function() state[n]=initial; refresh() end)
end
local p=pages.Overview
heading(p,"Overview","A modular interface concept. All settings are local mock controls.")
group(p,"PROJECT STATUS",64)
local tile=frame(p,3,93,488,63,C.card); round(tile,6); border(tile)
label(tile,"VISION ENGINE",12,6,300,19,11,C.muted,true)
label(tile,"NOT IMPLEMENTED",12,27,420,28,18,C.red,true)
info(p,"This build contains no recognition, external capture, gameplay interaction or hidden game data.",166)
group(p,"DESIGN MODULES",219)
info(p,"Detection  /  Tracking  /  Visuals  /  Parry Practice\nProfiles  /  Keyboard shortcuts  /  Performance  /  Settings",247)
button(p,"Explore detection settings",3,301,488,34,function() selectPage("Detection") end)

p=pages.Detection
heading(p,"Detection","Preview interchangeable recognition settings.")
toggle(p,"Enable recognition (mock)",66,false,"Changes the displayed preview switch only.")
choices(p,"Recognition method",108,{"Outline","Color","AI"}, "Outline","Choose the proposed recognition category.")
slider(p,"Minimum confidence",176,0,100,80,"%","Proposed confidence threshold.")
slider(p,"Processing resolution",231,25,100,75,"%","Proposed image resolution percentage.")
info(p,"Engine status: NOT IMPLEMENTED",284)

p=pages.Tracking
heading(p,"Tracking","Proposed object recognition preferences.")
toggle(p,"Tracking preview",66,false,"Preview the tracking toggle.")
slider(p,"Tracking stability",112,0,100,50,"%","Proposed recognition stability setting.")
slider(p,"Recognition refresh",167,15,120,60," Hz","Proposed processing frequency.")
info(p,"No objects are tracked or read from the game.",228)

p=pages.Visuals
heading(p,"Visuals","Optional information display preferences.")
toggle(p,"Detection indicators",66,true,"Preview an information indicator preference.")
toggle(p,"Confidence labels",105,false,"Preview the confidence label preference.")
toggle(p,"Object statistics",144,false,"Preview the statistics display preference.")
slider(p,"Indicator opacity",190,10,100,85,"%","Proposed display opacity.")
info(p,"No game overlays or markers are rendered in this version.",247)

p=pages["Parry Practice"]
heading(p,"Parry Practice","Concept controls for a controlled reaction-training environment.")
toggle(p,"Practice cue preview",66,false,"Preview a practice cue preference; no game inputs.")
choices(p,"Practice cue",111,{"Visual","Audio","Both"},"Visual","Choose the proposed practice cue category.")
slider(p,"Practice interval",180,100,1000,500," ms","Proposed interval for a controlled practice exercise.")
info(p,"Practice engine and reaction statistics are not implemented.",246)

p=pages.Profiles
heading(p,"Profiles","Preview a profile selector; no configurations are saved.")
choices(p,"Selected profile",66,{"Universal","Outline","AI"},"Universal","Select a mock configuration profile.")
info(p,"Future profiles could keep interface and recognition preferences together.",131)
button(p,"Profile manager (placeholder)",3,198,488,34,function() footer.Text="Profile management is not implemented in this preview." end)

p=pages.Keybinds
heading(p,"Keybinds","Only the menu shortcut is active in this GUI preview.")
local menuKey=Enum.KeyCode.RightShift
local waiting=false
label(p,"Open / close menu",3,67,315,32,13)
local keyButton
local function syncKey()
    keyButton.Text=waiting and "Press a key..." or menuKey.Name
    keyButton.BackgroundColor3=waiting and C.darkRed or C.card
    shortcut.Text=string.upper(menuKey.Name)
end
keyButton=button(p,"RightShift",325,67,166,32,function() waiting=true; syncKey() end)
hint(keyButton,"Click and press a keyboard key to change the menu shortcut. Escape cancels.")
button(p,"Restore Right Shift",3,110,488,32,function() menuKey=Enum.KeyCode.RightShift; waiting=false; syncKey() end)
info(p,"Other shortcuts are placeholders and have no assigned game actions.",155)
on(UIS.InputBegan,function(input,processed)
    if input.UserInputType~=Enum.UserInputType.Keyboard then return end
    local k=input.KeyCode
    if waiting then
        if k~=Enum.KeyCode.Escape and k~=Enum.KeyCode.Unknown then menuKey=k end
        waiting=false; syncKey(); return
    end
    if not UIS:GetFocusedTextBox() and k==menuKey then panel.Visible=not panel.Visible end
end)
on(panel:GetPropertyChangedSignal("Visible"),function() if not panel.Visible and waiting then waiting=false; syncKey() end end)

p=pages.Performance
heading(p,"Performance","Conceptual workload and diagnostic controls.")
choices(p,"Performance profile",66,{"Low","Balanced","High"},"Balanced","Select a mock performance profile.")
toggle(p,"Adaptive processing",133,true,"Preview an adaptive processing preference.")
group(p,"DIAGNOSTICS",181)
for i,n in ipairs({"Capture latency","Recognition latency","Processing FPS","Engine workload"}) do
    label(p,n,3,211+(i-1)*27,370,24,12,C.muted)
    local v=label(p,"N/A",385,211+(i-1)*27,105,24,12,C.soft)
    v.TextXAlignment=Enum.TextXAlignment.Right
end

p=pages.Settings
heading(p,"Settings","Customize the interface preview itself.")
slider(p,"Preview panel opacity",66,40,100,100,"%","Preview opacity preference; does not change the game.")
button(p,"Reset preview controls",3,124,488,34,function()
    for _,reset in ipairs(refreshers) do reset() end
    menuKey=Enum.KeyCode.RightShift; waiting=false; syncKey()
    footer.Text="Preview controls reset to defaults."
end)
button(p,"Hide interface",3,167,488,34,function() panel.Visible=false end)
button(p,"Close interface",3,210,488,34,function() screen:Destroy() end)
info(p,"No settings are persisted between executions in this prototype.",258)

on(screen.Destroying,function()
    if viewportLink then viewportLink:Disconnect(); viewportLink=nil end
    for _,c in ipairs(links) do c:Disconnect() end
    table.clear(links)
end)
selectPage("Overview")
print("[VisionHub V0.1] GUI preview loaded. Right Shift opens/closes the menu. No game features are implemented.")
