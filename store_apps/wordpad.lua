local args={...}
local W,H=term.getSize()
local cols={colors.black,colors.red,colors.green,colors.blue,colors.purple}
local lines={{t="",a=0,c=1}}
local cx,cy,top,path=1,1,1,args[1]
local btns,running={},true
local function prompt(msg)
term.setCursorBlink(false)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read()
end
local function loadDoc(p)
if not fs.exists(p) or fs.isDir(p) then return false end
local f=fs.open(p,"r")
local l={}
local s=f.readLine()
while s do
local a,c,t=s:match("^(%d)(%d)|(.*)$")
if a then l[#l+1]={t=t,a=math.min(2,tonumber(a)),c=math.min(5,math.max(1,tonumber(c)))}
else l[#l+1]={t=s,a=0,c=1} end
s=f.readLine()
end
f.close()
if #l==0 then l={{t="",a=0,c=1}} end
lines=l cx,cy,top,path=1,1,1,p
return true
end
local function saveDoc(p)
local f=fs.open(p,"w") if not f then return end
for _,L in ipairs(lines) do f.writeLine(L.a..L.c.."|"..L.t) end
f.close() path=p
end
local function doSave() local p=path or prompt("Save as:") if p and p~="" then saveDoc(p) end end
local function doOpen() local p=prompt("Open file:") if p and p~="" then loadDoc(p) end end
local function off(L)
if L.a==1 then return math.max(0,math.floor((W-#L.t)/2)) elseif L.a==2 then return math.max(0,W-#L.t) end
return 0
end
local function view() if cy<top then top=cy elseif cy>top+H-3 then top=cy-H+3 end end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.clearLine()
local x=1
local function b(l,fn) term.setCursorPos(x,1) term.write(" "..l.." ") btns[#btns+1]={x,#l+2,fn} x=x+#l+3 end
b("Save",doSave) b("Open",doOpen)
b("Color",function() local L=lines[cy] L.c=L.c%#cols+1 end)
b("Align",function() local L=lines[cy] L.a=(L.a+1)%3 end)
b("Exit",function() running=false end)
term.setCursorPos(x,1) term.write(path or "(untitled)")
term.setBackgroundColor(colors.white)
for i=0,H-3 do
term.setCursorPos(1,2+i) term.clearLine()
local L=lines[top+i]
if L then term.setTextColor(cols[L.c]) term.setCursorPos(off(L)+1,2+i) term.write(L.t:sub(1,W)) end
end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
term.setCursorPos(1,H) term.clearLine() term.write(" Ln "..cy..", Col "..cx.."    "..#lines.." lines")
term.setBackgroundColor(colors.white)
local L=lines[cy]
term.setTextColor(cols[L.c]) term.setCursorPos(off(L)+cx,cy-top+2) term.setCursorBlink(true)
end
if args[1] then loadDoc(args[1]) end
while running do
draw()
local e,a,b,c=os.pullEvent()
local L=lines[cy]
if e=="char" then
if #L.t<W-2 then L.t=L.t:sub(1,cx-1)..a..L.t:sub(cx) cx=cx+1 end
elseif e=="key" then
if a==keys.enter then
table.insert(lines,cy+1,{t=L.t:sub(cx),a=L.a,c=L.c}) L.t=L.t:sub(1,cx-1) cy=cy+1 cx=1
elseif a==keys.backspace then
if cx>1 then L.t=L.t:sub(1,cx-2)..L.t:sub(cx) cx=cx-1
elseif cy>1 then local P=lines[cy-1] cx=#P.t+1 P.t=P.t..L.t table.remove(lines,cy) cy=cy-1 end
elseif a==keys.delete then
if cx<=#L.t then L.t=L.t:sub(1,cx-1)..L.t:sub(cx+1)
elseif cy<#lines then L.t=L.t..lines[cy+1].t table.remove(lines,cy+1) end
elseif a==keys.left then if cx>1 then cx=cx-1 elseif cy>1 then cy=cy-1 cx=#lines[cy].t+1 end
elseif a==keys.right then if cx<=#L.t then cx=cx+1 elseif cy<#lines then cy=cy+1 cx=1 end
elseif a==keys.up then if cy>1 then cy=cy-1 end
elseif a==keys.down then if cy<#lines then cy=cy+1 end
elseif a==keys.home then cx=1
elseif a==keys["end"] then cx=#L.t+1
elseif a==keys.pageUp then cy=math.max(1,cy-H+2)
elseif a==keys.pageDown then cy=math.min(#lines,cy+H-2)
elseif a==keys.f1 then doSave() elseif a==keys.f2 then doOpen()
elseif a==keys.f3 then L.c=L.c%#cols+1 elseif a==keys.f4 then L.a=(L.a+1)%3
elseif a==keys.f5 then running=false end
elseif e=="mouse_click" then
if c==1 then
for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() break end end
else
cy=math.max(1,math.min(#lines,top+c-2))
cx=math.max(1,math.min(#lines[cy].t+1,b-off(lines[cy])))
end
elseif e=="mouse_scroll" then top=math.max(1,math.min(#lines,top+a))
end
cy=math.max(1,math.min(#lines,cy)) cx=math.max(1,math.min(#lines[cy].t+1,cx))
if e=="key" or e=="char" then view() end
end
term.setCursorBlink(false)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear() term.setCursorPos(1,1)
