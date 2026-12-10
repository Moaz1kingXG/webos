local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local mw,mh,level=5,5,1
local maze,px,py,steps,t0,won
local function build()
W,H=term.getSize()
mw=math.max(3,math.min(math.floor((W/2-1)/2),3+level*2))
mh=math.max(3,math.min(math.floor((H-5)/2),3+level*2))
local gw,gh=2*mw+1,2*mh+1
maze={}
for y=1,gh do maze[y]={} for x=1,gw do maze[y][x]=1 end end
local function carve(cx,cy)
maze[cy*2][cx*2]=0
local d={{1,0},{-1,0},{0,1},{0,-1}}
for i=4,2,-1 do local j=math.random(i) d[i],d[j]=d[j],d[i] end
for _,v in ipairs(d) do
local nx,ny=cx+v[1],cy+v[2]
if nx>=1 and nx<=mw and ny>=1 and ny<=mh and maze[ny*2][nx*2]==1 then
maze[cy*2+v[2]][cx*2+v[1]]=0
carve(nx,ny)
end
end
end
carve(1,1)
px,py=2,2 steps=0 t0=os.clock() won=false
end
local function move(dx,dy)
if won then return end
local nx,ny=px+dx,py+dy
if maze[ny] and maze[ny][nx]==0 then
px,py=nx,ny steps=steps+1
if px==2*mw and py==2*mh then won=true HS.set("maze",level) end
end
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W))
term.setCursorPos(2,1) term.write(("Maze L"..level.."  steps "..steps.."  "..math.floor(os.clock()-t0).."s  Best L"..HS.get("maze")):sub(1,W-2))
local gw,gh=2*mw+1,2*mh+1
local x0=math.floor((W-gw*2)/2)+1
for y=1,gh do for x=1,gw do
local bg=(maze[y][x]==1) and colors.gray or colors.white
if x==px and y==py then bg=colors.blue end
if x==2*mw and y==2*mh then bg=colors.green end
term.setBackgroundColor(bg) term.setCursorPos(x0+(x-1)*2,2+y) term.write("  ")
end end
term.setBackgroundColor(colors.white) term.setTextColor(won and colors.green or colors.gray)
term.setCursorPos(2,gh+3)
term.write(won and "Solved!  Tap for the next maze" or "Arrows / WASD or tap")
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
build()
local tick=os.startTimer(1)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then tick=os.startTimer(1)
elseif e=="key" then
if a==keys.left then move(-1,0) elseif a==keys.right then move(1,0) elseif a==keys.up then move(0,-1) elseif a==keys.down then move(0,1)
elseif a==keys.enter and won then level=level+1 build() end
elseif e=="char" then
local k=a:lower()
if k=="a" then move(-1,0) elseif k=="d" then move(1,0) elseif k=="w" then move(0,-1) elseif k=="s" then move(0,1) end
elseif e=="mouse_click" then
if won then level=level+1 build()
else
local gw=2*mw+1
local x0=math.floor((W-gw*2)/2)+1
local cx=math.floor((b-x0)/2)+1
local cy=c-2
local dx,dy=cx-px,cy-py
if math.abs(dx)>=math.abs(dy) then move(dx>0 and 1 or -1,0) else move(0,dy>0 and 1 or -1) end
end
end
end
