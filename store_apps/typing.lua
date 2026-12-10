local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local WORDS={}
for w in ([[the of and to in is you that it he was for on are as with his they at be this from have or by one had not but what all were when we there can an your which their said if do will each about how up out them then she many some so these would other into has more her two like him see time could no make than first been its who now people my made over did down only way find use may water long little very after words called just where most know get through back much before go good new write our used me man too any day same right look think also around another came come work three word must because does part even place well such here take why help put different away again off went old number great tell men say small every found still between name should home big give air line set own under read last never us left end along while might next sound below saw something thought both few those always looked show large often together asked house don't world going want school important until form food keep children feet land side without boy once animal life enough took sometimes four head above kind began almost live page got earth need far hand high year mother light country father let night picture being study second soon story since white ever paper hard near sentence better best across during today however sure knew try told young sun thing whole hear example heard several change answer room sea against top turned learn point city play toward five using himself usually]])
:gmatch("%S+") do WORDS[#WORDS+1]=w end
local cur,typed,words,done,correct,wrong,t0,state,tleft,best
local function pick() return WORDS[math.random(#WORDS)] end
local function start()
words={} for i=1,60 do words[i]=pick() end
cur=1 typed="" correct=0 wrong=0 state="ready" tleft=30 t0=nil
end
local function submit()
if typed=="" then return end
if typed==words[cur] then correct=correct+#typed+1 else wrong=wrong+1 end
cur=cur+1 typed=""
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Typing Test  "..math.max(0,math.ceil(tleft)).."s")
local y=3
local line,x="",2
local shown=0
term.setBackgroundColor(colors.white)
local idx=cur
while y<=5 and idx<=#words do
local w=words[idx]
if x+#w>W-1 then y=y+1 x=2 if y>5 then break end end
term.setCursorPos(x,y)
term.setTextColor(idx==cur and colors.blue or colors.gray)
term.write(w)
x=x+#w+1 idx=idx+1
end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(2,8) term.write((" "..typed.."_"..string.rep(" ",W)):sub(1,W-2))
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,10)
if state=="ready" then term.write("Start typing to begin")
elseif state=="play" then term.write("Words: "..(cur-1).."  Errors: "..wrong)
else
local wpm=math.floor(correct/5/(30/60))
local acc=(cur-1>0) and math.floor((cur-1-wrong)/(cur-1)*100) or 0
term.setTextColor(colors.green) term.setCursorPos(2,10) term.write("Speed: "..wpm.." WPM")
term.setCursorPos(2,11) term.write("Accuracy: "..acc.."%")
term.setCursorPos(2,12) term.write("Best: "..HS.get("typing").." WPM")
term.setTextColor(colors.gray) term.setCursorPos(2,13) term.write("Press Enter or tap to retry")
end
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
start()
local tick=os.startTimer(0.2)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.2)
if state=="play" then
tleft=30-(os.clock()-t0)
if tleft<=0 then tleft=0 state="done" HS.set("typing",math.floor(correct/5/(30/60))) end
end
elseif e=="char" and state~="done" then
if a==" " then submit()
else
if state=="ready" then state="play" t0=os.clock() end
if #typed<20 then typed=typed..a end
end
elseif e=="key" then
if state=="done" then if a==keys.enter then start() end
elseif a==keys.backspace then typed=typed:sub(1,-2)
elseif a==keys.enter then submit() end
elseif e=="mouse_click" and state=="done" then start()
end
end
