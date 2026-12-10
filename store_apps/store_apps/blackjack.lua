local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local deck,player,dealer,state,msg,money,bet
local hits={}
local SU={"s","h","d","c"}
local RK={"A","2","3","4","5","6","7","8","9","10","J","Q","K"}
local function newDeck()
deck={}
for s=1,4 do for r=1,13 do deck[#deck+1]={r,s} end end
for i=#deck,2,-1 do local j=math.random(i) deck[i],deck[j]=deck[j],deck[i] end
end
local function draw1() if #deck<10 then newDeck() end return table.remove(deck) end
local function val(hand)
local t,aces=0,0
for _,c in ipairs(hand) do
local r=c[1]
if r==1 then t=t+11 aces=aces+1 elseif r>=10 then t=t+10 else t=t+r end
end
while t>21 and aces>0 do t=t-10 aces=aces-1 end
return t
end
local function deal()
if money<bet then money=100 end
newDeck() player={draw1(),draw1()} dealer={draw1(),draw1()} state="play" msg=""
if val(player)==21 then state="done" msg="Blackjack!" money=money+bet*1.5 money=math.floor(money) end
end
local function finish()
while val(dealer)<17 do dealer[#dealer+1]=draw1() end
local p,d=val(player),val(dealer)
state="done"
if p>21 then msg="Bust! -$"..bet money=money-bet
elseif d>21 or p>d then msg="You win! +$"..bet money=money+bet
elseif p==d then msg="Push"
else msg="Dealer wins -$"..bet money=money-bet end
end
local function hit() if state~="play" then return end player[#player+1]=draw1() if val(player)>21 then finish() end end
local function stand() if state=="play" then finish() end end
local function double() if state=="play" and #player==2 and money>=bet*2 then bet=bet*2 player[#player+1]=draw1() if val(player)>21 then finish() else finish() end bet=bet/2 end end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function showHand(y,hand,hideFirst)
local x=2
for i,c in ipairs(hand) do
local label=(hideFirst and i==2) and "??" or (RK[c[1]]..SU[c[2]])
local red=(c[2]==2 or c[2]==3)
term.setBackgroundColor(colors.white) term.setTextColor((hideFirst and i==2) and colors.gray or (red and colors.red or colors.black))
term.setCursorPos(x,y) term.write("["..label.."]")
x=x+#label+3
if x>W-5 then break end
end
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.green) term.setTextColor(colors.white) term.clear()
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.write(string.rep(" ",W))
term.setCursorPos(2,1) HS.set("blackjack",math.floor(money))
term.write("Blackjack   $"..money.."   Bet $"..bet)
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(2,3) term.write("Dealer "..((state=="play") and "?" or val(dealer)))
showHand(4,dealer,state=="play")
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(2,7) term.write("You "..val(player))
showHand(8,player,false)
term.setBackgroundColor(colors.green) term.setTextColor(colors.yellow)
term.setCursorPos(2,11) term.write(msg:sub(1,W-2))
local y=H-1
if state=="play" then
local x=1
x=btn(x,y,"Hit",hit,colors.white)
x=btn(x,y,"Stand",stand,colors.white)
if #player==2 then btn(x,y,"x2",double,colors.white) end
else
local x=1
x=btn(x,y,"Deal",deal,colors.white)
x=btn(x,y,"-$5",function() bet=math.max(5,bet-5) end)
btn(x,y,"+$5",function() bet=math.min(money,bet+5) end)
end
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
money,bet=100,10
newDeck() player,dealer={}, {} state="done" msg="Press Deal"
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="char" then
local k=a:lower()
if k=="h" then hit() elseif k=="s" then stand() elseif k=="d" then if state=="play" then double() else deal() end end
end
end
