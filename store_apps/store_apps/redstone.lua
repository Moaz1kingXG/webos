local W,H=term.getSize()
local SIDES={"top","bottom","left","right","front","back"}
local out={}
local hits={}
local pulses={}
for _,s in ipairs(SIDES) do out[s]=0 end
local function setOut(s,v) out[s]=math.max(0,math.min(15,v)) pcall(redstone.setAnalogOutput,s,out[s]) end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(label) hits[#hits+1]={x,y,x+#label-1,y,fn}
return x+#label+1
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.red) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Redstone Panel")
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,3) term.write("side     out  in")
for i,s in ipairs(SIDES) do
local y=3+i
if y>H then break end
local ok,inp=pcall(redstone.getAnalogInput,s)
if not ok then inp=0 end
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,y) term.write(s)
local x=10
x=btn(x,y," - ",function() setOut(s,out[s]-1) end)
term.setBackgroundColor(out[s]>0 and colors.red or colors.lightGray) term.setTextColor(out[s]>0 and colors.white or colors.black)
term.setCursorPos(x,y) term.write(string.format("%2d",out[s])) x=x+3
x=btn(x,y," + ",function() setOut(s,out[s]+1) end)
x=btn(x,y,"P",function() setOut(s,15) pulses[s]=os.clock()+1 end,colors.orange,colors.white)
term.setBackgroundColor(inp>0 and colors.green or colors.lightGray) term.setTextColor(inp>0 and colors.white or colors.black)
term.setCursorPos(x+1,y) term.write(string.format("%2d",inp))
end
btn(2,H-1," All off ",function() for _,s in ipairs(SIDES) do setOut(s,0) end end,colors.gray,colors.white)
end
local tick=os.startTimer(0.25)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.25)
for s,t in pairs(pulses) do if os.clock()>=t then setOut(s,0) pulses[s]=nil end end
elseif e=="redstone" then
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
end
end
