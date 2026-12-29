-- Funk Arrow: LocalScript under the square board Frame. a1 = 0 in a 0x88 board.
local Hint = {}
local score={p=100,n=320,b=330,r=500,q=900,k=0}
local knight={33,31,-33,-31,18,-18,14,-14}
local diag={15,17,-15,-17}
local line={1,-1,16,-16}
local all={1,-1,16,-16,15,17,-15,-17}
local function valid(i) return i>=0 and i<128 and i%16<8 end
local function sq(i) return string.char(97+i%16)..tostring(math.floor(i/16)+1) end
local function color(p) return p==p:upper() and 1 or -1 end
local function piece(p,c) return c==1 and p:upper() or p end
local function parse(fen)
 local placement,side,rights,ep=fen:match("^(%S+) ([wb]) (%S+) (%S+)")
 assert(placement,"Expected FEN with side, castling and en passant")
 local b={side=side=="w" and 1 or -1,rights=rights,ep=-1}
 local rank=7
 for row in placement:gmatch("[^/]+") do
  local file=0
  for p in row:gmatch(".") do
   if tonumber(p) then file=file+tonumber(p)
   else
    assert(score[p:lower()] and file<8 and rank>=0,"Bad piece or rank")
    local i=rank*16+file
    b[i]=p
    if p:lower()=="k" then b[p]=i end
    file=file+1
   end
  end
  assert(file==8,"Bad FEN width")
  rank=rank-1
 end
 assert(rank==-1 and b.K and b.k,"Expected eight ranks and both kings")
 if ep~="-" then
  assert(ep:match("^[a-h][36]$"),"Bad en passant")
  b.ep=ep:byte()-97+(tonumber(ep:sub(2))-1)*16
 end
 return b
end
local function attacked(b,i,c)
 local pawn=piece("p",c)
 if b[i-c*16-1]==pawn or b[i-c*16+1]==pawn then return true end
 for _,d in ipairs(knight) do if b[i+d]==piece("n",c) then return true end end
 for idx,d in ipairs(all) do
  local j=i+d
  while valid(j) do
   local p=b[j]
   if p then
    if color(p)==c then
     local t=p:lower()
     if t=="q" or t==(idx<=4 and "r" or "b") or (t=="k" and j==i+d) then return true end
    end
    break
   end
   j=j+d
  end
 end
 return false
end
local corners={[0]="Q",[7]="K",[112]="q",[119]="k"}
local function play(b,m)
 local n={}
 for k,v in pairs(b) do n[k]=v end
 local i,j=m.i,m.j
 local p=b[i]
 n[i]=nil
 n[j]=m.promo and piece(m.promo,b.side) or p
 n.ep=-1
 n.side=-b.side
 if p:lower()=="p" then
  if j==b.ep then n[j-16*b.side]=nil end
  if math.abs(i-j)==32 then n.ep=(i+j)/2 end
 elseif p:lower()=="k" then
  n[p]=j
  n.rights=n.rights:gsub(b.side==1 and "[KQ]" or "[kq]","")
  if math.abs(i-j)==2 then
   local rook=i+(j>i and 3 or -4)
   n[(i+j)/2]=n[rook]
   n[rook]=nil
  end
 end
 if corners[i] then n.rights=n.rights:gsub(corners[i],"") end
 if corners[j] then n.rights=n.rights:gsub(corners[j],"") end
 return n
end
local function moves(b)
 local list,c={},b.side
 local function add(i,j,promo)
  local priority=(b[j] and score[b[j]:lower()] or 0)+(promo and score[promo] or 0)
  list[#list+1]={i=i,j=j,promo=promo,priority=priority}
 end
 local function pawn(i,j)
  if j<8 or j>=112 then
   for _,p in ipairs({"q","n","r","b"}) do add(i,j,p) end
  else add(i,j) end
 end
 for i=0,119 do
  local p=b[i]
  if p and color(p)==c then
   local t=p:lower()
   if t=="p" then
    local j=i+16*c
    if valid(j) and not b[j] then
     pawn(i,j)
     if math.floor(i/16)==(c==1 and 1 or 6) and not b[j+16*c] then add(i,j+16*c) end
    end
    for d=-1,1,2 do
     local k=j+d
     if valid(k) and ((b[k] and color(b[k])~=c) or (k==b.ep and b[k-16*c]==piece("p",-c))) then pawn(i,k) end
    end
   else
    local dirs=t=="n" and knight or t=="r" and line or t=="b" and diag or all
    for _,d in ipairs(dirs) do
     local j=i+d
     while valid(j) do
      if not b[j] or color(b[j])~=c then add(i,j) end
      if b[j] or t=="k" or t=="n" then break end
      j=j+d
     end
    end
    if t=="k" and i==(c==1 and 4 or 116) and not attacked(b,i,-c) then
     for d=-1,1,2 do
      local r=i+(d==1 and 3 or -4)
      if b.rights:find(corners[r]) and b[r]==piece("r",c) and not b[i+d] and not b[i+2*d]
       and (d==1 or not b[i-3]) and not attacked(b,i+d,-c) then add(i,i+2*d) end
     end
    end
   end
  end
 end
 table.sort(list,function(x,y) return x.priority>y.priority end)
 return list
end
local function check(b,c) return attacked(b,b[piece("k",c)],-c) end
local function evaluate(b)
 local value=0
 for i=0,119 do
  local p=b[i]
  if p then
   local t,c=p:lower(),color(p)
   local x,y=i%16,math.floor(i/16)
   local center=7-math.abs(3.5-x)-math.abs(3.5-y)
   local bonus=t=="p" and (center*3+5*(c==1 and y or 7-y)) or (t=="n" or t=="b") and center*6 or 0
   value=value+c*(score[t]+bonus)
  end
 end
 return b.side*value
end
-- Extend leaf evaluations through captures and check evasions.
local function tactical(b,a,z,ply,tick,left)
 tick()
 local danger=check(b,b.side)
 local stand=evaluate(b)
 local value=danger and -1000000 or stand
 local any=false
 for _,m in ipairs(moves(b)) do
  local capture=m.priority>0 or (m.j==b.ep and b[m.i]:lower()=="p")
  if not any or danger or capture then
   local n=play(b,m)
   if not check(n,b.side) then
    any=true
    if left==0 then return stand end
    if not danger then
     if stand>=z then return stand end
     a=math.max(a,stand)
    end
    if danger or capture then
     local v=-tactical(n,-z,-a,ply+1,tick,left-1)
     value=math.max(value,v)
     a=math.max(a,v)
     if a>=z then break end
    end
   end
  end
 end
 if not any then return danger and -100000+ply or 0 end
 return value
end
local function search(b,depth,a,z,ply,tick)
 if depth==0 then return tactical(b,a,z,ply,tick,2) end
 tick()
 local best,move=-1000000,nil
 for _,m in ipairs(moves(b)) do
  local n=play(b,m)
  if not check(n,b.side) then
   local s=-search(n,depth-1,-z,-a,ply+1,tick)
   if s>best then best,move=s,m end
   a=math.max(a,s)
   if a>=z then break end
  end
 end
 if not move then return check(b,b.side) and -100000+ply or 0 end
 return best,move
end
local openings={
 ["rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq"]="e2e4",
 ["rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq"]="e7e5",
 ["rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq"]="g1f3"
}
function Hint.best(fen,depth,tick)
 local opening=openings[fen:match("^(%S+ %S+ %S+)")]
 if opening then return opening:sub(1,2),opening:sub(3,4) end
 depth=depth or 3
 assert(depth>=1 and depth<=4 and depth%1==0)
 local _,m=search(parse(fen),depth,-1000000,1000000,0,tick or function() end)
 if m then return sq(m.i),sq(m.j),m.promo end
 return nil
end
function Hint.perft(fen,d)
 local function count(b,k)
  if k==0 then return 1 end
  local s=0
  for _,m in ipairs(moves(b)) do
   local n=play(b,m)
   if not check(n,b.side) then s=s+count(n,k-1) end
  end
  return s
 end
 return count(parse(fen),d)
end
-- project(square) returns a viewport Vector2 or nil. update(nil) hides the hint.
function Hint.attach(project,depth,report)
 local gui=Instance.new("ScreenGui")
 gui.Name="FunkHint"
 gui.IgnoreGuiInset=true
 gui.ResetOnSpawn=false
 gui.DisplayOrder=500
 gui.Parent=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
 local function bar()
  local f=Instance.new("Frame")
  f.AnchorPoint=Vector2.new(.5,.5)
  f.BackgroundColor3=Color3.fromRGB(89,255,175)
  f.BorderSizePixel=0
  local stroke=Instance.new("UIStroke")
  stroke.Color=Color3.fromRGB(12,45,38)
  stroke.Parent=f
  f.Parent=gui
  return f
 end
 local shaft,left,right=bar(),bar(),bar()
 local label=Instance.new("TextLabel")
 label.Size=UDim2.fromOffset(96,22)
 label.TextColor3=Color3.new(1,1,1)
 label.BackgroundColor3=Color3.fromRGB(12,45,38)
 label.Parent=gui
 local function lineBetween(f,a,b,w)
  local d=b-a
  f.Position=UDim2.fromOffset((a.X+b.X)/2,(a.Y+b.Y)/2)
  f.Size=UDim2.fromOffset(d.Magnitude,w)
  f.Rotation=math.deg(math.atan2(d.Y,d.X))
 end
 local from,to,promotion,version=nil,nil,nil,0
 gui.Enabled=false
 local connection=game:GetService("RunService").RenderStepped:Connect(function()
  if not from then return end
  local a,b=project(from),project(to)
  if not a or not b or (b-a).Magnitude<8 then gui.Enabled=false; return end
  local u=(b-a).Unit
  local h=math.min(22,(b-a).Magnitude*.35)
  local v=Vector2.new(-u.Y,u.X)*h*.58
  local w=math.clamp(h*.32,3,7)
  lineBetween(shaft,a,b,w)
  lineBetween(left,b,b-u*h+v,w)
  lineBetween(right,b,b-u*h-v,w)
  label.Visible=promotion~=nil
  if promotion then
   label.Text="Promote: "..promotion:upper()
   label.Position=UDim2.fromOffset(b.X-48,b.Y-34)
  end
  gui.Enabled=true
 end)
 local function update(fen,newDepth)
  depth=newDepth or depth
  version=version+1
  local id=version
  from=nil
  gui.Enabled=false
  if not fen then return end
  task.spawn(function()
   local last=os.clock()
   local ok,x,y,p=pcall(Hint.best,fen,depth,function()
    if os.clock()-last>.003 then
     task.wait()
     if id~=version then error("cancelled") end
     last=os.clock()
    end
   end)
   if id~=version then return end
   if not ok then
    if report then report("Search failed") end
    warn(x)
    return
   end
   from,to,promotion=x,y,p
   if report then report(x and (x.."  ->  "..y..(p and " = "..p:upper() or "")) or "No legal moves") end
  end)
 end
 return update,function()
  update(nil)
  connection:Disconnect()
  gui:Destroy()
 end,function(color)
  for _,barPart in ipairs({shaft,left,right}) do barPart.BackgroundColor3=color end
 end
end

-- Learn the twelve sprite identities only from a standard opening position.
local initial="rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -"
local function placement(b)
 local rows={}
 for r=7,0,-1 do
  local row,empty="",0
  for f=0,7 do
   local p=b[r*16+f]
   if p then
    if empty>0 then row=row..empty; empty=0 end
    row=row..p
   else empty=empty+1 end
  end
  rows[#rows+1]=empty>0 and row..empty or row
 end
 return table.concat(rows,"/")
end
local function fenOf(b)
 local rights=b.rights:gsub("-","")
 return placement(b)..(b.side==1 and " w " or " b ")..(rights=="" and "-" or rights).." "..(b.ep==-1 and "-" or sq(b.ep))
end
local function advance(b,target)
 if target==placement(b) then return b end
 if target==initial:match("^%S+") then return parse(initial) end
 local children={}
 for _,m in ipairs(moves(b)) do
  local n=play(b,m)
  if not check(n,b.side) then
   if placement(n)==target then return n end
   children[#children+1]=n
  end
 end
 local found
 for _,n in ipairs(children) do
  for _,m in ipairs(moves(n)) do
   local p=play(n,m)
   if not check(p,n.side) and placement(p)==target then
    if found then return nil end
    found=p
   end
  end
 end
 return found
end
local function visible(root)
 local n=root
 while n do
  if n:IsA("GuiObject") and not n.Visible then return false end
  if n:IsA("ScreenGui") and not n.Enabled then return false end
  n=n.Parent
 end
 return true
end
local function spriteBoard(root,flipped,known)
 local size,origin=root.AbsoluteSize,root.AbsolutePosition
 if size.X<64 or size.Y<64 then return nil end
 local grid,counts,items={},{},{}
 for _,obj in ipairs(root:GetDescendants()) do
  if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and obj.Visible and obj.Image~="" and obj.ImageTransparency<0.95 then
   local node=obj.Parent
   while node and node~=root and (not node:IsA("GuiObject") or node.Visible) do node=node.Parent end
   local w,h=obj.AbsoluteSize.X*8/size.X,obj.AbsoluteSize.Y*8/size.Y
   if node==root and w>=.32 and h>=.32 and w<=1.3 and h<=1.3 then
    local x=(obj.AbsolutePosition.X-origin.X)*8/size.X+w/2
    local y=(obj.AbsolutePosition.Y-origin.Y)*8/size.Y+h/2
    if x>=0 and y>=0 and x<8 and y<8 then
     local f,r=math.floor(x),7-math.floor(y)
     if flipped then f,r=7-f,7-r end
     local idx=r*16+f
     local id=table.concat({obj.Image,tostring(obj.ImageRectOffset),tostring(obj.ImageRectSize),tostring(obj.ImageColor3)},"|")
     counts[id]=(counts[id] or 0)+1
     items[#items+1]={idx,id}
    end
   end
  end
 end
 local count=0
 for _,entry in ipairs(items) do
  local idx,id=entry[1],entry[2]
  -- Ignore tiled backgrounds and transient highlights after calibration.
  if (known and known[id]) or (not known and counts[id]<=8) then
   if grid[idx] then return nil,count end
   grid[idx]=id
   count=count+1
  end
 end
 return grid,count
end
local function learn(grid)
 local b=parse(initial)
 local labels,ids={},{}
 for i=0,119 do
  local id,p=grid[i],b[i]
  if p and id then
   if (labels[id] and labels[id]~=p) or (ids[p] and ids[p]~=id) then return nil end
   labels[id],ids[p]=p,id
  elseif p or id then return nil end
 end
 return labels
end

-- Board contract: FEN string, MyColor ("w" or "b"), optional Flipped boolean.
if not game then return Hint end
local player=game:GetService("Players").LocalPlayer
if not player then
 error("Funk Arrow needs a LocalScript running on the player client during Play.")
end
local playerGui=player:WaitForChild("PlayerGui",15)
if not playerGui then error("Funk Arrow could not find PlayerGui.") end
local owner=script
local frame=owner and owner.Parent
if frame and not frame:IsA("GuiObject") then frame=nil end
-- Optional explicit board reference for a LocalScript in StarterPlayerScripts.
local link=owner and owner:FindFirstChild("Board")
if link and not link:IsA("ObjectValue") then link=nil end
if link then frame=link.Value end
if frame and not frame:IsA("GuiObject") then frame=nil end
local pinned=link~=nil or (frame and (frame:GetAttribute("FEN")~=nil or frame:GetAttribute("FunkBoard")==true))
local mode=1
local function flipped(root)
 root=root or frame
 local attr=root:GetAttribute("Flipped")
 if attr~=nil then return attr end
 if mode~=1 then return mode==3 end
 return root:GetAttribute("MyColor")=="b"
end
local function project(name)
 if not frame or not frame:IsDescendantOf(game) then return nil end
 local node=frame
 while node do
  if node:IsA("GuiObject") and not node.Visible then return nil end
  if node:IsA("ScreenGui") and not node.Enabled then return nil end
  node=node.Parent
 end
 local x,y=name:byte(1)-97,8-tonumber(name:sub(2))
 local flip=flipped()
 if flip then x,y=7-x,7-y end
 local size=frame.AbsoluteSize
 return frame.AbsolutePosition+Vector2.new((x+.5)*size.X/8,(y+.5)*size.Y/8)
end
local input=game:GetService("UserInputService")
local function make(kind,parent,props)
 local obj=Instance.new(kind)
 for k,v in pairs(props) do obj[k]=v end
 obj.Parent=parent
 return obj
end
local rgb=Color3.fromRGB
local mint,dim,ink=rgb(89,255,175),rgb(170,183,206),rgb(17,22,34)
local ui=make("ScreenGui",playerGui,{
 Name="RhythmHubChess",Enabled=true,DisplayOrder=501,ResetOnSpawn=false})
local function round(obj,r)
 make("UICorner",obj,{CornerRadius=UDim.new(0,r)})
 return obj
end
local function box(parent,x,y,w,h,color)
 return round(make("Frame",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
 BackgroundColor3=color,BorderSizePixel=0}),10)
end
local function text(parent,name,x,y,w,h,size,color,button)
 local t=make(button and "TextButton" or "TextLabel",parent,{
 Name=name,Text=name,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
 TextColor3=color,TextSize=size,Font=Enum.Font.GothamMedium,
 TextXAlignment=button and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
 BackgroundColor3=rgb(39,48,67),BackgroundTransparency=button and 0 or 1,BorderSizePixel=0})
 if button then round(t,7) end
 return t
end
local panel=box(ui,16,22,292,354,ink)
make("UIStroke",panel,{Color=rgb(61,76,94),Thickness=1})
local header=text(panel,"Rhythm Hub V2",16,0,178,46,18,mint)
header.Active=true
local minimize=text(panel,"-",210,8,30,30,20,dim,true)
local close=text(panel,"X",246,8,30,30,14,dim,true)
local open=text(ui,"Rhythm Hub",16,22,118,36,14,mint,true)
open.Visible=false
local body=box(panel,0,46,292,308,ink)
local status=text(body,"Searching for board",16,0,264,24,13,dim)
local card=box(body,14,31,264,66,rgb(24,43,47))
text(card,"FUNK CHESS    /    BEST MOVE",12,4,238,21,11,mint)
local best=text(card,"Waiting",12,23,240,38,21,rgb(244,250,255))
local function row(name,i)
 local y=107+i*42
 text(body,name,16,y,135,34,14,dim)
 return text(body,name,152,y,124,34,14,mint,true)
end
local power=row("Engine",0)
local side=row("Playing as",1)
local tint=row("Arrow color",2)
local level=row("Search depth",3)
text(body,"Right Shift   /   Show or hide panel",16,276,266,22,12,dim)
local enabled,depth,index=true,3,1
local names={"Auto","White","Black"}
local colors={{"Mint",mint},{"Sky",rgb(88,193,255)},{"Gold",rgb(255,203,72)},{"Rose",rgb(255,112,148)}}
panel.Visible=true
status.Text="Starting engine..."
local attached,update,cleanup,recolor=pcall(Hint.attach,project,3,function(msg) best.Text=msg end)
if not attached then
 warn("Funk Arrow: "..tostring(update))
 update=function() end
 cleanup=function() end
 recolor=function() end
end
local inferred,labels,position,previous,processedBoard,orientation
local reason="Waiting for starting board"
local function refresh()
 update(nil,depth)
 power.Text=enabled and "On" or "Off"
 power.TextColor3=enabled and mint or dim
 side.Text=names[mode]
 level.Text=depth.." ply"
 status.TextColor3=dim
 best.Text=enabled and "Waiting" or "Paused"
 if not attached then
  status.Text="Overlay failed - check Output"
  return
 end
 if not frame then
  status.Text="Searching for chessboard"
  best.Text="Waiting for board"
  return
 end
 local fen=frame:GetAttribute("FEN")
 if not fen or fen=="" then fen=inferred end
 local who=mode==2 and "w" or "b"
 if mode==1 then who=frame:GetAttribute("MyColor") or (flipped() and "b" or "w") end
 if not fen or fen=="" then status.Text=reason; return end
 local ok,pos=pcall(parse,fen)
 if not ok then status.Text="Invalid board position"; return end
 if who~="w" and who~="b" then status.Text="Select White or Black"; return end
 status.TextColor3=mint
 status.Text="Connected   /   "..(pos.side==1 and "White" or "Black").." to move"
 if not enabled then return end
 if pos.side~=(who=="w" and 1 or -1) then best.Text="Opponent's turn"; return end
 best.Text="Thinking..."
 update(fen,depth)
end
local function paint()
 tint.Text=colors[index][1]
 tint.TextColor3=colors[index][2]
 recolor(colors[index][2])
end
power.Activated:Connect(function() enabled=not enabled; refresh() end)
side.Activated:Connect(function() mode=mode%3+1; refresh() end)
level.Activated:Connect(function() depth=depth%4+1; refresh() end)
tint.Activated:Connect(function() index=index%#colors+1; paint() end)
local function toggle()
 panel.Visible=not panel.Visible
 open.Visible=not panel.Visible
end
close.Activated:Connect(toggle)
open.Activated:Connect(toggle)
local function move(x,y)
 local size=ui.AbsoluteSize
 panel.Position=UDim2.fromOffset(math.clamp(x,0,math.max(0,size.X-292)),math.clamp(y,0,math.max(0,size.Y-panel.Size.Y.Offset)))
end
local function fit() move(panel.Position.X.Offset,panel.Position.Y.Offset) end
minimize.Activated:Connect(function()
 body.Visible=not body.Visible
 minimize.Text=body.Visible and "-" or "+"
 panel.Size=UDim2.fromOffset(292,body.Visible and 354 or 46)
 fit()
end)
local drag,origin,start
header.InputBegan:Connect(function(ev)
 if ev.UserInputType==Enum.UserInputType.MouseButton1 or ev.UserInputType==Enum.UserInputType.Touch then
  drag,origin,start=ev,ev.Position,panel.Position
 end
end)
local connections={}
local function listen(signal,fn) connections[#connections+1]=signal:Connect(fn) end
listen(input.InputChanged,function(ev)
 if drag and (ev==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and ev.UserInputType==Enum.UserInputType.MouseMovement)) then
  move(start.X.Offset+ev.Position.X-origin.X,start.Y.Offset+ev.Position.Y-origin.Y)
 end
end)
listen(input.InputEnded,function(ev) if ev==drag then drag=nil end end)
listen(input.InputBegan,function(ev)
 if ev.KeyCode==Enum.KeyCode.RightShift and not input:GetFocusedTextBox() then toggle() end
end)
listen(ui:GetPropertyChangedSignal("AbsoluteSize"),fit)
local boardConnections={}
local function bindBoard(target)
 for _,connection in ipairs(boardConnections) do connection:Disconnect() end
 boardConnections={}
 frame=target and target:IsA("GuiObject") and target or nil
 local function watch(signal,fn)
  boardConnections[#boardConnections+1]=signal:Connect(fn)
 end
 local function reset()
  inferred,labels,position,previous,processedBoard,orientation=nil,nil,nil,nil,nil,nil
  reason="Waiting for starting board"
  refresh()
 end
 reset()
 if not frame then return end
 watch(frame:GetAttributeChangedSignal("FEN"),reset)
 watch(frame:GetAttributeChangedSignal("MyColor"),reset)
 watch(frame:GetAttributeChangedSignal("Flipped"),reset)
 local elapsed=0
 local function scan(dt)
  elapsed=elapsed+dt
  if elapsed<.15 then return end
  elapsed=0
  local direct=frame:GetAttribute("FEN")
  if direct and direct~="" then return end
  local flip=flipped()
  if orientation~=nil and orientation~=flip then reset() end
  orientation=flip
  local grid,count=spriteBoard(frame,flip,labels)
  if grid and not labels then labels=learn(grid) end
  local cells={}
  local readable=grid and labels
  if readable then
   for i,id in pairs(grid) do
    if not labels[id] then readable=false; break end
    cells[i]=labels[id]
   end
  end
  local token=readable and placement(cells) or "?"
  if token~=previous then
   previous,processedBoard=token,nil
   if inferred then inferred=nil; reason="Reading board..."; refresh() end
   return
  end
  if token==processedBoard then return end
  processedBoard=token
  local nextBoard
  if readable then nextBoard=advance(position or parse(initial),token) end
  if nextBoard then
   position=nextBoard
   inferred=fenOf(position)
  else
   inferred=nil
   reason=labels and "Waiting for legal position" or ("Board: "..tostring(count or 0).."/32 starting pieces")
  end
  refresh()
 end
 watch(game:GetService("RunService").Heartbeat,scan)
end
-- Search visible player UI only while unbound. Prefer explicit game data.
local function discover()
 local candidates={}
 local most,overlap=0,false
 for _,obj in ipairs(playerGui:GetDescendants()) do
  if obj:IsA("GuiObject") then
   local size=obj.AbsoluteSize
   if size.X>=96 and math.abs(size.X-size.Y)<=size.X*.07 and visible(obj) then
    local fen=obj:GetAttribute("FEN")
    if obj:GetAttribute("FunkBoard")==true or (type(fen)=="string" and pcall(parse,fen)) then
     return obj
    end
    if not obj:IsA("TextLabel") and not obj:IsA("TextButton") then
     candidates[#candidates+1]=obj
    end
   end
  end
 end
 table.sort(candidates,function(a,b) return a.AbsoluteSize.X>b.AbsoluteSize.X end)
 for _,root in ipairs(candidates) do
  local grid,count=spriteBoard(root,flipped(root))
  if grid and count==32 and learn(grid) then return root end
  if not grid then overlap=true end
  most=math.max(most,count or 0)
 end
 if #candidates==0 then return nil,"No visible square board" end
 if most==32 then return nil,"32 images / layout mismatch" end
 if overlap then return nil,"Overlapping board images" end
 if most==0 then return nil,"No matching piece images" end
 return nil,"Unmatched images: "..tostring(most)
end
local function discoverIfNeeded()
 if pinned then return end
 if frame and frame:IsDescendantOf(playerGui) and visible(frame) and (labels or frame:GetAttribute("FEN") or frame:GetAttribute("FunkBoard")) then return end
 local found,reasonText=discover()
 if found~=frame then bindBoard(found) end
 if not found and reasonText then status.Text=reasonText end
end
if link then listen(link:GetPropertyChangedSignal("Value"),function() bindBoard(link.Value) end) end
local function dispose()
 for _,connection in ipairs(boardConnections) do connection:Disconnect() end
 for _,c in ipairs(connections) do c:Disconnect() end
 cleanup()
end
ui.Destroying:Connect(dispose)
if owner then owner.Destroying:Connect(function() ui:Destroy() end) end
paint()
bindBoard(frame)
if not pinned then
 local poll=0
 listen(game:GetService("RunService").Heartbeat,function(dt)
  poll=poll+dt
  if poll>=.8 then
   poll=0
   discoverIfNeeded()
  end
 end)
 discoverIfNeeded()
end
print("Funk Arrow loaded: "..status.Text)
