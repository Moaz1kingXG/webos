local W,H=term.getSize()
local path="/"
local rows={}
local hits={}
local free=fs.getFreeSpace("/")
local function size(p)
if fs.isDir(p) then
local t=0
local ok,l=pcall(fs.list,p)
if not ok then return 0 end
for _,n in ipairs(l) do t=t+size(fs.combine(p,n)) end
return t
end
return fs.getSize(p)
end
local function scan()
rows={}
local ok,l=pcall(fs.list,path)
if not ok then return end
for _,n in ipairs(l) do
local p=fs.combine(path,n)
if p~="rom" then rows[#rows+1]={name=n,path=p,dir=fs.isDir(p),size=size(p)} end
end
table.sort(rows,function(a,b) return a.size>b.size end)
end
local function fmt(n) if n>=1048576 then return string.format("%.1f MB",n/1048576) elseif n>=1024 then return string.format("%.1f KB",n/1024) end return n.." B" end
local scroll=0
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write(("Disk  "..path):sub(1,W-2))
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,2) term.write(("Free: "..fmt(free)):sub(1,W-2))
local y=3
if path~="/" then
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black) term.setCursorPos(2,y) term.write(" .. "..string.rep(" ",W-8))
hits[#hits+1]={2,y,W-1,y,function() path=fs.getDir(path) if path=="" then path="/" end scroll=0 scan() end}
y=y+1
end
local maxs=1 for _,r in ipairs(rows) do maxs=math.max(maxs,r.size) end
for i=1+scroll,#rows do
if y>H-1 then break end
local r=rows[i]
local bw=math.max(1,math.floor((W-4)*r.size/maxs))
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,y) term.write(((r.dir and "/" or "")..r.name.."  "..fmt(r.size)):sub(1,W-2))
term.setBackgroundColor(r.dir and colors.blue or colors.cyan) term.setCursorPos(2,y+1) term.write(string.rep(" ",bw))
if r.dir then hits[#hits+1]={2,y,W-1,y+1,function() path=r.path scroll=0 scan() end} end
y=y+2
end
end
scan()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="mouse_scroll" then scroll=math.max(0,math.min(math.max(0,#rows-1),scroll+a))
elseif e=="key" and a==keys.f5 then free=fs.getFreeSpace("/") scan() end
end
