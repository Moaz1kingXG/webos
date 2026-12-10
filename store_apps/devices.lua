local W,H=term.getSize()
local top,sel=1,1
local names={}
local btns={}
local function refresh() names=peripheral.getNames() table.sort(names) end
local function button(x,y,w,h,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.gray) term.setTextColor(fg or colors.white)
for r=0,h-1 do term.setCursorPos(x,y+r) term.write(string.rep(" ",w)) end
term.setCursorPos(x+math.floor((w-#label)/2),y+math.floor((h-1)/2)) term.write(label)
btns[#btns+1]={x,y,w,h,fn}
end
local function detail(n)
local t=peripheral.getType(n)
local out={"Type: "..tostring(t)}
local function try(label,fn) local ok,v=pcall(fn) if ok and v~=nil then out[#out+1]=label..tostring(v) end end
if t=="modem" then
try("Wireless: ",function() return peripheral.call(n,"isWireless") end)
try("Rednet open: ",function() return rednet.isOpen(n) end)
elseif t=="monitor" then
try("Size: ",function() local w,h=peripheral.call(n,"getSize") return w.."x"..h end)
try("Colour: ",function() return peripheral.call(n,"isColor") end)
elseif t=="tape_drive" then
try("Ready: ",function() return peripheral.call(n,"isReady") end)
try("Label: ",function() return peripheral.call(n,"getLabel") end)
try("Size (bytes): ",function() return peripheral.call(n,"getSize") end)
elseif t=="drive" then
try("Disk: ",function() return peripheral.call(n,"isDiskPresent") end)
try("Audio disc: ",function() return peripheral.call(n,"hasAudio") end)
end
return out
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Devices ("..#names..")")
button(W-9,1,8,1,"Refresh",function() refresh() end,colors.blue)
button(W-14,1,4,1,"^",function() top=math.max(1,top-4) end)
button(W-19,1,4,1,"v",function() top=math.min(math.max(1,#names),top+4) end)
local rows=H-8
for k=0,rows-1 do
local i=top+k
local n=names[i]
if n then
local on=i==sel
term.setBackgroundColor(on and colors.blue or colors.black)
term.setTextColor(on and colors.white or colors.lightGray)
term.setCursorPos(1,3+k) term.clearLine()
term.setCursorPos(3,3+k) term.write((n.."   "..tostring(peripheral.getType(n))):sub(1,W-4))
btns[#btns+1]={1,3+k,W,1,function() sel=i end}
end
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
local n=names[sel]
if n then
term.setCursorPos(2,H-4) term.write(n)
term.setTextColor(colors.lightGray)
for k,l in ipairs(detail(n)) do if k<=4 then term.setCursorPos(2,H-4+k) term.write(l:sub(1,W-3)) end end
else
term.setTextColor(colors.lightGray) term.setCursorPos(2,3) term.write("Nothing attached. CraftOS-PC: attach left speaker")
end
end
refresh()
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for _,bt in ipairs(btns) do
if x>=bt[1] and x<bt[1]+bt[3] and y>=bt[2] and y<bt[2]+bt[4] then bt[5]() break end
end
elseif e=="peripheral" or e=="peripheral_detach" then refresh()
elseif e=="key" then
if a==keys.down and sel<#names then sel=sel+1 elseif a==keys.up and sel>1 then sel=sel-1 end
end
end
