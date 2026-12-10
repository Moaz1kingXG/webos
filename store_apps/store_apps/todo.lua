local W,H=term.getSize()
local FILE="/.webos_todo"
local items={}
if fs.exists(FILE) then local f=fs.open(FILE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then items=o end end
local function save() local f=fs.open(FILE,"w") f.write(textutils.serialize(items)) f.close() end
local top=1
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
local left=0
for _,i in ipairs(items) do if not i.done then left=left+1 end end
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.clearLine() term.setCursorPos(2,1) term.write("To Do   "..left.." left")
for k=0,H-4 do
local it=items[top+k]
if it then
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,2+k) term.clearLine()
term.setTextColor(it.done and colors.gray or colors.black)
term.setCursorPos(2,2+k) term.write((it.done and "[x] " or "[ ] ")..it.text:sub(1,W-8))
btns[#btns+1]={1,2+k,W,1,function() it.done=not it.done save() end}
end
end
local function b(x,label,fn,bg)
term.setBackgroundColor(bg) term.setTextColor(colors.white)
term.setCursorPos(x,H) term.write(" "..label.." ") btns[#btns+1]={x,H,#label+2,1,fn}
return x+#label+3
end
local x=b(2,"Add",function()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write("New task: ")
local s=read()
if s~="" then items[#items+1]={text=s,done=false} save() end
end,colors.blue)
x=b(x,"Clear done",function()
local n={} for _,i in ipairs(items) do if not i.done then n[#n+1]=i end end items=n save()
end,colors.gray)
x=b(x,"^",function() top=math.max(1,top-3) end,colors.gray)
b(x,"v",function() top=math.min(math.max(1,#items),top+3) end,colors.gray)
end
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for i=#btns,1,-1 do
local bt=btns[i]
if x>=bt[1] and x<bt[1]+bt[3] and y>=bt[2] and y<bt[2]+bt[4] then bt[5]() break end
end
elseif e=="mouse_scroll" then top=math.max(1,math.min(math.max(1,#items),top+a)) end
end
