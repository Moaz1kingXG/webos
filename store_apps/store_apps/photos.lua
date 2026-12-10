local W,H=term.getSize()
local files={}
local function scan(dir,depth)
if depth>3 or dir=="rom" then return end
local ok,list=pcall(fs.list,dir)
if not ok then return end
for _,n in ipairs(list) do
local p=fs.combine(dir,n)
if fs.isDir(p) then if p~="rom" then scan(p,depth+1) end
elseif n:lower():match("%.nfp$") then files[#files+1]=p end
end
end
local sel,top=1,1
local btns={}
scan("",0)
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Photos  ("..#files..")")
for k=0,H-5 do
local i=top+k
if files[i] then
term.setBackgroundColor(i==sel and colors.blue or colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,2+k) term.write(string.rep(" ",20))
term.setCursorPos(2,2+k) term.write(fs.getName(files[i]):sub(1,18))
btns[#btns+1]={1,2+k,20,1,function() sel=i end}
end
end
if files[sel] then
local f=fs.open(files[sel],"r")
local y=0
local l=f.readLine()
while l and y<H-3 do
y=y+1
local line=l:sub(1,W-22):gsub(" ","0")
if #line>0 then
term.setCursorPos(22,y+1)
term.blit(string.rep(" ",#line),string.rep("0",#line),line)
end
l=f.readLine()
end
f.close()
else
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(22,3) term.write("No .nfp pictures found.")
term.setCursorPos(22,4) term.write("Draw one in Paint and save it.")
end
local function b(x,label,fn,bg)
term.setBackgroundColor(bg) term.setTextColor(colors.white)
term.setCursorPos(x,H) term.write(" "..label.." ") btns[#btns+1]={x,H,#label+2,1,fn}
return x+#label+3
end
local x=b(2,"Prev",function() sel=math.max(1,sel-1) if sel<top then top=sel end end,colors.gray)
x=b(x,"Next",function() sel=math.min(#files,sel+1) if sel>=top+H-4 then top=top+1 end end,colors.gray)
x=b(x,"Edit",function() if files[sel] and webos_launch then webos_launch("/apps/paint.lua","Paint","/"..files[sel]) end end,colors.blue)
b(x,"Refresh",function() files={} scan("",0) sel=1 end,colors.gray)
end
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for i=#btns,1,-1 do
local bt=btns[i]
if x>=bt[1] and x<bt[1]+bt[3] and y>=bt[2] and y<bt[2]+bt[4] then bt[5]() break end
end
elseif e=="mouse_scroll" then top=math.max(1,math.min(math.max(1,#files),top+a)) end
end
