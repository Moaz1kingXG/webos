local W,H=term.getSize()
local len,opts,pw=14,{lower=true,upper=true,digits=true,symbols=false},""
local SETS={lower="abcdefghijklmnopqrstuvwxyz",upper="ABCDEFGHIJKLMNOPQRSTUVWXYZ",digits="0123456789",symbols="!@#$%^&*-_=+?"}
local hits={}
local function gen()
local pool=""
for k,v in pairs(opts) do if v then pool=pool..SETS[k] end end
if pool=="" then pw="Pick at least one" return end
local out={}
for i=1,len do local r=math.random(#pool) out[i]=pool:sub(r,r) end
pw=table.concat(out)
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
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Password Generator")
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(2,3) term.write((" "..pw..string.rep(" ",W)):sub(1,W-2))
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,5) term.write("Length: "..len)
local x=btn(14,5,"-",function() len=math.max(4,len-1) end)
btn(x,5,"+",function() len=math.min(W-4>=32 and 32 or W-4,len+1) end)
local y=7
for _,k in ipairs({"lower","upper","digits","symbols"}) do
btn(2,y,(opts[k] and "[x] " or "[ ] ")..({lower="a-z",upper="A-Z",digits="0-9",symbols="!@#$"})[k],function() opts[k]=not opts[k] end,opts[k] and colors.lightBlue or colors.lightGray)
y=y+1
end
btn(2,y+1,"Generate",gen,colors.green,colors.white)
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
gen()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="key" and a==keys.enter then gen() end
end
