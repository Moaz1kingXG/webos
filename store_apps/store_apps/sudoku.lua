local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local t0=os.clock()
local sol,grid,given
local sel={1,1}
local level=2
local LEV={{"Easy",38},{"Medium",31},{"Hard",25}}
local msg=""
local hits={}
local function shuffle(t) for i=#t,2,-1 do local j=math.random(i) t[i],t[j]=t[j],t[i] end return t end
local function order()
local b=shuffle({1,2,3}) local o={}
for _,bi in ipairs(b) do local rr=shuffle({1,2,3}) for _,ri in ipairs(rr) do o[#o+1]=(bi-1)*3+ri end end
return o
end
local function gen()
local perm={} for i=1,9 do perm[i]=i end shuffle(perm)
local ro,co=order(),order()
sol={} grid={} given={}
for r=1,9 do sol[r]={} grid[r]={} given[r]={}
for c=1,9 do
local base=((ro[r]-1)*3+math.floor((ro[r]-1)/3)+(co[c]-1))%9+1
sol[r][c]=perm[base] grid[r][c]=sol[r][c] given[r][c]=true
end
end
local cells={} for r=1,9 do for c=1,9 do cells[#cells+1]={r,c} end end
shuffle(cells)
local keep=81
for _,p in ipairs(cells) do
if keep<=LEV[level][2] then break end
grid[p[1]][p[2]]=0 given[p[1]][p[2]]=false keep=keep-1
end
sel={1,1} msg="" t0=os.clock()
end
local function conflict(r,c)
local v=grid[r][c] if v==0 then return false end
for i=1,9 do
if i~=c and grid[r][i]==v then return true end
if i~=r and grid[i][c]==v then return true end
end
local br,bc=math.floor((r-1)/3)*3,math.floor((c-1)/3)*3
for i=1,3 do for j=1,3 do
local rr,cc=br+i,bc+j
if (rr~=r or cc~=c) and grid[rr][cc]==v then return true end
end end
return false
end
local function solved()
for r=1,9 do for c=1,9 do if grid[r][c]==0 or conflict(r,c) then return false end end end
return true
end
local function put(v)
local r,c=sel[1],sel[2]
if given[r][c] then msg="That one is fixed" return end
grid[r][c]=v msg=""
if solved() then msg="Solved!" HS.set("sudoku"..level,math.floor(os.clock()-t0),true) end
end
local function hint()
local r,c=sel[1],sel[2]
if not given[r][c] then grid[r][c]=sol[r][c] if solved() then msg="Solved!" HS.set("sudoku"..level,math.floor(os.clock()-t0),true) end end
end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Sudoku  "..LEV[level][1]..(HS.get("sudoku"..level)>0 and ("  best "..HS.get("sudoku"..level).."s") or ""))
local cw=math.max(2,math.min(4,math.floor((W-1)/9)))
local ch=(H>=26) and 2 or 1
local x0=math.floor((W-cw*9)/2)+1
local y0=3
for r=1,9 do for c=1,9 do
local boxShade=((math.floor((r-1)/3)+math.floor((c-1)/3))%2==0)
local bg=boxShade and colors.lightGray or colors.white
if sel[1]==r and sel[2]==c then bg=colors.cyan end
local v=grid[r][c]
local fg=given[r][c] and colors.black or colors.blue
if conflict(r,c) then fg=colors.red end
local s=(v>0) and tostring(v) or " "
for k=0,ch-1 do
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(x0+(c-1)*cw,y0+(r-1)*ch+k)
term.write(k==0 and (string.rep(" ",math.floor((cw-1)/2))..s..string.rep(" ",cw-1-math.floor((cw-1)/2))) or string.rep(" ",cw))
end
hits[#hits+1]={x0+(c-1)*cw,y0+(r-1)*ch,x0+c*cw-1,y0+r*ch-1,function() sel={r,c} end}
end end
local py=y0+9*ch+1
local px=math.floor((W-10*(cw+1)+1)/2)+1
px=math.max(1,px)
for v=1,9 do
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(px+(v-1)*(cw+1),py) term.write(string.rep(" ",math.floor((cw-1)/2))..v..string.rep(" ",cw-1-math.floor((cw-1)/2)))
hits[#hits+1]={px+(v-1)*(cw+1),py,px+(v-1)*(cw+1)+cw-1,py,function() put(v) end}
end
term.setBackgroundColor(colors.red) term.setTextColor(colors.white)
term.setCursorPos(px+9*(cw+1),py) term.write(" x")
hits[#hits+1]={px+9*(cw+1),py,px+9*(cw+1)+1,py,function() put(0) end}
local by=py+2
local x=1
x=btn(x,by,"New",function() gen() end,colors.green,colors.white)
x=btn(x,by,LEV[level][1],function() level=level%#LEV+1 gen() end)
x=btn(x,by,"Hint",hint)
term.setBackgroundColor(colors.white) term.setTextColor(msg=="Solved!" and colors.green or colors.red)
term.setCursorPos(2,by+2) term.write(msg:sub(1,W-2))
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
gen()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="char" then
if a:match("[1-9]") then put(tonumber(a)) elseif a=="0" then put(0)
elseif a:lower()=="h" then hint() elseif a:lower()=="n" then gen() end
elseif e=="key" then
if a==keys.left then sel[2]=math.max(1,sel[2]-1) elseif a==keys.right then sel[2]=math.min(9,sel[2]+1)
elseif a==keys.up then sel[1]=math.max(1,sel[1]-1) elseif a==keys.down then sel[1]=math.min(9,sel[1]+1)
elseif a==keys.backspace or a==keys.delete then put(0) end
end
end
