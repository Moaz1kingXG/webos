local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local gy,dy,vy,obs,score,speed,state,best
local function reset() dy=0 vy=0 obs={} score=0 speed=1 state="play" end
best=HS.get("dino")*5
local function jump() if state~="play" then reset() return end if dy==0 then vy=1.2 end end
local function step()
if state~="play" then return end
score=score+1
speed=1+score/400
if dy>0 or vy>0 then
dy=dy+vy vy=vy-0.22
if dy<=0 then dy=0 vy=0 end
end
for i=#obs,1,-1 do
obs[i].x=obs[i].x-speed
if obs[i].x<-3 then table.remove(obs,i) end
end
local last=obs[#obs]
if not last or last.x<W-math.random(14,26)-speed*4 then
if math.random()<0.15 then obs[#obs+1]={x=W+1,w=(math.random()<0.3) and 3 or 2,h=(math.random()<0.4) and 3 or 2} end
end
for _,o in ipairs(obs) do
if o.x<=7 and o.x+o.w>=4 and dy<o.h then state="over" if score>best then best=score end HS.set("dino",math.floor(score/5)) end
end
end
local function draw()
W,H=term.getSize()
gy=H-3
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setCursorPos(2,1) term.write("Score "..math.floor(score/5).."  Best "..math.floor(best/5))
term.setBackgroundColor(colors.lightGray)
for x=1,W do term.setCursorPos(x,gy+1) term.write(" ") end
term.setBackgroundColor(colors.brown) term.setCursorPos(1,gy+2) term.write(string.rep(" ",W))
term.setCursorPos(1,gy+3) term.write(string.rep(" ",W))
term.setBackgroundColor(colors.green)
for _,o in ipairs(obs) do
for r=1,o.h do term.setCursorPos(math.floor(o.x),gy+1-r) term.write(string.rep(" ",o.w)) end
end
term.setBackgroundColor(state=="over" and colors.red or colors.gray)
local d=math.floor(dy+0.5)
term.setCursorPos(4,gy-d) term.write("  ") term.setCursorPos(4,gy-d+1) term.write("  ")
term.setBackgroundColor(colors.white) term.setTextColor(colors.red)
if state=="over" then term.setCursorPos(math.max(1,math.floor((W-22)/2)),3) term.write("Game over - tap to retry") end
end
reset()
local tick=os.startTimer(0.07)
while true do
draw()
local e,a=os.pullEvent()
if e=="timer" and a==tick then step() tick=os.startTimer(0.07)
elseif e=="key" and (a==keys.space or a==keys.up) then jump()
elseif e=="mouse_click" then jump() end
end
