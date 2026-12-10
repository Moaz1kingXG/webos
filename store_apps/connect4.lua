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
local ROWS,COLS=6,7
local proto="webos-c4"
local cfg=lobby(proto,2,"Connect Four")
if not cfg then return end
local me=os.getComputerID()
local isHost=cfg.host
local other
for _,id in ipairs(cfg.players) do if id~=me then other=id end end
local myP=isHost and 1 or 2
local W,H=term.getSize()
local st
local function reset()
st={board={},turn=1,win=nil}
for r=1,ROWS do st.board[r]={} for c=1,COLS do st.board[r][c]=0 end end
end
reset()
local function check(r,c,p)
for _,d in ipairs({{1,0},{0,1},{1,1},{1,-1}}) do
local n=1
for s=-1,1,2 do
local rr,cc=r+d[1]*s,c+d[2]*s
while rr>=1 and rr<=ROWS and cc>=1 and cc<=COLS and st.board[rr][cc]==p do
n=n+1 rr=rr+d[1]*s cc=cc+d[2]*s
end
end
if n>=4 then return true end
end
return false
end
local function drop(col,p)
if st.win or st.turn~=p or col<1 or col>COLS then return end
for r=ROWS,1,-1 do
if st.board[r][col]==0 then
st.board[r][col]=p
if check(r,col,p) then st.win=p
else
local full=true
for c=1,COLS do if st.board[1][c]==0 then full=false end end
if full then st.win=0 end
end
st.turn=3-p
return
end
end
end
local function send() rednet.send(other,{t="st",board=st.board,turn=st.turn,win=st.win},proto) end
local function play(col)
if isHost then drop(col,1) send() else rednet.send(other,{t="drop",col=col},proto) end
end
local btns={}
local function draw()
W,H=term.getSize() btns={}
local ox=math.floor((W-COLS*5)/2)+1
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
local msg
if st.win==0 then msg="Draw!" elseif st.win then msg=(st.win==myP) and "You win!" or "You lose"
elseif st.turn==myP then msg="Your turn" else msg="Opponent's turn" end
term.setCursorPos(2,1) term.write("Connect Four   You are "..(myP==1 and "RED" or "YELLOW").."   "..msg)
for c=1,COLS do
term.setTextColor(colors.lightGray) term.setCursorPos(ox+(c-1)*5+2,2) term.write(tostring(c))
btns[#btns+1]={ox+(c-1)*5,2,5,2+ROWS*2,c}
end
for r=1,ROWS do for c=1,COLS do
local v=st.board[r][c]
local x,y=ox+(c-1)*5,3+(r-1)*2
for k=0,1 do
term.setCursorPos(x,y+k)
term.setBackgroundColor(colors.blue) term.write(" ")
term.setBackgroundColor(v==1 and colors.red or v==2 and colors.yellow or colors.black) term.write("   ")
term.setBackgroundColor(colors.blue) term.write(" ")
end
end end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write((st.win~=nil and isHost) and "Press R for a rematch" or "Tap a column   Q quit")
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="key" then
if a==keys.q then break
elseif a==keys.r and isHost and st.win~=nil then reset() send()
elseif a>=keys.one and a<=keys.seven then play(a-keys.one+1) end
elseif e=="mouse_click" then
for _,bt in ipairs(btns) do
if b>=bt[1] and b<bt[1]+bt[3] and c>=bt[2] and c<bt[2]+bt[4] then play(bt[5]) break end
end
elseif e=="rednet_message" and c==proto and type(b)=="table" then
if isHost and b.t=="drop" then drop(b.col,2) send()
elseif not isHost and b.t=="st" then st={board=b.board,turn=b.turn,win=b.win} end
end
end
