local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local N=5
local grid,moves,won
local cxp,cyp=1,1
local cells={}
local function press(x,y)
for _,d in ipairs({{0,0},{1,0},{-1,0},{0,1},{0,-1}}) do
local a,b=x+d[1],y+d[2]
if a>=1 and a<=N and b>=1 and b<=N then grid[b][a]=not grid[b][a] end
end
end
local function solved()
for y=1,N do for x=1,N do if grid[y][x] then return false end end end
return true
end
local function new()
grid={}
for y=1,N do grid[y]={} for x=1,N do grid[y][x]=false end end
for _=1,N*N+3 do press(math.random(N),math.random(N)) end
if solved() then press(math.random(N),math.random(N)) end
moves,won=0,false
cxp,cyp=1,1
end
local function play(x,y)
if won then return end
press(x,y) moves=moves+1
if solved() then won=true HS.set("lightsout"..N,moves,true) end
end
local btns={}
local function button(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") btns[#btns+1]={x,y,#label+2,fn}
return x+#label+3
end
local function draw()
W,H=term.getSize() btns={} cells={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Lights Out   Moves: "..moves)
local cw=math.max(3,math.min(6,math.floor((W-2)/N)))
local ch=(H>=N*2+6) and 2 or 1
local x0=math.floor((W-cw*N)/2)+1
local y0=3
for y=1,N do
for x=1,N do
local on=grid[y][x]
local px,py=x0+(x-1)*cw,y0+(y-1)*ch
term.setBackgroundColor(on and colors.yellow or colors.gray)
term.setTextColor(on and colors.black or colors.white)
for r=0,ch-1 do
term.setCursorPos(px,py+r)
local s=string.rep(" ",cw-1)
if r==0 and x==cxp and y==cyp then s="o"..string.rep(" ",cw-2) end
term.write(s)
end
term.setBackgroundColor(colors.white) term.write(" ")
cells[#cells+1]={px,py,cw-1,ch,x,y}
end
end
local by=y0+N*ch+1
local bx=button(math.max(2,math.floor((W-20)/2)+1),by,"New",new)
button(bx,by,N.."x"..N,function() N=(N>=7) and 3 or N+1 if N*3>W-2 then N=3 end new() end)
local m=won and ("Solved in "..moves.." moves! (best "..HS.get("lightsout"..N)..")") or "Turn every light off"
term.setBackgroundColor(colors.white) term.setTextColor(won and colors.green or colors.gray)
term.setCursorPos(math.max(1,math.floor((W-#m)/2)+1),by+2) term.write(m:sub(1,W))
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
new()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local hit=false
for _,h in ipairs(btns) do
if c==h[2] and b>=h[1] and b<h[1]+h[3] then h[4]() hit=true break end
end
if not hit then
for _,k in ipairs(cells) do
if b>=k[1] and b<k[1]+k[3] and c>=k[2] and c<k[2]+k[4] then cxp,cyp=k[5],k[6] play(k[5],k[6]) break end
end
end
elseif e=="key" then
if a==keys.left then cxp=math.max(1,cxp-1) elseif a==keys.right then cxp=math.min(N,cxp+1)
elseif a==keys.up then cyp=math.max(1,cyp-1) elseif a==keys.down then cyp=math.min(N,cyp+1)
elseif a==keys.space or a==keys.enter then play(cxp,cyp) end
elseif e=="char" and a:lower()=="n" then new()
end
end
