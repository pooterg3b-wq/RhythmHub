-- ChessHub V2.1 Standalone | private study board, no external chess engine.
-- Original classical engine. Does not inspect or interact with a live game.
local P=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local root=P.LocalPlayer:WaitForChild("PlayerGui")
local prior=root:FindFirstChild("ChessHubStandalone")
if prior then prior:Destroy() end
local START="rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
local V={p=100,n=320,b=335,r=500,q=900,k=0}
local D={n={-33,-31,-18,-14,14,18,31,33},b={-17,-15,15,17},r={-16,-1,1,16},q={-17,-16,-15,-1,1,15,16,17},k={-17,-16,-15,-1,1,15,16,17}}
local function on(i) return i>=0 and i<128 and bit32.band(i,136)==0 end
local function side(p) return p=="." and 0 or (p==p:upper() and 1 or -1) end
local function sq(i) return string.char(97+i%16)..tostring(8-math.floor(i/16)) end
local function idx(s) return (8-tonumber(s:sub(2,2)))*16+s:byte(1)-97 end
local function key(m) return sq(m[1])..sq(m[2])..(m[3] or "") end
local function parse(fen)
 local a,t,c,e,h,f=fen:match("^%s*(%S+)%s+(%S+)%s+(%S+)%s+(%S+)%s+(%d+)%s+(%d+)%s*$")
 assert(a and (t=="w" or t=="b"),"Invalid FEN")
 assert(c=="-" or c:match("^K?Q?k?q?$"),"Invalid castling rights")
 assert(e=="-" or e:match("^[a-h][36]$"),"Invalid en passant")
 local s={b={},t=t=="w" and 1 or -1,c=0,ep=e=="-" and -1 or idx(e),half=tonumber(h),full=tonumber(f)}
 local row=0;local kings={K=0,k=0}
 for r in a:gmatch("[^/]+") do
  local col=0
  for p in r:gmatch(".") do
   local n=tonumber(p)
   if n then assert(n>=1 and n<=8);for j=1,n do s.b[row*16+col]=".";col+=1 end
   else assert(p:match("^[PNBRQKpnbrqk]$"));assert(not(p:lower()=="p" and (row==0 or row==7)));s.b[row*16+col]=p;col+=1;if kings[p] then kings[p]+=1 end end
  end
  assert(col==8,"Invalid rank");row+=1
 end
 assert(row==8 and kings.K==1 and kings.k==1 and s.full>=1,"Invalid board")
 for i,k in ipairs({"K","Q","k","q"}) do if c:find(k,1,true) then s.c+=2^(i-1) end end
 return s
end
local function attacked(s,to,by)
 for _,d in ipairs({-1,1}) do local f=to+16*by+d;if on(f) and s.b[f]==(by==1 and "P" or "p") then return true end end
 for _,d in ipairs(D.n) do local f=to+d;if on(f) and s.b[f]==(by==1 and "N" or "n") then return true end end
 for _,d in ipairs(D.q) do
  local f=to+d
  while on(f) do
   local p=s.b[f]
   if p~="." then
    if side(p)==by then local k=p:lower();local diag=math.abs(d)==15 or math.abs(d)==17
     if k=="q" or (k=="k" and f==to+d) or (diag and k=="b") or (not diag and k=="r") then return true end
    end
    break
   end
   f+=d
  end
 end
 return false
end
local function check(s,c)
 for i=0,127 do if on(i) and s.b[i]==(c==1 and "K" or "k") then return attacked(s,i,-c) end end
 return true
end
local function apply(s,m)
 local n={b=table.clone(s.b),t=-s.t,c=s.c,ep=-1,half=s.half+1,full=s.full+(s.t==-1 and 1 or 0)}
 local f,t,p,flag=m[1],m[2],m[3],m[4];local piece=s.b[f];local victim=s.b[t]
 n.b[f]=".";n.b[t]=p and (s.t==1 and p:upper() or p) or piece
 if flag=="ep" then n.b[t+16*s.t]="." end
 if flag=="castle" then local rf=t>f and f+3 or f-4;local rt=t>f and f+1 or f-1;n.b[rt]=n.b[rf];n.b[rf]="." end
 local mask=piece=="K" and 3 or piece=="k" and 12 or 0
 local rooks={[119]=1,[112]=2,[7]=4,[0]=8}
 if piece:lower()=="r" then mask=bit32.bor(mask,rooks[f] or 0) end
 if victim:lower()=="r" then mask=bit32.bor(mask,rooks[t] or 0) end
 n.c=bit32.band(s.c,bit32.bnot(mask))
 if piece:lower()=="p" then if math.abs(t-f)==32 then n.ep=(t+f)/2 end;n.half=0 end
 if victim~="." or flag=="ep" then n.half=0 end
 return n
end
local function legal(s)
 local out={}
 local function add(f,t,p,flag)
  if s.b[t]:lower()=="k" then return end
  local m={f,t,p,flag};if not check(apply(s,m),s.t) then out[#out+1]=m end
 end
 for f=0,127 do if on(f) and side(s.b[f])==s.t then
  local p=s.b[f]:lower()
  if p=="p" then
   local function pawn(t,flag)
    if math.floor(t/16)==0 or math.floor(t/16)==7 then for _,q in ipairs({"q","r","b","n"}) do add(f,t,q,flag) end else add(f,t,nil,flag) end
   end
   local t=f-16*s.t
   if on(t) and s.b[t]=="." then pawn(t);local u=t-16*s.t;if math.floor(f/16)==(s.t==1 and 6 or 1) and s.b[u]=="." then pawn(u) end end
   for _,d in ipairs({-1,1}) do local u=t+d
    if on(u) then if side(s.b[u])==-s.t then pawn(u) elseif u==s.ep and s.b[u]=="." and s.b[u+16*s.t]==(s.t==1 and "p" or "P") then pawn(u,"ep") end end
   end
  else
   for _,d in ipairs(D[p]) do local t=f+d
    while on(t) and side(s.b[t])~=s.t do add(f,t);if s.b[t]~="." or p=="k" or p=="n" then break end;t+=d end
   end
   if p=="k" and f==(s.t==1 and 116 or 4) and not check(s,s.t) then
    local bit=s.t==1 and 1 or 4;local r=s.t==1 and "R" or "r"
    if bit32.band(s.c,bit)~=0 and s.b[f+3]==r and s.b[f+1]=="." and s.b[f+2]=="." and not attacked(s,f+1,-s.t) and not attacked(s,f+2,-s.t) then add(f,f+2,nil,"castle") end
    if bit32.band(s.c,bit*2)~=0 and s.b[f-4]==r and s.b[f-1]=="." and s.b[f-2]=="." and s.b[f-3]=="." and not attacked(s,f-1,-s.t) and not attacked(s,f-2,-s.t) then add(f,f-2,nil,"castle") end
   end
  end
 end end
 return out
end
local function insufficient(s)
 local count=0;local allB=true;local color=nil
 for i=0,127 do if on(i) then local p=s.b[i]:lower()
  if p=="p" or p=="r" or p=="q" then return false end
  if p=="n" or p=="b" then count+=1;if p=="n" then allB=false else local c=(i%16+math.floor(i/16))%2;if color~=nil and c~=color then allB=false end;color=c end end
 end end
 return count<=1 or allB
end
local function evaluate(s)
 local total,phase=0,0
 local files={[1]={},[-1]={}};local bishops={[1]=0,[-1]=0}
 for i=0,127 do if on(i) then local p=s.b[i]:lower();if p=="n" or p=="b" then phase+=1 elseif p=="r" then phase+=2 elseif p=="q" then phase+=4 end;if p=="p" then local f=i%16;local c=side(s.b[i]);files[c][f]=(files[c][f] or 0)+1 end end end
 local opening=math.min(1,phase/24)
 for i=0,127 do if on(i) and s.b[i]~="." then
  local p=s.b[i]:lower();local c=side(s.b[i]);local f=i%16;local r=math.floor(i/16);local advance=c==1 and 6-r or r-1;local center=7-math.abs(f-3.5)-math.abs(r-3.5)
  local v=V[p]
  if p=="p" then
   v+=advance*7+center*3
   if (files[c][f] or 0)>1 then v-=12 end
   if not files[c][f-1] and not files[c][f+1] then v-=13 end
   local passed=true
   for j=0,127 do if on(j) and s.b[j]==(c==1 and "p" or "P") and math.abs(j%16-f)<=1 and (c==1 and j<i or c==-1 and j>i) then passed=false;break end end
   if passed then v+=advance*advance*3 end
  elseif p=="n" then v+=center*12
  elseif p=="b" then bishops[c]+=1;v+=center*6
  elseif p=="r" then if not files[c][f] then v+=not files[-c][f] and 20 or 12 end
  elseif p=="q" then v+=center*2
  elseif p=="k" then
   v+=center*(1-opening)*10-center*opening*8
   if (f==6 or f==2) and r==(c==1 and 7 or 0) then v+=35*opening end
   for df=-1,1 do local j=i-16*c+df;if on(j) and s.b[j]==(c==1 and "P" or "p") then v+=9*opening end end
  end
  total+=c*v
 end end
 for _,c in ipairs({1,-1}) do if bishops[c]>=2 then total+=c*25 end end
 return total*s.t+8
end
local function poskey(s)
 local b={};for i=0,127 do if on(i) then b[#b+1]=s.b[i] end end
 return table.concat(b)..":"..s.t..":"..s.c..":"..s.ep
end
local function order(s,m)
 local p=s.b[m[1]]:lower();local v=s.b[m[2]]:lower()
 return (V[v] or 0)*10-(V[p] or 0)+(m[3] and 9000+V[m[3]] or 0)+(m[4]=="ep" and 1000 or 0)
end
local function sorted(s,moves,preferred)
 table.sort(moves,function(a,b)
  local x=order(s,a)+(key(a)==preferred and 100000 or 0);local y=order(s,b)+(key(b)==preferred and 100000 or 0)
  if x==y then return key(a)<key(b) end;return x>y
 end)
 return moves
end
local MATE=100000
local function analyse(s,maxDepth,budget,cancel)
 local nodes=0;local deadline=os.clock()+budget;local tt={};local stopped=false
 local function tick()
  nodes+=1
  if nodes%128==0 then task.wait();if cancel() or os.clock()>deadline then stopped=true end end
  return not stopped
 end
 local search
 local function qsearch(p,alpha,beta,ply,left)
  if not tick() then return 0 end
  local moves=legal(p);local checked=check(p,p.t)
  if #moves==0 then return checked and -MATE+ply or 0 end
  if p.half>=100 or insufficient(p) then return 0 end
  local stand=evaluate(p)
  if left<=0 then return stand end
  if not checked then if stand>=beta then return stand end;alpha=math.max(alpha,stand) end
  for _,m in ipairs(sorted(p,moves)) do
   if checked or p.b[m[2]]~="." or m[3] or m[4]=="ep" then
    local score=-qsearch(apply(p,m),-beta,-alpha,ply+1,left-1)
    if stopped then return 0 end
    if score>=beta then return score end;alpha=math.max(alpha,score)
   end
  end
  return alpha
 end
 search=function(p,depth,alpha,beta,ply)
  if depth<=0 then return qsearch(p,alpha,beta,ply,3) end
  if not tick() then return 0,{} end
  local k=poskey(p)..":"..p.half..":"..ply
  local entry=tt[k];local original=alpha;local originalBeta=beta
  if entry and entry.d>=depth then
   if entry.flag=="exact" then return entry.v,entry.pv end
   if entry.flag=="lower" then alpha=math.max(alpha,entry.v) else beta=math.min(beta,entry.v) end
   if alpha>=beta then return entry.v,entry.pv end
  end
  local moves=legal(p)
  if #moves==0 then return check(p,p.t) and -MATE+ply or 0,{} end
  if p.half>=100 or insufficient(p) then return 0,{} end
  local best=-MATE*2;local pv={}
  for _,m in ipairs(sorted(p,moves,entry and entry.pv[1] and key(entry.pv[1]))) do
   local v,line=search(apply(p,m),depth-1,-beta,-alpha,ply+1);v=-v
   if stopped then return 0,{} end
   if v>best then best=v;pv={m};for _,x in ipairs(line or {}) do pv[#pv+1]=x end end
   alpha=math.max(alpha,v);if alpha>=beta then break end
  end
  tt[k]={d=depth,v=best,pv=pv,flag=best<=original and "upper" or best>=originalBeta and "lower" or "exact"}
  return best,pv
 end
 local moves=legal(s);local completed={};local done=0
 for _,m in ipairs(moves) do completed[#completed+1]={m=m,v=-evaluate(apply(s,m)),line={m}} end
 table.sort(completed,function(a,b)return a.v>b.v end)
 if s.half>=100 or insufficient(s) then return {},0,0 end
 for d=1,maxDepth do
  local nextResults={}
  for _,r in ipairs(completed) do
   local value,pv=search(apply(s,r.m),d-1,-MATE*2,MATE*2,1)
   if stopped then break end
   local line={r.m};for _,m in ipairs(pv or {}) do line[#line+1]=m end
   nextResults[#nextResults+1]={m=r.m,v=-value,line=line}
  end
  if stopped then break end
  table.sort(nextResults,function(a,b) if a.v==b.v then return key(a.m)<key(b.m) end return a.v>b.v end)
  completed=nextResults;done=d
  if #completed==0 or os.clock()>deadline then break end
 end
 return completed,done,nodes
end
local function reason(s,m)
 local p=s.b[m[1]]:lower();local n=apply(s,m);local t={}
 if check(s,s.t) then t[#t+1]="Escapes check." end
 if m[4]=="castle" then t[#t+1]="Improves king safety and rook activity." end
 if s.b[m[2]]~="." or m[4]=="ep" then t[#t+1]="Captures material; check the continuation for recaptures." end
 if m[3] then t[#t+1]="Promotes the pawn." end
 if check(n,n.t) then t[#t+1]="Forces a response to check." end
 if (p=="n" or p=="b") and math.floor(m[1]/16)==(s.t==1 and 7 or 0) then t[#t+1]="Develops a minor piece." end
 if m[2]==51 or m[2]==52 or m[2]==67 or m[2]==68 then t[#t+1]="Occupies a central square." end
 if attacked(s,m[1],-s.t) and not attacked(n,m[2],-s.t) then t[#t+1]="Moves an attacked piece out of danger." end
 if #t==0 then t[1]="Preferred by the material, pawn structure and positional search; examine the reply." end
 return table.concat(t," ")
end
local function threats(s)
 local t={}
 if check(s,s.t) then t[#t+1]="King is in check: respond immediately." end
 for i=0,127 do if on(i) and side(s.b[i])==s.t and s.b[i]:lower()~="k" and attacked(s,i,-s.t) then
  t[#t+1]=(not attacked(s,i,s.t) and "Undefended attacked piece: " or "Attacked piece: ")..sq(i).." ("..s.b[i]..")."
 end end
 return #t>0 and table.concat(t,"\n") or "No directly attacked piece detected. Look for developing threats in candidate lines."
end
local book={
 {"Italian Game","e2e4 e7e5 g1f3 b8c6 f1c4","Develop, pressure f7 and castle."},
 {"Ruy Lopez","e2e4 e7e5 g1f3 b8c6 f1b5","Pressure the knight defending e5."},
 {"Queen's Gambit","d2d4 d7d5 c2c4","Challenge Black's central pawn."},
 {"Caro-Kann","e2e4 c7c6 d2d4 d7d5","Prepare a solid central challenge."},
 {"French Defense","e2e4 e7e6 d2d4 d7d5","Build a compact center and seek pawn breaks."},
 {"Sicilian Defense","e2e4 c7c5 g1f3 d7d6 d2d4","Create an asymmetric center."},
 {"London System","d2d4 d7d5 g1f3 g8f6 c1f4","Develop the bishop outside the pawn chain."},
 {"Scandinavian","e2e4 d7d5","Challenge the center immediately."},
}
local function lesson(name,line)
 local s=parse(START);local states={s}
 for k in line:gmatch("%S+") do local found
  for _,m in ipairs(legal(s)) do if key(m)==k then found=m;break end end
  assert(found,"Invalid study line: "..name.." "..k);s=apply(s,found);states[#states+1]=s
 end
 return states
end
local function perft(s,d)
 if d==0 then return 1 end;local n=0;for _,m in ipairs(legal(s)) do n+=perft(apply(s,m),d-1) end;return n
end
local testOK,testError=pcall(function()
 assert(perft(parse(START),1)==20);assert(perft(parse(START),2)==400)
 for _,b in ipairs(book) do lesson(b[1],b[2]) end
end)
local function new(class,parent,props)
 local o=Instance.new(class);for k,v in pairs(props) do o[k]=v end;o.Parent=parent;return o
end
local bg=Color3.fromRGB(13,13,16);local card=Color3.fromRGB(28,26,31);local red=Color3.fromRGB(152,28,44);local white=Color3.fromRGB(238,235,240)
local gui=new("ScreenGui",root,{Name="ChessHubStandalone",ResetOnSpawn=false,DisplayOrder=1000})
local frame=new("Frame",gui,{Size=UDim2.fromOffset(800,520),Position=UDim2.new(.5,-400,.5,-260),BackgroundColor3=bg,BorderSizePixel=0})
local scale=new("UIScale",frame,{Scale=1})
local cam=workspace.CurrentCamera
if cam then scale.Scale=math.max(.25,math.min(1,(cam.ViewportSize.X-20)/800,(cam.ViewportSize.Y-55)/520)) end
new("UIStroke",frame,{Color=red,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
new("Frame",frame,{Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,3),BackgroundColor3=red,BorderSizePixel=0})
local function label(text,x,y,w,h,size)
 return new("TextLabel",frame,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Font=Enum.Font.Code,TextSize=size or 14,TextColor3=white,BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
end
local function button(text,x,y,w,h,fn)
 local b=new("TextButton",frame,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=card,TextColor3=white,Font=Enum.Font.Code,TextSize=14,BorderSizePixel=0});b.Activated:Connect(fn);return b
end
local title=label("CHESSHUB V2.1   /   OFFLINE STUDY",12,4,645,31,20)
title.Active=true
local headerHelp=label("DRAG",660,4,39,31,10)
headerHelp.TextColor3=Color3.fromRGB(160,150,160)
local controls={}
local dragging=false
local dragStart,dragOrigin,dragTouch
local function bind(signal,fn)
 local c=signal:Connect(fn);controls[#controls+1]=c;return c
end
local function clampPosition(x,y)
 local size=gui.AbsoluteSize
 local w,h=frame.AbsoluteSize.X,frame.AbsoluteSize.Y
 frame.Position=UDim2.fromOffset(math.clamp(x,0,math.max(0,size.X-w)),math.clamp(y,0,math.max(0,size.Y-h)))
end
local restore=new("TextButton",gui,{Text="CHESSHUB  |  OPEN",Position=UDim2.fromOffset(12,12),Size=UDim2.fromOffset(164,30),BackgroundColor3=card,TextColor3=white,Font=Enum.Font.Code,TextSize=13,BorderSizePixel=0,Visible=false})
new("UIStroke",restore,{Color=red,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
local function setOpen(open)
 dragging=false
 frame.Visible=open
 restore.Visible=not open
end
bind(restore.Activated,function() setOpen(true) end)
local mini=button("-",712,7,33,25,function() setOpen(false) end)
mini.TextSize=20
local exit=button("X",751,7,37,25,function() gui:Destroy() end)
exit.BackgroundColor3=red
bind(title.InputBegan,function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
  dragging=true
  dragTouch=input.UserInputType==Enum.UserInputType.Touch and input or nil
  dragStart=Vector2.new(input.Position.X,input.Position.Y)
  dragOrigin=frame.AbsolutePosition-gui.AbsolutePosition
 end
end)
bind(UIS.InputChanged,function(input)
 if not dragging then return end
 if (dragTouch and input==dragTouch) or (not dragTouch and input.UserInputType==Enum.UserInputType.MouseMovement) then
  local delta=Vector2.new(input.Position.X,input.Position.Y)-dragStart
  clampPosition(dragOrigin.X+delta.X,dragOrigin.Y+delta.Y)
 end
end)
bind(UIS.InputEnded,function(input)
 if (dragTouch and input==dragTouch) or input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false;dragTouch=nil end
end)
if cam then
 bind(cam:GetPropertyChangedSignal("ViewportSize"),function()
  scale.Scale=math.max(.25,math.min(1,(cam.ViewportSize.X-20)/800,(cam.ViewportSize.Y-55)/520))
  local p=frame.AbsolutePosition-gui.AbsolutePosition
  clampPosition(p.X,p.Y)
 end)
end
local status=label(testOK and "Engine self-check passed (20 / 400; opening lines)" or "Self-check failed: "..tostring(testError),12,36,775,24,12)
local fenBox=new("TextBox",frame,{Position=UDim2.fromOffset(12,478),Size=UDim2.fromOffset(560,30),Text=START,ClearTextOnFocus=false,BackgroundColor3=card,TextColor3=white,Font=Enum.Font.Code,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left})
local report=new("ScrollingFrame",frame,{Position=UDim2.fromOffset(390,102),Size=UDim2.fromOffset(398,365),BackgroundColor3=card,BorderSizePixel=0,ScrollBarThickness=5,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
local output=new("TextLabel",report,{Size=UDim2.new(1,-12,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,Text="Select a level, then Analyse. This board is independent of other games.",TextColor3=white,TextSize=14,Font=Enum.Font.Code,BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
local s=parse(START);local history={s};local selectSquare=nil;local flip=false;local gen=0;local busy=false;local cells={};local refresh;local hints={};local pending=nil
local glyph={K="♔",Q="♕",R="♖",B="♗",N="♘",P="♙",k="♚",q="♛",r="♜",b="♝",n="♞",p="♟",["."]=""}
local function commit(m) s=apply(s,m);history[#history+1]=s;selectSquare=nil;pending=nil;hints={};gen+=1;refresh() end
local promotion={}
for i,p in ipairs({"q","r","b","n"}) do local pr=p;promotion[pr]=button(pr:upper(),390+(i-1)*48,437,43,25,function()
 if pending then for _,m in ipairs(pending) do if m[3]==pr then commit(m);break end end end
end);promotion[pr].Visible=false;promotion[pr].ZIndex=5 end
local function choose(i)
 if busy then return end
 if pending then pending=nil;refresh();return end
 if side(s.b[i])==s.t then selectSquare=i;refresh();return end
 local options={}
 for _,m in ipairs(legal(s)) do if m[1]==selectSquare and m[2]==i then options[#options+1]=m end end
 if #options==1 then commit(options[1]) elseif #options>1 then pending=options;refresh() end
end
for j=0,63 do
 local n=j;local x=j%8;local y=math.floor(j/8)
 cells[j]=button("",12+x*46,98+y*46,46,46,function() local k=flip and 63-n or n;choose(math.floor(k/8)*16+k%8) end)
 cells[j].Font=Enum.Font.GothamBold;cells[j].TextSize=27
end
refresh=function()
 local moves=legal(s);local targets={}
 for _,m in ipairs(moves) do if m[1]==selectSquare then targets[m[2]]=true end end
 for j=0,63 do local k=flip and 63-j or j;local i=math.floor(k/8)*16+k%8;local b=cells[j]
  b.Text=glyph[s.b[i]]
  if i==selectSquare then b.BackgroundColor3=Color3.fromRGB(175,130,48)
  elseif targets[i] then b.BackgroundColor3=Color3.fromRGB(60,128,74)
  elseif hints[i] then b.BackgroundColor3=Color3.fromRGB(60,108,160)
  else b.BackgroundColor3=((math.floor(k/8)+k%8)%2==0) and Color3.fromRGB(192,175,151) or Color3.fromRGB(99,79,67) end
  b.TextColor3=side(s.b[i])==-1 and Color3.fromRGB(15,15,18) or Color3.fromRGB(255,255,245)
 end
 for _,b in pairs(promotion) do b.Visible=pending~=nil end
 status.Text=#moves==0 and (check(s,s.t) and "Checkmate" or "Stalemate") or insufficient(s) and "Draw: insufficient material" or ((s.t==1 and "White" or "Black").." to move"..(check(s,s.t) and " | CHECK" or "")..(pending and " | Choose promotion" or ""))
end
local presets={{"Beginner",2,.8},{"Intermediate",3,1.5},{"Club",4,2.5},{"Master",5,4},{"Maximum",6,7}}
local level=1;local levelBtn
levelBtn=button("Beginner",390,64,135,30,function() if not busy then level=level%#presets+1;levelBtn.Text=presets[level][1] end end)
button("Analyse",531,64,126,30,function()
 if busy or not testOK then return end
 busy=true;gen+=1;local token=gen;local p=s;local preset=presets[level]
 output.Text="Calculating..."
 task.spawn(function()
  local ok,results,d,n=pcall(analyse,p,preset[2],preset[3],function() return token~=gen or not gui.Parent end)
  busy=false;if token~=gen or not gui.Parent then return end
  if not ok then output.Text="Engine error: "..tostring(results);return end
  local lines={"Depth "..d.." | "..n.." nodes","Scores from side-to-move perspective; approximate.",""}
  if d==0 and #results>0 then lines[#lines+1]="Search budget exhausted; static estimates only." end
  for i=1,math.min(5,#results) do local r=results[i];local pv={};for _,m in ipairs(r.line) do pv[#pv+1]=key(m) end
   lines[#lines+1]=i..". "..key(r.m).."   "..(math.abs(r.v)>99000 and (r.v>0 and "Mating line" or "Mated line") or string.format("%+.2f",r.v/100))
   lines[#lines+1]=reason(p,r.m);lines[#lines+1]="Line: "..table.concat(pv," ").."\n"
  end
  lines[#lines+1]="THREATS / DEFENSE\n"..threats(p)
  if results[1] then local m=results[1].m;hints={[m[1]]=true,[m[2]]=true};lines[#lines+1]="Preferred response: "..key(m) end
  output.Text=table.concat(lines,"\n");refresh()
 end)
end)
button("Flip",663,64,125,30,function() flip=not flip;refresh() end)
button("Undo",12,64,88,30,function() if not busy and #history>1 then table.remove(history);s=history[#history];selectSquare=nil;pending=nil;hints={};refresh() end end)
local function reset(p) gen+=1;s=p;history={s};selectSquare=nil;pending=nil;hints={};refresh() end
button("Reset",104,64,88,30,function() if not busy then reset(parse(START));output.Text="Starting position." end end)
local bookIndex=0
button("Openings",196,64,180,30,function()
 if busy then return end
 bookIndex=bookIndex%#book+1;local b=book[bookIndex]
 output.Text=b[1].."\n\n"..b[3].."\n\nStudy sequence:\n"..b[2].."\n\nUse the independent board to replay these moves."
 reset(parse(START))
end)
button("Load FEN",579,478,100,30,function()
 if busy then return end
 local ok,p=pcall(parse,fenBox.Text)
 if not ok then output.Text="Invalid FEN: "..tostring(p);return end
 if check(p,-p.t) then output.Text="Invalid FEN: side not to move is in check.";return end
 reset(p);output.Text="Manual position loaded."
end)
button("Close",686,478,102,30,function() gui:Destroy() end)
bind(UIS.InputBegan,function(i) if i.KeyCode==Enum.KeyCode.RightShift and not UIS:GetFocusedTextBox() then setOpen(not frame.Visible) end end)
gui.Destroying:Connect(function()
 gen+=1;dragging=false
 for _,c in ipairs(controls) do c:Disconnect() end
 table.clear(controls)
end)
refresh()
if not testOK then output.Text="Engine self-check failed; analysis disabled: "..tostring(testError) end
