local W,H=term.getSize()
local SAVE="/.events"
local list={}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then list=o end end
local function save() local f=fs.open(SAVE,"w") f.write(textutils.serialize(list)) f.close() end
local function today() return os.day and os.day() or 1 end
local hits={}
local function ask(p) term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(1,H) term.clearLine() term.write(p.." ") return read() end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Events  today = day "..today())
table.sort(list,function(a,b) return a.day<b.day end)
for i,e in ipairs(list) do
local y=2+i*2
if y>H-2 then break end
local d=e.day-today()
local s,col
if d==0 then s,col="TODAY",colors.green elseif d>0 then s="in "..d.." day"..(d==1 and "" or "s") col=colors.blue else s=(-d).." day"..(d==-1 and "" or "s").." ago" col=colors.gray end
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(2,y) term.write(e.name:sub(1,W-6))
term.setTextColor(col) term.setCursorPos(3,y+1) term.write(s.."  (day "..e.day..")")
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.red) term.setCursorPos(W-1,y) term.write("x")
hits[#hits+1]={W-1,y,W-1,y,function() table.remove(list,i) save() end}
end
btn(1,H,"+ Event",function()
local n=ask("Name:") if not n or n=="" then return end
local d=ask("Day (number or +N):") or ""
local day
if d:sub(1,1)=="+" then day=today()+(tonumber(d:sub(2)) or 0) else day=tonumber(d) end
if day then list[#list+1]={name=n:sub(1,24),day=day} save() end
end,colors.green,colors.white)
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
end
end
