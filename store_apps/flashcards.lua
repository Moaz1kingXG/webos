local W,H=term.getSize()
local SAVE="/.flashcards"
local cards={}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then cards=o end end
if #cards==0 then cards={{"capital of France?","Paris"},{"2 + 2 x 2","6"},{"Which block makes a Nether portal?","Obsidian"}} end
local function save() local f=fs.open(SAVE,"w") f.write(textutils.serialize(cards)) f.close() end
local hits={}
local idx,flip,known=1,false,0
local order={}
local function shuffle() order={} for i=1,#cards do order[i]=i end for i=#order,2,-1 do local j=math.random(i) order[i],order[j]=order[j],order[i] end idx=1 flip=false known=0 end
local function ask(p) term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(1,H) term.clearLine() term.write(p.." ") return read() end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function wrap(s,n) local out,line={},"" for w in s:gmatch("%S+") do if line~="" and #line+1+#w>n then out[#out+1]=line line=w else line=(line=="" and w or line.." "..w) end end if line~="" then out[#out+1]=line end return out end
local function nextCard(k) if k then known=known+1 end idx=idx+1 flip=false end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Flashcards  "..math.min(idx,#order).."/"..#order)
if idx>#order then
term.setBackgroundColor(colors.white) term.setTextColor(colors.green)
term.setCursorPos(2,4) term.write("Done!  You knew "..known.." of "..#order)
else
local c=cards[order[idx]]
local bg=flip and colors.lightBlue or colors.lightGray
for y=3,H-4 do term.setBackgroundColor(bg) term.setCursorPos(2,y) term.write(string.rep(" ",W-2)) end
term.setTextColor(colors.black)
local lines=wrap(flip and c[2] or c[1],W-6)
local y=math.floor((H-#lines)/2)
for i,l in ipairs(lines) do term.setCursorPos(math.floor((W-#l)/2)+1,y+i-1) term.write(l) end
term.setTextColor(colors.gray) term.setCursorPos(3,3) term.write(flip and "Answer" or "Question")
hits[#hits+1]={2,3,W-1,H-4,function() flip=not flip end}
end
local x=1
if idx<=#order and flip then
x=btn(x,H-2,"Knew it",function() nextCard(true) end,colors.green,colors.white)
x=btn(x,H-2,"Again",function() nextCard(false) end,colors.orange,colors.white)
end
x=1
x=btn(x,H,"Shuffle",shuffle)
x=btn(x,H,"+ Card",function()
local q=ask("Question:") if not q or q=="" then return end
local a=ask("Answer:") if not a or a=="" then return end
cards[#cards+1]={q,a} save() shuffle()
end,colors.green,colors.white)
btn(x,H,"Del",function() if idx<=#order then table.remove(cards,order[idx]) save() shuffle() end end,colors.red,colors.white)
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
shuffle()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="key" and a==keys.space then flip=not flip end
end
