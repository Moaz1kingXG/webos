local W,H=term.getSize()
local WORDS=[[about above actor adult after again agree alarm alien alone angle angry apple arena argue armor arrow
aside avoid award basic beach begin being below bench black blade blame blank blast blind block blood board brain
brave bread break brick bride brief bring broad brown build cabin candy carry catch cause chain chair chalk charm
chase cheap check chest chief child chill clean clear climb clock close cloud coach coast color count court cover
craft crane crash crazy cream crowd crown dance dairy death delay depth dirty dozen draft drain drama dream dress
drink drive eager early earth eight elbow empty enemy enjoy enter equal error event every exact extra faith false
fancy fault feast field fifth fight final flame flash fleet floor flour focus force frame fresh front fruit giant
glass globe grace grade grain grand grape grass great green greet group guard guess guest guide happy heart heavy
honey horse hotel house human ideal image index inner irony jelly joint judge juice knife laugh layer learn least
leave legal lemon level light limit local logic loose lucky lunch magic major maple march match maybe mayor metal
minor model money month moral motor mount mouse mouth movie music nerve never night noise north novel nurse ocean
offer often onion orbit order other outer owner paint panel paper party pasta peace pearl phase phone photo piano
pilot pitch pizza place plain plane plant plate point power press price pride print prize proof proud queen quick
quiet radio raise range rapid ratio reach ready right river robot rough round route royal rural salad scale scene
scope score sense serve seven shade shape share sharp sheep sheet shelf shell shift shine shirt shock shoot short
shout sight skill sleep slice small smart smile smoke snake solar solid solve sound south space spare speak speed
spend spice spoon sport staff stage stair stamp stand start state steam steel stick still stone store storm story
strip study stuff style sugar super sweet table taste teach thank theme thing think three throw thumb tiger tight
title toast today tooth topic total touch tough tower trace track trade train treat trend trial truck trust truth
twice uncle under union unity until upper urban usage usual value video virus visit vital voice waste watch water
wheel where which while white whole whose woman world worry worth would wrist write wrong young youth zebra]]
local list={}
for w in WORDS:gmatch("%a+") do list[#list+1]=w end
local rows={"qwertyuiop","asdfghjkl","zxcvbnm"}
local target,guesses,cur,state,msg,keyst
local kbHits={}
local function new() target=list[math.random(#list)] guesses={} cur="" state="play" msg="" keyst={} end
local function score(g,t)
local res,cnt={0,0,0,0,0},{}
for i=1,5 do
local c=t:sub(i,i)
if g:sub(i,i)==c then res[i]=2 else cnt[c]=(cnt[c] or 0)+1 end
end
for i=1,5 do
if res[i]==0 then
local c=g:sub(i,i)
if (cnt[c] or 0)>0 then res[i]=1 cnt[c]=cnt[c]-1 end
end
end
return res
end
local function submit()
if #cur<5 then msg="Not enough letters" return end
local res=score(cur,target)
guesses[#guesses+1]={cur,res}
for i=1,5 do local c=cur:sub(i,i) keyst[c]=math.max(keyst[c] or 0,res[i]) end
if cur==target then state="won" msg="You got it in "..#guesses.."!"
elseif #guesses>=6 then state="lost" msg="It was "..target:upper()
else msg="" end
cur=""
end
local function typeLetter(c) if state=="play" and #cur<5 then cur=cur..c msg="" end end
local function back() if state=="play" then cur=cur:sub(1,-2) end end
local TC={[0]=colors.gray,[1]=colors.yellow,[2]=colors.green}
local function tile(x,y,ch,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(x,y) term.write(" "..ch:upper().." ")
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Wordle")
local gap=(H>=24) and 1 or 0
local x0=math.floor((W-19)/2)+1
local y=3
for r=1,6 do
for c=1,5 do
local x=x0+(c-1)*4
local g=guesses[r]
if g then tile(x,y,g[1]:sub(c,c),TC[g[2][c]],colors.white)
elseif r==#guesses+1 and state=="play" then tile(x,y,cur:sub(c,c)~="" and cur:sub(c,c) or " ",colors.lightGray,colors.black)
else tile(x,y," ",colors.lightGray,colors.black) end
end
y=y+1+gap
end
y=y+1
term.setBackgroundColor(colors.white)
local m=(state~="play") and (msg.."  (tap to play again)") or msg
term.setTextColor(state=="won" and colors.green or (state=="lost" and colors.red or colors.gray))
term.setCursorPos(math.max(1,math.floor((W-#m)/2)+1),y) term.write(m:sub(1,W))
y=y+2
kbHits={}
local kw=(W>=34) and 3 or 2
for ri,row in ipairs(rows) do
local n=#row
local total=n*kw+((ri==3) and 6 or 0)
local x=math.floor((W-total)/2)+1
if ri==3 then
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(x,y) term.write("Ent") kbHits[#kbHits+1]={x,y,3,"enter"} x=x+3
end
for i=1,n do
local ch=row:sub(i,i)
local st=keyst[ch]
term.setBackgroundColor(st and TC[st] or colors.lightGray)
term.setTextColor(st and colors.white or colors.black)
term.setCursorPos(x,y) term.write(kw==3 and (" "..ch:upper().." ") or (ch:upper().." "))
kbHits[#kbHits+1]={x,y,kw,ch} x=x+kw
end
if ri==3 then
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(x,y) term.write("Del") kbHits[#kbHits+1]={x,y,3,"back"}
end
y=y+1+gap
end
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
new()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="char" then
if a:match("%a") then typeLetter(a:lower()) end
elseif e=="key" then
if a==keys.backspace then back()
elseif a==keys.enter then if state=="play" then submit() else new() end end
elseif e=="mouse_click" then
if state~="play" then new()
else
for _,h in ipairs(kbHits) do
if c==h[2] and b>=h[1] and b<h[1]+h[3] then
if h[4]=="enter" then submit() elseif h[4]=="back" then back() else typeLetter(h[4]) end
break
end
end
end
end
end
