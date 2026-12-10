local W,H=term.getSize()
local FILE="/.webos_cal"
local notes={}
if fs.exists(FILE) then local f=fs.open(FILE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then notes=o end end
local function save() local f=fs.open(FILE,"w") f.write(textutils.serialize(notes)) f.close() end
local function leap(y) return (y%4==0 and y%100~=0) or y%400==0 end
local function dim(y,m) return ({31,leap(y) and 29 or 28,31,30,31,30,31,31,30,31,30,31})[m] end
local function dow(y,m,d)
local t={0,3,2,5,0,3,5,1,4,6,2,4}
if m<3 then y=y-1 end
return (y+math.floor(y/4)-math.floor(y/100)+math.floor(y/400)+t[m]+d)%7
end
local ok,now=pcall(os.date,"*t")
if not ok or type(now)~="table" then now={year=2026,month=1,day=1} end
local ty,tmn,td=now.year,now.month,now.day
local y,m,sel=ty,tmn,td
local MN={"January","February","March","April","May","June","July","August","September","October","November","December"}
local btns={}
local function key() return y.."-"..m.."-"..sel end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
local function b(x,yy,w,h,label,fn,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg or colors.white)
for r=0,h-1 do term.setCursorPos(x,yy+r) term.write(string.rep(" ",w)) end
term.setCursorPos(x+math.floor((w-#label)/2),yy) term.write(label)
btns[#btns+1]={x,yy,w,h,fn}
end
b(2,1,5,1," < ",function() m=m-1 if m<1 then m=12 y=y-1 end sel=1 end,colors.gray)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(9,1) term.write(MN[m].." "..y)
b(30,1,5,1," > ",function() m=m+1 if m>12 then m=1 y=y+1 end sel=1 end,colors.gray)
term.setTextColor(colors.lightGray)
for i,d in ipairs({"Sun","Mon","Tue","Wed","Thu","Fri","Sat"}) do term.setCursorPos(2+(i-1)*5+1,3) term.write(d) end
local first=dow(y,m,1)
for d=1,dim(y,m) do
local idx=first+d-1
local cx,cy=2+(idx%7)*5,4+math.floor(idx/7)*2
local isToday=(y==ty and m==tmn and d==td)
local bg=isToday and colors.blue or (d==sel and colors.gray or colors.black)
term.setBackgroundColor(bg) term.setTextColor(colors.white)
term.setCursorPos(cx,cy) term.write(string.format(" %2d%s ",d,notes[y.."-"..m.."-"..d] and "*" or " "))
btns[#btns+1]={cx,cy,5,2,function() sel=d end}
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H-1) term.write(sel.." "..MN[m]..": "..(notes[key()] or "(no note)"):sub(1,W-14))
b(W-10,H-1,10,1,"Edit note",function()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,H) term.clearLine() term.write("Note: ")
local s=read()
if s=="" then notes[key()]=nil else notes[key()]=s end
save()
end,colors.blue)
end
while true do
draw()
local e,a,x,yy=os.pullEvent()
if e=="mouse_click" then
for i=#btns,1,-1 do
local bt=btns[i]
if x>=bt[1] and x<bt[1]+bt[3] and yy>=bt[2] and yy<bt[2]+bt[4] then bt[5]() break end
end
end
end
