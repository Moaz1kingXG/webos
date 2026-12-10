local W,H=term.getSize()
local SAVE="/.journal"
local list={}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then list=o end end
local function save() local f=fs.open(SAVE,"w") f.write(textutils.serialize(list)) f.close() end
local hits={}
local scroll=0
local function ask(p) term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(1,H) term.clearLine() term.write(p.." ") return read() end
local function wrap(s,n) local out,line={},"" for w in s:gmatch("%S+") do if line~="" and #line+1+#w>n then out[#out+1]=line line=w else line=(line=="" and w or line.." "..w) end end if line~="" then out[#out+1]=line end return out end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Journal  ("..#list.." entries)")
local lines={}
for i,e in ipairs(list) do
lines[#lines+1]={("Day "..e.day),colors.blue,i}
for _,l in ipairs(wrap(e.text,W-4)) do lines[#lines+1]={"  "..l,colors.black} end
lines[#lines+1]={"",colors.black}
end
scroll=math.max(0,math.min(scroll,math.max(0,#lines-(H-3))))
for i=1,H-3 do
local l=lines[scroll+i]
if not l then break end
term.setBackgroundColor(colors.white) term.setTextColor(l[2]) term.setCursorPos(2,i+1) term.write(l[1]:sub(1,W-4))
if l[3] then term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.red) term.setCursorPos(W-1,i+1) term.write("x") hits[#hits+1]={W-1,i+1,W-1,i+1,function() table.remove(list,l[3]) save() end} end
end
btn(1,H,"+ Entry",function()
local t=ask("Today:") if t and t~="" then table.insert(list,1,{day=os.day and os.day() or 0,text=t}) save() end
end,colors.green,colors.white)
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="mouse_scroll" then scroll=scroll+a end
end
