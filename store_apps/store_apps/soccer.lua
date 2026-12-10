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
local FW,FH=40,14
local proto="webos-soccer"
local cfg=lobby(proto,4,"Soccer")
if not cfg then return end
local me=os.getComputerID()
local isHost=cfg.host
local players=cfg.players
local N=#players
local myIdx=cfg.me
local W,H=term.getSize()
local SP={{8,7},{33,7},{8,11},{33,3}}
local st={ball={x=20,y=7,vx=0,vy=0},p={},s={0,0},tm=90,over=false}
local startT=os.clock()
local function resetPositions()
for i=1,N do st.p[i]={x=SP[i][1],y=SP[i][2],ldx=(i%2==1) and 1 or -1,ldy=0} end
st.ball={x=20,y=7,vx=0,vy=0}
end
resetPositions()
local function move(i,dx,dy)
local p,b=st.p[i],st.ball
if not p or st.over then return end
p.x=math.max(1,math.min(FW,p.x+dx)) p.y=math.max(1,math.min(FH,p.y+dy))
p.ldx,p.ldy=dx,dy
if math.abs(p.x-b.x)<1.3 and math.abs(p.y-b.y)<1.3 then
b.vx=math.max(-1.6,math.min(1.6,b.vx+dx)) b.vy=math.max(-1.6,math.min(1.6,b.vy+dy))
end
end
local function kick(i)
local p,b=st.p[i],st.ball
if not p or st.over then return end
if math.abs(p.x-b.x)<2.6 and math.abs(p.y-b.y)<2.6 then
local dx,dy=p.ldx,p.ldy
if dx==0 and dy==0 then dx=(i%2==1) and 1 or -1 end
local len=math.sqrt(dx*dx+dy*dy)
b.vx=dx/len*1.7 b.vy=dy/len*1.7
end
end
local function tick()
local b=st.ball
if not st.over then
b.x=b.x+b.vx b.y=b.y+b.vy
b.vx=b.vx*0.92 b.vy=b.vy*0.92
if math.abs(b.vx)<0.03 then b.vx=0 end
if math.abs(b.vy)<0.03 then b.vy=0 end
if b.y<1 then b.y=1 b.vy=-b.vy elseif b.y>FH then b.y=FH b.vy=-b.vy end
local goalRow=b.y>=5 and b.y<=10
if b.x<1 then
if goalRow then st.s[2]=st.s[2]+1 resetPositions() else b.x=1 b.vx=-b.vx end
elseif b.x>FW then
if goalRow then st.s[1]=st.s[1]+1 resetPositions() else b.x=FW b.vx=-b.vx end
end
st.tm=math.max(0,math.floor(90-(os.clock()-startT)))
if st.tm<=0 then st.over=true end
end
end
local function broadcast()
local ps={}
for i,p in ipairs(st.p) do ps[i]={x=p.x,y=p.y} end
local msg={t="st",ball={x=st.ball.x,y=st.ball.y},p=ps,s=st.s,tm=st.tm,over=st.over}
for _,id in ipairs(players) do if id~=me then rednet.send(id,msg,proto) end end
end
local btns={}
local function act(dx,dy)
if isHost then move(1,dx,dy) else rednet.send(cfg.hostId,{t="mv",dx=dx,dy=dy},proto) end
end
local function kickAct()
if isHost then kick(1) else rednet.send(cfg.hostId,{t="kick"},proto) end
end
local function draw()
W,H=term.getSize()
local ox=math.floor((W-FW)/2)+1
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.clearLine()
term.write(" RED "..st.s[1].."  -  "..st.s[2].." BLUE        "..string.format("%d:%02d",math.floor(st.tm/60),st.tm%60))
term.setBackgroundColor(colors.green)
for y=1,FH do term.setCursorPos(ox,y+1) term.write(string.rep(" ",FW)) end
term.setBackgroundColor(colors.lime)
for y=1,FH do term.setCursorPos(ox+19,y+1) term.write(" ") end
term.setBackgroundColor(colors.white)
for y=5,10 do term.setCursorPos(ox,y+1) term.write(" ") term.setCursorPos(ox+FW-1,y+1) term.write(" ") end
for i,p in ipairs(st.p) do
term.setBackgroundColor(i%2==1 and colors.red or colors.blue) term.setTextColor(colors.white)
term.setCursorPos(ox+math.floor(p.x+0.5)-1,math.floor(p.y+0.5)+1) term.write(tostring(i))
end
term.setBackgroundColor(colors.yellow) term.setTextColor(colors.black)
term.setCursorPos(ox+math.floor(st.ball.x+0.5)-1,math.floor(st.ball.y+0.5)+1) term.write("o")
btns={}
term.setBackgroundColor(colors.black) term.setCursorPos(1,H) term.clearLine()
local bx=2
local function tb(l,fn)
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(bx,H) term.write(" "..l.." ") btns[#btns+1]={bx,#l+2,fn} bx=bx+#l+3
end
tb("<",function() act(-1,0) end) tb("^",function() act(0,-1) end) tb("v",function() act(0,1) end)
tb(">",function() act(1,0) end) tb("Kick",kickAct)
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(bx+1,H) term.write("You are P"..myIdx..(myIdx%2==1 and " (red)" or " (blue)"))
if st.over then
local w=st.s[1]>st.s[2] and "RED WINS" or st.s[2]>st.s[1] and "BLUE WINS" or "DRAW"
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(ox+12,8) term.write("  "..w.." - "..(isHost and "press R" or "host: R").."  ")
end
end
local DIRS={[keys.left]={-1,0},[keys.right]={1,0},[keys.up]={0,-1},[keys.down]={0,1},
[keys.a]={-1,0},[keys.d]={1,0},[keys.w]={0,-1},[keys.s]={0,1}}
local tk=isHost and os.startTimer(0.1) or nil
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="key" then
if a==keys.q then break end
local d=DIRS[a]
if d then
if isHost then move(1,d[1],d[2]) else rednet.send(cfg.hostId,{t="mv",dx=d[1],dy=d[2]},proto) end
elseif a==keys.space then
if isHost then kick(1) else rednet.send(cfg.hostId,{t="kick"},proto) end
elseif a==keys.r and isHost and st.over then
st.s={0,0} resetPositions() startT=os.clock() st.over=false st.tm=90
end
elseif e=="mouse_click" and c==H then
for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() break end end
elseif e=="timer" and isHost and a==tk then
tick() broadcast() tk=os.startTimer(0.1)
elseif e=="rednet_message" and c==proto and type(b)=="table" then
if isHost then
local i=indexOf(players,a)
if i and b.t=="mv" then move(i,b.dx,b.dy) elseif i and b.t=="kick" then kick(i) end
elseif b.t=="st" then
st.ball={x=b.ball.x,y=b.ball.y,vx=0,vy=0} st.p=b.p st.s=b.s st.tm=b.tm st.over=b.over
end
end
end
