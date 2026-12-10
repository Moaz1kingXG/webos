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
local FW,FH,PH=44,14,4
local proto="webos-pong"
local cfg=lobby(proto,2,"Pong")
if not cfg then return end
local me=os.getComputerID()
local isHost=cfg.host
local other
for _,id in ipairs(cfg.players) do if id~=me then other=id end end
local W,H=term.getSize()
local st={bx=22,by=7,vx=0.8,vy=0.2,p1=6,p2=6,s1=0,s2=0,over=false}
local function serve(d) st.bx=FW/2 st.by=FH/2 st.vx=0.8*d st.vy=(math.random()-0.5)*0.8 end
serve(1)
local function movePad(i,dy)
local k=(i==1) and "p1" or "p2"
st[k]=math.max(1,math.min(FH-PH+1,st[k]+dy))
end
local function tick()
if st.over then return end
st.bx=st.bx+st.vx st.by=st.by+st.vy
if st.by<1 then st.by=1 st.vy=-st.vy elseif st.by>FH then st.by=FH st.vy=-st.vy end
if st.vx<0 and st.bx<=3 then
if st.by>=st.p1-0.5 and st.by<=st.p1+PH-0.5 then
st.bx=3 st.vx=math.min(1.6,-st.vx*1.06) st.vy=st.vy+(st.by-(st.p1+PH/2-0.5))*0.15
elseif st.bx<1 then st.s2=st.s2+1 serve(1) end
elseif st.vx>0 and st.bx>=FW-2 then
if st.by>=st.p2-0.5 and st.by<=st.p2+PH-0.5 then
st.bx=FW-2 st.vx=-math.min(1.6,st.vx*1.06) st.vy=st.vy+(st.by-(st.p2+PH/2-0.5))*0.15
elseif st.bx>FW then st.s1=st.s1+1 serve(-1) end
end
st.vy=math.max(-1.2,math.min(1.2,st.vy))
if st.s1>=7 or st.s2>=7 then st.over=true end
end
local function draw()
W,H=term.getSize()
local ox=math.floor((W-FW)/2)+1
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(1,1) term.write(" PONG   "..st.s1.."  -  "..st.s2.."     You are "..(isHost and "LEFT (cyan)" or "RIGHT (pink)"))
term.setBackgroundColor(colors.gray)
term.setCursorPos(ox,2) term.write(string.rep(" ",FW))
term.setCursorPos(ox,FH+3) term.write(string.rep(" ",FW))
for y=1,FH,2 do term.setCursorPos(ox+math.floor(FW/2),y+2) term.write(" ") end
term.setBackgroundColor(colors.cyan)
for k=0,PH-1 do term.setCursorPos(ox+1,st.p1+k+2) term.write(" ") end
term.setBackgroundColor(colors.pink)
for k=0,PH-1 do term.setCursorPos(ox+FW-2,st.p2+k+2) term.write(" ") end
term.setBackgroundColor(colors.yellow)
term.setCursorPos(ox+math.floor(st.bx+0.5)-1,math.floor(st.by+0.5)+2) term.write(" ")
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write(st.over and "Game over - host: press R" or "Up/Down or tap the top/bottom half   Q quit")
end
local function push(dy)
if isHost then movePad(1,dy) else rednet.send(other,{t="mv",dy=dy},proto) end
end
local tk=isHost and os.startTimer(0.08) or nil
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="key" then
if a==keys.q then break
elseif a==keys.up or a==keys.w then push(-2) elseif a==keys.down or a==keys.s then push(2)
elseif a==keys.r and isHost and st.over then st.s1,st.s2,st.over=0,0,false serve(1) end
elseif e=="mouse_click" then
if c>=3 and c<=FH+2 then push((c-2)<=FH/2 and -2 or 2) end
elseif e=="timer" and isHost and a==tk then
tick()
rednet.send(other,{t="st",bx=st.bx,by=st.by,p1=st.p1,p2=st.p2,s1=st.s1,s2=st.s2,over=st.over},proto)
tk=os.startTimer(0.08)
elseif e=="rednet_message" and c==proto and type(b)=="table" then
if isHost and b.t=="mv" then movePad(2,b.dy)
elseif not isHost and b.t=="st" then st=b end
end
end
