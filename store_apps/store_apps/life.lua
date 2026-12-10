local W,H=term.getSize()
local cw=2
local gw,gh
local g,running,speed,gen
local hits={}
local function size() W,H=term.getSize() gw=math.floor(W/cw) gh=H-3 end
local function clear() size() g={} for y=1,gh do g[y]={} for x=1,gw do g[y][x]=false end end gen=0 end
local function rnd() clear() for y=1,gh do for x=1,gw do g[y][x]=math.random()<0.3 end end end
local function stepG()
local n={}
for y=1,gh do
n[y]={}
for x=1,gw do
local c=0
for dy=-1,1 do for dx=-1,1 do
if dx~=0 or dy~=0 then
local yy=(y+dy-1)%gh+1 local xx=(x+dx-1)%gw+1
if g[yy] and g[yy][xx] then c=c+1 end
end
end end
n[y][x]=(g[y][x] and (c==2 or c==3)) or (not g[y][x] and c==3)
end
end
g=n gen=gen+1
end
local SP={0.5,0.25,0.1,0.05}
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
size() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Life  gen "..gen)
for y=1,gh do for x=1,gw do
term.setBackgroundColor((g[y] and g[y][x]) and colors.green or colors.lightGray)
term.setCursorPos((x-1)*cw+1,y+1) term.write("  ")
end end
local x=1
x=btn(x,H,running and "Stop" or "Run",function() running=not running end,running and colors.red or colors.green,colors.white)
x=btn(x,H,"Step",stepG)
x=btn(x,H,"Rnd",rnd)
x=btn(x,H,"Clr",function() clear() running=false end)
btn(x,H,"x"..speed,function() speed=speed%#SP+1 end)
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
running=false speed=2
clear()
local tick=os.startTimer(SP[speed])
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
if running then stepG() end
tick=os.startTimer(SP[speed])
elseif e=="mouse_click" or e=="mouse_drag" then
local done=false
if e=="mouse_click" then for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() done=true break end end end
if not done then
local x,y=math.floor((b-1)/cw)+1,c-1
if g[y] and g[y][x]~=nil then g[y][x]=(e=="mouse_click") and not g[y][x] or true end
end
elseif e=="key" and a==keys.space then running=not running end
end
