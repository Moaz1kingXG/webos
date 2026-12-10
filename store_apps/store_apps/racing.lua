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
local TL,LANES=300,3
local proto="webos-racing"
local cfg=lobby(proto,4,"Racing")
if not cfg then return end
local me=os.getComputerID()
local players=cfg.players
local N=#players
local myIdx=cfg.me
local W,H=term.getSize()
local cols={colors.red,colors.blue,colors.yellow,colors.lime}
local seed=cfg.seed
local function rnd(n) seed=(seed*1103515245+12345)%2147483648 return seed%n+1 end
local obs={}
do local x=14 while x<TL-8 do obs[#obs+1]={x=x,l=rnd(LANES)} x=x+5+rnd(7) end end
local hitMine={}
local car={}
for _,id in ipairs(players) do car[id]={x=0,lane=2,v=0} end
local mine=car[me]
local nitro,vmax=3,11
local t0=os.clock()+3
local tk=os.startTimer(0.1)
local function tick()
local now=os.clock()
if now<t0 or mine.fin then return end
local prev=mine.x
if mine.v>vmax then mine.v=math.max(vmax,mine.v-0.5) else mine.v=math.min(vmax,mine.v+0.7) end
mine.x=mine.x+mine.v*0.1
for i,o in ipairs(obs) do
if not hitMine[i] and o.l==mine.lane and prev<o.x+1 and mine.x>=o.x then hitMine[i]=true mine.v=2 end
end
if mine.x>=TL then
mine.x=TL mine.fin=now-t0
rednet.broadcast({t="fin",time=mine.fin},proto)
end
rednet.broadcast({t="pos",x=mine.x,l=mine.lane},proto)
end
local btns={}
local function laneUp() if mine.lane>1 then mine.lane=mine.lane-1 end end
local function laneDown() if mine.lane<LANES then mine.lane=mine.lane+1 end end
local function boost() if nitro>0 and os.clock()>=t0 then nitro=nitro-1 mine.v=mine.v+5 end end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(1,1)
term.write(" Racing  P"..myIdx.."   Speed "..math.floor(mine.v*10).." km/h   Nitro "..nitro)
local bw=W-14
for i,id in ipairs(players) do
local c=car[id]
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,1+i) term.write(" P"..i..(id==me and "*" or " ").." ")
term.setBackgroundColor(colors.gray) term.write(string.rep(" ",bw))
term.setBackgroundColor(cols[i]) term.setCursorPos(6,1+i) term.write(string.rep(" ",math.floor(bw*c.x/TL)))
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(7+bw,1+i) term.write(c.fin and string.format("%.1fs",c.fin) or math.floor(c.x/TL*100).."%")
end
local ry0=N+3
for l=1,LANES do
term.setBackgroundColor(l%2==1 and colors.gray or colors.black)
for r=0,1 do term.setCursorPos(1,ry0+(l-1)*2+r) term.write(string.rep(" ",W)) end
end
local cx0=math.floor(mine.x)-7
local function col(wx) return math.floor(wx)-cx0+1 end
local fx=col(TL)
if fx>=1 and fx<=W then
for r=0,LANES*2-1 do
term.setBackgroundColor(r%2==0 and colors.white or colors.black) term.setCursorPos(fx,ry0+r) term.write(" ")
end
end
term.setBackgroundColor(colors.orange)
for i,o in ipairs(obs) do
local sx=col(o.x)
if not hitMine[i] and sx>=1 and sx<=W then
for r=0,1 do term.setCursorPos(sx,ry0+(o.l-1)*2+r) term.write(" ") end
end
end
for i,id in ipairs(players) do
local c=car[id]
local sx=col(c.x)
for r=0,1 do
term.setBackgroundColor(cols[i]) term.setTextColor(colors.white)
for k=0,2 do
local x=sx-2+k
if x>=1 and x<=W then term.setCursorPos(x,ry0+(c.lane-1)*2+r) term.write(r==0 and k==1 and tostring(i) or " ") end
end
end
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
local now=os.clock()
if now<t0 then
local n=math.ceil(t0-now)
term.setCursorPos(math.floor(W/2)-1,ry0+7) term.write(n>0 and (" "..n.." ") or "GO!")
elseif mine.fin then
local list={}
for i,id in ipairs(players) do if car[id].fin then list[#list+1]={i,car[id].fin} end end
table.sort(list,function(a,b) return a[2]<b[2] end)
term.setCursorPos(2,ry0+7) term.write("Finished! Results:")
for k,e in ipairs(list) do term.setCursorPos(4,ry0+7+k) term.write(k..". P"..e[1].."  "..string.format("%.1fs",e[2])) end
end
btns={}
term.setBackgroundColor(colors.black) term.setCursorPos(1,H) term.clearLine()
local bx=2
local function tb(l,fn)
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(bx,H) term.write(" "..l.." ") btns[#btns+1]={bx,#l+2,fn} bx=bx+#l+3
end
tb("Up",laneUp) tb("Down",laneDown) tb("Nitro",boost)
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tk then tick() tk=os.startTimer(0.1)
elseif e=="mouse_click" and c==H then
for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() break end end
elseif e=="key" then
if a==keys.q then break
elseif (a==keys.up or a==keys.w) and mine.lane>1 then mine.lane=mine.lane-1
elseif (a==keys.down or a==keys.s) and mine.lane<LANES then mine.lane=mine.lane+1
elseif a==keys.space and nitro>0 and os.clock()>=t0 then nitro=nitro-1 mine.v=mine.v+5 end
elseif e=="rednet_message" and c==proto and type(b)=="table" and car[a] then
if b.t=="pos" then car[a].x=b.x car[a].lane=b.l
elseif b.t=="fin" then car[a].fin=b.time car[a].x=TL end
end
end
