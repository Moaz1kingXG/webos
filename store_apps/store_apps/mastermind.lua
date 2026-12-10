local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local PAL={colors.red,colors.orange,colors.yellow,colors.green,colors.blue,colors.purple}
local code,guesses,cur,state
local hits={}
local function new()
code={} for i=1,4 do code[i]=math.random(#PAL) end
guesses={} cur={} state="play"
end
local function score(g)
local b,w=0,0
local cc,gc={},{}
for i=1,4 do
if g[i]==code[i] then b=b+1 else cc[code[i]]=(cc[code[i]] or 0)+1 gc[g[i]]=(gc[g[i]] or 0)+1 end
end
for k,v in pairs(gc) do w=w+math.min(v,cc[k] or 0) end
return b,w
end
local function check()
if #cur<4 or state~="play" then return end
local g={cur[1],cur[2],cur[3],cur[4]}
local b,w=score(g)
guesses[#guesses+1]={g,b,w}
cur={}
if b==4 then state="won" HS.set("mastermind",#guesses,true) elseif #guesses>=10 then state="lost" end
end
local function add(i) if state=="play" and #cur<4 then cur[#cur+1]=i end end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Mastermind  try "..math.min(10,#guesses+(state=="play" and 1 or 0)).."/10")
local gap=(H>=26) and 1 or 0
local rowsMax=math.max(4,math.min(10,H-9))
local first=math.max(1,#guesses-rowsMax+2)
local y=3
local function row(g,b,w,active)
for i=1,4 do
term.setBackgroundColor((g and g[i]) and PAL[g[i]] or colors.lightGray)
term.setCursorPos(2+(i-1)*4,y) term.write("   ")
end
if b then
local pegs={} for i=1,b do pegs[#pegs+1]=colors.black end for i=1,w do pegs[#pegs+1]=colors.gray end
for i=1,4 do
term.setBackgroundColor(pegs[i] or colors.white) term.setCursorPos(19+(i-1)*2,y) term.write(" ")
end
end
end
for i=first,#guesses do row(guesses[i][1],guesses[i][2],guesses[i][3]) y=y+1+gap end
if state=="play" then row(cur,nil,nil,true) y=y+1+gap end
y=y+1
term.setBackgroundColor(colors.white) term.setTextColor(state=="won" and colors.green or colors.red)
term.setCursorPos(2,y)
if state=="won" then term.write("Cracked it! best "..HS.get("mastermind").." tries") elseif state=="lost" then
term.write("Code: ") for i=1,4 do term.setBackgroundColor(PAL[code[i]]) term.write("  ") term.setBackgroundColor(colors.white) term.write(" ") end
end
local py=H-2
for i,c in ipairs(PAL) do
term.setBackgroundColor(c) term.setCursorPos(2+(i-1)*4,py) term.write("   ")
hits[#hits+1]={2+(i-1)*4,py,4+(i-1)*4,py,function() add(i) end}
end
local x=1
x=btn(x,H,"Check",check,colors.green,colors.white)
x=btn(x,H,"Del",function() cur[#cur]=nil end)
x=btn(x,H,"New",new)
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
new()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="char" then
local n=tonumber(a) if n and n>=1 and n<=6 then add(n) end
elseif e=="key" then
if a==keys.enter then check() elseif a==keys.backspace then cur[#cur]=nil end
end
end
