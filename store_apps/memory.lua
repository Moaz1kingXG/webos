local btns={}
local function button(x,y,w,h,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.blue) term.setTextColor(fg or colors.white)
for r=0,h-1 do term.setCursorPos(x,y+r) term.write(string.rep(" ",w)) end
term.setCursorPos(x+math.floor((w-#label)/2),y+math.floor((h-1)/2)) term.write(label)
btns[#btns+1]={x,y,w,h,fn}
end
local function hit(mx,my)
for _,bt in ipairs(btns) do
if mx>=bt[1] and mx<bt[1]+bt[3] and my>=bt[2] and my<bt[2]+bt[4] then bt[5]() return true end
end
return false
end
local W,H=term.getSize()
local SYM={{"A",colors.red},{"B",colors.blue},{"C",colors.green},{"D",colors.yellow},
{"E",colors.magenta},{"F",colors.cyan},{"G",colors.orange},{"H",colors.pink}}
local cards,first,second,lockIt,moves,pairsFound,tm
local function reset()
local deck={}
for i=1,8 do deck[#deck+1]=i deck[#deck+1]=i end
for i=#deck,2,-1 do local j=math.random(i) deck[i],deck[j]=deck[j],deck[i] end
cards={}
for i=1,16 do cards[i]={s=deck[i],up=false,done=false} end
first,second,moves,pairsFound,lockIt=nil,nil,0,0,false
end
local function flip(i)
local cd=cards[i]
if lockIt or cd.up or cd.done then return end
cd.up=true
if not first then first=i
else
second=i moves=moves+1
if cards[first].s==cards[second].s then
cards[first].done=true cards[second].done=true pairsFound=pairsFound+1 first,second=nil,nil
else lockIt=true tm=os.startTimer(0.9) end
end
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Memory   Moves "..moves.."   Pairs "..pairsFound.."/8"..(pairsFound==8 and "   YOU WON!" or ""))
local ch=(H>=16) and 3 or 2
for i=1,16 do
local r,c=math.floor((i-1)/4),(i-1)%4
local x,y=2+c*10,2+r*(ch+1)
local cd=cards[i]
local show=cd.up or cd.done
local bg=show and SYM[cd.s][2] or colors.blue
local fg=show and colors.black or colors.white
term.setBackgroundColor(bg) term.setTextColor(fg)
for k=0,ch-1 do term.setCursorPos(x,y+k) term.write(string.rep(" ",9)) end
term.setCursorPos(x+4,y+math.floor((ch-1)/2)) term.write(show and SYM[cd.s][1] or "?")
btns[#btns+1]={x,y,9,ch,function() flip(i) end}
end
button(44,2,7,2,"New",reset,colors.gray)
end
reset()
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm and lockIt then
cards[first].up=false cards[second].up=false first,second,lockIt=nil,nil,false
elseif e=="mouse_click" then hit(x,y)
elseif e=="key" and a==keys.r then reset() end
end
