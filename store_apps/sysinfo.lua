local W,H=term.getSize()
local scroll=0
local function dur(s)
s=math.floor(s)
return string.format("%dh %02dm %02ds",math.floor(s/3600),math.floor(s/60)%60,s%60)
end
local function kb(n) return string.format("%.1f KB",n/1024) end
local function build()
local L={}
local function head(t) L[#L+1]={t} end
local function add(k,v) L[#L+1]={k,tostring(v)} end
head("This computer")
add("Name",os.getComputerLabel() or ("Computer "..os.getComputerID()))
add("ID",os.getComputerID())
add("Type",rawget(_G,"pocket") and "Pocket computer" or (rawget(_G,"turtle") and "Turtle" or (term.isColor() and "Advanced computer" or "Computer")))
add("System",os.version())
add("Screen",W.."x"..H..(term.isColor() and " (color)" or " (mono)"))
add("Uptime",dur(os.clock()))
if os.day then add("World day",os.day()) end
head("WebOS")
add("Edition",rawget(_G,"pocket") and "Phone" or "Desktop")
local ok,apps=pcall(fs.list,"/apps")
add("Desktop apps",ok and #apps or 0)
local ok2,papps=pcall(fs.list,"/phone/apps")
add("Phone apps",ok2 and #papps or 0)
head("Storage")
local free=fs.getFreeSpace("/")
add("Free",type(free)=="number" and free<1e15 and kb(free) or "unknown")
if fs.getCapacity then
local okc,cap=pcall(fs.getCapacity,"/")
if okc and type(cap)=="number" and cap<1e15 then add("Capacity",kb(cap)) end
end
head("Network")
add("HTTP",rawget(_G,"http") and "Enabled" or "Disabled")
local open,total=0,0
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then total=total+1 if rednet.isOpen(n) then open=open+1 end end
end
add("Modems",total.." ("..open.." open)")
head("Peripherals")
local names=peripheral.getNames()
if #names==0 then add("None","") end
for _,n in ipairs(names) do add(n:sub(1,12),peripheral.getType(n)) end
return L
end
local function draw()
W,H=term.getSize()
local L=build()
local view=H-1
scroll=math.max(0,math.min(scroll,math.max(0,#L-view)))
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W))
term.setCursorPos(2,1) term.write("About this computer")
for i=1,view do
local row=L[scroll+i]
if not row then break end
local y=i+1
if not row[2] then
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.blue)
term.setCursorPos(1,y) term.write(string.rep(" ",W))
term.setCursorPos(2,y) term.write(row[1])
else
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,y) term.write(row[1])
term.setTextColor(colors.black)
term.setCursorPos(math.min(15,math.floor(W/2)),y) term.write(row[2]:sub(1,W-math.min(15,math.floor(W/2))))
end
end
end
local tick=os.startTimer(1)
while true do
draw()
local e,a=os.pullEvent()
if e=="timer" and a==tick then tick=os.startTimer(1)
elseif e=="mouse_scroll" then scroll=scroll+a
elseif e=="key" then
if a==keys.up then scroll=scroll-1 elseif a==keys.down then scroll=scroll+1
elseif a==keys.pageUp then scroll=scroll-5 elseif a==keys.pageDown then scroll=scroll+5 end
end
end
