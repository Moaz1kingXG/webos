local W,H=term.getSize()
local SAVE="/.alarms"
local list={{h=7,m=0,on=false,label="Wake up"}}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" and #o>0 then list=o end end
local function save() local f=fs.open(SAVE,"w") f.write(textutils.serialize(list)) f.close() end
local sp=peripheral.find and peripheral.find("speaker")
local ringing,lastMin=nil,-1
local hits={}
local function nowHM() local t=os.time() local h=math.floor(t) local m=math.floor((t-h)*60) return h,m end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W))
local h,m=nowHM()
term.setCursorPos(2,1) term.write(string.format("Alarm   now %02d:%02d",h,m))
for i,a in ipairs(list) do
local y=2+i*3
if y+1>H-2 then break end
term.setBackgroundColor(a.on and colors.green or colors.lightGray) term.setTextColor(a.on and colors.white or colors.black)
term.setCursorPos(2,y) term.write((" "..string.format("%02d:%02d",a.h,a.m).."  "..(a.on and "ON " or "off").."  "..a.label..string.rep(" ",W)):sub(1,W-2))
hits[#hits+1]={2,y,W-1,y,function() a.on=not a.on save() end}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(2,y+1)
local x=2
local function small(label,fn) term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black) term.setCursorPos(x,y+1) term.write(label) hits[#hits+1]={x,y+1,x+#label-1,y+1,fn} x=x+#label+1 end
small(" h- ",function() a.h=(a.h-1)%24 save() end) small(" h+ ",function() a.h=(a.h+1)%24 save() end)
small(" m- ",function() a.m=(a.m-5)%60 save() end) small(" m+ ",function() a.m=(a.m+5)%60 save() end)
small("x",function() table.remove(list,i) save() end)
end
btn(1,H,"+ Alarm",function() list[#list+1]={h=8,m=0,on=true,label="Alarm"} save() end,colors.green,colors.white)
if ringing then
term.setBackgroundColor(colors.red) term.setTextColor(colors.white)
for r=H-6,H-3 do term.setCursorPos(2,r) term.write(string.rep(" ",W-2)) end
term.setCursorPos(4,H-5) term.write("RING!  "..ringing.label)
term.setCursorPos(4,H-4) term.write("[ Tap to stop ]")
hits={{1,1,W,H,function() ringing=nil end}}
end
end
local tick=os.startTimer(1)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(1)
local h,m=nowHM()
local key=h*60+m
if key~=lastMin then
lastMin=key
for _,al in ipairs(list) do if al.on and al.h==h and al.m==m and not ringing then ringing=al end end
end
if ringing and sp then pcall(sp.playNote,"bell",1,18) end
if ringing and rawget(_G,"phone_notify") then pcall(phone_notify,"Alarm",ringing.label) end
elseif e=="mouse_click" then
for _,hh in ipairs(hits) do if b>=hh[1] and b<=hh[3] and c>=hh[2] and c<=hh[4] then hh[5]() break end end
end
end
