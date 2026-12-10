local W,H=term.getSize()
local orig=term.current()
local unp=unpack or table.unpack
local function ensure() if not fs.exists("/snips") then fs.makeDir("/snips") end end
local function capture(prog)
W,H=term.getSize()
local win=window.create(orig,1,1,W,H,true)
if not win.getLine then print("This CC:Tweaked version has no window.getLine") sleep(2) return end
local function snip()
local w,h=win.getSize()
local lines={}
for y=1,h do local t,f,b=win.getLine(y) lines[y]={t,f,b} end
local function frame(x1,y1,x2,y2)
for y=1,h do orig.setCursorPos(1,y) orig.blit(lines[y][1],lines[y][2],lines[y][3]) end
if x1 then
local a,b,c,d=math.min(x1,x2),math.min(y1,y2),math.max(x1,x2),math.max(y1,y2)
for y=b,d do for x=a,c do
if x==a or x==c or y==b or y==d then
orig.setCursorPos(x,y) orig.blit(lines[y][1]:sub(x,x),"0","e")
end
end end
end
orig.setCursorPos(1,1) orig.setBackgroundColor(colors.black) orig.setTextColor(colors.yellow)
orig.write(" Drag to select - Enter=all - Q=cancel ")
end
frame()
local x1,y1,x2,y2,done
while true do
local e,a,x,y=os.pullEventRaw()
if x then x=math.max(1,math.min(w,x)) end
if y then y=math.max(1,math.min(h,y)) end
if e=="mouse_click" then x1,y1,x2,y2=x,y,x,y frame(x1,y1,x2,y2)
elseif e=="mouse_drag" and x1 then x2,y2=x,y frame(x1,y1,x2,y2)
elseif e=="mouse_up" and x1 then x2,y2=x,y done=true break
elseif e=="key" then
if a==keys.enter then x1,y1,x2,y2=1,1,w,h done=true break
elseif a==keys.q then break end
elseif e=="terminate" then break end
end
if done then
local a,b,c,d=math.min(x1,x2),math.min(y1,y2),math.max(x1,x2),math.max(y1,y2)
local out={}
for y=b,d do out[#out+1]={lines[y][1]:sub(a,c),lines[y][2]:sub(a,c),lines[y][3]:sub(a,c)} end
ensure()
local n=1
while fs.exists("/snips/snip"..n..".snip") do n=n+1 end
local f=fs.open("/snips/snip"..n..".snip","w")
f.write(textutils.serialize({w=c-a+1,h=d-b+1,lines=out}))
f.close()
end
end
local co=coroutine.create(function() shell.run(prog) end)
local old=term.redirect(win)
local ev,filter={},nil
while coroutine.status(co)~="dead" do
if ev[1]=="key" and ev[2]==keys.f12 then
snip() win.redraw()
if win.restoreCursor then win.restoreCursor() end
else
if ev[1]=="term_resize" then W,H=orig.getSize() win.reposition(1,1,W,H) end
if filter==nil or filter==ev[1] or ev[1]=="terminate" then
local ok,r=coroutine.resume(co,unp(ev))
filter=r
if not ok then break end
end
end
ev={os.pullEventRaw()}
end
term.redirect(old)
end
local function view()
ensure()
local list=fs.list("/snips")
if #list==0 then print("No snips yet.") sleep(1.5) return end
for i,n in ipairs(list) do print(i..") "..n) end
write("Number: ")
local n=tonumber(read())
if n and list[n] then
local f=fs.open("/snips/"..list[n],"r")
local s=textutils.unserialize(f.readAll())
f.close()
term.setBackgroundColor(colors.black) term.clear()
for y,l in ipairs(s.lines) do term.setCursorPos(1,y) term.blit(l[1],l[2],l[3]) end
os.pullEvent("key")
end
end
local function ask(msg)
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,H-1) term.clearLine() term.write(msg.." ")
return read()
end
local running=true
while running do
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setCursorPos(2,2) term.write("Snipping Tool")
term.setTextColor(colors.gray)
term.setCursorPos(2,4) term.write("Run a program in this window, press F12 to")
term.setCursorPos(2,5) term.write("freeze the screen, then drag to capture.")
local btns={}
local function b(y,l,fn,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(2,y) term.write(" "..l..string.rep(" ",18-#l)) btns[#btns+1]={y,fn}
end
local function newSnip() local p=ask("Program (blank = shell):") if p=="" then p="shell" end capture(p) end
b(7,"New snip",newSnip,colors.blue,colors.white)
b(9,"View snips",function() term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear() term.setCursorPos(1,1) view() end,colors.lightGray,colors.black)
b(11,"Exit",function() running=false end,colors.lightGray,colors.black)
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(btns) do if y==h[1] and x>=2 and x<=20 then h[2]() break end end
elseif e=="char" then
if a=="1" then newSnip() elseif a=="2" then term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear() term.setCursorPos(1,1) view() elseif a=="3" then running=false end
end
end
