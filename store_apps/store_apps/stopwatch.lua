local W,H=term.getSize()
local function now() if os.epoch then return os.epoch("utc")/1000 end return os.clock() end
local tab=1
local sw={run=false,t0=0,acc=0,laps={}}
local tm={set=60,left=60,run=false,t0=0,done=false}
local btns={}
local sp=peripheral.find and peripheral.find("speaker")
local function swT() return sw.acc+(sw.run and now()-sw.t0 or 0) end
local function tmT() if tm.run then return math.max(0,tm.left-(now()-tm.t0)) end return tm.left end
local function fmt(t,cs)
t=math.max(0,t)
local m,s=math.floor(t/60),math.floor(t%60)
if cs then return string.format("%02d:%02d.%02d",m,s,math.floor((t*100)%100)) end
return string.format("%02d:%02d",m,s)
end
local function swToggle() if sw.run then sw.acc=swT() sw.run=false else sw.t0=now() sw.run=true end end
local function swLap() if sw.run then sw.laps[#sw.laps+1]=swT() end end
local function swReset() sw.run=false sw.acc=0 sw.laps={} end
local function tmAdd(d) if not tm.run then tm.set=math.max(0,math.min(5999,tm.set+d)) tm.left=tm.set tm.done=false end end
local function tmToggle()
if tm.run then tm.left=tmT() tm.run=false
elseif tm.left>0 then tm.t0=now() tm.run=true tm.done=false end
end
local function tmReset() tm.run=false tm.left=tm.set tm.done=false end
local function setPreset(s) tm.run=false tm.set=s tm.left=s tm.done=false end
local function alarm()
tm.run=false tm.left=0 tm.done=true
local pn=rawget(_G,"phone_notify")
if pn then pcall(pn,"Timer","Time is up!") end
if sp then for i=1,3 do pcall(sp.playNote,"bell",1,18) sleep(0.15) end end
end
local function hot(x,y,w,fn) btns[#btns+1]={x,y,w,fn} end
local function button(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hot(x,y,#label+2,fn)
return x+#label+3
end
local function center(y,s,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(math.max(1,math.floor((W-#s)/2)+1),y) term.write(s)
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
local x=2
x=button(x,1,"Stopwatch",function() tab=1 end,tab==1 and colors.blue or colors.lightGray,tab==1 and colors.white or colors.black)
button(x,1,"Timer",function() tab=2 end,tab==2 and colors.blue or colors.lightGray,tab==2 and colors.white or colors.black)
term.setBackgroundColor(colors.blue)
for r=3,5 do term.setCursorPos(1,r) term.write(string.rep(" ",W)) end
if tab==1 then
center(4,fmt(swT(),true),colors.blue,colors.white)
local bx=math.max(2,math.floor((W-24)/2)+1)
bx=button(bx,7,sw.run and "Stop" or "Start",swToggle,sw.run and colors.red or colors.green,colors.white)
bx=button(bx,7,"Lap",swLap)
button(bx,7,"Reset",swReset)
local y=9
for i=#sw.laps,1,-1 do
if y>H then break end
local d=sw.laps[i]-(sw.laps[i-1] or 0)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,y) term.write(string.format("Lap %-2d %s  +%s",i,fmt(sw.laps[i],true),fmt(d,true)):sub(1,W-2))
y=y+1
end
else
center(4,fmt(math.ceil(tmT())),colors.blue,tm.done and colors.yellow or colors.white)
local bx=math.max(2,math.floor((W-23)/2)+1)
bx=button(bx,7,"-1m",function() tmAdd(-60) end)
bx=button(bx,7,"-5s",function() tmAdd(-5) end)
bx=button(bx,7,"+5s",function() tmAdd(5) end)
button(bx,7,"+1m",function() tmAdd(60) end)
bx=math.max(2,math.floor((W-17)/2)+1)
bx=button(bx,9,tm.run and "Pause" or "Start",tmToggle,tm.run and colors.red or colors.green,colors.white)
button(bx,9,"Reset",tmReset)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,11) term.write("Presets")
bx=2
for _,p in ipairs({{"1m",60},{"5m",300},{"10m",600},{"25m",1500}}) do
bx=button(bx,12,p[1],function() setPreset(p[2]) end)
end
if tm.done then center(14,"Time's up!",colors.white,colors.red) end
end
end
local tick=os.startTimer(0.1)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.1)
if tm.run and tmT()<=0 then alarm() tick=os.startTimer(0.1) end
elseif e=="mouse_click" then
for _,h in ipairs(btns) do
if c==h[2] and b>=h[1] and b<h[1]+h[3] then h[4]() break end
end
elseif e=="key" then
if a==keys.space then if tab==1 then swToggle() else tmToggle() end
elseif a==keys.tab then tab=tab%2+1 end
elseif e=="char" then
local ch=a:lower()
if ch=="l" and tab==1 then swLap()
elseif ch=="r" then if tab==1 then swReset() else tmReset() end end
end
end
