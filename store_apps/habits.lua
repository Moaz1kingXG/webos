local W,H=term.getSize()
local SAVE="/.habits"
local list={}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then list=o end end
local function save() local f=fs.open(SAVE,"w") f.write(textutils.serialize(list)) f.close() end
local function today() return os.day and os.day() or 1 end
local scroll=0
local hits={}
local function streak(h)
local d=today()
if not h.days[d] then d=d-1 end
local n=0
while h.days[d] do n=n+1 d=d-1 end
return n
end
local function ask(p)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write(p.." ") return read()
end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Habits  day "..today())
local y=3
if #list==0 then term.setBackgroundColor(colors.white) term.setTextColor(colors.gray) term.setCursorPos(2,3) term.write("No habits yet. Tap + New") end
for i=1+scroll,#list do
if y+1>H-1 then break end
local h=list[i]
local done=h.days[today()]
term.setBackgroundColor(done and colors.green or colors.lightGray) term.setTextColor(done and colors.white or colors.black)
term.setCursorPos(2,y) term.write((" "..(done and "[x] " or "[ ] ")..h.name..string.rep(" ",W)):sub(1,W-6))
hits[#hits+1]={2,y,W-6,y,function() if h.days[today()] then h.days[today()]=nil else h.days[today()]=true end save() end}
term.setBackgroundColor(colors.red) term.setTextColor(colors.white)
term.setCursorPos(W-3,y) term.write(" x ") hits[#hits+1]={W-3,y,W-1,y,function() table.remove(list,i) save() end}
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(3,y+1) term.write("streak "..streak(h).."  ")
for k=6,0,-1 do
local d=today()-k
term.setBackgroundColor(h.days[d] and colors.green or colors.lightGray) term.write(" ")
term.setBackgroundColor(colors.white) term.write(" ")
end
y=y+3
end
btn(1,H,"+ New",function()
local n=ask("Habit name:")
if n and n~="" then list[#list+1]={name=n:sub(1,24),days={}} save() end
end,colors.green,colors.white)
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="mouse_scroll" then scroll=math.max(0,math.min(math.max(0,#list-1),scroll+a)) end
end
