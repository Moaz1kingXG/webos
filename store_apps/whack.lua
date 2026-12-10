local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local N=3
local mole,score,miss,tleft,state,nextMole,hideAt
local best=HS.get("whack")
local function now() return os.clock() end
local function start() score=0 miss=0 tleft=30 state="play" mole=nil nextMole=now()+0.5 hideAt=0 end
local geo={}
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W))
term.setCursorPos(2,1) term.write("Whack-a-Mole  Score "..score.."  Time "..math.max(0,math.ceil(tleft)))
local cw=math.max(4,math.min(10,math.floor((W-2)/N)))
local ch=math.max(2,math.min(5,math.floor((H-5)/N)))
local x0=math.floor((W-cw*N)/2)+1
geo={x0=x0,cw=cw,ch=ch}
for r=1,N do for c=1,N do
local i=(r-1)*N+c
local isM=(mole==i)
term.setBackgroundColor(isM and colors.orange or colors.brown)
for k=0,ch-1 do
term.setCursorPos(x0+(c-1)*cw,2+(r-1)*ch+k)
local s=string.rep(" ",cw-1)
if isM and k==math.floor(ch/2) then s=string.rep(" ",math.floor((cw-3)/2)).."^.^"..string.rep(" ",cw-1-math.floor((cw-3)/2)-3) end
term.setTextColor(colors.black) term.write(s)
term.setBackgroundColor(colors.white) term.write(" ")
term.setBackgroundColor(isM and colors.orange or colors.brown)
end
end end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,H)
if state=="over" then term.setTextColor(colors.green) term.write(("Score "..score.."  Best "..best.."  (tap to restart)"):sub(1,W-2))
else term.write(("Misses "..miss):sub(1,W-2)) end
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
start()
local tick=os.startTimer(0.1)
local last=now()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.1)
local t=now()
if state=="play" then
tleft=tleft-(t-last)
if tleft<=0 then state="over" mole=nil if score>best then best=score end HS.set("whack",score) end
if mole and t>hideAt then mole=nil nextMole=t+0.2+math.random()*0.4 end
if not mole and t>=nextMole and state=="play" then
mole=math.random(N*N) hideAt=t+0.6+math.random()*0.6
end
end
last=t
elseif e=="mouse_click" then
if state=="over" then start() last=now()
else
local col=math.floor((b-geo.x0)/geo.cw)+1
local row=math.floor((c-2)/geo.ch)+1
if col>=1 and col<=N and row>=1 and row<=N then
if mole==(row-1)*N+col then score=score+1 mole=nil nextMole=now()+0.15 else miss=miss+1 end
end
end
end
end
