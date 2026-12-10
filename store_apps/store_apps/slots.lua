local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local SYM={{"7",colors.red},{"B",colors.black},{"$",colors.green},{"C",colors.orange},{"*",colors.purple},{"@",colors.blue}}
local reels,money,bet,msg,spinning,stopAt
local hits={}
local function roll() return math.random(#SYM) end
reels={1,2,3} money=100 bet=5 msg="Press Spin"
local function pay()
local a,b,c=reels[1],reels[2],reels[3]
if a==b and b==c then
local mult=(a==1) and 50 or 10
money=money+bet*mult msg="JACKPOT! +$"..(bet*mult)
elseif a==b or b==c or a==c then money=money+bet msg="Pair! +$"..bet
else msg="No luck" end
end
local function spin()
if spinning then return end
if money<bet then money=100 msg="Refilled to $100" return end
money=money-bet spinning=true stopAt={os.clock()+1,os.clock()+1.5,os.clock()+2}
end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) HS.set("slots",math.floor(money))
term.write("Slots   $"..money.."   Bet $"..bet)
local rw=math.max(5,math.min(9,math.floor((W-4)/3)))
local x0=math.floor((W-rw*3-2)/2)+1
for i=1,3 do
local s=SYM[reels[i]]
term.setBackgroundColor(colors.lightGray)
for k=0,4 do term.setCursorPos(x0+(i-1)*(rw+1),4+k) term.write(string.rep(" ",rw)) end
term.setTextColor(s[2]) term.setCursorPos(x0+(i-1)*(rw+1)+math.floor(rw/2),6) term.write(s[1])
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,10) term.write(msg:sub(1,W-2))
local x=1
x=btn(x,H-1,"Spin",spin,colors.green,colors.white)
x=btn(x,H-1,"-",function() bet=math.max(5,bet-5) end)
x=btn(x,H-1,"+",function() bet=math.min(50,bet+5) end)
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
local tick=os.startTimer(0.08)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.08)
if spinning then
local t=os.clock()
local alive=false
for i=1,3 do if t<stopAt[i] then reels[i]=roll() alive=true end end
if not alive then spinning=false pay() end
end
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="key" and a==keys.space then spin() end
end
