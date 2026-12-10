local W,H=term.getSize()
local expr,result,deg,hist="","",true,{}
local hits={}
local function env()
local k=deg and (math.pi/180) or 1
return {
sin=function(x) return math.sin(x*k) end, cos=function(x) return math.cos(x*k) end, tan=function(x) return math.tan(x*k) end,
asin=function(x) return math.asin(x)/k end, acos=function(x) return math.acos(x)/k end, atan=function(x) return math.atan(x)/k end,
sqrt=math.sqrt, ln=math.log, log=function(x) return math.log(x)/math.log(10) end, abs=math.abs, floor=math.floor, ceil=math.ceil,
pi=math.pi, e=math.exp(1)}
end
local function eval()
if expr=="" then return end
local src=expr:gsub("%^","^")
local f,err=load("return "..src,"calc","t",env())
if not f then result="syntax error" return end
local ok,v=pcall(f)
if ok and type(v)=="number" then
result=(v==math.floor(v) and math.abs(v)<1e15) and string.format("%d",v) or string.format("%.10g",v)
table.insert(hist,1,expr.." = "..result) if #hist>20 then hist[#hist]=nil end
expr=result
else result="error" end
end
local function add(s) expr=expr..s end
local ROWS={
{"sin(","cos(","tan(","(",")"},
{"asin(","acos(","atan(","sqrt(","^"},
{"ln(","log(","pi","e","C"},
{"7","8","9","/","<"},
{"4","5","6","*","-"},
{"1","2","3","+","."},
{"0","00","Deg","Ans","="},
}
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Calculator  "..(deg and "DEG" or "RAD"))
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(2,3) term.write((" "..expr:sub(-(W-5)).."_"..string.rep(" ",W)):sub(1,W-2))
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,4) term.write(("= "..result..string.rep(" ",W)):sub(1,W-2))
local bw=math.max(4,math.min(8,math.floor((W-2)/5)))
local ph=H>=20 and 2 or 1
local y=6
for _,row in ipairs(ROWS) do
for i,k in ipairs(row) do
local x=2+(i-1)*bw
local op=k:match("^[%d%.]+$")
local bg=(k=="=") and colors.green or ((op) and colors.white or colors.lightGray)
if k=="C" then bg=colors.red end
term.setBackgroundColor(bg) term.setTextColor((k=="=" or k=="C") and colors.white or colors.black)
local label=(k=="Deg") and (deg and "Deg" or "Rad") or k
for r=0,ph-1 do
term.setCursorPos(x,y+r) term.write(string.rep(" ",bw-1))
end
term.setCursorPos(x+math.floor((bw-1-#label)/2),y) term.write(label)
hits[#hits+1]={x,y,x+bw-2,y+ph-1,function()
if k=="C" then expr="" result=""
elseif k=="<" then expr=expr:sub(1,-2)
elseif k=="=" then eval()
elseif k=="Deg" then deg=not deg
elseif k=="Ans" then add(result~="" and result or "")
else add(k) end
end}
end
y=y+ph+(H>=26 and 1 or 0)
end
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="char" then
if a:match("[%d%+%-%*/%^%(%)%.%a]") then add(a) end
elseif e=="key" then
if a==keys.enter then eval() elseif a==keys.backspace then expr=expr:sub(1,-2) elseif a==keys.delete then expr="" result="" end
end
end
