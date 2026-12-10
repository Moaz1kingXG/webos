local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local px,lives,score,wave,state
local aliens,dir,bullets,bombs,ticks,tickN
local function newWave()
aliens={} dir=1 bullets={} bombs={} ticks=0
local cols=math.max(4,math.min(10,math.floor((W-4)/4)))
local rows=math.min(4,2+math.floor(wave/2))
for r=1,rows do for c=1,cols do aliens[#aliens+1]={x=2+(c-1)*4,y=2+r*2,r=r} end end
tickN=math.max(2,6-wave)
end
local recorded=false
local function reset() px=math.floor(W/2) lives=3 score=0 wave=1 state="play" recorded=false newWave() end
local function fire() if state~="play" then reset() return end if #bullets<3 then bullets[#bullets+1]={x=px,y=H-2} end end
local COL={colors.red,colors.orange,colors.yellow,colors.green}
local function step()
if state~="play" then return end
ticks=ticks+1
for i=#bullets,1,-1 do
local b=bullets[i] b.y=b.y-1
if b.y<2 then table.remove(bullets,i)
else
for j=#aliens,1,-1 do
local a=aliens[j]
if b.y==a.y and b.x>=a.x and b.x<=a.x+2 then
table.remove(aliens,j) table.remove(bullets,i) score=score+10*a.r break
end
end
end
end
for i=#bombs,1,-1 do
local b=bombs[i] b.y=b.y+1
if b.y>=H-1 then
if math.abs(b.x-px)<=1 then lives=lives-1 if lives<=0 then state="over" end end
table.remove(bombs,i)
end
end
if ticks%tickN==0 then
local minx,maxx=1e9,-1e9
for _,a in ipairs(aliens) do minx=math.min(minx,a.x) maxx=math.max(maxx,a.x+2) end
local drop=false
if (dir==1 and maxx>=W-1) or (dir==-1 and minx<=2) then dir=-dir drop=true end
for _,a in ipairs(aliens) do a.x=a.x+(drop and 0 or dir) if drop then a.y=a.y+1 end end
for _,a in ipairs(aliens) do if a.y>=H-3 then state="over" end end
end
if #aliens>0 and math.random()<0.15+wave*0.02 then
local a=aliens[math.random(#aliens)] bombs[#bombs+1]={x=a.x+1,y=a.y+1}
end
if #aliens==0 then wave=wave+1 newWave() end
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write(("Score "..score.."  Lives "..lives.."  Wave "..wave.."  Best "..math.max(HS.get("spaceinv"),score)):sub(1,W-2))
for _,a in ipairs(aliens) do
term.setBackgroundColor(COL[a.r] or colors.green) term.setCursorPos(a.x,a.y) term.write("   ")
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.yellow)
for _,b in ipairs(bullets) do term.setCursorPos(b.x,b.y) term.write("|") end
term.setTextColor(colors.red)
for _,b in ipairs(bombs) do term.setCursorPos(b.x,b.y) term.write("*") end
term.setBackgroundColor(colors.cyan) term.setCursorPos(px-1,H-1) term.write("   ")
term.setBackgroundColor(colors.black)
if state=="over" then
term.setTextColor(colors.red) term.setCursorPos(math.max(1,math.floor((W-24)/2)),math.floor(H/2)) term.write("GAME OVER - tap to restart")
end
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
reset()
local tick=os.startTimer(0.1)
while true do
draw()
local e,a,b=os.pullEvent()
if e=="timer" and a==tick then step() if state=="over" and not recorded then recorded=true HS.set("spaceinv",score) end tick=os.startTimer(0.1)
elseif e=="key" then
if a==keys.left then px=math.max(2,px-2) elseif a==keys.right then px=math.min(W-1,px+2) elseif a==keys.space then fire() end
elseif e=="mouse_click" then px=math.max(2,math.min(W-1,b)) fire() end
end
