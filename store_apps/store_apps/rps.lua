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
local GAME="rps"
local NAMES={"Rock","Paper","Scissors"}
local my,their,inbox,round,score,msg,resolveAt,matchOver
local hits={}
local function beats(a,b) return (a==1 and b==3) or (a==2 and b==1) or (a==3 and b==2) end
local function newMatch() my=nil their=nil inbox={} round=1 score={0,0} msg="Pick one" resolveAt=nil matchOver=false end
local function try()
if my and their and not resolveAt then
if my==their then msg="Draw: both "..NAMES[my]
elseif beats(my,their) then score[1]=score[1]+1 msg=NAMES[my].." beats "..NAMES[their]
else score[2]=score[2]+1 msg=NAMES[their].." beats "..NAMES[my] end
resolveAt=os.clock()+2
end
end
local function pick(v)
if my or matchOver then return end
my=v send({t="pick",v=v,n=round},GAME)
msg="Waiting for opponent..."
try()
end
local function draw()
local W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("RPS  You "..score[1].." - "..score[2].." Opponent")
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,3) term.write("Round "..round)
term.setTextColor(colors.gray) term.setCursorPos(2,5) term.write(msg:sub(1,W-2))
if resolveAt then
term.setTextColor(colors.black) term.setCursorPos(2,7) term.write("You: "..NAMES[my])
term.setCursorPos(2,8) term.write("Them: "..NAMES[their])
end
local bw=math.max(8,math.min(10,math.floor((W-2)/3)))
for i=1,3 do
local x=2+(i-1)*bw
term.setBackgroundColor(my==i and colors.blue or colors.lightGray) term.setTextColor(my==i and colors.white or colors.black)
for k=0,2 do term.setCursorPos(x,10+k) term.write(string.rep(" ",bw-1)) end
term.setCursorPos(x+math.floor((bw-1-#NAMES[i])/2),11) term.write(NAMES[i])
hits[#hits+1]={x,10,x+bw-2,12,function() pick(i) end}
end
if matchOver then
term.setBackgroundColor(colors.white) term.setTextColor(score[1]>score[2] and colors.green or colors.red)
term.setCursorPos(2,14) term.write(score[1]>score[2] and "You won the match!" or "You lost the match")
term.setBackgroundColor(colors.green) term.setTextColor(colors.white) term.setCursorPos(2,16) term.write(" New match ")
hits[#hits+1]={2,16,12,16,function() newMatch() send({t="new"},GAME) end}
end
end
if lobby(GAME,"Rock Paper Scissors") then
newMatch()
local tick=os.startTimer(0.2)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.2)
if resolveAt and os.clock()>=resolveAt then
resolveAt=nil my=nil their=nil round=round+1 msg="Pick one"
if score[1]>=3 or score[2]>=3 then matchOver=true msg="Match over" end
their=inbox[round] if their then end
end
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="char" and a>="1" and a<="3" then pick(tonumber(a))
elseif e=="rednet_message" and a==peer and c==PROTO and type(b)=="table" and b.g==GAME then
if b.t=="pick" then
if b.n==round then their=b.v try() else inbox[b.n]=b.v end
elseif b.t=="new" then newMatch() end
end
end
end
