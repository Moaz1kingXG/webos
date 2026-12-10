local W,H=term.getSize()
local SU={"S","H","D","C"}
local RK={"A","2","3","4","5","6","7","8","9","10","J","Q","K"}
local function red(c) return c.s==2 or c.s==3 end
local function shuffle(t) for i=#t,2,-1 do local j=math.random(i) t[i],t[j]=t[j],t[i] end return t end
local function take(p,i)
local l={}
for k=i,#p.cards do l[#l+1]=p.cards[k] end
for k=#p.cards,i,-1 do p.cards[k]=nil end
return l
end
local function put(p,l) for _,c in ipairs(l) do p.cards[#p.cards+1]=c end end
local function top(p) return p.cards[#p.cards] end
local function seqOK(p,i,same)
if i<1 or i>#p.cards then return false end
for k=i,#p.cards do
local c,n=p.cards[k],p.cards[k+1]
if not c.up then return false end
if n then
local ok=n.r==c.r-1 and ((same and n.s==c.s) or (not same and red(n)~=red(c)))
if not ok then return false end
end
end
return true
end
local function fitsF(p,c) local t=top(p) if not t then return c.r==1 end return t.s==c.s and c.r==t.r+1 end
local function fitsT(p,c) local t=top(p) return (not t and c.r==13) or (t~=nil and t.up and t.r==c.r+1 and red(t)~=red(c)) end
local function newDeck()
local d={}
for s=1,4 do for r=1,13 do d[#d+1]={r=r,s=s,up=false} end end
return shuffle(d)
end
local KIND="spider"
local function newGame(ns)
ns=ns or 1
local g={piles={},done=0}
local function np(t,c) local p={t=t,c=c,cards={}} g.piles[#g.piles+1]=p return p end
local d={}
for k=1,8 do for r=1,13 do d[#d+1]={r=r,s=(k-1)%ns+1,up=false} end end
shuffle(d)
local stock=np("stock",1)
for c=1,10 do
local p=np("tab",c)
local n=(c<=4) and 6 or 5
for k=1,n do local x=table.remove(d) x.up=(k==n) p.cards[k]=x end
end
stock.cards=d
function g.after()
for _,p in ipairs(g.piles) do
if p.t=="tab" then
while #p.cards>=13 do
local s,ok=p.cards[#p.cards].s,true
for k=0,12 do
local c=p.cards[#p.cards-k]
if not (c.up and c.r==k+1 and c.s==s) then ok=false break end
end
if not ok then break end
take(p,#p.cards-12) g.done=g.done+1
end
end
end
end
function g.pick(p,i) return p.t=="tab" and seqOK(p,i,true) end
function g.drop(sp,i,dp)
if sp==dp or dp.t~="tab" then return false end
local t=top(dp)
return t==nil or t.r==sp.cards[i].r+1
end
function g.stockClick()
if #stock.cards<10 then return end
for _,p in ipairs(g.piles) do
if p.t=="tab" then local c=table.remove(stock.cards) c.up=true p.cards[#p.cards+1]=c end
end
end
function g.status() return "Done "..g.done.."/8" end
function g.won() return g.done==8 end
return g
end
math.randomseed(os.clock()*1000+os.day())
local ns=1
local g=newGame(ns)
local sel,moves,running=nil,0,true
local btns={}
local FELT=colors.green
local function px(p) return 2+5*(p.c-1) end
local function cardStr(c)
if not c.up then return "####" end
local s=" "..RK[c.r]..SU[c.s]
return s..string.rep(" ",4-#s)
end
local function cwr(x,y,c,hl)
term.setCursorPos(x,y)
if hl then term.setBackgroundColor(colors.yellow) term.setTextColor(colors.black)
elseif c.up then term.setBackgroundColor(colors.white) term.setTextColor(red(c) and colors.red or colors.black)
else term.setBackgroundColor(colors.blue) term.setTextColor(colors.lightBlue) end
term.write(cardStr(c))
end
local function off(p) return math.max(0,#p.cards-(H-3)) end
local function domove(sp,si,dp)
put(dp,take(sp,si)) moves=moves+1
for _,q in ipairs(g.piles) do
if q.t=="tab" then local t=top(q) if t and not t.up then t.up=true end end
end
if g.after then g.after() end
end
local function click(p,i)
if p.t=="stock" then
g.stockClick() if g.after then g.after() end
sel=nil moves=moves+1 return
end
if sel then
local sp,si=sel.p,sel.i
sel=nil
if sp==p and si==i then
for _,f in ipairs(g.piles) do
if f.t=="found" and si==#sp.cards and g.drop(sp,si,f) then domove(sp,si,f) return end
end
return
end
if g.drop(sp,si,p) then domove(sp,si,p) return end
end
if i>=1 and g.pick(p,i) then sel={p=p,i=i} end
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(FELT) term.clear()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.clearLine()
local x=1
local function b(l,fn) term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.setCursorPos(x,1) term.write(" "..l.." ") btns[#btns+1]={x,#l+2,fn} x=x+#l+3 end
b("New",function() g=newGame(ns) sel,moves=nil,0 end)
if KIND=="spider" then
b("Suits "..ns,function() ns=(ns==1 and 2) or (ns==2 and 4) or 1 g=newGame(ns) sel,moves=nil,0 end)
end
b("X",function() running=false end)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.setCursorPos(x,1)
term.write("Moves "..moves..(g.status and ("  "..g.status()) or "")..(g.won() and "  YOU WIN!" or ""))
for _,p in ipairs(g.piles) do
local x0=px(p)
if p.t=="tab" then
local o=off(p)
if #p.cards==0 then term.setBackgroundColor(FELT) term.setTextColor(colors.lime) term.setCursorPos(x0,4) term.write("[  ]") end
for k=o+1,#p.cards do cwr(x0,4+k-o-1,p.cards[k],sel and sel.p==p and k>=sel.i) end
else
local c=top(p)
if p.t=="stock" then
term.setCursorPos(x0,2)
if c then term.setBackgroundColor(colors.blue) term.setTextColor(colors.lightBlue) term.write("####")
else term.setBackgroundColor(FELT) term.setTextColor(colors.lime) term.write("[ o]") end
elseif c then cwr(x0,2,c,sel and sel.p==p)
else term.setBackgroundColor(FELT) term.setTextColor(colors.lime) term.setCursorPos(x0,2) term.write("[  ]") end
end
end
end
while running do
draw()
local e,a,mx,my=os.pullEvent()
if e=="mouse_click" then
if my==1 then
for _,bt in ipairs(btns) do if mx>=bt[1] and mx<bt[1]+bt[2] then bt[3]() break end end
else
for _,p in ipairs(g.piles) do
local x=px(p)
if mx>=x and mx<x+4 then
if p.t=="tab" then
if my>=4 then click(p,math.min(#p.cards,my-3+off(p))) break end
elseif my==2 then click(p,#p.cards) break end
end
end
end
end
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear() term.setCursorPos(1,1)
