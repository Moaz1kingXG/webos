local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local LV={
{"####","# .#","#  ###","#*@  #","#  $ #","#  ###","####"},
{"######","#    #","# #@ #","# $* #","# .* #","#    #","######"},
{"  ####","###  ####","#     $ #","# #  #$ #","# . .#@ #","#########"},
{"########","#      #","# .**$@#","#      #","#####  #","    ####"},
{" #######"," #     #"," # .$. #","## $@$ ##","#  .$.  #","#       #","#########"},
}
local lvl=1
local map,px,py,moves,hist,won
local function load(n)
lvl=n
map={} hist={} moves=0 won=false
for y,row in ipairs(LV[n]) do
map[y]={}
for x=1,#row do
local ch=row:sub(x,x)
if ch=="@" then px,py=x,y ch=" " elseif ch=="+" then px,py=x,y ch="." end
map[y][x]=ch
end
end
end
local function checkWin()
for y,row in pairs(map) do for x,ch in pairs(row) do if ch=="$" then return false end end end
return true
end
local function snapshot()
local m={} for y,row in pairs(map) do m[y]={} for x,c in pairs(row) do m[y][x]=c end end
return {m=m,px=px,py=py,moves=moves}
end
local function at(x,y) return map[y] and map[y][x] or "#" end
local function move(dx,dy)
if won then return end
local nx,ny=px+dx,py+dy
local c=at(nx,ny)
if c=="#" or c=="" then return end
if c=="$" or c=="*" then
local bx,by=nx+dx,ny+dy
local b=at(bx,by)
if b~=" " and b~="." then return end
hist[#hist+1]=snapshot()
map[ny][nx]=(c=="*") and "." or " "
map[by][bx]=(b==".") and "*" or "$"
else hist[#hist+1]=snapshot() end
px,py=nx,ny moves=moves+1
if checkWin() then won=true HS.set("sokoban"..lvl,moves,true) end
end
local function undo()
local s=table.remove(hist)
if s then map=s.m px=s.px py=s.py moves=s.moves won=false end
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Sokoban  L"..lvl.."/"..#LV.."  moves "..moves.."  best "..(HS.get("sokoban"..lvl)>0 and HS.get("sokoban"..lvl) or "-"))
local mw=0 for _,row in ipairs(LV[lvl]) do mw=math.max(mw,#row) end
local x0=math.floor((W-mw*2)/2)+1
for y,row in pairs(map) do for x=1,mw do
local c=row[x]
if c and c~="" then
local bg=colors.white
if c=="#" then bg=colors.gray elseif c=="$" then bg=colors.orange elseif c=="*" then bg=colors.green elseif c=="." then bg=colors.lightBlue end
term.setBackgroundColor(bg) term.setCursorPos(x0+(x-1)*2,2+y) term.write("  ")
end
end end
term.setBackgroundColor(colors.red) term.setCursorPos(x0+(px-1)*2,2+py) term.write("()")
term.setBackgroundColor(colors.white) term.setTextColor(won and colors.green or colors.gray)
term.setCursorPos(2,H-1) term.write(won and "Solved!  N = next level" or "U undo  R restart  N/P level")
end
load(1)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="key" then
if a==keys.left then move(-1,0) elseif a==keys.right then move(1,0) elseif a==keys.up then move(0,-1) elseif a==keys.down then move(0,1) end
elseif e=="char" then
local k=a:lower()
if k=="a" then move(-1,0) elseif k=="d" then move(1,0) elseif k=="w" then move(0,-1) elseif k=="s" then move(0,1)
elseif k=="u" then undo() elseif k=="r" then load(lvl)
elseif k=="n" then load(lvl%#LV+1) elseif k=="p" then load((lvl-2)%#LV+1) end
elseif e=="mouse_click" then
local dx,dy=b-(math.floor((W-2*#LV[lvl][1])/2)+1)-(px-1)*2,c-2-py
if won then load(lvl%#LV+1)
elseif math.abs(dx)/2>=math.abs(dy) then move(dx>0 and 1 or -1,0) else move(0,dy>0 and 1 or -1) end
end
end
