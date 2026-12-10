local PROTO="webos-game"
local myName=os.getComputerLabel() or ("Computer "..os.getComputerID())
local peer,role
local function lobby(GAME,TITLE)
local online=false
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then if not rednet.isOpen(n) then pcall(rednet.open,n) end online=true end
end
local mode,hosts,target=nil,{},nil
local hits={}
local tick=os.startTimer(1)
while true do
local W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write((TITLE.." (2 players)"):sub(1,W-2))
local function b(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
if not online then term.setCursorPos(2,3) term.write("No modem found!") end
if not mode then
b(2,5,"Host a game",function() mode="host" end,colors.green,colors.white)
b(2,7,"Join a game",function() mode="join" end,colors.blue,colors.white)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,10) term.write("Both computers need a modem.")
elseif mode=="host" then
term.setCursorPos(2,4) term.write("Waiting for a player...")
term.setCursorPos(2,5) term.write("(you are "..myName..")")
b(2,8,"Cancel",function() mode=nil end)
else
term.setCursorPos(2,3) term.write("Searching for games...")
local y=5
for id,name in pairs(hosts) do
b(2,y,name:sub(1,W-8).." #"..id,function() target=id rednet.send(id,{t="join",g=GAME},PROTO) end,colors.green,colors.white)
y=y+2
end
b(2,H-1,"Back",function() mode=nil hosts={} end)
end
local e,a,bb,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(1)
if online and mode=="host" then pcall(rednet.broadcast,{t="host",g=GAME,name=myName},PROTO)
elseif online and mode=="join" then pcall(rednet.broadcast,{t="find",g=GAME},PROTO) hosts={} end
elseif e=="rednet_message" and c==PROTO and type(bb)=="table" and bb.g==GAME then
if bb.t=="find" and mode=="host" then pcall(rednet.send,a,{t="host",g=GAME,name=myName},PROTO)
elseif bb.t=="host" and mode=="join" then hosts[a]=bb.name or ("#"..a)
elseif bb.t=="join" and mode=="host" then pcall(rednet.send,a,{t="start",g=GAME},PROTO) peer=a role=1 return true
elseif bb.t=="start" and mode=="join" and a==target then peer=a role=2 return true end
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if bb>=h[1] and bb<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
end
end
end
local function send(t,GAME) t.g=GAME pcall(rednet.send,peer,t,PROTO) end
local GAME="tttmp"
local board,turn,over,msg,starter
local me
local LINES={{1,2,3},{4,5,6},{7,8,9},{1,4,7},{2,5,8},{3,6,9},{1,5,9},{3,5,7}}
local function newG() board={} for i=1,9 do board[i]=0 end turn=starter over=false msg="" end
local function winner()
for _,l in ipairs(LINES) do local a=board[l[1]] if a~=0 and a==board[l[2]] and a==board[l[3]] then return a end end
for i=1,9 do if board[i]==0 then return nil end end
return 0
end
local function place(i,p)
if over or board[i]~=0 or turn~=p then return false end
board[i]=p
local w=winner()
if w~=nil then over=true msg=(w==0) and "Draw" or ((w==me) and "You win!" or "You lose") else turn=3-turn end
return true
end
local geo={}
local function draw()
local W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Tic-Tac-Toe  you are "..(me==1 and "X" or "O"))
local cw=math.max(4,math.min(8,math.floor((W-4)/3)))
local ch=math.max(2,math.min(4,math.floor((H-7)/3)))
local x0=math.floor((W-cw*3-2)/2)+1
geo={x0=x0,cw=cw,ch=ch}
for i=1,9 do
local r,c=math.floor((i-1)/3),(i-1)%3
local v=board[i]
term.setBackgroundColor(v==0 and colors.lightGray or (v==1 and colors.red or colors.blue))
term.setTextColor(colors.white)
for k=0,ch-1 do
term.setCursorPos(x0+c*(cw+1),3+r*(ch+1)+k)
local s=string.rep(" ",cw)
if k==math.floor(ch/2) and v~=0 then s=string.rep(" ",math.floor((cw-1)/2))..(v==1 and "X" or "O")..string.rep(" ",cw-1-math.floor((cw-1)/2)) end
term.write(s)
end
end
term.setBackgroundColor(colors.white) term.setTextColor(over and colors.green or colors.gray)
term.setCursorPos(2,H-2) term.write((over and msg or (turn==me and "Your turn" or "Opponent's turn")):sub(1,W-2))
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(2,H) term.write(" New game ")
end
if lobby(GAME,"Tic-Tac-Toe") then
me=role starter=1 newG()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local W,H=term.getSize()
local col=math.floor((b-geo.x0)/(geo.cw+1))
local row=math.floor((c-3)/(geo.ch+1))
if c==H and b>=2 and b<=11 then starter=3-starter newG() send({t="new",s=starter},GAME)
elseif col>=0 and col<=2 and row>=0 and row<=2 then
local i=row*3+col+1
if place(i,me) then send({t="move",i=i},GAME) end
end
elseif e=="rednet_message" and a==peer and c==PROTO and type(b)=="table" and b.g==GAME then
if b.t=="move" then place(b.i,3-me) elseif b.t=="new" then starter=b.s newG() end
end
end
end
