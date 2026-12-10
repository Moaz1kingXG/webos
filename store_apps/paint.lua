local args={...}
local W,H=term.getSize()
local B,R={},{}
for i=0,15 do B[2^i]=string.format("%x",i) R[string.format("%x",i)]=2^i end
local function blank(w,h) local p={} for y=1,h do p[y]={} for x=1,w do p[y][x]=colors.white end end return p end
local cw,ch=W,math.max(4,H-4)
local pix=blank(cw,ch)
local col,tool,sz=colors.black,"pen",1
local btns,hist={},{}
local anchor,lastx,lasty,curx,cury,mx,my=nil,nil,nil,nil,nil,0,0
local function copy() local p={} for y=1,ch do p[y]={} for x=1,cw do p[y][x]=pix[y][x] end end return {p,cw,ch} end
local function snap() hist[#hist+1]=copy() if #hist>12 then table.remove(hist,1) end end
local function undo() local s=table.remove(hist) if s then pix,cw,ch=s[1],s[2],s[3] end end
local function ask(msg)
term.setCursorBlink(false)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read()
end
local function save(p)
local f=fs.open(p,"w") if not f then return end
for y=1,ch do local r={} for x=1,cw do r[x]=B[pix[y][x]] end f.writeLine(table.concat(r)) end
f.close()
end
local function loadImg(p)
if not fs.exists(p) or fs.isDir(p) then return end
local f=fs.open(p,"r") local rows={} local l=f.readLine()
while l do rows[#rows+1]=l l=f.readLine() end
f.close()
if #rows==0 then return end
snap()
ch,cw=#rows,0
for _,r in ipairs(rows) do cw=math.max(cw,#r) end
pix=blank(cw,ch)
for y,r in ipairs(rows) do for x=1,#r do pix[y][x]=R[r:sub(x,x)] or colors.white end end
end
local function dot(px,py,c)
for yy=py,py+sz-1 do for xx=px,px+sz-1 do if pix[yy] and pix[yy][xx] then pix[yy][xx]=c end end end
end
local function flood(px,py,c)
if not (pix[py] and pix[py][px]) then return end
local t=pix[py][px]
if t==c then return end
local st={{px,py}}
while #st>0 do
local p=table.remove(st)
local x,y=p[1],p[2]
if pix[y] and pix[y][x]==t then
pix[y][x]=c
st[#st+1]={x+1,y} st[#st+1]={x-1,y} st[#st+1]={x,y+1} st[#st+1]={x,y-1}
end
end
end
local function line(x0,y0,x1,y1,c)
local dx,dy=math.abs(x1-x0),math.abs(y1-y0)
local sx=x0<x1 and 1 or -1
local sy=y0<y1 and 1 or -1
local err=dx-dy
while true do
dot(x0,y0,c)
if x0==x1 and y0==y1 then break end
local e2=2*err
if e2>-dy then err=err-dy x0=x0+sx end
if e2<dx then err=err+dx y0=y0+sy end
end
end
local function rect(x0,y0,x1,y1,c)
line(x0,y0,x1,y0,c) line(x0,y1,x1,y1,c) line(x0,y0,x0,y1,c) line(x1,y0,x1,y1,c)
end
local function shape(c)
if tool=="line" then line(anchor[1],anchor[2],curx,cury,c) else rect(anchor[1],anchor[2],curx,cury,c) end
anchor=nil
end
local function resize()
local s=ask("New size COLSxROWS:")
local w,h=s:match("^(%d+)%s*x%s*(%d+)$")
if not w then return end
w,h=tonumber(w),tonumber(h)
snap()
local n=blank(w,h)
for y=1,math.min(h,ch) do for x=1,math.min(w,cw) do n[y][x]=pix[y][x] end end
pix,cw,ch=n,w,h
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.lightGray) term.clear()
local function row(y,list)
term.setBackgroundColor(colors.white) term.setCursorPos(1,y) term.clearLine()
local x=1
for _,it in ipairs(list) do
local on=it[3]
term.setBackgroundColor(on and colors.lightBlue or colors.white) term.setTextColor(colors.black)
term.setCursorPos(x,y) term.write(" "..it[1].." ")
btns[#btns+1]={x,y,#it[1]+2,it[2]} x=x+#it[1]+2
end
end
row(1,{{"Pen",function() tool="pen" anchor=nil end,tool=="pen"},{"Era",function() tool="eraser" anchor=nil end,tool=="eraser"},
{"Fill",function() tool="fill" anchor=nil end,tool=="fill"},{"Line",function() tool="line" anchor=nil end,tool=="line"},
{"Rect",function() tool="rect" anchor=nil end,tool=="rect"},{"Undo",undo},{"S"..sz,function() sz=sz%3+1 end}})
row(2,{{"Clear",function() snap() pix=blank(cw,ch) end},{"Size",resize},
{"Save",function() local p=ask("Save as (.nfp):") if p~="" then save(p) end end},
{"Open",function() local p=ask("Open:") if p~="" then loadImg(p) end end}})
do
local t,f,bgs={},{},{}
local lightIdx={[0]=1,[3]=1,[4]=1,[5]=1,[6]=1,[8]=1,[9]=1}
for i=0,15 do
t[#t+1]=(2^i==col) and "[*]" or "   "
f[#f+1]=string.rep(lightIdx[i] and "f" or "0",3)
bgs[#bgs+1]=string.rep(B[2^i],3)
end
term.setCursorPos(2,3) term.blit(table.concat(t),table.concat(f),table.concat(bgs))
end
for y=1,ch do
if y+3<=H-1 then
local n=math.min(cw,W)
local bgs={}
for x=1,n do bgs[x]=B[pix[y][x]] end
term.setCursorPos(1,y+3)
term.blit(string.rep(" ",n),string.rep("0",n),table.concat(bgs))
end
end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
term.setCursorPos(1,H) term.clearLine()
term.write(" "..mx..","..my.."   "..cw.."x"..ch.."   "..tool..((anchor and " - tap the end point") or ""))
end
local function onCanvas(btn,x,y,kind)
local px,py=x,y-3
mx,my=px,py
local c=(btn==2 or tool=="eraser") and colors.white or col
if kind=="click" then
if tool=="fill" then snap() flood(px,py,c)
elseif tool=="line" or tool=="rect" then
curx,cury=px,py
if not anchor then anchor={px,py} else snap() shape(c) end
else snap() dot(px,py,c) lastx,lasty=px,py end
elseif kind=="drag" then
if tool=="pen" or tool=="eraser" then
if lastx then line(lastx,lasty,px,py,c) else dot(px,py,c) end
lastx,lasty=px,py
elseif anchor then curx,cury=px,py end
else
if anchor and (tool=="line" or tool=="rect") and (px~=anchor[1] or py~=anchor[2]) then curx,cury=px,py snap() shape(c) end
lastx,lasty=nil,nil
end
end
if args[1] then loadImg(args[1]) end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
if c<=2 then
for _,bt in ipairs(btns) do if c==bt[2] and b>=bt[1] and b<bt[1]+bt[3] then bt[4]() break end end
elseif c==3 then
local i=math.floor((b-2)/3)
if i>=0 and i<=15 then col=2^i end
elseif c>3 and c<H then onCanvas(a,b,c,"click") end
elseif e=="mouse_drag" and c>3 then onCanvas(a,b,c,"drag")
elseif e=="mouse_up" then onCanvas(a,b,c,"up")
elseif e=="key" and a==keys.z then undo() end
end
