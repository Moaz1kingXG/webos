local W,H=term.getSize()
local SAVE="/.budget"
local list={}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then list=o end end
local function save() local f=fs.open(SAVE,"w") f.write(textutils.serialize(list)) f.close() end
local hits={}
local scroll=0
local function ask(p)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write(p.." ") return read()
end
local function add(sign)
local amt=tonumber(ask(sign>0 and "Income amount:" or "Expense amount:"))
if not amt or amt<=0 then return end
local note=ask("Note:") or ""
table.insert(list,1,{amt=amt*sign,note=note:sub(1,20),day=os.day and os.day() or 0})
save()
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
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Budget")
local inc,exp=0,0
for _,e in ipairs(list) do if e.amt>0 then inc=inc+e.amt else exp=exp-e.amt end end
local bal=inc-exp
term.setBackgroundColor(colors.white) term.setTextColor(bal>=0 and colors.green or colors.red)
term.setCursorPos(2,3) term.write(("Balance: "..string.format("%.2f",bal)):sub(1,W-2))
term.setTextColor(colors.gray) term.setCursorPos(2,4) term.write(("In "..string.format("%.0f",inc).."  Out "..string.format("%.0f",exp)):sub(1,W-2))
for i=1,H-8 do
local e=list[i+scroll]
if not e then break end
local y=5+i
term.setBackgroundColor(colors.white) term.setTextColor(e.amt>0 and colors.green or colors.red)
term.setCursorPos(2,y) term.write(string.format("%+.2f",e.amt))
term.setTextColor(colors.black) term.setCursorPos(11,y) term.write(("d"..e.day.." "..e.note):sub(1,W-14))
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.red) term.setCursorPos(W-1,y) term.write("x")
hits[#hits+1]={W-1,y,W-1,y,function() table.remove(list,i+scroll) save() end}
end
local x=1
x=btn(x,H,"+Income",function() add(1) end,colors.green,colors.white)
x=btn(x,H,"+Expense",function() add(-1) end,colors.red,colors.white)
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="mouse_scroll" then scroll=math.max(0,math.min(math.max(0,#list-1),scroll+a)) end
end
