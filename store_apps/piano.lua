local W,H=term.getSize()
local sp=peripheral.find("speaker")
local VOL=1
if fs.exists("/.webos_settings") then
local f=fs.open("/.webos_settings","r") local o=textutils.unserialize(f.readAll()) f.close()
if type(o)=="table" then if o.vol then VOL=o.vol end if o.muted then VOL=0 end end
end
local insts={"harp","bass","bell","flute","chime","guitar","xylophone"}
local ii=1
local WH={55,57,59,60,62,64,65,67,69,71,72,74,76,77}
local KR=8
local lastKey=""
local btns={}
local function play(midi)
sp=sp or peripheral.find("speaker")
if sp then sp.playNote(insts[ii],VOL,math.max(0,math.min(24,midi-54))) end
lastKey=tostring(midi)
end
local function ox() return math.floor((W-#WH*3)/2)+1 end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Piano   "..insts[ii])
btns[#btns+1]={W-14,1,12,1,function() ii=ii%#insts+1 end}
term.setBackgroundColor(colors.blue) term.setCursorPos(W-14,1) term.write(" Instrument ")
local x0=ox()
for r=1,KR do
local line={}
for i=1,#WH do line[#line+1]="0" line[#line+1]="0" line[#line+1]="7" end
if r<=5 then
for i=1,#WH-1 do if WH[i+1]-WH[i]==2 then line[i*3]="f" line[i*3+1]="f" end end
end
term.setCursorPos(x0,3+r) term.blit(string.rep(" ",#WH*3),string.rep("0",#WH*3),table.concat(line))
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write(sp and "Tap the keys" or "No speaker - CraftOS-PC: attach left speaker")
end
local function keyAt(x,y)
local rx=x-ox()+1
if rx<1 or rx>#WH*3 then return end
local row=y-3
if row<1 or row>KR then return end
if row<=5 then
for i=1,#WH-1 do
if WH[i+1]-WH[i]==2 and (rx==i*3 or rx==i*3+1) then return WH[i]+1 end
end
end
return WH[math.floor((rx-1)/3)+1]
end
local KM="asdfghjkl;"
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
if y==1 and x>=W-14 then ii=ii%#insts+1
else local m=keyAt(x,y) if m then play(m) end end
elseif e=="char" then
local i=KM:find(a,1,true)
if i and WH[i] then play(WH[i]) end
end
end
