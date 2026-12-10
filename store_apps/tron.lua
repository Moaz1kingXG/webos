local function openModem()
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then
if not rednet.isOpen(n) then rednet.open(n) end
return true
end
end
return false
end
local function lobby(proto,maxP,title)
local W,H=term.getSize()
local me=os.getComputerID()
local state,players,hostId,msg="menu",{me},nil,""
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setCursorPos(2,2) term.write(title.." - Multiplayer")
local function b(y,l,name,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(2,y) term.write(" "..l..string.rep(" ",19-#l)) btns[#btns+1]={y,name}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
if state=="menu" then
b(5,"Host a game","host",colors.blue,colors.white)
b(7,"Join a game","join",colors.lightGray,colors.black)
b(9,"Back","back",colors.lightGray,colors.black)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,12) term.write("Each player needs a modem. In CraftOS-PC:")
term.setCursorPos(2,13) term.write("attach top wireless_modem")
else
term.setCursorPos(2,4) term.write(state=="host" and "Waiting for players ("..#players.."/"..maxP..")" or "Joined. Waiting for the host to start...")
for i,id in ipairs(players) do
term.setCursorPos(4,5+i) term.write("Player "..i..(id==me and " (you)" or " (computer "..id..")"))
end
if state=="host" then b(12,"Start game","start",#players>=2 and colors.blue or colors.lightGray,#players>=2 and colors.white or colors.gray) end
b(14,"Cancel","cancel",colors.lightGray,colors.black)
end
if msg~="" then term.setBackgroundColor(colors.white) term.setTextColor(colors.red) term.setCursorPos(2,H-1) term.write(msg:sub(1,W-2)) end
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local act
for _,bn in ipairs(btns) do if c==bn[1] and b>=2 and b<=22 then act=bn[2] end end
if act=="host" then
if not openModem() then msg="No modem found." else
rednet.host(proto,"room"..me) state="host" players={me} msg=""
end
elseif act=="join" then
if not openModem() then msg="No modem found." else
msg="Searching..." draw()
local ids={rednet.lookup(proto)}
if #ids==0 then msg="No games found. Ask a friend to host first."
else hostId=ids[1] rednet.send(hostId,{t="join"},proto) state="join" msg="" end
end
elseif act=="start" and #players>=2 then
local seed=math.floor(os.clock()*1000+me)%100000
for _,id in ipairs(players) do
if id~=me then rednet.send(id,{t="start",players=players,seed=seed},proto) end
end
rednet.unhost(proto)
return {host=true,hostId=me,players=players,seed=seed,me=1}
elseif act=="cancel" or act=="back" then
if state=="host" then rednet.unhost(proto) end
return nil
end
elseif e=="rednet_message" and c==proto and type(b)=="table" then
local from,m=a,b
if state=="host" and m.t=="join" then
local have=false
for _,id in ipairs(players) do if id==from then have=true end end
if not have and #players<maxP then players[#players+1]=from end
for _,id in ipairs(players) do if id~=me then rednet.send(id,{t="plist",players=players},proto) end end
elseif state=="join" then
if m.t=="plist" then players=m.players
elseif m.t=="start" then
local idx=1
for i,id in ipairs(m.players) do if id==me then idx=i end end
return {host=false,hostId=hostId,players=m.players,seed=m.seed,me=idx}
end
end
end
end
end
local function indexOf(list,id) for i,v in ipairs(list) do if v==id then return i end end end
local GW,GH=24,14
local proto="webos-tron"
local cfg=lobby(proto,4,"Tron")
if not cfg then return end
local me=os.getComputerID()
local isHost=cfg.host
local players=cfg.players
local N=#players
local myIdx=cfg.me
local W,H=term.getSize()
local START={{3,7,1,0},{22,7,-1,0},{12,3,0,1},{12,12,0,-1}}
local COL={colors.red,colors.cyan,colors.yellow,colors.lime}
local grid,pl,win,gen
gen=0
local function setup()
grid={}
for y=1,GH do grid[y]={} for x=1,GW do grid[y][x]=0 end end
pl={}
for i=1,N do
local s=START[i]
pl[i]={x=s[1],y=s[2],dx=s[3],dy=s[4],ndx=s[3],ndy=s[4],alive=true}
grid[s[2]][s[1]]=i
end
win=nil
end
setup()
local function setDir(i,dx,dy)
local p=pl[i]
if p and p.alive and not (dx==-p.dx and dy==-p.dy) then p.ndx,p.ndy=dx,dy end
end
local function tick()
if win~=nil then return end
local nxt={}
for i,p in ipairs(pl) do
if p.alive then p.dx,p.dy=p.ndx,p.ndy nxt[i]={p.x+p.dx,p.y+p.dy} end
end
local dead={}
for i,n in pairs(nxt) do
if n[1]<1 or n[1]>GW or n[2]<1 or n[2]>GH or grid[n[2]][n[1]]~=0 then dead[i]=true end
for j,m in pairs(nxt) do if j~=i and m[1]==n[1] and m[2]==n[2] then dead[i]=true end end
end
for i,n in pairs(nxt) do
if dead[i] then pl[i].alive=false else pl[i].x,pl[i].y=n[1],n[2] grid[n[2]][n[1]]=i end
end
local alive,last=0,nil
for i,p in ipairs(pl) do if p.alive then alive=alive+1 last=i end end
if alive<=1 then win=last or 0 end
end
local function broadcast()
local heads={}
for i,p in ipairs(pl) do heads[i]={x=p.x,y=p.y,alive=p.alive} end
for _,id in ipairs(players) do
if id~=me then rednet.send(id,{t="st",heads=heads,win=win,gen=gen},proto) end
end
end
local function draw()
W,H=term.getSize()
local ox=math.floor((W-GW*2)/2)+1
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
local msg=(win==nil) and "Go!" or (win==0 and "Draw!" or ("P"..win.." wins"..(win==myIdx and " - that's you!" or "")))
term.setCursorPos(1,1) term.write(" Tron   You are P"..myIdx.."   "..msg)
term.setBackgroundColor(colors.gray)
for y=1,GH do term.setCursorPos(ox,y+1) term.write(string.rep(" ",GW*2)) end
for y=1,GH do for x=1,GW do
local v=grid[y][x]
if v~=0 then term.setBackgroundColor(COL[v]) term.setCursorPos(ox+(x-1)*2,y+1) term.write("  ") end
end end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write((win~=nil and isHost) and "Press R or tap to play again" or "Arrows/WASD, or tap to turn   Q quit")
end
local function steer(dx,dy)
if isHost then setDir(1,dx,dy) else rednet.send(cfg.hostId,{t="dir",dx=dx,dy=dy},proto) end
end
local tk=isHost and os.startTimer(0.16) or nil
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="key" then
if a==keys.q then break
elseif a==keys.up or a==keys.w then steer(0,-1) elseif a==keys.down or a==keys.s then steer(0,1)
elseif a==keys.left or a==keys.a then steer(-1,0) elseif a==keys.right or a==keys.d then steer(1,0)
elseif a==keys.r and isHost and win~=nil then gen=gen+1 setup() broadcast() end
elseif e=="mouse_click" then
if isHost and win~=nil then gen=gen+1 setup() broadcast()
else
local ox=math.floor((W-GW*2)/2)+1
local cx,cy=math.floor((b-ox)/2)+1,c-1
local h=pl[myIdx]
local dx,dy=cx-h.x,cy-h.y
if math.abs(dx)>=math.abs(dy) then if dx~=0 then steer(dx>0 and 1 or -1,0) end
elseif dy~=0 then steer(0,dy>0 and 1 or -1) end
end
elseif e=="timer" and isHost and a==tk then
tick() broadcast() tk=os.startTimer(0.16)
elseif e=="rednet_message" and c==proto and type(b)=="table" then
if isHost and b.t=="dir" then setDir(indexOf(players,a),b.dx,b.dy)
elseif not isHost and b.t=="st" then
if b.gen~=gen then gen=b.gen setup() end
for i,h in ipairs(b.heads) do
pl[i].x,pl[i].y,pl[i].alive=h.x,h.y,h.alive
if h.alive then grid[h.y][h.x]=i end
end
win=b.win
end
end
end
