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
local function search(b,depth,a,z,ply,tick)
 tick()
 local best,move=-1000000,nil
 for _,m in ipairs(moves(b)) do
  local n=play(b,m)
  if not check(n,b.side) then
   if depth==0 then return evaluate(b) end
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
function Hint.attach(project,depth)
 local gui=Instance.new("ScreenGui")
 gui.Name="FunkHint"
 gui.IgnoreGuiInset=true
 gui.ResetOnSpawn=false
 gui.DisplayOrder=30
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
  if not a or not b or (b-a).Magnitude<8 then gui.Enabled=false return end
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
 local function update(fen)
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
   if not ok then warn(x) return end
   from,to,promotion=x,y,p
  end)
 end
 return update,function() update(nil) connection:Disconnect() gui:Destroy() end
end

-- Board contract: FEN string, MyColor ("w" or "b"), optional Flipped boolean.
if not game then return Hint end
local frame=script.Parent
local function project(name)
 if not frame:IsDescendantOf(game) then return nil end
 local node=frame
 while node do
  if node:IsA("GuiObject") and not node.Visible then return nil end
  if node:IsA("ScreenGui") and not node.Enabled then return nil end
  node=node.Parent
 end
 local x,y=name:byte(1)-97,8-tonumber(name:sub(2))
 local flip=frame:GetAttribute("Flipped")
 if flip==nil then flip=frame:GetAttribute("MyColor")=="b" end
 if flip then x,y=7-x,7-y end
 local size=frame.AbsoluteSize
 return frame.AbsolutePosition+Vector2.new((x+.5)*size.X/8,(y+.5)*size.Y/8)
end
local update,cleanup=Hint.attach(project,3)
local function refresh()
 local fen=frame:GetAttribute("FEN")
 local side=frame:GetAttribute("MyColor")
 if type(fen)=="string" and (side=="w" or side=="b") and fen:match("^%S+ ([wb]) ")==side then
  update(fen)
 else update(nil) end
end
frame:GetAttributeChangedSignal("FEN"):Connect(refresh)
frame:GetAttributeChangedSignal("MyColor"):Connect(refresh)
script.Destroying:Connect(cleanup)
refresh()

