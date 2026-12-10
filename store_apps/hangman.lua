local W,H=term.getSize()
local WORDS={"computer","minecraft","redstone","diamond","creeper","zombie","skeleton","furnace","pickaxe","village",
"emerald","obsidian","portal","dragon","enchant","lightning","hopper","piston","observer","compass","anvil",
"lantern","bamboo","pumpkin","potion","netherite","warden","axolotl","glowstone","bedrock","ocean","island",
"forest","desert","mountain","bridge","castle","tower","rocket","planet","galaxy","keyboard","monitor","program",
"network","modem","turtle","speaker","terminal","battery","signal","circuit","puzzle","window","desktop","wallpaper"}
local ART={
{"  +---+","  |   |","      |","      |","      |","      |","========="},
{"  +---+","  |   |","  O   |","      |","      |","      |","========="},
{"  +---+","  |   |","  O   |","  |   |","      |","      |","========="},
{"  +---+","  |   |","  O   |"," /|   |","      |","      |","========="},
{"  +---+","  |   |","  O   |"," /|\\  |","      |","      |","========="},
{"  +---+","  |   |","  O   |"," /|\\  |"," /    |","      |","========="},
{"  +---+","  |   |","  O   |"," /|\\  |"," / \\  |","      |","========="}}
local word,used,wrong,state
local kb={}
local function new() word=WORDS[math.random(#WORDS)] used={} wrong=0 state="play" end
local function complete() for i=1,#word do if not used[word:sub(i,i)] then return false end end return true end
local function guess(c)
if state~="play" or used[c] then return end
used[c]=true
if not word:find(c,1,true) then wrong=wrong+1 end
if wrong>=6 then state="lost" elseif complete() then state="won" end
end
local function draw()
W,H=term.getSize() kb={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Hangman   Lives: "..(6-wrong))
term.setBackgroundColor(colors.white)
local y=3
if H>=18 then
term.setTextColor(colors.gray)
for i,l in ipairs(ART[wrong+1]) do term.setCursorPos(math.floor((W-9)/2)+1,y+i-1) term.write(l) end
y=y+8
end
local s=""
for i=1,#word do
local c=word:sub(i,i)
s=s..((used[c] or state=="lost") and c:upper() or "_").." "
end
s=s:sub(1,-2)
term.setTextColor(state=="lost" and colors.red or (state=="won" and colors.green or colors.black))
term.setCursorPos(math.max(1,math.floor((W-#s)/2)+1),y) term.write(s)
y=y+2
local m=state=="won" and "You win!  (tap to play again)" or (state=="lost" and "Game over  (tap to play again)" or "")
term.setTextColor(colors.gray) term.setCursorPos(math.max(1,math.floor((W-#m)/2)+1),y) term.write(m:sub(1,W))
y=y+2
local kw=(W>=40) and 3 or 2
local per=math.max(1,math.floor((W-2)/kw))
if per>13 then per=13 end
local x=math.floor((W-per*kw)/2)+1
local col=0
for i=0,25 do
local c=string.char(97+i)
if col==per then col=0 y=y+1 end
local px=x+col*kw
local u=used[c]
local hit=u and word:find(c,1,true)
term.setBackgroundColor(u and (hit and colors.green or colors.red) or colors.lightGray)
term.setTextColor(u and colors.white or colors.black)
term.setCursorPos(px,y) term.write(kw==3 and (" "..c:upper().." ") or (c:upper().." "))
kb[#kb+1]={px,y,kw,c}
col=col+1
end
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
new()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="char" and a:match("%a") then
if state=="play" then guess(a:lower()) end
elseif e=="key" and a==keys.enter and state~="play" then new()
elseif e=="mouse_click" then
if state~="play" then new()
else for _,k in ipairs(kb) do if c==k[2] and b>=k[1] and b<k[1]+k[3] then guess(k[4]) break end end end
end
end
