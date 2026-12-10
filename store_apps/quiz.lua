local W,H=term.getSize()
local Q={
{"Which mob explodes near players?",{"Creeper","Zombie","Enderman","Spider"},1},
{"What do you need to enter the Nether?",{"Obsidian portal","Bed","Elytra","Boat"},1},
{"Which ore gives redstone dust?",{"Redstone ore","Coal ore","Gold ore","Lapis ore"},1},
{"How many hearts does a player have?",{"10","5","20","12"},1},
{"Which tool mines stone fastest?",{"Pickaxe","Axe","Shovel","Hoe"},1},
{"What do you get from smelting iron ore?",{"Iron ingot","Iron nugget","Steel","Gold ingot"},1},
{"Which dimension has the Ender Dragon?",{"The End","Nether","Overworld","Aether"},1},
{"What does a Computer need to run Lua?",{"An OS (CraftOS)","A pickaxe","Water","A compass"},1},
{"Which ComputerCraft API reads the game time?",{"os.time()","fs.list()","term.clear()","turtle.dig()"},1},
{"Which block do turtles break with dig()?",{"Any breakable block","Only dirt","Only wood","None"},1},
{"What is the capital of Egypt?",{"Cairo","Giza","Alexandria","Luxor"},1},
{"How many continents are there?",{"7","5","6","8"},1},
{"What is 12 x 12?",{"144","124","132","148"},1},
{"Which planet is closest to the Sun?",{"Mercury","Venus","Earth","Mars"},1},
{"What gas do plants absorb?",{"Carbon dioxide","Oxygen","Helium","Neon"},1},
{"Which is the largest ocean?",{"Pacific","Atlantic","Indian","Arctic"},1},
{"How many days are in a Minecraft day cycle (minutes)?",{"20","10","30","60"},1},
{"What key opens the CraftOS shell menu?",{"Ctrl+T","Ctrl+Z","Alt+F4","Tab"},1},
{"Which animal can you tame with bones?",{"Wolf","Cat","Horse","Parrot"},1},
{"What do you need to brew potions?",{"Brewing stand","Anvil","Furnace","Loom"},1},
}
local picked,idx,score,state
local hits={}
local order
local function new()
local all={} for i=1,#Q do all[i]=i end
for i=#all,2,-1 do local j=math.random(i) all[i],all[j]=all[j],all[i] end
picked={} for i=1,10 do picked[i]=all[i] end
idx,score,state=1,0,"ask"
local q=Q[picked[1]]
order={1,2,3,4} for i=4,2,-1 do local j=math.random(i) order[i],order[j]=order[j],order[i] end
end
local function wrap(s,n) local out,line={},"" for w in s:gmatch("%S+") do if line~="" and #line+1+#w>n then out[#out+1]=line line=w else line=(line=="" and w or line.." "..w) end end if line~="" then out[#out+1]=line end return out end
local chosen
local function answer(k)
if state~="ask" then return end
chosen=k
if k==1 then score=score+1 end
state="shown"
end
local function nextQ()
idx=idx+1
if idx>10 then state="end" return end
state="ask" chosen=nil
order={1,2,3,4} for i=4,2,-1 do local j=math.random(i) order[i],order[j]=order[j],order[i] end
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Quiz  "..math.min(idx,10).."/10  Score "..score)
if state=="end" then
term.setBackgroundColor(colors.white) term.setTextColor(colors.green)
term.setCursorPos(2,4) term.write("Finished!  "..score.."/10")
term.setBackgroundColor(colors.green) term.setTextColor(colors.white) term.setCursorPos(2,6) term.write(" Play again ")
hits[#hits+1]={2,6,13,6,new}
return
end
local q=Q[picked[idx]]
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
local y=3
for _,l in ipairs(wrap(q[1],W-3)) do term.setCursorPos(2,y) term.write(l) y=y+1 end
y=y+1
for pos,opt in ipairs(order) do
local bg=colors.lightGray
if state=="shown" then
if opt==1 then bg=colors.green elseif opt==chosen then bg=colors.red end
end
term.setBackgroundColor(bg) term.setTextColor((bg==colors.lightGray) and colors.black or colors.white)
term.setCursorPos(2,y) term.write((" "..q[2][opt]..string.rep(" ",W)):sub(1,W-2))
hits[#hits+1]={2,y,W-1,y,function() answer(opt) end}
y=y+2
end
if state=="shown" then
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.setCursorPos(2,y) term.write(" Next ")
hits[#hits+1]={2,y,7,y,nextQ}
end
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
new()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="char" and state=="ask" then
local n=tonumber(a) if n and n>=1 and n<=4 then answer(order[n]) end
elseif e=="key" and a==keys.enter and state=="shown" then nextQ() end
end
