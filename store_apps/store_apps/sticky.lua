local args={...}
local W,H=term.getSize()
if not fs.exists("/notes") then fs.makeDir("/notes") end
local id=args[1]
if not id then
local n=1
while fs.exists("/notes/n"..n..".txt") do n=n+1 end
id="n"..n
end
local path="/notes/"..id..".txt"
local pal={{colors.yellow,colors.orange},{colors.lightBlue,colors.cyan},{colors.lime,colors.green},
{colors.pink,colors.magenta},{colors.white,colors.lightGray}}
local ci=(tonumber(id:match("%d+")) or 1)%5+1
local lines={""}
local cx,cy,top=1,1,1
if fs.exists(path) then
lines={}
local f=fs.open(path,"r")
local l=f.readLine()
while l do
local c=l:match("^#(%d)$")
if c and #lines==0 then ci=tonumber(c) else lines[#lines+1]=l end
l=f.readLine()
end
f.close()
if #lines==0 then lines={""} end
end
local btns={}
local function save()
local f=fs.open(path,"w")
f.writeLine("#"..ci)
for _,l in ipairs(lines) do f.writeLine(l) end
f.close()
end
local function draw()
W,H=term.getSize() btns={}
local th=pal[ci]
term.setBackgroundColor(th[1]) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(th[2]) term.setCursorPos(1,1) term.clearLine()
local function b(x,l,fn) term.setCursorPos(x,1) term.write(" "..l.." ") btns[#btns+1]={x,#l+2,fn} return x+#l+3 end
local x=b(1,"+",function() if webos_launch then webos_launch("/apps/sticky.lua","Sticky Notes") end end)
x=b(x,"Color",function() ci=ci%5+1 save() end)
b(x,"Del",function() fs.delete(path) lines=nil end)
if not lines then return end
term.setBackgroundColor(th[1])
for i=0,H-3 do
local l=lines[top+i]
if l then term.setCursorPos(2,2+i) term.write(l:sub(1,W-2)) end
end
term.setCursorPos(cx+1,cy-top+2) term.setCursorBlink(true)
end
while true do
draw()
if not lines then break end
local e,a,b,c=os.pullEvent()
local l=lines[cy]
local changed=true
if e=="char" then
if #l<W-3 then lines[cy]=l:sub(1,cx-1)..a..l:sub(cx) cx=cx+1 end
elseif e=="mouse_click" then
changed=false
if c==1 then for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() break end end end
elseif e=="key" then
if a==keys.f1 then break
elseif a==keys.enter then table.insert(lines,cy+1,l:sub(cx)) lines[cy]=l:sub(1,cx-1) cy=cy+1 cx=1
elseif a==keys.backspace then
if cx>1 then lines[cy]=l:sub(1,cx-2)..l:sub(cx) cx=cx-1
elseif cy>1 then cx=#lines[cy-1]+1 lines[cy-1]=lines[cy-1]..l table.remove(lines,cy) cy=cy-1 end
elseif a==keys.delete then
if cx<=#l then lines[cy]=l:sub(1,cx-1)..l:sub(cx+1)
elseif cy<#lines then lines[cy]=l..lines[cy+1] table.remove(lines,cy+1) end
elseif a==keys.left then changed=false if cx>1 then cx=cx-1 end
elseif a==keys.right then changed=false if cx<=#l then cx=cx+1 end
elseif a==keys.up then changed=false if cy>1 then cy=cy-1 end
elseif a==keys.down then changed=false if cy<#lines then cy=cy+1 end
else changed=false end
else changed=false end
if lines then
cx=math.max(1,math.min(#lines[cy]+1,cx))
if cy<top then top=cy elseif cy>top+H-3 then top=cy-H+3 end
if changed then save() end
end
end
term.setCursorBlink(false)
