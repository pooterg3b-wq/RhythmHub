-- ChessHub V1 | Manual position study and completed-game review.
-- No automatic board reading, gameplay input, or background game analysis.
-- Start the companion Stockfish bridge on the local computer first.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Http=game:GetService("HttpService")
local TextService=game:GetService("TextService")
local player=Players.LocalPlayer
local parent=player:WaitForChild("PlayerGui")
local env=_G
pcall(function() if type(getgenv)=="function" then env=getgenv() end end)
if type(env.ChessHubUnload)=="function" then pcall(env.ChessHubUnload) end
local old=parent:FindFirstChild("ChessHubStudy")
if old then old:Destroy() end
local alive=true
local connections={}
local C={bg=Color3.fromRGB(11,11,14),card=Color3.fromRGB(20,19,23),border=Color3.fromRGB(52,42,49),red=Color3.fromRGB(183,30,48),accent=Color3.fromRGB(86,18,30),text=Color3.fromRGB(238,234,237),muted=Color3.fromRGB(159,153,162),green=Color3.fromRGB(113,211,153)}
local function new(class,p,props)
    local o=Instance.new(class)
    for k,v in pairs(props or {}) do o[k]=v end
    o.Parent=p
    return o
end
local function connect(signal,callback)
    connections[#connections+1]=signal:Connect(callback)
end
local function stroke(o,color)
    new("UIStroke",o,{Color=color or C.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function label(p,text,x,y,w,h,size,color)
    return new("TextLabel",p,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,TextColor3=color or C.text,Font=Enum.Font.Code,TextSize=size or 14,TextXAlignment=Enum.TextXAlignment.Left})
end
local screen=new("ScreenGui",parent,{Name="ChessHubStudy",ResetOnSpawn=false,DisplayOrder=1001,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local root=new("Frame",screen,{Size=UDim2.fromOffset(620,530),Position=UDim2.new(.5,-310,.5,-265),BackgroundColor3=C.bg,BorderSizePixel=0,Active=true})
stroke(root)
local scale=new("UIScale",root,{Scale=1})
local function fit()
    local camera=workspace.CurrentCamera
    if camera then
        local v=camera.ViewportSize
        scale.Scale=math.min(1,math.max(.35,math.min((v.X-20)/620,(v.Y-55)/530)))
    end
end
fit()
if workspace.CurrentCamera then connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"),fit) end
local tip=new("TextLabel",screen,{Visible=false,Active=false,Size=UDim2.fromOffset(300,58),BackgroundColor3=C.card,TextColor3=C.text,TextSize=12,Font=Enum.Font.Code,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=100,BorderSizePixel=0})
stroke(tip,C.red)
new("UIPadding",tip,{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
local hovered=nil
local function hideTip() hovered=nil; tip.Visible=false end
local function hint(o,t)
    if not t then return end
    connect(o.MouseEnter,function()
        local p=o.AbsolutePosition-screen.AbsolutePosition
        local v=screen.AbsoluteSize
        local w=math.max(1,math.min(300,v.X-8))
        local y=p.Y+o.AbsoluteSize.Y+4
        if y+58>v.Y then y=math.max(4,p.Y-62) end
        tip.Position=UDim2.fromOffset(math.clamp(p.X,4,math.max(4,v.X-w-4)),y)
        tip.Size=UDim2.fromOffset(w,58)
        tip.Text=t; tip.Visible=true; hovered=o
    end)
    connect(o.MouseLeave,function() if hovered==o then hideTip() end end)
end
local function button(p,text,x,y,w,h,callback,help)
    local b=new("TextButton",p,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.card,TextColor3=C.text,BorderSizePixel=0,Font=Enum.Font.Code,TextSize=13,AutoButtonColor=true})
    stroke(b)
    connect(b.Activated,callback)
    hint(b,help)
    return b
end
local function field(p,placeholder,x,y,w,h,multi)
    local b=new("TextBox",p,{Text="",PlaceholderText=placeholder,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.card,TextColor3=C.text,PlaceholderColor3=C.muted,BorderSizePixel=0,Font=Enum.Font.Code,TextSize=13,ClearTextOnFocus=false,MultiLine=multi or false,TextWrapped=multi or false,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=multi and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center})
    stroke(b)
    new("UIPadding",b,{PaddingLeft=UDim.new(0,7),PaddingRight=UDim.new(0,7),PaddingTop=UDim.new(0,4)})
    return b
end
local title=label(root,"CHESSHUB   /   STUDY EDITION",13,4,490,32,17,C.text)
title.Active=true
local sub=label(root,"V1.0   //   STOCKFISH COMPANION",14,36,475,17,11,C.muted)
local state=label(root,"OFFLINE  |  Manual study only",13,496,594,25,12,C.muted)
local function status(t,ok) state.Text=t; state.TextColor3=ok and C.green or C.muted end
local menuKey=Enum.KeyCode.RightShift
local binding=false
local function close()
    if not alive then return end
    alive=false
    for _,c in ipairs(connections) do c:Disconnect() end
    screen:Destroy()
    if env.ChessHubUnload==close then env.ChessHubUnload=nil end
end
env.ChessHubUnload=close
local function toggle() root.Visible=not root.Visible; hideTip(); if not root.Visible then binding=false end end
button(root,"-",550,8,26,25,toggle,"Hide the interface without losing your study position.")
button(root,"X",583,8,26,25,close,"Close ChessHub and remove its interface.")
local badge=button(screen,"CHESSHUB / SHOW",12,10,172,26,toggle,"Show or hide the study interface.")
new("Frame",root,{Position=UDim2.fromOffset(153,64),Size=UDim2.fromOffset(1,420),BackgroundColor3=C.border,BorderSizePixel=0})
local pages,tabs={},{}
local function switch(name)
    hideTip()
    for n,p in pairs(pages) do
        p.Visible=n==name
        tabs[n].BackgroundColor3=n==name and C.accent or C.card
    end
end
local function page(name,index,height)
    local p=new("ScrollingFrame",root,{Position=UDim2.fromOffset(165,64),Size=UDim2.fromOffset(444,420),CanvasSize=UDim2.fromOffset(0,height),ScrollBarThickness=3,ScrollBarImageColor3=C.red,BackgroundTransparency=1,BorderSizePixel=0,ScrollingDirection=Enum.ScrollingDirection.Y,Visible=false})
    pages[name]=p
    tabs[name]=button(root,"  "..name,9,64+(index-1)*37,135,31,function() switch(name) end,"Open the "..name.." study panel.")
    tabs[name].TextXAlignment=Enum.TextXAlignment.Left
    connect(p:GetPropertyChangedSignal("CanvasPosition"),hideTip)
    return p
end
local function section(p,t,y)
    label(p,t,4,y,426,25,15,C.text)
    new("Frame",p,{Position=UDim2.fromOffset(4,y+27),Size=UDim2.fromOffset(426,1),BackgroundColor3=C.border,BorderSizePixel=0})
end
local function paragraph(p,t,y,h,color)
    local l=label(p,t,6,y,420,h,13,color)
    l.TextWrapped=true; l.TextYAlignment=Enum.TextYAlignment.Top
    return l
end
local p=page("Position",1,420)
section(p,"Manual study position",0)
paragraph(p,"Enter a FEN position or paste the notation of a completed game. PGN takes priority when both are provided.",34,42,C.muted)
local fen=field(p,"FEN (blank = starting position)",4,85,426,52,true)
fen.Text="rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
label(p,"Completed game PGN (optional)",5,145,422,24,13)
local pgn=field(p,"Paste completed PGN here",4,172,426,110,true)
local runAnalysis
button(p,"ANALYSE STUDY POSITION",4,294,426,36,function() runAnalysis() end,"Send your manually entered study position to the local Stockfish service.")
button(p,"Clear PGN",4,341,207,28,function() pgn.Text="" end)
button(p,"Starting position",221,341,209,28,function() pgn.Text=""; fen.Text="rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" end)
local a=page("Analysis",2,420)
section(a,"Candidate moves",0)
local analysisText=paragraph(a,"No analysis yet. Enter a study position and select Analyse.",36,375,C.text)
local th=page("Threats",3,420)
section(th,"Threats & defensive ideas",0)
local threatText=paragraph(th,"No position analysed.",36,375,C.text)
local e=page("Engine",4,420)
section(e,"Stockfish settings",0)
local levels={"Beginner","Intermediate","Club","Advanced","Expert","Master","Maximum"}
local currentLevel="Beginner"
local count=3
local levelButtons={}
label(e,"Study level (search depth & explanation detail)",4,36,426,25,12,C.muted)
for i,name in ipairs(levels) do
    local id=name
    local x=4+((i-1)%3)*143
    local y=67+math.floor((i-1)/3)*33
    local b=button(e,id,x,y,137,28,function()
        currentLevel=id
        for n,o in pairs(levelButtons) do o.BackgroundColor3=n==id and C.accent or C.card end
    end,"Set analysis depth and explanation detail for learning. Not a claimed Elo rating.")
    levelButtons[id]=b
end
levelButtons.Beginner.BackgroundColor3=C.accent
label(e,"Number of candidate moves",4,176,426,25,13)
local countButtons={}
for i=1,5 do
    local n=i
    countButtons[n]=button(e,tostring(n),4+(i-1)*85,205,79,28,function()
        count=n
        for k,b in pairs(countButtons) do b.BackgroundColor3=k==count and C.accent or C.card end
    end,"Number of principal variations returned, up to legal moves available.")
end
countButtons[3].BackgroundColor3=C.accent
paragraph(e,"Stockfish runs locally in the companion service. The GUI does not contain a chess engine. Use practice or completed-game positions only.",245,69,C.muted)
local history=page("History",5,420)
section(history,"Review & opening information",0)
local historyText=paragraph(history,"Paste a completed game PGN to identify an opening and review the last move.",36,375,C.text)
local diag=page("Diagnostics",6,420)
section(diag,"Connection & recognition",0)
local diagText=paragraph(diag,"Companion: not checked\nBoard input: manual FEN / PGN\nAutomatic board recognition: not implemented\nGame input automation: absent",38,310,C.muted)
local preferences=page("Preferences",7,420)
section(preferences,"Interface preferences",0)
label(preferences,"Open / close menu",4,38,235,28,13)
local keyButton
keyButton=button(preferences,"[RightShift]",252,38,178,28,function()
    binding=true; keyButton.Text="[Press a key]"
end,"Click, then press a keyboard key. Escape cancels.")
button(preferences,"Restore Right Shift",4,79,426,28,function()
    menuKey=Enum.KeyCode.RightShift; binding=false; keyButton.Text="[RightShift]"
end)
paragraph(preferences,"No game data is accessed. Only the position you type or paste is sent to the local service.",125,75,C.muted)
local busy=false
local function writeText(pageObject,l,t)
    l.Text=t
    local h=TextService:GetTextSize(t,13,Enum.Font.Code,Vector2.new(420,20000)).Y+22
    l.Size=UDim2.fromOffset(420,math.max(375,h))
    pageObject.CanvasSize=UDim2.fromOffset(0,math.max(420,h+45))
    pageObject.CanvasPosition=Vector2.zero
end
local function request(path)
    local ok,raw=pcall(function() return game:HttpGet("http://127.0.0.1:8765"..path) end)
    if not ok then return nil,"Local connection failed. Start the companion and check executor loopback support." end
    local good,data=pcall(function() return Http:JSONDecode(raw) end)
    if not good or type(data)~="table" then return nil,"Invalid companion response." end
    if data.error then return nil,tostring(data.error) end
    return data
end
button(diag,"Check companion",4,354,426,32,function()
    task.spawn(function()
        local d,err=request("/health")
        if not alive then return end
        if d then diagText.Text="Companion: connected\nEngine: "..tostring(d.engine).."\nBoard input: manual\nNo gameplay integration."; status("CONNECTED | "..tostring(d.engine),true)
        else diagText.Text=err; status("OFFLINE | companion unavailable") end
    end)
end,"Check whether Stockfish is running on your computer.")
runAnalysis=function()
    if busy then return end
    busy=true; status("ANALYSING | waiting for Stockfish")
    local query="/analyse?fen="..Http:UrlEncode(fen.Text).."&pgn="..Http:UrlEncode(pgn.Text).."&level="..Http:UrlEncode(currentLevel).."&count="..tostring(count)
    task.spawn(function()
        local d,err=request(query)
        busy=false
        if not alive then return end
        if not d then status(err); return end
        local lines={"Side to move: "..tostring(d.side),"Evaluation (White): "..tostring(d.evaluation or "—"),"Search depth: "..tostring(d.depth or "—"),""}
        for i,m in ipairs(d.moves or {}) do
            lines[#lines+1]=i..". "..m.move.."    "..m.evaluation
            lines[#lines+1]=m.reason
            lines[#lines+1]="Line: "..m.line
            lines[#lines+1]=""
        end
        if #(d.moves or {})==0 then lines[#lines+1]=tostring(d.status) end
        writeText(a,analysisText,table.concat(lines,"\n"))
        local threats={}
        for _,t in ipairs(d.threats or {}) do threats[#threats+1]=t.."\n" end
        if #threats==0 then threats[1]="No simple threat detected by these checks." end
        if d.counter then threats[#threats+1]="Engine's preferred response:\n"..d.counter end
        writeText(th,threatText,table.concat(threats,"\n"))
        writeText(history,historyText,"Opening: "..tostring(d.opening).."\n\nMaterial (White minus Black): "..tostring(d.material).."\n\n"..tostring(d.review).."\n\nValidated FEN:\n"..tostring(d.fen))
        status("READY | manual position analysed",true); switch("Analysis")
    end)
end
local dragStart,dragPos,drag
connect(title.InputBegan,function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true; dragStart=i.Position; dragPos=root.Position; hideTip() end
end)
connect(UIS.InputChanged,function(i)
    if drag and i.UserInputType==Enum.UserInputType.MouseMovement then
        local d=i.Position-dragStart
        root.Position=UDim2.new(dragPos.X.Scale,dragPos.X.Offset+d.X,dragPos.Y.Scale,dragPos.Y.Offset+d.Y)
    end
end)
connect(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
connect(UIS.InputBegan,function(i,processed)
    if i.UserInputType~=Enum.UserInputType.Keyboard or UIS:GetFocusedTextBox() then return end
    if binding then
        if i.KeyCode~=Enum.KeyCode.Escape and i.KeyCode~=Enum.KeyCode.Unknown then menuKey=i.KeyCode end
        binding=false; keyButton.Text="["..menuKey.Name.."]"; return
    end
    if i.KeyCode==menuKey then toggle() end
end)
switch("Position")
print("[ChessHub] Study GUI loaded. Right Shift opens/closes menu. Start local Stockfish companion for analysis.")
