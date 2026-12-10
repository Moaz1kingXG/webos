local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local SAVE="/.coin_miner"
local S={coins=0,total=0,power=1,items={0,0,0,0},last=0}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then for k,v in pairs(o) do S[k]=v end end end
local UP={
{"Pickaxe",15,1.15,"+1 per tap",function() S.power=S.power+1 end},
{"Helper",50,1.18,"+1 coin/s",nil,1},
{"Drill",300,1.2,"+6 coin/s",nil,6},
{"Mine",2000,1.22,"+40 coin/s",nil,40},
}
local function cps() return S.items[2]*1+S.items[3]*6+S.items[4]*40 end
local function cost(i) local u=UP[i] return math.floor(u[2]*u[3]^S.items[i]) end
local function nowS() return os.epoch and math.floor(os.epoch("utc")/1000) or os.clock() end
local function save() HS.set("clicker",math.floor(S.total)) local f=fs.open(SAVE,"w") if f then S.last=nowS() f.write(textutils.serialize(S)) f.close() end end
local away=0
if S.last>0 then
away=math.min(nowS()-S.last,3600)
S.coins=S.coins+away*cps() S.total=S.total+away*cps()
end
local hits={}
local function buy(i)
local c=cost(i)
if S.coins>=c then S.coins=S.coins-c S.items[i]=S.items[i]+1 if UP[i][5] then UP[i][5]() end save() end
end
local function fmt(n) n=math.floor(n) if n>=1e6 then return string.format("%.1fM",n/1e6) elseif n>=1e4 then return string.format("%.1fk",n/1e3) end return tostring(n) end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Coin Miner")
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,3) term.write(fmt(S.coins).." coins   "..fmt(cps()).."/s")
local bw=math.min(W-4,16)
local bx=math.floor((W-bw)/2)+1
term.setBackgroundColor(colors.yellow) term.setTextColor(colors.black)
for k=0,3 do term.setCursorPos(bx,5+k) term.write(string.rep(" ",bw)) end
term.setCursorPos(bx+math.floor((bw-7)/2),6) term.write("+"..S.power.." $")
term.setCursorPos(bx+math.floor((bw-5)/2),7) term.write("TAP")
hits[#hits+1]={bx,5,bx+bw-1,8,function() S.coins=S.coins+S.power S.total=S.total+S.power end}
local y=10
for i,u in ipairs(UP) do
if y+1>H then break end
local c=cost(i)
local can=S.coins>=c
term.setBackgroundColor(can and colors.green or colors.lightGray) term.setTextColor(can and colors.white or colors.gray)
term.setCursorPos(2,y) term.write((" "..u[1].." x"..S.items[i].."  "..fmt(c).."$"..string.rep(" ",W)):sub(1,W-2))
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(3,y+1) term.write(u[4])
hits[#hits+1]={2,y,W-1,y,function() buy(i) end}
y=y+2
end
if away>0 then term.setBackgroundColor(colors.white) term.setTextColor(colors.green) term.setCursorPos(2,H) term.write(("Away "..math.floor(away/60).."m: +"..fmt(away*cps())):sub(1,W-2)) end
end
local tick=os.startTimer(0.5)
local ticks=0
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.5)
local g=cps()/2 S.coins=S.coins+g S.total=S.total+g
ticks=ticks+1 if ticks%20==0 then save() away=0 end
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="key" and a==keys.space then S.coins=S.coins+S.power S.total=S.total+S.power
elseif e=="char" and a>="1" and a<="4" then buy(tonumber(a)) end
end
