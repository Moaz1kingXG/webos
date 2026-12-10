local W,H=term.getSize()
local PROTO="webos-chat"
local name=os.getComputerLabel() or ("PC"..os.getComputerID())
local log,input={},""
local function openModem()
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then if not rednet.isOpen(n) then rednet.open(n) end return true end
end
return false
end
local hasModem=openModem()
local function add(s) log[#log+1]=s while #log>100 do table.remove(log,1) end end
if not hasModem then add("No modem found. CraftOS-PC: attach top wireless_modem") else add("Connected as "..name..". Type a message and press Enter.") end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Messages  -  "..name)
local rows=H-3
for i=0,rows-1 do
local l=log[#log-rows+1+i]
if l then term.setTextColor(l:sub(1,2)=="> " and colors.cyan or colors.white) term.setCursorPos(2,2+i) term.write(l:sub(1,W-2)) end
end
term.setBackgroundColor(colors.gray) term.setTextColor(colors.white)
term.setCursorPos(1,H) term.clearLine() term.write(" "..(input.."_"):sub(-(W-2)))
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="char" then input=input..a
elseif e=="key" then
if a==keys.backspace then input=input:sub(1,-2)
elseif a==keys.enter and input~="" then
if hasModem then rednet.broadcast({user=name,text=input},PROTO) end
add("> "..input) input=""
end
elseif e=="rednet_message" and c==PROTO and type(b)=="table" and b.text then
add((b.user or ("PC"..a))..": "..b.text)
end
end
