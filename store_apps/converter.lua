local W,H=term.getSize()
local cats={
{"Length",{{"m",1},{"km",1000},{"cm",0.01},{"mm",0.001},{"mi",1609.344},{"ft",0.3048},{"in",0.0254}}},
{"Weight",{{"kg",1},{"g",0.001},{"mg",1e-6},{"lb",0.45359237},{"oz",0.028349523}}},
{"Speed",{{"m/s",1},{"km/h",1/3.6},{"mph",0.44704},{"knot",0.514444}}},
{"Temp",{{"C"},{"F"},{"K"}}}}
local cat,from,to,val=1,1,2,""
local btns={}
local function convert()
local v=tonumber(val)
if not v then return "" end
local u=cats[cat][2]
local r
if cats[cat][1]=="Temp" then
local f,t=u[from][1],u[to][1]
local c=(f=="C" and v) or (f=="F" and (v-32)*5/9) or (v-273.15)
r=(t=="C" and c) or (t=="F" and c*9/5+32) or (c+273.15)
else r=v*u[from][2]/u[to][2] end
return string.format("%.6g",r)
end
local function button(x,y,w,h,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.gray) term.setTextColor(fg or colors.white)
for r=0,h-1 do term.setCursorPos(x,y+r) term.write(string.rep(" ",w)) end
term.setCursorPos(x+math.floor((w-#label)/2),y+math.floor((h-1)/2)) term.write(label)
btns[#btns+1]={x,y,w,h,fn}
end
local function press(k)
if k=="<" then val=val:sub(1,-2)
elseif k=="C" then val=""
elseif k=="." then if not val:find(".",1,true) then val=val.."." end
elseif k=="-" then if val:sub(1,1)=="-" then val=val:sub(2) else val="-"..val end
else val=val..k end
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
local x=2
for i,c in ipairs(cats) do
button(x,1,#c[1]+2,1,c[1],function() cat=i from=1 to=2 end,cat==i and colors.blue or colors.gray)
x=x+#c[1]+3
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,3) term.write("From") term.setCursorPos(12,3) term.write("To")
for i,u in ipairs(cats[cat][2]) do
button(2,3+i,8,1,u[1],function() from=i end,from==i and colors.blue or colors.gray)
button(12,3+i,8,1,u[1],function() to=i end,to==i and colors.purple or colors.gray)
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(2,13) term.write((val=="" and "0" or val).." "..cats[cat][2][from][1])
term.setTextColor(colors.lime) term.setCursorPos(2,14) term.write("= "..convert().." "..cats[cat][2][to][1])
local keysL={"7","8","9","4","5","6","1","2","3","-","0","."}
for i,k in ipairs(keysL) do
button(26+((i-1)%3)*7,3+math.floor((i-1)/3)*3,6,2,k,function() press(k) end)
end
button(26,15,6,1,"C",function() press("C") end,colors.red)
button(33,15,6,1,"<",function() press("<") end)
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,bt in ipairs(btns) do
if b>=bt[1] and b<bt[1]+bt[3] and c>=bt[2] and c<bt[2]+bt[4] then bt[5]() break end
end
elseif e=="char" then if a:match("[%d%.%-]") then press(a) end
elseif e=="key" and a==keys.backspace then press("<") end
end
