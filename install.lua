-- WebOS Setup (Windows 11 style) for CC:Tweaked 1.12.2  -  run it with:  install
local WEBOS_VERSION="4.3.1"  -- bump this + version.txt on GitHub for every release
local STORE_REPO={user="Moaz1kingXG",repo="webos",branch="main",site="https://moaz1kingxg.github.io/webos",webhook=""}  -- site: e.g. https://USER.github.io/webos  -- your GitHub repo (updates + store)
local W,H=term.getSize()
local isColor=term.isColor()
local ESC,F3,F8=1,keys.f3 or 61,keys.f8 or 66
local DATA={}
DATA["startup.lua"]=[=====[
local function welcomed(path)
if not fs.exists(path) then return false end
local f=fs.open(path,"r") local o=textutils.unserialize(f.readAll()) f.close()
return type(o)=="table" and o.welcomed==true
end
if pocket and fs.exists("/phone/os.lua") then
if fs.exists("/phone/welcome.lua") and not welcomed("/.phone_settings") then pcall(shell.run,"/phone/welcome.lua") end
shell.run("/phone/os.lua")
else
if fs.exists("/apps/welcome.lua") and not welcomed("/.webos_settings") then pcall(shell.run,"/apps/welcome.lua") end
shell.run("/webos_desktop.lua")
end
]=====]
DATA["webos_desktop.lua"]=[=====[
local native=term.current()
local realT=native
local sw0,sh0=realT.getSize()
local root=window.create(realT,1,1,sw0,sh0,true)
local unp=unpack or table.unpack
local rawPull=os.pullEventRaw
local W,H=sw0,sh0
local TB=2
local SETFILE="/.webos_settings"
local settings={}
local dark=false
local BASE={[colors.white]=0xFFFFFF,[colors.orange]=0xF7630C,[colors.magenta]=0xC239B3,[colors.lightBlue]=0xBFE0FA,
[colors.yellow]=0xFCE100,[colors.lime]=0x6CCB5F,[colors.pink]=0xFF8CC6,[colors.gray]=0x5C5C5C,
[colors.lightGray]=0xE9E9E9,[colors.cyan]=0x00B7C3,[colors.purple]=0x744DA9,[colors.blue]=0x0067C0,
[colors.brown]=0x8E562E,[colors.green]=0x107C10,[colors.red]=0xC42B1C,[colors.black]=0x1B1B1B}
local PAL={}
for k,v in pairs(BASE) do PAL[k]=v end
local function tint(v)
local k=settings.bright or 1
local r,g,b=math.floor(v/65536)%256,math.floor(v/256)%256,v%256
r,g,b=r*k,g*k,b*k
if settings.night then g=g*0.9 b=b*0.68 end
return math.floor(r)*65536+math.floor(g)*256+math.floor(b)
end
local function palette(t,set)
if not t.setPaletteColor then return end
for c,v in pairs(PAL) do
if set then t.setPaletteColor(c,tint(v)) else t.setPaletteColor(c,term.nativePaletteColor(c)) end
end
end
local function loadSettings()
settings={}
if fs.exists(SETFILE) then
local f=fs.open(SETFILE,"r") local o=textutils.unserialize(f.readAll()) f.close()
if type(o)=="table" then settings=o end
end
dark=settings.theme=="dark"
for k,v in pairs(BASE) do PAL[k]=v end
PAL[colors.blue]=settings.accent or 0x0067C0
if dark then
PAL[colors.black]=0x11151C PAL[colors.gray]=0x232834 PAL[colors.lightGray]=0xA9B1BD PAL[colors.lightBlue]=0x1E3A5F
end
end
local function saveSettings()
local f=fs.open(SETFILE,"w") f.write(textutils.serialize(settings)) f.close()
end
loadSettings()
local LT=nil
if fs.exists("/lang.lua") then local lok,lr=pcall(dofile,"/lang.lua") if lok and type(lr)=="table" then LT=lr end end
local function tr(s) local d=LT and LT[settings.lang or "en"] return (d and d[s]) or s end
local ALL={
{"File Explorer","explorer",colors.orange,"F"},{"Notepad","notepad",colors.lightBlue,"N"},
{"WordPad","wordpad",colors.blue,"W"},{"Paint","paint",colors.red,"P"},
{"Calculator","calc",colors.green,"C"},{"Media Player","media",colors.purple,"M"},
{"Edge","browser",colors.cyan,"e"},{"Snipping Tool","snip",colors.magenta,"S"},
{"Sticky Notes","sticky",colors.yellow,"!"},{"Media Center","mediacenter",colors.gray,"M"},
{"Clock","clock",colors.cyan,"C"},{"Calendar","calendar",colors.red,"D"},
{"Task Manager","taskman",colors.green,"T"},{"To Do","todo",colors.blue,"+"},{"Photos","photos",colors.pink,"P"},
{"Games","games",colors.green,"G"},
{"Minesweeper","minesweeper",colors.lime,"*",true},{"Solitaire","solitaire",colors.green,"A",true},
{"FreeCell","freecell",colors.brown,"F",true},{"Spider","spider",colors.pink,"S",true},
{"Soccer","soccer",colors.lime,"O",true},{"Racing","racing",colors.red,"R",true},
{"Snake","snake",colors.lime,"S",true},{"2048","game2048",colors.orange,"2",true},
{"Tetris","tetris",colors.purple,"T",true},{"Memory","memory",colors.pink,"?",true},
{"Pong","pong",colors.cyan,"P",true},{"Connect4","connect4",colors.yellow,"4",true},{"Tron","tron",colors.magenta,"T",true},
{"Wordle","wordle",colors.green,"W",true},{"Lights Out","lightsout",colors.yellow,"L",true},{"Hangman","hangman",colors.red,"H",true},
{"Breakout","breakout",colors.orange,"B",true},{"Flappy","flappy",colors.yellow,"F",true},{"Tic-Tac-Toe","ttt",colors.pink,"X",true},
{"Simon","simon",colors.magenta,"S",true},{"15 Puzzle","puzzle15",colors.blue,"1",true},{"Dodge","dodge",colors.red,"D",true},{"Catch","catch",colors.yellow,"C",true},
{"Stopwatch","stopwatch",colors.orange,"S"},{"System Info","sysinfo",colors.gray,"i"},{"Converter","converter",colors.green,"="},
{"Piano","piano",colors.pink,"#"},{"Devices","devices",colors.brown,"D"},{"Messenger","messenger",colors.cyan,"@"},{"Camera","camera",colors.red,"C"},{"Call","call",colors.green,"P"},
{"Sudoku","sudoku",colors.blue,"9",true},{"Reversi","reversi",colors.green,"R",true},{"Maze","maze",colors.brown,"M",true},{"Whack-a-Mole","whack",colors.orange,"W",true},{"Typing Test","typing",colors.cyan,"T",true},{"Mastermind","mastermind",colors.purple,"M",true},{"Invaders","spaceinv",colors.red,"I",true},{"Blackjack","blackjack",colors.green,"J",true},{"Dino Run","dino",colors.lime,"D",true},{"Sokoban","sokoban",colors.orange,"S",true},{"Slots","slots",colors.yellow,"7",true},{"Coin Miner","clicker",colors.yellow,"$",true},{"Life","life",colors.green,"L",true},{"tttmp","Tic-Tac-Toe MP",colors.pink,"X",true},{"reversimp","Reversi MP",colors.green,"R",true},{"rps","Rock Paper Scissors",colors.orange,"P",true},{"wordlemp","Wordle Race",colors.green,"W",true},
{"Habits","habits",colors.green,"H"},{"Budget","budget",colors.yellow,"$"},{"Flashcards","flashcards",colors.purple,"F"},{"Passwords","passgen",colors.gray,"*"},{"Events","events",colors.red,"E"},{"Alarm","alarm",colors.orange,"A"},{"Redstone","redstone",colors.red,"R"},{"Disk Usage","diskuse",colors.cyan,"U"},{"Journal","journal",colors.brown,"J"},{"Calculator Pro","scicalc",colors.blue,"="},{"Quiz","quiz",colors.magenta,"?"},
{"App Store","store",colors.blue,"S"},{"Settings","settings",colors.gray,"*"},{"Terminal","cmd",colors.black,">"}}
local apps={}
local function rescan()
local reg={}
if fs.exists("/.webos_store_apps") then local f=fs.open("/.webos_store_apps","r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then reg=o end end
for i=#ALL,1,-1 do if ALL[i].extra then table.remove(ALL,i) end end
local ids={} for id in pairs(reg) do ids[#ids+1]=id end table.sort(ids)
local pal={colors.blue,colors.green,colors.orange,colors.purple,colors.red,colors.cyan,colors.magenta,colors.brown}
for i,id in ipairs(ids) do
local r=reg[id]
if type(r)=="table" and id:match("^[%w_]+$") and fs.exists("/apps/"..id..".lua") then
local nm=tostring(r.name or id)
ALL[#ALL+1]={nm,id,pal[(i-1)%#pal+1],nm:sub(1,1):upper(),nil,extra=true}
end
end
for k in pairs(apps) do apps[k]=nil end
for _,a in ipairs(ALL) do
if fs.exists("/apps/"..a[2]..".lua") and not a[5] then apps[#apps+1]=a end
end
end
rescan()
local function appByFile(f) for _,a in ipairs(ALL) do if a[2]==f and fs.exists("/apps/"..f..".lua") then return a end end end
local light={[colors.lightBlue]=1,[colors.yellow]=1,[colors.lime]=1,[colors.orange]=1,[colors.pink]=1,[colors.white]=1,[colors.lightGray]=1,[colors.cyan]=1}
local function fgFor(c)
if dark and (c==colors.lightBlue or c==colors.lightGray) then return colors.white end
return light[c] and colors.black or colors.white
end
local drawIcon
do
local GLYPH={
folder={"##......","########","########","########","########","########"},
notes={"########","#......#","#.####.#","#......#","#.####.#","########"},
brush={".######.","########","##.##.##","########","####.###",".######."},
calc={"########","#.####.#","########","#.#.#.##","########","#.#.#.##"},
play={".##.....",".####...",".######.",".######.",".####...",".##....."},
globe={".######.","##.##.##","########","########","##.##.##",".######."},
sticky={"########","########","########","########","######..","######.."},
screen={"########","#......#","#......#","#......#","########","..####.."},
clock={".######.","##.#..##","#..###.#","#......#","##....##",".######."},
cal={"########","#......#","#.#.#..#","#......#","#.#.#..#","########"},
bars={"....##..","....##.#","##..##.#","##..####","##..####","########"},
check={"......##",".....##.","#...##..","##.##...",".###....","..#....."},
photo={".....##.","..#..##.",".###....","#####.#.","########","########"},
pad={".######.","##.##.##","#..#.#.#","##.##.##","########",".##..##."},
gear={"..#..#..",".######.","###..###","###..###",".######.","..#..#.."},
prompt={"##......",".##.....","..##....",".##.....","##......","....####"},
chat={"########","########","########","########","###.....","##......"},
note={"..######","..#....#","..#....#",".###.###","####.###",".##..##."},
person={"..####..","..####..","...##...",".######.","########","########"},
sun={"...##...","#.####.#","..####..","..####..","#.####.#","...##..."},
bolt={"....###.","...###..","..#####.","....##..","...##...","..#....."},
radio={"......#.","....##..","########","#.####.#","#.####.#","########"},
dice={"########","##.##.##","########","########","##.##.##","########"},
snake={".######.",".##.....",".######.","......##","......##",".######."},
tetris={"##......","##..##..","##..####","....####","######..","######.."},
mine={"...##...",".######.","########","########",".######.","...##..."},
brick={"##.##.##","##.##.##","........","...##...","........","..####.."},
pong={"#......#","#......#","#..##..#","#..##..#","#......#","#......#"},
hash={"..#..#..","########","..#..#..","########","..#..#..","..#..#.."},
apps={"##.##.##","........","##.##.##","........","##.##.##","........"},
info={"...##...","...##...","........","...##...","...##...","...##..."},
swap={"..#.....","######..","..#.....",".....#..","..######",".....#.."},
wordle={"##.##.##","##.##.##","........","##.##...","##.##...","........"},
bulb={"..####..",".######.",".######.","..####..","...##...","...##..."},
coin={"..####..",".#....#.","#..##..#","#..##..#",".#....#.","..####.."},
cam={"..####..","########","##....##","##.##.##","##....##","########"},
phone={"..####..","..#..#..","..#..#..","..#..#..","..#..#..","..####.."},
bag={"..####..",".#....#.","########","########","########","########"},
}
local GLID={explorer="folder",files="folder",notepad="notes",paint="brush",calc="calc",media="play",browser="globe",
sticky="sticky",mediacenter="screen",clock="clock",timer="clock",calendar="cal",taskman="bars",todo="check",
photos="photo",gallery="photo",games="pad",settings="gear",cmd="prompt",messages="chat",music="note",
contacts="person",weather="sun",flashlight="bolt",radio="radio",dice="dice",snake="snake",tetris="tetris",
mines="mine",breakout="brick",pong="pong",ttt="hash",apps="apps",stopwatch="clock",sysinfo="info",converter="swap",piano="note",messenger="chat",wordle="wordle",lightsout="bulb",camera="cam",call="phone",habits="check",budget="coin",clicker="coin",events="cal",alarm="clock",redstone="bolt",diskuse="bars",journal="notes",scicalc="calc",quiz="info",flashcards="notes",sudoku="hash",reversi="mine",life="apps",slots="dice",blackjack="dice",sokoban="brick",dino="snake",tttmp="hash",reversimp="mine",wordlemp="wordle",store="bag"}
local function hx(c) local i=0 while 2^i<c do i=i+1 end return string.format("%x",i) end
drawIcon=function(w,x,y,tile,fgc,wall,id,letter,flat)
local g=(not flat) and GLYPH[GLID[id or ""] or ""] or nil
local pix={}
for r=1,6 do pix[r]={} for c=1,12 do pix[r][c]=0 end end
if not flat then pix[1][1]=2 pix[1][12]=2 pix[6][1]=2 pix[6][12]=2 end
if g then
for r=1,6 do local row=g[r] for c=1,8 do if row:sub(c,c)=="#" then pix[r][c+2]=1 end end end
end
local col={[1]=fgc,[2]=wall}
local ht=hx(tile)
for cy=1,2 do
local t,f,b={},{},{}
for cx=1,6 do
local sp,other,k={},nil,0
for r=1,3 do for c=1,2 do
k=k+1
local v=pix[(cy-1)*3+r][(cx-1)*2+c]
sp[k]=v if v~=0 then other=v end
end end
if not other then t[cx]=" " f[cx]=ht b[cx]=ht
else
local bits=0
for i=1,5 do if sp[i]~=0 then bits=bits+2^(i-1) end end
local ho=hx(col[other])
if sp[6]~=0 then t[cx]=string.char(159-bits) f[cx]=ht b[cx]=ho
else t[cx]=string.char(128+bits) f[cx]=ho b[cx]=ht end
end
end
if not g and letter and cy==2 then
local s=tostring(letter):sub(1,2)
for i=1,#s do t[2+i]=s:sub(i,i) f[2+i]=hx(fgc) b[2+i]=ht end
end
w.setCursorPos(x,y+cy-1) w.blit(table.concat(t),table.concat(f),table.concat(b))
end
end
end
local function T(l,d) if dark then return d end return l end
local function wallColor() return settings.wall or (dark and colors.black or colors.blue) end
local wins,current={},nil
local menuOpen,quickOpen,note,dirty,running,nid,modeMon=false,false,nil,true,true,0,false
local selIcon,lastIcon,lastClick=nil,nil,0
local ctx=nil
local dragging,clickTarget=nil,nil
local menuHits,quickHits,tbHits,startHit={},{},{},nil
local clockTimer
local DESK0={"explorer","browser","notepad","cmd"}
local function deskList() local d=settings.desk if type(d)=="table" and #d>0 then return d end return DESK0 end
local menuPage=1
local function clock()
local ok,t=pcall(os.time,"local")
if not ok then t=os.time() end
if settings.secs then
local h=math.floor(t)
local m=math.floor((t-h)*60)
local s=math.floor(((t-h)*60-m)*60)
if settings.h24==false then
local ap=h>=12 and "PM" or "AM"
h=h%12 if h==0 then h=12 end
return string.format("%d:%02d:%02d %s",h,m,s,ap)
end
return string.format("%02d:%02d:%02d",h,m,s)
end
return textutils.formatTime(t,settings.h24~=false)
end
local function topWin() for i=#wins,1,-1 do if not wins[i].min then return wins[i] end end end
local locked,lastInput,ctrlDown=false,0,false
local lockScreen
local function overlay() return menuOpen or quickOpen or locked or ctx end
local function makeProxy(real)
local p={}
local obg,ofg=colors.black,colors.white
local function mb(c)
if dark then
if c==colors.white then return colors.black elseif c==colors.lightGray then return colors.gray end
end
return c
end
local function mf(f,b)
if dark and (b==colors.white or b==colors.lightGray or b==colors.lightBlue) then
if f==colors.black then return colors.white elseif f==colors.gray then return colors.lightGray end
end
return f
end
local function apply() real.setBackgroundColor(mb(obg)) real.setTextColor(mf(ofg,obg)) end
p.setBackgroundColor=function(c) obg=c apply() end
p.setBackgroundColour=p.setBackgroundColor
p.setTextColor=function(c) ofg=c apply() end
p.setTextColour=p.setTextColor
p.getBackgroundColor=function() return obg end
p.getBackgroundColour=p.getBackgroundColor
p.getTextColor=function() return ofg end
p.getTextColour=p.getTextColor
p.refresh=apply
apply()
return setmetatable(p,{__index=real})
end
local function resume(w,ev)
if w.dead or coroutine.status(w.co)=="dead" then w.dead=true return end
if w.filter and ev[1]~=w.filter and ev[1]~="terminate" then return end
local buffered=(not overlay()) and (not w.min) and topWin()==w
if buffered then w.real.setVisible(false) end
local prev=current
current=w
local old=term.redirect(w.buf)
local ok,res=coroutine.resume(w.co,unp(ev,1,#ev))
term.redirect(old)
current=prev
if buffered then w.real.setVisible(true) end
if not ok or coroutine.status(w.co)=="dead" then w.dead=true else w.filter=res end
end
local function relayout(w)
if w.max then w.x,w.y,w.w,w.h=1,1,W,H-TB
else
w.w=math.max(16,math.min(w.w,W)) w.h=math.max(4,math.min(w.h,H-TB))
w.x=math.max(1,math.min(w.x,W-w.w+1)) w.y=math.max(1,math.min(w.y,H-TB+1-w.h))
w.rx,w.ry,w.rw,w.rh=w.x,w.y,w.w,w.h
end
w.real.reposition(w.x,w.y+1,w.w,math.max(1,w.h-1))
end
local function newWindow(app,path,args,title)
nid=nid+1
local t=title or (app and app[1]) or path
local w={id=nid,title=t,color=app and app[3] or colors.gray,letter=app and app[4] or t:sub(1,1):upper(),
path=path,args=args or {},min=false,started=false,dead=false}
w.rw=math.min(W-6,70) w.rh=math.min(H-4-TB,26) w.rx=3+((nid-1)%5)*2 w.ry=2+((nid-1)%4)
local sm=settings.size or "auto"
if sm=="max" or (sm=="auto" and W<=60) then w.max=true else w.max=false w.x,w.y,w.w,w.h=w.rx,w.ry,w.rw,w.rh end
w.real=window.create(root,1,1,W,H-TB,false)
palette(w.real,true)
w.buf=makeProxy(w.real)
w.co=coroutine.create(function()
local ok=shell.run(path,unp(w.args))
if ok==false then
print("") print("The program ended with an error. Press any key.")
os.pullEvent("key")
end
end)
wins[#wins+1]=w
relayout(w)
menuOpen=false quickOpen=false dirty=true
return w
end
_G.webos_rescan=function() rescan() dirty=true end
_G.webos_launch=function(path,title,...)
newWindow(appByFile(path:match("([^/]+)%.lua$") or ""),path,{...},title)
end
_G.webos_title=function(t) if current then current.title=tostring(t) dirty=true end end
_G.webos_tasks=function()
local t={}
for _,w in ipairs(wins) do t[#t+1]={id=w.id,title=w.title,min=w.min,max=w.max} end
return t
end
_G.webos_kill=function(id) for _,w in ipairs(wins) do if w.id==id then w.dead=true dirty=true end end end
_G.webos_focus=function(id)
for i,w in ipairs(wins) do
if w.id==id then w.min=false table.remove(wins,i) wins[#wins+1]=w dirty=true return end
end
end
local function launchApp(a) newWindow(a,"/apps/"..a[2]..".lua",{}) end
local function toggleMax(w)
if w.max then w.max=false w.x,w.y,w.w,w.h=w.rx,w.ry,w.rw,w.rh else w.max=true end
relayout(w)
resume(w,{"term_resize"})
dirty=true
end
local function applySettings()
loadSettings()
palette(realT,true) palette(root,true)
for _,w in ipairs(wins) do palette(w.real,true) if w.buf.refresh then w.buf.refresh() end end
for _,w in ipairs(wins) do resume(w,{"term_resize"}) end
dirty=true
end
local function chrome(w,foc)
local ts=settings.titleStyle or "light"
local bg,fg
if ts=="accent" then bg=foc and colors.blue or T(colors.lightGray,colors.black) fg=foc and colors.white or T(colors.gray,colors.lightGray)
elseif ts=="dark" then bg=foc and colors.gray or colors.black fg=colors.white
else bg=foc and T(colors.white,colors.gray) or T(colors.lightGray,colors.black) fg=T(colors.black,colors.white) end
local tfg=foc and fg or T(colors.gray,colors.lightGray)
root.setBackgroundColor(bg) root.setTextColor(fg)
root.setCursorPos(w.x,w.y) root.write(string.rep(" ",w.w))
root.setBackgroundColor(w.color) root.setTextColor(fgFor(w.color))
root.setCursorPos(w.x+1,w.y) root.write(" "..w.letter:sub(1,1))
root.setBackgroundColor(bg) root.setTextColor(tfg)
root.setCursorPos(w.x+4,w.y) root.write(w.title:sub(1,math.max(0,w.w-14)))
local bx=w.x+w.w-9
root.setBackgroundColor(bg) root.setTextColor(fg)
root.setCursorPos(bx,w.y) root.write(" - ")
root.setCursorPos(bx+3,w.y) root.write(w.max and "[=]" or "[ ]")
root.setCursorPos(bx+6,w.y) root.write(" x ")
end
local function drawDesktop()
local wall=wallColor()
root.setBackgroundColor(wall) root.clear()
if settings.style=="bands" then
root.setBackgroundColor(colors.blue)
for y=1,H-TB do
if math.floor((y-1)/3)%2==1 then root.setCursorPos(1,y) root.write(string.rep(" ",W)) end
end
end
if settings.style=="dots" then
root.setBackgroundColor(wall) root.setTextColor(dark and colors.gray or colors.lightBlue)
for y=2,H-TB,2 do root.setCursorPos(1,y) root.write((".   "):rep(math.ceil(W/4)):sub(1,W)) end
end
if settings.style=="lines" then
root.setBackgroundColor(wall) root.setTextColor(dark and colors.gray or colors.lightBlue)
for y=2,H-TB,3 do root.setCursorPos(1,y) root.write(string.rep("-",W)) end
elseif settings.style=="grid" then
root.setBackgroundColor(wall) root.setTextColor(dark and colors.gray or colors.lightBlue)
for y=2,H-TB do
root.setCursorPos(1,y)
if y%4==2 then root.write(("+-------"):rep(math.ceil(W/8)):sub(1,W)) else root.write(("|       "):rep(math.ceil(W/8)):sub(1,W)) end
end
end
if settings.logo~=false then
local lx,ly=math.floor(W/2)-5,math.floor((H-TB)/2)-2
root.setBackgroundColor(dark and colors.blue or colors.lightBlue)
for r=0,1 do
root.setCursorPos(lx,ly+r) root.write("     ") root.setCursorPos(lx+6,ly+r) root.write("     ")
root.setCursorPos(lx,ly+3+r) root.write("     ") root.setCursorPos(lx+6,ly+3+r) root.write("     ")
end
end
if settings.icons~=false then
for i,f in ipairs(deskList()) do
local a=appByFile(f)
if a then
local y=2+(i-1)*4
local st=settings.iconStyle
if st=="flat" or st=="tile" then drawIcon(root,2,y,a[3],fgFor(a[3]),wall,a[2],a[4],st=="flat")
else
local gc=a[3]
if gc==wall or (light[gc] and light[wall]) or (not light[gc] and not light[wall]) then gc=fgFor(wall) end
drawIcon(root,2,y,wall,gc,wall,a[2],a[4],false)
end
root.setBackgroundColor(selIcon==f and T(colors.lightBlue,colors.gray) or wall)
root.setTextColor(selIcon==f and T(colors.black,colors.white) or colors.white)
root.setCursorPos(2,y+2) root.write(a[1]:sub(1,8))
end
end
end
end
local function bc(c) local i=0 while 2^i<c do i=i+1 end return string.format("%x",i) end
local function drawTaskbar()
tbHits={}
local bar,fg,sel=T(colors.lightGray,colors.black),T(colors.black,colors.white),T(colors.white,colors.gray)
root.setBackgroundColor(bar) root.setTextColor(fg)
for r=H-TB+1,H do root.setCursorPos(1,r) root.write(string.rep(" ",W)) end
local list={}
for _,w in ipairs(wins) do list[#list+1]=w end
table.sort(list,function(a,b) return a.id<b.id end)
local icons=settings.taskStyle~="text"
local total=9
for _,w in ipairs(list) do total=total+(icons and 9 or (math.min(9,#w.title)+3)) end
local x=(settings.taskAlign=="left") and 2 or math.max(1,math.floor((W-total)/2)+1)
startHit={x,x+6}
do
local off=menuOpen and sel or bar
local sq=string.char(143)
local tx=" "..sq..sq.." "..sq..sq.." "
local fgs=bc(off)..string.rep(bc(colors.blue),2)..bc(off)..string.rep(bc(colors.cyan),2)..bc(off)
local bgs=string.rep(bc(off),7)
root.setCursorPos(x,H-1) root.blit(tx,fgs,bgs)
root.setCursorPos(x,H) root.blit(tx,fgs,bgs)
end
x=x+9
local t=topWin()
for _,w in ipairs(list) do
local lab=w.title:sub(1,9)
local on=(w==t)
local bw=#lab+2
if icons then
bw=8
local pb=on and sel or bar
root.setBackgroundColor(pb)
root.setCursorPos(x,H-1) root.write(string.rep(" ",bw))
root.setCursorPos(x,H) root.write(string.rep(" ",bw))
local gc=w.color
if gc==pb or (light[gc] and light[pb]) or (not light[gc] and not light[pb]) then gc=fgFor(pb) end
local id=(w.path or ""):match("/apps/([%w_]+)%.lua")
drawIcon(root,x+1,H-1,pb,gc,pb,id,w.letter)
if not w.min then
root.setBackgroundColor(on and colors.blue or T(colors.gray,colors.lightGray))
root.setCursorPos(x,H-1) root.write(" ") root.setCursorPos(x,H) root.write(" ")
end
else
root.setBackgroundColor(on and sel or bar)
root.setTextColor(on and T(colors.blue,colors.white) or (w.min and T(colors.gray,colors.lightGray) or fg))
root.setCursorPos(x,H-1) root.write(" "..lab.." ")
root.setCursorPos(x,H) root.write(string.rep(" ",bw))
if not w.min then
root.setBackgroundColor(on and colors.blue or T(colors.gray,colors.lightGray))
local ul=on and bw or 3
root.setCursorPos(x+math.floor((bw-ul)/2),H) root.write(string.rep(" ",ul))
end
end
tbHits[#tbHits+1]={x,x+bw-1,function()
if w.min then w.min=false for i,v in ipairs(wins) do if v==w then table.remove(wins,i) break end end wins[#wins+1]=w
elseif w==t then w.min=true
else for i,v in ipairs(wins) do if v==w then table.remove(wins,i) break end end wins[#wins+1]=w end
end}
x=x+bw+1
end
local c=clock()
root.setBackgroundColor(quickOpen and sel or bar) root.setTextColor(fg)
root.setCursorPos(W-13,H-1) root.write(string.rep(" ",14))
root.setCursorPos(W-13,H) root.write(string.rep(" ",14))
root.setCursorPos(W-#c,H-1) root.write(c)
if settings.showDate~=false then
local ok,d=pcall(os.date,"%d/%m/%Y")
if ok and type(d)=="string" then
root.setTextColor(T(colors.gray,colors.lightGray)) root.setCursorPos(W-#d,H) root.write(d)
end
end
end
local function modeLabel() return modeMon and "Restart to PC" or "Restart to Monitor" end
local setTarget
local function drawStart()
menuHits={}
local mw,mh=47,16
local x0=math.max(1,math.floor((W-mw)/2)+1)
local y0=math.max(1,H-mh-TB+1)
local pbg,fg=T(colors.lightGray,colors.gray),T(colors.black,colors.white)
root.setBackgroundColor(pbg) root.setTextColor(fg)
for r=0,mh-1 do root.setCursorPos(x0,y0+r) root.write(string.rep(" ",mw)) end
local un=settings.userName root.setCursorPos(x0+2,y0+1) root.write((un and un~="") and (tr("Hi,").." "..un:sub(1,8)) or tr("Pinned"))
if note then root.setTextColor(colors.red) root.setCursorPos(x0+mw-#note-1,y0+1) root.write(note) end
do
local lb=" "..tr("Lock").." "
root.setBackgroundColor(T(colors.white,colors.black)) root.setTextColor(fg)
root.setCursorPos(x0+15,y0+1) root.write(lb)
menuHits[#menuHits+1]={x=x0+15,y=y0+1,w=#lb,h=1,fn=function() lockScreen() end}
end
local npages=math.max(1,math.ceil(#apps/20))
if menuPage>npages then menuPage=npages end
if npages>1 then
root.setBackgroundColor(T(colors.white,colors.black)) root.setTextColor(fg)
root.setCursorPos(x0+23,y0+1) root.write(" < ")
menuHits[#menuHits+1]={x=x0+23,y=y0+1,w=3,h=1,fn=function() menuPage=menuPage>1 and menuPage-1 or npages menuOpen=true end}
root.setBackgroundColor(pbg) root.setCursorPos(x0+27,y0+1) root.write(menuPage.."/"..npages)
root.setBackgroundColor(T(colors.white,colors.black)) root.setCursorPos(x0+31,y0+1) root.write(" > ")
menuHits[#menuHits+1]={x=x0+31,y=y0+1,w=3,h=1,fn=function() menuPage=menuPage<npages and menuPage+1 or 1 menuOpen=true end}
end
for i=1,20 do
local a=apps[(menuPage-1)*20+i]
if a then
local cx=x0+1+((i-1)%5)*9
local cy=y0+2+math.floor((i-1)/5)*3
if cy+2<=y0+13 then
local st=settings.iconStyle
if st=="flat" or st=="tile" then drawIcon(root,cx+1,cy,a[3],fgFor(a[3]),pbg,a[2],a[4],st=="flat")
else
local gc=a[3]
if gc==pbg or (light[gc] and light[pbg]) or (not light[gc] and not light[pbg]) then gc=fgFor(pbg) end
drawIcon(root,cx+1,cy,pbg,gc,pbg,a[2],a[4],false)
end
local lab=a[1]:sub(1,9)
root.setBackgroundColor(pbg) root.setTextColor(fg)
root.setCursorPos(cx+math.floor((9-#lab)/2),cy+2) root.write(lab)
menuHits[#menuHits+1]={x=cx,y=cy,w=9,h=3,fn=function() launchApp(a) end}
end
end
end
root.setBackgroundColor(T(colors.white,colors.black)) root.setCursorPos(x0,y0+15) root.write(string.rep(" ",mw))
local bx=x0+1
local function fb(label,fn)
root.setBackgroundColor(pbg) root.setTextColor(fg)
root.setCursorPos(bx,y0+15) root.write(" "..label.." ")
menuHits[#menuHits+1]={x=bx,y=y0+15,w=#label+2,h=1,fn=fn}
bx=bx+#label+3
end
fb(modeLabel(),function() setTarget(not modeMon) end)
fb(tr("Restart"),function() os.reboot() end)
fb(tr("Shut down"),function() os.shutdown() end)
end
local function modemsOpen()
local any,have=false,false
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then have=true if rednet.isOpen(n) then any=true end end
end
return any,have
end
local QACC={{"Blue",0x0067C0},{"Green",0x107C10},{"Purple",0x744DA9},{"Orange",0xF7630C},{"Red",0xC42B1C},{"Teal",0x00B7C3},{"Pink",0xE3008C},{"Brown",0x8E562E}}
local QWALL={{"Accent",colors.blue},{"Purple",colors.purple},{"Green",colors.green},{"Black",colors.black},{"Gray",colors.gray},{"Teal",colors.cyan},{"Red",colors.red},{"Brown",colors.brown}}
local function drawQuick()
quickHits={}
local pw,ph=31,16
local x0=math.max(1,W-pw+1)
local y0=math.max(1,H-TB-ph+1)
local pbg,fg,tile=T(colors.lightGray,colors.gray),T(colors.black,colors.white),T(colors.white,colors.black)
root.setBackgroundColor(pbg) root.setTextColor(fg)
for r=0,ph-1 do root.setCursorPos(x0,y0+r) root.write(string.rep(" ",pw)) end
local netOn,haveNet=modemsOpen()
local function setS(k,v) settings[k]=v saveSettings() applySettings() end
local function nxt(list,cur)
local i=0 for k,v in ipairs(list) do if v[2]==cur then i=k end end
local n=list[i%#list+1] return n[2],n[1]
end
local function nameOf(list,cur) for _,v in ipairs(list) do if v[2]==cur then return v[1] end end return "Custom" end
local function launch(f) return function() quickOpen=false local a=appByFile(f) if a then launchApp(a) end end end
local tiles={
{"Dark mode",dark and "On" or "Off",dark,function() setS("theme",dark and "light" or "dark") end},
{"Night",settings.night and "On" or "Off",settings.night,function() setS("night",not settings.night) end},
{"Network",haveNet and (netOn and "Open" or "Closed") or "No modem",netOn,function()
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then if netOn then rednet.close(n) else rednet.open(n) end end
end dirty=true end},
{"Sound",settings.mute and "Muted" or "On",not settings.mute,function() setS("mute",not settings.mute) end},
{"Display",modeMon and "Monitor" or "This PC",modeMon,function() quickOpen=false setTarget(not modeMon) end},
{"Settings","Open",false,function() quickOpen=false local a=appByFile("settings") if a then launchApp(a) end end},
{"Lock","Now",false,function() quickOpen=false lockScreen() end},
{"Wallpaper",nameOf(QWALL,settings.wall or colors.blue),false,function() local v=nxt(QWALL,settings.wall or colors.blue) setS("wall",v) end},
{"Accent",nameOf(QACC,settings.accent or 0x0067C0),false,function() local v=nxt(QACC,settings.accent or 0x0067C0) setS("accent",v) end},
{"Seconds",settings.secs and "On" or "Off",settings.secs,function() setS("secs",not settings.secs) end},
{"Icons",settings.icons~=false and "Shown" or "Hidden",settings.icons~=false,function() setS("icons",settings.icons==false) end},
{"Tasks","Open",false,function() quickOpen=false local a=appByFile("taskman") if a then launchApp(a) end end},
{"Calc","Open",false,launch("calc")},{"Notes","Open",false,launch("notepad")},{"Camera","Open",false,launch("camera")},
{"Games","Open",false,launch("games")},{"Call","Open",false,launch("call")},{"Alarm","Open",false,launch("alarm")},
{"Paint","Open",false,launch("paint")},{"Files","Open",false,launch("explorer")},{"Terminal","Open",false,launch("cmd")},
{"Clock","Open",false,launch("clock")}}
local QIDS={"dark","night","net","sound","display","settings","lock","wall","accent","secs","icons","tasks","calc","notes","camera","games","call","alarm","paint","files","cmd","clock"}
for i,tl in ipairs(tiles) do tl[5]=QIDS[i] end
do
local shown={}
local sel=settings.qtiles
if type(sel)=="table" and #sel>0 then
local byid={}
for _,tl in ipairs(tiles) do byid[tl[5]]=tl end
for _,id in ipairs(sel) do if byid[id] and #shown<12 then shown[#shown+1]=byid[id] end end
end
if #shown==0 then for i=1,12 do shown[i]=tiles[i] end end
tiles=shown
end
for _,tl in ipairs(tiles) do tl[1]=tr(tl[1]) tl[2]=tr(tl[2]) end
for i,tl in ipairs(tiles) do
local tx=x0+1+((i-1)%3)*10
local ty=y0+1+math.floor((i-1)/3)*3
local on=tl[3]
root.setBackgroundColor(on and colors.blue or tile) root.setTextColor(on and colors.white or fg)
root.setCursorPos(tx,ty) root.write((" "..tl[1]..string.rep(" ",9)):sub(1,9))
root.setCursorPos(tx,ty+1) root.write((" "..tl[2]..string.rep(" ",9)):sub(1,9))
quickHits[#quickHits+1]={x=tx,y=ty,w=9,h=2,fn=tl[4]}
end
local function slider(row,label,val,minv,maxv,key)
root.setBackgroundColor(pbg) root.setTextColor(fg)
root.setCursorPos(x0+1,y0+row) root.write(label)
local sx,sl=x0+5,24
root.setBackgroundColor(colors.gray) root.setCursorPos(sx,y0+row) root.write(string.rep(" ",sl))
local pos=math.floor((val-minv)/(maxv-minv)*(sl-1))
root.setBackgroundColor(colors.blue) root.setCursorPos(sx,y0+row) root.write(string.rep(" ",pos+1))
root.setBackgroundColor(colors.white) root.setCursorPos(sx+pos,y0+row) root.write(" ")
quickHits[#quickHits+1]={x=sx,y=y0+row,w=sl,h=1,fn=function(cx)
local v=minv+(cx-sx)/(sl-1)*(maxv-minv)
v=math.floor(v*10+0.5)/10
setS(key,math.max(minv,math.min(maxv,v)))
end}
end
slider(13,"Br",settings.bright or 1,0.4,1,"bright")
slider(14,"Vol",settings.vol or 1,0,3,"vol")
end
local function drawCtx()
if not ctx then return end
local bg,fg=T(colors.white,colors.gray),T(colors.black,colors.white)
local w=0
for _,it in ipairs(ctx.items) do w=math.max(w,#it[1]) end
w=w+4
local h=#ctx.items
local x=math.max(1,math.min(ctx.x,W-w))
local y=math.max(1,math.min(ctx.y,H-TB-h))
ctx.rx,ctx.ry,ctx.rw,ctx.rh=x,y,w,h
root.setBackgroundColor(T(colors.gray,colors.black))
for r=1,h do root.setCursorPos(x+1,y+r) root.write(string.rep(" ",w)) end
for i,it in ipairs(ctx.items) do
root.setBackgroundColor(bg) root.setTextColor(fg)
root.setCursorPos(x,y+i-1)
if it[1]=="-" then root.setTextColor(T(colors.lightGray,colors.gray)) root.write(string.rep("-",w))
else root.write((" "..it[1]..string.rep(" ",w)):sub(1,w)) end
end
end
local function refreshCursor()
local t=topWin()
if t and not overlay() and t.real.restoreCursor then t.real.restoreCursor() else root.setCursorBlink(false) end
end
local function redrawAll()
root.setVisible(false)
drawDesktop()
local t=topWin()
for _,w in ipairs(wins) do
if w.min then w.real.setVisible(false)
else
chrome(w,w==t)
w.real.setVisible(true) w.real.redraw()
if w~=t or overlay() then w.real.setVisible(false) end
end
end
drawTaskbar()
if menuOpen then drawStart() end
if quickOpen then drawQuick() end
drawCtx()
refreshCursor()
root.setVisible(true)
end
function setTarget(toMon)
local newRoot=native
if toMon then
local m=peripheral.find("monitor")
if not m then note="No monitor attached" return end
for _,s in ipairs({1,0.5}) do m.setTextScale(s) if (m.getSize())>=51 then break end end
newRoot=m
end
palette(root,false) palette(realT,false)
if realT~=native then realT.setBackgroundColor(colors.black) realT.clear() end
realT=newRoot modeMon=toMon
local sw2,sh2=realT.getSize()
root=window.create(realT,1,1,sw2,sh2,true)
palette(realT,true) palette(root,true)
term.redirect(root)
W,H=root.getSize()
if toMon then
native.setBackgroundColor(colors.black) native.setTextColor(colors.white) native.clear()
native.setCursorPos(1,1) native.write("WebOS is running on the monitor.")
end
for _,w in ipairs(wins) do
w.real=window.create(root,1,1,W,H-TB,false) palette(w.real,true) w.buf=makeProxy(w.real) relayout(w)
end
for _,w in ipairs(wins) do resume(w,{"term_resize"}) end
menuOpen=false quickOpen=false dirty=true
end
local function findHit(list,x,y)
for _,h in ipairs(list) do
if x>=h.x and x<h.x+h.w and y>=h.y and y<h.y+h.h then return h end
end
end
local function rightClick(x,y)
local sa=appByFile("settings")
local function sett(pg) return function() if sa then newWindow(sa,"/apps/settings.lua",{pg}) end end end
local function open(f) return function() local a=appByFile(f) if a then launchApp(a) end end end
local items
if y>H-TB then
if startHit and x>=startHit[1] and x<=startHit[2] then
items={{"Task Manager",open("taskman")},{"Settings",sett(1)},{"Terminal",open("cmd")},{"Files",open("explorer")},{"-"},{"Lock",function() lockScreen() end}}
else
items={{"Taskbar settings",sett(3)},{"Task Manager",open("taskman")},{"-"},{"Show desktop",function() for _,w in ipairs(wins) do w.min=true end dirty=true end}}
end
else
for i=#wins,1,-1 do
local w=wins[i]
if not w.min and x>=w.x and x<w.x+w.w and y>=w.y and y<w.y+w.h then
if y~=w.y then return false end
items={{"Minimize",function() w.min=true dirty=true end},{w.max and "Restore" or "Maximize",function() toggleMax(w) dirty=true end},{"-"},{"Close",function() w.dead=true dirty=true end}}
break
end
end
if not items and settings.icons~=false then
for i,f in ipairs(deskList()) do
local iy=2+(i-1)*4
if x>=2 and x<=9 and y>=iy and y<=iy+2 then
local a=appByFile(f)
items={{"Open",function() if a then launchApp(a) end end},{"Remove from desktop",function()
local d={} for _,v in ipairs(deskList()) do if v~=f then d[#d+1]=v end end
settings.desk=d saveSettings() applySettings() dirty=true end}}
break
end
end
end
if not items then
items={{"Refresh",function() dirty=true end},
{settings.icons~=false and "Hide desktop icons" or "Show desktop icons",function() settings.icons=(settings.icons==false) saveSettings() applySettings() dirty=true end},
{"-"},{"Personalize",sett(2)},{"Taskbar settings",sett(3)},{"Display settings",sett(5)},{"-"},{"Terminal",open("cmd")},{"Task Manager",open("taskman")}}
end
end
ctx={x=x,y=y,items=items} dirty=true
return true
end
local function onClick(btn,x,y)
if ctx then
local c=ctx ctx=nil dirty=true
if btn==1 and c.rx and x>=c.rx and x<c.rx+c.rw and y>=c.ry and y<c.ry+c.rh then
local it=c.items[y-c.ry+1]
if it and it[2] then it[2]() end
end
return
end
if btn==2 and not overlay() and rightClick(x,y) then return end
if y>H-TB then
if startHit and x>=startHit[1] and x<=startHit[2] then menuOpen=not menuOpen quickOpen=false note=nil dirty=true return end
if x>=W-13 then quickOpen=not quickOpen menuOpen=false dirty=true return end
if overlay() then menuOpen=false quickOpen=false dirty=true end
for _,h in ipairs(tbHits) do if x>=h[1] and x<=h[2] then h[3]() dirty=true return end end
return
end
if quickOpen then
local h=findHit(quickHits,x,y)
if h then h.fn(x) else quickOpen=false end
dirty=true return
end
if menuOpen then
local h=findHit(menuHits,x,y)
menuOpen=false dirty=true
if h then h.fn() end
return
end
for i=#wins,1,-1 do
local w=wins[i]
if not w.min and x>=w.x and x<w.x+w.w and y>=w.y and y<w.y+w.h then
table.remove(wins,i) wins[#wins+1]=w dirty=true
if y==w.y then
local bx=w.x+w.w-9
if x>=bx then
local k=math.floor((x-bx)/3)
if k==0 then w.min=true elseif k==1 then toggleMax(w) else w.dead=true end
elseif not w.max then dragging={w=w,dx=x-w.x,dy=y-w.y} end
else
clickTarget=w
resume(w,{"mouse_click",btn,x-w.x+1,y-w.y})
end
return
end
end
if settings.icons~=false then
for i,f in ipairs(deskList()) do
local iy=2+(i-1)*4
if x>=2 and x<=9 and y>=iy and y<=iy+2 then
local a=appByFile(f)
local now=os.clock()
if lastIcon==f and now-lastClick<0.7 and a then launchApp(a) lastIcon=nil else selIcon=f lastIcon=f end
lastClick=now dirty=true return
end
end
end
selIcon=nil dirty=true
end
local function onDrag(btn,x,y)
if dragging then
local w=dragging.w
local nx,ny=x-dragging.dx,y-dragging.dy
if nx~=w.x or ny~=w.y then w.x,w.y=nx,ny relayout(w) dirty=true end
elseif clickTarget and not clickTarget.dead then
resume(clickTarget,{"mouse_drag",btn,x-clickTarget.x+1,y-clickTarget.y})
end
end
local function onUp(btn,x,y)
if dragging then dragging=nil
elseif clickTarget and not clickTarget.dead then
resume(clickTarget,{"mouse_up",btn,x-clickTarget.x+1,y-clickTarget.y})
end
clickTarget=nil
end
local function onScroll(dir,x,y)
for i=#wins,1,-1 do
local w=wins[i]
if not w.min and x>=w.x and x<w.x+w.w and y>w.y and y<w.y+w.h then
resume(w,{"mouse_scroll",dir,x-w.x+1,y-w.y}) return
end
end
end
local function onKey(ev)
if overlay() then
if ev[1]=="key" and ev[2]==1 then menuOpen=false quickOpen=false ctx=nil dirty=true end
return
end
local t=topWin()
if t then resume(t,ev) end
end
local function hashpw(pw,salt)
local s=salt..pw..salt
local h1,h2=5381,52711
for r=1,40 do
for i=1,#s do
local c=s:byte(i)
h1=(h1*33+c+r)%4294967296
h2=(h2*131+c*7+h1)%4294967296
end
end
local function hex(n)
local o=""
for i=1,8 do local d=n%16 o=("0123456789abcdef"):sub(d+1,d+1)..o n=math.floor(n/16) end
return o
end
return hex(h1)..hex(h2)
end
local function hasPassword() return type(settings.lockHash)=="string" and settings.lockHash~="" end
local BIG={
["0"]={"111","101","101","101","111"},["1"]={"010","110","010","010","111"},
["2"]={"111","001","111","100","111"},["3"]={"111","001","111","001","111"},
["4"]={"101","101","111","001","001"},["5"]={"111","100","111","001","111"},
["6"]={"111","100","111","101","111"},["7"]={"111","001","001","001","001"},
["8"]={"111","101","111","101","111"},["9"]={"111","101","111","001","111"},
[":"]={"0","1","0","1","0"}}
local function bigWidth(s,px)
local w=0
for i=1,#s do w=w+#BIG[s:sub(i,i)][1]*px+(i>1 and px or 0) end
return w
end
local function bigDraw(s,x,y,px)
root.setBackgroundColor(colors.white)
local cx=x
for i=1,#s do
local g=BIG[s:sub(i,i)]
local gw=#g[1]
for r=1,5 do
for c=1,gw do
if g[r]:sub(c,c)=="1" then root.setCursorPos(cx+(c-1)*px,y+r-1) root.write(string.rep(" ",px)) end
end
end
cx=cx+gw*px+px
end
end
local function lockTime()
local ok,t=pcall(os.time,"local")
if not ok then t=os.time() end
local h=math.floor(t)
local m=math.floor((t-h)*60)
if settings.h24==false then
local ap=h>=12 and "PM" or "AM"
h=h%12 if h==0 then h=12 end
return string.format("%d:%02d",h,m),ap
end
return string.format("%02d:%02d",h,m),""
end
local function lockDate()
for _,f in ipairs({"%A, %d %B %Y","%d/%m/%Y"}) do
local ok,d=pcall(os.date,f)
if ok and type(d)=="string" and d~="" then return d end
end
return ""
end
local function cwrite(y,s,fg,bg)
root.setBackgroundColor(bg) root.setTextColor(fg)
root.setCursorPos(math.max(1,math.floor((W-#s)/2)+1),y) root.write(s)
end
local function drawLock(stage,buf,msg,waitLeft)
local hits={}
local wall=wallColor()
root.setVisible(false)
root.setCursorBlink(false)
root.setBackgroundColor(wall) root.setTextColor(colors.white) root.clear()
if stage=="idle" then
local str,ap=lockTime()
local px=W>=34 and 2 or 1
local tw=bigWidth(str,px)
local y=math.max(2,math.floor((H-12)/2)+1)
bigDraw(str,math.max(1,math.floor((W-tw)/2)+1),y,px)
local dy=y+7
if ap~="" then cwrite(y+6,ap,colors.white,wall) dy=y+8 end
cwrite(dy,lockDate(),colors.white,wall)
cwrite(H-1,hasPassword() and "Click or press any key to sign in" or "Click or press any key to continue",colors.lightGray,wall)
else
local name=os.getComputerLabel() or "WebOS"
local ay=math.max(2,math.floor((H-14)/2)+1)
local ax=math.floor((W-8)/2)+1
root.setBackgroundColor(colors.white) root.setTextColor(colors.blue)
for r=0,2 do
root.setCursorPos(ax,ay+r)
root.write(r==1 and ("   "..name:sub(1,1):upper().."    ") or "        ")
end
cwrite(ay+4,name:sub(1,24),colors.white,wall)
local bw=26
local bx=math.max(1,math.floor((W-(bw+4))/2)+1)
local by=ay+6
local s,fg
if #buf==0 then s=" Password" fg=colors.gray
else
local shown=string.rep("*",#buf)
s=" "..shown..(waitLeft>0 and "" or "_") fg=colors.black
end
s=s..string.rep(" ",bw-#s)
root.setBackgroundColor(colors.white) root.setTextColor(fg)
root.setCursorPos(bx,by) root.write(s)
root.setBackgroundColor(colors.lightGray) root.setTextColor(colors.black)
root.setCursorPos(bx+bw+1,by) root.write(" > ")
hits[#hits+1]={bx+bw+1,by,3,1,"submit"}
if waitLeft>0 then msg="Try again in "..waitLeft.."s" end
if msg~="" then cwrite(by+2,msg,colors.yellow,wall) end
cwrite(by+4,"Enter = sign in    Esc = back",colors.lightGray,wall)
if W>=26 then
root.setBackgroundColor(colors.lightGray) root.setTextColor(colors.black)
root.setCursorPos(W-11,H-1) root.write(" Shut down ")
hits[#hits+1]={W-11,H-1,11,1,"shutdown"}
root.setCursorPos(W-21,H-1) root.write(" Restart ")
hits[#hits+1]={W-21,H-1,9,1,"restart"}
end
end
root.setVisible(true)
return hits
end
function lockScreen()
if locked then return end
locked=true menuOpen=false quickOpen=false dragging=nil clickTarget=nil ctrlDown=false
for _,w in ipairs(wins) do w.real.setVisible(false) end
local stage,buf,msg,fails,waitUntil="idle","","",0,0
local hits={}
local swallow=false
local tmr=os.startTimer(1)
local function left()
local d=waitUntil-os.clock()
if d>0 then return math.ceil(d) end
return 0
end
local function redraw() hits=drawLock(stage,buf,msg,left()) end
local function unlock()
locked=false lastInput=os.clock() dirty=true
root.setCursorBlink(false)
end
local function submit()
if left()>0 or #buf==0 then return false end
if hashpw(buf,settings.lockSalt or "")==settings.lockHash then return true end
fails=fails+1 buf="" msg="Incorrect password"
if fails>=3 then waitUntil=os.clock()+math.min(30,(fails-2)*5) end
return false
end
redraw()
while true do
local ev={rawPull()}
local n=ev[1]
if n=="monitor_touch" then ev={"mouse_click",1,ev[3],ev[4]} n="mouse_click" end
local wasSwallow=swallow
swallow=false
if n=="timer" then
if ev[2]==tmr then tmr=os.startTimer(1) redraw()
elseif clockTimer and ev[2]==clockTimer then clockTimer=os.startTimer(1)
else for _,w in ipairs(wins) do resume(w,ev) end end
elseif n=="mouse_click" then
if stage=="idle" then
if hasPassword() then stage="login" redraw() else unlock() return end
else
local x,y=ev[3],ev[4]
for _,h in ipairs(hits) do
if x>=h[1] and x<h[1]+h[3] and y>=h[2] and y<h[2]+h[4] then
if h[5]=="submit" then
if submit() then unlock() return end
redraw()
elseif h[5]=="restart" then os.reboot()
elseif h[5]=="shutdown" then os.shutdown() end
break
end
end
end
elseif n=="char" then
if stage=="login" and left()==0 and not (wasSwallow and ev[2]==" ") and #buf<24 then
buf=buf..ev[2] redraw()
end
elseif n=="paste" then
if stage=="login" and left()==0 then
buf=(buf..tostring(ev[2]):gsub("[\r\n]","")):sub(1,24) redraw()
end
elseif n=="key" then
local k=ev[2]
if stage=="idle" then
if hasPassword() then stage="login" swallow=(k==keys.space) redraw() else unlock() return end
elseif k==keys.backspace then buf=buf:sub(1,-2) redraw()
elseif k==(keys.delete or 211) then buf="" redraw()
elseif k==keys.enter or k==(keys.numPadEnter or 156) then
if submit() then unlock() return end
redraw()
elseif k==1 then stage="idle" buf="" msg="" redraw()
end
elseif n=="term_resize" or n=="monitor_resize" then
local nw,nh=realT.getSize()
root.reposition(1,1,nw,nh)
W,H=nw,nh
for _,w in ipairs(wins) do relayout(w) end
for _,w in ipairs(wins) do resume(w,{"term_resize"}) end
redraw()
elseif n=="webos_settings" then applySettings() redraw()
elseif n=="terminate" or n=="mouse_drag" or n=="mouse_up" or n=="mouse_scroll" or n=="key_up" then
else
for _,w in ipairs(wins) do resume(w,ev) end
end
end
end
local function loop()
lastInput=os.clock()
if settings.net~=false then for _,mn in ipairs(peripheral.getNames()) do if peripheral.getType(mn)=="modem" and not rednet.isOpen(mn) then pcall(rednet.open,mn) end end end
if settings.lockBoot~=false then lockScreen() end
if settings.autostart then local a0=appByFile(settings.autostart) if a0 then launchApp(a0) end end
while running do
if dirty then redrawAll() dirty=false end
local ev={rawPull()}
local n=ev[1]
if n=="monitor_touch" then
os.queueEvent("mouse_up",1,ev[3],ev[4])
ev={"mouse_click",1,ev[3],ev[4]} n="mouse_click"
end
if n=="rednet_message" and ev[4]=="webos-call" and type(ev[3])=="table" and ev[3].t=="ring" then
local has=false
for _,w in ipairs(wins) do if w.path=="/apps/call.lua" and not w.dead then has=true end end
local ca=appByFile("call")
if ca and not has then newWindow(ca,"/apps/call.lua",{"in",tostring(ev[2]),tostring(ev[3].name or "")}) dirty=true end
end
if n=="mouse_click" or n=="mouse_drag" or n=="mouse_scroll" or n=="key" or n=="char" or n=="paste" then lastInput=os.clock() end
if n=="key" then
if ev[2]==keys.leftCtrl or ev[2]==keys.rightCtrl then ctrlDown=true
elseif ev[2]==keys.l and ctrlDown and not overlay() then
lockScreen() dirty=true ev={"webos_lock"} n="webos_lock"
end
elseif n=="key_up" and (ev[2]==keys.leftCtrl or ev[2]==keys.rightCtrl) then ctrlDown=false end
if n=="mouse_click" then onClick(ev[2],ev[3],ev[4])
elseif n=="mouse_drag" then onDrag(ev[2],ev[3],ev[4])
elseif n=="mouse_up" then onUp(ev[2],ev[3],ev[4])
elseif n=="mouse_scroll" then onScroll(ev[2],ev[3],ev[4])
elseif n=="key" or n=="char" or n=="key_up" or n=="paste" then onKey(ev)
elseif n=="terminate" then
local t=topWin()
if t then t.dead=true dirty=true else running=false end
elseif n=="timer" and ev[2]==clockTimer then
clockTimer=os.startTimer(1)
local al=tonumber(settings.autoLock) or 0
if al>0 and not locked and os.clock()-lastInput>al*60 then lockScreen() dirty=true
else drawTaskbar() refreshCursor() end
elseif n=="term_resize" or n=="monitor_resize" then
local nw,nh=realT.getSize()
root.reposition(1,1,nw,nh)
W,H=nw,nh
for _,w in ipairs(wins) do relayout(w) end
for _,w in ipairs(wins) do resume(w,{"term_resize"}) end
dirty=true
elseif n=="webos_settings" then applySettings()
else
for _,w in ipairs(wins) do resume(w,ev) end
end
for _,w in ipairs(wins) do
if not w.started then w.started=true resume(w,{}) dirty=true end
end
for i=#wins,1,-1 do
if wins[i].dead then table.remove(wins,i) dirty=true end
end
end
end
palette(realT,true) palette(root,true)
term.redirect(root)
do
root.setBackgroundColor(colors.black) root.clear()
local cx,cy=math.floor(W/2),math.floor(H/2)-4
local sq=string.char(143)
root.setBackgroundColor(colors.black)
for r=0,1 do
root.setCursorPos(cx-5,cy+r) root.setTextColor(colors.blue) root.write(string.rep(sq,5))
root.setCursorPos(cx+1,cy+r) root.setTextColor(colors.cyan) root.write(string.rep(sq,5))
end
root.setTextColor(colors.white) root.setCursorPos(cx-3,cy+4) root.write("WebOS 11")
for i=1,14 do
local dots=""
for k=1,5 do dots=dots..((i%5+1==k) and "O " or ". ") end
root.setTextColor(colors.white) root.setCursorPos(cx-4,cy+7) root.write(dots)
sleep(0.13)
end
end
clockTimer=os.startTimer(1)
local ok,err=pcall(loop)
palette(root,false) palette(realT,false)
realT.setBackgroundColor(colors.black) realT.setTextColor(colors.white) realT.clear() realT.setCursorPos(1,1)
if realT~=native then native.setBackgroundColor(colors.black) native.clear() native.setCursorPos(1,1) end
term.redirect(native)
_G.webos_launch=nil _G.webos_title=nil _G.webos_tasks=nil _G.webos_kill=nil _G.webos_focus=nil
if not ok and err~="Terminated" then error(err,0) end
]=====]
DATA["apps/browser.lua"]=[=====[
local args={...}
local W,H=term.getSize()
local url,doc,links,wrapped,wrapW,top,hist,status=args[1] or "http://example.com","",{},{},0,1,{},"Ready"
local btns,running={},true
local title
local draw
local function ask(msg)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read()
end
local function resolve(h,base)
if h:match("^%a+://") then return h end
local scheme,host,path=base:match("^(%a+://)([^/]+)(.*)$")
if not scheme then return h end
if h:sub(1,2)=="//" then return scheme..h:sub(3) end
if h:sub(1,1)=="/" then return scheme..host..h end
return scheme..host..((path or ""):match("^(.*/)") or "/")..h
end
local function go(u,nohist)
if not u:match("^%a+://") then u="http://"..u end
if not nohist and url then hist[#hist+1]=url end
url=u top=1 wrapW=0 links={} title=nil
if not http then doc="The HTTP API is disabled on this computer." status="No HTTP" return end
status="Loading..." draw()
local ok,h,err=pcall(http.get,u)
if not ok or not h then doc="Error: "..tostring(ok and err or h) status="Failed" return end
local body=h.readAll() h.close()
title=body:match("<[tT][iI][tT][lL][eE]>%s*(.-)%s*</[tT][iI][tT][lL][eE]>")
if title and webos_title then webos_title(title:sub(1,20).." - Edge") end
body=body:gsub("[\128-\255]","?")
body=body:gsub("<[sS][cC][rR][iI][pP][tT].-</[sS][cC][rR][iI][pP][tT]>","")
body=body:gsub("<[sS][tT][yY][lL][eE].-</[sS][tT][yY][lL][eE]>","")
body=body:gsub("<[aA]%s[^>]-[hH][rR][eE][fF]%s*=%s*[\"']([^\"']*)[\"'][^>]*>(.-)</[aA]>",
function(hr,tx) links[#links+1]=resolve(hr,u) return tx.."["..#links.."]" end)
body=body:gsub("<[^>]*>",function(tg)
local t=tg:lower():match("^</?(%w+)")
if t=="br" or t=="p" or t=="div" or t=="li" or t=="tr" or t=="h1" or t=="h2" or t=="h3" or t=="title" then return "\n" end
return ""
end)
body=body:gsub("&nbsp;"," "):gsub("&lt;","<"):gsub("&gt;",">"):gsub("&quot;","\""):gsub("&#39;","'"):gsub("&amp;","&")
body=body:gsub("[ \t\r]+"," ")
local out,blank={},false
for l in (body.."\n"):gmatch("(.-)\n") do
l=l:match("^%s*(.-)%s*$")
if l=="" then if not blank then out[#out+1]="" blank=true end else out[#out+1]=l blank=false end
end
doc=table.concat(out,"\n") status="Done - "..#links.." links"
end
local function wrap()
wrapped={} wrapW=W
local width=W-1
for para in (doc.."\n"):gmatch("(.-)\n") do
if para=="" then wrapped[#wrapped+1]=""
else
local line=""
for word in para:gmatch("%S+") do
while #word>width do
if line~="" then wrapped[#wrapped+1]=line line="" end
wrapped[#wrapped+1]=word:sub(1,width) word=word:sub(width+1)
end
if line=="" then line=word
elseif #line+1+#word<=width then line=line.." "..word
else wrapped[#wrapped+1]=line line=word end
end
if line~="" then wrapped[#wrapped+1]=line end
end
end
end
local function back() if #hist>0 then go(table.remove(hist),true) end end
local function askUrl() local u=ask("Address:") if u~="" then go(u) end end
local function askLink() local n=tonumber(ask("Link number:")) if n and links[n] then go(links[n]) end end
local BMF="/.webos_bm"
local bms={}
if fs.exists(BMF) then local f=fs.open(BMF,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then bms=o end end
local function saveBm() local f=fs.open(BMF,"w") f.write(textutils.serialize(bms)) f.close() end
local function addBm()
for _,u in ipairs(bms) do if u==url then status="Already bookmarked" return end end
bms[#bms+1]=url saveBm() status="Bookmarked"
end
local function showBm()
while true do
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
term.write(" Bookmarks   (tap to open, x = delete, tap here to close)")
term.setBackgroundColor(colors.white)
for i,u in ipairs(bms) do
if i+1<H then
term.setTextColor(colors.black) term.setCursorPos(2,i+1) term.write(u:sub(1,W-6))
term.setTextColor(colors.red) term.setCursorPos(W-2,i+1) term.write("x")
end
end
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
if y==1 then return nil end
local u=bms[y-1]
if u then
if x>=W-3 then table.remove(bms,y-1) saveBm() else return u end
end
elseif e=="key" then return nil end
end
end
function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setCursorPos(1,1) term.clearLine()
term.setBackgroundColor(colors.white) term.setCursorPos(2,1)
term.write(" "..((title or url):sub(1,math.max(4,math.min(24,W-8)))).." ")
term.setBackgroundColor(colors.white) term.setCursorPos(1,2) term.clearLine()
local x=1
local function b(l,fn)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(x,2) term.write(" "..l.." ") btns[#btns+1]={x,#l+2,fn} x=x+#l+2
end
b("<",back) b("R",function() go(url,true) end)
local ax,aw=x+1,W-x-20
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(ax,2) term.write((" "..url..string.rep(" ",W)):sub(1,aw))
btns[#btns+1]={ax,aw,askUrl}
x=ax+aw+1
b("#",askLink)
b("*",addBm) b("B",function() local u=showBm() if u then go(u) end end)
b("^",function() top=math.max(1,top-5) end) b("v",function() top=math.min(math.max(1,#wrapped),top+5) end)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
if wrapW~=W then wrap() end
for i=0,H-4 do
local l=wrapped[top+i]
if l then term.setCursorPos(1,3+i) term.write(l) end
end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
term.setCursorPos(1,H) term.clearLine() term.write(" "..status:sub(1,W-2))
end
go(url,true)
while running do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
if c==2 then
for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() break end end
elseif c>=3 then
local l=wrapped[top+c-3]
if l then
for s,n,f in l:gmatch("()%[(%d+)%]()") do
if b>=s and b<f and links[tonumber(n)] then go(links[tonumber(n)]) break end
end
end
end
elseif e=="mouse_scroll" then top=math.max(1,math.min(math.max(1,#wrapped),top+a*3))
elseif e=="key" then
if a==keys.down then top=math.min(math.max(1,#wrapped),top+1) elseif a==keys.up then top=math.max(1,top-1)
elseif a==keys.pageDown then top=math.min(math.max(1,#wrapped),top+H-4)
elseif a==keys.pageUp then top=math.max(1,top-H+4) end
end
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear() term.setCursorPos(1,1)
]=====]
DATA["apps/calc.lua"]=[=====[
local W,H=term.getSize()
local expr,res,hexl,mode="","","",1
local ans,mem=0,0
local hist={}
local modes={"Standard","Scientific","Programmer","Statistics"}
local ext={{},
{"sin(","cos(","tan(","log(","ln(","sqrt(","pi","^","%","abs("},
{"AND(","OR(","XOR(","NOT(","SHL(","SHR(","0x","A","B","C","D","E","F",","},
{"mean(","sum(","med(","sd(","min(","max(","count(",",","abs(","sqrt("}}
local base={"MC","MR","M+","Ans","AC","7","8","9","/","<-","4","5","6","*","(","1","2","3","-",")","+/-","0",".","+","="}
local bt=bit32 or bit or {}
local env
env={sin=math.sin,cos=math.cos,tan=math.tan,ln=math.log,sqrt=math.sqrt,abs=math.abs,pi=math.pi,min=math.min,max=math.max,
log=function(x) return math.log(x)/math.log(10) end,
AND=bt.band,OR=bt.bor,XOR=bt.bxor,NOT=bt.bnot,SHL=bt.lshift,SHR=bt.rshift,
sum=function(...) local t=0 for _,v in ipairs({...}) do t=t+v end return t end,
count=function(...) return select("#",...) end,
mean=function(...) return env.sum(...)/select("#",...) end,
med=function(...)
local t={...} table.sort(t)
local n=#t
if n%2==1 then return t[(n+1)/2] end
return (t[n/2]+t[n/2+1])/2
end,
sd=function(...)
local m,s=env.mean(...),0
for _,v in ipairs({...}) do s=s+(v-m)^2 end
return math.sqrt(s/select("#",...))
end}
local function compile(src)
if setfenv and loadstring then
local f,e=loadstring(src,"=calc")
if f then setfenv(f,env) end
return f,e
end
return load(src,"=calc","t",env)
end
local function eval()
hexl=""
local f=compile("return "..expr)
if not f then res="Syntax error" return end
local ok,v=pcall(f)
if not ok or type(v)~="number" then res="Error" return end
res=tostring(v) ans=v
table.insert(hist,1,expr.." = "..res)
if #hist>3 then table.remove(hist) end
if mode==3 and v==math.floor(v) and v>=0 then
local n=v%4294967296
local b=""
for i=31,0,-1 do b=b..tostring(math.floor(n/2^i)%2) end
b=b:gsub("^0+","")
if b=="" then b="0" end
hexl=string.format("HEX %X  OCT %o  BIN %s",n,n,b)
end
end
local function press(l)
if l=="AC" then expr,res,hexl="","",""
elseif l=="<-" then expr=expr:sub(1,-2)
elseif l=="=" then eval()
elseif l=="MC" then mem=0
elseif l=="MR" then expr=expr..tostring(mem)
elseif l=="M+" then local v=tonumber(res) if v then mem=mem+v end
elseif l=="Ans" then expr=expr..tostring(ans)
elseif l=="+/-" then if expr:sub(1,1)=="-" then expr=expr:sub(2) else expr="-"..expr end
else expr=expr..l end
end
local btns={}
local function cell(x,y,w,label,fn,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg or colors.black)
local pad=math.floor((w-#label)/2)
term.setCursorPos(x,y) term.write(string.rep(" ",pad)..label..string.rep(" ",w-pad-#label))
btns[#btns+1]={x,y,w,fn}
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black) term.clear()
term.setCursorPos(2,1) term.write("= "..modes[mode])
btns[#btns+1]={1,1,20,function() mode=mode%4+1 res,hexl="","" end}
if mem~=0 then term.setTextColor(colors.blue) term.setCursorPos(W-9,1) term.write("M = "..tostring(mem):sub(1,6)) end
term.setTextColor(colors.gray)
local h=hist[1] or ""
term.setCursorPos(math.max(2,W-#h-1),2) term.write(h:sub(-(W-3)))
term.setTextColor(colors.black)
term.setCursorPos(math.max(2,W-#expr-1),3) term.write(expr:sub(-(W-3)))
term.setTextColor(colors.blue)
term.setCursorPos(math.max(2,W-#res-1),4) term.write(res)
term.setTextColor(colors.gray) term.setCursorPos(2,5) term.write(hexl:sub(1,W-2))
local bw=math.floor((W-1)/5)-1
local rows=math.ceil(#ext[mode]/5)+5
local stride=(7+(rows-1)*2<=H) and 2 or 1
local y=7
local function grid(list)
for i,l in ipairs(list) do
local bg,fg=colors.white,colors.black
if l=="=" then bg,fg=colors.blue,colors.white
elseif l=="MC" or l=="MR" or l=="M+" or l=="Ans" then bg,fg=colors.gray,colors.white
elseif not l:match("^[%d%.]$") then bg=colors.lightBlue end
cell(2+((i-1)%5)*(bw+1),y+math.floor((i-1)/5)*stride,bw,l,function() press(l) end,bg,fg)
end
y=y+math.ceil(#list/5)*stride
end
grid(ext[mode]) grid(base)
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="char" then if a~=" " then expr=expr..a end
elseif e=="key" then
if a==keys.enter then eval() elseif a==keys.backspace then press("<-") end
elseif e=="mouse_click" then
for _,bt2 in ipairs(btns) do
if c==bt2[2] and b>=bt2[1] and b<bt2[1]+bt2[3] then bt2[4]() break end
end
end
end
]=====]
DATA["apps/calendar.lua"]=[=====[
local W,H=term.getSize()
local FILE="/.webos_cal"
local notes={}
if fs.exists(FILE) then local f=fs.open(FILE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then notes=o end end
local function save() local f=fs.open(FILE,"w") f.write(textutils.serialize(notes)) f.close() end
local function leap(y) return (y%4==0 and y%100~=0) or y%400==0 end
local function dim(y,m) return ({31,leap(y) and 29 or 28,31,30,31,30,31,31,30,31,30,31})[m] end
local function dow(y,m,d)
local t={0,3,2,5,0,3,5,1,4,6,2,4}
if m<3 then y=y-1 end
return (y+math.floor(y/4)-math.floor(y/100)+math.floor(y/400)+t[m]+d)%7
end
local ok,now=pcall(os.date,"*t")
if not ok or type(now)~="table" then now={year=2026,month=1,day=1} end
local ty,tmn,td=now.year,now.month,now.day
local y,m,sel=ty,tmn,td
local MN={"January","February","March","April","May","June","July","August","September","October","November","December"}
local btns={}
local function key() return y.."-"..m.."-"..sel end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
local function b(x,yy,w,h,label,fn,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg or colors.white)
for r=0,h-1 do term.setCursorPos(x,yy+r) term.write(string.rep(" ",w)) end
term.setCursorPos(x+math.floor((w-#label)/2),yy) term.write(label)
btns[#btns+1]={x,yy,w,h,fn}
end
b(2,1,5,1," < ",function() m=m-1 if m<1 then m=12 y=y-1 end sel=1 end,colors.gray)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(9,1) term.write(MN[m].." "..y)
b(30,1,5,1," > ",function() m=m+1 if m>12 then m=1 y=y+1 end sel=1 end,colors.gray)
term.setTextColor(colors.lightGray)
for i,d in ipairs({"Sun","Mon","Tue","Wed","Thu","Fri","Sat"}) do term.setCursorPos(2+(i-1)*5+1,3) term.write(d) end
local first=dow(y,m,1)
for d=1,dim(y,m) do
local idx=first+d-1
local cx,cy=2+(idx%7)*5,4+math.floor(idx/7)*2
local isToday=(y==ty and m==tmn and d==td)
local bg=isToday and colors.blue or (d==sel and colors.gray or colors.black)
term.setBackgroundColor(bg) term.setTextColor(colors.white)
term.setCursorPos(cx,cy) term.write(string.format(" %2d%s ",d,notes[y.."-"..m.."-"..d] and "*" or " "))
btns[#btns+1]={cx,cy,5,2,function() sel=d end}
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H-1) term.write(sel.." "..MN[m]..": "..(notes[key()] or "(no note)"):sub(1,W-14))
b(W-10,H-1,10,1,"Edit note",function()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,H) term.clearLine() term.write("Note: ")
local s=read()
if s=="" then notes[key()]=nil else notes[key()]=s end
save()
end,colors.blue)
end
while true do
draw()
local e,a,x,yy=os.pullEvent()
if e=="mouse_click" then
for i=#btns,1,-1 do
local bt=btns[i]
if x>=bt[1] and x<bt[1]+bt[3] and yy>=bt[2] and yy<bt[2]+bt[4] then bt[5]() break end
end
end
end
]=====]
DATA["apps/clock.lua"]=[=====[
local W,H=term.getSize()
local tab=1
local btns={}
local sw={run=false,t0=0,acc=0,laps={}}
local tm={len=300,run=false,t0=0,acc=0}
local FONT={["0"]={"###","# #","# #","# #","###"},["1"]={" # ","## "," # "," # ","###"},["2"]={"###","  #","###","#  ","###"},
["3"]={"###","  #","###","  #","###"},["4"]={"# #","# #","###","  #","  #"},["5"]={"###","#  ","###","  #","###"},
["6"]={"###","#  ","###","# #","###"},["7"]={"###","  #","  #","  #","  #"},["8"]={"###","# #","###","# #","###"},
["9"]={"###","# #","###","  #","###"},[":"]={"   "," # ","   "," # ","   "}}
local function big(str,x,y,col)
term.setBackgroundColor(col)
for i=1,#str do
local g=FONT[str:sub(i,i)]
for r=1,5 do for c=1,3 do
if g[r]:sub(c,c)=="#" then term.setCursorPos(x+(i-1)*8+(c-1)*2,y+r-1) term.write("  ") end
end end
end
end
local function button(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.gray) term.setTextColor(fg or colors.white)
term.setCursorPos(x,y) term.write(" "..label.." ") btns[#btns+1]={x,y,#label+2,fn}
return x+#label+3
end
local function fmt(s) return string.format("%02d:%02d.%d",math.floor(s/60),math.floor(s%60),math.floor((s*10)%10)) end
local function swTime() return sw.acc+(sw.run and os.clock()-sw.t0 or 0) end
local function tmLeft() return math.max(0,tm.len-(tm.acc+(tm.run and os.clock()-tm.t0 or 0))) end
local rang=false
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
local x=2
x=button(x,1,"Clock",function() tab=1 end,tab==1 and colors.blue or colors.gray)
x=button(x,1,"Stopwatch",function() tab=2 end,tab==2 and colors.blue or colors.gray)
button(x,1,"Timer",function() tab=3 end,tab==3 and colors.blue or colors.gray)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
if tab==1 then
local ok,t=pcall(os.time,"local")
if not ok then t=os.time() end
local h=math.floor(t) local m=math.floor((t-h)*60) local s=math.floor(((t-h)*60-m)*60)
big(string.format("%02d:%02d",h,m),math.floor((W-39)/2)+1,4,colors.cyan)
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
local d=select(2,pcall(os.date,"%A  %d/%m/%Y"))
term.setCursorPos(math.floor((W-12)/2),11) term.write(string.format("seconds  %02d",s))
if type(d)=="string" then term.setCursorPos(math.floor((W-#d)/2),13) term.write(d) end
elseif tab==2 then
local s=fmt(swTime())
term.setTextColor(colors.cyan) term.setCursorPos(math.floor((W-#s)/2),4) term.write(s)
local bx=2
bx=button(bx,6,sw.run and "Stop" or "Start",function()
if sw.run then sw.acc=swTime() sw.run=false else sw.t0=os.clock() sw.run=true end end,sw.run and colors.red or colors.green)
bx=button(bx,6,"Lap",function() if sw.run then table.insert(sw.laps,1,fmt(swTime())) end end)
button(bx,6,"Reset",function() sw={run=false,t0=0,acc=0,laps={}} end)
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
for i,l in ipairs(sw.laps) do if 8+i<=H then term.setCursorPos(3,8+i) term.write("Lap "..(#sw.laps-i+1).."   "..l) end end
else
local left=tmLeft()
local s=string.format("%02d:%02d",math.floor(left/60),math.floor(left%60))
big(s,math.floor((W-39)/2)+1,3,left<=0 and colors.red or colors.lime)
local bx=2
bx=button(bx,10,"-1m",function() if not tm.run then tm.len=math.max(60,tm.len-60) end end)
bx=button(bx,10,"+1m",function() if not tm.run then tm.len=tm.len+60 end end)
bx=button(bx,10,"+10s",function() if not tm.run then tm.len=tm.len+10 end end)
bx=button(bx,12,tm.run and "Pause" or "Start",function()
if tm.run then tm.acc=tm.acc+os.clock()-tm.t0 tm.run=false else tm.t0=os.clock() tm.run=true rang=false end end,tm.run and colors.red or colors.green)
button(bx,12,"Reset",function() tm.run=false tm.acc=0 rang=false end)
if left<=0 and tm.run then
term.setBackgroundColor(colors.black) term.setTextColor(colors.red)
term.setCursorPos(math.floor((W-8)/2),15) term.write("TIME  UP!")
end
end
end
local t=os.startTimer(0.2)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==t then
t=os.startTimer(0.2)
if tm.run and tmLeft()<=0 and not rang then
rang=true
local sp=peripheral.find("speaker")
if sp then for i=1,3 do sp.playNote("bell",2,12+i*3) end end
end
elseif e=="mouse_click" then
for _,bt in ipairs(btns) do if c==bt[2] and b>=bt[1] and b<bt[1]+bt[3] then bt[4]() break end end
end
end
]=====]
DATA["apps/cmd.lua"]=[=====[
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear() term.setCursorPos(1,1)
print("WebOS Terminal   -   type exit to close")
print("")
shell.run("shell")
]=====]
DATA["apps/connect4.lua"]=[=====[
local function openModem()
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then
if not rednet.isOpen(n) then rednet.open(n) end
return true
end
end
return false
end
local function lobby(proto,maxP,title)
local W,H=term.getSize()
local me=os.getComputerID()
local state,players,hostId,msg="menu",{me},nil,""
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setCursorPos(2,2) term.write(title.." - Multiplayer")
local function b(y,l,name,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(2,y) term.write(" "..l..string.rep(" ",19-#l)) btns[#btns+1]={y,name}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
if state=="menu" then
b(5,"Host a game","host",colors.blue,colors.white)
b(7,"Join a game","join",colors.lightGray,colors.black)
b(9,"Back","back",colors.lightGray,colors.black)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,12) term.write("Each player needs a modem. In CraftOS-PC:")
term.setCursorPos(2,13) term.write("attach top wireless_modem")
else
term.setCursorPos(2,4) term.write(state=="host" and "Waiting for players ("..#players.."/"..maxP..")" or "Joined. Waiting for the host to start...")
for i,id in ipairs(players) do
term.setCursorPos(4,5+i) term.write("Player "..i..(id==me and " (you)" or " (computer "..id..")"))
end
if state=="host" then b(12,"Start game","start",#players>=2 and colors.blue or colors.lightGray,#players>=2 and colors.white or colors.gray) end
b(14,"Cancel","cancel",colors.lightGray,colors.black)
end
if msg~="" then term.setBackgroundColor(colors.white) term.setTextColor(colors.red) term.setCursorPos(2,H-1) term.write(msg:sub(1,W-2)) end
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local act
for _,bn in ipairs(btns) do if c==bn[1] and b>=2 and b<=22 then act=bn[2] end end
if act=="host" then
if not openModem() then msg="No modem found." else
rednet.host(proto,"room"..me) state="host" players={me} msg=""
end
elseif act=="join" then
if not openModem() then msg="No modem found." else
msg="Searching..." draw()
local ids={rednet.lookup(proto)}
if #ids==0 then msg="No games found. Ask a friend to host first."
else hostId=ids[1] rednet.send(hostId,{t="join"},proto) state="join" msg="" end
end
elseif act=="start" and #players>=2 then
local seed=math.floor(os.clock()*1000+me)%100000
for _,id in ipairs(players) do
if id~=me then rednet.send(id,{t="start",players=players,seed=seed},proto) end
end
rednet.unhost(proto)
return {host=true,hostId=me,players=players,seed=seed,me=1}
elseif act=="cancel" or act=="back" then
if state=="host" then rednet.unhost(proto) end
return nil
end
elseif e=="rednet_message" and c==proto and type(b)=="table" then
local from,m=a,b
if state=="host" and m.t=="join" then
local have=false
for _,id in ipairs(players) do if id==from then have=true end end
if not have and #players<maxP then players[#players+1]=from end
for _,id in ipairs(players) do if id~=me then rednet.send(id,{t="plist",players=players},proto) end end
elseif state=="join" then
if m.t=="plist" then players=m.players
elseif m.t=="start" then
local idx=1
for i,id in ipairs(m.players) do if id==me then idx=i end end
return {host=false,hostId=hostId,players=m.players,seed=m.seed,me=idx}
end
end
end
end
end
local function indexOf(list,id) for i,v in ipairs(list) do if v==id then return i end end end
local ROWS,COLS=6,7
local proto="webos-c4"
local cfg=lobby(proto,2,"Connect Four")
if not cfg then return end
local me=os.getComputerID()
local isHost=cfg.host
local other
for _,id in ipairs(cfg.players) do if id~=me then other=id end end
local myP=isHost and 1 or 2
local W,H=term.getSize()
local st
local function reset()
st={board={},turn=1,win=nil}
for r=1,ROWS do st.board[r]={} for c=1,COLS do st.board[r][c]=0 end end
end
reset()
local function check(r,c,p)
for _,d in ipairs({{1,0},{0,1},{1,1},{1,-1}}) do
local n=1
for s=-1,1,2 do
local rr,cc=r+d[1]*s,c+d[2]*s
while rr>=1 and rr<=ROWS and cc>=1 and cc<=COLS and st.board[rr][cc]==p do
n=n+1 rr=rr+d[1]*s cc=cc+d[2]*s
end
end
if n>=4 then return true end
end
return false
end
local function drop(col,p)
if st.win or st.turn~=p or col<1 or col>COLS then return end
for r=ROWS,1,-1 do
if st.board[r][col]==0 then
st.board[r][col]=p
if check(r,col,p) then st.win=p
else
local full=true
for c=1,COLS do if st.board[1][c]==0 then full=false end end
if full then st.win=0 end
end
st.turn=3-p
return
end
end
end
local function send() rednet.send(other,{t="st",board=st.board,turn=st.turn,win=st.win},proto) end
local function play(col)
if isHost then drop(col,1) send() else rednet.send(other,{t="drop",col=col},proto) end
end
local btns={}
local function draw()
W,H=term.getSize() btns={}
local ox=math.floor((W-COLS*5)/2)+1
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
local msg
if st.win==0 then msg="Draw!" elseif st.win then msg=(st.win==myP) and "You win!" or "You lose"
elseif st.turn==myP then msg="Your turn" else msg="Opponent's turn" end
term.setCursorPos(2,1) term.write("Connect Four   You are "..(myP==1 and "RED" or "YELLOW").."   "..msg)
for c=1,COLS do
term.setTextColor(colors.lightGray) term.setCursorPos(ox+(c-1)*5+2,2) term.write(tostring(c))
btns[#btns+1]={ox+(c-1)*5,2,5,2+ROWS*2,c}
end
for r=1,ROWS do for c=1,COLS do
local v=st.board[r][c]
local x,y=ox+(c-1)*5,3+(r-1)*2
for k=0,1 do
term.setCursorPos(x,y+k)
term.setBackgroundColor(colors.blue) term.write(" ")
term.setBackgroundColor(v==1 and colors.red or v==2 and colors.yellow or colors.black) term.write("   ")
term.setBackgroundColor(colors.blue) term.write(" ")
end
end end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write((st.win~=nil and isHost) and "Press R for a rematch" or "Tap a column   Q quit")
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="key" then
if a==keys.q then break
elseif a==keys.r and isHost and st.win~=nil then reset() send()
elseif a>=keys.one and a<=keys.seven then play(a-keys.one+1) end
elseif e=="mouse_click" then
for _,bt in ipairs(btns) do
if b>=bt[1] and b<bt[1]+bt[3] and c>=bt[2] and c<bt[2]+bt[4] then play(bt[5]) break end
end
elseif e=="rednet_message" and c==proto and type(b)=="table" then
if isHost and b.t=="drop" then drop(b.col,2) send()
elseif not isHost and b.t=="st" then st={board=b.board,turn=b.turn,win=b.win} end
end
end
]=====]
DATA["apps/converter.lua"]=[=====[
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
]=====]
DATA["apps/devices.lua"]=[=====[
local W,H=term.getSize()
local top,sel=1,1
local names={}
local btns={}
local function refresh() names=peripheral.getNames() table.sort(names) end
local function button(x,y,w,h,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.gray) term.setTextColor(fg or colors.white)
for r=0,h-1 do term.setCursorPos(x,y+r) term.write(string.rep(" ",w)) end
term.setCursorPos(x+math.floor((w-#label)/2),y+math.floor((h-1)/2)) term.write(label)
btns[#btns+1]={x,y,w,h,fn}
end
local function detail(n)
local t=peripheral.getType(n)
local out={"Type: "..tostring(t)}
local function try(label,fn) local ok,v=pcall(fn) if ok and v~=nil then out[#out+1]=label..tostring(v) end end
if t=="modem" then
try("Wireless: ",function() return peripheral.call(n,"isWireless") end)
try("Rednet open: ",function() return rednet.isOpen(n) end)
elseif t=="monitor" then
try("Size: ",function() local w,h=peripheral.call(n,"getSize") return w.."x"..h end)
try("Colour: ",function() return peripheral.call(n,"isColor") end)
elseif t=="tape_drive" then
try("Ready: ",function() return peripheral.call(n,"isReady") end)
try("Label: ",function() return peripheral.call(n,"getLabel") end)
try("Size (bytes): ",function() return peripheral.call(n,"getSize") end)
elseif t=="drive" then
try("Disk: ",function() return peripheral.call(n,"isDiskPresent") end)
try("Audio disc: ",function() return peripheral.call(n,"hasAudio") end)
end
return out
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Devices ("..#names..")")
button(W-9,1,8,1,"Refresh",function() refresh() end,colors.blue)
button(W-14,1,4,1,"^",function() top=math.max(1,top-4) end)
button(W-19,1,4,1,"v",function() top=math.min(math.max(1,#names),top+4) end)
local rows=H-8
for k=0,rows-1 do
local i=top+k
local n=names[i]
if n then
local on=i==sel
term.setBackgroundColor(on and colors.blue or colors.black)
term.setTextColor(on and colors.white or colors.lightGray)
term.setCursorPos(1,3+k) term.clearLine()
term.setCursorPos(3,3+k) term.write((n.."   "..tostring(peripheral.getType(n))):sub(1,W-4))
btns[#btns+1]={1,3+k,W,1,function() sel=i end}
end
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
local n=names[sel]
if n then
term.setCursorPos(2,H-4) term.write(n)
term.setTextColor(colors.lightGray)
for k,l in ipairs(detail(n)) do if k<=4 then term.setCursorPos(2,H-4+k) term.write(l:sub(1,W-3)) end end
else
term.setTextColor(colors.lightGray) term.setCursorPos(2,3) term.write("Nothing attached. CraftOS-PC: attach left speaker")
end
end
refresh()
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for _,bt in ipairs(btns) do
if x>=bt[1] and x<bt[1]+bt[3] and y>=bt[2] and y<bt[2]+bt[4] then bt[5]() break end
end
elseif e=="peripheral" or e=="peripheral_detach" then refresh()
elseif e=="key" then
if a==keys.down and sel<#names then sel=sel+1 elseif a==keys.up and sel>1 then sel=sel-1 end
end
end
]=====]
DATA["apps/explorer.lua"]=[=====[
local W,H=term.getSize()
local cwd,items,sel,top,last="",{},0,1,0
local clip,sortBy,confirm=nil,"name",nil
local btns={}
local function launch(path,...)
if webos_launch then webos_launch(path,fs.getName(path),...)
elseif multishell then
local id=multishell.launch({shell=shell,multishell=multishell},path,...)
if id then multishell.setFocus(id) end
else shell.run(path,...) end
end
local function ext(n) return (n:match("%.(%w+)$") or ""):lower() end
local function refresh()
items={}
local ok,list=pcall(fs.list,cwd)
if not ok then list={} end
table.sort(list,function(a,b)
local pa,pb=fs.combine(cwd,a),fs.combine(cwd,b)
local da,db=fs.isDir(pa),fs.isDir(pb)
if da~=db then return da end
if sortBy=="size" then return fs.getSize(pa)>fs.getSize(pb) end
if sortBy=="type" and ext(a)~=ext(b) then return ext(a)<ext(b) end
return a:lower()<b:lower()
end)
for _,n in ipairs(list) do items[#items+1]={name=n,dir=fs.isDir(fs.combine(cwd,n))} end
sel,top,confirm=0,1,nil
end
local function ask(msg)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read()
end
local function openItem(i)
local it=items[i]
local p=fs.combine(cwd,it.name)
if it.dir then cwd=p refresh() return end
local e=ext(it.name)
if e=="nfp" then launch("/apps/paint.lua",p)
elseif e=="mus" or e=="dfpwm" then launch("/apps/media.lua",p)
elseif e=="wp" then launch("/apps/wordpad.lua",p)
elseif e=="lua" then launch("/"..p)
else launch("/apps/notepad.lua",p) end
end
local function up() if cwd~="" then cwd=fs.getDir(cwd) if cwd==".." then cwd="" end refresh() end end
local function cur() if sel>0 then return items[sel],fs.combine(cwd,items[sel].name) end end
local function doPaste()
if not clip then return end
local dest=fs.combine(cwd,fs.getName(clip.path))
if fs.exists(dest) then dest=dest.." copy" end
pcall(clip.cut and fs.move or fs.copy,clip.path,dest)
if clip.cut then clip=nil end
refresh()
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
local x=1
local function b(l,fn,y,bg)
term.setBackgroundColor(bg or colors.white) term.setTextColor(colors.black)
term.setCursorPos(x,y or 1) term.write(" "..l.." ") btns[#btns+1]={x,y or 1,#l+2,fn} x=x+#l+2
end
b("<",up)
b("+Dir",function() local n=ask("New folder:") if n~="" then fs.makeDir(fs.combine(cwd,n)) refresh() end end)
b("+File",function() local n=ask("New file:") if n~="" then local f=fs.open(fs.combine(cwd,n),"w") if f then f.close() end refresh() end end)
b("Ren",function() local it,p=cur() if it then local n=ask("Rename to:") if n~="" then fs.move(p,fs.combine(cwd,n)) refresh() end end end)
b("Del",function() local it,p=cur() if it then if confirm==it.name then fs.delete(p) refresh() else confirm=it.name end end end,1,confirm and colors.lightBlue or nil)
b("Copy",function() local it,p=cur() if it then clip={path=p,cut=false} end end)
b("Cut",function() local it,p=cur() if it then clip={path=p,cut=true} end end)
b("Paste",doPaste,1,clip and colors.lightBlue or nil)
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,2) term.clearLine()
term.setBackgroundColor(colors.white)
local crumb=cwd:gsub("/"," > ")
term.setCursorPos(2,2) term.write((" This PC"..(cwd~="" and " > "..crumb or "")..string.rep(" ",W)):sub(1,W-20))
x=W-17
b("Sort:"..sortBy,function() sortBy=(sortBy=="name" and "size") or (sortBy=="size" and "type") or "name" refresh() end,2,colors.lightGray)
b("^",function() top=math.max(1,top-5) end,2,colors.lightGray)
b("v",function() top=math.min(math.max(1,#items),top+5) end,2,colors.lightGray)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(1,3) term.clearLine() term.write("   Name") term.setCursorPos(W-5,3) term.write("Size")
for k=0,H-5 do
local i=top+k
local it=items[i]
if it then
local bg=i==sel and colors.lightBlue or colors.white
term.setBackgroundColor(bg) term.setCursorPos(1,4+k) term.clearLine()
term.setBackgroundColor(it.dir and colors.yellow or colors.cyan)
term.setCursorPos(2,4+k) term.write("  ")
term.setBackgroundColor(bg) term.setTextColor(colors.black)
term.setCursorPos(5,4+k) term.write(it.name:sub(1,W-14))
if not it.dir then
local s=tostring(fs.getSize(fs.combine(cwd,it.name)))
term.setTextColor(colors.gray) term.setCursorPos(W-#s,4+k) term.write(s)
end
btns[#btns+1]={1,4+k,W,function()
if sel==i and os.clock()-last<0.8 then openItem(i) else sel=i confirm=nil end
last=os.clock()
end}
end
end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
term.setCursorPos(1,H) term.clearLine()
local it=items[sel]
local info=" "..#items.." items"
if confirm then info=" Tap Del again to delete "..confirm
elseif it then info=" "..it.name..(it.dir and "  (folder)" or ("  "..fs.getSize(fs.combine(cwd,it.name)).." bytes  ."..ext(it.name))) end
if clip then info=info.."   ["..(clip.cut and "cut" or "copied").."]" end
term.write(info:sub(1,W))
end
refresh()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for i=#btns,1,-1 do
local bt=btns[i]
if bt[2]==c or (#bt==4 and bt[2]==c) then
local w=bt[3]
if #bt==4 then
if b>=bt[1] and b<bt[1]+w then bt[4]() break end
end
end
end
elseif e=="mouse_scroll" then top=math.max(1,math.min(math.max(1,#items),top+a))
elseif e=="key" then
if a==keys.down and sel<#items then sel=sel+1 if sel>=top+H-4 then top=top+1 end
elseif a==keys.up and sel>1 then sel=sel-1 if sel<top then top=sel end
elseif a==keys.enter and sel>0 then openItem(sel)
elseif a==keys.backspace then up()
elseif a==keys.delete then local it,p=cur() if it then if confirm==it.name then fs.delete(p) refresh() else confirm=it.name end end end
end
end
]=====]
DATA["apps/freecell.lua"]=[=====[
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
local KIND="freecell"
local function newGame()
local g={piles={}}
local function np(t,c) local p={t=t,c=c,cards={}} g.piles[#g.piles+1]=p return p end
local d=newDeck()
for c=1,4 do np("cell",c) end
for c=5,8 do np("found",c) end
local tabs={}
for c=1,8 do tabs[c]=np("tab",c) end
for i=1,52 do local x=d[i] x.up=true local p=tabs[(i-1)%8+1] p.cards[#p.cards+1]=x end
function g.pick(p,i)
if p.t=="cell" then return #p.cards==1 end
if p.t=="tab" then return seqOK(p,i,false) end
return false
end
function g.drop(sp,i,dp)
if sp==dp then return false end
local c,n=sp.cards[i],#sp.cards-i+1
if dp.t=="cell" then return n==1 and #dp.cards==0 end
if dp.t=="found" then return n==1 and fitsF(dp,c) end
if dp.t=="tab" then
local t=top(dp)
if t and not (t.r==c.r+1 and red(t)~=red(c)) then return false end
local fc,ec=0,0
for _,p in ipairs(g.piles) do
if p.t=="cell" and #p.cards==0 then fc=fc+1
elseif p.t=="tab" and #p.cards==0 and p~=dp then ec=ec+1 end
end
return n<=(fc+1)*2^ec
end
return false
end
function g.won() local n=0 for _,p in ipairs(g.piles) do if p.t=="found" then n=n+#p.cards end end return n==52 end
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
]=====]
DATA["apps/game2048.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local btns={}
local function button(x,y,w,h,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.blue) term.setTextColor(fg or colors.white)
for r=0,h-1 do term.setCursorPos(x,y+r) term.write(string.rep(" ",w)) end
term.setCursorPos(x+math.floor((w-#label)/2),y+math.floor((h-1)/2)) term.write(label)
btns[#btns+1]={x,y,w,h,fn}
end
local function hit(mx,my)
for _,bt in ipairs(btns) do
if mx>=bt[1] and mx<bt[1]+bt[3] and my>=bt[2] and my<bt[2]+bt[4] then bt[5]() return true end
end
return false
end
local N=4
local W,H=term.getSize()
local b,score,over
local best=HS.get("game2048")
local TC={[0]={colors.gray,colors.gray},[2]={colors.white,colors.black},[4]={colors.yellow,colors.black},
[8]={colors.orange,colors.black},[16]={colors.red,colors.white},[32]={colors.pink,colors.black},
[64]={colors.magenta,colors.white},[128]={colors.lime,colors.black},[256]={colors.green,colors.white},
[512]={colors.cyan,colors.black},[1024]={colors.blue,colors.white},[2048]={colors.purple,colors.white}}
local function spawn()
local e={}
for r=1,N do for c=1,N do if b[r][c]==0 then e[#e+1]={r,c} end end end
if #e>0 then local p=e[math.random(#e)] b[p[1]][p[2]]=math.random()<0.9 and 2 or 4 end
end
local function reset()
b={} for r=1,N do b[r]={} for c=1,N do b[r][c]=0 end end
score,over=0,false spawn() spawn()
end
local function slide(line)
local out={}
for j=1,N do if line[j]~=0 then out[#out+1]=line[j] end end
local res,gain,i={},0,1
while i<=#out do
if out[i+1] and out[i]==out[i+1] then res[#res+1]=out[i]*2 gain=gain+out[i]*2 i=i+2
else res[#res+1]=out[i] i=i+1 end
end
while #res<N do res[#res+1]=0 end
return res,gain
end
local function pos(dir,k,j)
if dir==1 then return k,j elseif dir==2 then return k,N+1-j elseif dir==3 then return j,k end
return N+1-j,k
end
local function canMove()
for r=1,N do for c=1,N do
if b[r][c]==0 then return true end
if c<N and b[r][c]==b[r][c+1] then return true end
if r<N and b[r][c]==b[r+1][c] then return true end
end end
return false
end
local function move(dir)
if over then return end
local moved=false
for k=1,N do
local line={}
for j=1,N do local r,c=pos(dir,k,j) line[j]=b[r][c] end
local res,g=slide(line)
score=score+g
for j=1,N do
local r,c=pos(dir,k,j)
if b[r][c]~=res[j] then moved=true b[r][c]=res[j] end
end
end
if score>best then best=score HS.set("game2048",best) end
if moved then spawn() end
if not canMove() then over=true end
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("2048   Score "..score.."   Best "..best..(over and "   GAME OVER" or ""))
for r=1,N do for c=1,N do
local v=b[r][c]
local col=TC[v] or {colors.black,colors.white}
local x,y=2+(c-1)*8,2+(r-1)*3
term.setBackgroundColor(col[1]) term.setTextColor(col[2])
term.setCursorPos(x,y) term.write(string.rep(" ",7))
term.setCursorPos(x,y+1) term.write(string.rep(" ",7))
if v>0 then local s=tostring(v) term.setCursorPos(x+math.floor((7-#s)/2),y) term.write(s) end
end end
button(40,3,5,2,"^",function() move(3) end)
button(34,6,5,2,"<",function() move(1) end)
button(46,6,5,2,">",function() move(2) end)
button(40,9,5,2,"v",function() move(4) end)
button(34,12,8,2,"New",reset,colors.gray)
end
reset()
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="key" then
if a==keys.left or a==keys.a then move(1) elseif a==keys.right or a==keys.d then move(2)
elseif a==keys.up or a==keys.w then move(3) elseif a==keys.down or a==keys.s then move(4)
elseif a==keys.r then reset() end
elseif e=="mouse_click" then hit(x,y) end
end
]=====]
DATA["apps/games.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end}
local W,H=term.getSize()
local games={
{"Solitaire","solitaire",colors.green,"A",""},{"FreeCell","freecell",colors.brown,"F",""},
{"Spider","spider",colors.pink,"S",""},{"Minesweeper","minesweeper",colors.lime,"*",""},
{"Snake","snake",colors.lime,"S",""},{"2048","game2048",colors.orange,"2",""},
{"Tetris","tetris",colors.purple,"T",""},{"Memory","memory",colors.pink,"?",""},
{"Wordle","wordle",colors.green,"W",""},{"Lights Out","lightsout",colors.yellow,"L",""},
{"Hangman","hangman",colors.red,"H",""},{"Breakout","breakout",colors.orange,"B",""},
{"Flappy","flappy",colors.yellow,"F",""},{"Tic-Tac-Toe","ttt",colors.pink,"X",""},
{"Simon","simon",colors.magenta,"S",""},{"15 Puzzle","puzzle15",colors.blue,"1",""},
{"Dodge","dodge",colors.red,"D",""},{"Catch","catch",colors.yellow,"C",""},
{"Sudoku","sudoku",colors.blue,"9",""},{"Reversi","reversi",colors.green,"R",""},{"Maze","maze",colors.brown,"M",""},{"Whack-a-Mole","whack",colors.orange,"W",""},{"Typing Test","typing",colors.cyan,"T",""},{"Mastermind","mastermind",colors.purple,"M",""},{"Invaders","spaceinv",colors.red,"I",""},{"Blackjack","blackjack",colors.green,"J",""},{"Dino Run","dino",colors.lime,"D",""},{"Sokoban","sokoban",colors.orange,"S",""},{"Slots","slots",colors.yellow,"7",""},{"Coin Miner","clicker",colors.yellow,"$",""},{"Life","life",colors.green,"L",""},{"tttmp","Tic-Tac-Toe MP",colors.pink,"X","MP"},{"reversimp","Reversi MP",colors.green,"R","MP"},{"rps","Rock Paper Scissors",colors.orange,"P","MP"},{"wordlemp","Wordle Race",colors.green,"W","MP"},
{"Soccer","soccer",colors.lime,"O","MP"},{"Racing","racing",colors.red,"R","MP"},
{"Pong","pong",colors.cyan,"P","MP"},{"Connect4","connect4",colors.yellow,"4","MP"},
{"Tron","tron",colors.magenta,"T","MP"}}
local list={}
for _,g in ipairs(games) do if fs.exists("/apps/"..g[2]..".lua") then list[#list+1]=g end end
local lightC={[colors.lime]=1,[colors.yellow]=1,[colors.orange]=1,[colors.pink]=1,[colors.cyan]=1}
local scroll=0
local function launch(g)
local path="/apps/"..g[2]..".lua"
if webos_launch then webos_launch(path,g[1])
elseif multishell then
local id=multishell.launch({shell=shell,multishell=multishell},path)
if id then multishell.setTitle(id,g[1]) multishell.setFocus(id) end
else shell.run(path) end
end
local function cols() return math.max(1,math.floor((W-1)/10)) end
local function maxScroll() return math.max(0,math.ceil(#list/cols())-math.max(1,math.floor((H-3)/4))) end
local function draw()
W,H=term.getSize()
scroll=math.max(0,math.min(scroll,maxScroll()))
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Games ("..#list..")")
local c=cols()
for i,g in ipairs(list) do
local row=math.floor((i-1)/c)-scroll
local cx=2+((i-1)%c)*10
local cy=3+row*4
if row>=0 and cy+2<=H then
term.setBackgroundColor(g[3]) term.setTextColor(lightC[g[3]] and colors.black or colors.white)
term.setCursorPos(cx,cy) term.write(string.rep(" ",8))
term.setCursorPos(cx,cy+1) term.write(string.rep(" ",8))
term.setCursorPos(cx+3,cy) term.write(g[4])
if g[5]~="" then term.setCursorPos(cx+5,cy+1) term.write(g[5]) end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(cx,cy+2) term.write(g[1]:sub(1,9))
local bs=HS.get(g[2]) if bs>0 and cy+3<=H-1 then term.setTextColor(colors.gray) term.setCursorPos(cx,cy+3) term.write(("Best "..bs):sub(1,9)) end
end
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write(("MP = multiplayer (needs a modem)  Scroll for more"):sub(1,W-2))
end
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_scroll" then scroll=scroll+a
elseif e=="key" then
if a==keys.up then scroll=scroll-1 elseif a==keys.down then scroll=scroll+1 end
elseif e=="mouse_click" then
local c=cols()
for i,g in ipairs(list) do
local row=math.floor((i-1)/c)-scroll
local cx=2+((i-1)%c)*10
local cy=3+row*4
if row>=0 and x>=cx and x<cx+9 and y>=cy and y<=cy+2 then launch(g) end
end
end
end
]=====]
DATA["apps/media.lua"]=[=====[
local args={...}
local W,H=term.getSize()
local function getSet()
local s={}
if fs.exists("/.webos_settings") then
local f=fs.open("/.webos_settings","r") local o=textutils.unserialize(f.readAll()) f.close()
if type(o)=="table" then s=o end
end
return s
end
local function vol() local s=getSet() if s.mute then return 0 end return s.vol or 1 end
local sp=peripheral.find("speaker")
local tp=peripheral.find("tape_drive")
local dr=peripheral.find("drive")
local dfpwm
do local ok,m=pcall(require,"cc.audio.dfpwm") if ok then dfpwm=m end end
local insts={"harp","bass","bell","flute","chime","guitar","xylophone"}
local ii=1
local lib={
{"Twinkle Twinkle","C4 4 C4 4 G4 4 G4 4 A4 4 A4 4 G4 2 F4 4 F4 4 E4 4 E4 4 D4 4 D4 4 C4 2"},
{"Ode to Joy","E4 4 E4 4 F4 4 G4 4 G4 4 F4 4 E4 4 D4 4 C4 4 C4 4 D4 4 E4 4 E4 3 D4 8 D4 2"},
{"C Major Scale","C4 8 D4 8 E4 8 F4 8 G4 8 A4 8 B4 8 C5 4"}}
local function scan(dir)
if fs.exists(dir) and fs.isDir(dir) then
for _,n in ipairs(fs.list(dir)) do
local p=fs.combine(dir,n)
local l=n:lower()
if not fs.isDir(p) then
if l:match("%.dfpwm$") then lib[#lib+1]={n,"",file=p}
elseif l:match("%.mus$") then local f=fs.open(p,"r") lib[#lib+1]={n,f.readAll()} f.close() end
end
end
end
end
scan("/music") scan("/songs")
local tab,sel,tsel=1,1,1
local notes,idx,tm,playing=nil,1,nil,false
local audioF,pending,decoder,audioSize,audioRead,audioPlaying=nil,nil,nil,0,0,false
local toc,cur,curStart,curEnd,tapePlaying,autoNext={},nil,0,0,false,true
local status=""
local btns={}
local draw
local NM={C=0,D=2,E=4,F=5,G=7,A=9,B=11}
local function pitch(n)
local l,acc,oct=n:match("^([A-G])([#b]?)(%d)$")
if not l then return nil end
local m=NM[l]+(acc=="#" and 1 or acc=="b" and -1 or 0)+(tonumber(oct)+1)*12
return math.max(0,math.min(24,m-54))
end
local function parse(t)
local toks,out={},{}
for w in t:gmatch("%S+") do toks[#toks+1]=w end
for i=1,#toks-1,2 do
local p=toks[i]=="R" and -1 or pitch(toks[i])
local d=tonumber(toks[i+1])
if p and d and d>0 then out[#out+1]={p=p,d=2/d} end
end
return out
end
local function step()
if not playing then return end
local n=notes[idx]
if not n then playing=false return end
if n.p>=0 and sp then sp.playNote(insts[ii],vol(),n.p) end
tm=os.startTimer(n.d) idx=idx+1
if idx>#notes+1 then playing=false end
end
local function stopAudio()
if audioF then audioF.close() audioF=nil end
pending=nil audioPlaying=false
if sp and sp.stop then pcall(sp.stop) end
end
local function feed()
if not audioF or not sp then return end
while true do
if not pending then
local chunk=audioF.read(16*1024)
if not chunk then stopAudio() return end
audioRead=audioRead+#chunk
pending=decoder(chunk)
end
if sp.playAudio(pending,vol()) then pending=nil else return end
end
end
local function playLib()
sp=sp or peripheral.find("speaker")
local item=lib[sel]
playing=false stopAudio()
if not sp then status="No speaker attached" return end
if item.file then
if not dfpwm then status="DFPWM needs a newer CC:Tweaked" return end
audioF=fs.open(item.file,"rb")
if not audioF then return end
audioSize=fs.getSize(item.file) audioRead=0
decoder=dfpwm.make_decoder() audioPlaying=true
feed()
else notes=parse(item[2]) idx=1 playing=#notes>0 step() end
status="Playing "..item[1]
end
local HDR=1024
local function TC(name,...)
if not tp then return nil end
local ok,a=pcall(tp[name],...)
if ok then return a end
return nil
end
local function ready() return TC("isReady")==true end
local function seekTo(p) TC("seek",p-(TC("getPosition") or 0)) end
local function readTOC()
toc={}
if not ready() then return end
seekTo(0)
local raw=TC("read",HDR)
if type(raw)~="string" then return end
local z=raw:find("\0",1,true)
if z then raw=raw:sub(1,z-1) end
if raw:sub(1,9)~="WOSTAPE1\n" then return end
for line in raw:sub(10):gmatch("[^\n]+") do
local n,s,l,r=line:match("^(.-)|(%d+)|(%d+)|([%d%.]+)$")
if n then toc[#toc+1]={n,tonumber(s),tonumber(l),tonumber(r)} end
end
end
local function tapeEnd()
local e=HDR
for _,t in ipairs(toc) do e=math.max(e,t[2]+t[3]) end
return e
end
local function writeTOC()
local lines={"WOSTAPE1"}
for _,t in ipairs(toc) do lines[#lines+1]=t[1].."|"..t[2].."|"..t[3].."|"..t[4] end
local s=table.concat(lines,"\n").."\n"
if #s>HDR then return false end
s=s..string.rep("\0",HDR-#s)
seekTo(0) TC("write",s)
return true
end
local function writeSong(path,rate)
if not ready() then status="Insert a tape first" return end
local h=fs.open(path,"rb")
if not h then status="Cannot open "..path return end
local data=h.readAll() h.close()
if type(data)~="string" or #data==0 then status="Empty file" return end
readTOC()
local start=tapeEnd()
local size=TC("getSize") or 0
if start+#data>size then status="Tape too small ("..math.floor(size/1024).."K)" return end
seekTo(start)
local i=1
while i<=#data do
TC("write",data:sub(i,i+4095)) i=i+4096
status="Writing "..math.min(100,math.floor(i/#data*100)).."%"
draw()
end
toc[#toc+1]={(fs.getName(path):gsub("|","-")),start,#data,rate}
if not writeTOC() then table.remove(toc) status="Too many songs on this tape" return end
status="Wrote "..fs.getName(path)
end
local function playTape(i)
local t=toc[i]
if not t then
if #toc==0 and ready() then t={"Tape",0,TC("getSize") or 0,1.4648} i=0 else return end
end
TC("stop") seekTo(t[2])
TC("setSpeed",t[4]) TC("setVolume",math.min(1,vol()/1.5))
TC("play")
cur=i curStart=t[2] curEnd=t[2]+t[3] tapePlaying=true status="Playing "..t[1]
end
local function stopTape() TC("stop") tapePlaying=false end
local function pollTape()
if not tapePlaying then return end
local pos=TC("getPosition") or 0
if pos>=curEnd-2 or (pos>curStart+200 and TC("getState")=="STOPPED") then
tapePlaying=false TC("stop")
if autoNext and cur and toc[cur+1] then playTape(cur+1) tsel=cur end
end
end
local function ask(msg)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read()
end
local function addFile(p)
if p and fs.exists(p) and not fs.isDir(p) then
if p:lower():match("%.dfpwm$") then lib[#lib+1]={fs.getName(p),"",file=p} sel=#lib
else local f=fs.open(p,"r") lib[#lib+1]={fs.getName(p),f.readAll()} f.close() sel=#lib end
end
end
local function doWrite(path)
if not path or path=="" then return end
local r=ask("Sample rate: 1 = 32 kHz, 2 = 48 kHz [2]:")
writeSong(path,(r=="1") and 1.0 or 1.4648)
end
local function button(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(x,y) term.write(" "..label.." ")
btns[#btns+1]={x,y,#label+2,fn}
return x+#label+3
end
function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Media Player")
local x=18
x=button(x,1,"Library",function() tab=1 end,tab==1 and colors.purple or colors.gray,colors.white)
x=button(x,1,"Tape",function() tab=2 readTOC() end,tab==2 and colors.purple or colors.gray,colors.white)
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,2)
if tab==1 then term.write(sp and "Speaker ready" or "No speaker  (CraftOS-PC: attach left speaker)")
elseif tp then
local sz=TC("getSize")
term.write(ready() and ("Tape: "..#toc.." songs   "..(sz and math.floor(sz/1024) or "?").."K total   "..math.floor((TC("getSize") or 0)/1024-tapeEnd()/1024).."K free") or "Tape drive found - insert a tape")
else term.write("No tape drive (needs the Computronics mod)") end
local list=tab==1 and lib or toc
local cs=tab==1 and sel or tsel
for i,s in ipairs(list) do
if i+2<=H-6 then
local on=i==cs
term.setBackgroundColor(on and colors.purple or colors.black)
term.setTextColor(on and colors.white or colors.lightGray)
term.setCursorPos(1,i+2) term.clearLine() term.setCursorPos(3,i+2)
term.write(tab==1 and s[1] or (i..". "..s[1].."  "..math.floor(s[3]/1024).."K"))
btns[#btns+1]={1,i+2,W,function() if tab==1 then sel=i else tsel=i end end}
end
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H-5)
local now=(tab==1 and (playing or audioPlaying)) or (tab==2 and tapePlaying)
term.write(now and ("Now playing: "..(tab==1 and lib[sel][1] or (toc[cur] and toc[cur][1] or "Tape"))) or "Stopped")
local frac=0
if tab==2 and tapePlaying and curEnd>curStart then frac=((TC("getPosition") or 0)-curStart)/(curEnd-curStart)
elseif audioPlaying and audioSize>0 then frac=audioRead/audioSize
elseif notes and #notes>0 and playing then frac=math.min(idx-1,#notes)/#notes end
frac=math.max(0,math.min(1,frac))
term.setBackgroundColor(colors.gray) term.setCursorPos(2,H-3) term.write(string.rep(" ",W-2))
term.setBackgroundColor(colors.purple) term.setCursorPos(2,H-3) term.write(string.rep(" ",math.floor((W-2)*frac)))
local bx=2
if tab==1 then
bx=button(bx,H-2,"Play",playLib,colors.purple,colors.white)
bx=button(bx,H-2,"Stop",function() playing=false stopAudio() status="Stopped" if dr and dr.isDiskPresent() then dr.stopAudio() end end,colors.gray,colors.white)
bx=button(bx,H-2,"Add",function() addFile(ask("Song (.mus/.dfpwm):")) end,colors.gray,colors.white)
bx=button(bx,H-2,insts[ii],function() ii=ii%#insts+1 end,colors.gray,colors.white)
if tp and lib[sel] and lib[sel].file then
button(bx,H-1,"Write to tape",function() doWrite(lib[sel].file) end,colors.blue,colors.white)
end
if dr and dr.isDiskPresent() and dr.hasAudio() then button(2,H-1,"Disc",function() dr.playAudio() end,colors.pink,colors.black) end
else
bx=button(bx,H-2,"Play",function() playTape(tsel) end,colors.purple,colors.white)
bx=button(bx,H-2,"Stop",function() stopTape() status="Stopped" end,colors.gray,colors.white)
bx=button(bx,H-2,"|<",function() tsel=math.max(1,tsel-1) playTape(tsel) end,colors.gray,colors.white)
bx=button(bx,H-2,">|",function() tsel=math.min(math.max(1,#toc),tsel+1) playTape(tsel) end,colors.gray,colors.white)
bx=button(bx,H-2,"Auto "..(autoNext and "on" or "off"),function() autoNext=not autoNext end,colors.gray,colors.white)
local b2=2
b2=button(b2,H-1,"Write song",function()
local p=ask("File to write (.dfpwm):")
if p=="" and lib[sel] and lib[sel].file then p=lib[sel].file end
doWrite(p) readTOC()
end,colors.blue,colors.white)
b2=button(b2,H-1,"Format",function() stopTape() toc={} if ready() then writeTOC() status="Tape formatted" end end,colors.red,colors.white)
b2=button(b2,H-1,"Refresh",function() readTOC() status="Tape refreshed" end,colors.gray,colors.white)
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write(status:sub(1,W-2))
end
if args[1] then addFile(args[1]) end
if tp then readTOC() end
local pt=os.startTimer(0.5)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" then
if a==tm then step() elseif a==pt then pt=os.startTimer(0.5) pollTape() end
elseif e=="speaker_audio_empty" then feed()
elseif e=="mouse_click" then
for i=#btns,1,-1 do
local bt=btns[i]
if c==bt[2] and b>=bt[1] and b<bt[1]+bt[3] then bt[4]() break end
end
elseif e=="key" then
if a==keys.down then if tab==1 then sel=math.min(#lib,sel+1) else tsel=math.min(math.max(1,#toc),tsel+1) end
elseif a==keys.up then if tab==1 then sel=math.max(1,sel-1) else tsel=math.max(1,tsel-1) end
elseif a==keys.enter then if tab==1 then playLib() else playTape(tsel) end end
end
end
]=====]
DATA["apps/mediacenter.lua"]=[=====[
local W,H=term.getSize()
local tiles={{"Music","media",colors.pink},{"Pictures","paint",colors.red},{"Documents","explorer",colors.orange},
{"Web","browser",colors.cyan},{"Solitaire","solitaire",colors.lime},{"FreeCell","freecell",colors.brown},
{"Spider","spider",colors.magenta},{"Snipping","snip",colors.purple}}
local function launch(name,title)
local path="/apps/"..name..".lua"
if not fs.exists(path) then return end
if webos_launch then webos_launch(path,title)
elseif multishell then
local id=multishell.launch({shell=shell,multishell=multishell},path)
if id then multishell.setTitle(id,title) multishell.setFocus(id) end
else shell.run(path) end
end
local function pos(i) return 2+((i-1)%4)*12, 4+math.floor((i-1)/4)*7 end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.clear()
term.setTextColor(colors.white) term.setCursorPos(3,2) term.write("WebOS Media Center")
term.setCursorPos(W-5,2) term.write(textutils.formatTime(os.time(),true))
for i,t in ipairs(tiles) do
local x,y=pos(i)
term.setBackgroundColor(t[3]) term.setTextColor(colors.black)
for k=0,4 do term.setCursorPos(x,y+k) term.write("           ") end
term.setCursorPos(x+1,y+2) term.write(t[1]:sub(1,9))
end
end
local tm=os.startTimer(10)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for i,t in ipairs(tiles) do
local x,y=pos(i)
if b>=x and b<x+11 and c>=y and c<y+5 then launch(t[2],t[1]) end
end
elseif e=="key" and a==keys.q then break
elseif e=="timer" and a==tm then tm=os.startTimer(10) end
end
term.setBackgroundColor(colors.black) term.clear() term.setCursorPos(1,1)
]=====]
DATA["apps/memory.lua"]=[=====[
local btns={}
local function button(x,y,w,h,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.blue) term.setTextColor(fg or colors.white)
for r=0,h-1 do term.setCursorPos(x,y+r) term.write(string.rep(" ",w)) end
term.setCursorPos(x+math.floor((w-#label)/2),y+math.floor((h-1)/2)) term.write(label)
btns[#btns+1]={x,y,w,h,fn}
end
local function hit(mx,my)
for _,bt in ipairs(btns) do
if mx>=bt[1] and mx<bt[1]+bt[3] and my>=bt[2] and my<bt[2]+bt[4] then bt[5]() return true end
end
return false
end
local W,H=term.getSize()
local SYM={{"A",colors.red},{"B",colors.blue},{"C",colors.green},{"D",colors.yellow},
{"E",colors.magenta},{"F",colors.cyan},{"G",colors.orange},{"H",colors.pink}}
local cards,first,second,lockIt,moves,pairsFound,tm
local function reset()
local deck={}
for i=1,8 do deck[#deck+1]=i deck[#deck+1]=i end
for i=#deck,2,-1 do local j=math.random(i) deck[i],deck[j]=deck[j],deck[i] end
cards={}
for i=1,16 do cards[i]={s=deck[i],up=false,done=false} end
first,second,moves,pairsFound,lockIt=nil,nil,0,0,false
end
local function flip(i)
local cd=cards[i]
if lockIt or cd.up or cd.done then return end
cd.up=true
if not first then first=i
else
second=i moves=moves+1
if cards[first].s==cards[second].s then
cards[first].done=true cards[second].done=true pairsFound=pairsFound+1 first,second=nil,nil
else lockIt=true tm=os.startTimer(0.9) end
end
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Memory   Moves "..moves.."   Pairs "..pairsFound.."/8"..(pairsFound==8 and "   YOU WON!" or ""))
local ch=(H>=16) and 3 or 2
for i=1,16 do
local r,c=math.floor((i-1)/4),(i-1)%4
local x,y=2+c*10,2+r*(ch+1)
local cd=cards[i]
local show=cd.up or cd.done
local bg=show and SYM[cd.s][2] or colors.blue
local fg=show and colors.black or colors.white
term.setBackgroundColor(bg) term.setTextColor(fg)
for k=0,ch-1 do term.setCursorPos(x,y+k) term.write(string.rep(" ",9)) end
term.setCursorPos(x+4,y+math.floor((ch-1)/2)) term.write(show and SYM[cd.s][1] or "?")
btns[#btns+1]={x,y,9,ch,function() flip(i) end}
end
button(44,2,7,2,"New",reset,colors.gray)
end
reset()
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm and lockIt then
cards[first].up=false cards[second].up=false first,second,lockIt=nil,nil,false
elseif e=="mouse_click" then hit(x,y)
elseif e=="key" and a==keys.r then reset() end
end
]=====]
DATA["apps/messages.lua"]=[=====[
local W,H=term.getSize()
local PROTO="webos-chat"
local name=os.getComputerLabel() or ("PC"..os.getComputerID())
local log,input={},""
local function openModem()
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then if not rednet.isOpen(n) then rednet.open(n) end return true end
end
return false
end
local hasModem=openModem()
local function add(s) log[#log+1]=s while #log>100 do table.remove(log,1) end end
if not hasModem then add("No modem found. CraftOS-PC: attach top wireless_modem") else add("Connected as "..name..". Type a message and press Enter.") end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Messages  -  "..name)
local rows=H-3
for i=0,rows-1 do
local l=log[#log-rows+1+i]
if l then term.setTextColor(l:sub(1,2)=="> " and colors.cyan or colors.white) term.setCursorPos(2,2+i) term.write(l:sub(1,W-2)) end
end
term.setBackgroundColor(colors.gray) term.setTextColor(colors.white)
term.setCursorPos(1,H) term.clearLine() term.write(" "..(input.."_"):sub(-(W-2)))
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="char" then input=input..a
elseif e=="key" then
if a==keys.backspace then input=input:sub(1,-2)
elseif a==keys.enter and input~="" then
if hasModem then rednet.broadcast({user=name,text=input},PROTO) end
add("> "..input) input=""
end
elseif e=="rednet_message" and c==PROTO and type(b)=="table" and b.text then
add((b.user or ("PC"..a))..": "..b.text)
end
end
]=====]
DATA["apps/messenger.lua"]=[=====[
local proto="webos-chat"
local name=os.getComputerLabel() or ("PC"..os.getComputerID())
local W,H=term.getSize()
local log,input={},""
local online=false
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then
if not rednet.isOpen(n) then rednet.open(n) end
online=true
end
end
local function add(s) log[#log+1]=s while #log>100 do table.remove(log,1) end end
add(online and "Connected. Say hi!  (/to ID text = message a phone)" or "No modem found. In CraftOS-PC: attach top wireless_modem")
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.clearLine()
term.write(" Messenger - "..name.." ("..(online and "online" or "no modem")..")")
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
for y=2,H do term.setCursorPos(1,y) term.clearLine() end
local rows=H-3
for i=0,rows-1 do
local l=log[#log-rows+1+i]
if l then term.setCursorPos(2,2+i) term.write(l:sub(1,W-2)) end
end
term.setBackgroundColor(colors.gray) term.setCursorPos(1,H) term.clearLine()
term.setCursorPos(2,H) term.write(("> "..input.."_"):sub(-(W-2)))
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="char" then input=input..a
elseif e=="key" then
if a==keys.backspace then input=input:sub(1,-2)
elseif a==keys.enter and input~="" then
local toid,ttext=input:match("^/to%s+(%d+)%s+(.+)$")
if toid then
if online then pcall(rednet.send,tonumber(toid),{t="sms",text=ttext},"webos-sms") end
add("me -> #"..toid..": "..ttext)
else
if online then rednet.broadcast({t="msg",name=name,text=input},proto) end
add("me: "..input)
end
input=""
end
elseif e=="rednet_message" and c==proto and type(b)=="table" and b.t=="msg" then
add(tostring(b.name)..": "..tostring(b.text))
elseif e=="rednet_message" and c=="webos-sms" and type(b)=="table" and b.t=="sms" then
add("#"..tostring(a).." (phone): "..tostring(b.text))
end
end
]=====]
DATA["apps/minesweeper.lua"]=[=====[
local W,H=term.getSize()
local LV={{9,9,10,"Easy"},{12,9,20,"Medium"},{16,12,40,"Hard"}}
local lv=1
local NX,NY,M
local g,over,flagMode,t0
local BF="/.webos_ms"
local best={}
if fs.exists(BF) then local f=fs.open(BF,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then best=o end end
local ncol={colors.blue,colors.green,colors.red,colors.purple,colors.brown,colors.cyan,colors.black,colors.gray}
local btns={}
local function init()
NX,NY,M=LV[lv][1],LV[lv][2],LV[lv][3]
g={}
for i=1,NX*NY do g[i]={m=false,o=false,f=false,n=0} end
local k=0
while k<M do
local i=math.random(NX*NY)
if not g[i].m then g[i].m=true k=k+1 end
end
for i=1,NX*NY do
local c,r,cc=0,math.floor((i-1)/NX),(i-1)%NX
for a=-1,1 do for b=-1,1 do
local y,x=r+a,cc+b
if (a~=0 or b~=0) and y>=0 and y<NY and x>=0 and x<NX and g[y*NX+x+1].m then c=c+1 end
end end
g[i].n=c
end
over,t0=nil,nil
end
local function reveal(i)
local st={i}
while #st>0 do
local j=table.remove(st)
local c=g[j]
if not c.o and not c.f then
c.o=true
if c.m then over="lost"
elseif c.n==0 then
local r,cc=math.floor((j-1)/NX),(j-1)%NX
for a=-1,1 do for b=-1,1 do
local y,x=r+a,cc+b
if y>=0 and y<NY and x>=0 and x<NX then st[#st+1]=y*NX+x+1 end
end end
end
end
end
if over=="lost" then for _,c in ipairs(g) do if c.m then c.o=true end end
else
local all=true
for _,c in ipairs(g) do if not c.o and not c.m then all=false end end
if all then
over="won"
local secs=math.floor(os.clock()-(t0 or os.clock()))
local name=LV[lv][4]
if not best[name] or secs<best[name] then
best[name]=secs
local f=fs.open(BF,"w") f.write(textutils.serialize(best)) f.close()
end
end
end
end
local function act(x,y,flag)
if over or x<1 or x>NX or y<1 or y>NY then return end
local c=g[(y-1)*NX+x]
if not t0 then t0=os.clock() end
if flag or flagMode then if not c.o then c.f=not c.f end else reveal((y-1)*NX+x) end
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.blue) term.setCursorPos(1,1) term.clearLine()
local x=2
local function b(l,fn,on)
term.setBackgroundColor(on and colors.yellow or colors.cyan) term.setTextColor(colors.black)
term.setCursorPos(x,1) term.write(" "..l.." ") btns[#btns+1]={x,#l+2,fn} x=x+#l+3
end
b("New",init)
b(LV[lv][4],function() lv=lv%3+1 init() end)
b("Flag",function() flagMode=not flagMode end,flagMode)
local flags=0
for _,c in ipairs(g) do if c.f then flags=flags+1 end end
local secs=t0 and (over and 0 or math.floor(os.clock()-t0)) or 0
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(x,1) term.write("Flags "..(M-flags).."  Time "..secs)
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
local bt=best[LV[lv][4]]
term.setCursorPos(2,2) term.write((over=="won" and "You win!  " or over=="lost" and "Game over  " or "")..(bt and ("Best "..bt.."s") or "No best time yet"))
for y=1,NY do for xx=1,NX do
local c=g[(y-1)*NX+xx]
local alt=((xx+y)%2==0)
local bg,t,fg=alt and colors.lime or colors.green," ",colors.black
if c.o then
bg=alt and colors.white or colors.lightGray
if c.m then t="*" fg=colors.red elseif c.n>0 then t=tostring(c.n) fg=ncol[c.n] end
elseif c.f then t="F" fg=colors.red end
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(2+(xx-1)*3,2+y) term.write(" "..t.." ")
end end
end
init()
local tm=os.startTimer(1)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tm then tm=os.startTimer(1)
elseif e=="mouse_click" then
if c==1 then
for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() break end end
else act(math.floor((b-2)/3)+1,c-2,a==2) end
end
end
]=====]
DATA["apps/notepad.lua"]=[=====[
local args={...}
local W,H=term.getSize()
local lines={""}
local cx,cy,top,left,path=1,1,1,0,args[1]
local ctrl,changed,running,menu=false,false,true,nil
local btns={}
local function setTitle()
if webos_title then webos_title((path and fs.getName(path) or "Untitled")..(changed and "*" or "").." - Notepad") end
end
local function ask(msg)
term.setCursorBlink(false)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read()
end
local function loadDoc(p)
if not fs.exists(p) or fs.isDir(p) then return false end
local f=fs.open(p,"r")
local l={}
local s=f.readLine()
while s do l[#l+1]=s s=f.readLine() end
f.close()
if #l==0 then l={""} end
lines=l cx,cy,top,left,path,changed=1,1,1,0,p,false
setTitle()
return true
end
local function saveDoc(p)
local f=fs.open(p,"w") if not f then return end
for _,l in ipairs(lines) do f.writeLine(l) end
f.close() path=p changed=false setTitle()
end
local function doNew() lines={""} cx,cy,top,left,path,changed=1,1,1,0,nil,false setTitle() end
local function doSave(as)
local p=(not as) and path or nil
if not p then p=ask("Save as:") end
if p and p~="" then saveDoc(p) end
end
local function doOpen() local p=ask("Open file:") if p and p~="" then loadDoc(p) end end
local function doRun()
if path then saveDoc(path) if webos_launch then webos_launch(path,fs.getName(path)) end end
end
local lastFind=""
local function findNext()
if lastFind=="" then return end
for k=0,#lines do
local ln=((cy-1+k)%#lines)+1
local p=lines[ln]:find(lastFind,(k==0) and cx+1 or 1,true)
if p then cy,cx=ln,p return end
end
end
local function doFind() local s=ask("Find:") if s and s~="" then lastFind=s findNext() end end
local function doGoto() local n=tonumber(ask("Go to line:")) if n then cy=math.max(1,math.min(#lines,n)) cx=1 end end
local fileItems={{"New      Ctrl+N",doNew},{"Open...  Ctrl+O",doOpen},{"Save     Ctrl+S",function() doSave(false) end},
{"Save as...",function() doSave(true) end},{"Run (.lua)",doRun},{"Exit",function() running=false end}}
local editItems={{"Delete line",function() table.remove(lines,cy) if #lines==0 then lines={""} end cy=math.min(cy,#lines) cx=1 changed=true end},
{"Find...",doFind},{"Find next",findNext},{"Go to line...",doGoto},{"Go to top",function() cy,cx=1,1 end},{"Go to end",function() cy=#lines cx=#lines[cy]+1 end},
{"Find...",function()
local q=ask("Find:") if q=="" then return end
for k=0,#lines-1 do
local i=(cy-1+k)%#lines+1
local p=lines[i]:find(q,(k==0) and cx+1 or 1,true)
if p then cy,cx=i,p return end
end
end}}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
local function m(l,x,name)
term.setBackgroundColor(menu==name and colors.lightGray or colors.white) term.setTextColor(colors.black)
term.setCursorPos(x,1) term.write(" "..l.." ")
btns[#btns+1]={x,#l+2,function() menu=(menu==name) and nil or name end}
end
m("File",1,"file") m("Edit",7,"edit")
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(14,1) term.write(((path and fs.getName(path) or "Untitled")..(changed and " *" or "")):sub(1,W-14))
local rows=H-2
if cy<top then top=cy elseif cy>top+rows-1 then top=cy-rows+1 end
if cx-left<1 then left=cx-1 elseif cx-left>W-1 then left=cx-W+1 end
term.setTextColor(colors.black)
for i=0,rows-1 do
local l=lines[top+i]
if l then term.setCursorPos(1,2+i) term.write(l:sub(left+1,left+W)) end
end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
term.setCursorPos(1,H) term.clearLine()
term.write(" Ln "..cy..", Col "..cx.."    "..#lines.." lines    UTF-8")
if menu then
local items=menu=="file" and fileItems or editItems
local x0=menu=="file" and 1 or 7
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
for i,it in ipairs(items) do term.setCursorPos(x0,1+i) term.write(" "..it[1]..string.rep(" ",18-#it[1])) end
term.setCursorBlink(false)
else
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(cx-left,cy-top+2) term.setCursorBlink(true)
end
end
local function insert(s) lines[cy]=lines[cy]:sub(1,cx-1)..s..lines[cy]:sub(cx) cx=cx+#s changed=true end
local function enter()
local l=lines[cy]
table.insert(lines,cy+1,l:sub(cx)) lines[cy]=l:sub(1,cx-1) cy=cy+1 cx=1 changed=true
end
setTitle()
if args[1] then loadDoc(args[1]) end
while running do
draw()
local e,a,b,c=os.pullEvent()
local l=lines[cy]
if e=="char" then insert(a)
elseif e=="paste" then
local first=true
for p in (a:gsub("\r","").."\n"):gmatch("(.-)\n") do if not first then enter() end first=false insert(p) end
elseif e=="key_up" then if a==keys.leftCtrl or a==keys.rightCtrl then ctrl=false end
elseif e=="key" then
if a==keys.leftCtrl or a==keys.rightCtrl then ctrl=true
elseif ctrl and a==keys.s then doSave(false) elseif ctrl and a==keys.n then doNew() elseif ctrl and a==keys.o then doOpen() elseif ctrl and a==keys.f then doFind() elseif ctrl and a==keys.g then doGoto()
elseif a==keys.enter then enter()
elseif a==keys.tab then insert("    ")
elseif a==keys.backspace then
if cx>1 then lines[cy]=l:sub(1,cx-2)..l:sub(cx) cx=cx-1 changed=true
elseif cy>1 then cx=#lines[cy-1]+1 lines[cy-1]=lines[cy-1]..l table.remove(lines,cy) cy=cy-1 changed=true end
elseif a==keys.delete then
if cx<=#l then lines[cy]=l:sub(1,cx-1)..l:sub(cx+1) changed=true
elseif cy<#lines then lines[cy]=l..lines[cy+1] table.remove(lines,cy+1) changed=true end
elseif a==keys.left then if cx>1 then cx=cx-1 elseif cy>1 then cy=cy-1 cx=#lines[cy]+1 end
elseif a==keys.right then if cx<=#l then cx=cx+1 elseif cy<#lines then cy=cy+1 cx=1 end
elseif a==keys.up then if cy>1 then cy=cy-1 end
elseif a==keys.down then if cy<#lines then cy=cy+1 end
elseif a==keys.home then cx=1 elseif a==keys["end"] then cx=#l+1
elseif a==keys.pageUp then cy=math.max(1,cy-(H-3)) elseif a==keys.pageDown then cy=math.min(#lines,cy+(H-3)) end
menu=nil
elseif e=="mouse_click" then
local handled=false
if menu then
local items=menu=="file" and fileItems or editItems
local x0=menu=="file" and 1 or 7
local it=items[c-1]
if c>=2 and it and b>=x0 and b<x0+19 then menu=nil it[2]() handled=true end
end
if not handled and c==1 then
for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() handled=true break end end
end
if not handled then
if c>=2 and c<=H-1 then cy=math.min(#lines,top+c-2) cx=math.max(1,math.min(#lines[cy]+1,b+left)) end
menu=nil
end
elseif e=="mouse_scroll" then top=math.max(1,math.min(#lines,top+a)) end
cy=math.max(1,math.min(#lines,cy)) cx=math.max(1,math.min(#lines[cy]+1,cx))
end
term.setCursorBlink(false)
]=====]
DATA["apps/paint.lua"]=[=====[
local args={...}
local W,H=term.getSize()
local B,R={},{}
for i=0,15 do B[2^i]=string.format("%x",i) R[string.format("%x",i)]=2^i end
local function blank(w,h) local p={} for y=1,h do p[y]={} for x=1,w do p[y][x]=colors.white end end return p end
local cw,ch=W,math.max(4,H-4)
local pix=blank(cw,ch)
local col,tool,sz=colors.black,"pen",1
local btns,hist={},{}
local anchor,lastx,lasty,curx,cury,mx,my=nil,nil,nil,nil,nil,0,0
local function copy() local p={} for y=1,ch do p[y]={} for x=1,cw do p[y][x]=pix[y][x] end end return {p,cw,ch} end
local function snap() hist[#hist+1]=copy() if #hist>12 then table.remove(hist,1) end end
local function undo() local s=table.remove(hist) if s then pix,cw,ch=s[1],s[2],s[3] end end
local function ask(msg)
term.setCursorBlink(false)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read()
end
local function save(p)
local f=fs.open(p,"w") if not f then return end
for y=1,ch do local r={} for x=1,cw do r[x]=B[pix[y][x]] end f.writeLine(table.concat(r)) end
f.close()
end
local function loadImg(p)
if not fs.exists(p) or fs.isDir(p) then return end
local f=fs.open(p,"r") local rows={} local l=f.readLine()
while l do rows[#rows+1]=l l=f.readLine() end
f.close()
if #rows==0 then return end
snap()
ch,cw=#rows,0
for _,r in ipairs(rows) do cw=math.max(cw,#r) end
pix=blank(cw,ch)
for y,r in ipairs(rows) do for x=1,#r do pix[y][x]=R[r:sub(x,x)] or colors.white end end
end
local function dot(px,py,c)
for yy=py,py+sz-1 do for xx=px,px+sz-1 do if pix[yy] and pix[yy][xx] then pix[yy][xx]=c end end end
end
local function flood(px,py,c)
if not (pix[py] and pix[py][px]) then return end
local t=pix[py][px]
if t==c then return end
local st={{px,py}}
while #st>0 do
local p=table.remove(st)
local x,y=p[1],p[2]
if pix[y] and pix[y][x]==t then
pix[y][x]=c
st[#st+1]={x+1,y} st[#st+1]={x-1,y} st[#st+1]={x,y+1} st[#st+1]={x,y-1}
end
end
end
local function line(x0,y0,x1,y1,c)
local dx,dy=math.abs(x1-x0),math.abs(y1-y0)
local sx=x0<x1 and 1 or -1
local sy=y0<y1 and 1 or -1
local err=dx-dy
while true do
dot(x0,y0,c)
if x0==x1 and y0==y1 then break end
local e2=2*err
if e2>-dy then err=err-dy x0=x0+sx end
if e2<dx then err=err+dx y0=y0+sy end
end
end
local function rect(x0,y0,x1,y1,c)
line(x0,y0,x1,y0,c) line(x0,y1,x1,y1,c) line(x0,y0,x0,y1,c) line(x1,y0,x1,y1,c)
end
local function shape(c)
if tool=="line" then line(anchor[1],anchor[2],curx,cury,c) else rect(anchor[1],anchor[2],curx,cury,c) end
anchor=nil
end
local function resize()
local s=ask("New size COLSxROWS:")
local w,h=s:match("^(%d+)%s*x%s*(%d+)$")
if not w then return end
w,h=tonumber(w),tonumber(h)
snap()
local n=blank(w,h)
for y=1,math.min(h,ch) do for x=1,math.min(w,cw) do n[y][x]=pix[y][x] end end
pix,cw,ch=n,w,h
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.lightGray) term.clear()
local function row(y,list)
term.setBackgroundColor(colors.white) term.setCursorPos(1,y) term.clearLine()
local x=1
for _,it in ipairs(list) do
local on=it[3]
term.setBackgroundColor(on and colors.lightBlue or colors.white) term.setTextColor(colors.black)
term.setCursorPos(x,y) term.write(" "..it[1].." ")
btns[#btns+1]={x,y,#it[1]+2,it[2]} x=x+#it[1]+2
end
end
row(1,{{"Pen",function() tool="pen" anchor=nil end,tool=="pen"},{"Era",function() tool="eraser" anchor=nil end,tool=="eraser"},
{"Fill",function() tool="fill" anchor=nil end,tool=="fill"},{"Line",function() tool="line" anchor=nil end,tool=="line"},
{"Rect",function() tool="rect" anchor=nil end,tool=="rect"},{"Undo",undo},{"S"..sz,function() sz=sz%3+1 end}})
row(2,{{"Clear",function() snap() pix=blank(cw,ch) end},{"Size",resize},
{"Save",function() local p=ask("Save as (.nfp):") if p~="" then save(p) end end},
{"Open",function() local p=ask("Open:") if p~="" then loadImg(p) end end}})
do
local t,f,bgs={},{},{}
local lightIdx={[0]=1,[3]=1,[4]=1,[5]=1,[6]=1,[8]=1,[9]=1}
for i=0,15 do
t[#t+1]=(2^i==col) and "[*]" or "   "
f[#f+1]=string.rep(lightIdx[i] and "f" or "0",3)
bgs[#bgs+1]=string.rep(B[2^i],3)
end
term.setCursorPos(2,3) term.blit(table.concat(t),table.concat(f),table.concat(bgs))
end
for y=1,ch do
if y+3<=H-1 then
local n=math.min(cw,W)
local bgs={}
for x=1,n do bgs[x]=B[pix[y][x]] end
term.setCursorPos(1,y+3)
term.blit(string.rep(" ",n),string.rep("0",n),table.concat(bgs))
end
end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
term.setCursorPos(1,H) term.clearLine()
term.write(" "..mx..","..my.."   "..cw.."x"..ch.."   "..tool..((anchor and " - tap the end point") or ""))
end
local function onCanvas(btn,x,y,kind)
local px,py=x,y-3
mx,my=px,py
local c=(btn==2 or tool=="eraser") and colors.white or col
if kind=="click" then
if tool=="fill" then snap() flood(px,py,c)
elseif tool=="line" or tool=="rect" then
curx,cury=px,py
if not anchor then anchor={px,py} else snap() shape(c) end
else snap() dot(px,py,c) lastx,lasty=px,py end
elseif kind=="drag" then
if tool=="pen" or tool=="eraser" then
if lastx then line(lastx,lasty,px,py,c) else dot(px,py,c) end
lastx,lasty=px,py
elseif anchor then curx,cury=px,py end
else
if anchor and (tool=="line" or tool=="rect") and (px~=anchor[1] or py~=anchor[2]) then curx,cury=px,py snap() shape(c) end
lastx,lasty=nil,nil
end
end
if args[1] then loadImg(args[1]) end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
if c<=2 then
for _,bt in ipairs(btns) do if c==bt[2] and b>=bt[1] and b<bt[1]+bt[3] then bt[4]() break end end
elseif c==3 then
local i=math.floor((b-2)/3)
if i>=0 and i<=15 then col=2^i end
elseif c>3 and c<H then onCanvas(a,b,c,"click") end
elseif e=="mouse_drag" and c>3 then onCanvas(a,b,c,"drag")
elseif e=="mouse_up" then onCanvas(a,b,c,"up")
elseif e=="key" and a==keys.z then undo() end
end
]=====]
DATA["apps/photos.lua"]=[=====[
local W,H=term.getSize()
local files={}
local function scan(dir,depth)
if depth>3 or dir=="rom" then return end
local ok,list=pcall(fs.list,dir)
if not ok then return end
for _,n in ipairs(list) do
local p=fs.combine(dir,n)
if fs.isDir(p) then if p~="rom" then scan(p,depth+1) end
elseif n:lower():match("%.nfp$") then files[#files+1]=p end
end
end
local sel,top=1,1
local btns={}
scan("",0)
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Photos  ("..#files..")")
for k=0,H-5 do
local i=top+k
if files[i] then
term.setBackgroundColor(i==sel and colors.blue or colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,2+k) term.write(string.rep(" ",20))
term.setCursorPos(2,2+k) term.write(fs.getName(files[i]):sub(1,18))
btns[#btns+1]={1,2+k,20,1,function() sel=i end}
end
end
if files[sel] then
local f=fs.open(files[sel],"r")
local y=0
local l=f.readLine()
while l and y<H-3 do
y=y+1
local line=l:sub(1,W-22):gsub(" ","0")
if #line>0 then
term.setCursorPos(22,y+1)
term.blit(string.rep(" ",#line),string.rep("0",#line),line)
end
l=f.readLine()
end
f.close()
else
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(22,3) term.write("No .nfp pictures found.")
term.setCursorPos(22,4) term.write("Draw one in Paint and save it.")
end
local function b(x,label,fn,bg)
term.setBackgroundColor(bg) term.setTextColor(colors.white)
term.setCursorPos(x,H) term.write(" "..label.." ") btns[#btns+1]={x,H,#label+2,1,fn}
return x+#label+3
end
local x=b(2,"Prev",function() sel=math.max(1,sel-1) if sel<top then top=sel end end,colors.gray)
x=b(x,"Next",function() sel=math.min(#files,sel+1) if sel>=top+H-4 then top=top+1 end end,colors.gray)
x=b(x,"Edit",function() if files[sel] and webos_launch then webos_launch("/apps/paint.lua","Paint","/"..files[sel]) end end,colors.blue)
b(x,"Refresh",function() files={} scan("",0) sel=1 end,colors.gray)
end
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for i=#btns,1,-1 do
local bt=btns[i]
if x>=bt[1] and x<bt[1]+bt[3] and y>=bt[2] and y<bt[2]+bt[4] then bt[5]() break end
end
elseif e=="mouse_scroll" then top=math.max(1,math.min(math.max(1,#files),top+a)) end
end
]=====]
DATA["apps/piano.lua"]=[=====[
local W,H=term.getSize()
local sp=peripheral.find("speaker")
local VOL=1
if fs.exists("/.webos_settings") then
local f=fs.open("/.webos_settings","r") local o=textutils.unserialize(f.readAll()) f.close()
if type(o)=="table" then if o.vol then VOL=o.vol end if o.muted then VOL=0 end end
end
local insts={"harp","bass","bell","flute","chime","guitar","xylophone"}
local ii=1
local WH={55,57,59,60,62,64,65,67,69,71,72,74,76,77}
local KR=8
local lastKey=""
local btns={}
local function play(midi)
sp=sp or peripheral.find("speaker")
if sp then sp.playNote(insts[ii],VOL,math.max(0,math.min(24,midi-54))) end
lastKey=tostring(midi)
end
local function ox() return math.floor((W-#WH*3)/2)+1 end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Piano   "..insts[ii])
btns[#btns+1]={W-14,1,12,1,function() ii=ii%#insts+1 end}
term.setBackgroundColor(colors.blue) term.setCursorPos(W-14,1) term.write(" Instrument ")
local x0=ox()
for r=1,KR do
local line={}
for i=1,#WH do line[#line+1]="0" line[#line+1]="0" line[#line+1]="7" end
if r<=5 then
for i=1,#WH-1 do if WH[i+1]-WH[i]==2 then line[i*3]="f" line[i*3+1]="f" end end
end
term.setCursorPos(x0,3+r) term.blit(string.rep(" ",#WH*3),string.rep("0",#WH*3),table.concat(line))
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write(sp and "Tap the keys" or "No speaker - CraftOS-PC: attach left speaker")
end
local function keyAt(x,y)
local rx=x-ox()+1
if rx<1 or rx>#WH*3 then return end
local row=y-3
if row<1 or row>KR then return end
if row<=5 then
for i=1,#WH-1 do
if WH[i+1]-WH[i]==2 and (rx==i*3 or rx==i*3+1) then return WH[i]+1 end
end
end
return WH[math.floor((rx-1)/3)+1]
end
local KM="asdfghjkl;"
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
if y==1 and x>=W-14 then ii=ii%#insts+1
else local m=keyAt(x,y) if m then play(m) end end
elseif e=="char" then
local i=KM:find(a,1,true)
if i and WH[i] then play(WH[i]) end
end
end
]=====]
DATA["apps/pong.lua"]=[=====[
local function openModem()
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then
if not rednet.isOpen(n) then rednet.open(n) end
return true
end
end
return false
end
local function lobby(proto,maxP,title)
local W,H=term.getSize()
local me=os.getComputerID()
local state,players,hostId,msg="menu",{me},nil,""
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setCursorPos(2,2) term.write(title.." - Multiplayer")
local function b(y,l,name,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(2,y) term.write(" "..l..string.rep(" ",19-#l)) btns[#btns+1]={y,name}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
if state=="menu" then
b(5,"Host a game","host",colors.blue,colors.white)
b(7,"Join a game","join",colors.lightGray,colors.black)
b(9,"Back","back",colors.lightGray,colors.black)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,12) term.write("Each player needs a modem. In CraftOS-PC:")
term.setCursorPos(2,13) term.write("attach top wireless_modem")
else
term.setCursorPos(2,4) term.write(state=="host" and "Waiting for players ("..#players.."/"..maxP..")" or "Joined. Waiting for the host to start...")
for i,id in ipairs(players) do
term.setCursorPos(4,5+i) term.write("Player "..i..(id==me and " (you)" or " (computer "..id..")"))
end
if state=="host" then b(12,"Start game","start",#players>=2 and colors.blue or colors.lightGray,#players>=2 and colors.white or colors.gray) end
b(14,"Cancel","cancel",colors.lightGray,colors.black)
end
if msg~="" then term.setBackgroundColor(colors.white) term.setTextColor(colors.red) term.setCursorPos(2,H-1) term.write(msg:sub(1,W-2)) end
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local act
for _,bn in ipairs(btns) do if c==bn[1] and b>=2 and b<=22 then act=bn[2] end end
if act=="host" then
if not openModem() then msg="No modem found." else
rednet.host(proto,"room"..me) state="host" players={me} msg=""
end
elseif act=="join" then
if not openModem() then msg="No modem found." else
msg="Searching..." draw()
local ids={rednet.lookup(proto)}
if #ids==0 then msg="No games found. Ask a friend to host first."
else hostId=ids[1] rednet.send(hostId,{t="join"},proto) state="join" msg="" end
end
elseif act=="start" and #players>=2 then
local seed=math.floor(os.clock()*1000+me)%100000
for _,id in ipairs(players) do
if id~=me then rednet.send(id,{t="start",players=players,seed=seed},proto) end
end
rednet.unhost(proto)
return {host=true,hostId=me,players=players,seed=seed,me=1}
elseif act=="cancel" or act=="back" then
if state=="host" then rednet.unhost(proto) end
return nil
end
elseif e=="rednet_message" and c==proto and type(b)=="table" then
local from,m=a,b
if state=="host" and m.t=="join" then
local have=false
for _,id in ipairs(players) do if id==from then have=true end end
if not have and #players<maxP then players[#players+1]=from end
for _,id in ipairs(players) do if id~=me then rednet.send(id,{t="plist",players=players},proto) end end
elseif state=="join" then
if m.t=="plist" then players=m.players
elseif m.t=="start" then
local idx=1
for i,id in ipairs(m.players) do if id==me then idx=i end end
return {host=false,hostId=hostId,players=m.players,seed=m.seed,me=idx}
end
end
end
end
end
local function indexOf(list,id) for i,v in ipairs(list) do if v==id then return i end end end
local FW,FH,PH=44,14,4
local proto="webos-pong"
local cfg=lobby(proto,2,"Pong")
if not cfg then return end
local me=os.getComputerID()
local isHost=cfg.host
local other
for _,id in ipairs(cfg.players) do if id~=me then other=id end end
local W,H=term.getSize()
local st={bx=22,by=7,vx=0.8,vy=0.2,p1=6,p2=6,s1=0,s2=0,over=false}
local function serve(d) st.bx=FW/2 st.by=FH/2 st.vx=0.8*d st.vy=(math.random()-0.5)*0.8 end
serve(1)
local function movePad(i,dy)
local k=(i==1) and "p1" or "p2"
st[k]=math.max(1,math.min(FH-PH+1,st[k]+dy))
end
local function tick()
if st.over then return end
st.bx=st.bx+st.vx st.by=st.by+st.vy
if st.by<1 then st.by=1 st.vy=-st.vy elseif st.by>FH then st.by=FH st.vy=-st.vy end
if st.vx<0 and st.bx<=3 then
if st.by>=st.p1-0.5 and st.by<=st.p1+PH-0.5 then
st.bx=3 st.vx=math.min(1.6,-st.vx*1.06) st.vy=st.vy+(st.by-(st.p1+PH/2-0.5))*0.15
elseif st.bx<1 then st.s2=st.s2+1 serve(1) end
elseif st.vx>0 and st.bx>=FW-2 then
if st.by>=st.p2-0.5 and st.by<=st.p2+PH-0.5 then
st.bx=FW-2 st.vx=-math.min(1.6,st.vx*1.06) st.vy=st.vy+(st.by-(st.p2+PH/2-0.5))*0.15
elseif st.bx>FW then st.s1=st.s1+1 serve(-1) end
end
st.vy=math.max(-1.2,math.min(1.2,st.vy))
if st.s1>=7 or st.s2>=7 then st.over=true end
end
local function draw()
W,H=term.getSize()
local ox=math.floor((W-FW)/2)+1
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(1,1) term.write(" PONG   "..st.s1.."  -  "..st.s2.."     You are "..(isHost and "LEFT (cyan)" or "RIGHT (pink)"))
term.setBackgroundColor(colors.gray)
term.setCursorPos(ox,2) term.write(string.rep(" ",FW))
term.setCursorPos(ox,FH+3) term.write(string.rep(" ",FW))
for y=1,FH,2 do term.setCursorPos(ox+math.floor(FW/2),y+2) term.write(" ") end
term.setBackgroundColor(colors.cyan)
for k=0,PH-1 do term.setCursorPos(ox+1,st.p1+k+2) term.write(" ") end
term.setBackgroundColor(colors.pink)
for k=0,PH-1 do term.setCursorPos(ox+FW-2,st.p2+k+2) term.write(" ") end
term.setBackgroundColor(colors.yellow)
term.setCursorPos(ox+math.floor(st.bx+0.5)-1,math.floor(st.by+0.5)+2) term.write(" ")
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write(st.over and "Game over - host: press R" or "Up/Down or tap the top/bottom half   Q quit")
end
local function push(dy)
if isHost then movePad(1,dy) else rednet.send(other,{t="mv",dy=dy},proto) end
end
local tk=isHost and os.startTimer(0.08) or nil
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="key" then
if a==keys.q then break
elseif a==keys.up or a==keys.w then push(-2) elseif a==keys.down or a==keys.s then push(2)
elseif a==keys.r and isHost and st.over then st.s1,st.s2,st.over=0,0,false serve(1) end
elseif e=="mouse_click" then
if c>=3 and c<=FH+2 then push((c-2)<=FH/2 and -2 or 2) end
elseif e=="timer" and isHost and a==tk then
tick()
rednet.send(other,{t="st",bx=st.bx,by=st.by,p1=st.p1,p2=st.p2,s1=st.s1,s2=st.s2,over=st.over},proto)
tk=os.startTimer(0.08)
elseif e=="rednet_message" and c==proto and type(b)=="table" then
if isHost and b.t=="mv" then movePad(2,b.dy)
elseif not isHost and b.t=="st" then st=b end
end
end
]=====]
DATA["apps/racing.lua"]=[=====[
local function openModem()
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then
if not rednet.isOpen(n) then rednet.open(n) end
return true
end
end
return false
end
local function lobby(proto,maxP,title)
local W,H=term.getSize()
local me=os.getComputerID()
local state,players,hostId,msg="menu",{me},nil,""
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setCursorPos(2,2) term.write(title.." - Multiplayer")
local function b(y,l,name,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(2,y) term.write(" "..l..string.rep(" ",19-#l)) btns[#btns+1]={y,name}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
if state=="menu" then
b(5,"Host a game","host",colors.blue,colors.white)
b(7,"Join a game","join",colors.lightGray,colors.black)
b(9,"Back","back",colors.lightGray,colors.black)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,12) term.write("Each player needs a modem. In CraftOS-PC:")
term.setCursorPos(2,13) term.write("attach top wireless_modem")
else
term.setCursorPos(2,4) term.write(state=="host" and "Waiting for players ("..#players.."/"..maxP..")" or "Joined. Waiting for the host to start...")
for i,id in ipairs(players) do
term.setCursorPos(4,5+i) term.write("Player "..i..(id==me and " (you)" or " (computer "..id..")"))
end
if state=="host" then b(12,"Start game","start",#players>=2 and colors.blue or colors.lightGray,#players>=2 and colors.white or colors.gray) end
b(14,"Cancel","cancel",colors.lightGray,colors.black)
end
if msg~="" then term.setBackgroundColor(colors.white) term.setTextColor(colors.red) term.setCursorPos(2,H-1) term.write(msg:sub(1,W-2)) end
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local act
for _,bn in ipairs(btns) do if c==bn[1] and b>=2 and b<=22 then act=bn[2] end end
if act=="host" then
if not openModem() then msg="No modem found." else
rednet.host(proto,"room"..me) state="host" players={me} msg=""
end
elseif act=="join" then
if not openModem() then msg="No modem found." else
msg="Searching..." draw()
local ids={rednet.lookup(proto)}
if #ids==0 then msg="No games found. Ask a friend to host first."
else hostId=ids[1] rednet.send(hostId,{t="join"},proto) state="join" msg="" end
end
elseif act=="start" and #players>=2 then
local seed=math.floor(os.clock()*1000+me)%100000
for _,id in ipairs(players) do
if id~=me then rednet.send(id,{t="start",players=players,seed=seed},proto) end
end
rednet.unhost(proto)
return {host=true,hostId=me,players=players,seed=seed,me=1}
elseif act=="cancel" or act=="back" then
if state=="host" then rednet.unhost(proto) end
return nil
end
elseif e=="rednet_message" and c==proto and type(b)=="table" then
local from,m=a,b
if state=="host" and m.t=="join" then
local have=false
for _,id in ipairs(players) do if id==from then have=true end end
if not have and #players<maxP then players[#players+1]=from end
for _,id in ipairs(players) do if id~=me then rednet.send(id,{t="plist",players=players},proto) end end
elseif state=="join" then
if m.t=="plist" then players=m.players
elseif m.t=="start" then
local idx=1
for i,id in ipairs(m.players) do if id==me then idx=i end end
return {host=false,hostId=hostId,players=m.players,seed=m.seed,me=idx}
end
end
end
end
end
local function indexOf(list,id) for i,v in ipairs(list) do if v==id then return i end end end
local TL,LANES=300,3
local proto="webos-racing"
local cfg=lobby(proto,4,"Racing")
if not cfg then return end
local me=os.getComputerID()
local players=cfg.players
local N=#players
local myIdx=cfg.me
local W,H=term.getSize()
local cols={colors.red,colors.blue,colors.yellow,colors.lime}
local seed=cfg.seed
local function rnd(n) seed=(seed*1103515245+12345)%2147483648 return seed%n+1 end
local obs={}
do local x=14 while x<TL-8 do obs[#obs+1]={x=x,l=rnd(LANES)} x=x+5+rnd(7) end end
local hitMine={}
local car={}
for _,id in ipairs(players) do car[id]={x=0,lane=2,v=0} end
local mine=car[me]
local nitro,vmax=3,11
local t0=os.clock()+3
local tk=os.startTimer(0.1)
local function tick()
local now=os.clock()
if now<t0 or mine.fin then return end
local prev=mine.x
if mine.v>vmax then mine.v=math.max(vmax,mine.v-0.5) else mine.v=math.min(vmax,mine.v+0.7) end
mine.x=mine.x+mine.v*0.1
for i,o in ipairs(obs) do
if not hitMine[i] and o.l==mine.lane and prev<o.x+1 and mine.x>=o.x then hitMine[i]=true mine.v=2 end
end
if mine.x>=TL then
mine.x=TL mine.fin=now-t0
rednet.broadcast({t="fin",time=mine.fin},proto)
end
rednet.broadcast({t="pos",x=mine.x,l=mine.lane},proto)
end
local btns={}
local function laneUp() if mine.lane>1 then mine.lane=mine.lane-1 end end
local function laneDown() if mine.lane<LANES then mine.lane=mine.lane+1 end end
local function boost() if nitro>0 and os.clock()>=t0 then nitro=nitro-1 mine.v=mine.v+5 end end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(1,1)
term.write(" Racing  P"..myIdx.."   Speed "..math.floor(mine.v*10).." km/h   Nitro "..nitro)
local bw=W-14
for i,id in ipairs(players) do
local c=car[id]
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,1+i) term.write(" P"..i..(id==me and "*" or " ").." ")
term.setBackgroundColor(colors.gray) term.write(string.rep(" ",bw))
term.setBackgroundColor(cols[i]) term.setCursorPos(6,1+i) term.write(string.rep(" ",math.floor(bw*c.x/TL)))
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(7+bw,1+i) term.write(c.fin and string.format("%.1fs",c.fin) or math.floor(c.x/TL*100).."%")
end
local ry0=N+3
for l=1,LANES do
term.setBackgroundColor(l%2==1 and colors.gray or colors.black)
for r=0,1 do term.setCursorPos(1,ry0+(l-1)*2+r) term.write(string.rep(" ",W)) end
end
local cx0=math.floor(mine.x)-7
local function col(wx) return math.floor(wx)-cx0+1 end
local fx=col(TL)
if fx>=1 and fx<=W then
for r=0,LANES*2-1 do
term.setBackgroundColor(r%2==0 and colors.white or colors.black) term.setCursorPos(fx,ry0+r) term.write(" ")
end
end
term.setBackgroundColor(colors.orange)
for i,o in ipairs(obs) do
local sx=col(o.x)
if not hitMine[i] and sx>=1 and sx<=W then
for r=0,1 do term.setCursorPos(sx,ry0+(o.l-1)*2+r) term.write(" ") end
end
end
for i,id in ipairs(players) do
local c=car[id]
local sx=col(c.x)
for r=0,1 do
term.setBackgroundColor(cols[i]) term.setTextColor(colors.white)
for k=0,2 do
local x=sx-2+k
if x>=1 and x<=W then term.setCursorPos(x,ry0+(c.lane-1)*2+r) term.write(r==0 and k==1 and tostring(i) or " ") end
end
end
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
local now=os.clock()
if now<t0 then
local n=math.ceil(t0-now)
term.setCursorPos(math.floor(W/2)-1,ry0+7) term.write(n>0 and (" "..n.." ") or "GO!")
elseif mine.fin then
local list={}
for i,id in ipairs(players) do if car[id].fin then list[#list+1]={i,car[id].fin} end end
table.sort(list,function(a,b) return a[2]<b[2] end)
term.setCursorPos(2,ry0+7) term.write("Finished! Results:")
for k,e in ipairs(list) do term.setCursorPos(4,ry0+7+k) term.write(k..". P"..e[1].."  "..string.format("%.1fs",e[2])) end
end
btns={}
term.setBackgroundColor(colors.black) term.setCursorPos(1,H) term.clearLine()
local bx=2
local function tb(l,fn)
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(bx,H) term.write(" "..l.." ") btns[#btns+1]={bx,#l+2,fn} bx=bx+#l+3
end
tb("Up",laneUp) tb("Down",laneDown) tb("Nitro",boost)
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tk then tick() tk=os.startTimer(0.1)
elseif e=="mouse_click" and c==H then
for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() break end end
elseif e=="key" then
if a==keys.q then break
elseif (a==keys.up or a==keys.w) and mine.lane>1 then mine.lane=mine.lane-1
elseif (a==keys.down or a==keys.s) and mine.lane<LANES then mine.lane=mine.lane+1
elseif a==keys.space and nitro>0 and os.clock()>=t0 then nitro=nitro-1 mine.v=mine.v+5 end
elseif e=="rednet_message" and c==proto and type(b)=="table" and car[a] then
if b.t=="pos" then car[a].x=b.x car[a].lane=b.l
elseif b.t=="fin" then car[a].fin=b.time car[a].x=TL end
end
end
]=====]
DATA["apps/settings.lua"]=[=====[
local W,H=term.getSize()
local SET="/.webos_settings"
local settings={}
local function loadS()
settings={}
if fs.exists(SET) then
local f=fs.open(SET,"r") local o=textutils.unserialize(f.readAll()) f.close()
if type(o)=="table" then settings=o end
end
end
loadS()
local LT=nil
if fs.exists("/lang.lua") then local lok,lr=pcall(dofile,"/lang.lua") if lok and type(lr)=="table" then LT=lr end end
local function tr(s) local d=LT and LT[settings.lang or "en"] return (d and d[s]) or s end
local function save()
local f=fs.open(SET,"w") f.write(textutils.serialize(settings)) f.close()
os.queueEvent("webos_settings")
end
local pages={"System","Personalize","Taskbar","Desktop","Display","Sound","Network","Lock screen","Account","Shortcuts","Language","Themes","Quick panel"}
local amsg=""
local SHORT={{"explorer","File Explorer"},{"notepad","Notepad"},{"wordpad","WordPad"},{"paint","Paint"},{"calc","Calculator"},{"media","Media Player"},{"browser","Edge"},{"snip","Snipping Tool"},{"sticky","Sticky Notes"},{"clock","Clock"},{"calendar","Calendar"},{"taskman","Task Manager"},{"todo","To Do"},{"photos","Photos"},{"games","Games"},{"stopwatch","Stopwatch"},{"sysinfo","System Info"},{"converter","Converter"},{"piano","Piano"},{"messenger","Messenger"},{"cmd","Terminal"},{"settings","Settings"}}
local page=tonumber(({...})[1]) or 1
local btns={}
local accents={{"Blue",0x0067C0,colors.lightBlue},{"Green",0x107C10,colors.green},{"Purple",0x744DA9,colors.purple},
{"Orange",0xF7630C,colors.orange},{"Red",0xC42B1C,colors.red},{"Teal",0x00B7C3,colors.cyan},
{"Pink",0xE3008C,colors.pink},{"Brown",0x8E562E,colors.brown},
{"Lime",0x6CCB5F,colors.lime},{"Yellow",0xFCE100,colors.yellow},{"Magenta",0xC239B3,colors.magenta},{"Slate",0x4A6572,colors.gray}}
local walls={{"Accent",colors.blue},{"Purple",colors.purple},{"Green",colors.green},{"Black",colors.black},
{"Gray",colors.gray},{"Teal",colors.cyan},{"Red",colors.red},{"Brown",colors.brown},
{"Orange",colors.orange},{"Pink",colors.pink},{"Magenta",colors.magenta},{"Lime",colors.lime}}
local function hot(x,y,w,fn) btns[#btns+1]={x,y,w,fn} end
local function button(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hot(x,y,#label+2,fn)
return x+#label+3
end
local function swatch(x,y,color,sel,fn)
term.setBackgroundColor(color) term.setTextColor(colors.white)
term.setCursorPos(x,y) term.write(sel and "[*]" or "   ") hot(x,y,3,fn)
end
local function text(x,y,s,fg)
term.setBackgroundColor(colors.white) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(s)
end
local function ask(msg)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read()
end
local lmsg=""
local function hashpw(pw,salt)
local s=salt..pw..salt
local h1,h2=5381,52711
for r=1,40 do
for i=1,#s do
local c=s:byte(i)
h1=(h1*33+c+r)%4294967296
h2=(h2*131+c*7+h1)%4294967296
end
end
local function hex(n)
local o=""
for i=1,8 do local d=n%16 o=("0123456789abcdef"):sub(d+1,d+1)..o n=math.floor(n/16) end
return o
end
return hex(h1)..hex(h2)
end
local function askpw(msg)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read("*") or ""
end
local function hasPw() return type(settings.lockHash)=="string" and settings.lockHash~="" end
local function checkCurrent()
if not hasPw() then return true end
local cur=askpw("Current password:")
if hashpw(cur,settings.lockSalt or "")==settings.lockHash then return true end
lmsg="Wrong password." return false
end
local function setPassword()
lmsg=""
if not checkCurrent() then return end
local p1=askpw("New password:")
if p1=="" then lmsg="Cancelled." return end
if #p1>24 then lmsg="Max 24 characters." return end
local p2=askpw("Repeat password:")
if p1~=p2 then lmsg="Passwords do not match." return end
local salt=tostring(math.floor((os.epoch and os.epoch("utc")) or (os.clock()*1000)))..math.random(100000,999999)
settings.lockSalt=salt settings.lockHash=hashpw(p1,salt)
lmsg="Password saved." save()
end
local function removePassword()
lmsg=""
if not checkCurrent() then return end
settings.lockHash=nil settings.lockSalt=nil
lmsg="Password removed." save()
end
local function toggle(x,y,label,key,def)
local on=settings[key]
if on==nil then on=def end
button(x,y,(on and "[x] " or "[ ] ")..label,function() settings[key]=not on save() end,on and colors.lightBlue or colors.lightGray)
end
local function stepper(x,y,label,key,def,minv,maxv,step)
local v=settings[key] or def
text(x,y,label)
local bx=button(x,y+1,"-",function() settings[key]=math.max(minv,math.floor((v-step)*100+0.5)/100) save() end)
text(bx,y+1,string.format("%.2f",v))
button(bx+6,y+1,"+",function() settings[key]=math.min(maxv,math.floor((v+step)*100+0.5)/100) save() end)
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
for r=1,H do term.setBackgroundColor(colors.lightGray) term.setCursorPos(1,r) term.write(string.rep(" ",15)) end
for i,n in ipairs(pages) do
local y=2+(i-1)*((H>=2*#pages+2) and 2 or 1)
term.setBackgroundColor(i==page and colors.white or colors.lightGray)
term.setTextColor(i==page and colors.blue or colors.black)
term.setCursorPos(2,y) term.write((" "..tr(n)..string.rep(" ",14)):sub(1,14))
hot(1,y,15,function() page=i end)
end
local x=18
text(x,1,tr(pages[page]),colors.gray)
if page==1 then
text(x,3,"WebOS 11")
local wv="?" if fs.exists("/.webos_version") then local vf=fs.open("/.webos_version","r") wv=vf.readLine() or "?" vf.close() end
text(x,9,"Version: "..wv)
text(x,5,"Device:  "..(os.getComputerLabel() or ("Computer "..os.getComputerID())))
text(x,6,"ID:      "..os.getComputerID())
text(x,7,"System:  "..tostring(os.version()))
text(x,8,"Screen:  "..W.."x"..H)
local bx=button(x,10,"Rename PC",function() local n=ask("New name:") if n~="" then os.setComputerLabel(n) end end)
button(bx,10,"Reset settings",function() if checkCurrent() then fs.delete(SET) loadS() os.queueEvent("webos_settings") end end)
button(x,12,"Check for updates",function() if webos_launch then webos_launch("/apps/store.lua","App Store","update") end end,colors.blue,colors.white)
elseif page==2 then
text(x,3,"Theme")
local dk=settings.theme=="dark"
local nx=button(x,4,"Light",function() settings.theme="light" save() end,(not dk) and colors.blue or colors.lightGray,(not dk) and colors.white or colors.black)
button(nx,4,"Dark",function() settings.theme="dark" save() end,dk and colors.blue or colors.lightGray,dk and colors.white or colors.black)
text(x,6,"Accent color")
for i,a in ipairs(accents) do swatch(x+((i-1)%8)*4,7+math.floor((i-1)/8),a[3],(settings.accent or 0x0067C0)==a[2],function() settings.accent=a[2] save() end) end
text(x,9,"Wallpaper color")
for i,w in ipairs(walls) do swatch(x+((i-1)%8)*4,10+math.floor((i-1)/8),w[2],(settings.wall or colors.blue)==w[2],function() settings.wall=w[2] save() end) end
text(x,12,"Wallpaper style")
local st=settings.style or "solid"
local sx=button(x,13,"Solid",function() settings.style="solid" save() end,st=="solid" and colors.lightBlue or colors.lightGray)
local sx2=button(sx,13,"Bands",function() settings.style="bands" save() end,st=="bands" and colors.lightBlue or colors.lightGray)
local sx3=button(sx2,13,"Dots",function() settings.style="dots" save() end,st=="dots" and colors.lightBlue or colors.lightGray)
local sx4=button(sx3,13,"Lines",function() settings.style="lines" save() end,st=="lines" and colors.lightBlue or colors.lightGray)
button(sx4,13,"Grid",function() settings.style="grid" save() end,st=="grid" and colors.lightBlue or colors.lightGray)
elseif page==3 then
toggle(x,3,"24-hour clock","h24",true)
toggle(x,5,"Show seconds","secs",false)
toggle(x,7,"Show date","showDate",true)
text(x,9,"Taskbar buttons")
local tb1=button(x,10,"Icons",function() settings.taskStyle=nil save() end,settings.taskStyle~="text" and colors.lightBlue or colors.lightGray)
button(tb1,10,"Text",function() settings.taskStyle="text" save() end,settings.taskStyle=="text" and colors.lightBlue or colors.lightGray)
text(x,12,"Alignment")
local tb2=button(x,13,"Center",function() settings.taskAlign=nil save() end,settings.taskAlign~="left" and colors.lightBlue or colors.lightGray)
button(tb2,13,"Left",function() settings.taskAlign="left" save() end,settings.taskAlign=="left" and colors.lightBlue or colors.lightGray)
text(x,15,"Tip: right-click the taskbar or the desktop.",colors.gray)
elseif page==4 then
toggle(x,3,"Show logo","logo",true)
toggle(x,5,"Show desktop icons","icons",true)
text(x,8,"New windows open")
local sm=settings.size or "auto"
local bx=x
for _,m in ipairs({{"auto","Auto"},{"max","Maximized"},{"rest","Restored"}}) do
bx=button(bx,9,m[2],function() settings.size=m[1] save() end,sm==m[1] and colors.lightBlue or colors.lightGray)
end
text(x,11,"Title bars")
local ts=settings.titleStyle or "light"
local tx=x
for _,m in ipairs({{"light","Light"},{"accent","Accent"},{"dark","Dark"}}) do
tx=button(tx,12,m[2],function() settings.titleStyle=m[1] save() end,ts==m[1] and colors.lightBlue or colors.lightGray)
end
elseif page==5 then
stepper(x,3,"Brightness (0.4 - 1.0)","bright",1,0.4,1,0.1)
toggle(x,7,"Night light","night",false)
elseif page==6 then
local sp=peripheral.find("speaker")
local tp=peripheral.find("tape_drive")
text(x,3,sp and "Speaker: connected" or "Speaker: not found",sp and colors.green or colors.red)
text(x,4,tp and "Tape drive: connected" or "Tape drive: not found",tp and colors.green or colors.red)
stepper(x,6,"Volume (0 - 3)","vol",1,0,3,0.25)
toggle(x,10,"Mute","mute",false)
button(x,12,"Test sound",function() if sp then sp.playNote("harp",settings.mute and 0 or (settings.vol or 1),12) end end,colors.blue,colors.white)
elseif page==7 then
text(x,3,"Computer ID: "..os.getComputerID())
local row=5
for _,n in ipairs(peripheral.getNames()) do
if row<H-3 then
local t=peripheral.getType(n)
text(x,row,n..": "..t..((t=="modem" and rednet.isOpen(n)) and " (open)" or ""))
row=row+1
end
end
if row==5 then text(x,5,"No peripherals found.",colors.red) end
button(x,H-2,"Open modems",function()
for _,n in ipairs(peripheral.getNames()) do if peripheral.getType(n)=="modem" and not rednet.isOpen(n) then rednet.open(n) end end
end)
elseif page==8 then
local has=hasPw()
text(x,3,"Password: "..(has and "Set" or "Not set"),has and colors.green or colors.red)
local bx=button(x,5,has and "Change password" or "Set password",function() setPassword() end,colors.blue,colors.white)
if has then button(bx,5,"Remove",function() removePassword() end) end
if lmsg~="" then text(x,7,lmsg,(lmsg:find("saved") or lmsg:find("removed")) and colors.green or colors.red) end
toggle(x,9,"Lock screen at startup","lockBoot",true)
text(x,11,"Auto-lock after")
local al=settings.autoLock or 0
local ax=x
for _,m in ipairs({0,1,5,10,30}) do
ax=button(ax,12,m==0 and "Off" or (m.."m"),function() settings.autoLock=m save() end,al==m and colors.lightBlue or colors.lightGray)
end
text(x,14,"Lock now: Ctrl+L or Start > Lock",colors.gray)
elseif page==9 then
local nm=(settings.userName and settings.userName~="") and settings.userName or "(not set)"
text(x,3,"Name: "..nm)
button(x,5,"Change name",function() local n=ask("Your name:") if n~="" then settings.userName=n:sub(1,20) save() end end,colors.blue,colors.white)
text(x,8,"Welcome screen")
button(x,9,"Show it at next start",function() settings.welcomed=nil save() amsg="Restart to see the Welcome screen." end)
button(x,11,"Restart now",function() os.reboot() end)
if amsg~="" then text(x,13,amsg,colors.green) end
elseif page==10 then
local list={}
for _,a in ipairs(SHORT) do if fs.exists("/apps/"..a[1]..".lua") then list[#list+1]=a end end
local cur=settings.desk or {"explorer","browser","notepad","cmd"}
text(x,3,"Desktop shortcuts (click to change)")
for i=1,4 do
local f=cur[i] or "explorer"
local nm=f
for _,a in ipairs(list) do if a[1]==f then nm=a[2] end end
button(x,4+i,i..". "..nm,function()
if #list==0 then return end
local idx=1
for k,a in ipairs(list) do if a[1]==f then idx=k end end
local nx=list[idx%#list+1]
local d={cur[1] or "explorer",cur[2] or "browser",cur[3] or "notepad",cur[4] or "cmd"}
d[i]=nx[1] settings.desk=d save()
end)
end
text(x,10,"Open at startup")
local au=settings.autostart
button(x,11,au and ("App: "..au) or "None (click to pick)",function()
local idx=0
for k,a in ipairs(list) do if a[1]==au then idx=k end end
local nx=list[idx+1]
settings.autostart=nx and nx[1] or nil save()
end)
text(x,13,"Icon style")
local ist=settings.iconStyle
local b1=button(x,14,"Win11",function() settings.iconStyle=nil save() end,(ist==nil) and colors.lightBlue or colors.lightGray)
local b2=button(b1,14,"Tile",function() settings.iconStyle="tile" save() end,ist=="tile" and colors.lightBlue or colors.lightGray)
button(b2,14,"Classic",function() settings.iconStyle="flat" save() end,ist=="flat" and colors.lightBlue or colors.lightGray)
elseif page==11 then
text(x,3,tr("Choose your language"))
local order=LT and LT.order or {"en"}
for i,code in ipairs(order) do
local sel=(settings.lang or "en")==code
button(x,3+i*2-1,(LT and LT.name[code]) or code,function() settings.lang=code save() end,sel and colors.blue or colors.lightGray,sel and colors.white or colors.black)
end
text(x,3+#order*2+1,"Only Latin letters can be shown.",colors.gray)
elseif page==12 then
text(x,3,"One tap changes theme, colors and wallpaper")
local PRE={
{"Classic Blue",{theme="light",accent=0x0067C0,wall=colors.blue,style="solid"}},
{"Midnight",{theme="dark",accent=0x744DA9,wall=colors.black,style="dots"}},
{"Forest",{theme="dark",accent=0x107C10,wall=colors.green,style="bands"}},
{"Sunset",{theme="light",accent=0xF7630C,wall=colors.red,style="bands"}},
{"Ocean",{theme="light",accent=0x00B7C3,wall=colors.cyan,style="lines"}},
{"Rose",{theme="light",accent=0xE3008C,wall=colors.pink,style="solid"}},
{"Slate",{theme="dark",accent=0x0067C0,wall=colors.gray,style="grid"}},
{"Retro",{theme="dark",accent=0x6CCB5F,wall=colors.black,style="grid"}},
{"Mocha",{theme="light",accent=0x8E562E,wall=colors.brown,style="solid"}},
{"Neon",{theme="dark",accent=0xC239B3,wall=colors.black,style="lines"}}}
for i,pr in ipairs(PRE) do
local col=(i-1)%2
local row=math.floor((i-1)/2)
button(x+col*16,5+row*2,pr[1],function() for k,v in pairs(pr[2]) do settings[k]=v end save() end,colors.lightGray,colors.black)
end
elseif page==13 then
text(x,3,"Pick up to 12 tiles (click the clock to see them)")
local ALLQ={{"dark","Dark mode"},{"night","Night"},{"net","Network"},{"sound","Sound"},{"display","Display"},{"settings","Settings"},
{"lock","Lock"},{"wall","Wallpaper"},{"accent","Accent"},{"secs","Seconds"},{"icons","Icons"},{"tasks","Tasks"},
{"calc","Calculator"},{"notes","Notes"},{"camera","Camera"},{"games","Games"},{"call","Call"},{"alarm","Alarm"},
{"paint","Paint"},{"files","Files"},{"cmd","Terminal"},{"clock","Clock"}}
local sel=settings.qtiles
if type(sel)~="table" or #sel==0 then sel={"dark","night","net","sound","display","settings","lock","wall","accent","secs","icons","tasks"} end
local function has(id) for _,v in ipairs(sel) do if v==id then return true end end return false end
for i,q in ipairs(ALLQ) do
local col=(i-1)%2
local row=math.floor((i-1)/2)
local on=has(q[1])
button(x+col*17,5+row,(on and "[x] " or "[ ] ")..q[2],function()
local n={}
if on then for _,v in ipairs(sel) do if v~=q[1] then n[#n+1]=v end end
else for _,v in ipairs(sel) do n[#n+1]=v end if #n<12 then n[#n+1]=q[1] end end
settings.qtiles=n save()
end,on and colors.lightBlue or colors.lightGray,colors.black)
end
button(x,17,"Reset to default",function() settings.qtiles=nil save() end,colors.gray,colors.white)
end
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(btns) do
if c==h[2] and b>=h[1] and b<h[1]+h[3] then h[4]() break end
end
end
end
]=====]
DATA["apps/snake.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local GW,GH=24,13
local W,H=term.getSize()
local snake,dir,ndir,apple,score,alive,tm
local best=HS.get("snake")
local function place()
while true do
local x,y=math.random(GW),math.random(GH)
local ok=true
for _,s in ipairs(snake) do if s[1]==x and s[2]==y then ok=false break end end
if ok then apple={x,y} return end
end
end
local function reset()
snake={{12,7},{11,7},{10,7}} dir={1,0} ndir=dir score=0 alive=true place()
end
local function turn(dx,dy) if not (dx==-dir[1] and dy==-dir[2]) then ndir={dx,dy} end end
local function step()
if not alive then return end
dir=ndir
local h=snake[1]
local nx,ny=h[1]+dir[1],h[2]+dir[2]
if nx<1 or nx>GW or ny<1 or ny>GH then alive=false return end
for i=1,#snake-1 do local s=snake[i] if s[1]==nx and s[2]==ny then alive=false return end end
table.insert(snake,1,{nx,ny})
if nx==apple[1] and ny==apple[2] then
score=score+1 if score>best then best=score HS.set("snake",best) end place()
else table.remove(snake) end
end
local function draw()
W,H=term.getSize()
local ox=math.floor((W-GW*2)/2)+1
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(1,1) term.write(" Snake   Score "..score.."   Best "..best..(alive and "" or "   GAME OVER - tap or press R"))
term.setBackgroundColor(colors.gray)
for y=1,GH do term.setCursorPos(ox,y+1) term.write(string.rep(" ",GW*2)) end
term.setBackgroundColor(colors.red) term.setCursorPos(ox+(apple[1]-1)*2,apple[2]+1) term.write("  ")
for i,s in ipairs(snake) do
term.setBackgroundColor(i==1 and colors.green or colors.lime)
term.setCursorPos(ox+(s[1]-1)*2,s[2]+1) term.write("  ")
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write("Tap the field to steer toward the tap")
end
reset()
tm=os.startTimer(0.16)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tm then step() tm=os.startTimer(0.16)
elseif e=="key" then
if a==keys.up or a==keys.w then turn(0,-1) elseif a==keys.down or a==keys.s then turn(0,1)
elseif a==keys.left or a==keys.a then turn(-1,0) elseif a==keys.right or a==keys.d then turn(1,0)
elseif a==keys.r then reset() end
elseif e=="mouse_click" then
if not alive then reset() else
local ox=math.floor((W-GW*2)/2)+1
local cx,cy=math.floor((b-ox)/2)+1,c-1
local hd=snake[1]
local dx,dy=cx-hd[1],cy-hd[2]
if math.abs(dx)>=math.abs(dy) then if dx~=0 then turn(dx>0 and 1 or -1,0) end
elseif dy~=0 then turn(0,dy>0 and 1 or -1) end
end
end
end
]=====]
DATA["apps/snip.lua"]=[=====[
local W,H=term.getSize()
local orig=term.current()
local unp=unpack or table.unpack
local function ensure() if not fs.exists("/snips") then fs.makeDir("/snips") end end
local function capture(prog)
W,H=term.getSize()
local win=window.create(orig,1,1,W,H,true)
if not win.getLine then print("This CC:Tweaked version has no window.getLine") sleep(2) return end
local function snip()
local w,h=win.getSize()
local lines={}
for y=1,h do local t,f,b=win.getLine(y) lines[y]={t,f,b} end
local function frame(x1,y1,x2,y2)
for y=1,h do orig.setCursorPos(1,y) orig.blit(lines[y][1],lines[y][2],lines[y][3]) end
if x1 then
local a,b,c,d=math.min(x1,x2),math.min(y1,y2),math.max(x1,x2),math.max(y1,y2)
for y=b,d do for x=a,c do
if x==a or x==c or y==b or y==d then
orig.setCursorPos(x,y) orig.blit(lines[y][1]:sub(x,x),"0","e")
end
end end
end
orig.setCursorPos(1,1) orig.setBackgroundColor(colors.black) orig.setTextColor(colors.yellow)
orig.write(" Drag to select - Enter=all - Q=cancel ")
end
frame()
local x1,y1,x2,y2,done
while true do
local e,a,x,y=os.pullEventRaw()
if x then x=math.max(1,math.min(w,x)) end
if y then y=math.max(1,math.min(h,y)) end
if e=="mouse_click" then x1,y1,x2,y2=x,y,x,y frame(x1,y1,x2,y2)
elseif e=="mouse_drag" and x1 then x2,y2=x,y frame(x1,y1,x2,y2)
elseif e=="mouse_up" and x1 then x2,y2=x,y done=true break
elseif e=="key" then
if a==keys.enter then x1,y1,x2,y2=1,1,w,h done=true break
elseif a==keys.q then break end
elseif e=="terminate" then break end
end
if done then
local a,b,c,d=math.min(x1,x2),math.min(y1,y2),math.max(x1,x2),math.max(y1,y2)
local out={}
for y=b,d do out[#out+1]={lines[y][1]:sub(a,c),lines[y][2]:sub(a,c),lines[y][3]:sub(a,c)} end
ensure()
local n=1
while fs.exists("/snips/snip"..n..".snip") do n=n+1 end
local f=fs.open("/snips/snip"..n..".snip","w")
f.write(textutils.serialize({w=c-a+1,h=d-b+1,lines=out}))
f.close()
end
end
local co=coroutine.create(function() shell.run(prog) end)
local old=term.redirect(win)
local ev,filter={},nil
while coroutine.status(co)~="dead" do
if ev[1]=="key" and ev[2]==keys.f12 then
snip() win.redraw()
if win.restoreCursor then win.restoreCursor() end
else
if ev[1]=="term_resize" then W,H=orig.getSize() win.reposition(1,1,W,H) end
if filter==nil or filter==ev[1] or ev[1]=="terminate" then
local ok,r=coroutine.resume(co,unp(ev))
filter=r
if not ok then break end
end
end
ev={os.pullEventRaw()}
end
term.redirect(old)
end
local function view()
ensure()
local list=fs.list("/snips")
if #list==0 then print("No snips yet.") sleep(1.5) return end
for i,n in ipairs(list) do print(i..") "..n) end
write("Number: ")
local n=tonumber(read())
if n and list[n] then
local f=fs.open("/snips/"..list[n],"r")
local s=textutils.unserialize(f.readAll())
f.close()
term.setBackgroundColor(colors.black) term.clear()
for y,l in ipairs(s.lines) do term.setCursorPos(1,y) term.blit(l[1],l[2],l[3]) end
os.pullEvent("key")
end
end
local function ask(msg)
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,H-1) term.clearLine() term.write(msg.." ")
return read()
end
local running=true
while running do
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setCursorPos(2,2) term.write("Snipping Tool")
term.setTextColor(colors.gray)
term.setCursorPos(2,4) term.write("Run a program in this window, press F12 to")
term.setCursorPos(2,5) term.write("freeze the screen, then drag to capture.")
local btns={}
local function b(y,l,fn,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(2,y) term.write(" "..l..string.rep(" ",18-#l)) btns[#btns+1]={y,fn}
end
local function newSnip() local p=ask("Program (blank = shell):") if p=="" then p="shell" end capture(p) end
b(7,"New snip",newSnip,colors.blue,colors.white)
b(9,"View snips",function() term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear() term.setCursorPos(1,1) view() end,colors.lightGray,colors.black)
b(11,"Exit",function() running=false end,colors.lightGray,colors.black)
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(btns) do if y==h[1] and x>=2 and x<=20 then h[2]() break end end
elseif e=="char" then
if a=="1" then newSnip() elseif a=="2" then term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear() term.setCursorPos(1,1) view() elseif a=="3" then running=false end
end
end
]=====]
DATA["apps/soccer.lua"]=[=====[
local function openModem()
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then
if not rednet.isOpen(n) then rednet.open(n) end
return true
end
end
return false
end
local function lobby(proto,maxP,title)
local W,H=term.getSize()
local me=os.getComputerID()
local state,players,hostId,msg="menu",{me},nil,""
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setCursorPos(2,2) term.write(title.." - Multiplayer")
local function b(y,l,name,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(2,y) term.write(" "..l..string.rep(" ",19-#l)) btns[#btns+1]={y,name}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
if state=="menu" then
b(5,"Host a game","host",colors.blue,colors.white)
b(7,"Join a game","join",colors.lightGray,colors.black)
b(9,"Back","back",colors.lightGray,colors.black)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,12) term.write("Each player needs a modem. In CraftOS-PC:")
term.setCursorPos(2,13) term.write("attach top wireless_modem")
else
term.setCursorPos(2,4) term.write(state=="host" and "Waiting for players ("..#players.."/"..maxP..")" or "Joined. Waiting for the host to start...")
for i,id in ipairs(players) do
term.setCursorPos(4,5+i) term.write("Player "..i..(id==me and " (you)" or " (computer "..id..")"))
end
if state=="host" then b(12,"Start game","start",#players>=2 and colors.blue or colors.lightGray,#players>=2 and colors.white or colors.gray) end
b(14,"Cancel","cancel",colors.lightGray,colors.black)
end
if msg~="" then term.setBackgroundColor(colors.white) term.setTextColor(colors.red) term.setCursorPos(2,H-1) term.write(msg:sub(1,W-2)) end
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local act
for _,bn in ipairs(btns) do if c==bn[1] and b>=2 and b<=22 then act=bn[2] end end
if act=="host" then
if not openModem() then msg="No modem found." else
rednet.host(proto,"room"..me) state="host" players={me} msg=""
end
elseif act=="join" then
if not openModem() then msg="No modem found." else
msg="Searching..." draw()
local ids={rednet.lookup(proto)}
if #ids==0 then msg="No games found. Ask a friend to host first."
else hostId=ids[1] rednet.send(hostId,{t="join"},proto) state="join" msg="" end
end
elseif act=="start" and #players>=2 then
local seed=math.floor(os.clock()*1000+me)%100000
for _,id in ipairs(players) do
if id~=me then rednet.send(id,{t="start",players=players,seed=seed},proto) end
end
rednet.unhost(proto)
return {host=true,hostId=me,players=players,seed=seed,me=1}
elseif act=="cancel" or act=="back" then
if state=="host" then rednet.unhost(proto) end
return nil
end
elseif e=="rednet_message" and c==proto and type(b)=="table" then
local from,m=a,b
if state=="host" and m.t=="join" then
local have=false
for _,id in ipairs(players) do if id==from then have=true end end
if not have and #players<maxP then players[#players+1]=from end
for _,id in ipairs(players) do if id~=me then rednet.send(id,{t="plist",players=players},proto) end end
elseif state=="join" then
if m.t=="plist" then players=m.players
elseif m.t=="start" then
local idx=1
for i,id in ipairs(m.players) do if id==me then idx=i end end
return {host=false,hostId=hostId,players=m.players,seed=m.seed,me=idx}
end
end
end
end
end
local function indexOf(list,id) for i,v in ipairs(list) do if v==id then return i end end end
local FW,FH=40,14
local proto="webos-soccer"
local cfg=lobby(proto,4,"Soccer")
if not cfg then return end
local me=os.getComputerID()
local isHost=cfg.host
local players=cfg.players
local N=#players
local myIdx=cfg.me
local W,H=term.getSize()
local SP={{8,7},{33,7},{8,11},{33,3}}
local st={ball={x=20,y=7,vx=0,vy=0},p={},s={0,0},tm=90,over=false}
local startT=os.clock()
local function resetPositions()
for i=1,N do st.p[i]={x=SP[i][1],y=SP[i][2],ldx=(i%2==1) and 1 or -1,ldy=0} end
st.ball={x=20,y=7,vx=0,vy=0}
end
resetPositions()
local function move(i,dx,dy)
local p,b=st.p[i],st.ball
if not p or st.over then return end
p.x=math.max(1,math.min(FW,p.x+dx)) p.y=math.max(1,math.min(FH,p.y+dy))
p.ldx,p.ldy=dx,dy
if math.abs(p.x-b.x)<1.3 and math.abs(p.y-b.y)<1.3 then
b.vx=math.max(-1.6,math.min(1.6,b.vx+dx)) b.vy=math.max(-1.6,math.min(1.6,b.vy+dy))
end
end
local function kick(i)
local p,b=st.p[i],st.ball
if not p or st.over then return end
if math.abs(p.x-b.x)<2.6 and math.abs(p.y-b.y)<2.6 then
local dx,dy=p.ldx,p.ldy
if dx==0 and dy==0 then dx=(i%2==1) and 1 or -1 end
local len=math.sqrt(dx*dx+dy*dy)
b.vx=dx/len*1.7 b.vy=dy/len*1.7
end
end
local function tick()
local b=st.ball
if not st.over then
b.x=b.x+b.vx b.y=b.y+b.vy
b.vx=b.vx*0.92 b.vy=b.vy*0.92
if math.abs(b.vx)<0.03 then b.vx=0 end
if math.abs(b.vy)<0.03 then b.vy=0 end
if b.y<1 then b.y=1 b.vy=-b.vy elseif b.y>FH then b.y=FH b.vy=-b.vy end
local goalRow=b.y>=5 and b.y<=10
if b.x<1 then
if goalRow then st.s[2]=st.s[2]+1 resetPositions() else b.x=1 b.vx=-b.vx end
elseif b.x>FW then
if goalRow then st.s[1]=st.s[1]+1 resetPositions() else b.x=FW b.vx=-b.vx end
end
st.tm=math.max(0,math.floor(90-(os.clock()-startT)))
if st.tm<=0 then st.over=true end
end
end
local function broadcast()
local ps={}
for i,p in ipairs(st.p) do ps[i]={x=p.x,y=p.y} end
local msg={t="st",ball={x=st.ball.x,y=st.ball.y},p=ps,s=st.s,tm=st.tm,over=st.over}
for _,id in ipairs(players) do if id~=me then rednet.send(id,msg,proto) end end
end
local btns={}
local function act(dx,dy)
if isHost then move(1,dx,dy) else rednet.send(cfg.hostId,{t="mv",dx=dx,dy=dy},proto) end
end
local function kickAct()
if isHost then kick(1) else rednet.send(cfg.hostId,{t="kick"},proto) end
end
local function draw()
W,H=term.getSize()
local ox=math.floor((W-FW)/2)+1
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.clearLine()
term.write(" RED "..st.s[1].."  -  "..st.s[2].." BLUE        "..string.format("%d:%02d",math.floor(st.tm/60),st.tm%60))
term.setBackgroundColor(colors.green)
for y=1,FH do term.setCursorPos(ox,y+1) term.write(string.rep(" ",FW)) end
term.setBackgroundColor(colors.lime)
for y=1,FH do term.setCursorPos(ox+19,y+1) term.write(" ") end
term.setBackgroundColor(colors.white)
for y=5,10 do term.setCursorPos(ox,y+1) term.write(" ") term.setCursorPos(ox+FW-1,y+1) term.write(" ") end
for i,p in ipairs(st.p) do
term.setBackgroundColor(i%2==1 and colors.red or colors.blue) term.setTextColor(colors.white)
term.setCursorPos(ox+math.floor(p.x+0.5)-1,math.floor(p.y+0.5)+1) term.write(tostring(i))
end
term.setBackgroundColor(colors.yellow) term.setTextColor(colors.black)
term.setCursorPos(ox+math.floor(st.ball.x+0.5)-1,math.floor(st.ball.y+0.5)+1) term.write("o")
btns={}
term.setBackgroundColor(colors.black) term.setCursorPos(1,H) term.clearLine()
local bx=2
local function tb(l,fn)
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(bx,H) term.write(" "..l.." ") btns[#btns+1]={bx,#l+2,fn} bx=bx+#l+3
end
tb("<",function() act(-1,0) end) tb("^",function() act(0,-1) end) tb("v",function() act(0,1) end)
tb(">",function() act(1,0) end) tb("Kick",kickAct)
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(bx+1,H) term.write("You are P"..myIdx..(myIdx%2==1 and " (red)" or " (blue)"))
if st.over then
local w=st.s[1]>st.s[2] and "RED WINS" or st.s[2]>st.s[1] and "BLUE WINS" or "DRAW"
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(ox+12,8) term.write("  "..w.." - "..(isHost and "press R" or "host: R").."  ")
end
end
local DIRS={[keys.left]={-1,0},[keys.right]={1,0},[keys.up]={0,-1},[keys.down]={0,1},
[keys.a]={-1,0},[keys.d]={1,0},[keys.w]={0,-1},[keys.s]={0,1}}
local tk=isHost and os.startTimer(0.1) or nil
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="key" then
if a==keys.q then break end
local d=DIRS[a]
if d then
if isHost then move(1,d[1],d[2]) else rednet.send(cfg.hostId,{t="mv",dx=d[1],dy=d[2]},proto) end
elseif a==keys.space then
if isHost then kick(1) else rednet.send(cfg.hostId,{t="kick"},proto) end
elseif a==keys.r and isHost and st.over then
st.s={0,0} resetPositions() startT=os.clock() st.over=false st.tm=90
end
elseif e=="mouse_click" and c==H then
for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() break end end
elseif e=="timer" and isHost and a==tk then
tick() broadcast() tk=os.startTimer(0.1)
elseif e=="rednet_message" and c==proto and type(b)=="table" then
if isHost then
local i=indexOf(players,a)
if i and b.t=="mv" then move(i,b.dx,b.dy) elseif i and b.t=="kick" then kick(i) end
elseif b.t=="st" then
st.ball={x=b.ball.x,y=b.ball.y,vx=0,vy=0} st.p=b.p st.s=b.s st.tm=b.tm st.over=b.over
end
end
end
]=====]
DATA["apps/solitaire.lua"]=[=====[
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
local KIND="solitaire"
local function newGame()
local g={piles={}}
local function np(t,c) local p={t=t,c=c,cards={}} g.piles[#g.piles+1]=p return p end
local d=newDeck()
local stock,waste=np("stock",1),np("waste",2)
for c=4,7 do np("found",c) end
for c=1,7 do
local p=np("tab",c)
for k=1,c do local x=table.remove(d) x.up=(k==c) p.cards[k]=x end
end
stock.cards=d
function g.pick(p,i)
if p.t=="waste" then return i>=1 and i==#p.cards end
if p.t=="tab" then return seqOK(p,i,false) end
return false
end
function g.drop(sp,i,dp)
if sp==dp then return false end
local c=sp.cards[i]
if dp.t=="found" then return i==#sp.cards and fitsF(dp,c) end
if dp.t=="tab" then return fitsT(dp,c) and true or false end
return false
end
function g.stockClick()
if #stock.cards>0 then
local c=table.remove(stock.cards) c.up=true waste.cards[#waste.cards+1]=c
else
while #waste.cards>0 do local c=table.remove(waste.cards) c.up=false stock.cards[#stock.cards+1]=c end
end
end
function g.won() local n=0 for _,p in ipairs(g.piles) do if p.t=="found" then n=n+#p.cards end end return n==52 end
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
]=====]
DATA["apps/spider.lua"]=[=====[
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
]=====]
DATA["apps/sticky.lua"]=[=====[
local args={...}
local W,H=term.getSize()
if not fs.exists("/notes") then fs.makeDir("/notes") end
local id=args[1]
if not id then
local n=1
while fs.exists("/notes/n"..n..".txt") do n=n+1 end
id="n"..n
end
local path="/notes/"..id..".txt"
local pal={{colors.yellow,colors.orange},{colors.lightBlue,colors.cyan},{colors.lime,colors.green},
{colors.pink,colors.magenta},{colors.white,colors.lightGray}}
local ci=(tonumber(id:match("%d+")) or 1)%5+1
local lines={""}
local cx,cy,top=1,1,1
if fs.exists(path) then
lines={}
local f=fs.open(path,"r")
local l=f.readLine()
while l do
local c=l:match("^#(%d)$")
if c and #lines==0 then ci=tonumber(c) else lines[#lines+1]=l end
l=f.readLine()
end
f.close()
if #lines==0 then lines={""} end
end
local btns={}
local function save()
local f=fs.open(path,"w")
f.writeLine("#"..ci)
for _,l in ipairs(lines) do f.writeLine(l) end
f.close()
end
local function draw()
W,H=term.getSize() btns={}
local th=pal[ci]
term.setBackgroundColor(th[1]) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(th[2]) term.setCursorPos(1,1) term.clearLine()
local function b(x,l,fn) term.setCursorPos(x,1) term.write(" "..l.." ") btns[#btns+1]={x,#l+2,fn} return x+#l+3 end
local x=b(1,"+",function() if webos_launch then webos_launch("/apps/sticky.lua","Sticky Notes") end end)
x=b(x,"Color",function() ci=ci%5+1 save() end)
b(x,"Del",function() fs.delete(path) lines=nil end)
if not lines then return end
term.setBackgroundColor(th[1])
for i=0,H-3 do
local l=lines[top+i]
if l then term.setCursorPos(2,2+i) term.write(l:sub(1,W-2)) end
end
term.setCursorPos(cx+1,cy-top+2) term.setCursorBlink(true)
end
while true do
draw()
if not lines then break end
local e,a,b,c=os.pullEvent()
local l=lines[cy]
local changed=true
if e=="char" then
if #l<W-3 then lines[cy]=l:sub(1,cx-1)..a..l:sub(cx) cx=cx+1 end
elseif e=="mouse_click" then
changed=false
if c==1 then for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() break end end end
elseif e=="key" then
if a==keys.f1 then break
elseif a==keys.enter then table.insert(lines,cy+1,l:sub(cx)) lines[cy]=l:sub(1,cx-1) cy=cy+1 cx=1
elseif a==keys.backspace then
if cx>1 then lines[cy]=l:sub(1,cx-2)..l:sub(cx) cx=cx-1
elseif cy>1 then cx=#lines[cy-1]+1 lines[cy-1]=lines[cy-1]..l table.remove(lines,cy) cy=cy-1 end
elseif a==keys.delete then
if cx<=#l then lines[cy]=l:sub(1,cx-1)..l:sub(cx+1)
elseif cy<#lines then lines[cy]=l..lines[cy+1] table.remove(lines,cy+1) end
elseif a==keys.left then changed=false if cx>1 then cx=cx-1 end
elseif a==keys.right then changed=false if cx<=#l then cx=cx+1 end
elseif a==keys.up then changed=false if cy>1 then cy=cy-1 end
elseif a==keys.down then changed=false if cy<#lines then cy=cy+1 end
else changed=false end
else changed=false end
if lines then
cx=math.max(1,math.min(#lines[cy]+1,cx))
if cy<top then top=cy elseif cy>top+H-3 then top=cy-H+3 end
if changed then save() end
end
end
term.setCursorBlink(false)
]=====]
DATA["apps/taskman.lua"]=[=====[
local W,H=term.getSize()
local sel
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Task Manager")
local tasks=(webos_tasks and webos_tasks()) or {}
term.setTextColor(colors.lightGray) term.setCursorPos(2,2)
term.write(#tasks.." windows   uptime "..math.floor(os.clock()/60).." min   computer #"..os.getComputerID())
for i,t in ipairs(tasks) do
if i+3<=H-3 then
local on=t.id==sel
term.setBackgroundColor(on and colors.blue or colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,i+3) term.clearLine()
term.setCursorPos(3,i+3) term.write(t.title:sub(1,30)..(t.min and "  (minimized)" or ""))
btns[#btns+1]={1,i+3,W,1,function() sel=t.id end}
end
end
local function b(x,label,fn,bg)
term.setBackgroundColor(bg) term.setTextColor(colors.white)
term.setCursorPos(x,H-1) term.write(" "..label.." ") btns[#btns+1]={x,H-1,#label+2,1,fn}
return x+#label+3
end
local x=b(2,"End task",function() if sel and webos_kill then webos_kill(sel) sel=nil end end,colors.red)
b(x,"Switch to",function() if sel and webos_focus then webos_focus(sel) end end,colors.blue)
end
local t=os.startTimer(1)
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==t then t=os.startTimer(1)
elseif e=="mouse_click" then
for i=#btns,1,-1 do
local bt=btns[i]
if x>=bt[1] and x<bt[1]+bt[3] and y>=bt[2] and y<bt[2]+bt[4] then bt[5]() break end
end
end
end
]=====]
DATA["apps/taskmgr.lua"]=[=====[
local W,H=term.getSize()
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Task Manager")
if not webos_tasks then
term.setTextColor(colors.lightGray) term.setCursorPos(2,3) term.write("Open this from the WebOS desktop.")
return
end
local list=webos_tasks()
term.setTextColor(colors.lightGray) term.setCursorPos(2,3) term.write("Running apps ("..#list..")")
for i,t in ipairs(list) do
local y=4+i
if y<H-2 then
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(2,y) term.write((t.title..(t.min and " (minimized)" or "")):sub(1,W-16))
term.setBackgroundColor(colors.red) term.setCursorPos(W-10,y) term.write(" End task ")
btns[#btns+1]={W-10,y,10,function() webos_kill(t.id) end}
end
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write("Uptime "..math.floor(os.clock()/60).." min")
local free=fs.getFreeSpace("/")
if type(free)=="number" and free>0 and free<1e15 then term.write("   Free space "..math.floor(free/1024).." KB") end
end
local tm=os.startTimer(1)
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm then tm=os.startTimer(1)
elseif e=="mouse_click" then
for _,bt in ipairs(btns) do if y==bt[2] and x>=bt[1] and x<bt[1]+bt[3] then bt[4]() break end end
end
end
]=====]
DATA["apps/tetris.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local btns={}
local function button(x,y,w,h,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.blue) term.setTextColor(fg or colors.white)
for r=0,h-1 do term.setCursorPos(x,y+r) term.write(string.rep(" ",w)) end
term.setCursorPos(x+math.floor((w-#label)/2),y+math.floor((h-1)/2)) term.write(label)
btns[#btns+1]={x,y,w,h,fn}
end
local function hit(mx,my)
for _,bt in ipairs(btns) do
if mx>=bt[1] and mx<bt[1]+bt[3] and my>=bt[2] and my<bt[2]+bt[4] then bt[5]() return true end
end
return false
end
local BW,BH=10,14
local W,H=term.getSize()
local SH={{{1,1,1,1}},{{1,1},{1,1}},{{0,1,0},{1,1,1}},{{1,0,0},{1,1,1}},{{0,0,1},{1,1,1}},{{0,1,1},{1,1,0}},{{1,1,0},{0,1,1}}}
local COL={colors.cyan,colors.yellow,colors.purple,colors.blue,colors.orange,colors.green,colors.red}
local board,piece,nextp,px,py,score,lines,over,tm
local best=HS.get("tetris")
local function rot(m)
local h,w=#m,#m[1]
local r={}
for y=1,w do r[y]={} for x=1,h do r[y][x]=m[h+1-x][y] end end
return r
end
local function newPiece() local i=math.random(#SH) return {m=SH[i],c=COL[i]} end
local function fits(m,x,y)
for r=1,#m do for c=1,#m[r] do
if m[r][c]==1 then
local bx,by=x+c-1,y+r-1
if bx<1 or bx>BW or by>BH then return false end
if by>=1 and board[by][bx]~=0 then return false end
end
end end
return true
end
local function spawn()
piece=nextp or newPiece() nextp=newPiece()
px=math.floor((BW-#piece.m[1])/2)+1 py=1
if not fits(piece.m,px,py) then over=true if score>best then best=score HS.set("tetris",best) end end
end
local function newRow() local r={} for x=1,BW do r[x]=0 end return r end
local function reset()
board={} for y=1,BH do board[y]=newRow() end
score,lines,over,nextp=0,0,false,nil
spawn()
end
local function lock()
for r=1,#piece.m do for c=1,#piece.m[r] do
if piece.m[r][c]==1 then
local by,bx=py+r-1,px+c-1
if by>=1 then board[by][bx]=piece.c end
end
end end
local cleared,y=0,BH
while y>=1 do
local full=true
for x=1,BW do if board[y][x]==0 then full=false break end end
if full then table.remove(board,y) table.insert(board,1,newRow()) cleared=cleared+1 else y=y-1 end
end
score=score+({0,100,300,500,800})[cleared+1] lines=lines+cleared
spawn()
end
local function shift(dx) if not over and fits(piece.m,px+dx,py) then px=px+dx end end
local function down() if over then return end if fits(piece.m,px,py+1) then py=py+1 else lock() end end
local function spin()
if over then return end
local m=rot(piece.m)
if fits(m,px,py) then piece.m=m elseif fits(m,px-1,py) then piece.m=m px=px-1 elseif fits(m,px+1,py) then piece.m=m px=px+1 end
end
local function drop() if over then return end while fits(piece.m,px,py+1) do py=py+1 end lock() end
local function delay() return math.max(0.08,0.6-0.05*math.floor(lines/5)) end
local function cell(x,y,c) term.setBackgroundColor(c) term.setCursorPos(2+(x-1)*2,y+1) term.write("  ") end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setBackgroundColor(colors.gray)
for y=1,BH+1 do term.setCursorPos(1,y+1) term.write(" ") term.setCursorPos(2+BW*2,y+1) term.write(" ") end
term.setCursorPos(1,BH+2) term.write(string.rep(" ",BW*2+2))
for y=1,BH do for x=1,BW do if board[y][x]~=0 then cell(x,y,board[y][x]) end end end
if not over then
for r=1,#piece.m do for c=1,#piece.m[r] do
if piece.m[r][c]==1 and py+r-1>=1 then cell(px+c-1,py+r-1,piece.c) end
end end
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(26,2) term.write("TETRIS")
term.setCursorPos(26,3) term.write("Score "..score)
term.setCursorPos(26,5) term.write("Best "..math.max(best,score))
term.setCursorPos(26,4) term.write("Lines "..lines)
term.setCursorPos(26,6) term.write("Next")
for r=1,#nextp.m do for c=1,#nextp.m[r] do
if nextp.m[r][c]==1 then term.setBackgroundColor(nextp.c) term.setCursorPos(32+(c-1)*2,5+r) term.write("  ") end
end end
if over then term.setBackgroundColor(colors.black) term.setTextColor(colors.red) term.setCursorPos(26,8) term.write("GAME OVER") end
button(25,9,6,2,"<",function() shift(-1) end)
button(32,9,6,2,"Rot",spin)
button(39,9,6,2,">",function() shift(1) end)
button(25,12,6,2,"v",down)
button(32,12,6,2,"Drop",drop)
button(39,12,6,2,"New",reset,colors.gray)
end
reset()
tm=os.startTimer(delay())
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm then down() tm=os.startTimer(delay())
elseif e=="key" then
if a==keys.left or a==keys.a then shift(-1) elseif a==keys.right or a==keys.d then shift(1)
elseif a==keys.down or a==keys.s then down() elseif a==keys.up or a==keys.w then spin()
elseif a==keys.space then drop() elseif a==keys.r then reset() end
elseif e=="mouse_click" then hit(x,y) end
end
]=====]
DATA["apps/todo.lua"]=[=====[
local W,H=term.getSize()
local FILE="/.webos_todo"
local items={}
if fs.exists(FILE) then local f=fs.open(FILE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then items=o end end
local function save() local f=fs.open(FILE,"w") f.write(textutils.serialize(items)) f.close() end
local top=1
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
local left=0
for _,i in ipairs(items) do if not i.done then left=left+1 end end
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.clearLine() term.setCursorPos(2,1) term.write("To Do   "..left.." left")
for k=0,H-4 do
local it=items[top+k]
if it then
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,2+k) term.clearLine()
term.setTextColor(it.done and colors.gray or colors.black)
term.setCursorPos(2,2+k) term.write((it.done and "[x] " or "[ ] ")..it.text:sub(1,W-8))
btns[#btns+1]={1,2+k,W,1,function() it.done=not it.done save() end}
end
end
local function b(x,label,fn,bg)
term.setBackgroundColor(bg) term.setTextColor(colors.white)
term.setCursorPos(x,H) term.write(" "..label.." ") btns[#btns+1]={x,H,#label+2,1,fn}
return x+#label+3
end
local x=b(2,"Add",function()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write("New task: ")
local s=read()
if s~="" then items[#items+1]={text=s,done=false} save() end
end,colors.blue)
x=b(x,"Clear done",function()
local n={} for _,i in ipairs(items) do if not i.done then n[#n+1]=i end end items=n save()
end,colors.gray)
x=b(x,"^",function() top=math.max(1,top-3) end,colors.gray)
b(x,"v",function() top=math.min(math.max(1,#items),top+3) end,colors.gray)
end
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for i=#btns,1,-1 do
local bt=btns[i]
if x>=bt[1] and x<bt[1]+bt[3] and y>=bt[2] and y<bt[2]+bt[4] then bt[5]() break end
end
elseif e=="mouse_scroll" then top=math.max(1,math.min(math.max(1,#items),top+a)) end
end
]=====]
DATA["apps/tron.lua"]=[=====[
local function openModem()
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then
if not rednet.isOpen(n) then rednet.open(n) end
return true
end
end
return false
end
local function lobby(proto,maxP,title)
local W,H=term.getSize()
local me=os.getComputerID()
local state,players,hostId,msg="menu",{me},nil,""
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setCursorPos(2,2) term.write(title.." - Multiplayer")
local function b(y,l,name,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(2,y) term.write(" "..l..string.rep(" ",19-#l)) btns[#btns+1]={y,name}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
if state=="menu" then
b(5,"Host a game","host",colors.blue,colors.white)
b(7,"Join a game","join",colors.lightGray,colors.black)
b(9,"Back","back",colors.lightGray,colors.black)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,12) term.write("Each player needs a modem. In CraftOS-PC:")
term.setCursorPos(2,13) term.write("attach top wireless_modem")
else
term.setCursorPos(2,4) term.write(state=="host" and "Waiting for players ("..#players.."/"..maxP..")" or "Joined. Waiting for the host to start...")
for i,id in ipairs(players) do
term.setCursorPos(4,5+i) term.write("Player "..i..(id==me and " (you)" or " (computer "..id..")"))
end
if state=="host" then b(12,"Start game","start",#players>=2 and colors.blue or colors.lightGray,#players>=2 and colors.white or colors.gray) end
b(14,"Cancel","cancel",colors.lightGray,colors.black)
end
if msg~="" then term.setBackgroundColor(colors.white) term.setTextColor(colors.red) term.setCursorPos(2,H-1) term.write(msg:sub(1,W-2)) end
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local act
for _,bn in ipairs(btns) do if c==bn[1] and b>=2 and b<=22 then act=bn[2] end end
if act=="host" then
if not openModem() then msg="No modem found." else
rednet.host(proto,"room"..me) state="host" players={me} msg=""
end
elseif act=="join" then
if not openModem() then msg="No modem found." else
msg="Searching..." draw()
local ids={rednet.lookup(proto)}
if #ids==0 then msg="No games found. Ask a friend to host first."
else hostId=ids[1] rednet.send(hostId,{t="join"},proto) state="join" msg="" end
end
elseif act=="start" and #players>=2 then
local seed=math.floor(os.clock()*1000+me)%100000
for _,id in ipairs(players) do
if id~=me then rednet.send(id,{t="start",players=players,seed=seed},proto) end
end
rednet.unhost(proto)
return {host=true,hostId=me,players=players,seed=seed,me=1}
elseif act=="cancel" or act=="back" then
if state=="host" then rednet.unhost(proto) end
return nil
end
elseif e=="rednet_message" and c==proto and type(b)=="table" then
local from,m=a,b
if state=="host" and m.t=="join" then
local have=false
for _,id in ipairs(players) do if id==from then have=true end end
if not have and #players<maxP then players[#players+1]=from end
for _,id in ipairs(players) do if id~=me then rednet.send(id,{t="plist",players=players},proto) end end
elseif state=="join" then
if m.t=="plist" then players=m.players
elseif m.t=="start" then
local idx=1
for i,id in ipairs(m.players) do if id==me then idx=i end end
return {host=false,hostId=hostId,players=m.players,seed=m.seed,me=idx}
end
end
end
end
end
local function indexOf(list,id) for i,v in ipairs(list) do if v==id then return i end end end
local GW,GH=24,14
local proto="webos-tron"
local cfg=lobby(proto,4,"Tron")
if not cfg then return end
local me=os.getComputerID()
local isHost=cfg.host
local players=cfg.players
local N=#players
local myIdx=cfg.me
local W,H=term.getSize()
local START={{3,7,1,0},{22,7,-1,0},{12,3,0,1},{12,12,0,-1}}
local COL={colors.red,colors.cyan,colors.yellow,colors.lime}
local grid,pl,win,gen
gen=0
local function setup()
grid={}
for y=1,GH do grid[y]={} for x=1,GW do grid[y][x]=0 end end
pl={}
for i=1,N do
local s=START[i]
pl[i]={x=s[1],y=s[2],dx=s[3],dy=s[4],ndx=s[3],ndy=s[4],alive=true}
grid[s[2]][s[1]]=i
end
win=nil
end
setup()
local function setDir(i,dx,dy)
local p=pl[i]
if p and p.alive and not (dx==-p.dx and dy==-p.dy) then p.ndx,p.ndy=dx,dy end
end
local function tick()
if win~=nil then return end
local nxt={}
for i,p in ipairs(pl) do
if p.alive then p.dx,p.dy=p.ndx,p.ndy nxt[i]={p.x+p.dx,p.y+p.dy} end
end
local dead={}
for i,n in pairs(nxt) do
if n[1]<1 or n[1]>GW or n[2]<1 or n[2]>GH or grid[n[2]][n[1]]~=0 then dead[i]=true end
for j,m in pairs(nxt) do if j~=i and m[1]==n[1] and m[2]==n[2] then dead[i]=true end end
end
for i,n in pairs(nxt) do
if dead[i] then pl[i].alive=false else pl[i].x,pl[i].y=n[1],n[2] grid[n[2]][n[1]]=i end
end
local alive,last=0,nil
for i,p in ipairs(pl) do if p.alive then alive=alive+1 last=i end end
if alive<=1 then win=last or 0 end
end
local function broadcast()
local heads={}
for i,p in ipairs(pl) do heads[i]={x=p.x,y=p.y,alive=p.alive} end
for _,id in ipairs(players) do
if id~=me then rednet.send(id,{t="st",heads=heads,win=win,gen=gen},proto) end
end
end
local function draw()
W,H=term.getSize()
local ox=math.floor((W-GW*2)/2)+1
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
local msg=(win==nil) and "Go!" or (win==0 and "Draw!" or ("P"..win.." wins"..(win==myIdx and " - that's you!" or "")))
term.setCursorPos(1,1) term.write(" Tron   You are P"..myIdx.."   "..msg)
term.setBackgroundColor(colors.gray)
for y=1,GH do term.setCursorPos(ox,y+1) term.write(string.rep(" ",GW*2)) end
for y=1,GH do for x=1,GW do
local v=grid[y][x]
if v~=0 then term.setBackgroundColor(COL[v]) term.setCursorPos(ox+(x-1)*2,y+1) term.write("  ") end
end end
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,H) term.write((win~=nil and isHost) and "Press R or tap to play again" or "Arrows/WASD, or tap to turn   Q quit")
end
local function steer(dx,dy)
if isHost then setDir(1,dx,dy) else rednet.send(cfg.hostId,{t="dir",dx=dx,dy=dy},proto) end
end
local tk=isHost and os.startTimer(0.16) or nil
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="key" then
if a==keys.q then break
elseif a==keys.up or a==keys.w then steer(0,-1) elseif a==keys.down or a==keys.s then steer(0,1)
elseif a==keys.left or a==keys.a then steer(-1,0) elseif a==keys.right or a==keys.d then steer(1,0)
elseif a==keys.r and isHost and win~=nil then gen=gen+1 setup() broadcast() end
elseif e=="mouse_click" then
if isHost and win~=nil then gen=gen+1 setup() broadcast()
else
local ox=math.floor((W-GW*2)/2)+1
local cx,cy=math.floor((b-ox)/2)+1,c-1
local h=pl[myIdx]
local dx,dy=cx-h.x,cy-h.y
if math.abs(dx)>=math.abs(dy) then if dx~=0 then steer(dx>0 and 1 or -1,0) end
elseif dy~=0 then steer(0,dy>0 and 1 or -1) end
end
elseif e=="timer" and isHost and a==tk then
tick() broadcast() tk=os.startTimer(0.16)
elseif e=="rednet_message" and c==proto and type(b)=="table" then
if isHost and b.t=="dir" then setDir(indexOf(players,a),b.dx,b.dy)
elseif not isHost and b.t=="st" then
if b.gen~=gen then gen=b.gen setup() end
for i,h in ipairs(b.heads) do
pl[i].x,pl[i].y,pl[i].alive=h.x,h.y,h.alive
if h.alive then grid[h.y][h.x]=i end
end
win=b.win
end
end
end
]=====]
DATA["apps/wordpad.lua"]=[=====[
local args={...}
local W,H=term.getSize()
local cols={colors.black,colors.red,colors.green,colors.blue,colors.purple}
local lines={{t="",a=0,c=1}}
local cx,cy,top,path=1,1,1,args[1]
local btns,running={},true
local function prompt(msg)
term.setCursorBlink(false)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read()
end
local function loadDoc(p)
if not fs.exists(p) or fs.isDir(p) then return false end
local f=fs.open(p,"r")
local l={}
local s=f.readLine()
while s do
local a,c,t=s:match("^(%d)(%d)|(.*)$")
if a then l[#l+1]={t=t,a=math.min(2,tonumber(a)),c=math.min(5,math.max(1,tonumber(c)))}
else l[#l+1]={t=s,a=0,c=1} end
s=f.readLine()
end
f.close()
if #l==0 then l={{t="",a=0,c=1}} end
lines=l cx,cy,top,path=1,1,1,p
return true
end
local function saveDoc(p)
local f=fs.open(p,"w") if not f then return end
for _,L in ipairs(lines) do f.writeLine(L.a..L.c.."|"..L.t) end
f.close() path=p
end
local function doSave() local p=path or prompt("Save as:") if p and p~="" then saveDoc(p) end end
local function doOpen() local p=prompt("Open file:") if p and p~="" then loadDoc(p) end end
local function off(L)
if L.a==1 then return math.max(0,math.floor((W-#L.t)/2)) elseif L.a==2 then return math.max(0,W-#L.t) end
return 0
end
local function view() if cy<top then top=cy elseif cy>top+H-3 then top=cy-H+3 end end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.clearLine()
local x=1
local function b(l,fn) term.setCursorPos(x,1) term.write(" "..l.." ") btns[#btns+1]={x,#l+2,fn} x=x+#l+3 end
b("Save",doSave) b("Open",doOpen)
b("Color",function() local L=lines[cy] L.c=L.c%#cols+1 end)
b("Align",function() local L=lines[cy] L.a=(L.a+1)%3 end)
b("Exit",function() running=false end)
term.setCursorPos(x,1) term.write(path or "(untitled)")
term.setBackgroundColor(colors.white)
for i=0,H-3 do
term.setCursorPos(1,2+i) term.clearLine()
local L=lines[top+i]
if L then term.setTextColor(cols[L.c]) term.setCursorPos(off(L)+1,2+i) term.write(L.t:sub(1,W)) end
end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
term.setCursorPos(1,H) term.clearLine() term.write(" Ln "..cy..", Col "..cx.."    "..#lines.." lines")
term.setBackgroundColor(colors.white)
local L=lines[cy]
term.setTextColor(cols[L.c]) term.setCursorPos(off(L)+cx,cy-top+2) term.setCursorBlink(true)
end
if args[1] then loadDoc(args[1]) end
while running do
draw()
local e,a,b,c=os.pullEvent()
local L=lines[cy]
if e=="char" then
if #L.t<W-2 then L.t=L.t:sub(1,cx-1)..a..L.t:sub(cx) cx=cx+1 end
elseif e=="key" then
if a==keys.enter then
table.insert(lines,cy+1,{t=L.t:sub(cx),a=L.a,c=L.c}) L.t=L.t:sub(1,cx-1) cy=cy+1 cx=1
elseif a==keys.backspace then
if cx>1 then L.t=L.t:sub(1,cx-2)..L.t:sub(cx) cx=cx-1
elseif cy>1 then local P=lines[cy-1] cx=#P.t+1 P.t=P.t..L.t table.remove(lines,cy) cy=cy-1 end
elseif a==keys.delete then
if cx<=#L.t then L.t=L.t:sub(1,cx-1)..L.t:sub(cx+1)
elseif cy<#lines then L.t=L.t..lines[cy+1].t table.remove(lines,cy+1) end
elseif a==keys.left then if cx>1 then cx=cx-1 elseif cy>1 then cy=cy-1 cx=#lines[cy].t+1 end
elseif a==keys.right then if cx<=#L.t then cx=cx+1 elseif cy<#lines then cy=cy+1 cx=1 end
elseif a==keys.up then if cy>1 then cy=cy-1 end
elseif a==keys.down then if cy<#lines then cy=cy+1 end
elseif a==keys.home then cx=1
elseif a==keys["end"] then cx=#L.t+1
elseif a==keys.pageUp then cy=math.max(1,cy-H+2)
elseif a==keys.pageDown then cy=math.min(#lines,cy+H-2)
elseif a==keys.f1 then doSave() elseif a==keys.f2 then doOpen()
elseif a==keys.f3 then L.c=L.c%#cols+1 elseif a==keys.f4 then L.a=(L.a+1)%3
elseif a==keys.f5 then running=false end
elseif e=="mouse_click" then
if c==1 then
for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() break end end
else
cy=math.max(1,math.min(#lines,top+c-2))
cx=math.max(1,math.min(#lines[cy].t+1,b-off(lines[cy])))
end
elseif e=="mouse_scroll" then top=math.max(1,math.min(#lines,top+a))
end
cy=math.max(1,math.min(#lines,cy)) cx=math.max(1,math.min(#lines[cy].t+1,cx))
if e=="key" or e=="char" then view() end
end
term.setCursorBlink(false)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear() term.setCursorPos(1,1)
]=====]
DATA["phone/os.lua"]=[=====[
local native=term.current()
local unp=unpack or table.unpack
local rawPull=os.pullEventRaw
local W,H=native.getSize()
local root=window.create(native,1,1,W,H,true)
local SETF,INBOX,PROTO="/.phone_settings","/.phone_inbox","webos-sms"
local LT=nil
if fs.exists("/lang.lua") then local lok,lr=pcall(dofile,"/lang.lua") if lok and type(lr)=="table" then LT=lr end end
local S={}
local dark=true
local BASE={[colors.white]=0xFFFFFF,[colors.orange]=0xFF9500,[colors.magenta]=0xC239B3,[colors.lightBlue]=0xD6E8FF,
[colors.yellow]=0xFFCC00,[colors.lime]=0x34C759,[colors.pink]=0xFF5E9E,[colors.gray]=0x636366,
[colors.lightGray]=0xF2F2F7,[colors.cyan]=0x32ADE6,[colors.purple]=0x7D5BED,[colors.blue]=0x3E91FF,
[colors.brown]=0x8E562E,[colors.green]=0x30B24F,[colors.red]=0xFF3B30,[colors.black]=0x1C1C1E}
local PAL={}
for k,v in pairs(BASE) do PAL[k]=v end
local function tint(v)
local k=S.bright or 1
local r,g,b=math.floor(v/65536)%256,math.floor(v/256)%256,v%256
r,g,b=r*k,g*k,b*k
if S.night then g=g*0.9 b=b*0.68 end
return math.floor(r)*65536+math.floor(g)*256+math.floor(b)
end
local function palette(t,set)
if not t.setPaletteColor then return end
for c,v in pairs(PAL) do
if set then t.setPaletteColor(c,tint(v)) else t.setPaletteColor(c,term.nativePaletteColor(c)) end
end
end
local function loadS()
S={}
if fs.exists(SETF) then
local f=fs.open(SETF,"r") local o=textutils.unserialize(f.readAll()) f.close()
if type(o)=="table" then S=o end
end
if type(S.dock)~="table" or #S.dock==0 then S.dock={"call","messages","browser"} end
if S.appsBtn==nil then S.appsBtn=true end
if type(S.shadeTiles)~="table" or #S.shadeTiles==0 then
S.shadeTiles={"wifi","sound","dark","night","dnd","lock","mode","apps","settings"}
end
dark=S.dark~=false
for k,v in pairs(BASE) do PAL[k]=v end
PAL[colors.blue]=S.accent or 0x3E91FF
if dark then PAL[colors.black]=0x000000 PAL[colors.gray]=0x1C1C1E PAL[colors.lightGray]=0x8E8E93 PAL[colors.lightBlue]=0x14304F end
end
local function saveS() local f=fs.open(SETF,"w") f.write(textutils.serialize(S)) f.close() end
loadS()
local function T(l,d) if dark then return d end return l end
local light={[colors.lightBlue]=1,[colors.yellow]=1,[colors.lime]=1,[colors.orange]=1,[colors.pink]=1,[colors.white]=1,[colors.lightGray]=1,[colors.cyan]=1}
local function fgFor(c)
if dark and (c==colors.lightBlue or c==colors.lightGray) then return colors.white end
return light[c] and colors.black or colors.white
end
local drawIcon
do
local GLYPH={
folder={"##......","########","########","########","########","########"},
notes={"########","#......#","#.####.#","#......#","#.####.#","########"},
brush={".######.","########","##.##.##","########","####.###",".######."},
calc={"########","#.####.#","########","#.#.#.##","########","#.#.#.##"},
play={".##.....",".####...",".######.",".######.",".####...",".##....."},
globe={".######.","##.##.##","########","########","##.##.##",".######."},
sticky={"########","########","########","########","######..","######.."},
screen={"########","#......#","#......#","#......#","########","..####.."},
clock={".######.","##.#..##","#..###.#","#......#","##....##",".######."},
cal={"########","#......#","#.#.#..#","#......#","#.#.#..#","########"},
bars={"....##..","....##.#","##..##.#","##..####","##..####","########"},
check={"......##",".....##.","#...##..","##.##...",".###....","..#....."},
photo={".....##.","..#..##.",".###....","#####.#.","########","########"},
pad={".######.","##.##.##","#..#.#.#","##.##.##","########",".##..##."},
gear={"..#..#..",".######.","###..###","###..###",".######.","..#..#.."},
prompt={"##......",".##.....","..##....",".##.....","##......","....####"},
chat={"########","########","########","########","###.....","##......"},
note={"..######","..#....#","..#....#",".###.###","####.###",".##..##."},
person={"..####..","..####..","...##...",".######.","########","########"},
sun={"...##...","#.####.#","..####..","..####..","#.####.#","...##..."},
bolt={"....###.","...###..","..#####.","....##..","...##...","..#....."},
radio={"......#.","....##..","########","#.####.#","#.####.#","########"},
dice={"########","##.##.##","########","########","##.##.##","########"},
snake={".######.",".##.....",".######.","......##","......##",".######."},
tetris={"##......","##..##..","##..####","....####","######..","######.."},
mine={"...##...",".######.","########","########",".######.","...##..."},
brick={"##.##.##","##.##.##","........","...##...","........","..####.."},
pong={"#......#","#......#","#..##..#","#..##..#","#......#","#......#"},
hash={"..#..#..","########","..#..#..","########","..#..#..","..#..#.."},
apps={"##.##.##","........","##.##.##","........","##.##.##","........"},
info={"...##...","...##...","........","...##...","...##...","...##..."},
swap={"..#.....","######..","..#.....",".....#..","..######",".....#.."},
wordle={"##.##.##","##.##.##","........","##.##...","##.##...","........"},
bulb={"..####..",".######.",".######.","..####..","...##...","...##..."},
coin={"..####..",".#....#.","#..##..#","#..##..#",".#....#.","..####.."},
cam={"..####..","########","##....##","##.##.##","##....##","########"},
phone={"..####..","..#..#..","..#..#..","..#..#..","..#..#..","..####.."},
}
local GLID={explorer="folder",files="folder",notepad="notes",paint="brush",calc="calc",media="play",browser="globe",
sticky="sticky",mediacenter="screen",clock="clock",timer="clock",calendar="cal",taskman="bars",todo="check",
photos="photo",gallery="photo",games="pad",settings="gear",cmd="prompt",messages="chat",music="note",
contacts="person",weather="sun",flashlight="bolt",radio="radio",dice="dice",snake="snake",tetris="tetris",
mines="mine",breakout="brick",pong="pong",ttt="hash",apps="apps",stopwatch="clock",sysinfo="info",converter="swap",piano="note",messenger="chat",wordle="wordle",lightsout="bulb",camera="cam",call="phone",habits="check",budget="coin",clicker="coin",events="cal",alarm="clock",redstone="bolt",diskuse="bars",journal="notes",scicalc="calc",quiz="info",flashcards="notes",sudoku="hash",reversi="mine",life="apps",slots="dice",blackjack="dice",sokoban="brick",dino="snake",tttmp="hash",reversimp="mine",wordlemp="wordle"}
local function hx(c) local i=0 while 2^i<c do i=i+1 end return string.format("%x",i) end
drawIcon=function(w,x,y,tile,fgc,wall,id,letter,flat)
local g=(not flat) and GLYPH[GLID[id or ""] or ""] or nil
local pix={}
for r=1,6 do pix[r]={} for c=1,12 do pix[r][c]=0 end end
if not flat then pix[1][1]=2 pix[1][12]=2 pix[6][1]=2 pix[6][12]=2 end
if g then
for r=1,6 do local row=g[r] for c=1,8 do if row:sub(c,c)=="#" then pix[r][c+2]=1 end end end
end
local col={[1]=fgc,[2]=wall}
local ht=hx(tile)
for cy=1,2 do
local t,f,b={},{},{}
for cx=1,6 do
local sp,other,k={},nil,0
for r=1,3 do for c=1,2 do
k=k+1
local v=pix[(cy-1)*3+r][(cx-1)*2+c]
sp[k]=v if v~=0 then other=v end
end end
if not other then t[cx]=" " f[cx]=ht b[cx]=ht
else
local bits=0
for i=1,5 do if sp[i]~=0 then bits=bits+2^(i-1) end end
local ho=hx(col[other])
if sp[6]~=0 then t[cx]=string.char(159-bits) f[cx]=ht b[cx]=ho
else t[cx]=string.char(128+bits) f[cx]=ho b[cx]=ht end
end
end
if not g and letter and cy==2 then
local s=tostring(letter):sub(1,2)
for i=1,#s do t[2+i]=s:sub(i,i) f[2+i]=hx(fgc) b[2+i]=ht end
end
w.setCursorPos(x,y+cy-1) w.blit(table.concat(t),table.concat(f),table.concat(b))
end
end
end
local WP={{"Aurora",{colors.purple,colors.blue,colors.cyan}},{"Sunset",{colors.magenta,colors.red,colors.orange}},
{"Forest",{colors.green,colors.lime,colors.cyan}},{"Midnight",{colors.black,colors.gray,colors.blue}},
{"Blossom",{colors.purple,colors.magenta,colors.pink}},
{"Ocean",{colors.blue,colors.cyan,colors.lightBlue}},{"Dusk",{colors.purple,colors.magenta,colors.orange}},{"Mint",{colors.green,colors.cyan,colors.lime}},
{"Candy",{colors.pink,colors.magenta,colors.purple}},{"Lava",{colors.red,colors.orange,colors.yellow}},{"Arctic",{colors.lightBlue,colors.cyan,colors.white}},
{"Dawn",{colors.orange,colors.pink,colors.magenta}},{"Jungle",{colors.green,colors.lime,colors.yellow}},{"Neon",{colors.black,colors.magenta,colors.cyan}}}
local function wpColor(y)
local b=WP[S.wp or 1][2]
local i=math.floor((y-1)/H*#b)+1
return b[math.min(#b,i)]
end
local ALL={
{"Messages","messages",colors.green,"Ms"},{"Internet","browser",colors.blue,"In"},{"Gallery","gallery",colors.pink,"Ga"},
{"Settings","settings",colors.gray,"St"},{"Notes","notepad",colors.yellow,"No"},{"Calculator","calc",colors.orange,"Ca"},
{"Clock","clock",colors.cyan,"Cl"},{"Files","files",colors.brown,"Fi"},{"Calendar","calendar",colors.red,"Ca"},
{"Reminders","todo",colors.blue,"Re"},{"Music","music",colors.purple,"Mu"},{"Contacts","contacts",colors.green,"Co"},
{"Weather","weather",colors.lightBlue,"We"},{"Flashlight","flashlight",colors.yellow,"Fl"},{"Paint","paint",colors.magenta,"Pa"},
{"Radio","radio",colors.pink,"Ra"},{"Timer","timer",colors.cyan,"Ti"},{"Dice","dice",colors.red,"Di"},
{"Snake","snake",colors.lime,"Sn"},{"2048","g2048",colors.red,"20"},{"Memory","memory",colors.purple,"Me"},
{"Tetris","tetris",colors.blue,"Te"},{"Mines","mines",colors.lime,"Mi"},{"Breakout","breakout",colors.orange,"Br"},
{"Flappy","flappy",colors.yellow,"Fl"},{"Pong","pong",colors.cyan,"Po"},{"TicTacToe","ttt",colors.pink,"TT"},
{"Simon","simon",colors.magenta,"Si"},{"15-Puzzle","puzzle15",colors.blue,"15"},{"Dodge","dodge",colors.red,"Do"},
{"Catch","catch",colors.yellow,"Ca"},
{"Stopwatch","stopwatch",colors.orange,"Sw"},{"About","sysinfo",colors.gray,"Ab"},{"Converter","converter",colors.green,"Cv"},
{"Wordle","wordle",colors.green,"Wd"},{"Lights Out","lightsout",colors.yellow,"Lo"},{"Hangman","hangman",colors.red,"Hm"},{"Piano","piano",colors.pink,"Pi"},
{"Phone","call",colors.green,"Ph"},{"Camera","camera",colors.red,"Cm"},
{"Sudoku","sudoku",colors.blue,"Su"},{"Reversi","reversi",colors.green,"Rv"},{"Maze","maze",colors.brown,"Mz"},{"Whack","whack",colors.orange,"Wh"},{"Typing","typing",colors.cyan,"Ty"},{"Mastermind","mastermind",colors.purple,"Mm"},{"Invaders","spaceinv",colors.red,"In"},{"Blackjack","blackjack",colors.green,"Bj"},{"Dino","dino",colors.lime,"Di"},{"Sokoban","sokoban",colors.orange,"Sk"},{"Slots","slots",colors.yellow,"Sl"},{"Coin Miner","clicker",colors.yellow,"Co"},{"Life","life",colors.green,"Lf"},{"Tic-Tac-Toe","tttmp",colors.pink,"TT"},{"Reversi","reversimp",colors.green,"RM"},{"RPS","rps",colors.orange,"RP"},{"Wordle","wordlemp",colors.green,"WR"},{"Habits","habits",colors.green,"Hb"},{"Budget","budget",colors.yellow,"Bu"},{"Flashcards","flashcards",colors.purple,"Fc"},{"Passwords","passgen",colors.gray,"Pw"},{"Events","events",colors.red,"Ev"},{"Alarm","alarm",colors.orange,"Al"},{"Disk","diskuse",colors.cyan,"Dk"},{"Journal","journal",colors.brown,"Jr"},{"Calc Pro","scicalc",colors.blue,"Cp"},{"Quiz","quiz",colors.magenta,"Qz"}}
local DOCK={messages=1,browser=1,gallery=1}
local SHARED={calc=1,notepad=1,todo=1,stopwatch=1,sysinfo=1,converter=1,wordle=1,lightsout=1,hangman=1,piano=1,call=1,camera=1,sudoku=1,reversi=1,maze=1,whack=1,typing=1,mastermind=1,spaceinv=1,blackjack=1,dino=1,sokoban=1,slots=1,clicker=1,life=1,tttmp=1,reversimp=1,rps=1,wordlemp=1,habits=1,budget=1,flashcards=1,passgen=1,events=1,alarm=1,diskuse=1,journal=1,scicalc=1,quiz=1}
local function pathFor(f) if SHARED[f] then return "/apps/"..f..".lua" end return "/phone/apps/"..f..".lua" end
local APPS={}
for _,a in ipairs(ALL) do if fs.exists(pathFor(a[2])) then APPS[#APPS+1]=a end end
local state,shade="lock",false
local procs,fg={},nil
local notes,unread={},false
local pinBuf=""
local patSeq,patUsed,patDragged,lockFails,lockUntil={},{},false,0,0
local dirty,running,clickTarget=true,true,nil
local hits={}
local clockTimer
local current
local dragStart,lastAct,lockMsg,drawerTop=nil,os.clock(),"",0
local function timeParts()
local ok,t=pcall(os.time,"local")
if not ok then t=os.time() end
return math.floor(t),math.floor((t-math.floor(t))*60)
end
local function clockStr()
local h,m=timeParts()
if S.h24==false then local ap=h>=12 and "PM" or "AM" h=h%12 if h==0 then h=12 end return string.format("%d:%02d %s",h,m,ap) end
return string.format("%02d:%02d",h,m)
end
local function netOpen()
for _,n in ipairs(peripheral.getNames()) do if peripheral.getType(n)=="modem" and rednet.isOpen(n) then return true end end
return false
end
local function openModems() for _,n in ipairs(peripheral.getNames()) do if peripheral.getType(n)=="modem" and not rednet.isOpen(n) then rednet.open(n) end end end
local function closeModems() for _,n in ipairs(peripheral.getNames()) do if peripheral.getType(n)=="modem" and rednet.isOpen(n) then rednet.close(n) end end end
local FONT={["0"]={"###","# #","# #","# #","###"},["1"]={" # ","## "," # "," # ","###"},["2"]={"###","  #","###","#  ","###"},
["3"]={"###","  #","###","  #","###"},["4"]={"# #","# #","###","  #","  #"},["5"]={"###","#  ","###","  #","###"},
["6"]={"###","#  ","###","# #","###"},["7"]={"###","  #","  #","  #","  #"},["8"]={"###","# #","###","# #","###"},
["9"]={"###","# #","###","  #","###"},[":"]={"   "," # ","   "," # ","   "}}
local function big(str,x,y)
root.setBackgroundColor(colors.white)
for i=1,#str do
local g=FONT[str:sub(i,i)]
for r=1,5 do for c=1,3 do
if g[r]:sub(c,c)=="#" then root.setCursorPos(x+(i-1)*4+c-1,y+r-1) root.write(" ") end
end end
end
end
local function wall(y1,y2)
for y=y1,y2 do root.setBackgroundColor(wpColor(y)) root.setCursorPos(1,y) root.write(string.rep(" ",W)) end
end
local function center(y,s,fgc,bgc)
root.setTextColor(fgc) if bgc then root.setBackgroundColor(bgc) end
root.setCursorPos(math.floor((W-#s)/2)+1,y) root.write(s)
end
local function hit(x,y)
for _,h in ipairs(hits) do if x>=h[1] and x<h[1]+h[3] and y>=h[2] and y<h[2]+h[4] then return h end end
end
local function addHit(x,y,w,h,fn) hits[#hits+1]={x,y,w,h,fn} end
local function makeProxy(real)
local p={}
local obg,ofg=colors.black,colors.white
local function mb(c) if dark then if c==colors.white then return colors.black elseif c==colors.lightGray then return colors.gray end end return c end
local function mf(f,b)
if dark and (b==colors.white or b==colors.lightGray or b==colors.lightBlue) then
if f==colors.black then return colors.white elseif f==colors.gray then return colors.lightGray end
end
return f
end
local function apply() real.setBackgroundColor(mb(obg)) real.setTextColor(mf(ofg,obg)) end
p.setBackgroundColor=function(c) obg=c apply() end p.setBackgroundColour=p.setBackgroundColor
p.setTextColor=function(c) ofg=c apply() end p.setTextColour=p.setTextColor
p.getBackgroundColor=function() return obg end p.getBackgroundColour=p.getBackgroundColor
p.getTextColor=function() return ofg end p.getTextColour=p.getTextColor
p.refresh=apply
apply()
return setmetatable(p,{__index=real})
end
local function resume(p,ev)
if p.dead or coroutine.status(p.co)=="dead" then p.dead=true return end
if p.filter and ev[1]~=p.filter and ev[1]~="terminate" then return end
local buffered=(state=="app" and fg==p and not shade)
if buffered then p.real.setVisible(false) end
local prev=current current=p
local old=term.redirect(p.buf)
local ok,res=coroutine.resume(p.co,unp(ev,1,#ev))
term.redirect(old) current=prev
if buffered then p.real.setVisible(true) end
if not ok or coroutine.status(p.co)=="dead" then p.dead=true else p.filter=res end
end
local function openApp(a,args)
for i,p in ipairs(procs) do
if not args and p.file==a[2] then table.remove(procs,i) procs[#procs+1]=p fg=p state="app" shade=false dirty=true return end
end
local p={file=a[2],title=a[1],color=a[3],dead=false}
p.real=window.create(root,1,2,W,H-2,false)
palette(p.real,true)
p.buf=makeProxy(p.real)
p.co=coroutine.create(function()
local ok=shell.run(pathFor(a[2]),unp(args or {}))
if ok==false then print("") print("App error. Press any key.") os.pullEvent("key") end
end)
procs[#procs+1]=p fg=p state="app" shade=false dirty=true
resume(p,{})
end
local function killProc(p)
for i,q in ipairs(procs) do if q==p then table.remove(procs,i) break end end
if fg==p then fg=procs[#procs] end
dirty=true
end
_G.phone_notify=function(title,text)
table.insert(notes,1,{title,text})
if #notes>8 then table.remove(notes) end
if not S.dnd then unread=true end
dirty=true
end
_G.phone_home=function() state="home" dirty=true end
_G.phone_launch=function(file,...) for _,a in ipairs(APPS) do if a[2]==file then openApp(a,{...}) return end end end
local function applyAll()
loadS() palette(native,true) palette(root,true)
for _,p in ipairs(procs) do palette(p.real,true) if p.buf.refresh then p.buf.refresh() end end
for _,p in ipairs(procs) do resume(p,{"term_resize"}) end
dirty=true
end
local MODES={Normal={dnd=false,mute=false,night=false,bright=1},Sleep={dnd=true,mute=true,night=true,bright=0.5},
Work={dnd=false,mute=true,night=false,bright=0.8},Relax={dnd=true,mute=false,night=true,bright=0.7},Driving={dnd=true,mute=false,night=false,bright=1}}
local MODE_ORDER={"Normal","Sleep","Work","Relax","Driving"}
local function setMode(name)
local m=MODES[name] if not m then return end
S.mode=name
for k,v in pairs(m) do S[k]=v end
saveS() applyAll()
end
local function handleSms(from,msg,proto)
if proto=="webos-chat" and type(msg)=="table" and msg.t=="msg" then msg={t="sms",text=tostring(msg.name or from)..": "..tostring(msg.text)} proto=PROTO end
if proto~=PROTO or type(msg)~="table" or msg.t~="sms" then return end
local list={}
if fs.exists(INBOX) then local f=fs.open(INBOX,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then list=o end end
list[#list+1]={peer=from,out=false,text=tostring(msg.text),t=os.time()}
local f=fs.open(INBOX,"w") f.write(textutils.serialize(list)) f.close()
_G.phone_notify("Message from "..from,tostring(msg.text))
for _,p in ipairs(procs) do resume(p,{"phone_inbox"}) end
end
local function tr(s) local d=LT and LT[S.lang or "en"] return (d and d[s]) or s end
local function handleCall(from,msg,proto)
if proto~="webos-call" or type(msg)~="table" or msg.t~="ring" then return end
for _,p in ipairs(procs) do if p.file=="call" and not p.dead then return end end
if S.dnd then
pcall(rednet.send,from,{t="decline"},"webos-call")
local log={}
if fs.exists("/.call_log") then local f=fs.open("/.call_log","r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then log=o end end
table.insert(log,1,{d="miss",id=from,name=tostring(msg.name or ""),day=os.day and os.day() or 0,time=os.time(),dur=0})
local f=fs.open("/.call_log","w") f.write(textutils.serialize(log)) f.close()
_G.phone_notify("Missed call","from #"..from)
return
end
for _,a in ipairs(APPS) do if a[2]=="call" then openApp(a,{"in",tostring(from),tostring(msg.name or "")}) return end end
end
local function statusBar()
if S.sbHide then return end
local onApp=(state=="app" and fg and not shade)
local bg=onApp and T(colors.white,colors.black) or (shade and T(colors.lightGray,colors.gray) or wpColor(1))
local fgc=(onApp or (shade and not dark)) and T(colors.black,colors.white) or colors.white
root.setBackgroundColor(bg) root.setTextColor(fgc)
root.setCursorPos(1,1) root.write(string.rep(" ",W))
local left=2
if S.sbClock~=false then
local c=clockStr()
root.setCursorPos(2,1) root.write(c)
left=3+#c
end
if S.sbNotif~=false and unread then
root.setCursorPos(left,1) root.write("*")
left=left+2
end
local show=S.sbApps
if type(show)=="table" then
local icons=""
for _,a in ipairs(APPS) do
if show[a[2]] then
local running=false
for _,p in ipairs(procs) do if p.file==a[2] and not p.dead then running=true break end end
if running or show[a[2]]=="always" then
icons=icons..a[4]
end
end
end
if #icons>0 and left+#icons<W-8 then
root.setCursorPos(left,1) root.write(icons:sub(1,math.min(6,W-left-8)))
end
end
if S.sbAppName and onApp and fg then
local t=fg.title or fg.file or ""
t=t:sub(1,math.max(0,W-16))
if #t>0 then
root.setCursorPos(math.floor((W-#t)/2)+1,1) root.write(t)
end
end
local parts={}
if S.sbMode~=false and S.mode and S.mode~="Normal" then parts[#parts+1]=S.mode:sub(1,3) end
if S.sbWifi~=false and netOpen() then parts[#parts+1]="Wi" end
if S.sbMute~=false and S.mute then parts[#parts+1]="M" end
if S.sbDnd~=false and S.dnd then parts[#parts+1]="D" end
if S.sbBatt~=false then parts[#parts+1]=(S.sbBattText or "100%") end
local r=table.concat(parts," ")
if #r>0 then root.setCursorPos(math.max(1,W-#r),1) root.write(r) end
end
local function navBar()
local bg=T(colors.white,colors.black)
local fgc=T(colors.black,colors.white)
root.setBackgroundColor(bg) root.setTextColor(fgc)
root.setCursorPos(1,H) root.write(string.rep(" ",W))
root.setCursorPos(math.floor(W/6),H) root.write("III")
root.setCursorPos(math.floor(W/2),H) root.write("(O)")
root.setCursorPos(W-math.floor(W/6)-1,H) root.write("<")
end
local function icon(x,y,a,lbg,labelColor)
local c=a[3] or colors.gray
drawIcon(root,x,y,c,fgFor(c),lbg or T(colors.lightGray,colors.gray),a[2],a[4],S.iconFlat)
if lbg and not S.noLabels then
root.setBackgroundColor(lbg) root.setTextColor(labelColor or colors.white)
local lab=a[1]:sub(1,6)
root.setCursorPos(x+math.floor((6-#lab)/2),y+2) root.write(lab)
end
end
local function dockApps()
local ids=S.dock
if type(ids)~="table" or #ids==0 then ids={"messages","browser","gallery"} end
local maxn=(S.appsBtn==false) and 4 or 3
local dock={}
local seen={}
for _,id in ipairs(ids) do
if not seen[id] then
seen[id]=true
for _,a in ipairs(APPS) do
if a[2]==id then dock[#dock+1]=a break end
end
end
if #dock>=maxn then break end
end
return dock
end
local function drawHome()
wall(2,H-1)
local h,m=timeParts()
if S.h24==false then h=h%12 if h==0 then h=12 end end
big(string.format("%02d:%02d",h,m),math.floor((W-19)/2)+1,3)
local okd,d=pcall(os.date,"%a, %b %d")
if okd and type(d)=="string" then center(9,d,colors.white,wpColor(9)) end
local showApps=S.appsBtn~=false
local dock=dockApps()
root.setBackgroundColor(T(colors.lightGray,colors.gray))
for y=H-3,H-1 do root.setCursorPos(1,y) root.write(string.rep(" ",W)) end
local slots=showApps and 3 or 4
local gap=math.max(6,math.floor(W/slots))
for i,a in ipairs(dock) do
local cx=1+(i-1)*gap
if cx+5<=W then
icon(cx,H-3,a,nil)
addHit(cx,H-3,6,3,function() openApp(a) end)
end
end
if showApps then
local ax=1+#dock*gap
if ax+5>W then ax=W-5 end
icon(ax,H-3,{"Apps","apps",colors.white,"#"},nil)
addHit(ax,H-3,6,3,function() state="drawer" dirty=true end)
end
end
local function keypad(y0)
local keys2={"1","2","3","4","5","6","7","8","9","<","0","OK"}
for i,k in ipairs(keys2) do
local x,y=2+((i-1)%3)*8,y0+math.floor((i-1)/3)*2
root.setBackgroundColor(colors.gray) root.setTextColor(colors.white)
root.setCursorPos(x,y) root.write(string.rep(" ",7))
root.setCursorPos(x,y+1) root.write(string.rep(" ",7))
root.setCursorPos(x+3,y) root.write(k)
addHit(x,y,7,2,function()
if k=="<" then pinBuf=pinBuf:sub(1,-2)
elseif k=="OK" then if pinBuf==tostring(S.pin) then state="home" pinBuf="" end pinBuf=""
else pinBuf=pinBuf..k if #pinBuf>=#tostring(S.pin) then if pinBuf==tostring(S.pin) then state="home" end pinBuf="" end end
end)
end
end
local function hashPat(s,salt)
s=salt..s..salt
local h1,h2=5381,52711
for r=1,40 do
for i=1,#s do
local c=s:byte(i)
h1=(h1*33+c+r)%4294967296
h2=(h2*131+c*7+h1)%4294967296
end
end
local function hex(n)
local o=""
for i=1,8 do local d=n%16 o=("0123456789abcdef"):sub(d+1,d+1)..o n=math.floor(n/16) end
return o
end
return hex(h1)..hex(h2)
end
local function patGeom()
local cx=math.floor((W+1)/2)
local y0=H-8
return {cx-8,cx,cx+8},{y0,y0+3,y0+6}
end
local function patNodeAt(x,y)
local xs,ys=patGeom()
for r=1,3 do for c=1,3 do
if math.abs(x-xs[c])<=3 and math.abs(y-ys[r])<=1 then return (r-1)*3+c end
end end
end
local function patFail()
patSeq={} patUsed={} lockFails=lockFails+1 lockMsg="Wrong pattern"
if lockFails>=5 then lockUntil=os.clock()+30 lockFails=0 end
end
local function patAdd(i)
if not i or patUsed[i] or os.clock()<lockUntil then return end
patUsed[i]=true patSeq[#patSeq+1]=i
if #patSeq>=(S.patLen or 4) then
if hashPat(table.concat(patSeq),S.patSalt or "")==S.patHash then
patSeq={} patUsed={} lockMsg="" lockFails=0 state="home"
else patFail() end
end
end
local function drawPattern()
local xs,ys=patGeom()
local function pos(i) return xs[(i-1)%3+1],ys[math.floor((i-1)/3)+1] end
for k=2,#patSeq do
local ax,ay=pos(patSeq[k-1])
local bx,by=pos(patSeq[k])
local st=math.max(math.abs(bx-ax),math.abs(by-ay))
for s=0,st do
local x=math.floor(ax+(bx-ax)*s/st+0.5)
local y=math.floor(ay+(by-ay)*s/st+0.5)
root.setBackgroundColor(colors.white) root.setCursorPos(x,y) root.write(" ")
end
end
for i=1,9 do
local x,y=pos(i)
root.setCursorPos(x-1,y)
if patUsed[i] then root.setBackgroundColor(colors.white) root.setTextColor(colors.blue) root.write("(#)")
else root.setBackgroundColor(wpColor(y)) root.setTextColor(colors.white) root.write("( )") end
addHit(x-3,y-1,7,3,function() patAdd(i) end)
end
end
local function askPassword()
root.setBackgroundColor(colors.black) root.setTextColor(colors.white)
root.setCursorPos(1,H-1) root.write(string.rep(" ",W)) root.setCursorPos(1,H-1) root.write("Password: ")
local pw=read("*")
if pw==S.password then state="home" lockMsg="" else lockMsg="Wrong password" end
end
local function drawLock()
wall(1,H)
local h,m=timeParts()
if S.h24==false then h=h%12 if h==0 then h=12 end end
do
local cs=S.lockClock or "big"
if cs=="big" then big(string.format("%02d:%02d",h,m),math.floor((W-19)/2)+1,3)
elseif cs=="small" then center(5,string.format("%02d:%02d",h,m),colors.white,wpColor(5)) end
end
local okd,d=pcall(os.date,"%A, %B %d")
if okd and type(d)=="string" then center(9,d,colors.white,wpColor(9)) end
if S.name and S.name~="" then center(8,tr("Hi,").." "..S.name,colors.white,wpColor(8)) end
if S.patHash then
local left=lockUntil-os.clock()
local msg=lockMsg
if left>0 then msg="Try again in "..math.ceil(left).."s" elseif msg=="" then msg=tr("Draw your pattern") end
center(10,msg,colors.white,wpColor(10))
drawPattern()
root.setBackgroundColor(wpColor(H)) root.setTextColor(colors.white) root.setCursorPos(W-6,H) root.write(" Clear ")
addHit(W-6,H,7,1,function() patSeq={} patUsed={} lockMsg="" end)
elseif S.pin then
center(11,string.rep("* ",#pinBuf)..string.rep(". ",#tostring(S.pin)-#pinBuf),colors.white,wpColor(11))
keypad(13)
elseif S.password then
center(H-2,lockMsg~="" and lockMsg or tr("Tap to enter password"),colors.white,wpColor(H-2))
addHit(1,2,W,H-2,askPassword)
else
center(H-2,tr("Tap to unlock"),colors.white,wpColor(H-2))
addHit(1,2,W,H-2,function() state="home" end)
end
if #notes>0 and not S.pin and not S.password and not S.patHash then center(12,#notes.." notification"..(#notes>1 and "s" or ""),colors.white,wpColor(12)) end
end
local function drawRecents()
root.setBackgroundColor(T(colors.lightGray,colors.black))
for y=2,H-1 do root.setCursorPos(1,y) root.write(string.rep(" ",W)) end
if #procs==0 then center(10,tr("No recent apps"),T(colors.gray,colors.lightGray),T(colors.lightGray,colors.black)) return end
for k=0,3 do
local p=procs[#procs-k]
if not p then break end
local y=3+k*4
root.setBackgroundColor(T(colors.white,colors.gray)) root.setTextColor(T(colors.black,colors.white))
for r=0,2 do root.setCursorPos(2,y+r) root.write(string.rep(" ",W-2)) end
root.setBackgroundColor(p.color) root.setCursorPos(3,y) root.write("  ")
root.setBackgroundColor(T(colors.white,colors.gray)) root.setTextColor(T(colors.black,colors.white))
root.setCursorPos(6,y) root.write(p.title)
root.setCursorPos(W-2,y) root.write("x")
root.setTextColor(T(colors.gray,colors.lightGray)) root.setCursorPos(6,y+1) root.write("tap to open")
addHit(W-3,y,3,1,function() killProc(p) end)
addHit(2,y,W-4,3,function() procs[#procs]=procs[#procs] for i,q in ipairs(procs) do if q==p then table.remove(procs,i) break end end procs[#procs+1]=p fg=p state="app" end)
end
root.setBackgroundColor(T(colors.lightGray,colors.black)) root.setTextColor(T(colors.black,colors.white))
center(H-2,"[ Close all ]",T(colors.black,colors.white),T(colors.lightGray,colors.black))
addHit(5,H-2,W-8,1,function() procs={} fg=nil end)
end
local function drawDrawer()
root.setBackgroundColor(T(colors.white,colors.black))
for y=2,H-1 do root.setCursorPos(1,y) root.write(string.rep(" ",W)) end
root.setTextColor(T(colors.black,colors.white)) root.setCursorPos(2,2) root.write("Apps ("..#APPS..")")
local cols=S.drawerCols or 4
local cwid=(cols==4) and 6 or ((cols==3) and 8 or 12)
local coff=math.floor((cwid-6)/2)
local maxTop=math.max(0,math.floor((#APPS-1)/cols)-3)
drawerTop=math.max(0,math.min(maxTop,drawerTop))
for i,a in ipairs(APPS) do
local row=math.floor((i-1)/cols)-drawerTop
local cx,cy=1+((i-1)%cols)*cwid+coff,3+row*4
if cy>=3 and cy+2<=H-1 then
icon(cx,cy,a,T(colors.white,colors.black),T(colors.black,colors.white))
addHit(cx,cy,6,3,function() openApp(a) end)
end
end
root.setBackgroundColor(T(colors.white,colors.black)) root.setTextColor(colors.blue)
root.setCursorPos(W-2,2) root.write(" ^ ") addHit(W-2,2,3,1,function() drawerTop=math.max(0,drawerTop-1) end)
root.setCursorPos(W-2,3) root.write(" v ") addHit(W-2,3,3,1,function() drawerTop=math.min(maxTop,drawerTop+1) end)
end
local function drawShade()
root.setBackgroundColor(T(colors.lightGray,colors.gray)) root.setTextColor(T(colors.black,colors.white))
for y=2,H-1 do root.setCursorPos(1,y) root.write(string.rep(" ",W)) end
local function sv(k,v) S[k]=v saveS() applyAll() end
local function openFile(f)
return function()
shade=false
for _,x in ipairs(APPS) do if x[2]==f then openApp(x) return end end
end
end
local on=netOpen()
local mode=S.mode or "Normal"
local catalog={
wifi={"Wi-Fi",on and "On" or "Off",on,function() if on then closeModems() else openModems() end dirty=true end},
sound={"Sound",S.mute and "Mute" or "On",not S.mute,function() sv("mute",not S.mute) end},
dark={"Dark",dark and "On" or "Off",dark,function() sv("dark",not dark) end},
night={"Night",S.night and "On" or "Off",S.night,function() sv("night",not S.night) end},
dnd={"DND",S.dnd and "On" or "Off",S.dnd,function() sv("dnd",not S.dnd) end},
lock={"Lock","",false,function() shade=false state="lock" patSeq={} patUsed={} end},
mode={"Mode",mode,mode~="Normal",function() local k=1 for n,v in ipairs(MODE_ORDER) do if v==mode then k=n end end setMode(MODE_ORDER[k%#MODE_ORDER+1]) end},
apps={"Apps","",false,function() shade=false state="drawer" end},
settings={"Settings","",false,openFile("settings")},
messages={"Msgs","",false,openFile("messages")},
gallery={"Gallery","",false,openFile("gallery")},
files={"Files","",false,openFile("files")},
music={"Music","",false,openFile("music")},
clock={"Clock","",false,openFile("clock")},
contacts={"Contacts","",false,openFile("contacts")},
calendar={"Calendar","",false,openFile("calendar")},
browser={"Net","",false,openFile("browser")},
camera={"Camera","",false,openFile("camera")},
flash={"Torch","",false,openFile("flashlight")},
calc={"Calc","",false,openFile("calc")},
notes={"Notes","",false,openFile("notepad")},
stopwatch={"Timer","",false,openFile("stopwatch")},
weather={"Weather","",false,openFile("weather")},
radio={"Radio","",false,openFile("radio")},
about={"About","",false,openFile("sysinfo")},
wpnext={"Wallpaper",WP[S.wp or 1][1],false,function() sv("wp",(S.wp or 1)%#WP+1) end},
accent={"Accent","",false,function()
local L={0x3E91FF,0x30B24F,0x7D5BED,0xFF9500,0xFF3B30,0x32ADE6,0xFF5E9E,0xFFCC00,0x34C759,0xC239B3}
local i=0 for k,v in ipairs(L) do if v==(S.accent or 0x3E91FF) then i=k end end
sv("accent",L[i%#L+1]) end},
focus={"Focus",(S.dnd and S.mute) and "On" or "Off",(S.dnd and S.mute),function()
local v=not (S.dnd and S.mute) S.dnd=v S.mute=v saveS() applyAll() end},
}
local order=S.shadeTiles
if type(order)~="table" or #order==0 then
order={"wifi","sound","dark","night","dnd","lock","mode","apps","settings"}
end
local tiles={}
for _,id in ipairs(order) do
local tl=catalog[id]
if tl then tiles[#tiles+1]={tr(tl[1]),tr(tl[2] or ""),tl[3],tl[4]} end
end
local cols=tonumber(S.qsCols)
if not cols then cols=(W<30) and 2 or 3 end
cols=math.max(2,math.min(4,cols))
if cols*6>W then cols=math.max(2,math.floor(W/6)) end
local rows=tonumber(S.qsRows)
if not rows then rows=(H<20) and 2 or 3 end
rows=math.max(1,math.min(4,rows))
local compact=S.qsCompact
if compact==nil then compact=(H<18) end
local th=compact and 1 or 2
local tw=math.max(5,math.floor((W-2)/cols))
local room=H-8
if room<th+1 then room=th+1 end
local fitRows=math.max(1,math.floor(room/(th+1)))
if rows>fitRows then rows=fitRows end
local maxTiles=cols*rows
local startY=3
for i,tl in ipairs(tiles) do
if i>maxTiles then break end
local col=(i-1)%cols
local row=math.floor((i-1)/cols)
local x=2+col*tw
local y=startY+row*(th+1)
if y+th-1<=H-5 then
local a=tl[3]
root.setBackgroundColor(a and colors.blue or T(colors.white,colors.black))
root.setTextColor(a and colors.white or T(colors.black,colors.white))
for r=0,th-1 do root.setCursorPos(x,y+r) root.write(string.rep(" ",tw-1)) end
if compact then
root.setCursorPos(x,y) root.write((tl[1]..(tl[2]~="" and (" "..tl[2]) or "")):sub(1,tw-1))
else
root.setCursorPos(x+1,y) root.write(tl[1]:sub(1,tw-2))
root.setCursorPos(x+1,y+1) root.write((tl[2] or ""):sub(1,tw-2))
end
addHit(x,y,tw-1,th,tl[4])
end
end
local usedRows=math.min(rows,math.ceil(#tiles/cols))
local by=startY+usedRows*(th+1)
if by>H-4 then by=H-4 end
if S.qsBright~=false and by<H-2 then
root.setBackgroundColor(T(colors.lightGray,colors.gray)) root.setTextColor(T(colors.black,colors.white))
root.setCursorPos(2,by) root.write(tr("Brightness"))
local sx,sl=2,W-3
root.setBackgroundColor(colors.black) root.setCursorPos(sx,by+1) root.write(string.rep(" ",sl))
local pos=math.floor(((S.bright or 1)-0.4)/0.6*(sl-1))
root.setBackgroundColor(colors.blue) root.setCursorPos(sx,by+1) root.write(string.rep(" ",math.max(1,pos+1)))
addHit(sx,by+1,sl,1,function(cx) local v=0.4+(cx-sx)/(sl-1)*0.6 sv("bright",math.max(0.4,math.min(1,math.floor(v*10+0.5)/10))) end)
by=by+3
end
if S.qsNotif~=false and by<H-1 then
root.setBackgroundColor(T(colors.lightGray,colors.gray)) root.setTextColor(T(colors.gray,colors.lightGray))
root.setCursorPos(2,by) root.write("Notifications")
local n=notes[1]
if n and by+1<H then
root.setBackgroundColor(T(colors.white,colors.black)) root.setTextColor(T(colors.black,colors.white))
root.setCursorPos(2,by+1) root.write((n[1]..string.rep(" ",W)):sub(1,W-3))
if by+2<H then
root.setTextColor(T(colors.gray,colors.lightGray)) root.setCursorPos(2,by+2) root.write((n[2]..string.rep(" ",W)):sub(1,W-3))
end
end
end
root.setBackgroundColor(T(colors.lightGray,colors.gray))
center(H-1,"[ Clear all ]",T(colors.black,colors.white),T(colors.lightGray,colors.gray))
addHit(5,H-1,W-8,1,function() notes={} unread=false end)
end
local function redraw()
root.setVisible(false)
hits={}
for _,p in ipairs(procs) do p.real.setVisible(false) end
if state=="app" and fg and not shade then
fg.real.setVisible(true) fg.real.redraw()
elseif state=="lock" then drawLock()
elseif state=="recents" then drawRecents()
elseif state=="drawer" then drawDrawer()
else drawHome() end
if shade then hits={} drawShade() end
statusBar()
if state~="lock" or shade then navBar() end
root.setVisible(true)
end
local function onClick(btn,x,y)
if y==1 then if state~="lock" or shade then shade=not shade if shade then unread=false end dirty=true end return end
if y==H and (state~="lock" or shade) then
shade=false
if x<=math.floor(W/3) then state="recents"
elseif x<=math.floor(W*2/3) then state="home"
else
if state=="app" and fg then killProc(fg) state="home" elseif state=="recents" or state=="drawer" then state="home" end
end
dirty=true return
end
if shade then
local h=hit(x,y)
if h then h[5](x) else shade=false end
dirty=true return
end
if state=="app" and fg then
clickTarget=fg
resume(fg,{"mouse_click",btn,x,y-1})
return
end
dragStart={x,y}
local h=hit(x,y)
if h then h[5](x) end
dirty=true
end
local function loop()
while running do
if dirty then loadS() redraw() dirty=false end
local ev={rawPull()}
if ev[1]=="phone_settings" then loadS() dirty=true end
local n=ev[1]
if n=="mouse_click" or n=="key" or n=="char" then lastAct=os.clock() end
if n=="monitor_touch" then ev={"mouse_click",1,ev[3],ev[4]} n="mouse_click" end
if n=="mouse_click" then patDragged=false onClick(ev[2],ev[3],ev[4])
elseif n=="mouse_drag" then
if state=="app" and fg and not shade then resume(fg,{"mouse_drag",ev[2],ev[3],ev[4]-1})
elseif state=="lock" and S.patHash and not shade then
patDragged=true patAdd(patNodeAt(ev[3],ev[4])) dirty=true
elseif state=="home" and dragStart and dragStart[2]>=H-5 and ev[4]<=dragStart[2]-4 then state="drawer" dragStart=nil dirty=true end
elseif n=="mouse_up" then
if state=="app" and fg and not shade then resume(fg,{"mouse_up",ev[2],ev[3],ev[4]-1})
elseif state=="lock" and S.patHash and patDragged and #patSeq>0 then patDragged=false patFail() dirty=true end
elseif n=="mouse_scroll" then
if state=="drawer" then drawerTop=math.max(0,drawerTop+ev[2]) dirty=true
elseif state=="app" and fg and not shade then resume(fg,{"mouse_scroll",ev[2],ev[3],ev[4]-1}) end
elseif n=="key" or n=="char" or n=="key_up" or n=="paste" then
if state=="app" and fg and not shade then resume(fg,ev)
elseif state=="lock" and S.pin and n=="char" and ev[2]:match("%d") then
pinBuf=pinBuf..ev[2]
if #pinBuf>=#tostring(S.pin) then if pinBuf==tostring(S.pin) then state="home" end pinBuf="" end
dirty=true
elseif n=="key" and ev[2]==keys.enter and state=="lock" and not S.pin and not S.password and not S.patHash then state="home" dirty=true end
elseif n=="terminate" then
if state=="app" and fg then killProc(fg) state="home" dirty=true else running=false end
elseif n=="timer" and ev[2]==clockTimer then
clockTimer=os.startTimer(1)
if S.autolock and S.autolock>0 and state~="lock" and os.clock()-lastAct>S.autolock*60 then state="lock" shade=false pinBuf="" patSeq={} patUsed={} dirty=true end
if S.bedtime then
local h=timeParts()
local night=(h>=22 or h<7)
if night and S.mode~="Sleep" then setMode("Sleep") S.routineOn=true saveS()
elseif (not night) and S.mode=="Sleep" and S.routineOn then S.routineOn=nil setMode("Normal") end
end
if state~="app" or shade then dirty=true else statusBar() end
elseif n=="term_resize" then
W,H=native.getSize() root.reposition(1,1,W,H)
for _,p in ipairs(procs) do p.real.reposition(1,2,W,H-2) end
for _,p in ipairs(procs) do resume(p,{"term_resize"}) end
dirty=true
elseif n=="phone_settings" then applyAll()
elseif n=="rednet_message" then
handleCall(ev[2],ev[3],ev[4])
handleSms(ev[2],ev[3],ev[4])
for _,p in ipairs(procs) do resume(p,ev) end
else
for _,p in ipairs(procs) do resume(p,ev) end
end
for i=#procs,1,-1 do
if procs[i].dead then
local p=procs[i]
table.remove(procs,i)
if fg==p then fg=procs[#procs] state="home" end
dirty=true
end
end
end
end
local function bootAnim()
local function clr() root.setBackgroundColor(colors.black) root.clear() end
local function ctr(y,t,c) root.setBackgroundColor(colors.black) root.setTextColor(c) root.setCursorPos(math.floor((W-#t)/2)+1,y) root.write(t) end
clr()
for _,c in ipairs({colors.gray,colors.lightGray,colors.white}) do ctr(9,"W e b O S",c) ctr(11,"Galaxy S26 Ultra",colors.gray) sleep(0.25) end
sleep(0.7)
clr() ctr(8,"One UI",colors.white) ctr(9,"8.5",colors.lightGray)
for i=1,12 do
local dots=""
for k=1,3 do dots=dots..((i%3+1==k) and "O " or ". ") end
ctr(12,dots,colors.white)
root.setBackgroundColor(colors.gray) root.setCursorPos(3,H-3) root.write(string.rep(" ",W-4))
root.setBackgroundColor(colors.blue) root.setCursorPos(3,H-3) root.write(string.rep(" ",math.floor((W-4)*i/12)))
sleep(0.18)
end
sleep(0.3)
end
palette(native,true) palette(root,true)
term.redirect(root)
if S.boot~=false then bootAnim() end
if S.net~=false then openModems() end
clockTimer=os.startTimer(1)
local ok,err=pcall(loop)
palette(root,false) palette(native,false)
native.setBackgroundColor(colors.black) native.setTextColor(colors.white) native.clear() native.setCursorPos(1,1)
term.redirect(native)
_G.phone_notify=nil _G.phone_home=nil
if not ok and err~="Terminated" then error(err,0) end
]=====]
DATA["phone/apps/breakout.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local PW=6
local bricks,px,bx,by,vx,vy,lives,score,mode,tm
local RC={colors.red,colors.orange,colors.yellow,colors.green,colors.cyan}
local function serve() bx=px+PW/2 by=H-2 vx=(math.random()<0.5 and -0.5 or 0.5) vy=-0.5 mode="ready" end
local function reset()
bricks={} for r=1,5 do bricks[r]={} for c=1,8 do bricks[r][c]=true end end
px=math.floor(W/2)-3 lives,score=3,0 serve()
end
local function tick()
if mode~="play" then return end
bx=bx+vx by=by+vy
if bx<1 then bx=1 vx=-vx elseif bx>W then bx=W vx=-vx end
if by<2 then by=2 vy=-vy end
if by>=H-1 and vy>0 and bx>=px-0.5 and bx<=px+PW+0.5 then vy=-math.abs(vy) vx=(bx-(px+PW/2))*0.22 by=H-2 end
local r=math.floor(by)-2
if r>=1 and r<=5 then
local c=math.floor((bx-2)/3)+1
if c>=1 and c<=8 and bricks[r][c] then bricks[r][c]=false vy=-vy score=score+10 end
end
local left=0 for rr=1,5 do for cc=1,8 do if bricks[rr][cc] then left=left+1 end end end
if left==0 then mode="won" HS.set("breakout",score) end
if by>H then lives=lives-1 if lives<=0 then mode="lost" HS.set("breakout",score) else serve() end end
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Breakout "..score.." Best "..math.max(HS.get("breakout"),score).." L"..lives..(mode=="won" and "  YOU WIN" or mode=="lost" and "  GAME OVER" or ""))
for r=1,5 do for c=1,8 do if bricks[r][c] then term.setBackgroundColor(RC[r]) term.setCursorPos(2+(c-1)*3,2+r) term.write("  ") end end end
term.setBackgroundColor(colors.blue) term.setCursorPos(px,H-1) term.write(string.rep(" ",PW))
term.setBackgroundColor(colors.white) term.setCursorPos(math.floor(bx+0.5),math.floor(by+0.5)) term.write(" ")
if mode=="ready" then term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray) term.setCursorPos(3,H-3) term.write("Tap to launch") end
end
reset() tm=os.startTimer(0.07)
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm then tick() if mode=="ready" then bx=px+PW/2 end tm=os.startTimer(0.07)
elseif e=="mouse_click" or e=="mouse_drag" then
px=math.max(1,math.min(W-PW+1,x-math.floor(PW/2)))
if e=="mouse_click" then if mode=="ready" then mode="play" elseif mode=="won" or mode=="lost" then reset() end end
elseif e=="key" then
if a==keys.left then px=math.max(1,px-3) elseif a==keys.right then px=math.min(W-PW+1,px+3) elseif a==keys.space and mode=="ready" then mode="play" end
end
end
]=====]
DATA["phone/apps/browser.lua"]=[=====[
local args={...}
local W,H=term.getSize()
local url,doc,links,wrapped,top,hist,status=args[1] or "http://example.com","",{},{},1,{},"Ready"
local btns={}
local function ask(msg) term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(1,H) term.clearLine() term.write(msg.." ") return read() end
local function resolve(h,base)
if h:match("^%a+://") then return h end
local sc,host,path=base:match("^(%a+://)([^/]+)(.*)$")
if not sc then return h end
if h:sub(1,1)=="/" then return sc..host..h end
return sc..host..((path or ""):match("^(.*/)") or "/")..h
end
local function wrap()
wrapped={}
for para in (doc.."\n"):gmatch("(.-)\n") do
if para=="" then wrapped[#wrapped+1]="" else
local line=""
for word in para:gmatch("%S+") do
while #word>W-1 do if line~="" then wrapped[#wrapped+1]=line line="" end wrapped[#wrapped+1]=word:sub(1,W-1) word=word:sub(W) end
if line=="" then line=word elseif #line+1+#word<=W-1 then line=line.." "..word else wrapped[#wrapped+1]=line line=word end
end
if line~="" then wrapped[#wrapped+1]=line end
end
end
end
local draw
local function go(u,nohist)
if not u:match("^%a+://") then u="http://"..u end
if not nohist and url then hist[#hist+1]=url end
url=u top=1 links={} status="Loading..." draw()
if not http then doc="The HTTP API is disabled." status="No HTTP" wrap() return end
local ok,h=pcall(http.get,u)
if not ok or not h then doc="Could not load the page." status="Failed" wrap() return end
local body=h.readAll() h.close()
body=body:gsub("[\128-\255]","?"):gsub("<[sS][cC][rR][iI][pP][tT].-</[sS][cC][rR][iI][pP][tT]>",""):gsub("<[sS][tT][yY][lL][eE].-</[sS][tT][yY][lL][eE]>","")
body=body:gsub("<[aA]%s[^>]-[hH][rR][eE][fF]%s*=%s*[\"']([^\"']*)[\"'][^>]*>(.-)</[aA]>",function(hr,tx) links[#links+1]=resolve(hr,u) return tx.."["..#links.."]" end)
body=body:gsub("<[^>]*>",function(tg) local t=tg:lower():match("^</?(%w+)") if t=="br" or t=="p" or t=="div" or t=="li" or t=="tr" or t:match("^h%d") or t=="title" then return "\n" end return "" end)
body=body:gsub("&nbsp;"," "):gsub("&lt;","<"):gsub("&gt;",">"):gsub("&amp;","&"):gsub("[ \t\r]+"," ")
local out,blank={},false
for l in (body.."\n"):gmatch("(.-)\n") do l=l:match("^%s*(.-)%s*$") if l=="" then if not blank then out[#out+1]="" blank=true end else out[#out+1]=l blank=false end end
doc=table.concat(out,"\n") status=#links.." links" wrap()
end
function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
term.setCursorPos(2,1) term.write(url:sub(1,W-8)) btns[#btns+1]={1,1,W-7,function() local u=ask("URL:") if u~="" then go(u) end end}
term.setCursorPos(W-6,1) term.write(" < ") btns[#btns+1]={W-6,1,3,function() if #hist>0 then go(table.remove(hist),true) end end}
term.setCursorPos(W-3,1) term.write(" R ") btns[#btns+1]={W-3,1,3,function() go(url,true) end}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
for i=0,H-4 do local l=wrapped[top+i] if l then term.setCursorPos(1,2+i) term.write(l) end end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray) term.setCursorPos(1,H) term.clearLine() term.write(" "..status:sub(1,W-12))
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(W-8,H) term.write(" ^ ") btns[#btns+1]={W-8,H,3,function() top=math.max(1,top-5) end}
term.setCursorPos(W-4,H) term.write(" v ") btns[#btns+1]={W-4,H,3,function() top=math.min(math.max(1,#wrapped),top+5) end}
end
go(url,true)
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
local done=false
for i=#btns,1,-1 do local b=btns[i] if y==b[2] and x>=b[1] and x<b[1]+b[3] then b[4]() done=true break end end
if not done and y>=2 and y<=H-2 then
local l=wrapped[top+y-2]
if l then for s,n,f in l:gmatch("()%[(%d+)%]()") do if x>=s and x<f and links[tonumber(n)] then go(links[tonumber(n)]) break end end end
end
elseif e=="mouse_scroll" then top=math.max(1,math.min(math.max(1,#wrapped),top+a*2)) end
end
]=====]
DATA["phone/apps/calendar.lua"]=[=====[
local W,H=term.getSize()
local FILE="/.webos_cal"
local notes={}
if fs.exists(FILE) then local f=fs.open(FILE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then notes=o end end
local function save() local f=fs.open(FILE,"w") f.write(textutils.serialize(notes)) f.close() end
local function leap(y) return (y%4==0 and y%100~=0) or y%400==0 end
local function dim(y,m) return ({31,leap(y) and 29 or 28,31,30,31,30,31,31,30,31,30,31})[m] end
local function dow(y,m,d) local t={0,3,2,5,0,3,5,1,4,6,2,4} if m<3 then y=y-1 end return (y+math.floor(y/4)-math.floor(y/100)+math.floor(y/400)+t[m]+d)%7 end
local ok,now=pcall(os.date,"*t")
if not ok or type(now)~="table" then now={year=2026,month=1,day=1} end
local ty,tmn,td=now.year,now.month,now.day
local y,m,sel=ty,tmn,td
local MN={"Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"}
local btns={}
local function key() return y.."-"..m.."-"..sel end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.red) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
term.setCursorPos(2,1) term.write(" < ") btns[#btns+1]={2,1,3,function() m=m-1 if m<1 then m=12 y=y-1 end sel=1 end}
term.setCursorPos(8,1) term.write(MN[m].." "..y)
term.setCursorPos(W-4,1) term.write(" > ") btns[#btns+1]={W-4,1,3,function() m=m+1 if m>12 then m=1 y=y+1 end sel=1 end}
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
for i,d in ipairs({"S","M","T","W","T","F","S"}) do term.setCursorPos(2+(i-1)*3+1,3) term.write(d) end
local first=dow(y,m,1)
for d=1,dim(y,m) do
local idx=first+d-1
local cx,cy=2+(idx%7)*3,4+math.floor(idx/7)*2
local isT=(y==ty and m==tmn and d==td)
term.setBackgroundColor(isT and colors.red or (d==sel and colors.lightGray or colors.white))
term.setTextColor(isT and colors.white or colors.black)
term.setCursorPos(cx,cy) term.write(string.format("%2d%s",d,notes[y.."-"..m.."-"..d] and "*" or " "))
btns[#btns+1]={cx,cy,3,function() sel=d end}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,H-1) term.write((notes[key()] or "No note"):sub(1,W-3))
term.setBackgroundColor(colors.red) term.setTextColor(colors.white) term.setCursorPos(2,H) term.write(" Note ")
btns[#btns+1]={2,H,6,function()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(1,H) term.clearLine() term.write("Note: ")
local s=read() if s=="" then notes[key()]=nil else notes[key()]=s end save() end}
end
while true do
draw()
local e,a,x,yy=os.pullEvent()
if e=="mouse_click" then for i=#btns,1,-1 do local b=btns[i] if yy==b[2] and x>=b[1] and x<b[1]+b[3] then b[4]() break end end end
end
]=====]
DATA["phone/apps/clock.lua"]=[=====[
local W,H=term.getSize()
local tab,btns=1,{}
local sw={run=false,t0=0,acc=0}
local tm={len=300,run=false,t0=0,acc=0}
local FONT={["0"]={"###","# #","# #","# #","###"},["1"]={" # ","## "," # "," # ","###"},["2"]={"###","  #","###","#  ","###"},
["3"]={"###","  #","###","  #","###"},["4"]={"# #","# #","###","  #","  #"},["5"]={"###","#  ","###","  #","###"},
["6"]={"###","#  ","###","# #","###"},["7"]={"###","  #","  #","  #","  #"},["8"]={"###","# #","###","# #","###"},
["9"]={"###","# #","###","  #","###"},[":"]={"   "," # ","   "," # ","   "}}
local function big(str,x,y,col)
term.setBackgroundColor(col)
for i=1,#str do local g=FONT[str:sub(i,i)]
for r=1,5 do for c=1,3 do if g[r]:sub(c,c)=="#" then term.setCursorPos(x+(i-1)*4+c-1,y+r-1) term.write(" ") end end end
end
end
local function button(x,y,label,fn,bg)
term.setBackgroundColor(bg or colors.gray) term.setTextColor(colors.white)
term.setCursorPos(x,y) term.write(" "..label.." ") btns[#btns+1]={x,y,#label+2,fn}
return x+#label+3
end
local function swT() return sw.acc+(sw.run and os.clock()-sw.t0 or 0) end
local function tmL() return math.max(0,tm.len-(tm.acc+(tm.run and os.clock()-tm.t0 or 0))) end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
local x=1
x=button(x,1,"Clock",function() tab=1 end,tab==1 and colors.cyan or colors.gray)
x=button(x,1,"Stopwatch",function() tab=2 end,tab==2 and colors.cyan or colors.gray)
button(x,1,"Timer",function() tab=3 end,tab==3 and colors.cyan or colors.gray)
term.setBackgroundColor(colors.black)
if tab==1 then
local ok,t=pcall(os.time,"local") if not ok then t=os.time() end
local h=math.floor(t) local m=math.floor((t-h)*60)
big(string.format("%02d:%02d",h,m),math.floor((W-19)/2)+1,5,colors.cyan)
term.setTextColor(colors.lightGray) local d=select(2,pcall(os.date,"%A %d/%m/%Y"))
if type(d)=="string" then term.setBackgroundColor(colors.black) term.setCursorPos(math.floor((W-#d)/2)+1,12) term.write(d) end
elseif tab==2 then
local s=swT()
local str=string.format("%02d:%02d.%d",math.floor(s/60),math.floor(s%60),math.floor((s*10)%10))
term.setTextColor(colors.cyan) term.setCursorPos(math.floor((W-#str)/2)+1,6) term.write(str)
local bx=2
bx=button(bx,9,sw.run and "Stop" or "Start",function() if sw.run then sw.acc=swT() sw.run=false else sw.t0=os.clock() sw.run=true end end,sw.run and colors.red or colors.green)
button(bx,9,"Reset",function() sw={run=false,t0=0,acc=0} end)
else
local l=tmL()
big(string.format("%02d:%02d",math.floor(l/60),math.floor(l%60)),math.floor((W-19)/2)+1,4,l<=0 and colors.red or colors.lime)
local bx=2
bx=button(bx,11,"-1m",function() if not tm.run then tm.len=math.max(60,tm.len-60) end end)
button(bx,11,"+1m",function() if not tm.run then tm.len=tm.len+60 end end)
bx=2
bx=button(bx,13,tm.run and "Pause" or "Start",function() if tm.run then tm.acc=tm.acc+os.clock()-tm.t0 tm.run=false else tm.t0=os.clock() tm.run=true end end,tm.run and colors.red or colors.green)
button(bx,13,"Reset",function() tm.run=false tm.acc=0 end)
end
end
local t=os.startTimer(0.2)
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==t then
t=os.startTimer(0.2)
if tm.run and tmL()<=0 and phone_notify then phone_notify("Timer","Time is up!") tm.run=false end
elseif e=="mouse_click" then for _,b in ipairs(btns) do if y==b[2] and x>=b[1] and x<b[1]+b[3] then b[4]() break end end end
end
]=====]
DATA["phone/apps/contacts.lua"]=[=====[
local W,H=term.getSize()
local FILE="/.phone_contacts"
local list={}
if fs.exists(FILE) then local f=fs.open(FILE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then list=o end end
local function save() local f=fs.open(FILE,"w") f.write(textutils.serialize(list)) f.close() end
local btns={}
local function ask(msg) term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(1,H) term.clearLine() term.write(msg.." ") return read() end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.green) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
term.setCursorPos(2,1) term.write("Contacts") term.setCursorPos(W-3,1) term.write(" + ")
btns[#btns+1]={W-3,1,3,function()
local n=ask("Name:") if n=="" then return end
local id=tonumber(ask("Computer ID:")) if id then list[#list+1]={n,id} save() end end}
term.setBackgroundColor(colors.white)
if #list==0 then term.setTextColor(colors.gray) term.setCursorPos(2,3) term.write("No contacts. Tap +") end
for i,c in ipairs(list) do
local y=1+i*2
if y+1<=H then
term.setBackgroundColor(colors.green) term.setCursorPos(2,y) term.write(" "..c[1]:sub(1,1):upper().." ")
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(6,y) term.write(c[1]:sub(1,W-10))
term.setTextColor(colors.gray) term.setCursorPos(6,y+1) term.write("ID "..c[2])
term.setTextColor(colors.red) term.setCursorPos(W-1,y) term.write("x")
btns[#btns+1]={W-2,y,3,function() table.remove(list,i) save() end}
term.setBackgroundColor(colors.green) term.setTextColor(colors.white) term.setCursorPos(W-5,y) term.write("Ph")
btns[#btns+1]={W-5,y,3,function() if phone_launch then phone_launch("call","dial",tostring(c[2])) end end}
btns[#btns+1]={1,y,W-3,function() if phone_launch then phone_launch("messages",tostring(c[2])) end end}
end
end
end
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for i=#btns,1,-1 do local b=btns[i] if (y==b[2] or (b[1]==1 and y==b[2]+1)) and x>=b[1] and x<b[1]+b[3] then b[4]() break end end
end
end
]=====]
DATA["phone/apps/files.lua"]=[=====[
local W,H=term.getSize()
local cwd,items,top,btns="",{},1,{}
local function refresh()
items={}
local ok,l=pcall(fs.list,cwd)
if not ok then l={} end
table.sort(l,function(a,b)
local da,db=fs.isDir(fs.combine(cwd,a)),fs.isDir(fs.combine(cwd,b))
if da~=db then return da end
return a:lower()<b:lower()
end)
for _,n in ipairs(l) do items[#items+1]={n,fs.isDir(fs.combine(cwd,n))} end
top=1
end
local function open(it)
local p=fs.combine(cwd,it[1])
if it[2] then cwd=p refresh() return end
local e=(it[1]:match("%.(%w+)$") or ""):lower()
local app=({nfp="gallery",mus="music",dfpwm="music"})[e] or "notepad"
if phone_launch then phone_launch(app,"/"..p) end
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.brown) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
term.setCursorPos(2,1) term.write(" < /"..cwd) btns[#btns+1]={1,1,4,function() if cwd~="" then cwd=fs.getDir(cwd) if cwd==".." then cwd="" end refresh() end end}
term.setBackgroundColor(colors.white)
for k=0,H-3 do
local it=items[top+k]
if it then
term.setBackgroundColor(it[2] and colors.yellow or colors.cyan) term.setCursorPos(2,2+k) term.write("  ")
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(5,2+k) term.write(it[1]:sub(1,W-5))
btns[#btns+1]={1,2+k,W,function() open(it) end}
end
end
end
refresh()
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then for i=#btns,1,-1 do local b=btns[i] if y==b[2] and x>=b[1] and x<b[1]+b[3] then b[4]() break end end
elseif e=="mouse_scroll" then top=math.max(1,math.min(math.max(1,#items),top+a)) end
end
]=====]
DATA["phone/apps/flappy.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local by,vy,pipes,score,alive,started,tm
local best=HS.get("flappy")
local BX=6
local function reset() by,vy,pipes,score,alive,started=H/2,0,{},0,true,false end
local function tick()
if not alive or not started then return end
vy=vy+0.35 by=by+vy
for _,p in ipairs(pipes) do p.x=p.x-1 end
if #pipes==0 or pipes[#pipes].x<W-12 then pipes[#pipes+1]={x=W+1,gap=math.random(4,H-8),scored=false} end
while #pipes>0 and pipes[1].x<-2 do table.remove(pipes,1) end
if by<2 or by>H-1 then alive=false end
for _,p in ipairs(pipes) do
if p.x<=BX and BX<=p.x+1 and (by<p.gap or by>p.gap+5) then alive=false end
if not p.scored and p.x+1<BX then p.scored=true score=score+1 if score>best then best=score HS.set("flappy",best) end end
end
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.cyan) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Flappy "..score.."  Best "..best)
for _,p in ipairs(pipes) do
term.setBackgroundColor(colors.green)
for y=2,H-1 do if y<p.gap or y>p.gap+5 then term.setCursorPos(p.x,y) term.write("  ") end end
end
term.setBackgroundColor(colors.yellow) term.setCursorPos(BX,math.floor(by+0.5)) term.write("  ")
term.setBackgroundColor(colors.brown) term.setCursorPos(1,H) term.write(string.rep(" ",W))
term.setBackgroundColor(colors.cyan) term.setTextColor(colors.white)
if not started then term.setCursorPos(4,H-4) term.write("Tap to start") elseif not alive then term.setCursorPos(3,H-4) term.write("Game over - tap") end
end
reset() tm=os.startTimer(0.1)
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm then tick() tm=os.startTimer(0.1)
elseif e=="mouse_click" or (e=="key" and a==keys.space) then
if not alive then reset() else started=true vy=-1.1 end
end
end
]=====]
DATA["phone/apps/g2048.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local N=4
local W,H=term.getSize()
local b,score,over
local best=HS.get("g2048")
local btns={}
local TC={[0]={colors.gray,colors.gray},[2]={colors.white,colors.black},[4]={colors.yellow,colors.black},[8]={colors.orange,colors.black},
[16]={colors.red,colors.white},[32]={colors.pink,colors.black},[64]={colors.magenta,colors.white},[128]={colors.lime,colors.black},
[256]={colors.green,colors.white},[512]={colors.cyan,colors.black},[1024]={colors.blue,colors.white},[2048]={colors.purple,colors.white}}
local function spawn()
local e={}
for r=1,N do for c=1,N do if b[r][c]==0 then e[#e+1]={r,c} end end end
if #e>0 then local p=e[math.random(#e)] b[p[1]][p[2]]=math.random()<0.9 and 2 or 4 end
end
local function reset() b={} for r=1,N do b[r]={} for c=1,N do b[r][c]=0 end end score,over=0,false spawn() spawn() end
local function slide(line)
local out={}
for j=1,N do if line[j]~=0 then out[#out+1]=line[j] end end
local res,gain,i={},0,1
while i<=#out do
if out[i+1] and out[i]==out[i+1] then res[#res+1]=out[i]*2 gain=gain+out[i]*2 i=i+2 else res[#res+1]=out[i] i=i+1 end
end
while #res<N do res[#res+1]=0 end
return res,gain
end
local function pos(d,k,j) if d==1 then return k,j elseif d==2 then return k,N+1-j elseif d==3 then return j,k end return N+1-j,k end
local function canMove()
for r=1,N do for c=1,N do
if b[r][c]==0 then return true end
if c<N and b[r][c]==b[r][c+1] then return true end
if r<N and b[r][c]==b[r+1][c] then return true end
end end
return false
end
local function move(d)
if over then return end
local moved=false
for k=1,N do
local line={}
for j=1,N do local r,c=pos(d,k,j) line[j]=b[r][c] end
local res,g=slide(line)
score=score+g
for j=1,N do local r,c=pos(d,k,j) if b[r][c]~=res[j] then moved=true b[r][c]=res[j] end end
end
if moved then spawn() end
if not canMove() then over=true end
if score>best then best=score HS.set("g2048",best) end
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("2048  "..score.."  Best "..math.max(best,score)..(over and "  GAME OVER" or ""))
for r=1,N do for c=1,N do
local v=b[r][c]
local col=TC[v] or {colors.black,colors.white}
local x,y=2+(c-1)*6,3+(r-1)*3
term.setBackgroundColor(col[1]) term.setTextColor(col[2])
term.setCursorPos(x,y) term.write("     ") term.setCursorPos(x,y+1) term.write("     ")
if v>0 then local s=tostring(v) term.setCursorPos(x+math.floor((5-#s)/2),y) term.write(s) end
end end
local function bt(x,label,fn) term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(x,16) term.write(string.rep(" ",5)) term.setCursorPos(x,17) term.write(string.rep(" ",5))
term.setCursorPos(x+2,16) term.write(label) btns[#btns+1]={x,16,5,2,fn} end
bt(2,"<",function() move(1) end) bt(8,"^",function() move(3) end) bt(14,"v",function() move(4) end) bt(20,">",function() move(2) end)
end
reset()
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for _,bt in ipairs(btns) do if x>=bt[1] and x<bt[1]+bt[3] and y>=bt[2] and y<bt[2]+bt[4] then bt[5]() break end end
if over and y<15 then reset() end
elseif e=="key" then
if a==keys.left then move(1) elseif a==keys.right then move(2) elseif a==keys.up then move(3) elseif a==keys.down then move(4) end
end
end
]=====]
DATA["phone/apps/gallery.lua"]=[=====[
local W,H=term.getSize()
local files={}
local function scan(dir,depth)
if depth>3 or dir=="rom" then return end
local ok,list=pcall(fs.list,dir)
if not ok then return end
for _,n in ipairs(list) do
local p=fs.combine(dir,n)
if fs.isDir(p) then if p~="rom" then scan(p,depth+1) end
elseif n:lower():match("%.nfp$") then files[#files+1]=p end
end
end
scan("",0)
local view,btns,top=nil,{},1
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.pink) term.setCursorPos(1,1) term.clearLine()
if not view then
term.setCursorPos(2,1) term.write("Gallery ("..#files..")")
term.setBackgroundColor(colors.white)
if #files==0 then term.setTextColor(colors.gray) term.setCursorPos(2,3) term.write("No pictures (.nfp).") end
for k=0,H-3 do
local i=top+k
if files[i] then
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,2+k) term.write(fs.getName(files[i]):sub(1,W-3))
btns[#btns+1]={1,2+k,W,function() view=i end}
end
end
else
term.setCursorPos(1,1) term.write(" < "..fs.getName(files[view]):sub(1,W-12))
btns[#btns+1]={1,1,4,function() view=nil end}
term.setCursorPos(W-6,1) term.write(" < > ")
btns[#btns+1]={W-6,1,3,function() view=math.max(1,view-1) end}
btns[#btns+1]={W-3,1,3,function() view=math.min(#files,view+1) end}
local f=fs.open(files[view],"r")
local y=0
local l=f.readLine()
while l and y<H-2 do
y=y+1
local line=l:sub(1,W):gsub(" ","0")
if #line>0 then term.setCursorPos(1,y+1) term.blit(string.rep(" ",#line),string.rep("0",#line),line) end
l=f.readLine()
end
f.close()
end
end
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then for i=#btns,1,-1 do local b=btns[i] if y==b[2] and x>=b[1] and x<b[1]+b[3] then b[4]() break end end
elseif e=="mouse_scroll" and not view then top=math.max(1,math.min(math.max(1,#files),top+a)) end
end
]=====]
DATA["phone/apps/memory.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local SYM={{"A",colors.red},{"B",colors.blue},{"C",colors.green},{"D",colors.yellow},{"E",colors.magenta},{"F",colors.cyan},{"G",colors.orange},{"H",colors.pink}}
local cards,first,second,lockIt,moves,found,tm
local function reset()
local deck={}
for i=1,8 do deck[#deck+1]=i deck[#deck+1]=i end
for i=#deck,2,-1 do local j=math.random(i) deck[i],deck[j]=deck[j],deck[i] end
cards={} for i=1,16 do cards[i]={s=deck[i],up=false,done=false} end
first,second,moves,found,lockIt=nil,nil,0,0,false
end
local function flip(i)
local cd=cards[i]
if lockIt or cd.up or cd.done then return end
cd.up=true
if not first then first=i
else
second=i moves=moves+1
if cards[first].s==cards[second].s then cards[first].done=true cards[second].done=true found=found+1 first,second=nil,nil
else lockIt=true tm=os.startTimer(0.9) end
end
end
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) if found==8 then HS.set("memory",moves,true) end
term.write("Memory  "..moves.." moves  "..found.."/8"..(found==8 and (" WON best "..HS.get("memory")) or ""))
for i=1,16 do
local r,c=math.floor((i-1)/4),(i-1)%4
local x,y=2+c*6,3+r*3
local cd=cards[i]
local show=cd.up or cd.done
term.setBackgroundColor(show and SYM[cd.s][2] or colors.blue) term.setTextColor(show and colors.black or colors.white)
term.setCursorPos(x,y) term.write("     ") term.setCursorPos(x,y+1) term.write("     ")
term.setCursorPos(x+2,y) term.write(show and SYM[cd.s][1] or "?")
btns[#btns+1]={x,y,5,2,function() flip(i) end}
end
term.setBackgroundColor(colors.gray) term.setTextColor(colors.white) term.setCursorPos(2,16) term.write("  New game  ") btns[#btns+1]={2,16,12,1,reset}
end
reset()
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm and lockIt then cards[first].up=false cards[second].up=false first,second,lockIt=nil,nil,false
elseif e=="mouse_click" then for _,bt in ipairs(btns) do if x>=bt[1] and x<bt[1]+bt[3] and y>=bt[2] and y<bt[2]+(bt[4] or 1) then bt[5]() break end end end
end
]=====]
DATA["phone/apps/messages.lua"]=[=====[
local W,H=term.getSize()
local INBOX,PROTO="/.phone_inbox","webos-sms"
local msgs={}
local function load() msgs={} if fs.exists(INBOX) then local f=fs.open(INBOX,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then msgs=o end end end
local function save() local f=fs.open(INBOX,"w") f.write(textutils.serialize(msgs)) f.close() end
load()
local args={...}
local contacts={}
if fs.exists("/.phone_contacts") then local f=fs.open("/.phone_contacts","r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then contacts=o end end
local function nm(id) for _,c in ipairs(contacts) do if c[2]==id then return c[1] end end return "Computer "..id end
local peer,scroll,btns=tonumber(args[1]),0,{}
local function ask(msg)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read()
end
local function threads()
local seen,list={},{}
for i=#msgs,1,-1 do local m=msgs[i] if not seen[m.peer] then seen[m.peer]=true list[#list+1]={peer=m.peer,last=m} end end
return list
end
local function wrap(s,w)
local out,line={},""
for word in s:gmatch("%S+") do
if #line+#word+1>w and line~="" then out[#out+1]=line line=word else line=(line=="" and word or line.." "..word) end
end
if line~="" then out[#out+1]=line end
return out
end
local function send(to,text)
pcall(rednet.send,to,{t="sms",text=text},PROTO)
msgs[#msgs+1]={peer=to,out=true,text=text,t=os.time()}
save()
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
if not peer then
term.setCursorPos(2,1) term.write("Messages")
term.setCursorPos(W-3,1) term.write(" + ") btns[#btns+1]={W-3,1,3,function()
local id=tonumber(ask("Computer ID:")) if id then peer=id scroll=0 end end}
term.setBackgroundColor(colors.white)
local th=threads()
if #th==0 then term.setTextColor(colors.gray) term.setCursorPos(2,3) term.write("No conversations yet.") end
for i,t in ipairs(th) do
local y=2+(i-1)*3
if y+1<H then
term.setTextColor(colors.black) term.setCursorPos(2,y) term.write(nm(t.peer))
term.setTextColor(colors.gray) term.setCursorPos(2,y+1) term.write(t.last.text:sub(1,W-3))
btns[#btns+1]={1,y,W,function() peer=t.peer scroll=0 end}
btns[#btns].h=2
end
end
else
term.setCursorPos(1,1) term.write(" < "..nm(peer)) btns[#btns+1]={1,1,6,function() peer=nil end}
local lines={}
for _,m in ipairs(msgs) do
if m.peer==peer then for _,l in ipairs(wrap(m.text,W-8)) do lines[#lines+1]={l,m.out} end lines[#lines+1]={"",m.out,true} end
end
local rows=H-3
local first=math.max(1,#lines-rows+1-scroll)
for k=0,rows-1 do
local l=lines[first+k]
if l and not l[3] then
local txt=" "..l[1].." "
term.setBackgroundColor(l[2] and colors.blue or colors.lightGray)
term.setTextColor(l[2] and colors.white or colors.black)
term.setCursorPos(l[2] and (W-#txt) or 1,2+k) term.write(txt)
end
end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
term.setCursorPos(1,H) term.clearLine() term.write(" Tap to type a message...")
btns[#btns+1]={1,H,W,function()
local t=ask("Message:") if t~="" then send(peer,t) end end}
end
end
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for i=#btns,1,-1 do
local b=btns[i]
local hh=b.h or 1
if y>=b[2] and y<b[2]+hh and x>=b[1] and x<b[1]+b[3] then b[4]() break end
end
elseif e=="phone_inbox" then load()
elseif e=="mouse_scroll" then scroll=math.max(0,scroll-a) end
end
]=====]
DATA["phone/apps/mines.lua"]=[=====[
local W,H=term.getSize()
local NX,NY,M=8,10,10
local g,over,flagMode,t0
local ncol={colors.blue,colors.green,colors.red,colors.purple,colors.brown,colors.cyan,colors.black,colors.gray}
local btns={}
local function init()
g={} for i=1,NX*NY do g[i]={m=false,o=false,f=false,n=0} end
local k=0 while k<M do local i=math.random(NX*NY) if not g[i].m then g[i].m=true k=k+1 end end
for i=1,NX*NY do
local c,r,cc=0,math.floor((i-1)/NX),(i-1)%NX
for a=-1,1 do for b=-1,1 do local y,x=r+a,cc+b if (a~=0 or b~=0) and y>=0 and y<NY and x>=0 and x<NX and g[y*NX+x+1].m then c=c+1 end end end
g[i].n=c
end
over,t0=nil,nil
end
local function reveal(i)
local st={i}
while #st>0 do
local j=table.remove(st) local c=g[j]
if not c.o and not c.f then
c.o=true
if c.m then over="lost"
elseif c.n==0 then
local r,cc=math.floor((j-1)/NX),(j-1)%NX
for a=-1,1 do for b=-1,1 do local y,x=r+a,cc+b if y>=0 and y<NY and x>=0 and x<NX then st[#st+1]=y*NX+x+1 end end end
end
end
end
if over=="lost" then for _,c in ipairs(g) do if c.m then c.o=true end end
else local all=true for _,c in ipairs(g) do if not c.o and not c.m then all=false end end if all then over="won" end end
end
local function act(x,y,flag)
if over or x<1 or x>NX or y<1 or y>NY then return end
local c=g[(y-1)*NX+x]
if not t0 then t0=os.clock() end
if flag or flagMode then if not c.o then c.f=not c.f end else reveal((y-1)*NX+x) end
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
term.setCursorPos(2,1) term.write(" New ") btns[#btns+1]={2,1,5,init}
term.setBackgroundColor(flagMode and colors.yellow or colors.cyan) term.setTextColor(colors.black)
term.setCursorPos(8,1) term.write(" Flag ") btns[#btns+1]={8,1,6,function() flagMode=not flagMode end}
local fl=0 for _,c in ipairs(g) do if c.f then fl=fl+1 end end
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(15,1) term.write(M-fl.."  "..(t0 and not over and math.floor(os.clock()-t0) or 0).."s")
for y=1,NY do for x=1,NX do
local c=g[(y-1)*NX+x]
local alt=((x+y)%2==0)
local bg,t,fg=alt and colors.lime or colors.green," ",colors.black
if c.o then bg=alt and colors.white or colors.lightGray if c.m then t="*" fg=colors.red elseif c.n>0 then t=tostring(c.n) fg=ncol[c.n] end
elseif c.f then t="F" fg=colors.red end
term.setBackgroundColor(bg) term.setTextColor(fg) term.setCursorPos(2+(x-1)*3,2+y) term.write(" "..t.." ")
end end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(2,NY+4) term.write(over=="won" and "You win!" or over=="lost" and "Game over" or "Tap a tile")
end
init() local tm=os.startTimer(1)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tm then tm=os.startTimer(1)
elseif e=="mouse_click" then
if c==1 then for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[3] then bt[4]() break end end
else act(math.floor((b-2)/3)+1,c-2,a==2) end
end
end
]=====]
DATA["phone/apps/music.lua"]=[=====[
local args={...}
local W,H=term.getSize()
local function vol()
if fs.exists("/.phone_settings") then local f=fs.open("/.phone_settings","r") local o=textutils.unserialize(f.readAll()) f.close()
if type(o)=="table" then if o.mute then return 0 end return o.vol or 1 end end
return 1
end
local sp=peripheral.find("speaker")
local dfpwm
do local ok,m=pcall(require,"cc.audio.dfpwm") if ok then dfpwm=m end end
local lib={{"Twinkle Twinkle","C4 4 C4 4 G4 4 G4 4 A4 4 A4 4 G4 2 F4 4 F4 4 E4 4 E4 4 D4 4 D4 4 C4 2"},
{"Ode to Joy","E4 4 E4 4 F4 4 G4 4 G4 4 F4 4 E4 4 D4 4 C4 4 C4 4 D4 4 E4 4 E4 3 D4 8 D4 2"}}
local function scan(dir)
if fs.exists(dir) and fs.isDir(dir) then
for _,n in ipairs(fs.list(dir)) do
local p=fs.combine(dir,n) local l=n:lower()
if not fs.isDir(p) then
if l:match("%.dfpwm$") then lib[#lib+1]={n,"",file=p}
elseif l:match("%.mus$") then local f=fs.open(p,"r") lib[#lib+1]={n,f.readAll()} f.close() end
end
end
end
end
scan("/music") scan("/songs")
if args[1] and fs.exists(args[1]) then
local p=args[1]
if p:lower():match("%.dfpwm$") then lib[#lib+1]={fs.getName(p),"",file=p}
else local f=fs.open(p,"r") lib[#lib+1]={fs.getName(p),f.readAll()} f.close() end
end
local sel,notes,idx,tm,playing=#lib>2 and 3 or 1,nil,1,nil,false
local af,pending,dec,asz,aread,aplay=nil,nil,nil,0,0,false
local btns,status={}, ""
local NM={C=0,D=2,E=4,F=5,G=7,A=9,B=11}
local function pitch(n) local l,acc,oct=n:match("^([A-G])([#b]?)(%d)$") if not l then return nil end
return math.max(0,math.min(24,NM[l]+(acc=="#" and 1 or acc=="b" and -1 or 0)+(tonumber(oct)+1)*12-54)) end
local function parse(t) local toks,out={},{} for w in t:gmatch("%S+") do toks[#toks+1]=w end
for i=1,#toks-1,2 do local p=toks[i]=="R" and -1 or pitch(toks[i]) local d=tonumber(toks[i+1]) if p and d and d>0 then out[#out+1]={p=p,d=2/d} end end return out end
local function stopA() if af then af.close() af=nil end pending=nil aplay=false if sp and sp.stop then pcall(sp.stop) end end
local function step()
if not playing then return end
local n=notes[idx] if not n then playing=false return end
if n.p>=0 and sp then sp.playNote("harp",vol(),n.p) end
tm=os.startTimer(n.d) idx=idx+1 if idx>#notes+1 then playing=false end
end
local function feed()
if not af or not sp then return end
while true do
if not pending then local c=af.read(16*1024) if not c then stopA() return end aread=aread+#c pending=dec(c) end
if sp.playAudio(pending,vol()) then pending=nil else return end
end
end
local function play()
sp=sp or peripheral.find("speaker")
playing=false stopA()
if not sp then status="No speaker upgrade" return end
local it=lib[sel]
if it.file then
if not dfpwm then status="DFPWM unsupported" return end
af=fs.open(it.file,"rb") if not af then return end
asz=fs.getSize(it.file) aread=0 dec=dfpwm.make_decoder() aplay=true feed()
else notes=parse(it[2]) idx=1 playing=#notes>0 step() end
status="Playing "..it[1]
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setBackgroundColor(colors.purple) term.setCursorPos(1,1) term.clearLine() term.setCursorPos(2,1) term.write("Music")
term.setBackgroundColor(colors.black)
for i,s in ipairs(lib) do
if i+1<=H-5 then
term.setBackgroundColor(i==sel and colors.purple or colors.black) term.setTextColor(i==sel and colors.white or colors.lightGray)
term.setCursorPos(1,i+1) term.clearLine() term.setCursorPos(2,i+1) term.write(s[1]:sub(1,W-2))
btns[#btns+1]={1,i+1,W,function() sel=i end}
end
end
local frac=0
if aplay and asz>0 then frac=aread/asz elseif playing and notes and #notes>0 then frac=math.min(idx-1,#notes)/#notes end
term.setBackgroundColor(colors.gray) term.setCursorPos(2,H-3) term.write(string.rep(" ",W-2))
term.setBackgroundColor(colors.purple) term.setCursorPos(2,H-3) term.write(string.rep(" ",math.floor((W-2)*math.max(0,math.min(1,frac)))))
local function b(x,l,fn) term.setBackgroundColor(colors.purple) term.setTextColor(colors.white) term.setCursorPos(x,H-1) term.write(" "..l.." ") btns[#btns+1]={x,H-1,#l+2,fn} return x+#l+3 end
local x=b(2,"|<",function() sel=math.max(1,sel-1) play() end)
x=b(x,"Play",play)
x=b(x,"Stop",function() playing=false stopA() status="Stopped" end)
b(x,">|",function() sel=math.min(#lib,sel+1) play() end)
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray) term.setCursorPos(2,H-2) term.write(status:sub(1,W-2))
end
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm then step()
elseif e=="speaker_audio_empty" then feed()
elseif e=="mouse_click" then for i=#btns,1,-1 do local b=btns[i] if y==b[2] and x>=b[1] and x<b[1]+b[3] then b[4]() break end end end
end
]=====]
DATA["phone/apps/pong.lua"]=[=====[
local W,H=term.getSize()
local FH,PH=H-3,4
local py,ay,bx,by,vx,vy,s1,s2,over,tm
local function serve(d) bx=W/2 by=FH/2 vx=0.7*d vy=(math.random()-0.5)*0.6 end
local function reset() py,ay,s1,s2,over=5,5,0,0,false serve(1) end
local function tick()
if over then return end
bx=bx+vx by=by+vy
if by<1 then by=1 vy=-vy elseif by>FH then by=FH vy=-vy end
local target=by-PH/2+0.5
if ay<target then ay=math.min(FH-PH+1,ay+0.45) elseif ay>target then ay=math.max(1,ay-0.45) end
if vx<0 and bx<=3 then
if by>=py-0.5 and by<=py+PH-0.5 then bx=3 vx=math.min(1.3,-vx*1.05) vy=vy+(by-(py+PH/2-0.5))*0.15 elseif bx<1 then s2=s2+1 serve(1) end
elseif vx>0 and bx>=W-2 then
if by>=ay-0.5 and by<=ay+PH-0.5 then bx=W-2 vx=-math.min(1.3,vx*1.05) vy=vy+(by-(ay+PH/2-0.5))*0.15 elseif bx>W then s1=s1+1 serve(-1) end
end
vy=math.max(-1,math.min(1,vy))
if s1>=5 or s2>=5 then over=true end
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Pong  "..s1.." - "..s2..(over and (s1>s2 and "  YOU WIN" or "  YOU LOSE") or ""))
term.setBackgroundColor(colors.gray)
term.setCursorPos(1,2) term.write(string.rep(" ",W)) term.setCursorPos(1,FH+3) term.write(string.rep(" ",W))
term.setBackgroundColor(colors.cyan) for k=0,PH-1 do term.setCursorPos(2,math.floor(py+0.5)+k+2) term.write(" ") end
term.setBackgroundColor(colors.pink) for k=0,PH-1 do term.setCursorPos(W-1,math.floor(ay+0.5)+k+2) term.write(" ") end
term.setBackgroundColor(colors.yellow) term.setCursorPos(math.floor(bx+0.5),math.floor(by+0.5)+2) term.write(" ")
end
reset() tm=os.startTimer(0.08)
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm then tick() tm=os.startTimer(0.08)
elseif e=="mouse_click" or e=="mouse_drag" then
if over and e=="mouse_click" then reset() else py=math.max(1,math.min(FH-PH+1,y-2-math.floor(PH/2))) end
elseif e=="key" then
if a==keys.up then py=math.max(1,py-2) elseif a==keys.down then py=math.min(FH-PH+1,py+2) end
end
end
]=====]
DATA["phone/apps/settings.lua"]=[=====[
local W,H=term.getSize()
local SET="/.phone_settings"
local S={}
if fs.exists(SET) then local f=fs.open(SET,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then S=o end end
local function save() local f=fs.open(SET,"w") f.write(textutils.serialize(S)) f.close() os.queueEvent("phone_settings") end
local scroll=0
local btns={}
local LT=nil
if fs.exists("/lang.lua") then local lok,lr=pcall(dofile,"/lang.lua") if lok and type(lr)=="table" then LT=lr end end
local accents={{0x3E91FF,colors.lightBlue},{0x30B24F,colors.green},{0x7D5BED,colors.purple},{0xFF9500,colors.orange},{0xFF3B30,colors.red},{0x32ADE6,colors.cyan},{0xFF5E9E,colors.pink},{0xFFCC00,colors.yellow},{0x34C759,colors.lime},{0xC239B3,colors.magenta},{0x0A84FF,colors.blue},{0x64D2FF,colors.lightBlue},{0xAC8E68,colors.brown},{0x8E8E93,colors.gray}}
local wps={"Aurora","Sunset","Forest","Midnight","Blossom","Ocean","Dusk","Mint","Candy","Lava","Arctic","Dawn","Jungle","Neon"}
local function hashPat(s,salt)
s=salt..s..salt
local h1,h2=5381,52711
for r=1,40 do
for i=1,#s do
local c=s:byte(i)
h1=(h1*33+c+r)%4294967296
h2=(h2*131+c*7+h1)%4294967296
end
end
local function hex(n)
local o=""
for i=1,8 do local d=n%16 o=("0123456789abcdef"):sub(d+1,d+1)..o n=math.floor(n/16) end
return o
end
return hex(h1)..hex(h2)
end
local function patternSetup()
local cx=math.floor((W+1)/2)
local xs={cx-8,cx,cx+8}
local y0=math.max(6,H-8)
local ys={y0,y0+3,y0+6}
local function pos(i) return xs[(i-1)%3+1],ys[math.floor((i-1)/3)+1] end
local function nodeAt(x,y)
for r=1,3 do for c=1,3 do
if math.abs(x-xs[c])<=3 and math.abs(y-ys[r])<=1 then return (r-1)*3+c end
end end
end
local first,seq,used,msg=nil,{},{},""
local function add(i) if i and not used[i] then used[i]=true seq[#seq+1]=i end end
local function draw()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
term.setCursorPos(2,1) term.write("Set pattern")
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,3) term.write(first and "Draw it again to confirm" or "Connect at least 4 dots")
term.setTextColor(colors.red) term.setCursorPos(2,4) term.write(msg)
for k=2,#seq do
local ax,ay=pos(seq[k-1])
local bx,by=pos(seq[k])
local st=math.max(math.abs(bx-ax),math.abs(by-ay))
for s=0,st do
local x=math.floor(ax+(bx-ax)*s/st+0.5)
local y=math.floor(ay+(by-ay)*s/st+0.5)
term.setBackgroundColor(colors.cyan) term.setCursorPos(x,y) term.write(" ")
end
end
for i=1,9 do
local x,y=pos(i)
term.setCursorPos(x-1,y)
if used[i] then term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.write("(#)")
else term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black) term.write("( )") end
end
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(2,H) term.write(" Cancel ")
term.setCursorPos(11,H) term.write(" Clear ")
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(19,H) term.write(" Done ")
end
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
if y==H then
if x<=9 then return
elseif x>=11 and x<=17 then seq={} used={} msg=""
elseif x>=19 and x<=24 then
if #seq<4 then msg="Connect at least 4 dots"
elseif not first then first=table.concat(seq) seq={} used={} msg=""
elseif first==table.concat(seq) then
local salt=tostring(math.floor((os.epoch and os.epoch("utc")) or (os.clock()*1000)))..math.random(100000,999999)
S.pin=nil S.password=nil
S.patSalt=salt S.patHash=hashPat(first,salt) S.patLen=#first
save() return
else first=nil seq={} used={} msg="Patterns did not match" end
end
else add(nodeAt(x,y)) end
elseif e=="mouse_drag" then add(nodeAt(x,y))
end
end
end
local function ask(msg)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read()
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
local y=2-scroll
local function ok(h) return y>=2 and y+h-1<=H end
local function head(t) if ok(1) then term.setBackgroundColor(colors.white) term.setTextColor(colors.blue) term.setCursorPos(2,y) term.write(t) end y=y+1 end
local function btn(x,label,fn,on)
if ok(1) then
term.setBackgroundColor(on and colors.lightBlue or colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") btns[#btns+1]={x,y,#label+2,fn}
end
return x+#label+3
end
local function toggle(label,key,def)
local on=S[key] if on==nil then on=def end
btn(2,(on and "[x] " or "[ ] ")..label,function() S[key]=not on save() end,on) y=y+1
end
local function step(label,key,def,mn,mx,st)
local v=S[key] or def
if ok(1) then term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(2,y) term.write(label.." "..string.format("%.1f",v)) end
local x=btn(W-9,"-",function() S[key]=math.max(mn,math.floor((v-st)*10+0.5)/10) save() end)
btn(x,"+",function() S[key]=math.min(mx,math.floor((v+st)*10+0.5)/10) save() end)
y=y+1
end
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
term.setCursorPos(2,1) term.write("Settings")
term.setCursorPos(W-6,1) term.write(" ^ v ") btns[#btns+1]={W-6,1,3,function() scroll=math.max(0,scroll-3) end} btns[#btns+1]={W-3,1,3,function() scroll=scroll+3 end}
head("Display")
toggle("Dark mode","dark",true)
step("Brightness","bright",1,0.4,1,0.1)
toggle("Night light","night",false)
head("Status bar")
toggle("Hide status bar","sbHide",false)
toggle("Show clock","sbClock",true)
toggle("Show notifications","sbNotif",true)
toggle("Show Wi-Fi","sbWifi",true)
toggle("Show battery","sbBatt",true)
toggle("Show mode","sbMode",true)
toggle("Show mute icon","sbMute",true)
toggle("Show DND icon","sbDnd",true)
toggle("Show open app name","sbAppName",false)
head("Status bar apps")
if ok(1) then
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,y) term.write("Icons when app is open")
end
y=y+1
if type(S.sbApps)~="table" then S.sbApps={} end
local sbChoices={
{"Messages","messages"},{"Internet","browser"},{"Gallery","gallery"},
{"Files","files"},{"Music","music"},{"Clock","clock"},
{"Contacts","contacts"},{"Calendar","calendar"},{"Settings","settings"}
}
for _,c in ipairs(sbChoices) do
local on=S.sbApps[c[2]] and true or false
local name,id=c[1],c[2]
btn(2,(on and "[x] " or "[ ] ")..name,function()
if S.sbApps[id] then S.sbApps[id]=nil else S.sbApps[id]=true end
save()
end,on)
y=y+1
end
head("Wallpaper")
local x=2
for i,n in ipairs(wps) do
if x+#n+3>W then x=2 y=y+1 end
x=btn(x,n,function() S.wp=i save() end,(S.wp or 1)==i)
end
y=y+1
head("Accent color")
local per=math.max(1,math.floor((W-1)/4))
for i,a in ipairs(accents) do
local col=(i-1)%per
if col==0 and i>1 then y=y+1 end
if ok(1) then
local ax=2+col*4
term.setBackgroundColor(a[2]) term.setTextColor(colors.white) term.setCursorPos(ax,y)
term.write((S.accent or 0x3E91FF)==a[1] and "[*]" or "   ")
btns[#btns+1]={ax,y,3,function() S.accent=a[1] save() end}
end
end
y=y+1
head("Account")
btn(2,"Name: "..((S.name and S.name~="") and S.name or "not set"),function() local n=ask("Your name:") if n~="" then S.name=n:sub(1,20) save() end end)
y=y+1
btn(2,"Show Welcome at next start",function() S.welcomed=nil save() end)
y=y+1
toggle("Classic icons","iconFlat",false)
toggle("Hide app labels","noLabels",false)
btn(2,"Drawer columns: "..(S.drawerCols or 4),function() local c=S.drawerCols or 4 S.drawerCols=(c==4) and 3 or ((c==3) and 2 or 4) save() end)
y=y+1
btn(2,"Lock clock: "..(S.lockClock or "big"),function() local c=S.lockClock or "big" S.lockClock=(c=="big") and "small" or ((c=="small") and "none" or "big") save() end)
y=y+1
head("Themes")
do
local PRE={
{"Classic",{dark=true,accent=0x3E91FF,wp=1}},{"Daylight",{dark=false,accent=0x3E91FF,wp=6}},
{"Sunset",{dark=true,accent=0xFF9500,wp=2}},{"Forest",{dark=true,accent=0x30B24F,wp=3}},
{"Midnight",{dark=true,accent=0x7D5BED,wp=4}},{"Blossom",{dark=false,accent=0xFF5E9E,wp=5}},
{"Lava",{dark=true,accent=0xFF3B30,wp=10}},{"Arctic",{dark=false,accent=0x32ADE6,wp=11}},
{"Jungle",{dark=true,accent=0x34C759,wp=13}},{"Neon",{dark=true,accent=0xC239B3,wp=14}}}
for i=1,#PRE,2 do
local a,b=PRE[i],PRE[i+1]
local x=btn(2,a[1],function() for k,v in pairs(a[2]) do S[k]=v end save() end)
if b then btn(x,b[1],function() for k,v in pairs(b[2]) do S[k]=v end save() end) end
y=y+1
end
end
head("Language")
for _,code in ipairs(LT and LT.order or {"en"}) do
btn(2,(LT and LT.name[code]) or code,function() S.lang=code save() end,(S.lang or "en")==code)
y=y+1
end
head("Quick settings layout")
if ok(1) then
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,y) term.write("Columns: "..tostring(S.qsCols or 3))
end
y=y+1
local function cycle(key,vals,lab)
local cur=S[key]
if cur==nil then cur=vals[1] end
local idx=1
for i,v in ipairs(vals) do if v==cur then idx=i break end end
btn(2,lab.." "..tostring(cur),function()
idx=idx%#vals+1
S[key]=vals[idx]
save()
end,false)
y=y+1
end
cycle("qsCols",{2,3,4},"Columns")
cycle("qsRows",{1,2,3,4},"Rows")
toggle("Compact tiles","qsCompact",false)
toggle("Show brightness","qsBright",true)
toggle("Show notifications","qsNotif",true)
head("Notification panel")
if ok(1) then
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,y) term.write("Quick shortcuts (tap to toggle)")
end
y=y+1
if type(S.shadeTiles)~="table" then
S.shadeTiles={"wifi","sound","dark","night","dnd","lock","mode","apps","settings"}
end
local allTiles={
{"wifi","Wi-Fi"},{"sound","Sound"},{"dark","Dark"},{"night","Night"},
{"dnd","DND"},{"lock","Lock"},{"mode","Mode"},{"apps","Apps"},{"settings","Settings"},
{"messages","Messages"},{"gallery","Gallery"},{"files","Files"},{"music","Music"},
{"clock","Clock"},{"contacts","Contacts"},{"calendar","Calendar"},{"browser","Internet"},{"camera","Camera"},
{"flash","Torch"},{"calc","Calculator"},{"notes","Notes"},{"stopwatch","Stopwatch"},{"weather","Weather"},{"radio","Radio"},
{"about","About"},{"wpnext","Wallpaper"},{"accent","Accent"},{"focus","Focus"}
}
local function hasTile(id)
for _,x in ipairs(S.shadeTiles) do if x==id then return true end end
return false
end
local function toggleTile(id)
if hasTile(id) then
local n={} for _,x in ipairs(S.shadeTiles) do if x~=id then n[#n+1]=x end end
S.shadeTiles=n
else
S.shadeTiles[#S.shadeTiles+1]=id
end
save()
end
for _,c in ipairs(allTiles) do
local on=hasTile(c[1])
btn(2,(on and "[x] " or "[ ] ")..c[2],function() toggleTile(c[1]) end,on)
y=y+1
end
head("Sound")
toggle("Mute","mute",false)
step("Volume","vol",1,0,3,0.5)
head("Network")
toggle("Wi-Fi at startup","net",true)
head("Clock")
toggle("24-hour clock","h24",true)
head("Lock screen")
local px=btn(2,"PIN",function() local p=ask("PIN (digits):") if p:match("^%d+$") then S.pin=p S.password=nil S.patHash=nil S.patSalt=nil S.patLen=nil save() end end)
px=btn(px,"Password",function() term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(1,H) term.clearLine() term.write("New password: ") local p=read("*") if p~="" then S.password=p S.pin=nil S.patHash=nil S.patSalt=nil S.patLen=nil save() end end)
btn(px,"None",function() S.pin=nil S.password=nil S.patHash=nil S.patSalt=nil S.patLen=nil save() end)
y=y+1
btn(2,"Pattern",function() patternSetup() end,S.patHash~=nil)
y=y+1
step("Auto-lock (min, 0=off)","autolock",0,0,30,1)
head("Modes")
local MODES={Normal={dnd=false,mute=false,night=false,bright=1},Sleep={dnd=true,mute=true,night=true,bright=0.5},Work={dnd=false,mute=true,night=false,bright=0.8},Relax={dnd=true,mute=false,night=true,bright=0.7},Driving={dnd=true,mute=false,night=false,bright=1}}
local mx=2
for _,n in ipairs({"Normal","Sleep","Work","Relax","Driving"}) do
if mx+#n+3>W then mx=2 y=y+1 end
mx=btn(mx,n,function() S.mode=n for k,v in pairs(MODES[n]) do S[k]=v end save() end,(S.mode or "Normal")==n)
end
y=y+1
toggle("Bedtime routine (Sleep 22-07)","bedtime",false)
head("Home dock")
toggle("Show Apps button (3 apps)","appsBtn",true)
if ok(1) then
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,y) term.write(S.appsBtn~=false and "3 apps + Apps button" or "4 apps, no Apps button")
end
y=y+1
if ok(1) then
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,y) term.write("Tap a slot to change app")
end
y=y+1
local choices={
{"Messages","messages"},{"Internet","browser"},{"Gallery","gallery"},
{"Settings","settings"},{"Notes","notepad"},{"Calculator","calc"},
{"Clock","clock"},{"Files","files"},{"Calendar","calendar"},
{"Reminders","todo"},{"Music","music"},{"Contacts","contacts"},
{"Snake","snake"},{"2048","g2048"},{"Memory","memory"},
{"Tetris","tetris"},{"Mines","mines"},{"Breakout","breakout"},
{"Flappy","flappy"},{"Pong","pong"},{"TicTacToe","ttt"}
}
if type(S.dock)~="table" then S.dock={"call","messages","browser"} end
local nslots=(S.appsBtn==false) and 4 or 3
while #S.dock<4 do S.dock[#S.dock+1]="settings" end
if #S.dock>4 then local n={} for i=1,4 do n[i]=S.dock[i] end S.dock=n end
local function labelOf(id)
for _,c in ipairs(choices) do if c[2]==id then return c[1] end end
return id
end
for slot=1,nslots do
local id=S.dock[slot] or "settings"
local lab=labelOf(id)
if ok(1) then
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,y) term.write(slot..".")
local s=slot
btn(5,(lab.."            "):sub(1,12),function()
local cur=1
for i,c in ipairs(choices) do if c[2]==(S.dock[s] or "") then cur=i break end end
for step=1,#choices do
cur=cur%#choices+1
local nid=choices[cur][2]
local used=false
for j=1,4 do if j~=s and S.dock[j]==nid then used=true break end end
if not used then S.dock[s]=nid save() break end
end
end,false)
end
y=y+1
end
head("Startup")
toggle("Boot animation","boot",true)
head("About")
if ok(1) then term.setBackgroundColor(colors.white) term.setTextColor(colors.gray) term.setCursorPos(2,y) term.write("WebOS Phone  -  ID "..os.getComputerID()) end
end
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then for i=#btns,1,-1 do local b=btns[i] if y==b[2] and x>=b[1] and x<b[1]+b[3] then b[4]() break end end
elseif e=="mouse_scroll" then scroll=math.max(0,scroll+a*2) end
end
]=====]
DATA["phone/apps/snake.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local GW,GH=math.floor(W/2),H-3
local snake,dir,ndir,apple,score,alive,tm
local best=HS.get("snake")
local function place()
while true do
local x,y=math.random(GW),math.random(GH)
local ok=true
for _,s in ipairs(snake) do if s[1]==x and s[2]==y then ok=false break end end
if ok then apple={x,y} return end
end
end
local function reset() snake={{3,3},{2,3},{1,3}} dir={1,0} ndir=dir score=0 alive=true place() end
local function turn(dx,dy) if not (dx==-dir[1] and dy==-dir[2]) then ndir={dx,dy} end end
local function step()
if not alive then return end
dir=ndir
local h=snake[1]
local nx,ny=h[1]+dir[1],h[2]+dir[2]
if nx<1 or nx>GW or ny<1 or ny>GH then alive=false return end
for i=1,#snake-1 do if snake[i][1]==nx and snake[i][2]==ny then alive=false return end end
table.insert(snake,1,{nx,ny})
if nx==apple[1] and ny==apple[2] then score=score+1 if score>best then best=score HS.set("snake",best) end place() else table.remove(snake) end
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Snake "..score.."  Best "..best)
term.setBackgroundColor(colors.gray)
for y=1,GH do term.setCursorPos(1,y+1) term.write(string.rep(" ",GW*2)) end
term.setBackgroundColor(colors.red) term.setCursorPos((apple[1]-1)*2+1,apple[2]+1) term.write("  ")
for i,s in ipairs(snake) do term.setBackgroundColor(i==1 and colors.green or colors.lime) term.setCursorPos((s[1]-1)*2+1,s[2]+1) term.write("  ") end
if not alive then term.setBackgroundColor(colors.black) term.setTextColor(colors.red) term.setCursorPos(2,H) term.write("Game over - tap to retry") end
end
reset() tm=os.startTimer(0.18)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tm then step() tm=os.startTimer(0.18)
elseif e=="mouse_click" then
if not alive then reset() else
local hd=snake[1]
local dx,dy=math.floor((b-1)/2)+1-hd[1],c-1-hd[2]
if math.abs(dx)>=math.abs(dy) then if dx~=0 then turn(dx>0 and 1 or -1,0) end elseif dy~=0 then turn(0,dy>0 and 1 or -1) end
end
elseif e=="key" then
if a==keys.up then turn(0,-1) elseif a==keys.down then turn(0,1) elseif a==keys.left then turn(-1,0) elseif a==keys.right then turn(1,0) end
end
end
]=====]
DATA["phone/apps/tetris.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local BW,BH=10,14
local W,H=term.getSize()
local SH={{{1,1,1,1}},{{1,1},{1,1}},{{0,1,0},{1,1,1}},{{1,0,0},{1,1,1}},{{0,0,1},{1,1,1}},{{0,1,1},{1,1,0}},{{1,1,0},{0,1,1}}}
local COL={colors.cyan,colors.yellow,colors.purple,colors.blue,colors.orange,colors.green,colors.red}
local board,piece,px,py,score,lines,over,tm
local best=HS.get("tetris")
local btns={}
local function rot(m) local h,w=#m,#m[1] local r={} for y=1,w do r[y]={} for x=1,h do r[y][x]=m[h+1-x][y] end end return r end
local function newP() local i=math.random(#SH) return {m=SH[i],c=COL[i]} end
local function fits(m,x,y)
for r=1,#m do for c=1,#m[r] do
if m[r][c]==1 then
local bx,by=x+c-1,y+r-1
if bx<1 or bx>BW or by>BH then return false end
if by>=1 and board[by][bx]~=0 then return false end
end
end end
return true
end
local function spawn() piece=newP() px=math.floor((BW-#piece.m[1])/2)+1 py=1 if not fits(piece.m,px,py) then over=true if score>best then best=score HS.set("tetris",best) end end end
local function row() local r={} for x=1,BW do r[x]=0 end return r end
local function reset() board={} for y=1,BH do board[y]=row() end score,lines,over=0,0,false spawn() end
local function lock()
for r=1,#piece.m do for c=1,#piece.m[r] do if piece.m[r][c]==1 and py+r-1>=1 then board[py+r-1][px+c-1]=piece.c end end end
local y,cl=BH,0
while y>=1 do
local full=true
for x=1,BW do if board[y][x]==0 then full=false break end end
if full then table.remove(board,y) table.insert(board,1,row()) cl=cl+1 else y=y-1 end
end
score=score+({0,100,300,500,800})[cl+1] lines=lines+cl spawn()
end
local function shift(dx) if not over and fits(piece.m,px+dx,py) then px=px+dx end end
local function down() if over then return end if fits(piece.m,px,py+1) then py=py+1 else lock() end end
local function spin() if over then return end local m=rot(piece.m) if fits(m,px,py) then piece.m=m elseif fits(m,px-1,py) then piece.m=m px=px-1 end end
local function drop() if over then return end while fits(piece.m,px,py+1) do py=py+1 end lock() end
local function cell(x,y,c) term.setBackgroundColor(c) term.setCursorPos(2+(x-1)*2,y+1) term.write("  ") end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write("Tetris "..score.."  Best "..math.max(best,score)..(over and "  GAME OVER" or ""))
term.setBackgroundColor(colors.gray)
for y=1,BH+1 do term.setCursorPos(1,y+1) term.write(" ") term.setCursorPos(2+BW*2,y+1) term.write(" ") end
term.setCursorPos(1,BH+2) term.write(string.rep(" ",BW*2+2))
for y=1,BH do for x=1,BW do if board[y][x]~=0 then cell(x,y,board[y][x]) end end end
if not over then for r=1,#piece.m do for c=1,#piece.m[r] do if piece.m[r][c]==1 and py+r-1>=1 then cell(px+c-1,py+r-1,piece.c) end end end end
local function b(x,l,fn) term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(x,17) term.write(string.rep(" ",6)) term.setCursorPos(x,18) term.write(string.rep(" ",6))
term.setCursorPos(x+1,17) term.write(l) btns[#btns+1]={x,17,6,2,fn} end
b(1,"<",function() shift(-1) end) b(7,"Rot",spin) b(13,">",function() shift(1) end) b(19,"Drop",drop)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
if over then term.setCursorPos(22,3) term.write("tap") end
end
reset() tm=os.startTimer(0.6)
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm then down() tm=os.startTimer(math.max(0.1,0.6-0.05*math.floor(lines/5)))
elseif e=="mouse_click" then
if over and y<16 then reset() end
for _,b in ipairs(btns) do if x>=b[1] and x<b[1]+b[3] and y>=b[2] and y<b[2]+b[4] then b[5]() break end end
elseif e=="key" then
if a==keys.left then shift(-1) elseif a==keys.right then shift(1) elseif a==keys.down then down() elseif a==keys.up then spin() elseif a==keys.space then drop() end
end
end
]=====]
DATA["phone/apps/ttt.lua"]=[=====[
local W,H=term.getSize()
local b,over,btns
local WINS={{1,2,3},{4,5,6},{7,8,9},{1,4,7},{2,5,8},{3,6,9},{1,5,9},{3,5,7}}
local function winner(bd) for _,l in ipairs(WINS) do local a=bd[l[1]] if a~=0 and a==bd[l[2]] and a==bd[l[3]] then return a end end
for i=1,9 do if bd[i]==0 then return nil end end return 0 end
local function minimax(bd,turn)
local w=winner(bd)
if w==1 then return -1 elseif w==2 then return 1 elseif w==0 then return 0 end
local best=turn==2 and -2 or 2
for i=1,9 do if bd[i]==0 then
bd[i]=turn local v=minimax(bd,3-turn) bd[i]=0
if turn==2 then best=math.max(best,v) else best=math.min(best,v) end
end end
return best
end
local function ai()
local bi,bv=nil,-2
for i=1,9 do if b[i]==0 then b[i]=2 local v=minimax(b,1) b[i]=0 if v>bv then bv,bi=v,i end end end
if bi then b[bi]=2 end
end
local function reset() b={0,0,0,0,0,0,0,0,0} over=nil end
local function play(i)
if over or b[i]~=0 then return end
b[i]=1
local w=winner(b)
if not w then ai() w=winner(b) end
if w then over=w end
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.pink) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
term.setCursorPos(2,1) term.write("Tic-Tac-Toe "..(over==1 and "You win!" or over==2 and "Phone wins" or over==0 and "Draw" or ""))
for i=1,9 do
local r,c=math.floor((i-1)/3),(i-1)%3
local x,y=4+c*7,3+r*4
term.setBackgroundColor((r+c)%2==0 and colors.lightGray or colors.white)
for k=0,2 do term.setCursorPos(x,y+k) term.write(string.rep(" ",6)) end
if b[i]~=0 then term.setTextColor(b[i]==1 and colors.red or colors.blue) term.setCursorPos(x+2,y+1) term.write(b[i]==1 and "X" or "O") end
btns[#btns+1]={x,y,6,3,function() play(i) end}
end
term.setBackgroundColor(colors.pink) term.setTextColor(colors.white) term.setCursorPos(2,H-1) term.write("  New game  ")
btns[#btns+1]={2,H-1,12,1,reset}
end
reset()
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then for _,bt in ipairs(btns) do if x>=bt[1] and x<bt[1]+bt[3] and y>=bt[2] and y<bt[2]+bt[4] then bt[5]() break end end end
end
]=====]

DATA["phone/apps/weather.lua"]=[=====[
local W,H=term.getSize()
local function season()
local d=os.day()%120
if d<30 then return "Spring",colors.lime,22
elseif d<60 then return "Summer",colors.yellow,32
elseif d<90 then return "Autumn",colors.orange,18
else return "Winter",colors.lightBlue,8 end
end
local function draw()
W,H=term.getSize()
local sea,col,base=season()
local ok,t=pcall(os.time,"local") if not ok then t=os.time() end
local h=math.floor(t)
local temp=base+(h>10 and h<16 and 3 or -2)+math.floor(math.sin(os.day())*2)
term.setBackgroundColor(colors.black) term.clear()
term.setBackgroundColor(col) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.clearLine() term.setCursorPos(2,1) term.write("Weather")
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(2,4) term.write(string.format("%d C",temp))
term.setTextColor(col) term.setCursorPos(2,6) term.write(sea)
term.setTextColor(colors.lightGray)
term.setCursorPos(2,8) term.write("Day "..os.day())
term.setCursorPos(2,9) term.write(textutils.formatTime(t,true))
term.setCursorPos(2,11) term.write("CraftOS forecast")
end
local tm=os.startTimer(2)
while true do
draw()
local e,a=os.pullEvent()
if e=="timer" and a==tm then tm=os.startTimer(2) end
end
]=====]

DATA["phone/apps/flashlight.lua"]=[=====[
local on=false
local function draw()
local W,H=term.getSize()
term.setBackgroundColor(on and colors.white or colors.black) term.clear()
term.setTextColor(on and colors.black or colors.white)
term.setCursorPos(2,2) term.write("Flashlight")
term.setCursorPos(2,4) term.write(on and "ON - tap to off" or "OFF - tap to on")
term.setCursorPos(2,H) term.write("Tap screen")
end
while true do
draw()
local e=os.pullEvent("mouse_click")
on=not on
end
]=====]

DATA["phone/apps/paint.lua"]=[=====[
local W,H=term.getSize()
local col,pix=colors.red,{}
local function ensure()
for y=1,H-2 do if not pix[y] then pix[y]={} end
for x=1,W do if pix[y][x]==nil then pix[y][x]=colors.white end end
end
end
ensure()
local btns,status={},""
local function save()
if not fs.exists("/photos") then fs.makeDir("/photos") end
local name="/photos/PIC_"..os.day().."_"..math.floor(os.clock()*10)..".nfp"
local f=fs.open(name,"w")
for y=1,H-2 do
local line=""
for x=1,W do
local c=pix[y][x] or colors.white
local i=0 while 2^i<c do i=i+1 end
line=line..("%x"):format(i)
end
f.writeLine(line)
end
f.close() status=fs.getName(name)
end
while true do
W,H=term.getSize() ensure() btns={}
for y=1,H-2 do
local b={}
for x=1,W do local c=pix[y][x] or colors.white local i=0 while 2^i<c do i=i+1 end b[x]=("%x"):format(i) end
term.setCursorPos(1,y) term.blit((" "):rep(W),("0"):rep(W),table.concat(b))
end
term.setBackgroundColor(colors.black) term.setCursorPos(1,H-1) term.clearLine()
for i=0,7 do
local c=2^i
term.setBackgroundColor(c) term.setCursorPos(1+i*2,H-1) term.write(col==c and "[]" or "  ")
local cc=c btns[#btns+1]={1+i*2,H-1,2,function() col=cc end}
end
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(1,H) term.clearLine() term.setCursorPos(2,H) term.write("Save")
btns[#btns+1]={2,H,4,save}
term.setCursorPos(8,H) term.write("Clr")
btns[#btns+1]={8,H,3,function() pix={} ensure() status="" end}
if status~="" then term.setCursorPos(14,H) term.write(status:sub(1,W-14)) end
local e,a,x,y=os.pullEvent()
if e=="mouse_click" or e=="mouse_drag" then
local hit=false
for i=#btns,1,-1 do local b=btns[i] if y==b[2] and x>=b[1] and x<b[1]+b[3] then b[4]() hit=true break end end
if not hit and y>=1 and y<=H-2 and x>=1 and x<=W then
if not pix[y] then pix[y]={} end
pix[y][x]=(a==2) and colors.white or col
end
end
end
]=====]

DATA["phone/apps/radio.lua"]=[=====[
local W,H=term.getSize()
local sp=peripheral.find("speaker")
local stations={
{"Classic","C4 4 E4 4 G4 4 C5 2"},
{"Jazz","A3 8 C4 8 E4 4 G4 4"},
{"Pop","C5 8 C5 8 G4 4 A4 4"},
{"Chill","E4 4 G4 4 B4 2 A4 4"},
{"Rock","E3 8 G3 8 A3 4 E3 4"},
}
local sel,play,notes,idx,tm=1,false,nil,1,nil
local NM={C=0,D=2,E=4,F=5,G=7,A=9,B=11}
local function pitch(n)
local l,o=n:match("^([A-G])(%d)$")
if not l then return -1 end
return math.max(0,math.min(24,NM[l]+(tonumber(o)+1)*12-54))
end
local function parse(s)
local out,toks={},{}
for w in s:gmatch("%S+") do toks[#toks+1]=w end
for i=1,#toks-1,2 do
local p=toks[i]=="R" and -1 or pitch(toks[i])
local d=tonumber(toks[i+1])
if d then out[#out+1]={p=p,d=2/d} end
end
return out
end
local function step()
if not play then return end
local n=notes[idx]
if not n then idx=1 n=notes[idx] end
if n and n.p>=0 and sp then pcall(sp.playNote,"pling",0.8,n.p) end
if n then tm=os.startTimer(n.d) idx=idx+1 end
end
local btns={}
while true do
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.clear()
term.setBackgroundColor(colors.magenta) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.clearLine() term.setCursorPos(2,1) term.write("Radio")
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,2) term.write(sp and "Speaker OK" or "No speaker")
for i,s in ipairs(stations) do
if 2+i<H-1 then
term.setBackgroundColor(i==sel and colors.magenta or colors.black)
term.setTextColor(colors.white)
term.setCursorPos(1,2+i) term.clearLine()
term.setCursorPos(2,2+i) term.write((i==sel and "> " or "  ")..s[1])
local ii=i btns[#btns+1]={1,2+i,W,function() sel=ii end}
end
end
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(2,H) term.write(" Play ")
btns[#btns+1]={2,H,6,function() notes=parse(stations[sel][2]) idx=1 play=#notes>0 if play then step() end end}
term.setBackgroundColor(colors.red) term.setCursorPos(10,H) term.write(" Stop ")
btns[#btns+1]={10,H,6,function() play=false end}
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm then step()
elseif e=="mouse_click" then
for i=#btns,1,-1 do local b=btns[i] if y==b[2] and x>=b[1] and x<b[1]+b[3] then b[4]() break end end
end
end
]=====]

DATA["phone/apps/timer.lua"]=[=====[
local W,H=term.getSize()
local mode="sw"
local running,acc,start,left=false,0,0,60
local btns={}
local function now() return os.clock() end
local function disp()
if mode=="sw" then
local t=acc+(running and (now()-start) or 0)
return string.format("%02d:%02d.%d",math.floor(t/60),math.floor(t)%60,math.floor((t%1)*10))
end
local t=left-(running and (now()-start) or 0)
if t<0 then t=0 running=false end
return string.format("%02d:%02d",math.floor(t/60),math.floor(t)%60)
end
local tm=os.startTimer(0.1)
while true do
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.clear()
term.setBackgroundColor(colors.cyan) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.clearLine() term.setCursorPos(2,1) term.write(mode=="sw" and "Stopwatch" or "Timer")
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
local d=disp()
term.setCursorPos(math.floor((W-#d)/2)+1,4) term.write(d)
local function ab(x,l,fn,bg)
term.setBackgroundColor(bg or colors.blue) term.setTextColor(colors.white)
term.setCursorPos(x,H) term.write(" "..l.." ")
btns[#btns+1]={x,H,#l+2,fn}
return x+#l+3
end
local x=2
x=ab(x,running and "Stop" or "Start",function()
if running then
if mode=="sw" then acc=acc+(now()-start) end
if mode=="tm" then left=math.max(0,left-(now()-start)) end
running=false
else start=now() running=true end
end,colors.green)
x=ab(x,"Reset",function() running=false acc=0 start=0 if mode=="tm" then left=60 end end,colors.red)
x=ab(x,mode=="sw" and "Timer" or "SW",function() mode=(mode=="sw") and "tm" or "sw" running=false acc=0 end,colors.gray)
if mode=="tm" then
ab(x,"+30s",function() left=left+30 end,colors.orange)
end
local e,a,mx,my=os.pullEvent()
if e=="timer" and a==tm then tm=os.startTimer(0.1)
elseif e=="mouse_click" then
for i=#btns,1,-1 do local b=btns[i] if my==b[2] and mx>=b[1] and mx<b[1]+b[3] then b[4]() break end end
end
end
]=====]

DATA["phone/apps/dice.lua"]=[=====[
local W,H=term.getSize()
local n,faces=1,6
local function roll() n=math.random(1,faces) end
roll()
local btns={}
while true do
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.clear()
term.setBackgroundColor(colors.red) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.clearLine() term.setCursorPos(2,1) term.write("Dice")
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(math.floor(W/2),5) term.write(tostring(n))
term.setTextColor(colors.gray) term.setCursorPos(2,7) term.write("d"..faces)
term.setBackgroundColor(colors.red) term.setTextColor(colors.white)
term.setCursorPos(2,H) term.write(" Roll ")
btns[#btns+1]={2,H,6,roll}
term.setBackgroundColor(colors.blue) term.setCursorPos(10,H) term.write(" d6 ")
btns[#btns+1]={10,H,4,function() faces=6 roll() end}
term.setCursorPos(16,H) term.write(" d20 ")
btns[#btns+1]={16,H,5,function() faces=20 roll() end}
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
for i=#btns,1,-1 do local b=btns[i] if y==b[2] and x>=b[1] and x<b[1]+b[3] then b[4]() break end end
end
end
]=====]

DATA["phone/apps/simon.lua"]=[=====[
local W,H=term.getSize()
local cols={colors.red,colors.green,colors.yellow,colors.blue}
local seq,input,phase,lvl,tm={}, {},"watch",1,nil
local function flash(i)
term.setBackgroundColor(cols[i])
local x=2+((i-1)%2)*8
local y=4+math.floor((i-1)/2)*4
for r=0,2 do term.setCursorPos(x,y+r) term.write(string.rep(" ",7)) end
sleep(0.35)
end
local function show()
phase="watch"
for _,i in ipairs(seq) do flash(i) sleep(0.15) end
phase="play" input={}
end
local function nextRound()
seq[#seq+1]=math.random(1,4)
lvl=#seq
show()
end
local function reset() seq={} input={} lvl=0 nextRound() end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.clear()
term.setCursorPos(2,1) term.setTextColor(colors.white) term.write("Simon  L"..lvl.."  "..phase)
for i=1,4 do
local x=2+((i-1)%2)*8
local y=4+math.floor((i-1)/2)*4
term.setBackgroundColor(cols[i])
for r=0,2 do term.setCursorPos(x,y+r) term.write(string.rep(" ",7)) end
end
end
reset()
while true do
draw()
local e,a,x,y=os.pullEvent()
if e=="mouse_click" and phase=="play" then
local hit=nil
for i=1,4 do
local bx=2+((i-1)%2)*8
local by=4+math.floor((i-1)/2)*4
if x>=bx and x<bx+7 and y>=by and y<by+3 then hit=i end
end
if hit then
flash(hit)
input[#input+1]=hit
if input[#input]~=seq[#input] then
phase="lose"
term.setBackgroundColor(colors.black) term.setTextColor(colors.red)
term.setCursorPos(2,H) term.write("Fail - tap")
os.pullEvent("mouse_click")
reset()
elseif #input==#seq then
sleep(0.3) nextRound()
end
end
end
end
]=====]

DATA["phone/apps/puzzle15.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local board,empty,moves
local function shuffle()
board={}
for i=1,16 do board[i]=i%16 end
empty=16
for _=1,200 do
local opts={}
local r=math.floor((empty-1)/4)
local c=(empty-1)%4
if r>0 then opts[#opts+1]=empty-4 end
if r<3 then opts[#opts+1]=empty+4 end
if c>0 then opts[#opts+1]=empty-1 end
if c<3 then opts[#opts+1]=empty+1 end
local t=opts[math.random(#opts)]
board[empty],board[t]=board[t],board[empty]
empty=t
end
moves=0
end
local function won()
for i=1,15 do if board[i]~=i then return false end end
return true
end
local function move(i)
local r1,c1=math.floor((empty-1)/4),(empty-1)%4
local r2,c2=math.floor((i-1)/4),(i-1)%4
if (math.abs(r1-r2)+math.abs(c1-c2))==1 then
board[empty],board[i]=board[i],board[empty]
empty=i moves=moves+1
end
end
shuffle()
while true do
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.clear()
term.setTextColor(colors.white) term.setCursorPos(2,1) if won() then HS.set("puzzle15",moves,true) end
term.write("15-Puzzle "..moves..(won() and (" WIN! best "..HS.get("puzzle15")) or ""))
for i=1,16 do
local r,c=math.floor((i-1)/4),(i-1)%4
local x,y=2+c*5,3+r*3
if board[i]==0 then
term.setBackgroundColor(colors.gray)
for k=0,1 do term.setCursorPos(x,y+k) term.write("    ") end
else
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
for k=0,1 do term.setCursorPos(x,y+k) term.write("    ") end
term.setCursorPos(x+1,y) term.write(tostring(board[i]))
end
end
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(2,H) term.write(" Shuffle ")
local e,a,x,y=os.pullEvent()
if e=="mouse_click" then
if y==H then shuffle()
else
for i=1,16 do
local r,c=math.floor((i-1)/4),(i-1)%4
local bx,by=2+c*5,3+r*3
if x>=bx and x<bx+4 and y>=by and y<by+2 then move(i) break end
end
end
end
end
]=====]

DATA["phone/apps/dodge.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local px,score,alive,objs,tm
local function reset()
px=math.floor(W/2) score=0 alive=true objs={}
end
local function step()
if not alive then return end
if math.random()<0.3 then objs[#objs+1]={x=math.random(1,W),y=2} end
local n={}
for _,o in ipairs(objs) do
o.y=o.y+1
if o.y==H-1 and math.abs(o.x-px)<2 then alive=false HS.set("dodge",score) end
if o.y<H then n[#n+1]=o else score=score+1 end
end
objs=n
end
reset() tm=os.startTimer(0.2)
while true do
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.clear()
term.setTextColor(colors.white) term.setCursorPos(2,1) term.write("Dodge "..score.."  Best "..math.max(HS.get("dodge"),score)..(alive and "" or "  GAME OVER"))
term.setBackgroundColor(colors.red)
for _,o in ipairs(objs) do if o.y>=2 and o.y<H then term.setCursorPos(o.x,o.y) term.write(" ") end end
term.setBackgroundColor(colors.lime) term.setCursorPos(math.max(1,px-1),H-1) term.write("   ")
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm then step() tm=os.startTimer(math.max(0.08,0.2-score*0.002))
elseif e=="mouse_click" then
if not alive then reset() else px=math.max(2,math.min(W-1,x)) end
elseif e=="key" then
if a==keys.left then px=math.max(2,px-1) elseif a==keys.right then px=math.min(W-1,px+1) end
end
end
]=====]

DATA["phone/apps/catch.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local px,score,miss,objs,tm,alive
local function reset() px=math.floor(W/2) score=0 miss=0 alive=true objs={} end
local function step()
if not alive then return end
if math.random()<0.25 then objs[#objs+1]={x=math.random(2,W-1),y=2} end
local n={}
for _,o in ipairs(objs) do
o.y=o.y+1
if o.y>=H-1 then
if math.abs(o.x-px)<=2 then score=score+1 else miss=miss+1 if miss>=5 then alive=false HS.set("catch",score) end end
else n[#n+1]=o end
end
objs=n
end
reset() tm=os.startTimer(0.22)
while true do
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.clear()
term.setTextColor(colors.white) term.setCursorPos(2,1) term.write("Catch "..score.." miss "..miss.."  Best "..math.max(HS.get("catch"),score))
term.setBackgroundColor(colors.yellow)
for _,o in ipairs(objs) do if o.y>1 and o.y<H then term.setCursorPos(o.x,o.y) term.write("*") end end
term.setBackgroundColor(colors.cyan) term.setCursorPos(math.max(1,px-1),H-1) term.write("=== ")
if not alive then term.setBackgroundColor(colors.black) term.setTextColor(colors.red) term.setCursorPos(2,H) term.write("Over - tap") end
local e,a,x,y=os.pullEvent()
if e=="timer" and a==tm then step() tm=os.startTimer(0.22)
elseif e=="mouse_click" then
if not alive then reset() else px=math.max(2,math.min(W-1,x)) end
elseif e=="key" then
if a==keys.left then px=math.max(2,px-1) elseif a==keys.right then px=math.min(W-1,px+1) end
end
end
]=====]

DATA["apps/stopwatch.lua"]=[=====[
local W,H=term.getSize()
local function now() if os.epoch then return os.epoch("utc")/1000 end return os.clock() end
local tab=1
local sw={run=false,t0=0,acc=0,laps={}}
local tm={set=60,left=60,run=false,t0=0,done=false}
local btns={}
local sp=peripheral.find and peripheral.find("speaker")
local function swT() return sw.acc+(sw.run and now()-sw.t0 or 0) end
local function tmT() if tm.run then return math.max(0,tm.left-(now()-tm.t0)) end return tm.left end
local function fmt(t,cs)
t=math.max(0,t)
local m,s=math.floor(t/60),math.floor(t%60)
if cs then return string.format("%02d:%02d.%02d",m,s,math.floor((t*100)%100)) end
return string.format("%02d:%02d",m,s)
end
local function swToggle() if sw.run then sw.acc=swT() sw.run=false else sw.t0=now() sw.run=true end end
local function swLap() if sw.run then sw.laps[#sw.laps+1]=swT() end end
local function swReset() sw.run=false sw.acc=0 sw.laps={} end
local function tmAdd(d) if not tm.run then tm.set=math.max(0,math.min(5999,tm.set+d)) tm.left=tm.set tm.done=false end end
local function tmToggle()
if tm.run then tm.left=tmT() tm.run=false
elseif tm.left>0 then tm.t0=now() tm.run=true tm.done=false end
end
local function tmReset() tm.run=false tm.left=tm.set tm.done=false end
local function setPreset(s) tm.run=false tm.set=s tm.left=s tm.done=false end
local function alarm()
tm.run=false tm.left=0 tm.done=true
local pn=rawget(_G,"phone_notify")
if pn then pcall(pn,"Timer","Time is up!") end
if sp then for i=1,3 do pcall(sp.playNote,"bell",1,18) sleep(0.15) end end
end
local function hot(x,y,w,fn) btns[#btns+1]={x,y,w,fn} end
local function button(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hot(x,y,#label+2,fn)
return x+#label+3
end
local function center(y,s,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(math.max(1,math.floor((W-#s)/2)+1),y) term.write(s)
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
local x=2
x=button(x,1,"Stopwatch",function() tab=1 end,tab==1 and colors.blue or colors.lightGray,tab==1 and colors.white or colors.black)
button(x,1,"Timer",function() tab=2 end,tab==2 and colors.blue or colors.lightGray,tab==2 and colors.white or colors.black)
term.setBackgroundColor(colors.blue)
for r=3,5 do term.setCursorPos(1,r) term.write(string.rep(" ",W)) end
if tab==1 then
center(4,fmt(swT(),true),colors.blue,colors.white)
local bx=math.max(2,math.floor((W-24)/2)+1)
bx=button(bx,7,sw.run and "Stop" or "Start",swToggle,sw.run and colors.red or colors.green,colors.white)
bx=button(bx,7,"Lap",swLap)
button(bx,7,"Reset",swReset)
local y=9
for i=#sw.laps,1,-1 do
if y>H then break end
local d=sw.laps[i]-(sw.laps[i-1] or 0)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,y) term.write(string.format("Lap %-2d %s  +%s",i,fmt(sw.laps[i],true),fmt(d,true)):sub(1,W-2))
y=y+1
end
else
center(4,fmt(math.ceil(tmT())),colors.blue,tm.done and colors.yellow or colors.white)
local bx=math.max(2,math.floor((W-23)/2)+1)
bx=button(bx,7,"-1m",function() tmAdd(-60) end)
bx=button(bx,7,"-5s",function() tmAdd(-5) end)
bx=button(bx,7,"+5s",function() tmAdd(5) end)
button(bx,7,"+1m",function() tmAdd(60) end)
bx=math.max(2,math.floor((W-17)/2)+1)
bx=button(bx,9,tm.run and "Pause" or "Start",tmToggle,tm.run and colors.red or colors.green,colors.white)
button(bx,9,"Reset",tmReset)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,11) term.write("Presets")
bx=2
for _,p in ipairs({{"1m",60},{"5m",300},{"10m",600},{"25m",1500}}) do
bx=button(bx,12,p[1],function() setPreset(p[2]) end)
end
if tm.done then center(14,"Time's up!",colors.white,colors.red) end
end
end
local tick=os.startTimer(0.1)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.1)
if tm.run and tmT()<=0 then alarm() tick=os.startTimer(0.1) end
elseif e=="mouse_click" then
for _,h in ipairs(btns) do
if c==h[2] and b>=h[1] and b<h[1]+h[3] then h[4]() break end
end
elseif e=="key" then
if a==keys.space then if tab==1 then swToggle() else tmToggle() end
elseif a==keys.tab then tab=tab%2+1 end
elseif e=="char" then
local ch=a:lower()
if ch=="l" and tab==1 then swLap()
elseif ch=="r" then if tab==1 then swReset() else tmReset() end end
end
end
]=====]
DATA["apps/sysinfo.lua"]=[=====[
local W,H=term.getSize()
local scroll=0
local function dur(s)
s=math.floor(s)
return string.format("%dh %02dm %02ds",math.floor(s/3600),math.floor(s/60)%60,s%60)
end
local function kb(n) return string.format("%.1f KB",n/1024) end
local function build()
local L={}
local function head(t) L[#L+1]={t} end
local function add(k,v) L[#L+1]={k,tostring(v)} end
head("This computer")
add("Name",os.getComputerLabel() or ("Computer "..os.getComputerID()))
add("ID",os.getComputerID())
add("Type",rawget(_G,"pocket") and "Pocket computer" or (rawget(_G,"turtle") and "Turtle" or (term.isColor() and "Advanced computer" or "Computer")))
add("System",os.version())
add("Screen",W.."x"..H..(term.isColor() and " (color)" or " (mono)"))
add("Uptime",dur(os.clock()))
if os.day then add("World day",os.day()) end
head("WebOS")
add("Edition",rawget(_G,"pocket") and "Phone" or "Desktop")
local ok,apps=pcall(fs.list,"/apps")
add("Desktop apps",ok and #apps or 0)
local ok2,papps=pcall(fs.list,"/phone/apps")
add("Phone apps",ok2 and #papps or 0)
head("Storage")
local free=fs.getFreeSpace("/")
add("Free",type(free)=="number" and free<1e15 and kb(free) or "unknown")
if fs.getCapacity then
local okc,cap=pcall(fs.getCapacity,"/")
if okc and type(cap)=="number" and cap<1e15 then add("Capacity",kb(cap)) end
end
head("Network")
add("HTTP",rawget(_G,"http") and "Enabled" or "Disabled")
local open,total=0,0
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then total=total+1 if rednet.isOpen(n) then open=open+1 end end
end
add("Modems",total.." ("..open.." open)")
head("Peripherals")
local names=peripheral.getNames()
if #names==0 then add("None","") end
for _,n in ipairs(names) do add(n:sub(1,12),peripheral.getType(n)) end
return L
end
local function draw()
W,H=term.getSize()
local L=build()
local view=H-1
scroll=math.max(0,math.min(scroll,math.max(0,#L-view)))
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W))
term.setCursorPos(2,1) term.write("About this computer")
for i=1,view do
local row=L[scroll+i]
if not row then break end
local y=i+1
if not row[2] then
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.blue)
term.setCursorPos(1,y) term.write(string.rep(" ",W))
term.setCursorPos(2,y) term.write(row[1])
else
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,y) term.write(row[1])
term.setTextColor(colors.black)
term.setCursorPos(math.min(15,math.floor(W/2)),y) term.write(row[2]:sub(1,W-math.min(15,math.floor(W/2))))
end
end
end
local tick=os.startTimer(1)
while true do
draw()
local e,a=os.pullEvent()
if e=="timer" and a==tick then tick=os.startTimer(1)
elseif e=="mouse_scroll" then scroll=scroll+a
elseif e=="key" then
if a==keys.up then scroll=scroll-1 elseif a==keys.down then scroll=scroll+1
elseif a==keys.pageUp then scroll=scroll-5 elseif a==keys.pageDown then scroll=scroll+5 end
end
end
]=====]
DATA["apps/wordle.lua"]=[=====[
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
]=====]
DATA["apps/lightsout.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local N=5
local grid,moves,won
local cxp,cyp=1,1
local cells={}
local function press(x,y)
for _,d in ipairs({{0,0},{1,0},{-1,0},{0,1},{0,-1}}) do
local a,b=x+d[1],y+d[2]
if a>=1 and a<=N and b>=1 and b<=N then grid[b][a]=not grid[b][a] end
end
end
local function solved()
for y=1,N do for x=1,N do if grid[y][x] then return false end end end
return true
end
local function new()
grid={}
for y=1,N do grid[y]={} for x=1,N do grid[y][x]=false end end
for _=1,N*N+3 do press(math.random(N),math.random(N)) end
if solved() then press(math.random(N),math.random(N)) end
moves,won=0,false
cxp,cyp=1,1
end
local function play(x,y)
if won then return end
press(x,y) moves=moves+1
if solved() then won=true HS.set("lightsout"..N,moves,true) end
end
local btns={}
local function button(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") btns[#btns+1]={x,y,#label+2,fn}
return x+#label+3
end
local function draw()
W,H=term.getSize() btns={} cells={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Lights Out   Moves: "..moves)
local cw=math.max(3,math.min(6,math.floor((W-2)/N)))
local ch=(H>=N*2+6) and 2 or 1
local x0=math.floor((W-cw*N)/2)+1
local y0=3
for y=1,N do
for x=1,N do
local on=grid[y][x]
local px,py=x0+(x-1)*cw,y0+(y-1)*ch
term.setBackgroundColor(on and colors.yellow or colors.gray)
term.setTextColor(on and colors.black or colors.white)
for r=0,ch-1 do
term.setCursorPos(px,py+r)
local s=string.rep(" ",cw-1)
if r==0 and x==cxp and y==cyp then s="o"..string.rep(" ",cw-2) end
term.write(s)
end
term.setBackgroundColor(colors.white) term.write(" ")
cells[#cells+1]={px,py,cw-1,ch,x,y}
end
end
local by=y0+N*ch+1
local bx=button(math.max(2,math.floor((W-20)/2)+1),by,"New",new)
button(bx,by,N.."x"..N,function() N=(N>=7) and 3 or N+1 if N*3>W-2 then N=3 end new() end)
local m=won and ("Solved in "..moves.." moves! (best "..HS.get("lightsout"..N)..")") or "Turn every light off"
term.setBackgroundColor(colors.white) term.setTextColor(won and colors.green or colors.gray)
term.setCursorPos(math.max(1,math.floor((W-#m)/2)+1),by+2) term.write(m:sub(1,W))
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
new()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local hit=false
for _,h in ipairs(btns) do
if c==h[2] and b>=h[1] and b<h[1]+h[3] then h[4]() hit=true break end
end
if not hit then
for _,k in ipairs(cells) do
if b>=k[1] and b<k[1]+k[3] and c>=k[2] and c<k[2]+k[4] then cxp,cyp=k[5],k[6] play(k[5],k[6]) break end
end
end
elseif e=="key" then
if a==keys.left then cxp=math.max(1,cxp-1) elseif a==keys.right then cxp=math.min(N,cxp+1)
elseif a==keys.up then cyp=math.max(1,cyp-1) elseif a==keys.down then cyp=math.min(N,cyp+1)
elseif a==keys.space or a==keys.enter then play(cxp,cyp) end
elseif e=="char" and a:lower()=="n" then new()
end
end
]=====]
DATA["apps/hangman.lua"]=[=====[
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
]=====]
DATA["apps/welcome.lua"]=[=====[
local SET="/.webos_settings"
local settings={}
if fs.exists(SET) then
local f=fs.open(SET,"r") local o=textutils.unserialize(f.readAll()) f.close()
if type(o)=="table" then settings=o end
end
local function save() local f=fs.open(SET,"w") f.write(textutils.serialize(settings)) f.close() end
local LT=nil
if fs.exists("/lang.lua") then local lok,lr=pcall(dofile,"/lang.lua") if lok and type(lr)=="table" then LT=lr end end
local function tr(s) local d=LT and LT[settings.lang or "en"] return (d and d[s]) or s end
local isColor=term.isColor()
local W,H=term.getSize()
local accents={{tr("Blue"),0x0067C0,colors.lightBlue},{tr("Green"),0x107C10,colors.green},{tr("Purple"),0x744DA9,colors.purple},
{tr("Orange"),0xF7630C,colors.orange},{tr("Red"),0xC42B1C,colors.red},{tr("Teal"),0x00B7C3,colors.cyan},
{tr("Pink"),0xE3008C,colors.pink},{tr("Brown"),0x8E562E,colors.brown}}
local walls={{tr("Accent"),colors.blue},{tr("Purple"),colors.purple},{tr("Green"),colors.green},{tr("Black"),colors.black},
{tr("Gray"),colors.gray},{tr("Teal"),colors.cyan},{tr("Red"),colors.red},{tr("Brown"),colors.brown}}
local BASE={[colors.white]=0xFFFFFF,[colors.orange]=0xF7630C,[colors.magenta]=0xC239B3,[colors.lightBlue]=0xBFE0FA,
[colors.yellow]=0xFCE100,[colors.lime]=0x6CCB5F,[colors.pink]=0xFF8CC6,[colors.gray]=0x5C5C5C,
[colors.lightGray]=0xE9E9E9,[colors.cyan]=0x00B7C3,[colors.purple]=0x744DA9,[colors.blue]=0x0067C0,
[colors.brown]=0x8E562E,[colors.green]=0x107C10,[colors.red]=0xC42B1C,[colors.black]=0x1B1B1B}
local dark=settings.theme=="dark"
local name=settings.userName or ""
local step=1
local STEPS={"lang","hello","name","look","extras","tour","done"}
local hits={}
local greet,gi={"Hello","Hola","Bonjour","Ciao","Hallo","Ola","Salam"},1
local extraSel=1
local extras={{tr("24-hour clock"),"h24",true},{tr("Show seconds in the clock"),"secs",false},
{tr("Show desktop icons"),"icons",true},{tr("Show the WebOS logo on the desktop"),"logo",true},
{tr("Show the lock screen at startup"),"lockBoot",true}}
local function pal(on)
if not isColor or not term.setPaletteColor then return end
for c,v in pairs(BASE) do
if on then
local val=v
if c==colors.blue then val=settings.accent or v end
if dark then
if c==colors.black then val=0x11151C elseif c==colors.gray then val=0x232834
elseif c==colors.lightGray then val=0xA9B1BD elseif c==colors.lightBlue then val=0x1E3A5F end
end
pcall(term.setPaletteColor,c,val)
else pcall(term.setPaletteColor,c,term.nativePaletteColor(c)) end
end
end
local function theme()
if dark then return colors.black,colors.white,colors.gray,colors.lightGray end
return colors.white,colors.black,colors.lightGray,colors.gray
end
local function at(x,y,s,bg,fg) term.setBackgroundColor(bg) term.setTextColor(fg) term.setCursorPos(x,y) term.write(s) end
local function fill(x,y,w,h,bg)
term.setBackgroundColor(bg)
local s=string.rep(" ",math.max(0,w))
for i=0,h-1 do term.setCursorPos(x,y+i) term.write(s) end
end
local function center(y,s,bg,fg) at(math.max(1,math.floor((W-#s)/2)+1),y,s,bg,fg) end
local function hit(x,y,w,h,id) hits[#hits+1]={x,y,x+w-1,y+h-1,id} end
local function logo(x,y,c) fill(x,y,4,2,c) fill(x+5,y,4,2,c) fill(x,y+3,4,2,c) fill(x+5,y+3,4,2,c) end
local function toggleOn(k,def) local v=settings[k] if v==nil then return def end return v end
local function frame(title,sub)
W,H=term.getSize() hits={}
local bg,fg,card,subc=theme()
fill(1,1,W,H,bg)
local dots=""
for i=1,#STEPS do dots=dots..(i==step and "o " or ". ") end
center(1,dots:sub(1,-2),bg,subc)
if step<#STEPS then local sk=" "..tr("Skip").." " at(W-#sk+1,1,sk,card,fg) hit(W-#sk+1,1,#sk,1,"skip") end
if title then center(3,title,bg,colors.blue) end
if sub then center(4,sub,bg,subc) end
end
local function nav(label)
local _,fg,card=theme()
local y=H-1
local nl=" "..label.." "
at(W-#nl-2,y,nl,colors.blue,colors.white) hit(W-#nl-2,y,#nl,1,"next")
if step>1 then local bk=" "..tr("Back").." " at(3,y,bk,card,fg) hit(3,y,#bk,1,"back") end
end
local function pLang()
frame("Language / Idioma","")
local bg,fg,card,subc=theme()
local order=LT and LT.order or {"en"}
local fw=24
local x=math.floor((W-fw)/2)+1
for i,code in ipairs(order) do
local y=5+(i-1)*2
local sel=(settings.lang or "en")==code
local nm=(LT and LT.name[code]) or code
at(x,y,(" "..(sel and "[*] " or "[ ] ")..nm..string.rep(" ",fw)):sub(1,fw),sel and colors.blue or card,sel and colors.white or fg)
hit(x,y,fw,1,"lang"..code)
end
nav(tr("Next"))
end
local function pHello()
frame()
local bg,fg,card,subc=theme()
logo(math.floor((W-9)/2)+1,3,colors.blue)
center(9,greet[gi],bg,colors.blue)
center(11,tr("Welcome to WebOS 11"),bg,fg)
center(12,tr("Let's get you set up. It only takes a minute."),bg,subc)
nav(tr("Get started"))
end
local function pName()
frame(tr("What should we call you?"),tr("Used for greetings. Change it later in Settings."))
local bg,fg,card,subc=theme()
local fw=math.min(30,W-8)
local x=math.floor((W-fw)/2)+1
at(x,7,tr("Your name"),bg,subc)
at(x,8,(" "..name.."_"..string.rep(" ",fw)):sub(1,fw),card,fg)
hit(x,8,fw,1,"field")
nav(tr("Next"))
end
local function pLook()
frame(tr("Choose your look"),tr("Changes apply right away."))
local bg,fg,card,subc=theme()
local x=math.max(2,math.floor((W-31)/2)+1)
at(x,6,tr("Theme"),bg,subc)
for i,t in ipairs({{tr("Light"),false},{tr("Dark"),true}}) do
local sel=(dark==t[2])
local cx=x+(i-1)*16
fill(cx,7,15,2,sel and colors.blue or card)
at(cx+2,7,(sel and "[*] " or "[ ] ")..t[1],sel and colors.blue or card,sel and colors.white or fg)
hit(cx,7,15,2,"theme"..(t[2] and "d" or "l"))
end
at(x,10,tr("Accent color"),bg,subc)
for i,a in ipairs(accents) do
local sel=(settings.accent or 0x0067C0)==a[2]
at(x+(i-1)*4,11,sel and "[*]" or "   ",a[3],sel and colors.white or a[3])
hit(x+(i-1)*4,11,3,1,"acc"..i)
end
at(x,13,tr("Wallpaper color"),bg,subc)
for i,w in ipairs(walls) do
local sel=(settings.wall or colors.blue)==w[2]
at(x+(i-1)*4,14,sel and "[*]" or "   ",w[2],colors.white)
hit(x+(i-1)*4,14,3,1,"wall"..i)
end
nav(tr("Next"))
end
local function pExtras()
frame(tr("Make it yours"),tr("Pick what you like. All of this is in Settings later."))
local bg,fg,card,subc=theme()
local x=math.max(2,math.floor((W-40)/2)+1)
for i,e in ipairs(extras) do
local on=toggleOn(e[2],e[3])
local y=6+(i-1)*2
local sel=(i==extraSel)
at(x,y,(" "..(on and "[x] " or "[ ] ")..e[1]..string.rep(" ",40)):sub(1,40),sel and card or bg,fg)
hit(x,y,40,1,"ex"..i)
end
nav(tr("Next"))
end
local function pTour()
frame(tr("Quick tour"),tr("Five things worth knowing."))
local bg,fg,card,subc=theme()
local tips={{tr("Start menu"),tr("Click Start in the taskbar to open all apps.")},
{tr("Quick settings"),tr("Click the clock: dark mode, wallpaper, volume.")},
{tr("Windows"),tr("Drag the title bar. Buttons: minimize, max, close.")},
{tr("Lock"),tr("Press Ctrl+L to lock the screen.")},
{tr("Make it yours"),tr("Settings > Personalize, Shortcuts, Account.")}}
local x=math.max(2,math.floor((W-48)/2)+1)
for i,t in ipairs(tips) do
local y=6+(i-1)*2
at(x,y,"> "..t[1],bg,colors.blue)
at(x+2+#t[1]+2,y,t[2]:sub(1,W-x-#t[1]-5),bg,subc)
end
nav(tr("Next"))
end
local function pDone()
frame()
local bg,fg,card,subc=theme()
logo(math.floor((W-9)/2)+1,3,colors.blue)
local n=(name~="") and name or tr("there")
center(9,tr("All set, ")..n.."!",bg,colors.blue)
center(11,tr("WebOS 11 is ready to use."),bg,fg)
center(12,tr("Enjoy your new desktop."),bg,subc)
nav(tr("Go to desktop"))
end
local pages={lang=pLang,hello=pHello,name=pName,look=pLook,extras=pExtras,tour=pTour,done=pDone}
local function finish()
settings.welcomed=true
if name~="" then settings.userName=name end
save()
pal(false)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear() term.setCursorPos(1,1)
end
local function go(d)
step=step+d
if step<1 then step=1 end
if step>#STEPS then finish() return true end
end
local function onHit(id)
if id=="next" then return go(1)
elseif id=="back" then return go(-1)
elseif id=="skip" then finish() return true
elseif id:sub(1,4)=="lang" then settings.lang=id:sub(5) save()
elseif id=="themel" then dark=false settings.theme="light" save() pal(true)
elseif id=="themed" then dark=true settings.theme="dark" save() pal(true)
elseif id:sub(1,3)=="acc" then settings.accent=accents[tonumber(id:sub(4))][2] save() pal(true)
elseif id:sub(1,4)=="wall" then settings.wall=walls[tonumber(id:sub(5))][2] save()
elseif id:sub(1,2)=="ex" then
local i=tonumber(id:sub(3)) extraSel=i
local e=extras[i] settings[e[2]]=not toggleOn(e[2],e[3]) save()
end
end
local ok,err=pcall(function()
pal(true)
local tm=os.startTimer(1.2)
while true do
pages[STEPS[step]]()
local e,a,b,c=os.pullEvent()
local stop=false
if e=="timer" and a==tm then gi=gi%#greet+1 tm=os.startTimer(1.2)
elseif e=="mouse_click" then
for _,h in ipairs(hits) do
if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then stop=onHit(h[5]) break end
end
elseif e=="char" and STEPS[step]=="name" then
if #name<20 then name=name..a end
elseif e=="key" then
local st=STEPS[step]
if a==keys.enter then stop=go(1)
elseif a==keys.backspace and st=="name" then name=name:sub(1,-2)
elseif a==keys.escape or a==1 then if step>1 then go(-1) end
elseif st=="extras" and a==keys.up then extraSel=math.max(1,extraSel-1)
elseif st=="extras" and a==keys.down then extraSel=math.min(#extras,extraSel+1)
elseif st=="extras" and a==keys.space then onHit("ex"..extraSel) end
end
if stop then return end
end
end)
if not ok then pal(false) error(err,0) end
]=====]
DATA["phone/welcome.lua"]=[=====[
local SET="/.phone_settings"
local S={}
if fs.exists(SET) then
local f=fs.open(SET,"r") local o=textutils.unserialize(f.readAll()) f.close()
if type(o)=="table" then S=o end
end
local function save() local f=fs.open(SET,"w") f.write(textutils.serialize(S)) f.close() end
local LT=nil
if fs.exists("/lang.lua") then local lok,lr=pcall(dofile,"/lang.lua") if lok and type(lr)=="table" then LT=lr end end
local function tr(s) local d=LT and LT[S.lang or "en"] return (d and d[s]) or s end
local isColor=term.isColor()
local W,H=term.getSize()
local accents={{0x3E91FF,colors.lightBlue},{0x30B24F,colors.green},{0x7D5BED,colors.purple},{0xFF9500,colors.orange},
{0xFF3B30,colors.red},{0x32ADE6,colors.cyan},{0xFF5E9E,colors.pink},{0xFFCC00,colors.yellow},
{0x34C759,colors.lime},{0xC239B3,colors.magenta}}
local WP={{"Aurora",{colors.purple,colors.blue,colors.cyan}},{"Sunset",{colors.magenta,colors.red,colors.orange}},
{"Forest",{colors.green,colors.lime,colors.cyan}},{"Midnight",{colors.black,colors.gray,colors.blue}},
{"Blossom",{colors.purple,colors.magenta,colors.pink}},{"Ocean",{colors.blue,colors.cyan,colors.lightBlue}},
{"Dusk",{colors.purple,colors.magenta,colors.orange}},{"Mint",{colors.green,colors.cyan,colors.lime}}}
local BASE={[colors.white]=0xFFFFFF,[colors.orange]=0xFF9500,[colors.magenta]=0xC239B3,[colors.lightBlue]=0xD6E8FF,
[colors.yellow]=0xFFCC00,[colors.lime]=0x34C759,[colors.pink]=0xFF5E9E,[colors.gray]=0x636366,
[colors.lightGray]=0xF2F2F7,[colors.cyan]=0x32ADE6,[colors.purple]=0x7D5BED,[colors.blue]=0x3E91FF,
[colors.brown]=0x8E562E,[colors.green]=0x30B24F,[colors.red]=0xFF3B30,[colors.black]=0x1C1C1E}
local dark=S.dark~=false
local name=S.name or ""
local step=1
local STEPS={"lang","hello","name","theme","accent","wall","tips","done"}
local hits={}
local greet,gi={"Hello","Hola","Bonjour","Ciao","Hallo","Ola","Salam"},1
local function pal(on)
if not isColor or not term.setPaletteColor then return end
for c,v in pairs(BASE) do
if on then
local val=v
if c==colors.blue then val=S.accent or v end
if dark then
if c==colors.black then val=0x000000 elseif c==colors.gray then val=0x1C1C1E
elseif c==colors.lightGray then val=0x8E8E93 elseif c==colors.lightBlue then val=0x14304F end
end
pcall(term.setPaletteColor,c,val)
else pcall(term.setPaletteColor,c,term.nativePaletteColor(c)) end
end
end
local function theme()
if dark then return colors.black,colors.white,colors.gray,colors.lightGray end
return colors.white,colors.black,colors.lightGray,colors.gray
end
local function at(x,y,s,bg,fg) term.setBackgroundColor(bg) term.setTextColor(fg) term.setCursorPos(x,y) term.write(s) end
local function fill(x,y,w,h,bg)
term.setBackgroundColor(bg)
local s=string.rep(" ",math.max(0,w))
for i=0,h-1 do term.setCursorPos(x,y+i) term.write(s) end
end
local function center(y,s,bg,fg) at(math.max(1,math.floor((W-#s)/2)+1),y,s,bg,fg) end
local function hit(x,y,w,h,id) hits[#hits+1]={x,y,x+w-1,y+h-1,id} end
local function wrap(s,n)
local out,line={},""
for w in s:gmatch("%S+") do
if line~="" and #line+1+#w>n then out[#out+1]=line line=w else line=(line=="" and w or line.." "..w) end
end
if line~="" then out[#out+1]=line end
return out
end
local function frame(title,sub)
W,H=term.getSize() hits={}
local bg,fg,card,subc=theme()
fill(1,1,W,H,bg)
if step>1 then at(1,1," < ",bg,fg) hit(1,1,3,1,"back") end
local dots=""
for i=1,#STEPS do dots=dots..(i==step and "o" or ".") end
center(1,dots,bg,subc)
if step<#STEPS then local sk=tr("Skip") at(W-#sk,1,sk,bg,subc) hit(W-#sk-1,1,#sk+2,1,"skip") end
if title then at(2,3,title:sub(1,W-2),bg,fg) end
if sub then
for i,l in ipairs(wrap(sub,W-2)) do if i<=2 then at(2,3+i,l,bg,subc) end end
end
end
local function bigButton(label)
local y=H-3
fill(2,y,W-2,3,colors.blue)
center(y+1,label,colors.blue,colors.white)
hit(2,y,W-2,3,"next")
end
local function banner(y,h,idx)
local b=WP[idx][2]
for r=0,h-1 do
fill(1,y+r,W,1,b[math.min(#b,math.floor(r*#b/h)+1)])
end
end
local function pLang()
frame(tr("Language"),"Idioma")
local bg,fg,card,subc=theme()
local order=LT and LT.order or {"en"}
for i,code in ipairs(order) do
local y=6+(i-1)*2
local sel=(S.lang or "en")==code
local nm=(LT and LT.name[code]) or code
fill(2,y,W-2,1,sel and colors.blue or card)
at(3,y,((sel and "[*] " or "[ ] ")..nm):sub(1,W-4),sel and colors.blue or card,sel and colors.white or fg)
hit(2,y,W-2,1,"lang"..code)
end
bigButton(tr("Next"))
end
local function pHello()
frame()
local bg,fg,card,subc=theme()
banner(2,7,S.wp or 1)
center(10,greet[gi],bg,colors.blue)
center(12,tr("Welcome to"),bg,fg)
center(13,"WebOS Phone",bg,fg)
center(15,tr("Let's set things up."),bg,subc)
bigButton(tr("Start"))
end
local function pName()
frame(tr("Your name"),tr("We will use it to say hi on the lock screen."))
local bg,fg,card,subc=theme()
fill(2,7,W-2,3,card)
at(3,8,(name.."_"):sub(-(W-4)),card,fg)
hit(2,7,W-2,3,"field")
at(2,11,tr("Tap the box to type"),bg,subc)
bigButton(tr("Next"))
end
local function pTheme()
frame(tr("Theme"),tr("Pick light or dark."))
local opts={{tr("Dark"),true,colors.black,colors.white},{tr("Light"),false,colors.white,colors.black}}
for i,o in ipairs(opts) do
local y=6+(i-1)*5
local sel=(dark==o[2])
fill(2,y,W-2,4,sel and colors.blue or colors.gray)
fill(3,y+1,W-4,2,o[3])
at(4,y+1,o[1],o[3],o[4])
at(4,y+2,sel and tr("Selected") or tr("Tap to use"),o[3],colors.lightGray==o[3] and colors.black or (o[2] and colors.lightGray or colors.gray))
hit(2,y,W-2,4,o[2] and "dark" or "light")
end
bigButton(tr("Next"))
end
local function pAccent()
frame(tr("Accent color"),tr("Buttons and highlights use it."))
local per=math.max(2,math.floor((W-1)/6))
for i,a in ipairs(accents) do
local col,row=(i-1)%per,math.floor((i-1)/per)
local x,y=2+col*6,7+row*3
local sel=(S.accent or 0x3E91FF)==a[1]
fill(x,y,5,2,a[2])
if sel then at(x+1,y,"[*]",a[2],colors.white) end
hit(x,y,5,2,"acc"..i)
end
bigButton(tr("Next"))
end
local function pWall()
frame(tr("Wallpaper"),tr("Choose a background."))
local bg,fg,card,subc=theme()
local per=math.max(2,math.floor((W-1)/6))
for i,w in ipairs(WP) do
local col,row=(i-1)%per,math.floor((i-1)/per)
local x,y=2+col*6,6+row*5
local sel=(S.wp or 1)==i
local b=w[2]
for r=0,2 do fill(x,y+r,5,1,b[r+1]) end
if sel then at(x+1,y+1,"[*]",b[2],colors.white) end
at(x,y+3,w[1]:sub(1,5),bg,sel and fg or subc)
hit(x,y,5,4,"wp"..i)
end
bigButton(tr("Next"))
end
local function pTips()
frame(tr("Good to know"),"")
local bg,fg,card,subc=theme()
local tips={{tr("Quick panel"),tr("Tap the top bar.")},{tr("Navigation"),tr("(O) Home, < Back, III Recents.")},
{tr("All apps"),tr("Tap # (Apps) on the Home screen.")},{tr("Make it yours"),tr("Settings: wallpaper, accent, tiles.")}}
local y=5
for _,t in ipairs(tips) do
at(2,y,t[1],bg,colors.blue)
for i,l in ipairs(wrap(t[2],W-2)) do at(2,y+i,l,bg,subc) end
y=y+3
end
bigButton(tr("Next"))
end
local function pDone()
frame()
local bg,fg,card,subc=theme()
banner(2,7,S.wp or 1)
center(10,tr("All set"),bg,colors.blue)
center(12,(name~="") and (tr("Hi,").." "..name.."!") or tr("Enjoy!"),bg,fg)
center(14,tr("WebOS Phone is ready."),bg,subc)
bigButton(tr("Finish"))
end
local pages={lang=pLang,hello=pHello,name=pName,theme=pTheme,accent=pAccent,wall=pWall,tips=pTips,done=pDone}
local function finish()
S.welcomed=true
if name~="" then S.name=name end
save()
pal(false)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear() term.setCursorPos(1,1)
end
local function go(d)
step=step+d
if step<1 then step=1 end
if step>#STEPS then finish() return true end
end
local function ask()
local bg,fg,card=theme()
fill(1,H-6,W,1,bg)
at(2,H-6,"Name: ",bg,fg)
term.setCursorPos(8,H-6) term.setBackgroundColor(bg) term.setTextColor(fg)
local r=read()
if r and r~="" then name=r:sub(1,20) end
end
local function onHit(id)
if id=="next" then return go(1)
elseif id=="back" then return go(-1)
elseif id=="skip" then finish() return true
elseif id:sub(1,4)=="lang" then S.lang=id:sub(5) save()
elseif id=="field" then ask()
elseif id=="dark" then dark=true S.dark=true save() pal(true)
elseif id=="light" then dark=false S.dark=false save() pal(true)
elseif id:sub(1,3)=="acc" then S.accent=accents[tonumber(id:sub(4))][1] save() pal(true)
elseif id:sub(1,2)=="wp" then S.wp=tonumber(id:sub(3)) save() end
end
local ok,err=pcall(function()
pal(true)
local tm=os.startTimer(1.2)
while true do
pages[STEPS[step]]()
local e,a,b,c=os.pullEvent()
local stop=false
if e=="timer" and a==tm then gi=gi%#greet+1 tm=os.startTimer(1.2)
elseif e=="mouse_click" then
for _,h in ipairs(hits) do
if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then stop=onHit(h[5]) break end
end
elseif e=="char" and STEPS[step]=="name" then
if #name<20 then name=name..a end
elseif e=="key" then
if a==keys.enter then stop=go(1)
elseif a==keys.backspace and STEPS[step]=="name" then name=name:sub(1,-2)
elseif a==keys.escape or a==1 then if step>1 then go(-1) end end
end
if stop then return end
end
end)
if not ok then pal(false) error(err,0) end
]=====]
DATA["apps/breakout.lua"]=DATA["phone/apps/breakout.lua"]
DATA["apps/flappy.lua"]=DATA["phone/apps/flappy.lua"]
DATA["apps/ttt.lua"]=DATA["phone/apps/ttt.lua"]
DATA["apps/simon.lua"]=DATA["phone/apps/simon.lua"]
DATA["apps/puzzle15.lua"]=DATA["phone/apps/puzzle15.lua"]
DATA["apps/dodge.lua"]=DATA["phone/apps/dodge.lua"]
DATA["apps/catch.lua"]=DATA["phone/apps/catch.lua"]
DATA["apps/camera.lua"]=[=====[
local W,H=term.getSize()
local cam,camName
local function findCam()
cam=nil camName=nil
for _,n in ipairs(peripheral.getNames()) do
local t=peripheral.getType(n)
if t and t:lower():find("camera") then cam=peripheral.wrap(n) camName=n return end
end
end
findCam()
local set={res=2,pal=1,fov=3,rng=3,flip=false,mode=1}
local RES={{4,2,"Low"},{2,1,"Med"},{1,1,"High"}}
local FOVS={0.4,0.7,1.0,1.5}
local RNGS={8,16,32}
local PALN={"Heat","Gray","Green"}
local RAMP={
{colors.white,colors.yellow,colors.orange,colors.red,colors.magenta,colors.purple,colors.blue,colors.gray},
{colors.white,colors.lightGray,colors.gray,colors.brown},
{colors.lime,colors.green,colors.cyan,colors.blue}}
local MODES={"Depth","Sweep","Distance"}
local img,live,msg,center=nil,false,"",nil
local btns={}
local unp=table.unpack or unpack
local function demoDist(x,y)
local k=math.sqrt(x*x+y*y+1)
local best=math.huge
if 12<best then best=12 end
if y<0 then best=math.min(best,1.5/(-y)) end
if y>0 then best=math.min(best,2.5/y) end
if 6*x>=-3.5 and 6*x<=-2 and y*6>-1.5 and y*6<2.5 then best=math.min(best,6) end
local cx,cy,cz,r=2,0,7,1.5
local b=x*cx+y*cy+cz
local disc=b*b-(x*x+y*y+1)*(cx*cx+cy*cy+cz*cz-r*r)
if disc>=0 then
local t=(b-math.sqrt(disc))/(x*x+y*y+1)
if t>0 then best=math.min(best,t) end
end
local d=best*k
if d>32 then return -1 end
return d
end
local function dist(x,y)
if not cam then return demoDist(x,y) end
local ok,d=pcall(cam.distance,x,y)
if ok and type(d)=="number" then return d end
return nil
end
local function colorFor(d)
if d==nil or d<0 then return colors.black end
local ramp=RAMP[set.pal]
local t=math.min(0.999,d/RNGS[set.rng])
return ramp[math.floor(t*#ramp)+1]
end
local function scanDepth()
local pw,ph=RES[set.res][1],RES[set.res][2]
local cols=math.max(2,math.floor(W/pw))
local rows=math.max(2,math.floor((H-4)/ph))
local hx=FOVS[set.fov]
local hy=hx*(rows*ph*1.5)/(cols*pw)
local out,fns={},{}
for r=1,rows do
out[r]={}
fns[#fns+1]=function()
local y=hy*(1-2*(r-0.5)/rows)
if set.flip then y=-y end
for c=1,cols do out[r][c]=dist(hx*(2*(c-0.5)/cols-1),y) end
end
end
if cam and parallel and #fns>1 then pcall(parallel.waitForAll,unp(fns))
else for _,f in ipairs(fns) do f() end end
img={kind="depth",rows=rows,cols=cols,pw=pw,ph=ph,d=out}
center=out[math.ceil(rows/2)][math.ceil(cols/2)]
end
local function scanSweep()
local cols=W
local hx=FOVS[set.fov]
local row,fns={},{}
local n=4
for k=1,n do
fns[#fns+1]=function()
for c=k,cols,n do row[c]=dist(hx*(2*(c-0.5)/cols-1),0) end
end
end
if cam and parallel then pcall(parallel.waitForAll,unp(fns)) else for _,f in ipairs(fns) do f() end end
img={kind="sweep",cols=cols,d=row}
center=row[math.ceil(cols/2)]
end
local function scanOne()
img={kind="one"}
center=dist(0,0)
end
local function doScan()
if not cam then findCam() end
local m=set.mode
if m==1 then scanDepth() elseif m==2 then scanSweep() else scanOne() end
end
local function fmtD(d) if d==nil then return "?" elseif d<0 then return "none" end return string.format("%.1f m",d) end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ")
btns[#btns+1]={x,y,#label+2,fn}
return x+#label+2
end
local function nextIn(v,n) return v%n+1 end
local function save()
if not img or img.kind~="depth" then msg="Scan in Depth mode first" return end
if not fs.exists("/photos") then fs.makeDir("/photos") end
local i=1
while fs.exists(string.format("/photos/camera_%03d.nfp",i)) do i=i+1 end
local path=string.format("/photos/camera_%03d.nfp",i)
local f=fs.open(path,"w")
if not f then msg="Cannot write "..path return end
for r=1,img.rows do
local line={}
for c=1,img.cols do
local col=colorFor(img.d[r][c])
line[c]=string.format("%x",math.floor(math.log(col)/math.log(2)+0.5))
end
f.write(table.concat(line).."\n")
end
f.close()
msg="Saved "..path
end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W))
term.setCursorPos(2,1) term.write(cam and ("Camera  "..camName) or "Camera  (demo room)")
term.setBackgroundColor(colors.gray) term.setCursorPos(1,2) term.write(string.rep(" ",W))
local st=string.format("%s  FOV %.1f  %s  %dm  Ctr %s",MODES[set.mode],FOVS[set.fov],PALN[set.pal],RNGS[set.rng],fmtD(center))
if msg~="" then st=msg end
term.setCursorPos(2,2) term.write(st:sub(1,W-2))
local top,bot=3,H-2
if img and img.kind=="depth" then
for r=1,img.rows do
for c=1,img.cols do
term.setBackgroundColor(colorFor(img.d[r][c]))
local x,y=(c-1)*img.pw+1,top+(r-1)*img.ph
for k=0,img.ph-1 do term.setCursorPos(x,y+k) term.write(string.rep(" ",img.pw)) end
end
end
local cx,cy=math.floor(img.cols*img.pw/2)+1,top+math.floor(img.rows*img.ph/2)
term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
term.setCursorPos(cx,cy) term.write("+")
elseif img and img.kind=="sweep" then
local hgt=bot-top+1
for c=1,img.cols do
local d=img.d[c]
local h=(d and d>=0) and math.max(1,math.floor((1-math.min(1,d/RNGS[set.rng]))*hgt+0.5)) or 0
term.setBackgroundColor(colorFor(d))
for k=0,h-1 do term.setCursorPos(c,bot-k) term.write(" ") end
end
elseif img and img.kind=="one" then
local s=fmtD(center)
term.setBackgroundColor(colors.black) term.setTextColor(colors.yellow)
term.setCursorPos(math.max(1,math.floor((W-#s)/2)+1),top+3) term.write(s)
local frac=(center and center>=0) and (1-math.min(1,center/RNGS[set.rng])) or 0
local bw=math.floor((W-4)*frac)
term.setBackgroundColor(colors.gray) term.setCursorPos(3,top+6) term.write(string.rep(" ",W-4))
term.setBackgroundColor(colorFor(center)) term.setCursorPos(3,top+6) term.write(string.rep(" ",bw))
else
term.setTextColor(colors.lightGray)
term.setCursorPos(2,top+1) term.write("Press Scan or Live.")
if not cam then
term.setCursorPos(2,top+3) term.write("No Camera block found.")
term.setCursorPos(2,top+4) term.write("Put a Computronics Camera")
term.setCursorPos(2,top+5) term.write("next to this computer.")
end
end
local x=1
x=btn(x,H-1,"Scan",function() msg="" doScan() end,colors.green,colors.white)
x=btn(x,H-1,live and "Stop" or "Live",function() live=not live msg="" end,live and colors.red or colors.lightGray,live and colors.white or colors.black)
x=btn(x,H-1,"Save",function() save() end)
x=btn(x,H-1,"Mode",function() set.mode=nextIn(set.mode,#MODES) img=nil msg="" end,colors.cyan)
x=1
x=btn(x,H,"Res",function() set.res=nextIn(set.res,#RES) msg="Res "..RES[set.res][3] end)
x=btn(x,H,"Pal",function() set.pal=nextIn(set.pal,#PALN) end,colors.cyan)
x=btn(x,H,"FOV",function() set.fov=nextIn(set.fov,#FOVS) end)
x=btn(x,H,"Rng",function() set.rng=nextIn(set.rng,#RNGS) end,colors.cyan)
btn(x,H,set.flip and "Flip*" or "Flip",function() set.flip=not set.flip end)
end
local tick=os.startTimer(0.05)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
if live then doScan() end
tick=os.startTimer(live and 0.05 or 0.5)
elseif e=="mouse_click" then
local hit=false
for _,h in ipairs(btns) do
if c==h[2] and b>=h[1] and b<h[1]+h[3] then h[4]() hit=true break end
end
if not hit and img and img.kind=="depth" then
local col=math.floor((b-1)/img.pw)+1
local row=math.floor((c-3)/img.ph)+1
if img.d[row] and img.d[row][col]~=nil then msg="Pixel "..col..","..row..": "..fmtD(img.d[row][col]) end
end
elseif e=="key" then
if a==keys.space then msg="" doScan() end
elseif e=="char" then
local ch=a:lower()
if ch=="l" then live=not live elseif ch=="s" then save() elseif ch=="m" then set.mode=nextIn(set.mode,#MODES) img=nil end
end
end
]=====]
DATA["apps/call.lua"]=[=====[
local PROTO="webos-call"
local args={...}
local W,H=term.getSize()
local me=os.getComputerID()
local myName=os.getComputerLabel() or ("Computer "..me)
local LOG,CONT="/.call_log","/.phone_contacts"
local function loadT(p)
if fs.exists(p) then
local f=fs.open(p,"r") local o=textutils.unserialize(f.readAll()) f.close()
if type(o)=="table" then return o end
end
return {}
end
local function saveT(p,t) local f=fs.open(p,"w") f.write(textutils.serialize(t)) f.close() end
local contacts,log=loadT(CONT),loadT(LOG)
local isPhone=rawget(_G,"pocket")~=nil
local function quiet()
local s=loadT(isPhone and "/.phone_settings" or "/.webos_settings")
return s.mute==true
end
local sp=peripheral.find and peripheral.find("speaker")
local online=false
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then
if not rednet.isOpen(n) then pcall(rednet.open,n) end
online=true
end
end
local function nameOf(id,hint)
for _,c in ipairs(contacts) do if c[2]==id then return c[1] end end
return hint or ("Computer "..id)
end
local state="idle"
local tab=1
local peer,peerName,digits="","",""
local t0,lastPing,lastRing,ringSent=0,0,0,0
local muted,peerMuted,info="",false,""
local scroll=0
local btns={}
local exitWhenDone=false
local function addLog(d,id,name,dur)
table.insert(log,1,{d=d,id=id,name=name,day=os.day and os.day() or 0,time=os.time(),dur=dur or 0})
while #log>40 do table.remove(log) end
saveT(LOG,log)
end
local function send(id,msg) if online then pcall(rednet.send,id,msg,PROTO) end end
local function beep(p) if sp and not quiet() then pcall(sp.playNote,"bell",1,p or 14) end end
local function mmss(s) s=math.floor(s) return string.format("%02d:%02d",math.floor(s/60),s%60) end
local function finish(text,d)
local dur=(state=="talk") and (os.clock()-t0) or 0
if d then addLog(d,peer,peerName,dur) end
info=text..((dur>0) and ("  "..mmss(dur)) or "")
state="ended" t0=os.clock()
end
local function dial(id)
id=tonumber(id)
if not id then info="Enter a computer ID" return end
if not online then info="No modem found" return end
if id==me then info="That is this computer" return end
peer,peerName,state=id,nameOf(id),"calling"
muted,peerMuted="",false
t0=os.clock() ringSent=0 info=""
end
local function answer() send(peer,{t="answer"}) state="talk" t0=os.clock() lastPing=os.clock() end
local function decline() send(peer,{t="decline"}) finish("Declined","miss") end
local function hangup()
if state=="calling" then send(peer,{t="bye"}) finish("Cancelled","out")
elseif state=="talk" then send(peer,{t="bye"}) finish("Call ended",(peerName and "out" or "out"))
elseif state=="ringing" then decline() end
end
if args[1]=="dial" and tonumber(args[2]) then dial(args[2]) end
if args[1]=="in" and tonumber(args[2]) then
peer,peerName,state=tonumber(args[2]),nameOf(tonumber(args[2]),args[3]),"ringing"
lastRing=os.clock() t0=os.clock() exitWhenDone=true
end
local function btn(x,y,w,h,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
for r=0,h-1 do term.setCursorPos(x,y+r) term.write(string.rep(" ",w)) end
term.setCursorPos(x+math.floor((w-#label)/2),y+math.floor((h-1)/2)) term.write(label)
btns[#btns+1]={x,y,x+w-1,y+h-1,fn}
end
local function center(y,s,bg,fg)
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(math.max(1,math.floor((W-#s)/2)+1),y) term.write(s:sub(1,W))
end
local function clock(e)
local ok,s=pcall(textutils.formatTime,e.time or 0,true)
return ok and s or ""
end
local function drawIdle()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1)
term.write("Phone  #"..me..(online and "" or "  (no modem)"))
local x=1
for i,n in ipairs({"Keypad","Recents","Contacts"}) do
term.setBackgroundColor(i==tab and colors.green or colors.lightGray) term.setTextColor(i==tab and colors.white or colors.black)
term.setCursorPos(x,2) term.write(" "..n.." ") btns[#btns+1]={x,2,x+#n+1,2,function() tab=i scroll=0 info="" end}
x=x+#n+2
end
term.setBackgroundColor(colors.white)
if tab==1 then
center(4,digits==""and "Enter ID" or digits,colors.white,digits=="" and colors.lightGray or colors.black)
local nm=tonumber(digits) and nameOf(tonumber(digits),nil)
if nm and not nm:find("^Computer ") then center(5,nm,colors.white,colors.gray) end
if info~="" then center(5,info,colors.white,colors.red) end
local bw=math.min(6,math.floor((W-2)/3))
local bh=(H>=18) and 2 or 1
local x0=math.floor((W-bw*3-2)/2)+1
local keysL={"1","2","3","4","5","6","7","8","9","<","0","C"}
for i,k in ipairs(keysL) do
local r,c=math.floor((i-1)/3),(i-1)%3
btn(x0+c*(bw+1),6+r*(bh+1),bw,bh,k,function()
if k=="<" then digits=digits:sub(1,-2) elseif k=="C" then digits="" elseif #digits<6 then digits=digits..k end
info=""
end)
end
local cy=6+4*(bh+1)
btn(x0,cy,bw*3+2,bh,"Call",function() dial(digits) end,colors.green,colors.white)
elseif tab==2 then
if #log==0 then term.setTextColor(colors.gray) term.setCursorPos(2,4) term.write("No recent calls") end
for i=1,H-3 do
local e=log[scroll+i]
if not e then break end
local y=3+i-1
local sym,col=(e.d=="in" and "<" or (e.d=="out" and ">" or "x")),(e.d=="in" and colors.green or (e.d=="out" and colors.blue or colors.red))
term.setBackgroundColor(colors.white) term.setTextColor(col) term.setCursorPos(2,y) term.write(sym)
term.setTextColor(colors.black) term.setCursorPos(4,y) term.write((nameOf(e.id,e.name)):sub(1,W-14))
term.setTextColor(colors.gray) local t=clock(e)..(e.dur>0 and (" "..mmss(e.dur)) or "")
term.setCursorPos(math.max(4,W-#t),y) term.write(t:sub(1,W-4))
btns[#btns+1]={1,y,W,y,function() dial(e.id) end}
end
else
btn(2,3,12,1,"+ Add contact",function()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write("Name: ") local n=read()
term.setCursorPos(1,H) term.clearLine() term.write("Computer ID: ") local id=tonumber(read())
if n~="" and id then contacts[#contacts+1]={n,id} saveT(CONT,contacts) end
end,colors.green,colors.white)
for i=1,H-5 do
local c=contacts[scroll+i]
if not c then break end
local y=4+i
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,y) term.write((c[1].." #"..c[2]):sub(1,W-10))
btn(W-8,y,6,1,"Call",function() dial(c[2]) end,colors.green,colors.white)
btn(W-1,y,2,1,"x",function() table.remove(contacts,scroll+i) saveT(CONT,contacts) end,colors.red,colors.white)
end
end
end
local function drawCall()
term.setBackgroundColor(colors.gray) term.setTextColor(colors.white) term.clear()
local title=(state=="calling" and "Calling...") or (state=="ringing" and "Incoming call") or (state=="talk" and "In call") or "Call"
center(3,title,colors.gray,colors.lightGray)
center(5,peerName,colors.gray,colors.white)
center(6,"#"..tostring(peer),colors.gray,colors.lightGray)
if state=="talk" then
center(8,mmss(os.clock()-t0),colors.gray,colors.white)
if peerMuted then center(9,"(they muted)",colors.gray,colors.lightGray) end
elseif state=="calling" then
local dots=string.rep(".",math.floor(os.clock()*2)%4)
center(8,dots,colors.gray,colors.white)
elseif state=="ended" then
center(8,info,colors.gray,colors.white)
end
local bw=math.max(8,math.floor((W-4)/2))
local by=H-4
if state=="ringing" then
btn(2,by,bw,3,"Decline",decline,colors.red,colors.white)
btn(W-bw,by,bw,3,"Accept",answer,colors.green,colors.white)
elseif state=="calling" then
btn(math.floor((W-12)/2)+1,by,12,3,"Hang up",hangup,colors.red,colors.white)
elseif state=="talk" then
btn(2,by,bw,3,muted=="" and "Mute" or "Unmute",function()
muted=(muted=="") and "m" or "" send(peer,{t="mute",m=(muted~="")}) end,colors.lightGray,colors.black)
btn(W-bw,by,bw,3,"Hang up",hangup,colors.red,colors.white)
end
end
local function draw()
W,H=term.getSize() btns={}
if state=="idle" then drawIdle() else drawCall() end
end
local tick=os.startTimer(0.25)
while true do
draw()
local e,a,b,c=os.pullEvent()
local now=os.clock()
if e=="timer" and a==tick then
tick=os.startTimer(0.25)
if state=="calling" then
if now-ringSent>=2 then send(peer,{t="ring",name=myName}) ringSent=now beep(18) end
if now-t0>30 then finish("No answer","out") end
elseif state=="ringing" then
if now-lastRing>=1.2 then beep(14) lastRing=now end
if now-t0>30 then finish("Missed","miss") end
elseif state=="talk" then
if now-(lastPing or now)>12 then finish("Connection lost","out") end
if now-ringSent>=3 then send(peer,{t="ping"}) ringSent=now end
elseif state=="ended" and now-t0>2 then
state="idle" info=""
if exitWhenDone then return end
end
elseif e=="rednet_message" and c==PROTO and type(b)=="table" then
local from,m=a,b
if m.t=="ring" then
if state=="idle" then
peer,peerName,state=from,nameOf(from,m.name),"ringing" lastRing=now t0=now
elseif state=="ringing" and from==peer then t0=now
elseif from~=peer then send(from,{t="busy"}) end
elseif from==peer then
if m.t=="answer" and state=="calling" then state="talk" t0=now lastPing=now ringSent=now
elseif (m.t=="decline" or m.t=="busy") and state=="calling" then finish(m.t=="busy" and "Busy" or "Declined","out")
elseif m.t=="bye" then
if state=="ringing" then finish("Missed","miss") elseif state=="talk" then finish("Call ended","in") end
elseif m.t=="ping" then lastPing=now
elseif m.t=="mute" then peerMuted=m.m==true end
end
elseif e=="mouse_click" then
for _,h in ipairs(btns) do
if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end
end
elseif e=="mouse_scroll" then scroll=math.max(0,scroll+a)
elseif e=="char" and state=="idle" and tab==1 and a:match("%d") and #digits<6 then digits=digits..a info=""
elseif e=="key" then
if state=="idle" and tab==1 then
if a==keys.backspace then digits=digits:sub(1,-2) elseif a==keys.enter then dial(digits) end
elseif state=="ringing" and a==keys.enter then answer()
elseif (state=="calling" or state=="talk") and a==keys.backspace then hangup() end
end
end
]=====]
DATA["hs.lua"]=[=====[
local FILE="/.highscores"
local data={}
if fs.exists(FILE) then
local f=fs.open(FILE,"r")
if f then local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then data=o end end
end
local hs={}
function hs.get(name) return data[name] or 0 end
function hs.all() return data end
function hs.set(name,v,low)
local old=data[name]
if old==nil or (low and v<old) or ((not low) and v>old) then
data[name]=v
local f=fs.open(FILE,"w")
if f then f.write(textutils.serialize(data)) f.close() end
return true
end
return false
end
return hs
]=====]
DATA["lang.lua"]=[=====[
local L={order={"en","es","fr","de","pt","it"},name={en="English",es="Espa\241ol",fr="Fran\231ais",de="Deutsch",pt="Portugu\234s",it="Italiano"}}
L.es={
["Dark mode"]="Oscuro",
["Night"]="Noche",
["Network"]="Red",
["Sound"]="Sonido",
["Display"]="Pantalla",
["Settings"]="Ajustes",
["Lock"]="Bloq.",
["Wallpaper"]="Fondo",
["Accent"]="Acento",
["Seconds"]="Segundos",
["Icons"]="Iconos",
["Tasks"]="Tareas",
["On"]="Activo",
["Off"]="Inactivo",
["Open"]="Abrir",
["Closed"]="Cerrada",
["Muted"]="Silencio",
["Monitor"]="Monitor",
["This PC"]="Este PC",
["No modem"]="Sin red",
["Now"]="Ahora",
["Shown"]="Visibles",
["Hidden"]="Ocultos",
["Pinned"]="Fijados",
["Hi,"]="Hola,",
["Restart"]="Reiniciar",
["Shut down"]="Apagar",
["System"]="Sistema",
["Personalize"]="Personalizar",
["Taskbar"]="Barra tareas",
["Desktop"]="Escritorio",
["Lock screen"]="Bloqueo",
["Account"]="Cuenta",
["Shortcuts"]="Accesos",
["Language"]="Idioma",
["Choose your language"]="Elige tu idioma",
["Blue"]="Azul",
["Green"]="Verde",
["Purple"]="Morado",
["Orange"]="Naranja",
["Red"]="Rojo",
["Teal"]="Turquesa",
["Pink"]="Rosa",
["Brown"]="Marr\243n",
["Black"]="Negro",
["Gray"]="Gris",
["Custom"]="Otro",
["Wi-Fi"]="Wi-Fi",
["Dark"]="Oscuro",
["DND"]="No molest.",
["Mode"]="Modo",
["Apps"]="Apps",
["Msgs"]="Mensajes",
["Gallery"]="Galer\237a",
["Files"]="Archivos",
["Music"]="M\250sica",
["Clock"]="Reloj",
["Contacts"]="Contactos",
["Calendar"]="Calend.",
["Net"]="Red",
["Camera"]="C\225mara",
["Torch"]="Linterna",
["Calc"]="Calc.",
["Notes"]="Notas",
["Timer"]="Cron.",
["Weather"]="Clima",
["Radio"]="Radio",
["About"]="Acerca",
["Focus"]="Foco",
["Mute"]="Silencio",
["Normal"]="Normal",
["Sleep"]="Dormir",
["Work"]="Trabajo",
["Relax"]="Relax",
["Driving"]="Conducir",
["Tap to unlock"]="Toca para abrir",
["Tap to enter password"]="Toca: contrase\241a",
["Draw your pattern"]="Dibuja tu patr\243n",
["No recent apps"]="Sin apps recientes",
["Brightness"]="Brillo",
["Get started"]="Comenzar",
["Next"]="Siguiente",
["Back"]="Atr\225s",
["Skip"]="Omitir",
["Go to desktop"]="Ir al escritorio",
["Welcome to WebOS 11"]="Bienvenido a WebOS 11",
["Let's get you set up. It only takes a minute."]="Vamos a configurarlo. Solo tarda un minuto.",
["What should we call you?"]="\191C\243mo te llamamos?",
["Used for greetings. Change it later in Settings."]="Para saludarte. C\225mbialo luego en Ajustes.",
["Your name"]="Tu nombre",
["Choose your look"]="Elige tu estilo",
["Changes apply right away."]="Los cambios se ven al instante.",
["Theme"]="Tema",
["Light"]="Claro",
["Accent color"]="Color de acento",
["Wallpaper color"]="Color de fondo",
["Make it yours"]="Personal\237zalo",
["Pick what you like. All of this is in Settings later."]="Elige lo que quieras. Todo est\225 en Ajustes.",
["24-hour clock"]="Reloj de 24 horas",
["Show seconds in the clock"]="Mostrar segundos en el reloj",
["Show desktop icons"]="Mostrar iconos del escritorio",
["Show the WebOS logo on the desktop"]="Mostrar el logo de WebOS",
["Show the lock screen at startup"]="Pantalla de bloqueo al iniciar",
["Quick tour"]="Recorrido r\225pido",
["Five things worth knowing."]="Cinco cosas \250tiles.",
["Start menu"]="Men\250 Inicio",
["Click Start in the taskbar to open all apps."]="Pulsa Inicio para ver las apps.",
["Quick settings"]="Ajustes r\225pidos",
["Click the clock: dark mode, wallpaper, volume."]="Pulsa el reloj: modo oscuro, fondo, volumen.",
["Windows"]="Ventanas",
["Drag the title bar. Buttons: minimize, max, close."]="Arrastra la barra. Botones: min, max, cerrar.",
["Press Ctrl+L to lock the screen."]="Pulsa Ctrl+L para bloquear la pantalla.",
["Settings > Personalize, Shortcuts, Account."]="Ajustes > Personalizar, Accesos, Cuenta.",
["All set, "]="Todo listo, ",
["there"]="t\250",
["WebOS 11 is ready to use."]="WebOS 11 est\225 listo.",
["Enjoy your new desktop."]="Disfruta tu nuevo escritorio.",
["Start"]="Empezar",
["Finish"]="Terminar",
["Welcome to"]="Bienvenido a",
["Let's set things up."]="Vamos a configurar.",
["We will use it to say hi on the lock screen."]="Para saludarte al bloquear.",
["Tap the box to type"]="Toca el cuadro para escribir",
["Pick light or dark."]="Elige claro u oscuro.",
["Selected"]="Elegido",
["Tap to use"]="Toca para usar",
["Buttons and highlights use it."]="Lo usan botones y resaltes.",
["Choose a background."]="Elige un fondo.",
["Good to know"]="Conviene saber",
["Quick panel"]="Panel r\225pido",
["Tap the top bar."]="Toca la barra superior.",
["Navigation"]="Navegaci\243n",
["(O) Home, < Back, III Recents."]="(O) Inicio, < Atr\225s, III Recientes.",
["All apps"]="Todas las apps",
["Tap # (Apps) on the Home screen."]="Toca # (Apps) en Inicio.",
["Settings: wallpaper, accent, tiles."]="Ajustes: fondo, acento, mosaicos.",
["All set"]="Todo listo",
["Enjoy!"]="\161Disfruta!",
["WebOS Phone is ready."]="WebOS Phone est\225 listo.",
}
L.fr={
["Dark mode"]="Sombre",
["Night"]="Nuit",
["Network"]="R\233seau",
["Sound"]="Son",
["Display"]="\201cran",
["Settings"]="R\233glages",
["Lock"]="Verrou",
["Wallpaper"]="Fond",
["Accent"]="Accent",
["Seconds"]="Secondes",
["Icons"]="Ic\244nes",
["Tasks"]="T\226ches",
["On"]="Activ\233",
["Off"]="Inactif",
["Open"]="Ouvrir",
["Closed"]="Ferm\233",
["Muted"]="Muet",
["Monitor"]="Moniteur",
["This PC"]="Ce PC",
["No modem"]="Aucun",
["Now"]="Maint.",
["Shown"]="Affich\233s",
["Hidden"]="Cach\233s",
["Pinned"]="\201pingl\233s",
["Hi,"]="Salut,",
["Restart"]="Red\233marrer",
["Shut down"]="\201teindre",
["System"]="Syst\232me",
["Personalize"]="Personnaliser",
["Taskbar"]="Barre t\226ches",
["Desktop"]="Bureau",
["Lock screen"]="Verrouillage",
["Account"]="Compte",
["Shortcuts"]="Raccourcis",
["Language"]="Langue",
["Choose your language"]="Choisissez la langue",
["Blue"]="Bleu",
["Green"]="Vert",
["Purple"]="Violet",
["Orange"]="Orange",
["Red"]="Rouge",
["Teal"]="Sarcelle",
["Pink"]="Rose",
["Brown"]="Marron",
["Black"]="Noir",
["Gray"]="Gris",
["Custom"]="Perso.",
["Wi-Fi"]="Wi-Fi",
["Dark"]="Sombre",
["DND"]="Ne pas d\233r.",
["Mode"]="Mode",
["Apps"]="Apps",
["Msgs"]="Messages",
["Gallery"]="Galerie",
["Files"]="Fichiers",
["Music"]="Musique",
["Clock"]="Horloge",
["Contacts"]="Contacts",
["Calendar"]="Agenda",
["Net"]="Web",
["Camera"]="Cam\233ra",
["Torch"]="Lampe",
["Calc"]="Calc.",
["Notes"]="Notes",
["Timer"]="Minut.",
["Weather"]="M\233t\233o",
["Radio"]="Radio",
["About"]="\192 propos",
["Focus"]="Focus",
["Mute"]="Muet",
["Normal"]="Normal",
["Sleep"]="Sommeil",
["Work"]="Travail",
["Relax"]="D\233tente",
["Driving"]="Conduite",
["Tap to unlock"]="Touchez pour ouvrir",
["Tap to enter password"]="Touchez: mot de passe",
["Draw your pattern"]="Dessinez le sch\233ma",
["No recent apps"]="Aucune app r\233cente",
["Brightness"]="Luminosit\233",
["Get started"]="Commencer",
["Next"]="Suivant",
["Back"]="Retour",
["Skip"]="Passer",
["Go to desktop"]="Aller au bureau",
["Welcome to WebOS 11"]="Bienvenue dans WebOS 11",
["Let's get you set up. It only takes a minute."]="Configurons votre appareil. Une minute suffit.",
["What should we call you?"]="Comment vous appeler ?",
["Used for greetings. Change it later in Settings."]="Pour vous saluer. Modifiable dans R\233glages.",
["Your name"]="Votre nom",
["Choose your look"]="Choisissez votre style",
["Changes apply right away."]="Les changements sont imm\233diats.",
["Theme"]="Th\232me",
["Light"]="Clair",
["Accent color"]="Couleur d'accent",
["Wallpaper color"]="Couleur du fond",
["Make it yours"]="Personnalisez",
["Pick what you like. All of this is in Settings later."]="Choisissez. Tout est dans R\233glages.",
["24-hour clock"]="Horloge 24 h",
["Show seconds in the clock"]="Afficher les secondes",
["Show desktop icons"]="Afficher les ic\244nes du bureau",
["Show the WebOS logo on the desktop"]="Afficher le logo WebOS",
["Show the lock screen at startup"]="\201cran de verrouillage au d\233marrage",
["Quick tour"]="Visite rapide",
["Five things worth knowing."]="Cinq choses \224 savoir.",
["Start menu"]="Menu D\233marrer",
["Click Start in the taskbar to open all apps."]="Cliquez sur D\233marrer pour les apps.",
["Quick settings"]="Param\232tres rapides",
["Click the clock: dark mode, wallpaper, volume."]="Cliquez l'horloge : mode sombre, fond, volume.",
["Windows"]="Fen\234tres",
["Drag the title bar. Buttons: minimize, max, close."]="Glissez la barre. Boutons : r\233duire, agrandir, fermer.",
["Press Ctrl+L to lock the screen."]="Ctrl+L verrouille l'\233cran.",
["Settings > Personalize, Shortcuts, Account."]="R\233glages > Personnaliser, Raccourcis, Compte.",
["All set, "]="Tout est pr\234t, ",
["there"]="vous",
["WebOS 11 is ready to use."]="WebOS 11 est pr\234t.",
["Enjoy your new desktop."]="Profitez de votre bureau.",
["Start"]="D\233marrer",
["Finish"]="Terminer",
["Welcome to"]="Bienvenue dans",
["Let's set things up."]="Configurons tout.",
["We will use it to say hi on the lock screen."]="Pour vous saluer \224 l'\233cran verrouill\233.",
["Tap the box to type"]="Touchez la zone pour \233crire",
["Pick light or dark."]="Clair ou sombre.",
["Selected"]="S\233lectionn\233",
["Tap to use"]="Touchez pour choisir",
["Buttons and highlights use it."]="Utilis\233e pour les boutons.",
["Choose a background."]="Choisissez un fond.",
["Good to know"]="Bon \224 savoir",
["Quick panel"]="Panneau rapide",
["Tap the top bar."]="Touchez la barre du haut.",
["Navigation"]="Navigation",
["(O) Home, < Back, III Recents."]="(O) Accueil, < Retour, III R\233cents.",
["All apps"]="Toutes les apps",
["Tap # (Apps) on the Home screen."]="Touchez # (Apps) sur l'accueil.",
["Settings: wallpaper, accent, tiles."]="R\233glages : fond, accent, tuiles.",
["All set"]="Tout est pr\234t",
["Enjoy!"]="Profitez-en !",
["WebOS Phone is ready."]="WebOS Phone est pr\234t.",
}
L.de={
["Dark mode"]="Dunkel",
["Night"]="Nacht",
["Network"]="Netzwerk",
["Sound"]="Ton",
["Display"]="Anzeige",
["Settings"]="Einst.",
["Lock"]="Sperren",
["Wallpaper"]="Bild",
["Accent"]="Akzent",
["Seconds"]="Sekunden",
["Icons"]="Symbole",
["Tasks"]="Aufgaben",
["On"]="An",
["Off"]="Aus",
["Open"]="\214ffnen",
["Closed"]="Geschl.",
["Muted"]="Stumm",
["Monitor"]="Monitor",
["This PC"]="Dieser",
["No modem"]="Kein Mod",
["Now"]="Jetzt",
["Shown"]="Sichtbar",
["Hidden"]="Verborg.",
["Pinned"]="Angeheftet",
["Hi,"]="Hallo,",
["Restart"]="Neustart",
["Shut down"]="Herunterf.",
["System"]="System",
["Personalize"]="Anpassen",
["Taskbar"]="Taskleiste",
["Desktop"]="Desktop",
["Lock screen"]="Sperrbild.",
["Account"]="Konto",
["Shortcuts"]="Verkn\252pf.",
["Language"]="Sprache",
["Choose your language"]="Sprache w\228hlen",
["Blue"]="Blau",
["Green"]="Gr\252n",
["Purple"]="Lila",
["Orange"]="Orange",
["Red"]="Rot",
["Teal"]="T\252rkis",
["Pink"]="Rosa",
["Brown"]="Braun",
["Black"]="Schwarz",
["Gray"]="Grau",
["Custom"]="Eigene",
["Wi-Fi"]="WLAN",
["Dark"]="Dunkel",
["DND"]="Nicht st\246r.",
["Mode"]="Modus",
["Apps"]="Apps",
["Msgs"]="Nachr.",
["Gallery"]="Galerie",
["Files"]="Dateien",
["Music"]="Musik",
["Clock"]="Uhr",
["Contacts"]="Kontakte",
["Calendar"]="Kalender",
["Net"]="Web",
["Camera"]="Kamera",
["Torch"]="Lampe",
["Calc"]="Rechner",
["Notes"]="Notizen",
["Timer"]="Timer",
["Weather"]="Wetter",
["Radio"]="Radio",
["About"]="Info",
["Focus"]="Fokus",
["Mute"]="Stumm",
["Normal"]="Normal",
["Sleep"]="Schlaf",
["Work"]="Arbeit",
["Relax"]="Entspann.",
["Driving"]="Fahren",
["Tap to unlock"]="Tippen zum \214ffnen",
["Tap to enter password"]="Tippen: Passwort",
["Draw your pattern"]="Muster zeichnen",
["No recent apps"]="Keine letzten Apps",
["Brightness"]="Helligkeit",
["Get started"]="Los geht's",
["Next"]="Weiter",
["Back"]="Zur\252ck",
["Skip"]="Weiter",
["Go to desktop"]="Zum Desktop",
["Welcome to WebOS 11"]="Willkommen bei WebOS 11",
["Let's get you set up. It only takes a minute."]="Wir richten alles ein. Dauert nur eine Minute.",
["What should we call you?"]="Wie sollen wir dich nennen?",
["Used for greetings. Change it later in Settings."]="F\252r die Begr\252\223ung. Sp\228ter \228nderbar.",
["Your name"]="Dein Name",
["Choose your look"]="W\228hle dein Design",
["Changes apply right away."]="\196nderungen gelten sofort.",
["Theme"]="Design",
["Light"]="Hell",
["Accent color"]="Akzentfarbe",
["Wallpaper color"]="Hintergrundfarbe",
["Make it yours"]="Mach es zu deinem",
["Pick what you like. All of this is in Settings later."]="W\228hle aus. Alles sp\228ter in Einstellungen.",
["24-hour clock"]="24-Stunden-Uhr",
["Show seconds in the clock"]="Sekunden anzeigen",
["Show desktop icons"]="Desktop-Symbole anzeigen",
["Show the WebOS logo on the desktop"]="WebOS-Logo anzeigen",
["Show the lock screen at startup"]="Sperrbildschirm beim Start",
["Quick tour"]="Kurze Tour",
["Five things worth knowing."]="F\252nf n\252tzliche Dinge.",
["Start menu"]="Startmen\252",
["Click Start in the taskbar to open all apps."]="Start anklicken f\252r alle Apps.",
["Quick settings"]="Schnelleinstellungen",
["Click the clock: dark mode, wallpaper, volume."]="Uhr anklicken: Dunkelmodus, Bild, Ton.",
["Windows"]="Fenster",
["Drag the title bar. Buttons: minimize, max, close."]="Titelleiste ziehen. Tasten: min, max, zu.",
["Press Ctrl+L to lock the screen."]="Strg+L sperrt den Bildschirm.",
["Settings > Personalize, Shortcuts, Account."]="Einstellungen > Anpassen, Konto.",
["All set, "]="Alles bereit, ",
["there"]="du",
["WebOS 11 is ready to use."]="WebOS 11 ist bereit.",
["Enjoy your new desktop."]="Viel Spa\223 mit dem Desktop.",
["Start"]="Start",
["Finish"]="Fertig",
["Welcome to"]="Willkommen bei",
["Let's set things up."]="Richten wir alles ein.",
["We will use it to say hi on the lock screen."]="Zur Begr\252\223ung im Sperrbildschirm.",
["Tap the box to type"]="Feld antippen zum Tippen",
["Pick light or dark."]="Hell oder dunkel.",
["Selected"]="Gew\228hlt",
["Tap to use"]="Tippen zum W\228hlen",
["Buttons and highlights use it."]="F\252r Tasten und Hervorhebungen.",
["Choose a background."]="W\228hle einen Hintergrund.",
["Good to know"]="Gut zu wissen",
["Quick panel"]="Schnellzugriff",
["Tap the top bar."]="Obere Leiste antippen.",
["Navigation"]="Navigation",
["(O) Home, < Back, III Recents."]="(O) Start, < Zur\252ck, III Zuletzt.",
["All apps"]="Alle Apps",
["Tap # (Apps) on the Home screen."]="# (Apps) auf dem Startbild.",
["Settings: wallpaper, accent, tiles."]="Einstellungen: Bild, Akzent, Kacheln.",
["All set"]="Alles bereit",
["Enjoy!"]="Viel Spa\223!",
["WebOS Phone is ready."]="WebOS Phone ist bereit.",
}
L.pt={
["Dark mode"]="Escuro",
["Night"]="Noite",
["Network"]="Rede",
["Sound"]="Som",
["Display"]="Tela",
["Settings"]="Config.",
["Lock"]="Bloq.",
["Wallpaper"]="Fundo",
["Accent"]="Destaque",
["Seconds"]="Segundos",
["Icons"]="\205cones",
["Tasks"]="Tarefas",
["On"]="Ligado",
["Off"]="Deslig.",
["Open"]="Abrir",
["Closed"]="Fechada",
["Muted"]="Mudo",
["Monitor"]="Monitor",
["This PC"]="Este PC",
["No modem"]="Sem mod.",
["Now"]="Agora",
["Shown"]="Vis\237veis",
["Hidden"]="Ocultos",
["Pinned"]="Fixados",
["Hi,"]="Ol\225,",
["Restart"]="Reiniciar",
["Shut down"]="Desligar",
["System"]="Sistema",
["Personalize"]="Personalizar",
["Taskbar"]="Barra tarefa",
["Desktop"]="Desktop",
["Lock screen"]="Bloqueio",
["Account"]="Conta",
["Shortcuts"]="Atalhos",
["Language"]="Idioma",
["Choose your language"]="Escolha o idioma",
["Blue"]="Azul",
["Green"]="Verde",
["Purple"]="Roxo",
["Orange"]="Laranja",
["Red"]="Vermelho",
["Teal"]="Turquesa",
["Pink"]="Rosa",
["Brown"]="Marrom",
["Black"]="Preto",
["Gray"]="Cinza",
["Custom"]="Outro",
["Wi-Fi"]="Wi-Fi",
["Dark"]="Escuro",
["DND"]="N\227o perturb.",
["Mode"]="Modo",
["Apps"]="Apps",
["Msgs"]="Mensag.",
["Gallery"]="Galeria",
["Files"]="Arquivos",
["Music"]="M\250sica",
["Clock"]="Rel\243gio",
["Contacts"]="Contatos",
["Calendar"]="Agenda",
["Net"]="Web",
["Camera"]="C\226mera",
["Torch"]="Lanterna",
["Calc"]="Calc.",
["Notes"]="Notas",
["Timer"]="Timer",
["Weather"]="Clima",
["Radio"]="R\225dio",
["About"]="Sobre",
["Focus"]="Foco",
["Mute"]="Mudo",
["Normal"]="Normal",
["Sleep"]="Dormir",
["Work"]="Trabalho",
["Relax"]="Relax",
["Driving"]="Dirigir",
["Tap to unlock"]="Toque para abrir",
["Tap to enter password"]="Toque: senha",
["Draw your pattern"]="Desenhe o padr\227o",
["No recent apps"]="Sem apps recentes",
["Brightness"]="Brilho",
["Get started"]="Come\231ar",
["Next"]="Avan\231ar",
["Back"]="Voltar",
["Skip"]="Pular",
["Go to desktop"]="Ir ao desktop",
["Welcome to WebOS 11"]="Bem-vindo ao WebOS 11",
["Let's get you set up. It only takes a minute."]="Vamos configurar. Leva s\243 um minuto.",
["What should we call you?"]="Como devemos te chamar?",
["Used for greetings. Change it later in Settings."]="Para sauda\231\245es. Mude depois em Config.",
["Your name"]="Seu nome",
["Choose your look"]="Escolha seu visual",
["Changes apply right away."]="As mudan\231as valem na hora.",
["Theme"]="Tema",
["Light"]="Claro",
["Accent color"]="Cor de destaque",
["Wallpaper color"]="Cor do fundo",
["Make it yours"]="Deixe do seu jeito",
["Pick what you like. All of this is in Settings later."]="Escolha. Tudo fica em Config.",
["24-hour clock"]="Rel\243gio 24 horas",
["Show seconds in the clock"]="Mostrar segundos no rel\243gio",
["Show desktop icons"]="Mostrar \237cones do desktop",
["Show the WebOS logo on the desktop"]="Mostrar o logo do WebOS",
["Show the lock screen at startup"]="Tela de bloqueio ao iniciar",
["Quick tour"]="Tour r\225pido",
["Five things worth knowing."]="Cinco coisas \250teis.",
["Start menu"]="Menu Iniciar",
["Click Start in the taskbar to open all apps."]="Clique em Iniciar para ver apps.",
["Quick settings"]="Config. r\225pidas",
["Click the clock: dark mode, wallpaper, volume."]="Clique no rel\243gio: modo escuro, fundo, volume.",
["Windows"]="Janelas",
["Drag the title bar. Buttons: minimize, max, close."]="Arraste a barra. Bot\245es: min, max, fechar.",
["Press Ctrl+L to lock the screen."]="Ctrl+L bloqueia a tela.",
["Settings > Personalize, Shortcuts, Account."]="Config. > Personalizar, Atalhos, Conta.",
["All set, "]="Tudo pronto, ",
["there"]="voc\234",
["WebOS 11 is ready to use."]="O WebOS 11 est\225 pronto.",
["Enjoy your new desktop."]="Aproveite seu desktop.",
["Start"]="Iniciar",
["Finish"]="Concluir",
["Welcome to"]="Bem-vindo ao",
["Let's set things up."]="Vamos configurar.",
["We will use it to say hi on the lock screen."]="Para saudar voc\234 na tela de bloqueio.",
["Tap the box to type"]="Toque na caixa para digitar",
["Pick light or dark."]="Escolha claro ou escuro.",
["Selected"]="Selecionado",
["Tap to use"]="Toque para usar",
["Buttons and highlights use it."]="Usada em bot\245es e destaques.",
["Choose a background."]="Escolha um fundo.",
["Good to know"]="Bom saber",
["Quick panel"]="Painel r\225pido",
["Tap the top bar."]="Toque a barra superior.",
["Navigation"]="Navega\231\227o",
["(O) Home, < Back, III Recents."]="(O) In\237cio, < Voltar, III Recentes.",
["All apps"]="Todos os apps",
["Tap # (Apps) on the Home screen."]="Toque em # (Apps) no in\237cio.",
["Settings: wallpaper, accent, tiles."]="Config.: fundo, destaque, blocos.",
["All set"]="Tudo pronto",
["Enjoy!"]="Aproveite!",
["WebOS Phone is ready."]="WebOS Phone est\225 pronto.",
}
L.it={
["Dark mode"]="Scuro",
["Night"]="Notte",
["Network"]="Rete",
["Sound"]="Audio",
["Display"]="Schermo",
["Settings"]="Impost.",
["Lock"]="Blocca",
["Wallpaper"]="Sfondo",
["Accent"]="Accento",
["Seconds"]="Secondi",
["Icons"]="Icone",
["Tasks"]="Attivit\224",
["On"]="Attivo",
["Off"]="Spento",
["Open"]="Apri",
["Closed"]="Chiusa",
["Muted"]="Muto",
["Monitor"]="Monitor",
["This PC"]="Questo",
["No modem"]="No modem",
["Now"]="Ora",
["Shown"]="Visibili",
["Hidden"]="Nascosti",
["Pinned"]="Fissati",
["Hi,"]="Ciao,",
["Restart"]="Riavvia",
["Shut down"]="Spegni",
["System"]="Sistema",
["Personalize"]="Personalizza",
["Taskbar"]="Barra attiv.",
["Desktop"]="Desktop",
["Lock screen"]="Blocco",
["Account"]="Account",
["Shortcuts"]="Scorciatoie",
["Language"]="Lingua",
["Choose your language"]="Scegli la lingua",
["Blue"]="Blu",
["Green"]="Verde",
["Purple"]="Viola",
["Orange"]="Arancio",
["Red"]="Rosso",
["Teal"]="Turchese",
["Pink"]="Rosa",
["Brown"]="Marrone",
["Black"]="Nero",
["Gray"]="Grigio",
["Custom"]="Altro",
["Wi-Fi"]="Wi-Fi",
["Dark"]="Scuro",
["DND"]="Non disturb.",
["Mode"]="Modo",
["Apps"]="App",
["Msgs"]="Messaggi",
["Gallery"]="Galleria",
["Files"]="File",
["Music"]="Musica",
["Clock"]="Orologio",
["Contacts"]="Contatti",
["Calendar"]="Calend.",
["Net"]="Web",
["Camera"]="Fotocam.",
["Torch"]="Torcia",
["Calc"]="Calc.",
["Notes"]="Note",
["Timer"]="Timer",
["Weather"]="Meteo",
["Radio"]="Radio",
["About"]="Info",
["Focus"]="Focus",
["Mute"]="Muto",
["Normal"]="Normale",
["Sleep"]="Sonno",
["Work"]="Lavoro",
["Relax"]="Relax",
["Driving"]="Guida",
["Tap to unlock"]="Tocca per sbloccare",
["Tap to enter password"]="Tocca: password",
["Draw your pattern"]="Disegna la sequenza",
["No recent apps"]="Nessuna app recente",
["Brightness"]="Luminosit\224",
["Get started"]="Inizia",
["Next"]="Avanti",
["Back"]="Indietro",
["Skip"]="Salta",
["Go to desktop"]="Vai al desktop",
["Welcome to WebOS 11"]="Benvenuto in WebOS 11",
["Let's get you set up. It only takes a minute."]="Configuriamo tutto. Ci vuole un minuto.",
["What should we call you?"]="Come ti chiamiamo?",
["Used for greetings. Change it later in Settings."]="Per salutarti. Modificabile in Impostazioni.",
["Your name"]="Il tuo nome",
["Choose your look"]="Scegli il tuo stile",
["Changes apply right away."]="Le modifiche sono immediate.",
["Theme"]="Tema",
["Light"]="Chiaro",
["Accent color"]="Colore accento",
["Wallpaper color"]="Colore sfondo",
["Make it yours"]="Rendilo tuo",
["Pick what you like. All of this is in Settings later."]="Scegli. Tutto anche in Impostazioni.",
["24-hour clock"]="Orologio 24 ore",
["Show seconds in the clock"]="Mostra i secondi",
["Show desktop icons"]="Mostra le icone del desktop",
["Show the WebOS logo on the desktop"]="Mostra il logo WebOS",
["Show the lock screen at startup"]="Schermata di blocco all'avvio",
["Quick tour"]="Giro veloce",
["Five things worth knowing."]="Cinque cose utili.",
["Start menu"]="Menu Start",
["Click Start in the taskbar to open all apps."]="Clicca Start per aprire le app.",
["Quick settings"]="Impostazioni rapide",
["Click the clock: dark mode, wallpaper, volume."]="Clicca l'orologio: tema, sfondo, volume.",
["Windows"]="Finestre",
["Drag the title bar. Buttons: minimize, max, close."]="Trascina la barra. Pulsanti: riduci, ingrandisci, chiudi.",
["Press Ctrl+L to lock the screen."]="Ctrl+L blocca lo schermo.",
["Settings > Personalize, Shortcuts, Account."]="Impostazioni > Personalizza, Account.",
["All set, "]="Tutto pronto, ",
["there"]="tu",
["WebOS 11 is ready to use."]="WebOS 11 \232 pronto.",
["Enjoy your new desktop."]="Goditi il tuo desktop.",
["Start"]="Inizia",
["Finish"]="Fine",
["Welcome to"]="Benvenuto in",
["Let's set things up."]="Configuriamo.",
["We will use it to say hi on the lock screen."]="Per salutarti nella schermata di blocco.",
["Tap the box to type"]="Tocca la casella per scrivere",
["Pick light or dark."]="Chiaro o scuro.",
["Selected"]="Selezionato",
["Tap to use"]="Tocca per usare",
["Buttons and highlights use it."]="Usato da pulsanti ed evidenze.",
["Choose a background."]="Scegli uno sfondo.",
["Good to know"]="Da sapere",
["Quick panel"]="Pannello rapido",
["Tap the top bar."]="Tocca la barra in alto.",
["Navigation"]="Navigazione",
["(O) Home, < Back, III Recents."]="(O) Home, < Indietro, III Recenti.",
["All apps"]="Tutte le app",
["Tap # (Apps) on the Home screen."]="Tocca # (Apps) nella Home.",
["Settings: wallpaper, accent, tiles."]="Impostazioni: sfondo, accento, tile.",
["All set"]="Tutto pronto",
["Enjoy!"]="Buon divertimento!",
["WebOS Phone is ready."]="WebOS Phone \232 pronto.",
}
return L
]=====]
DATA["apps/sudoku.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local t0=os.clock()
local sol,grid,given
local sel={1,1}
local level=2
local LEV={{"Easy",38},{"Medium",31},{"Hard",25}}
local msg=""
local hits={}
local function shuffle(t) for i=#t,2,-1 do local j=math.random(i) t[i],t[j]=t[j],t[i] end return t end
local function order()
local b=shuffle({1,2,3}) local o={}
for _,bi in ipairs(b) do local rr=shuffle({1,2,3}) for _,ri in ipairs(rr) do o[#o+1]=(bi-1)*3+ri end end
return o
end
local function gen()
local perm={} for i=1,9 do perm[i]=i end shuffle(perm)
local ro,co=order(),order()
sol={} grid={} given={}
for r=1,9 do sol[r]={} grid[r]={} given[r]={}
for c=1,9 do
local base=((ro[r]-1)*3+math.floor((ro[r]-1)/3)+(co[c]-1))%9+1
sol[r][c]=perm[base] grid[r][c]=sol[r][c] given[r][c]=true
end
end
local cells={} for r=1,9 do for c=1,9 do cells[#cells+1]={r,c} end end
shuffle(cells)
local keep=81
for _,p in ipairs(cells) do
if keep<=LEV[level][2] then break end
grid[p[1]][p[2]]=0 given[p[1]][p[2]]=false keep=keep-1
end
sel={1,1} msg="" t0=os.clock()
end
local function conflict(r,c)
local v=grid[r][c] if v==0 then return false end
for i=1,9 do
if i~=c and grid[r][i]==v then return true end
if i~=r and grid[i][c]==v then return true end
end
local br,bc=math.floor((r-1)/3)*3,math.floor((c-1)/3)*3
for i=1,3 do for j=1,3 do
local rr,cc=br+i,bc+j
if (rr~=r or cc~=c) and grid[rr][cc]==v then return true end
end end
return false
end
local function solved()
for r=1,9 do for c=1,9 do if grid[r][c]==0 or conflict(r,c) then return false end end end
return true
end
local function put(v)
local r,c=sel[1],sel[2]
if given[r][c] then msg="That one is fixed" return end
grid[r][c]=v msg=""
if solved() then msg="Solved!" HS.set("sudoku"..level,math.floor(os.clock()-t0),true) end
end
local function hint()
local r,c=sel[1],sel[2]
if not given[r][c] then grid[r][c]=sol[r][c] if solved() then msg="Solved!" HS.set("sudoku"..level,math.floor(os.clock()-t0),true) end end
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
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Sudoku  "..LEV[level][1]..(HS.get("sudoku"..level)>0 and ("  best "..HS.get("sudoku"..level).."s") or ""))
local cw=math.max(2,math.min(4,math.floor((W-1)/9)))
local ch=(H>=26) and 2 or 1
local x0=math.floor((W-cw*9)/2)+1
local y0=3
for r=1,9 do for c=1,9 do
local boxShade=((math.floor((r-1)/3)+math.floor((c-1)/3))%2==0)
local bg=boxShade and colors.lightGray or colors.white
if sel[1]==r and sel[2]==c then bg=colors.cyan end
local v=grid[r][c]
local fg=given[r][c] and colors.black or colors.blue
if conflict(r,c) then fg=colors.red end
local s=(v>0) and tostring(v) or " "
for k=0,ch-1 do
term.setBackgroundColor(bg) term.setTextColor(fg)
term.setCursorPos(x0+(c-1)*cw,y0+(r-1)*ch+k)
term.write(k==0 and (string.rep(" ",math.floor((cw-1)/2))..s..string.rep(" ",cw-1-math.floor((cw-1)/2))) or string.rep(" ",cw))
end
hits[#hits+1]={x0+(c-1)*cw,y0+(r-1)*ch,x0+c*cw-1,y0+r*ch-1,function() sel={r,c} end}
end end
local py=y0+9*ch+1
local px=math.floor((W-10*(cw+1)+1)/2)+1
px=math.max(1,px)
for v=1,9 do
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(px+(v-1)*(cw+1),py) term.write(string.rep(" ",math.floor((cw-1)/2))..v..string.rep(" ",cw-1-math.floor((cw-1)/2)))
hits[#hits+1]={px+(v-1)*(cw+1),py,px+(v-1)*(cw+1)+cw-1,py,function() put(v) end}
end
term.setBackgroundColor(colors.red) term.setTextColor(colors.white)
term.setCursorPos(px+9*(cw+1),py) term.write(" x")
hits[#hits+1]={px+9*(cw+1),py,px+9*(cw+1)+1,py,function() put(0) end}
local by=py+2
local x=1
x=btn(x,by,"New",function() gen() end,colors.green,colors.white)
x=btn(x,by,LEV[level][1],function() level=level%#LEV+1 gen() end)
x=btn(x,by,"Hint",hint)
term.setBackgroundColor(colors.white) term.setTextColor(msg=="Solved!" and colors.green or colors.red)
term.setCursorPos(2,by+2) term.write(msg:sub(1,W-2))
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
gen()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="char" then
if a:match("[1-9]") then put(tonumber(a)) elseif a=="0" then put(0)
elseif a:lower()=="h" then hint() elseif a:lower()=="n" then gen() end
elseif e=="key" then
if a==keys.left then sel[2]=math.max(1,sel[2]-1) elseif a==keys.right then sel[2]=math.min(9,sel[2]+1)
elseif a==keys.up then sel[1]=math.max(1,sel[1]-1) elseif a==keys.down then sel[1]=math.min(9,sel[1]+1)
elseif a==keys.backspace or a==keys.delete then put(0) end
end
end
]=====]
DATA["apps/reversi.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local B={}
local turn,over,msg
local DIRS={{1,0},{-1,0},{0,1},{0,-1},{1,1},{1,-1},{-1,1},{-1,-1}}
local WGT={
{100,-20,10,5,5,10,-20,100},{-20,-50,-2,-2,-2,-2,-50,-20},{10,-2,1,1,1,1,-2,10},{5,-2,1,0,0,1,-2,5},
{5,-2,1,0,0,1,-2,5},{10,-2,1,1,1,1,-2,10},{-20,-50,-2,-2,-2,-2,-50,-20},{100,-20,10,5,5,10,-20,100}}
local function new()
for r=1,8 do B[r]={} for c=1,8 do B[r][c]=0 end end
B[4][4]=2 B[5][5]=2 B[4][5]=1 B[5][4]=1
turn=1 over=false msg="Your move"
end
local function flips(r,c,p)
if B[r][c]~=0 then return nil end
local out={}
for _,d in ipairs(DIRS) do
local rr,cc=r+d[1],c+d[2]
local line={}
while rr>=1 and rr<=8 and cc>=1 and cc<=8 and B[rr][cc]==3-p do line[#line+1]={rr,cc} rr,cc=rr+d[1],cc+d[2] end
if #line>0 and rr>=1 and rr<=8 and cc>=1 and cc<=8 and B[rr][cc]==p then
for _,f in ipairs(line) do out[#out+1]=f end
end
end
if #out==0 then return nil end
return out
end
local function moves(p)
local m={}
for r=1,8 do for c=1,8 do local f=flips(r,c,p) if f then m[#m+1]={r,c,f} end end end
return m
end
local function count()
local a,b=0,0
for r=1,8 do for c=1,8 do if B[r][c]==1 then a=a+1 elseif B[r][c]==2 then b=b+1 end end end
return a,b
end
local function apply(m,p) B[m[1]][m[2]]=p for _,f in ipairs(m[3]) do B[f[1]][f[2]]=p end end
local function finish()
local a,b=count()
over=true
if a>b then HS.set("reversi",a-b) end
msg=(a>b) and ("You win "..a.."-"..b) or ((b>a) and ("Computer wins "..b.."-"..a) or "Draw")
end
local function cpu()
while not over do
local m=moves(2)
if #m==0 then
if #moves(1)==0 then finish() else msg="Computer passes" turn=1 end
return
end
local best,bs=nil,-1e9
for _,mv in ipairs(m) do
local s=WGT[mv[1]][mv[2]]*2+#mv[3]+math.random()
if s>bs then bs=s best=mv end
end
apply(best,2)
if #moves(1)>0 then turn=1 msg="Your move" return end
if #moves(2)==0 then finish() return end
msg="You pass"
end
end
local function play(r,c)
if over or turn~=1 then return end
local f=flips(r,c,1)
if not f then return end
apply({r,c,f},1)
turn=2
if #moves(2)==0 and #moves(1)==0 then finish() return end
cpu()
end
local geo={}
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Reversi")
local a,b=count()
term.setCursorPos(W-11,1) term.write("B:"..a.." W:"..b)
local cw=math.max(2,math.min(6,math.floor((W-1)/8)))
local ch=(H>=24) and 2 or 1
local x0=math.floor((W-cw*8)/2)+1
local mv=(turn==1 and not over) and moves(1) or {}
local ok={}
for _,m in ipairs(mv) do ok[m[1]*10+m[2]]=true end
for r=1,8 do for c=1,8 do
local v=B[r][c]
local bg=(v==1) and colors.black or ((v==2) and colors.white or ((r+c)%2==0 and colors.green or colors.lime))
for k=0,ch-1 do
term.setBackgroundColor(bg) term.setTextColor(colors.gray)
term.setCursorPos(x0+(c-1)*cw,3+(r-1)*ch+k)
local s=string.rep(" ",cw)
if v==0 and ok[r*10+c] and k==0 then s=string.rep(" ",math.floor((cw-1)/2)).."."..string.rep(" ",cw-1-math.floor((cw-1)/2)) end
term.write(s)
end
end end
geo={x0=x0,cw=cw,ch=ch}
term.setBackgroundColor(colors.white) term.setTextColor(over and colors.green or colors.gray)
term.setCursorPos(2,3+8*ch+1) term.write(msg:sub(1,W-2))
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(2,3+8*ch+3) term.write(" New game ")
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
new()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local r=math.floor((c-3)/geo.ch)+1
local col=math.floor((b-geo.x0)/geo.cw)+1
if r>=1 and r<=8 and col>=1 and col<=8 then play(r,col)
elseif c==3+8*geo.ch+3 and b>=2 and b<=11 then new() end
elseif e=="char" and a:lower()=="n" then new() end
end
]=====]
DATA["apps/maze.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local mw,mh,level=5,5,1
local maze,px,py,steps,t0,won
local function build()
W,H=term.getSize()
mw=math.max(3,math.min(math.floor((W/2-1)/2),3+level*2))
mh=math.max(3,math.min(math.floor((H-5)/2),3+level*2))
local gw,gh=2*mw+1,2*mh+1
maze={}
for y=1,gh do maze[y]={} for x=1,gw do maze[y][x]=1 end end
local function carve(cx,cy)
maze[cy*2][cx*2]=0
local d={{1,0},{-1,0},{0,1},{0,-1}}
for i=4,2,-1 do local j=math.random(i) d[i],d[j]=d[j],d[i] end
for _,v in ipairs(d) do
local nx,ny=cx+v[1],cy+v[2]
if nx>=1 and nx<=mw and ny>=1 and ny<=mh and maze[ny*2][nx*2]==1 then
maze[cy*2+v[2]][cx*2+v[1]]=0
carve(nx,ny)
end
end
end
carve(1,1)
px,py=2,2 steps=0 t0=os.clock() won=false
end
local function move(dx,dy)
if won then return end
local nx,ny=px+dx,py+dy
if maze[ny] and maze[ny][nx]==0 then
px,py=nx,ny steps=steps+1
if px==2*mw and py==2*mh then won=true HS.set("maze",level) end
end
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W))
term.setCursorPos(2,1) term.write(("Maze L"..level.."  steps "..steps.."  "..math.floor(os.clock()-t0).."s  Best L"..HS.get("maze")):sub(1,W-2))
local gw,gh=2*mw+1,2*mh+1
local x0=math.floor((W-gw*2)/2)+1
for y=1,gh do for x=1,gw do
local bg=(maze[y][x]==1) and colors.gray or colors.white
if x==px and y==py then bg=colors.blue end
if x==2*mw and y==2*mh then bg=colors.green end
term.setBackgroundColor(bg) term.setCursorPos(x0+(x-1)*2,2+y) term.write("  ")
end end
term.setBackgroundColor(colors.white) term.setTextColor(won and colors.green or colors.gray)
term.setCursorPos(2,gh+3)
term.write(won and "Solved!  Tap for the next maze" or "Arrows / WASD or tap")
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
build()
local tick=os.startTimer(1)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then tick=os.startTimer(1)
elseif e=="key" then
if a==keys.left then move(-1,0) elseif a==keys.right then move(1,0) elseif a==keys.up then move(0,-1) elseif a==keys.down then move(0,1)
elseif a==keys.enter and won then level=level+1 build() end
elseif e=="char" then
local k=a:lower()
if k=="a" then move(-1,0) elseif k=="d" then move(1,0) elseif k=="w" then move(0,-1) elseif k=="s" then move(0,1) end
elseif e=="mouse_click" then
if won then level=level+1 build()
else
local gw=2*mw+1
local x0=math.floor((W-gw*2)/2)+1
local cx=math.floor((b-x0)/2)+1
local cy=c-2
local dx,dy=cx-px,cy-py
if math.abs(dx)>=math.abs(dy) then move(dx>0 and 1 or -1,0) else move(0,dy>0 and 1 or -1) end
end
end
end
]=====]
DATA["apps/whack.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local N=3
local mole,score,miss,tleft,state,nextMole,hideAt
local best=HS.get("whack")
local function now() return os.clock() end
local function start() score=0 miss=0 tleft=30 state="play" mole=nil nextMole=now()+0.5 hideAt=0 end
local geo={}
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W))
term.setCursorPos(2,1) term.write("Whack-a-Mole  Score "..score.."  Time "..math.max(0,math.ceil(tleft)))
local cw=math.max(4,math.min(10,math.floor((W-2)/N)))
local ch=math.max(2,math.min(5,math.floor((H-5)/N)))
local x0=math.floor((W-cw*N)/2)+1
geo={x0=x0,cw=cw,ch=ch}
for r=1,N do for c=1,N do
local i=(r-1)*N+c
local isM=(mole==i)
term.setBackgroundColor(isM and colors.orange or colors.brown)
for k=0,ch-1 do
term.setCursorPos(x0+(c-1)*cw,2+(r-1)*ch+k)
local s=string.rep(" ",cw-1)
if isM and k==math.floor(ch/2) then s=string.rep(" ",math.floor((cw-3)/2)).."^.^"..string.rep(" ",cw-1-math.floor((cw-3)/2)-3) end
term.setTextColor(colors.black) term.write(s)
term.setBackgroundColor(colors.white) term.write(" ")
term.setBackgroundColor(isM and colors.orange or colors.brown)
end
end end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,H)
if state=="over" then term.setTextColor(colors.green) term.write(("Score "..score.."  Best "..best.."  (tap to restart)"):sub(1,W-2))
else term.write(("Misses "..miss):sub(1,W-2)) end
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
start()
local tick=os.startTimer(0.1)
local last=now()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.1)
local t=now()
if state=="play" then
tleft=tleft-(t-last)
if tleft<=0 then state="over" mole=nil if score>best then best=score end HS.set("whack",score) end
if mole and t>hideAt then mole=nil nextMole=t+0.2+math.random()*0.4 end
if not mole and t>=nextMole and state=="play" then
mole=math.random(N*N) hideAt=t+0.6+math.random()*0.6
end
end
last=t
elseif e=="mouse_click" then
if state=="over" then start() last=now()
else
local col=math.floor((b-geo.x0)/geo.cw)+1
local row=math.floor((c-2)/geo.ch)+1
if col>=1 and col<=N and row>=1 and row<=N then
if mole==(row-1)*N+col then score=score+1 mole=nil nextMole=now()+0.15 else miss=miss+1 end
end
end
end
end
]=====]
DATA["apps/typing.lua"]=[=====[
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
]=====]
DATA["apps/mastermind.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local PAL={colors.red,colors.orange,colors.yellow,colors.green,colors.blue,colors.purple}
local code,guesses,cur,state
local hits={}
local function new()
code={} for i=1,4 do code[i]=math.random(#PAL) end
guesses={} cur={} state="play"
end
local function score(g)
local b,w=0,0
local cc,gc={},{}
for i=1,4 do
if g[i]==code[i] then b=b+1 else cc[code[i]]=(cc[code[i]] or 0)+1 gc[g[i]]=(gc[g[i]] or 0)+1 end
end
for k,v in pairs(gc) do w=w+math.min(v,cc[k] or 0) end
return b,w
end
local function check()
if #cur<4 or state~="play" then return end
local g={cur[1],cur[2],cur[3],cur[4]}
local b,w=score(g)
guesses[#guesses+1]={g,b,w}
cur={}
if b==4 then state="won" HS.set("mastermind",#guesses,true) elseif #guesses>=10 then state="lost" end
end
local function add(i) if state=="play" and #cur<4 then cur[#cur+1]=i end end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Mastermind  try "..math.min(10,#guesses+(state=="play" and 1 or 0)).."/10")
local gap=(H>=26) and 1 or 0
local rowsMax=math.max(4,math.min(10,H-9))
local first=math.max(1,#guesses-rowsMax+2)
local y=3
local function row(g,b,w,active)
for i=1,4 do
term.setBackgroundColor((g and g[i]) and PAL[g[i]] or colors.lightGray)
term.setCursorPos(2+(i-1)*4,y) term.write("   ")
end
if b then
local pegs={} for i=1,b do pegs[#pegs+1]=colors.black end for i=1,w do pegs[#pegs+1]=colors.gray end
for i=1,4 do
term.setBackgroundColor(pegs[i] or colors.white) term.setCursorPos(19+(i-1)*2,y) term.write(" ")
end
end
end
for i=first,#guesses do row(guesses[i][1],guesses[i][2],guesses[i][3]) y=y+1+gap end
if state=="play" then row(cur,nil,nil,true) y=y+1+gap end
y=y+1
term.setBackgroundColor(colors.white) term.setTextColor(state=="won" and colors.green or colors.red)
term.setCursorPos(2,y)
if state=="won" then term.write("Cracked it! best "..HS.get("mastermind").." tries") elseif state=="lost" then
term.write("Code: ") for i=1,4 do term.setBackgroundColor(PAL[code[i]]) term.write("  ") term.setBackgroundColor(colors.white) term.write(" ") end
end
local py=H-2
for i,c in ipairs(PAL) do
term.setBackgroundColor(c) term.setCursorPos(2+(i-1)*4,py) term.write("   ")
hits[#hits+1]={2+(i-1)*4,py,4+(i-1)*4,py,function() add(i) end}
end
local x=1
x=btn(x,H,"Check",check,colors.green,colors.white)
x=btn(x,H,"Del",function() cur[#cur]=nil end)
x=btn(x,H,"New",new)
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
new()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="char" then
local n=tonumber(a) if n and n>=1 and n<=6 then add(n) end
elseif e=="key" then
if a==keys.enter then check() elseif a==keys.backspace then cur[#cur]=nil end
end
end
]=====]
DATA["apps/spaceinv.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local px,lives,score,wave,state
local aliens,dir,bullets,bombs,ticks,tickN
local function newWave()
aliens={} dir=1 bullets={} bombs={} ticks=0
local cols=math.max(4,math.min(10,math.floor((W-4)/4)))
local rows=math.min(4,2+math.floor(wave/2))
for r=1,rows do for c=1,cols do aliens[#aliens+1]={x=2+(c-1)*4,y=2+r*2,r=r} end end
tickN=math.max(2,6-wave)
end
local recorded=false
local function reset() px=math.floor(W/2) lives=3 score=0 wave=1 state="play" recorded=false newWave() end
local function fire() if state~="play" then reset() return end if #bullets<3 then bullets[#bullets+1]={x=px,y=H-2} end end
local COL={colors.red,colors.orange,colors.yellow,colors.green}
local function step()
if state~="play" then return end
ticks=ticks+1
for i=#bullets,1,-1 do
local b=bullets[i] b.y=b.y-1
if b.y<2 then table.remove(bullets,i)
else
for j=#aliens,1,-1 do
local a=aliens[j]
if b.y==a.y and b.x>=a.x and b.x<=a.x+2 then
table.remove(aliens,j) table.remove(bullets,i) score=score+10*a.r break
end
end
end
end
for i=#bombs,1,-1 do
local b=bombs[i] b.y=b.y+1
if b.y>=H-1 then
if math.abs(b.x-px)<=1 then lives=lives-1 if lives<=0 then state="over" end end
table.remove(bombs,i)
end
end
if ticks%tickN==0 then
local minx,maxx=1e9,-1e9
for _,a in ipairs(aliens) do minx=math.min(minx,a.x) maxx=math.max(maxx,a.x+2) end
local drop=false
if (dir==1 and maxx>=W-1) or (dir==-1 and minx<=2) then dir=-dir drop=true end
for _,a in ipairs(aliens) do a.x=a.x+(drop and 0 or dir) if drop then a.y=a.y+1 end end
for _,a in ipairs(aliens) do if a.y>=H-3 then state="over" end end
end
if #aliens>0 and math.random()<0.15+wave*0.02 then
local a=aliens[math.random(#aliens)] bombs[#bombs+1]={x=a.x+1,y=a.y+1}
end
if #aliens==0 then wave=wave+1 newWave() end
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setCursorPos(2,1) term.write(("Score "..score.."  Lives "..lives.."  Wave "..wave.."  Best "..math.max(HS.get("spaceinv"),score)):sub(1,W-2))
for _,a in ipairs(aliens) do
term.setBackgroundColor(COL[a.r] or colors.green) term.setCursorPos(a.x,a.y) term.write("   ")
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.yellow)
for _,b in ipairs(bullets) do term.setCursorPos(b.x,b.y) term.write("|") end
term.setTextColor(colors.red)
for _,b in ipairs(bombs) do term.setCursorPos(b.x,b.y) term.write("*") end
term.setBackgroundColor(colors.cyan) term.setCursorPos(px-1,H-1) term.write("   ")
term.setBackgroundColor(colors.black)
if state=="over" then
term.setTextColor(colors.red) term.setCursorPos(math.max(1,math.floor((W-24)/2)),math.floor(H/2)) term.write("GAME OVER - tap to restart")
end
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
reset()
local tick=os.startTimer(0.1)
while true do
draw()
local e,a,b=os.pullEvent()
if e=="timer" and a==tick then step() if state=="over" and not recorded then recorded=true HS.set("spaceinv",score) end tick=os.startTimer(0.1)
elseif e=="key" then
if a==keys.left then px=math.max(2,px-2) elseif a==keys.right then px=math.min(W-1,px+2) elseif a==keys.space then fire() end
elseif e=="mouse_click" then px=math.max(2,math.min(W-1,b)) fire() end
end
]=====]
DATA["apps/blackjack.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local deck,player,dealer,state,msg,money,bet
local hits={}
local SU={"s","h","d","c"}
local RK={"A","2","3","4","5","6","7","8","9","10","J","Q","K"}
local function newDeck()
deck={}
for s=1,4 do for r=1,13 do deck[#deck+1]={r,s} end end
for i=#deck,2,-1 do local j=math.random(i) deck[i],deck[j]=deck[j],deck[i] end
end
local function draw1() if #deck<10 then newDeck() end return table.remove(deck) end
local function val(hand)
local t,aces=0,0
for _,c in ipairs(hand) do
local r=c[1]
if r==1 then t=t+11 aces=aces+1 elseif r>=10 then t=t+10 else t=t+r end
end
while t>21 and aces>0 do t=t-10 aces=aces-1 end
return t
end
local function deal()
if money<bet then money=100 end
newDeck() player={draw1(),draw1()} dealer={draw1(),draw1()} state="play" msg=""
if val(player)==21 then state="done" msg="Blackjack!" money=money+bet*1.5 money=math.floor(money) end
end
local function finish()
while val(dealer)<17 do dealer[#dealer+1]=draw1() end
local p,d=val(player),val(dealer)
state="done"
if p>21 then msg="Bust! -$"..bet money=money-bet
elseif d>21 or p>d then msg="You win! +$"..bet money=money+bet
elseif p==d then msg="Push"
else msg="Dealer wins -$"..bet money=money-bet end
end
local function hit() if state~="play" then return end player[#player+1]=draw1() if val(player)>21 then finish() end end
local function stand() if state=="play" then finish() end end
local function double() if state=="play" and #player==2 and money>=bet*2 then bet=bet*2 player[#player+1]=draw1() if val(player)>21 then finish() else finish() end bet=bet/2 end end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function showHand(y,hand,hideFirst)
local x=2
for i,c in ipairs(hand) do
local label=(hideFirst and i==2) and "??" or (RK[c[1]]..SU[c[2]])
local red=(c[2]==2 or c[2]==3)
term.setBackgroundColor(colors.white) term.setTextColor((hideFirst and i==2) and colors.gray or (red and colors.red or colors.black))
term.setCursorPos(x,y) term.write("["..label.."]")
x=x+#label+3
if x>W-5 then break end
end
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.green) term.setTextColor(colors.white) term.clear()
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.write(string.rep(" ",W))
term.setCursorPos(2,1) HS.set("blackjack",math.floor(money))
term.write("Blackjack   $"..money.."   Bet $"..bet)
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(2,3) term.write("Dealer "..((state=="play") and "?" or val(dealer)))
showHand(4,dealer,state=="play")
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(2,7) term.write("You "..val(player))
showHand(8,player,false)
term.setBackgroundColor(colors.green) term.setTextColor(colors.yellow)
term.setCursorPos(2,11) term.write(msg:sub(1,W-2))
local y=H-1
if state=="play" then
local x=1
x=btn(x,y,"Hit",hit,colors.white)
x=btn(x,y,"Stand",stand,colors.white)
if #player==2 then btn(x,y,"x2",double,colors.white) end
else
local x=1
x=btn(x,y,"Deal",deal,colors.white)
x=btn(x,y,"-$5",function() bet=math.max(5,bet-5) end)
btn(x,y,"+$5",function() bet=math.min(money,bet+5) end)
end
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
money,bet=100,10
newDeck() player,dealer={}, {} state="done" msg="Press Deal"
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="char" then
local k=a:lower()
if k=="h" then hit() elseif k=="s" then stand() elseif k=="d" then if state=="play" then double() else deal() end end
end
end
]=====]
DATA["apps/dino.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local gy,dy,vy,obs,score,speed,state,best
local function reset() dy=0 vy=0 obs={} score=0 speed=1 state="play" end
best=HS.get("dino")*5
local function jump() if state~="play" then reset() return end if dy==0 then vy=1.2 end end
local function step()
if state~="play" then return end
score=score+1
speed=1+score/400
if dy>0 or vy>0 then
dy=dy+vy vy=vy-0.22
if dy<=0 then dy=0 vy=0 end
end
for i=#obs,1,-1 do
obs[i].x=obs[i].x-speed
if obs[i].x<-3 then table.remove(obs,i) end
end
local last=obs[#obs]
if not last or last.x<W-math.random(14,26)-speed*4 then
if math.random()<0.15 then obs[#obs+1]={x=W+1,w=(math.random()<0.3) and 3 or 2,h=(math.random()<0.4) and 3 or 2} end
end
for _,o in ipairs(obs) do
if o.x<=7 and o.x+o.w>=4 and dy<o.h then state="over" if score>best then best=score end HS.set("dino",math.floor(score/5)) end
end
end
local function draw()
W,H=term.getSize()
gy=H-3
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setCursorPos(2,1) term.write("Score "..math.floor(score/5).."  Best "..math.floor(best/5))
term.setBackgroundColor(colors.lightGray)
for x=1,W do term.setCursorPos(x,gy+1) term.write(" ") end
term.setBackgroundColor(colors.brown) term.setCursorPos(1,gy+2) term.write(string.rep(" ",W))
term.setCursorPos(1,gy+3) term.write(string.rep(" ",W))
term.setBackgroundColor(colors.green)
for _,o in ipairs(obs) do
for r=1,o.h do term.setCursorPos(math.floor(o.x),gy+1-r) term.write(string.rep(" ",o.w)) end
end
term.setBackgroundColor(state=="over" and colors.red or colors.gray)
local d=math.floor(dy+0.5)
term.setCursorPos(4,gy-d) term.write("  ") term.setCursorPos(4,gy-d+1) term.write("  ")
term.setBackgroundColor(colors.white) term.setTextColor(colors.red)
if state=="over" then term.setCursorPos(math.max(1,math.floor((W-22)/2)),3) term.write("Game over - tap to retry") end
end
reset()
local tick=os.startTimer(0.07)
while true do
draw()
local e,a=os.pullEvent()
if e=="timer" and a==tick then step() tick=os.startTimer(0.07)
elseif e=="key" and (a==keys.space or a==keys.up) then jump()
elseif e=="mouse_click" then jump() end
end
]=====]
DATA["apps/sokoban.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local LV={
{"####","# .#","#  ###","#*@  #","#  $ #","#  ###","####"},
{"######","#    #","# #@ #","# $* #","# .* #","#    #","######"},
{"  ####","###  ####","#     $ #","# #  #$ #","# . .#@ #","#########"},
{"########","#      #","# .**$@#","#      #","#####  #","    ####"},
{" #######"," #     #"," # .$. #","## $@$ ##","#  .$.  #","#       #","#########"},
}
local lvl=1
local map,px,py,moves,hist,won
local function load(n)
lvl=n
map={} hist={} moves=0 won=false
for y,row in ipairs(LV[n]) do
map[y]={}
for x=1,#row do
local ch=row:sub(x,x)
if ch=="@" then px,py=x,y ch=" " elseif ch=="+" then px,py=x,y ch="." end
map[y][x]=ch
end
end
end
local function checkWin()
for y,row in pairs(map) do for x,ch in pairs(row) do if ch=="$" then return false end end end
return true
end
local function snapshot()
local m={} for y,row in pairs(map) do m[y]={} for x,c in pairs(row) do m[y][x]=c end end
return {m=m,px=px,py=py,moves=moves}
end
local function at(x,y) return map[y] and map[y][x] or "#" end
local function move(dx,dy)
if won then return end
local nx,ny=px+dx,py+dy
local c=at(nx,ny)
if c=="#" or c=="" then return end
if c=="$" or c=="*" then
local bx,by=nx+dx,ny+dy
local b=at(bx,by)
if b~=" " and b~="." then return end
hist[#hist+1]=snapshot()
map[ny][nx]=(c=="*") and "." or " "
map[by][bx]=(b==".") and "*" or "$"
else hist[#hist+1]=snapshot() end
px,py=nx,ny moves=moves+1
if checkWin() then won=true HS.set("sokoban"..lvl,moves,true) end
end
local function undo()
local s=table.remove(hist)
if s then map=s.m px=s.px py=s.py moves=s.moves won=false end
end
local function draw()
W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Sokoban  L"..lvl.."/"..#LV.."  moves "..moves.."  best "..(HS.get("sokoban"..lvl)>0 and HS.get("sokoban"..lvl) or "-"))
local mw=0 for _,row in ipairs(LV[lvl]) do mw=math.max(mw,#row) end
local x0=math.floor((W-mw*2)/2)+1
for y,row in pairs(map) do for x=1,mw do
local c=row[x]
if c and c~="" then
local bg=colors.white
if c=="#" then bg=colors.gray elseif c=="$" then bg=colors.orange elseif c=="*" then bg=colors.green elseif c=="." then bg=colors.lightBlue end
term.setBackgroundColor(bg) term.setCursorPos(x0+(x-1)*2,2+y) term.write("  ")
end
end end
term.setBackgroundColor(colors.red) term.setCursorPos(x0+(px-1)*2,2+py) term.write("()")
term.setBackgroundColor(colors.white) term.setTextColor(won and colors.green or colors.gray)
term.setCursorPos(2,H-1) term.write(won and "Solved!  N = next level" or "U undo  R restart  N/P level")
end
load(1)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="key" then
if a==keys.left then move(-1,0) elseif a==keys.right then move(1,0) elseif a==keys.up then move(0,-1) elseif a==keys.down then move(0,1) end
elseif e=="char" then
local k=a:lower()
if k=="a" then move(-1,0) elseif k=="d" then move(1,0) elseif k=="w" then move(0,-1) elseif k=="s" then move(0,1)
elseif k=="u" then undo() elseif k=="r" then load(lvl)
elseif k=="n" then load(lvl%#LV+1) elseif k=="p" then load((lvl-2)%#LV+1) end
elseif e=="mouse_click" then
local dx,dy=b-(math.floor((W-2*#LV[lvl][1])/2)+1)-(px-1)*2,c-2-py
if won then load(lvl%#LV+1)
elseif math.abs(dx)/2>=math.abs(dy) then move(dx>0 and 1 or -1,0) else move(0,dy>0 and 1 or -1) end
end
end
]=====]
DATA["apps/slots.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local SYM={{"7",colors.red},{"B",colors.black},{"$",colors.green},{"C",colors.orange},{"*",colors.purple},{"@",colors.blue}}
local reels,money,bet,msg,spinning,stopAt
local hits={}
local function roll() return math.random(#SYM) end
reels={1,2,3} money=100 bet=5 msg="Press Spin"
local function pay()
local a,b,c=reels[1],reels[2],reels[3]
if a==b and b==c then
local mult=(a==1) and 50 or 10
money=money+bet*mult msg="JACKPOT! +$"..(bet*mult)
elseif a==b or b==c or a==c then money=money+bet msg="Pair! +$"..bet
else msg="No luck" end
end
local function spin()
if spinning then return end
if money<bet then money=100 msg="Refilled to $100" return end
money=money-bet spinning=true stopAt={os.clock()+1,os.clock()+1.5,os.clock()+2}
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
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) HS.set("slots",math.floor(money))
term.write("Slots   $"..money.."   Bet $"..bet)
local rw=math.max(5,math.min(9,math.floor((W-4)/3)))
local x0=math.floor((W-rw*3-2)/2)+1
for i=1,3 do
local s=SYM[reels[i]]
term.setBackgroundColor(colors.lightGray)
for k=0,4 do term.setCursorPos(x0+(i-1)*(rw+1),4+k) term.write(string.rep(" ",rw)) end
term.setTextColor(s[2]) term.setCursorPos(x0+(i-1)*(rw+1)+math.floor(rw/2),6) term.write(s[1])
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,10) term.write(msg:sub(1,W-2))
local x=1
x=btn(x,H-1,"Spin",spin,colors.green,colors.white)
x=btn(x,H-1,"-",function() bet=math.max(5,bet-5) end)
x=btn(x,H-1,"+",function() bet=math.min(50,bet+5) end)
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
local tick=os.startTimer(0.08)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.08)
if spinning then
local t=os.clock()
local alive=false
for i=1,3 do if t<stopAt[i] then reels[i]=roll() alive=true end end
if not alive then spinning=false pay() end
end
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="key" and a==keys.space then spin() end
end
]=====]
DATA["apps/clicker.lua"]=[=====[
local HS=(fs.exists("/hs.lua") and dofile("/hs.lua")) or {get=function() return 0 end,set=function() end,all=function() return {} end}
local W,H=term.getSize()
local SAVE="/.coin_miner"
local S={coins=0,total=0,power=1,items={0,0,0,0},last=0}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then for k,v in pairs(o) do S[k]=v end end end
local UP={
{"Pickaxe",15,1.15,"+1 per tap",function() S.power=S.power+1 end},
{"Helper",50,1.18,"+1 coin/s",nil,1},
{"Drill",300,1.2,"+6 coin/s",nil,6},
{"Mine",2000,1.22,"+40 coin/s",nil,40},
}
local function cps() return S.items[2]*1+S.items[3]*6+S.items[4]*40 end
local function cost(i) local u=UP[i] return math.floor(u[2]*u[3]^S.items[i]) end
local function nowS() return os.epoch and math.floor(os.epoch("utc")/1000) or os.clock() end
local function save() HS.set("clicker",math.floor(S.total)) local f=fs.open(SAVE,"w") if f then S.last=nowS() f.write(textutils.serialize(S)) f.close() end end
local away=0
if S.last>0 then
away=math.min(nowS()-S.last,3600)
S.coins=S.coins+away*cps() S.total=S.total+away*cps()
end
local hits={}
local function buy(i)
local c=cost(i)
if S.coins>=c then S.coins=S.coins-c S.items[i]=S.items[i]+1 if UP[i][5] then UP[i][5]() end save() end
end
local function fmt(n) n=math.floor(n) if n>=1e6 then return string.format("%.1fM",n/1e6) elseif n>=1e4 then return string.format("%.1fk",n/1e3) end return tostring(n) end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Coin Miner")
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,3) term.write(fmt(S.coins).." coins   "..fmt(cps()).."/s")
local bw=math.min(W-4,16)
local bx=math.floor((W-bw)/2)+1
term.setBackgroundColor(colors.yellow) term.setTextColor(colors.black)
for k=0,3 do term.setCursorPos(bx,5+k) term.write(string.rep(" ",bw)) end
term.setCursorPos(bx+math.floor((bw-7)/2),6) term.write("+"..S.power.." $")
term.setCursorPos(bx+math.floor((bw-5)/2),7) term.write("TAP")
hits[#hits+1]={bx,5,bx+bw-1,8,function() S.coins=S.coins+S.power S.total=S.total+S.power end}
local y=10
for i,u in ipairs(UP) do
if y+1>H then break end
local c=cost(i)
local can=S.coins>=c
term.setBackgroundColor(can and colors.green or colors.lightGray) term.setTextColor(can and colors.white or colors.gray)
term.setCursorPos(2,y) term.write((" "..u[1].." x"..S.items[i].."  "..fmt(c).."$"..string.rep(" ",W)):sub(1,W-2))
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(3,y+1) term.write(u[4])
hits[#hits+1]={2,y,W-1,y,function() buy(i) end}
y=y+2
end
if away>0 then term.setBackgroundColor(colors.white) term.setTextColor(colors.green) term.setCursorPos(2,H) term.write(("Away "..math.floor(away/60).."m: +"..fmt(away*cps())):sub(1,W-2)) end
end
local tick=os.startTimer(0.5)
local ticks=0
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.5)
local g=cps()/2 S.coins=S.coins+g S.total=S.total+g
ticks=ticks+1 if ticks%20==0 then save() away=0 end
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="key" and a==keys.space then S.coins=S.coins+S.power S.total=S.total+S.power
elseif e=="char" and a>="1" and a<="4" then buy(tonumber(a)) end
end
]=====]
DATA["apps/life.lua"]=[=====[
local W,H=term.getSize()
local cw=2
local gw,gh
local g,running,speed,gen
local hits={}
local function size() W,H=term.getSize() gw=math.floor(W/cw) gh=H-3 end
local function clear() size() g={} for y=1,gh do g[y]={} for x=1,gw do g[y][x]=false end end gen=0 end
local function rnd() clear() for y=1,gh do for x=1,gw do g[y][x]=math.random()<0.3 end end end
local function stepG()
local n={}
for y=1,gh do
n[y]={}
for x=1,gw do
local c=0
for dy=-1,1 do for dx=-1,1 do
if dx~=0 or dy~=0 then
local yy=(y+dy-1)%gh+1 local xx=(x+dx-1)%gw+1
if g[yy] and g[yy][xx] then c=c+1 end
end
end end
n[y][x]=(g[y][x] and (c==2 or c==3)) or (not g[y][x] and c==3)
end
end
g=n gen=gen+1
end
local SP={0.5,0.25,0.1,0.05}
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
size() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Life  gen "..gen)
for y=1,gh do for x=1,gw do
term.setBackgroundColor((g[y] and g[y][x]) and colors.green or colors.lightGray)
term.setCursorPos((x-1)*cw+1,y+1) term.write("  ")
end end
local x=1
x=btn(x,H,running and "Stop" or "Run",function() running=not running end,running and colors.red or colors.green,colors.white)
x=btn(x,H,"Step",stepG)
x=btn(x,H,"Rnd",rnd)
x=btn(x,H,"Clr",function() clear() running=false end)
btn(x,H,"x"..speed,function() speed=speed%#SP+1 end)
end
math.randomseed(os.epoch and os.epoch("utc") or os.clock()*1000)
running=false speed=2
clear()
local tick=os.startTimer(SP[speed])
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
if running then stepG() end
tick=os.startTimer(SP[speed])
elseif e=="mouse_click" or e=="mouse_drag" then
local done=false
if e=="mouse_click" then for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() done=true break end end end
if not done then
local x,y=math.floor((b-1)/cw)+1,c-1
if g[y] and g[y][x]~=nil then g[y][x]=(e=="mouse_click") and not g[y][x] or true end
end
elseif e=="key" and a==keys.space then running=not running end
end
]=====]
DATA["apps/habits.lua"]=[=====[
local W,H=term.getSize()
local SAVE="/.habits"
local list={}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then list=o end end
local function save() local f=fs.open(SAVE,"w") f.write(textutils.serialize(list)) f.close() end
local function today() return os.day and os.day() or 1 end
local scroll=0
local hits={}
local function streak(h)
local d=today()
if not h.days[d] then d=d-1 end
local n=0
while h.days[d] do n=n+1 d=d-1 end
return n
end
local function ask(p)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write(p.." ") return read()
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
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Habits  day "..today())
local y=3
if #list==0 then term.setBackgroundColor(colors.white) term.setTextColor(colors.gray) term.setCursorPos(2,3) term.write("No habits yet. Tap + New") end
for i=1+scroll,#list do
if y+1>H-1 then break end
local h=list[i]
local done=h.days[today()]
term.setBackgroundColor(done and colors.green or colors.lightGray) term.setTextColor(done and colors.white or colors.black)
term.setCursorPos(2,y) term.write((" "..(done and "[x] " or "[ ] ")..h.name..string.rep(" ",W)):sub(1,W-6))
hits[#hits+1]={2,y,W-6,y,function() if h.days[today()] then h.days[today()]=nil else h.days[today()]=true end save() end}
term.setBackgroundColor(colors.red) term.setTextColor(colors.white)
term.setCursorPos(W-3,y) term.write(" x ") hits[#hits+1]={W-3,y,W-1,y,function() table.remove(list,i) save() end}
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(3,y+1) term.write("streak "..streak(h).."  ")
for k=6,0,-1 do
local d=today()-k
term.setBackgroundColor(h.days[d] and colors.green or colors.lightGray) term.write(" ")
term.setBackgroundColor(colors.white) term.write(" ")
end
y=y+3
end
btn(1,H,"+ New",function()
local n=ask("Habit name:")
if n and n~="" then list[#list+1]={name=n:sub(1,24),days={}} save() end
end,colors.green,colors.white)
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="mouse_scroll" then scroll=math.max(0,math.min(math.max(0,#list-1),scroll+a)) end
end
]=====]
DATA["apps/budget.lua"]=[=====[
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
]=====]
DATA["apps/flashcards.lua"]=[=====[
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
]=====]
DATA["apps/passgen.lua"]=[=====[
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
]=====]
DATA["apps/events.lua"]=[=====[
local W,H=term.getSize()
local SAVE="/.events"
local list={}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then list=o end end
local function save() local f=fs.open(SAVE,"w") f.write(textutils.serialize(list)) f.close() end
local function today() return os.day and os.day() or 1 end
local hits={}
local function ask(p) term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(1,H) term.clearLine() term.write(p.." ") return read() end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Events  today = day "..today())
table.sort(list,function(a,b) return a.day<b.day end)
for i,e in ipairs(list) do
local y=2+i*2
if y>H-2 then break end
local d=e.day-today()
local s,col
if d==0 then s,col="TODAY",colors.green elseif d>0 then s="in "..d.." day"..(d==1 and "" or "s") col=colors.blue else s=(-d).." day"..(d==-1 and "" or "s").." ago" col=colors.gray end
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(2,y) term.write(e.name:sub(1,W-6))
term.setTextColor(col) term.setCursorPos(3,y+1) term.write(s.."  (day "..e.day..")")
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.red) term.setCursorPos(W-1,y) term.write("x")
hits[#hits+1]={W-1,y,W-1,y,function() table.remove(list,i) save() end}
end
btn(1,H,"+ Event",function()
local n=ask("Name:") if not n or n=="" then return end
local d=ask("Day (number or +N):") or ""
local day
if d:sub(1,1)=="+" then day=today()+(tonumber(d:sub(2)) or 0) else day=tonumber(d) end
if day then list[#list+1]={name=n:sub(1,24),day=day} save() end
end,colors.green,colors.white)
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
end
end
]=====]
DATA["apps/alarm.lua"]=[=====[
local W,H=term.getSize()
local SAVE="/.alarms"
local list={{h=7,m=0,on=false,label="Wake up"}}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" and #o>0 then list=o end end
local function save() local f=fs.open(SAVE,"w") f.write(textutils.serialize(list)) f.close() end
local sp=peripheral.find and peripheral.find("speaker")
local ringing,lastMin=nil,-1
local hits={}
local function nowHM() local t=os.time() local h=math.floor(t) local m=math.floor((t-h)*60) return h,m end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W))
local h,m=nowHM()
term.setCursorPos(2,1) term.write(string.format("Alarm   now %02d:%02d",h,m))
for i,a in ipairs(list) do
local y=2+i*3
if y+1>H-2 then break end
term.setBackgroundColor(a.on and colors.green or colors.lightGray) term.setTextColor(a.on and colors.white or colors.black)
term.setCursorPos(2,y) term.write((" "..string.format("%02d:%02d",a.h,a.m).."  "..(a.on and "ON " or "off").."  "..a.label..string.rep(" ",W)):sub(1,W-2))
hits[#hits+1]={2,y,W-1,y,function() a.on=not a.on save() end}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(2,y+1)
local x=2
local function small(label,fn) term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black) term.setCursorPos(x,y+1) term.write(label) hits[#hits+1]={x,y+1,x+#label-1,y+1,fn} x=x+#label+1 end
small(" h- ",function() a.h=(a.h-1)%24 save() end) small(" h+ ",function() a.h=(a.h+1)%24 save() end)
small(" m- ",function() a.m=(a.m-5)%60 save() end) small(" m+ ",function() a.m=(a.m+5)%60 save() end)
small("x",function() table.remove(list,i) save() end)
end
btn(1,H,"+ Alarm",function() list[#list+1]={h=8,m=0,on=true,label="Alarm"} save() end,colors.green,colors.white)
if ringing then
term.setBackgroundColor(colors.red) term.setTextColor(colors.white)
for r=H-6,H-3 do term.setCursorPos(2,r) term.write(string.rep(" ",W-2)) end
term.setCursorPos(4,H-5) term.write("RING!  "..ringing.label)
term.setCursorPos(4,H-4) term.write("[ Tap to stop ]")
hits={{1,1,W,H,function() ringing=nil end}}
end
end
local tick=os.startTimer(1)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(1)
local h,m=nowHM()
local key=h*60+m
if key~=lastMin then
lastMin=key
for _,al in ipairs(list) do if al.on and al.h==h and al.m==m and not ringing then ringing=al end end
end
if ringing and sp then pcall(sp.playNote,"bell",1,18) end
if ringing and rawget(_G,"phone_notify") then pcall(phone_notify,"Alarm",ringing.label) end
elseif e=="mouse_click" then
for _,hh in ipairs(hits) do if b>=hh[1] and b<=hh[3] and c>=hh[2] and c<=hh[4] then hh[5]() break end end
end
end
]=====]
DATA["apps/redstone.lua"]=[=====[
local W,H=term.getSize()
local SIDES={"top","bottom","left","right","front","back"}
local out={}
local hits={}
local pulses={}
for _,s in ipairs(SIDES) do out[s]=0 end
local function setOut(s,v) out[s]=math.max(0,math.min(15,v)) pcall(redstone.setAnalogOutput,s,out[s]) end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(label) hits[#hits+1]={x,y,x+#label-1,y,fn}
return x+#label+1
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.red) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Redstone Panel")
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,3) term.write("side     out  in")
for i,s in ipairs(SIDES) do
local y=3+i
if y>H then break end
local ok,inp=pcall(redstone.getAnalogInput,s)
if not ok then inp=0 end
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,y) term.write(s)
local x=10
x=btn(x,y," - ",function() setOut(s,out[s]-1) end)
term.setBackgroundColor(out[s]>0 and colors.red or colors.lightGray) term.setTextColor(out[s]>0 and colors.white or colors.black)
term.setCursorPos(x,y) term.write(string.format("%2d",out[s])) x=x+3
x=btn(x,y," + ",function() setOut(s,out[s]+1) end)
x=btn(x,y,"P",function() setOut(s,15) pulses[s]=os.clock()+1 end,colors.orange,colors.white)
term.setBackgroundColor(inp>0 and colors.green or colors.lightGray) term.setTextColor(inp>0 and colors.white or colors.black)
term.setCursorPos(x+1,y) term.write(string.format("%2d",inp))
end
btn(2,H-1," All off ",function() for _,s in ipairs(SIDES) do setOut(s,0) end end,colors.gray,colors.white)
end
local tick=os.startTimer(0.25)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.25)
for s,t in pairs(pulses) do if os.clock()>=t then setOut(s,0) pulses[s]=nil end end
elseif e=="redstone" then
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
end
end
]=====]
DATA["apps/diskuse.lua"]=[=====[
local W,H=term.getSize()
local path="/"
local rows={}
local hits={}
local free=fs.getFreeSpace("/")
local function size(p)
if fs.isDir(p) then
local t=0
local ok,l=pcall(fs.list,p)
if not ok then return 0 end
for _,n in ipairs(l) do t=t+size(fs.combine(p,n)) end
return t
end
return fs.getSize(p)
end
local function scan()
rows={}
local ok,l=pcall(fs.list,path)
if not ok then return end
for _,n in ipairs(l) do
local p=fs.combine(path,n)
if p~="rom" then rows[#rows+1]={name=n,path=p,dir=fs.isDir(p),size=size(p)} end
end
table.sort(rows,function(a,b) return a.size>b.size end)
end
local function fmt(n) if n>=1048576 then return string.format("%.1f MB",n/1048576) elseif n>=1024 then return string.format("%.1f KB",n/1024) end return n.." B" end
local scroll=0
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write(("Disk  "..path):sub(1,W-2))
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,2) term.write(("Free: "..fmt(free)):sub(1,W-2))
local y=3
if path~="/" then
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black) term.setCursorPos(2,y) term.write(" .. "..string.rep(" ",W-8))
hits[#hits+1]={2,y,W-1,y,function() path=fs.getDir(path) if path=="" then path="/" end scroll=0 scan() end}
y=y+1
end
local maxs=1 for _,r in ipairs(rows) do maxs=math.max(maxs,r.size) end
for i=1+scroll,#rows do
if y>H-1 then break end
local r=rows[i]
local bw=math.max(1,math.floor((W-4)*r.size/maxs))
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,y) term.write(((r.dir and "/" or "")..r.name.."  "..fmt(r.size)):sub(1,W-2))
term.setBackgroundColor(r.dir and colors.blue or colors.cyan) term.setCursorPos(2,y+1) term.write(string.rep(" ",bw))
if r.dir then hits[#hits+1]={2,y,W-1,y+1,function() path=r.path scroll=0 scan() end} end
y=y+2
end
end
scan()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="mouse_scroll" then scroll=math.max(0,math.min(math.max(0,#rows-1),scroll+a))
elseif e=="key" and a==keys.f5 then free=fs.getFreeSpace("/") scan() end
end
]=====]
DATA["apps/journal.lua"]=[=====[
local W,H=term.getSize()
local SAVE="/.journal"
local list={}
if fs.exists(SAVE) then local f=fs.open(SAVE,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then list=o end end
local function save() local f=fs.open(SAVE,"w") f.write(textutils.serialize(list)) f.close() end
local hits={}
local scroll=0
local function ask(p) term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(1,H) term.clearLine() term.write(p.." ") return read() end
local function wrap(s,n) local out,line={},"" for w in s:gmatch("%S+") do if line~="" and #line+1+#w>n then out[#out+1]=line line=w else line=(line=="" and w or line.." "..w) end end if line~="" then out[#out+1]=line end return out end
local function btn(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
return x+#label+2
end
local function draw()
W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Journal  ("..#list.." entries)")
local lines={}
for i,e in ipairs(list) do
lines[#lines+1]={("Day "..e.day),colors.blue,i}
for _,l in ipairs(wrap(e.text,W-4)) do lines[#lines+1]={"  "..l,colors.black} end
lines[#lines+1]={"",colors.black}
end
scroll=math.max(0,math.min(scroll,math.max(0,#lines-(H-3))))
for i=1,H-3 do
local l=lines[scroll+i]
if not l then break end
term.setBackgroundColor(colors.white) term.setTextColor(l[2]) term.setCursorPos(2,i+1) term.write(l[1]:sub(1,W-4))
if l[3] then term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.red) term.setCursorPos(W-1,i+1) term.write("x") hits[#hits+1]={W-1,i+1,W-1,i+1,function() table.remove(list,l[3]) save() end} end
end
btn(1,H,"+ Entry",function()
local t=ask("Today:") if t and t~="" then table.insert(list,1,{day=os.day and os.day() or 0,text=t}) save() end
end,colors.green,colors.white)
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="mouse_scroll" then scroll=scroll+a end
end
]=====]
DATA["apps/scicalc.lua"]=[=====[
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
]=====]
DATA["apps/quiz.lua"]=[=====[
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
]=====]
DATA["apps/tttmp.lua"]=[=====[
local PROTO="webos-game"
local myName=os.getComputerLabel() or ("Computer "..os.getComputerID())
local peer,role
local function lobby(GAME,TITLE)
local online=false
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then if not rednet.isOpen(n) then pcall(rednet.open,n) end online=true end
end
local mode,hosts,target=nil,{},nil
local hits={}
local tick=os.startTimer(1)
while true do
local W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write((TITLE.." (2 players)"):sub(1,W-2))
local function b(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
if not online then term.setCursorPos(2,3) term.write("No modem found!") end
if not mode then
b(2,5,"Host a game",function() mode="host" end,colors.green,colors.white)
b(2,7,"Join a game",function() mode="join" end,colors.blue,colors.white)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,10) term.write("Both computers need a modem.")
elseif mode=="host" then
term.setCursorPos(2,4) term.write("Waiting for a player...")
term.setCursorPos(2,5) term.write("(you are "..myName..")")
b(2,8,"Cancel",function() mode=nil end)
else
term.setCursorPos(2,3) term.write("Searching for games...")
local y=5
for id,name in pairs(hosts) do
b(2,y,name:sub(1,W-8).." #"..id,function() target=id rednet.send(id,{t="join",g=GAME},PROTO) end,colors.green,colors.white)
y=y+2
end
b(2,H-1,"Back",function() mode=nil hosts={} end)
end
local e,a,bb,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(1)
if online and mode=="host" then pcall(rednet.broadcast,{t="host",g=GAME,name=myName},PROTO)
elseif online and mode=="join" then pcall(rednet.broadcast,{t="find",g=GAME},PROTO) hosts={} end
elseif e=="rednet_message" and c==PROTO and type(bb)=="table" and bb.g==GAME then
if bb.t=="find" and mode=="host" then pcall(rednet.send,a,{t="host",g=GAME,name=myName},PROTO)
elseif bb.t=="host" and mode=="join" then hosts[a]=bb.name or ("#"..a)
elseif bb.t=="join" and mode=="host" then pcall(rednet.send,a,{t="start",g=GAME},PROTO) peer=a role=1 return true
elseif bb.t=="start" and mode=="join" and a==target then peer=a role=2 return true end
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if bb>=h[1] and bb<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
end
end
end
local function send(t,GAME) t.g=GAME pcall(rednet.send,peer,t,PROTO) end
local GAME="tttmp"
local board,turn,over,msg,starter
local me
local LINES={{1,2,3},{4,5,6},{7,8,9},{1,4,7},{2,5,8},{3,6,9},{1,5,9},{3,5,7}}
local function newG() board={} for i=1,9 do board[i]=0 end turn=starter over=false msg="" end
local function winner()
for _,l in ipairs(LINES) do local a=board[l[1]] if a~=0 and a==board[l[2]] and a==board[l[3]] then return a end end
for i=1,9 do if board[i]==0 then return nil end end
return 0
end
local function place(i,p)
if over or board[i]~=0 or turn~=p then return false end
board[i]=p
local w=winner()
if w~=nil then over=true msg=(w==0) and "Draw" or ((w==me) and "You win!" or "You lose") else turn=3-turn end
return true
end
local geo={}
local function draw()
local W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Tic-Tac-Toe  you are "..(me==1 and "X" or "O"))
local cw=math.max(4,math.min(8,math.floor((W-4)/3)))
local ch=math.max(2,math.min(4,math.floor((H-7)/3)))
local x0=math.floor((W-cw*3-2)/2)+1
geo={x0=x0,cw=cw,ch=ch}
for i=1,9 do
local r,c=math.floor((i-1)/3),(i-1)%3
local v=board[i]
term.setBackgroundColor(v==0 and colors.lightGray or (v==1 and colors.red or colors.blue))
term.setTextColor(colors.white)
for k=0,ch-1 do
term.setCursorPos(x0+c*(cw+1),3+r*(ch+1)+k)
local s=string.rep(" ",cw)
if k==math.floor(ch/2) and v~=0 then s=string.rep(" ",math.floor((cw-1)/2))..(v==1 and "X" or "O")..string.rep(" ",cw-1-math.floor((cw-1)/2)) end
term.write(s)
end
end
term.setBackgroundColor(colors.white) term.setTextColor(over and colors.green or colors.gray)
term.setCursorPos(2,H-2) term.write((over and msg or (turn==me and "Your turn" or "Opponent's turn")):sub(1,W-2))
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(2,H) term.write(" New game ")
end
if lobby(GAME,"Tic-Tac-Toe") then
me=role starter=1 newG()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local W,H=term.getSize()
local col=math.floor((b-geo.x0)/(geo.cw+1))
local row=math.floor((c-3)/(geo.ch+1))
if c==H and b>=2 and b<=11 then starter=3-starter newG() send({t="new",s=starter},GAME)
elseif col>=0 and col<=2 and row>=0 and row<=2 then
local i=row*3+col+1
if place(i,me) then send({t="move",i=i},GAME) end
end
elseif e=="rednet_message" and a==peer and c==PROTO and type(b)=="table" and b.g==GAME then
if b.t=="move" then place(b.i,3-me) elseif b.t=="new" then starter=b.s newG() end
end
end
end
]=====]
DATA["apps/reversimp.lua"]=[=====[
local PROTO="webos-game"
local myName=os.getComputerLabel() or ("Computer "..os.getComputerID())
local peer,role
local function lobby(GAME,TITLE)
local online=false
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then if not rednet.isOpen(n) then pcall(rednet.open,n) end online=true end
end
local mode,hosts,target=nil,{},nil
local hits={}
local tick=os.startTimer(1)
while true do
local W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write((TITLE.." (2 players)"):sub(1,W-2))
local function b(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
if not online then term.setCursorPos(2,3) term.write("No modem found!") end
if not mode then
b(2,5,"Host a game",function() mode="host" end,colors.green,colors.white)
b(2,7,"Join a game",function() mode="join" end,colors.blue,colors.white)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,10) term.write("Both computers need a modem.")
elseif mode=="host" then
term.setCursorPos(2,4) term.write("Waiting for a player...")
term.setCursorPos(2,5) term.write("(you are "..myName..")")
b(2,8,"Cancel",function() mode=nil end)
else
term.setCursorPos(2,3) term.write("Searching for games...")
local y=5
for id,name in pairs(hosts) do
b(2,y,name:sub(1,W-8).." #"..id,function() target=id rednet.send(id,{t="join",g=GAME},PROTO) end,colors.green,colors.white)
y=y+2
end
b(2,H-1,"Back",function() mode=nil hosts={} end)
end
local e,a,bb,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(1)
if online and mode=="host" then pcall(rednet.broadcast,{t="host",g=GAME,name=myName},PROTO)
elseif online and mode=="join" then pcall(rednet.broadcast,{t="find",g=GAME},PROTO) hosts={} end
elseif e=="rednet_message" and c==PROTO and type(bb)=="table" and bb.g==GAME then
if bb.t=="find" and mode=="host" then pcall(rednet.send,a,{t="host",g=GAME,name=myName},PROTO)
elseif bb.t=="host" and mode=="join" then hosts[a]=bb.name or ("#"..a)
elseif bb.t=="join" and mode=="host" then pcall(rednet.send,a,{t="start",g=GAME},PROTO) peer=a role=1 return true
elseif bb.t=="start" and mode=="join" and a==target then peer=a role=2 return true end
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if bb>=h[1] and bb<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
end
end
end
local function send(t,GAME) t.g=GAME pcall(rednet.send,peer,t,PROTO) end
local GAME="reversimp"
local B={}
local turn,over,msg,me
local DIRS={{1,0},{-1,0},{0,1},{0,-1},{1,1},{1,-1},{-1,1},{-1,-1}}
local function newG()
for r=1,8 do B[r]={} for c=1,8 do B[r][c]=0 end end
B[4][4]=2 B[5][5]=2 B[4][5]=1 B[5][4]=1
turn=1 over=false msg=""
end
local function flips(r,c,p)
if B[r][c]~=0 then return nil end
local out={}
for _,d in ipairs(DIRS) do
local rr,cc=r+d[1],c+d[2]
local line={}
while rr>=1 and rr<=8 and cc>=1 and cc<=8 and B[rr][cc]==3-p do line[#line+1]={rr,cc} rr,cc=rr+d[1],cc+d[2] end
if #line>0 and rr>=1 and rr<=8 and cc>=1 and cc<=8 and B[rr][cc]==p then for _,f in ipairs(line) do out[#out+1]=f end end
end
if #out==0 then return nil end
return out
end
local function moves(p)
local m={}
for r=1,8 do for c=1,8 do local f=flips(r,c,p) if f then m[#m+1]={r,c,f} end end end
return m
end
local function count() local a,b=0,0 for r=1,8 do for c=1,8 do if B[r][c]==1 then a=a+1 elseif B[r][c]==2 then b=b+1 end end end return a,b end
local function after(p)
if #moves(3-p)>0 then turn=3-p msg=""
elseif #moves(p)>0 then turn=p msg=(p==me) and "Opponent passes" or "You pass"
else
over=true
local a,b=count()
local mine=(me==1) and a or b local theirs=(me==1) and b or a
msg=(mine>theirs) and ("You win "..mine.."-"..theirs) or ((mine<theirs) and ("You lose "..mine.."-"..theirs) or "Draw")
end
end
local function play(r,c,p)
if over or turn~=p then return false end
local f=flips(r,c,p)
if not f then return false end
B[r][c]=p for _,x in ipairs(f) do B[x[1]][x[2]]=p end
after(p)
return true
end
local geo={}
local function draw()
local W,H=term.getSize()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("Reversi  you are "..(me==1 and "black" or "white"))
local a,b=count()
local cw=math.max(2,math.min(6,math.floor((W-1)/8)))
local ch=(H>=24) and 2 or 1
local x0=math.floor((W-cw*8)/2)+1
local mv=(turn==me and not over) and moves(me) or {}
local ok={} for _,m in ipairs(mv) do ok[m[1]*10+m[2]]=true end
for r=1,8 do for c=1,8 do
local v=B[r][c]
local bg=(v==1) and colors.black or ((v==2) and colors.white or ((r+c)%2==0 and colors.green or colors.lime))
for k=0,ch-1 do
term.setBackgroundColor(bg) term.setTextColor(colors.gray)
term.setCursorPos(x0+(c-1)*cw,3+(r-1)*ch+k)
local s=string.rep(" ",cw)
if v==0 and ok[r*10+c] and k==0 then s=string.rep(" ",math.floor((cw-1)/2)).."."..string.rep(" ",cw-1-math.floor((cw-1)/2)) end
term.write(s)
end
end end
geo={x0=x0,cw=cw,ch=ch}
term.setBackgroundColor(colors.white) term.setTextColor(over and colors.green or colors.gray)
term.setCursorPos(2,3+8*ch+1) term.write(((over and msg) or (msg~="" and msg) or (turn==me and "Your turn" or "Opponent's turn")):sub(1,W-2))
term.setTextColor(colors.gray) term.setCursorPos(2,3+8*ch+2) term.write("B:"..a.."  W:"..b)
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(2,3+8*ch+4) term.write(" New game ")
end
if lobby(GAME,"Reversi") then
me=role newG()
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="mouse_click" then
local r=math.floor((c-3)/geo.ch)+1
local col=math.floor((b-geo.x0)/geo.cw)+1
if r>=1 and r<=8 and col>=1 and col<=8 then
if play(r,col,me) then send({t="move",r=r,c=col},GAME) end
elseif c==3+8*geo.ch+4 and b>=2 and b<=11 then newG() send({t="new"},GAME) end
elseif e=="rednet_message" and a==peer and c==PROTO and type(b)=="table" and b.g==GAME then
if b.t=="move" then play(b.r,b.c,3-me) elseif b.t=="new" then newG() end
end
end
end
]=====]
DATA["apps/rps.lua"]=[=====[
local PROTO="webos-game"
local myName=os.getComputerLabel() or ("Computer "..os.getComputerID())
local peer,role
local function lobby(GAME,TITLE)
local online=false
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then if not rednet.isOpen(n) then pcall(rednet.open,n) end online=true end
end
local mode,hosts,target=nil,{},nil
local hits={}
local tick=os.startTimer(1)
while true do
local W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write((TITLE.." (2 players)"):sub(1,W-2))
local function b(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
if not online then term.setCursorPos(2,3) term.write("No modem found!") end
if not mode then
b(2,5,"Host a game",function() mode="host" end,colors.green,colors.white)
b(2,7,"Join a game",function() mode="join" end,colors.blue,colors.white)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,10) term.write("Both computers need a modem.")
elseif mode=="host" then
term.setCursorPos(2,4) term.write("Waiting for a player...")
term.setCursorPos(2,5) term.write("(you are "..myName..")")
b(2,8,"Cancel",function() mode=nil end)
else
term.setCursorPos(2,3) term.write("Searching for games...")
local y=5
for id,name in pairs(hosts) do
b(2,y,name:sub(1,W-8).." #"..id,function() target=id rednet.send(id,{t="join",g=GAME},PROTO) end,colors.green,colors.white)
y=y+2
end
b(2,H-1,"Back",function() mode=nil hosts={} end)
end
local e,a,bb,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(1)
if online and mode=="host" then pcall(rednet.broadcast,{t="host",g=GAME,name=myName},PROTO)
elseif online and mode=="join" then pcall(rednet.broadcast,{t="find",g=GAME},PROTO) hosts={} end
elseif e=="rednet_message" and c==PROTO and type(bb)=="table" and bb.g==GAME then
if bb.t=="find" and mode=="host" then pcall(rednet.send,a,{t="host",g=GAME,name=myName},PROTO)
elseif bb.t=="host" and mode=="join" then hosts[a]=bb.name or ("#"..a)
elseif bb.t=="join" and mode=="host" then pcall(rednet.send,a,{t="start",g=GAME},PROTO) peer=a role=1 return true
elseif bb.t=="start" and mode=="join" and a==target then peer=a role=2 return true end
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if bb>=h[1] and bb<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
end
end
end
local function send(t,GAME) t.g=GAME pcall(rednet.send,peer,t,PROTO) end
local GAME="rps"
local NAMES={"Rock","Paper","Scissors"}
local my,their,inbox,round,score,msg,resolveAt,matchOver
local hits={}
local function beats(a,b) return (a==1 and b==3) or (a==2 and b==1) or (a==3 and b==2) end
local function newMatch() my=nil their=nil inbox={} round=1 score={0,0} msg="Pick one" resolveAt=nil matchOver=false end
local function try()
if my and their and not resolveAt then
if my==their then msg="Draw: both "..NAMES[my]
elseif beats(my,their) then score[1]=score[1]+1 msg=NAMES[my].." beats "..NAMES[their]
else score[2]=score[2]+1 msg=NAMES[their].." beats "..NAMES[my] end
resolveAt=os.clock()+2
end
end
local function pick(v)
if my or matchOver then return end
my=v send({t="pick",v=v,n=round},GAME)
msg="Waiting for opponent..."
try()
end
local function draw()
local W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write("RPS  You "..score[1].." - "..score[2].." Opponent")
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,3) term.write("Round "..round)
term.setTextColor(colors.gray) term.setCursorPos(2,5) term.write(msg:sub(1,W-2))
if resolveAt then
term.setTextColor(colors.black) term.setCursorPos(2,7) term.write("You: "..NAMES[my])
term.setCursorPos(2,8) term.write("Them: "..NAMES[their])
end
local bw=math.max(8,math.min(10,math.floor((W-2)/3)))
for i=1,3 do
local x=2+(i-1)*bw
term.setBackgroundColor(my==i and colors.blue or colors.lightGray) term.setTextColor(my==i and colors.white or colors.black)
for k=0,2 do term.setCursorPos(x,10+k) term.write(string.rep(" ",bw-1)) end
term.setCursorPos(x+math.floor((bw-1-#NAMES[i])/2),11) term.write(NAMES[i])
hits[#hits+1]={x,10,x+bw-2,12,function() pick(i) end}
end
if matchOver then
term.setBackgroundColor(colors.white) term.setTextColor(score[1]>score[2] and colors.green or colors.red)
term.setCursorPos(2,14) term.write(score[1]>score[2] and "You won the match!" or "You lost the match")
term.setBackgroundColor(colors.green) term.setTextColor(colors.white) term.setCursorPos(2,16) term.write(" New match ")
hits[#hits+1]={2,16,12,16,function() newMatch() send({t="new"},GAME) end}
end
end
if lobby(GAME,"Rock Paper Scissors") then
newMatch()
local tick=os.startTimer(0.2)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(0.2)
if resolveAt and os.clock()>=resolveAt then
resolveAt=nil my=nil their=nil round=round+1 msg="Pick one"
if score[1]>=3 or score[2]>=3 then matchOver=true msg="Match over" end
their=inbox[round] if their then end
end
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if b>=h[1] and b<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
elseif e=="char" and a>="1" and a<="3" then pick(tonumber(a))
elseif e=="rednet_message" and a==peer and c==PROTO and type(b)=="table" and b.g==GAME then
if b.t=="pick" then
if b.n==round then their=b.v try() else inbox[b.n]=b.v end
elseif b.t=="new" then newMatch() end
end
end
end
]=====]
DATA["apps/wordlemp.lua"]=[=====[
local PROTO="webos-game"
local myName=os.getComputerLabel() or ("Computer "..os.getComputerID())
local peer,role
local function lobby(GAME,TITLE)
local online=false
for _,n in ipairs(peripheral.getNames()) do
if peripheral.getType(n)=="modem" then if not rednet.isOpen(n) then pcall(rednet.open,n) end online=true end
end
local mode,hosts,target=nil,{},nil
local hits={}
local tick=os.startTimer(1)
while true do
local W,H=term.getSize() hits={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,1) term.write(string.rep(" ",W)) term.setCursorPos(2,1) term.write((TITLE.." (2 players)"):sub(1,W-2))
local function b(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.lightGray) term.setTextColor(fg or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ") hits[#hits+1]={x,y,x+#label+1,y,fn}
end
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
if not online then term.setCursorPos(2,3) term.write("No modem found!") end
if not mode then
b(2,5,"Host a game",function() mode="host" end,colors.green,colors.white)
b(2,7,"Join a game",function() mode="join" end,colors.blue,colors.white)
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(2,10) term.write("Both computers need a modem.")
elseif mode=="host" then
term.setCursorPos(2,4) term.write("Waiting for a player...")
term.setCursorPos(2,5) term.write("(you are "..myName..")")
b(2,8,"Cancel",function() mode=nil end)
else
term.setCursorPos(2,3) term.write("Searching for games...")
local y=5
for id,name in pairs(hosts) do
b(2,y,name:sub(1,W-8).." #"..id,function() target=id rednet.send(id,{t="join",g=GAME},PROTO) end,colors.green,colors.white)
y=y+2
end
b(2,H-1,"Back",function() mode=nil hosts={} end)
end
local e,a,bb,c=os.pullEvent()
if e=="timer" and a==tick then
tick=os.startTimer(1)
if online and mode=="host" then pcall(rednet.broadcast,{t="host",g=GAME,name=myName},PROTO)
elseif online and mode=="join" then pcall(rednet.broadcast,{t="find",g=GAME},PROTO) hosts={} end
elseif e=="rednet_message" and c==PROTO and type(bb)=="table" and bb.g==GAME then
if bb.t=="find" and mode=="host" then pcall(rednet.send,a,{t="host",g=GAME,name=myName},PROTO)
elseif bb.t=="host" and mode=="join" then hosts[a]=bb.name or ("#"..a)
elseif bb.t=="join" and mode=="host" then pcall(rednet.send,a,{t="start",g=GAME},PROTO) peer=a role=1 return true
elseif bb.t=="start" and mode=="join" and a==target then peer=a role=2 return true end
elseif e=="mouse_click" then
for _,h in ipairs(hits) do if bb>=h[1] and bb<=h[3] and c>=h[2] and c<=h[4] then h[5]() break end end
end
end
end
local function send(t,GAME) t.g=GAME pcall(rednet.send,peer,t,PROTO) end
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
local GAME="wordlemp"
local oppN,oppDone
local function new() guesses={} cur="" state="play" msg="" keyst={} oppN=nil oppDone=nil end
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
send({t="prog",n=#guesses},GAME)
if state=="won" then send({t="done",win=true},GAME) elseif state=="lost" then send({t="done",win=false},GAME) end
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
local m=(state~="play") and (msg..((state=="lost" or state=="won") and "  (host taps to restart)" or "")) or ((oppN and ("Opponent: "..oppN.."/6")) or msg)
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
local function hostStart()
target=list[math.random(#list)] new() send({t="word",w=target},GAME)
end
if lobby(GAME,"Wordle Race") then
if role==1 then hostStart()
else
new()
while true do
local e,a,b,c=os.pullEvent()
if e=="rednet_message" and a==peer and c==PROTO and type(b)=="table" and b.g==GAME and b.t=="word" then target=b.w new() break end
end
end
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="char" then
if a:match("%a") then typeLetter(a:lower()) end
elseif e=="rednet_message" and a==peer and c==PROTO and type(b)=="table" and b.g==GAME then
if b.t=="word" then target=b.w new()
elseif b.t=="prog" then oppN=b.n
elseif b.t=="done" then
oppDone=b
if b.win and state=="play" then state="lost" msg="Opponent solved it! It was "..target:upper()
elseif not b.win and state=="lost" then msg="Nobody got it: "..target:upper() end
end
elseif e=="key" then
if a==keys.backspace then back()
elseif a==keys.enter then if state=="play" then submit() elseif role==1 then hostStart() end end
elseif e=="mouse_click" then
if state~="play" then if role==1 then hostStart() end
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
end
]=====]
DATA["apps/store.lua"]=[=====[
-- WebOS Store (Microsoft Store style) + System Updater
local W,H=term.getSize()
local args={...}
local CFGF,REGF,VERF,DONEF="/.webos_store_cfg","/.webos_store_apps","/.webos_version","/.webos_store_done"
local PBKEY="0ec2eb25b6166c0c27a394ae118ad829"
local PENDF="/.webos_store_pending"
local DBFILE,VERFILE,INSTFILE="store.db","version.txt","install.lua"

local function rd(p)
  if not fs.exists(p) or fs.isDir(p) then return nil end
  local f=fs.open(p,"rb") if not f then return nil end
  local s=f.readAll() f.close() return s
end
local function wr(p,s)
  local f=fs.open(p,"wb") if not f then return false end
  f.write(s) f.close() return true
end
local function rdt(p) local s=rd(p) local t=s and textutils.unserialize(s) return type(t)=="table" and t or {} end
local function wrt(p,t) return wr(p,textutils.serialize(t)) end

local cfg=rdt(CFGF)
local reg=rdt(REGF)
local done=rdt(DONEF)
local pend=rdt(PENDF)
local remoteTopic=nil
local function topicOf() return (type(cfg.topic)=="string" and cfg.topic~="" and cfg.topic) or remoteTopic end
local function saveCfg() wrt(CFGF,cfg) end
local function saveReg() wrt(REGF,reg) end
local function saveDone() wrt(DONEF,done) end
local function tokenSet() return type(cfg.token)=="string" and cfg.token~="" end
local function siteOk() return type(cfg.site)=="string" and cfg.site:match("^https?://") ~= nil end
local function ghOk()
  return type(cfg.user)=="string" and cfg.user~="" and cfg.user~="YOUR_GITHUB_USER"
     and type(cfg.repo)=="string" and cfg.repo~="" and cfg.repo~="YOUR_REPO"
end
local function repoOk() return siteOk() or ghOk() end
local function localVer() local s=rd(VERF) return (s and s:match("[%d%.]+")) or "0" end
local function stamp() return tostring(math.floor(os.epoch and os.epoch("utc") or os.time()*1000)) end
local function raw(path)
  if siteOk() then return (cfg.site:gsub("/+$",""))..'/'..path.."?nocache="..stamp() end
  return "https://raw.githubusercontent.com/"..cfg.user.."/"..cfg.repo.."/"..(cfg.branch or "main").."/"..path.."?nocache="..stamp()
end
local function rescan() if _G.webos_rescan then pcall(_G.webos_rescan) end end

-- ---------------------------------------------------------------- helpers
local B64="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64enc(s)
  local out={}
  for i=1,#s,3 do
    local a,b,c=s:byte(i,i+2)
    local n=a*65536+(b or 0)*256+(c or 0)
    local c1,c2,c3,c4=math.floor(n/262144)%64,math.floor(n/4096)%64,math.floor(n/64)%64,n%64
    out[#out+1]=B64:sub(c1+1,c1+1)..B64:sub(c2+1,c2+1)..(b and B64:sub(c3+1,c3+1) or "=")..(c and B64:sub(c4+1,c4+1) or "=")
  end
  return table.concat(out)
end
local function b64dec(s)
  s=s:gsub("\\n",""):gsub("[^%w%+/]","")
  local rev={}
  for i=1,64 do rev[B64:sub(i,i)]=i-1 end
  local out={}
  for i=1,#s,4 do
    local a,b,c,d=rev[s:sub(i,i)],rev[s:sub(i+1,i+1)],rev[s:sub(i+2,i+2)],rev[s:sub(i+3,i+3)]
    if not (a and b) then break end
    local n=a*262144+b*4096+(c or 0)*64+(d or 0)
    out[#out+1]=string.char(math.floor(n/65536)%256)
    if c then out[#out+1]=string.char(math.floor(n/256)%256) end
    if d then out[#out+1]=string.char(n%256) end
  end
  return table.concat(out)
end
local function urlenc(s) return (tostring(s):gsub("[^%w%-%._~]",function(c) return string.format("%%%02X",c:byte()) end)) end
local function jesc(s) return (tostring(s):gsub('[\\"]','\\%0'):gsub("%c"," ")) end
local function nopipe(s) return (tostring(s):gsub("|","/")) end
local function vparts(v) local t={} for n in tostring(v):gmatch("%d+") do t[#t+1]=tonumber(n) end return t end
local function newer(a,b)
  local x,y=vparts(a),vparts(b)
  for i=1,math.max(#x,#y) do
    local p,q=x[i] or 0,y[i] or 0
    if p~=q then return p>q end
  end
  return false
end
local function cleanId(s) return ((tostring(s or ""):lower():gsub("%.lua$",""):gsub("[^%w_]","_"))) end
local function normCat(s) s=tostring(s or ""):lower() if s:sub(1,1)=="g" then return "game" end return "app" end
local function catLabel(e) return (e.cat=="game") and "Game" or "App" end

-- ---------------------------------------------------------------- http
local function fetch(url,method,headers,body,timeout)
  if not http then return nil,"HTTP API is disabled" end
  local s,ok,err=pcall(http.request,{url=url,method=method,headers=headers,body=body,binary=true})
  if not s then return nil,tostring(ok) end
  if ok==false then return nil,tostring(err) end
  local timer=os.startTimer(timeout or 25)
  while true do
    local e,a,b,c=os.pullEvent()
    if e=="http_success" and a==url then
      os.cancelTimer(timer)
      local data=b.readAll() or "" local code=b.getResponseCode and b.getResponseCode() or 200 b.close()
      return data,code
    elseif e=="http_failure" and a==url then
      os.cancelTimer(timer)
      local data,code
      if type(c)=="table" then data=c.readAll() code=c.getResponseCode and c.getResponseCode() or nil c.close() end
      return nil,tostring(b),code,data
    elseif e=="timer" and a==timer then
      return nil,"timeout"
    end
  end
end

local function pbUpload(name,code)
  local body="api_option=paste&api_dev_key="..PBKEY.."&api_paste_format=lua&api_paste_name="..urlenc(name).."&api_paste_code="..urlenc(code)
  local res,err,_,eb=fetch("https://pastebin.com/api/api_post.php","POST",{["Content-Type"]="application/x-www-form-urlencoded"},body,40)
  if not res then return nil,tostring(err)..(eb and (" "..eb:sub(1,50)) or "") end
  local id=res:match("pastebin%.com/(%w+)")
  if not id then return nil,res:sub(1,60) end
  return id
end

local function ghHeaders()
  return {Authorization="Bearer "..tostring(cfg.token),Accept="application/vnd.github+json",
    ["User-Agent"]="WebOS-Store",["Content-Type"]="application/json",["X-GitHub-Api-Version"]="2022-11-28"}
end
local function apiUrl() return "https://api.github.com/repos/"..cfg.user.."/"..cfg.repo.."/contents/"..DBFILE end
local function ghError(err,eb)
  local m=eb and eb:match('"message"%s*:%s*"([^"]*)"')
  return "GitHub: "..tostring(m or err)
end

-- add / update an entry in store.db on GitHub; returns version or nil,err
local function publish(e)
  if not ghOk() then return nil,"Set GitHub user + repo in Settings" end
  if not tokenSet() then return nil,"No GitHub token (Settings tab)" end
  local br=cfg.branch or "main"
  local body,err,code,eb=fetch(apiUrl().."?ref="..urlenc(br),"GET",ghHeaders())
  local db,sha={apps={}},nil
  if body then
    sha=body:match('"sha"%s*:%s*"(%x+)"')
    local c=body:match('"content"%s*:%s*"([^"]*)"')
    if c then
      local t=textutils.unserialize(b64dec(c))
      if type(t)=="table" and type(t.apps)=="table" then db=t end
    end
  elseif code~=404 then
    return nil,ghError(err,eb)
  end
  local ver=1
  local found
  for i,a in ipairs(db.apps) do if a.id==e.id then found=i ver=(tonumber(a.ver) or 1)+1 end end
  if type(cfg.topic)=="string" and cfg.topic~="" then db.topic=cfg.topic end
  local entry={id=e.id,name=e.name,desc=e.desc,author=e.author,pb=e.pb,cat=normCat(e.cat),ver=ver}
  if found then db.apps[found]=entry else db.apps[#db.apps+1]=entry end
  local json='{"message":"'..jesc((found and "Update " or "Add ")..e.name)..'","content":"'..b64enc(textutils.serialize(db))..'"'
    ..(sha and (',"sha":"'..sha..'"') or "")..',"branch":"'..jesc(br)..'"}'
  local r,err2,_,eb2=fetch(apiUrl(),"PUT",ghHeaders(),json,40)
  if not r then return nil,ghError(err2,eb2) end
  return ver
end

local function loadCatalog()
  if not repoOk() then return nil,"Set the GitHub repo in Settings" end
  local body,err,code=fetch(raw(DBFILE),"GET")
  if not body then
    return nil,(code==404) and "No store.db yet - publish the first app" or ("Cannot reach GitHub: "..tostring(err))
  end
  local t=textutils.unserialize(body)
  if type(t)~="table" or type(t.apps)~="table" then return nil,"store.db is not valid" end
  remoteTopic=(type(t.topic)=="string" and t.topic~="") and t.topic or nil
  return t.apps
end

-- latest WebOS release: version, download url, source label
local function latestRelease()
  if ghOk() then
    local h={["User-Agent"]="WebOS-Store",Accept="application/vnd.github+json"}
    if tokenSet() then h.Authorization="Bearer "..cfg.token end
    local body,err,code,eb=fetch("https://api.github.com/repos/"..cfg.user.."/"..cfg.repo.."/releases/latest","GET",h)
    if body then
      local tag=body:match('"tag_name"%s*:%s*"([^"]+)"')
      local ver=tag and tag:match("%d[%d%.]*")
      if ver then
        local url=body:match('"browser_download_url"%s*:%s*"([^"]*install%.lua)"')
        return ver,url or ("https://github.com/"..cfg.user.."/"..cfg.repo.."/releases/latest/download/install.lua"),"Release "..tag
      end
      return nil,"The release has no version tag"
    elseif code~=404 then
      return nil,ghError(err,eb)
    end
  end
  if siteOk() then
    local body,err,code=fetch(raw(VERFILE),"GET")
    if body then
      local v=body:match("%d[%d%.]*")
      if v then return v,raw(INSTFILE),"Site" end
      return nil,"version.txt is invalid"
    end
    return nil,(code==404) and "No release and no version.txt found" or ("Cannot reach GitHub: "..tostring(err))
  end
  return nil,"No release found. Publish a Release with install.lua attached."
end

-- inbox: find submissions automatically (ntfy.sh topic and/or Discord) ----
local function parseSubs(body)
  for line in body:gmatch('WOSAPP|[^"\\]+') do
    local f={}
    for part in (line:sub(8).."|"):gmatch("([^|]*)|") do f[#f+1]=part end
    local pb,id=f[4],cleanId(f[1])
    if pb and pb~="" and id~="" and not done[pb] then
      pend[pb]={id=id,name=f[2],author=f[3],pb=pb,cat=normCat(f[5]),desc=f[6] or ""}
    end
  end
end
local function inboxFetch()
  local errs
  local tp=topicOf()
  local dc=(type(cfg.dbot)=="string" and cfg.dbot~="" and type(cfg.dchan)=="string" and cfg.dchan~="")
  if tp then
    local b,err=fetch("https://ntfy.sh/"..urlenc(tp).."/json?poll=1&since=all","GET",{["User-Agent"]="WebOS-Store"},nil,25)
    if b then parseSubs(b) else errs="ntfy: "..tostring(err) end
  end
  if dc then
    local b,err,code=fetch("https://discord.com/api/v10/channels/"..urlenc(cfg.dchan).."/messages?limit=100","GET",
      {Authorization="Bot "..cfg.dbot,["User-Agent"]="DiscordBot (WebOS, 1.0)"},nil,25)
    if b then parseSubs(b) else errs=(errs and (errs.."; ") or "").."Discord: "..tostring(code or err) end
  end
  wrt(PENDF,pend)
  local list={}
  for pb,e in pairs(pend) do if not done[pb] then list[#list+1]=e end end
  table.sort(list,function(x,y) return tostring(x.name):lower()<tostring(y.name):lower() end)
  if #list==0 and not tp and not dc then return nil,"No inbox set (Settings) - use Enter code" end
  return list,errs
end

-- ---------------------------------------------------------------- state
local tab,prev="home","home"
local catalog,cerr=nil,nil
local msg,msgc="",colors.gray
local scroll=0
local sel=nil
local query=""
local hits={}
local sys={remote=nil,url=nil,src=nil,done=false}
local submitted,review,inbox=nil,nil,{items={}}
local draw

local function setMsg(s,c) msg=s or "" msgc=c or colors.gray end
local function clip(s,n) s=tostring(s) if #s>n then return s:sub(1,math.max(0,n-1)).."~" end return s end
local function T(x,y,s,fg,bg)
  if y<1 or y>H or x>W then return end
  term.setCursorPos(x,y) term.setBackgroundColor(bg or colors.white) term.setTextColor(fg or colors.black)
  term.write(clip(s,W-x+1))
end
local function hit(x,y,w,fn,h) hits[#hits+1]={x,y,w,h or 1,fn} end
local function btn(x,y,label,fn,bg,fg)
  T(x,y," "..label.." ",fg or colors.black,bg or colors.lightGray)
  hit(x,y,#label+2,fn)
  return x+#label+3
end
local function wrap(s,n)
  local lines,cur={},""
  for word in tostring(s):gmatch("%S+") do
    if #cur+#word+(#cur>0 and 1 or 0)>n then lines[#lines+1]=cur cur=word else cur=cur..(#cur>0 and " " or "")..word end
  end
  if #cur>0 then lines[#lines+1]=cur end
  return lines
end
local function chunks(str,n)
  local t={}
  for i=1,#str,n do t[#t+1]=str:sub(i,i+n-1) end
  return t
end
local function ask(prompt,default,mask)
  term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
  term.setCursorPos(1,H) term.clearLine() term.write(clip(prompt,W-4).." ")
  term.setCursorBlink(true)
  local r=read(mask,nil,nil,default)
  term.setCursorBlink(false)
  return r
end

local ICOL={colors.blue,colors.green,colors.purple,colors.red,colors.cyan,colors.magenta,colors.brown,colors.orange}
local function icolor(e)
  local id=tostring(e.id or e.name or "x") local n=0
  for i=1,#id do n=n+id:byte(i) end
  return ICOL[n%#ICOL+1]
end
local function icon(x,y,e)
  local l=(tostring(e.name or e.id or "?"):sub(1,1)):upper()
  term.setBackgroundColor(icolor(e)) term.setTextColor(colors.white)
  term.setCursorPos(x,y) term.write(" "..l.." ")
  term.setCursorPos(x,y+1) term.write("   ")
end

local function rid(e) return cleanId(e.id) end
local function regSorted()
  local l={}
  for id,r in pairs(reg) do l[#l+1]={id=id,name=r.name or id,ver=r.ver,author=r.author,pb=r.pb,desc=r.desc,cat=r.cat} end
  table.sort(l,function(a,b) return a.name:lower()<b.name:lower() end)
  return l
end
local function catEntry(id)
  if catalog then for _,a in ipairs(catalog) do if rid(a)==id then return a end end end
end
local function hasUpdate(e)
  local r=reg[rid(e)]
  return r and (tonumber(r.ver) or 1)<(tonumber(e.ver) or 1)
end
local function inCatalogPb(pb)
  if catalog then for _,a in ipairs(catalog) do if a.pb==pb then return true end end end
  return false
end

-- ---------------------------------------------------------------- app actions
local function install(e)
  local id=rid(e)
  if id=="" or not e.pb then return false,"Bad catalog entry" end
  if fs.exists("/apps/"..id..".lua") and not reg[id] then return false,"Name clashes with a built-in app" end
  setMsg("Downloading "..tostring(e.name).."...",colors.gray) draw()
  local body,err=fetch("https://pastebin.com/raw/"..e.pb,"GET")
  if not body then return false,"Download failed: "..tostring(err) end
  local fn,cerr2=load(body,"="..id)
  if not fn then return false,"Not a valid Lua program: "..tostring(cerr2):sub(1,40) end
  if not fs.exists("/apps") then fs.makeDir("/apps") end
  if not wr("/apps/"..id..".lua",body) then return false,"Cannot write /apps/"..id..".lua" end
  reg[id]={name=e.name,ver=tonumber(e.ver) or 1,author=e.author,pb=e.pb,desc=e.desc,cat=normCat(e.cat)}
  saveReg() rescan()
  return true
end
local function remove(id)
  pcall(fs.delete,"/apps/"..id..".lua")
  reg[id]=nil saveReg() rescan()
end
local function openApp(id)
  local r=reg[id]
  if _G.webos_launch then _G.webos_launch("/apps/"..id..".lua",r and r.name or id)
  else shell.run("/apps/"..id..".lua") end
end
local function getOrOpen(e)
  local id=rid(e)
  if reg[id] and not hasUpdate(e) then openApp(id) return end
  local ok,err=install(e)
  if ok then setMsg(tostring(e.name).." installed",colors.green) else setMsg(err,colors.red) end
end

local function refresh()
  setMsg("Loading store...",colors.gray) draw()
  catalog,cerr=loadCatalog()
  if catalog then setMsg(#catalog.." app(s) available",colors.gray) scroll=0 else setMsg(cerr,colors.red) end
end

-- file picker -------------------------------------------------------------
local function pickFile()
  local dir,sc="/",0
  while true do
    local items={}
    if dir~="/" then items[#items+1]={"..",true} end
    local ok,names=pcall(fs.list,dir)
    names=ok and names or {}
    table.sort(names)
    local files={}
    for _,n in ipairs(names) do
      local p=fs.combine(dir,n)
      if fs.isDir(p) then items[#items+1]={n,true}
      elseif n:lower():match("%.lua$") then files[#files+1]={n,false} end
    end
    for _,f in ipairs(files) do items[#items+1]=f end
    local rows=H-4
    local maxsc=math.max(0,#items-rows)
    if sc>maxsc then sc=maxsc end
    term.setBackgroundColor(colors.white) term.clear()
    T(1,1,(" Choose a .lua file"..string.rep(" ",W)):sub(1,W),colors.white,colors.blue)
    T(1,2,string.rep(" ",W),colors.gray,colors.lightGray) T(2,2,clip(dir,W-2),colors.gray,colors.lightGray)
    for i=1,rows do
      local it=items[sc+i]
      if it then T(2,2+i,clip((it[2] and "[+] " or "    ")..it[1],W-2),it[2] and colors.blue or colors.black,colors.white) end
    end
    T(2,H," Cancel ",colors.black,colors.lightGray)
    local e,a,b,c=os.pullEvent()
    if e=="mouse_click" then
      if c==H and b>=2 and b<=9 then return nil end
      local it=items[sc+(c-2)]
      if it and c>=3 and c<=H-2 then
        if it[1]==".." then dir=fs.getDir(dir) if dir=="" then dir="/" end
        elseif it[2] then dir=fs.combine(dir,it[1])
        else return fs.combine(dir,it[1]) end
        sc=0
      end
    elseif e=="mouse_scroll" then sc=math.max(0,math.min(maxsc,sc+a))
    elseif e=="key" then
      if a==keys.down then sc=math.min(maxsc,sc+1) elseif a==keys.up then sc=math.max(0,sc-1) end
    elseif e=="term_resize" then W,H=term.getSize() end
  end
end

local function askMeta(base)
  local id=cleanId(ask("App id (letters/numbers):",base))
  if id=="" then return nil end
  if fs.exists("/apps/"..id..".lua") and not reg[id] then
    setMsg("'"..id.."' is a built-in app name, pick another",colors.red) return nil
  end
  local name=ask("Display name:",(reg[id] and reg[id].name) or id)
  if name=="" then name=id end
  local cat=normCat(ask("Type (app or game):",(reg[id] and reg[id].cat) or "app"))
  local desc=ask("Short description:",(reg[id] and reg[id].desc) or "")
  local author=ask("Author:",cfg.author or os.getComputerLabel() or "me")
  if author=="" then author="me" end
  cfg.author=author saveCfg()
  return id,name,desc,author,cat
end

local function readLua(path)
  local code=rd(path)
  if not code or #code==0 then return nil,"Cannot read that file" end
  local fn,err=load(code,"="..fs.getName(path))
  if not fn then return nil,"Lua error: "..tostring(err):sub(1,60) end
  return code
end

-- owner: publish directly
local function addApp()
  local path=pickFile()
  if not path then setMsg("Cancelled",colors.gray) return end
  local code,err=readLua(path)
  if not code then setMsg(err,colors.red) return end
  local id,name,desc,author,cat=askMeta(cleanId(fs.getName(path)))
  if not id then if msg=="" then setMsg("Cancelled",colors.gray) end return end
  setMsg("Uploading to Pastebin...",colors.gray) draw()
  local pb,perr=pbUpload(name,code)
  if not pb then
    local manual=ask("Upload failed ("..tostring(perr):sub(1,30).."). Pastebin code:","")
    if not manual or manual=="" then setMsg("Upload failed: "..tostring(perr),colors.red) return end
    pb=manual:match("(%w+)%s*$")
  end
  local e={id=id,name=name,desc=desc,author=author,pb=pb,cat=cat}
  setMsg("Publishing to the store...",colors.gray) draw()
  local ver,perr2=publish(e)
  if not fs.exists("/apps") then fs.makeDir("/apps") end
  wr("/apps/"..id..".lua",code)
  reg[id]={name=name,ver=ver or 1,author=author,pb=pb,desc=desc,cat=cat}
  saveReg() rescan()
  if ver then
    refresh()
    setMsg("Published! Pastebin code: "..pb,colors.green)
  else
    setMsg("Pastebin "..pb.." ok, but not in store: "..tostring(perr2),colors.red)
  end
end

-- everyone: submit for review
local function submitApp()
  local path=pickFile()
  if not path then setMsg("Cancelled",colors.gray) return end
  local code,err=readLua(path)
  if not code then setMsg(err,colors.red) return end
  local id,name,desc,author,cat=askMeta(cleanId(fs.getName(path)))
  if not id then if msg=="" then setMsg("Cancelled",colors.gray) end return end
  setMsg("Uploading to Pastebin...",colors.gray) draw()
  local pb,perr=pbUpload(name,code)
  if not pb then setMsg("Upload failed: "..tostring(perr),colors.red) return end
  local line=table.concat({"WOSAPP",id,nopipe(name),nopipe(author),pb,cat,nopipe(desc)},"|")
  local sent=false
  if type(cfg.webhook)=="string" and cfg.webhook:match("^https://") then
    setMsg("Sending to the store owner...",colors.gray) draw()
    local r=fetch(cfg.webhook,"POST",{["Content-Type"]="application/json"},
      '{"content":"'..jesc("New WebOS app submission: "..line)..'"}',25)
    sent=(r~=nil)
  end
  local tp=topicOf()
  if tp then
    setMsg("Sending to the store owner...",colors.gray) draw()
    local r=fetch("https://ntfy.sh/"..urlenc(tp),"POST",{["Title"]="WebOS app submission"},"New WebOS app submission: "..line,25)
    if r~=nil then sent=true end
  end
  submitted={line=line,sent=sent}
  tab="submitted"
  setMsg(sent and "Submitted!" or "Uploaded. Send the code to the store owner",sent and colors.green or colors.blue)
end

-- owner: review -----------------------------------------------------------
local FLAGS={{"fs.delete","deletes files"},{"fs.move","moves files"},{"os.reboot","reboots"},{"os.shutdown","shuts down"},
  {"http.","uses internet"},{"shell.run","runs programs"},{"loadstring","dynamic code"},{"load(","dynamic code"},
  {"dofile","dynamic code"},{"peripheral.","uses peripherals"},{"rednet.","uses network"},{"startup","startup files"},{"settings.","changes settings"}}

local function reviewLoad(p,from)
  if not p.pb or p.pb=="" or not p.id or p.id=="" then setMsg("That code is not valid",colors.red) return end
  setMsg("Downloading...",colors.gray) draw()
  local code,err=fetch("https://pastebin.com/raw/"..p.pb,"GET")
  if not code then setMsg("Download failed: "..tostring(err),colors.red) return end
  local fn,cerr2=load(code,"=review")
  if not fn then setMsg("Not valid Lua: "..tostring(cerr2):sub(1,40),colors.red) return end
  if fs.exists("/apps/"..p.id..".lua") and not reg[p.id] then
    setMsg("'"..p.id.."' is a built-in app name",colors.red) return
  end
  local flags,seen={},{}
  for _,fl in ipairs(FLAGS) do
    if code:find(fl[1],1,true) and not seen[fl[2]] then seen[fl[2]]=true flags[#flags+1]=fl[2] end
  end
  local lines={}
  for l in (code.."\n"):gmatch("([^\n]*)\n") do lines[#lines+1]=(l:gsub("\r",""):gsub("\t","  ")) end
  review={e={id=p.id,name=p.name,desc=p.desc or "",author=p.author,pb=p.pb,cat=normCat(p.cat)},code=code,flags=flags,lines=lines,from=from}
  scroll=0 tab="review" setMsg("",colors.gray)
end

local function reviewStart()
  local s=ask("Submission code or Pastebin code:","")
  if not s then return end
  s=s:match("^[%s`]*(.-)[%s`]*$") or ""
  if s=="" then return end
  local p=s:match("^WOSAPP|(.*)$")
  if p then
    local f={}
    for part in (p.."|"):gmatch("([^|]*)|") do f[#f+1]=part end
    local ent={id=cleanId(f[1]),name=f[2],author=f[3],pb=f[4]}
    if #f>=6 then ent.cat=f[5] ent.desc=f[6] else ent.cat="app" ent.desc=f[5] or "" end
    reviewLoad(ent,"manual")
  else
    local pb=s:match("(%w+)$")
    local id,name,desc,author,cat=askMeta("")
    if not id then if msg=="" then setMsg("Cancelled",colors.gray) end return end
    reviewLoad({id=id,name=name,desc=desc,author=author,pb=pb,cat=cat},"manual")
  end
end

local function fetchInbox()
  setMsg("Looking for submissions...",colors.gray) draw()
  local list,err=inboxFetch()
  if not list then inbox={items={},note=err} setMsg(err,colors.red) return end
  local out={}
  for _,e in ipairs(list) do if not inCatalogPb(e.pb) then out[#out+1]=e end end
  inbox={items=out,note=(#out==0) and (err or "No pending submissions.") or nil}
  if err then setMsg(#out.." pending ("..err..")",colors.orange) else setMsg(#out.." pending submission(s)",colors.gray) end
end

local function openInbox()
  if tab~="inbox" and tab~="review" and tab~="code" and tab~="detail" then prev=tab end
  tab="inbox" scroll=0
  fetchInbox()
end

local function finishReview(mark)
  local pb=review.e.pb
  if mark then done[pb]=true saveDone() pend[pb]=nil wrt(PENDF,pend) end
  for i=#inbox.items,1,-1 do if inbox.items[i].pb==pb then table.remove(inbox.items,i) end end
  local back=(review.from=="inbox") and "inbox" or prev
  review=nil tab=back scroll=0
end

local function approve()
  setMsg("Publishing...",colors.gray) draw()
  local ver,err=publish(review.e)
  if ver then
    local n=review.e.name
    finishReview(true)
    refresh()
    setMsg("Published "..n.." (v"..ver..")",colors.green)
  else
    setMsg(tostring(err),colors.red)
  end
end

-- system update ---------------------------------------------------------------
local function checkUpdate()
  if not repoOk() then setMsg("Set the GitHub repo in Settings",colors.red) return end
  setMsg("Checking GitHub releases...",colors.gray) draw()
  local ver,url,src=latestRelease()
  if not ver then
    sys.remote=nil sys.url=nil
    setMsg(tostring(url),colors.red)
    return
  end
  sys.remote=ver sys.url=url sys.src=src
  if newer(ver,localVer()) then setMsg("Update available: "..ver,colors.blue)
  else setMsg("You are up to date",colors.green) end
end

local function doUpdate()
  if not sys.url then checkUpdate() if not sys.url then return end end
  setMsg("Downloading update...",colors.gray) draw()
  local src,err=fetch(sys.url,"GET",nil,nil,90)
  if not src and siteOk() then
    src,err=fetch(raw(INSTFILE),"GET",nil,nil,90)
  end
  if not src then setMsg("Download failed: "..tostring(err),colors.red) return end
  if not src:find("WEBOS_SILENT_UPDATE",1,true) then setMsg("That "..INSTFILE.." has no silent update support",colors.red) return end
  local fn,cerr2=load(src,"=update")
  if not fn then setMsg("Downloaded file is broken: "..tostring(cerr2):sub(1,40),colors.red) return end
  fn=nil
  if not wr("/.webos_update.lua",src) then setMsg("Not enough disk space",colors.red) return end
  src=nil
  setMsg("Installing...",colors.gray) draw()
  _G.WEBOS_UPDATE_RESULT=nil
  _G.WEBOS_SILENT_UPDATE=true
  local ok,e2=pcall(shell.run,"/.webos_update.lua")
  _G.WEBOS_SILENT_UPDATE=nil
  pcall(fs.delete,"/.webos_update.lua")
  local r=_G.WEBOS_UPDATE_RESULT
  if ok and r and r.ok then
    sys.done=true
    setMsg("Updated "..r.ok.." file(s). Restart to finish.",colors.green)
  else
    setMsg("Update failed: "..tostring((r and r.err) or e2),colors.red)
  end
end

-- ---------------------------------------------------------------- UI pieces
local function openDetail(e)
  if tab~="detail" then prev=tab end
  sel=e tab="detail" scroll=0
end

local function stateTag(e,lib)
  if hasUpdate(e) then return " Update ",colors.black,colors.orange end
  if reg[rid(e)] then
    if lib then return " Open ",colors.white,colors.green end
    return " Installed ",colors.green,colors.white
  end
  return " Get ",colors.white,colors.blue
end

local function filtered(kind)
  local out={}
  if not catalog then return out end
  local q=query:lower()
  for i=#catalog,1,-1 do
    local e=catalog[i]
    local ok=true
    if kind=="apps" and e.cat=="game" then ok=false end
    if kind=="games" and e.cat~="game" then ok=false end
    if ok and q~="" then
      local hay=((e.name or "").." "..(e.desc or "").." "..(e.author or "")):lower()
      if not hay:find(q,1,true) then ok=false end
    end
    if ok then out[#out+1]=e end
  end
  return out
end

-- tiles in 1 or 2 columns, 3 rows each
local function grid(items,y0,lib)
  local cols=(W>=44) and 2 or 1
  local tw=(cols==2) and math.floor((W-3)/2) or (W-2)
  local th=4
  local rows=math.max(1,math.floor((H-y0+1)/th))
  local total=math.ceil(#items/cols)
  local maxsc=math.max(0,total-rows)
  if scroll>maxsc then scroll=maxsc end
  for r=1,rows do
    for c=1,cols do
      local e=items[(scroll+r-1)*cols+c]
      if e then
        local x=2+(c-1)*(tw+1)
        local y=y0+(r-1)*th
        icon(x,y,e)
        hit(x,y,tw,function() openDetail(e) end,3)
        T(x+4,y,clip(e.name or e.id,tw-4),colors.black)
        T(x+4,y+1,clip(catLabel(e).." - "..tostring(e.author or "?"),tw-4),colors.gray)
        local tag,fg,bg=stateTag(e,lib)
        T(x+4,y+2,tag,fg,bg)
        hit(x+4,y+2,#tag,function() getOrOpen(e) end)
      end
    end
  end
  if total>rows then T(W,y0,"^",colors.gray) T(W,H-1,"v",colors.gray) end
end

local function askSearch()
  local v=ask("Search apps and games:",query)
  query=v or ""
  scroll=0
  if tab~="home" and tab~="apps" and tab~="games" then tab="home" end
end

local function searchBar()
  local owner=tokenSet()
  local bw=owner and 24 or 19
  local fw=math.max(8,W-2-bw-1)
  local label=(query~="") and query or "Search apps and games"
  T(2,3,(" "..label..string.rep(" ",fw)):sub(1,fw),(query~="") and colors.black or colors.gray,colors.lightGray)
  hit(2,3,fw,function() askSearch() end)
  if query~="" then
    T(2+fw-2,3,"x",colors.red,colors.lightGray)
    hit(2+fw-3,3,3,function() query="" scroll=0 end)
  end
  local bx=btn(2+fw+1,3,"Refresh",function() refresh() end)
  if owner then
    bx=btn(bx,3,"Add",function() addApp() end,colors.blue,colors.white)
    btn(bx,3,"Review",function() openInbox() end,colors.orange,colors.black)
  else
    btn(bx,3,"Submit",function() submitApp() end,colors.blue,colors.white)
  end
end

local function drawCatalogTab(kind)
  searchBar()
  if not catalog then
    T(2,5,tostring(cerr or "Loading..."),colors.red)
    return
  end
  local items=filtered(kind)
  local y=5
  if kind=="home" and query=="" and #catalog>0 then
    local f=catalog[#catalog]
    local bg=icolor(f)
    for r=0,3 do T(2,5+r,string.rep(" ",W-2),colors.white,bg) end
    T(3,5,"FEATURED",colors.white,bg)
    T(3,6,clip(f.name or f.id,W-8),colors.white,bg)
    T(3,7,clip(tostring(f.desc or ""),W-14),colors.white,bg)
    local tag,fg,tb=stateTag(f)
    T(3,8,tag,fg,tb)
    hit(3,8,#tag,function() getOrOpen(f) end)
    hit(2,5,W-2,function() openDetail(f) end,3)
    y=9
    T(2,y,"Newest",colors.blue) y=y+1
  else
    local title=(query~="") and ("Results for '"..query.."'") or (kind=="games" and "Games" or kind=="apps" and "Apps" or "All")
    T(2,y,clip(title,W-2),colors.blue) y=y+1
  end
  if #items==0 then
    T(2,y+1,(#catalog==0) and "The store is empty." or "Nothing found.",colors.gray)
  else
    grid(items,y)
  end
end

local function drawLibrary()
  T(2,3,"Your installed apps and games",colors.gray)
  local list=regSorted()
  if #list==0 then T(2,5,"Nothing installed yet. Visit Home.",colors.gray) return end
  local items={}
  for _,e in ipairs(list) do
    local ce=catEntry(e.id)
    items[#items+1]=ce or e
  end
  grid(items,5,true)
end

local function drawDetail()
  local e=sel
  if not e then return end
  btn(2,3,"< Back",function() tab=prev sel=nil scroll=0 end)
  icon(2,5,e)
  T(7,5,clip(e.name or e.id,W-7),colors.black)
  T(7,6,clip(catLabel(e).." - "..tostring(e.author or "?").." - v"..tostring(e.ver or 1),W-7),colors.gray)
  local id=rid(e)
  local bx=2
  if not reg[id] then
    bx=btn(bx,8,"Get",function()
      local ok,err=install(e)
      if ok then setMsg(tostring(e.name).." installed",colors.green) else setMsg(err,colors.red) end
    end,colors.blue,colors.white)
  else
    if hasUpdate(e) then
      bx=btn(bx,8,"Update",function()
        local ok,err=install(e)
        if ok then setMsg(tostring(e.name).." updated",colors.green) else setMsg(err,colors.red) end
      end,colors.orange,colors.black)
    end
    bx=btn(bx,8,"Open",function() openApp(id) end,colors.green,colors.white)
    btn(bx,8,"Remove",function() remove(id) setMsg("Removed "..tostring(e.name),colors.gray) tab=prev sel=nil end,colors.red,colors.white)
  end
  local y=10
  for _,l in ipairs(wrap((e.desc and e.desc~="") and e.desc or "No description.",W-2)) do
    if y<H-2 then T(2,y,l) y=y+1 end
  end
  if e.pb then T(2,H-1,"pastebin get "..e.pb,colors.gray) end
end

local function drawSubmitted()
  if not submitted then return end
  T(2,4,"Your app was uploaded.",colors.green)
  local y=6
  if submitted.sent then
    T(2,y,"The store owner got it and will review it.",colors.gray)
  else
    T(2,y,"Send this code to the store owner:",colors.gray) y=y+2
    for _,l in ipairs(chunks(submitted.line,W-2)) do if y<H-3 then T(2,y,l) y=y+1 end end
  end
  btn(2,H-2,"Done",function() tab="home" submitted=nil end,colors.blue,colors.white)
end

local function drawInbox()
  btn(2,3,"< Back",function() tab=prev scroll=0 end)
  local bx=btn(11,3,"Fetch",function() fetchInbox() end)
  btn(bx,3,"Enter code",function() reviewStart() end)
  local items=inbox.items
  if #items==0 then
    for i,l in ipairs(wrap(inbox.note or "No pending submissions.",W-2)) do T(2,4+i,l,colors.gray) end
    return
  end
  local n=math.max(1,math.floor((H-5)/2))
  local maxsc=math.max(0,#items-n)
  if scroll>maxsc then scroll=maxsc end
  for k=1,n do
    local e=items[scroll+k]
    if e then
      local y=5+(k-1)*2
      T(2,y,clip(tostring(e.name).." ["..catLabel(e).."]",W-12),colors.blue)
      T(W-8,y," Review ",colors.black,colors.orange)
      T(2,y+1,clip("by "..tostring(e.author).." - "..tostring(e.desc),W-2),colors.gray)
      hit(1,y,W,function() reviewLoad(e,"inbox") end,2)
    end
  end
end

local function drawReview()
  if not review then return end
  local e=review.e
  btn(2,3,"Reject",function() finishReview(true) setMsg("Rejected",colors.gray) end,colors.red,colors.white)
  icon(2,5,e)
  T(7,5,clip(e.name,W-7),colors.black)
  T(7,6,clip(catLabel(e).." - "..tostring(e.author).." - id "..e.id,W-7),colors.gray)
  T(2,8,#review.code.." bytes, "..#review.lines.." lines, pb "..e.pb,colors.gray)
  local y=10
  for _,l in ipairs(wrap(e.desc~="" and e.desc or "No description.",W-2)) do if y<H-6 then T(2,y,l) y=y+1 end end
  y=y+1
  if #review.flags>0 then
    for _,l in ipairs(wrap("Uses: "..table.concat(review.flags,", "),W-2)) do if y<H-3 then T(2,y,l,colors.orange) y=y+1 end end
  else
    T(2,y,"No risky calls found (not a guarantee)",colors.green)
  end
  local bx=btn(2,H-2,"View code",function() scroll=0 tab="code" end)
  btn(bx,H-2,"Approve & publish",function() approve() end,colors.green,colors.white)
end

local function drawCode()
  if not review then return end
  btn(2,3,"< Back",function() scroll=0 tab="review" end)
  local rows=H-5
  local maxsc=math.max(0,#review.lines-rows)
  if scroll>maxsc then scroll=maxsc end
  for i=1,rows do
    local l=review.lines[scroll+i]
    if l then T(1,4+i,string.format("%3d ",scroll+i),colors.gray) T(5,4+i,l) end
  end
end

local function drawSystem()
  T(2,4,"WebOS version: "..localVer())
  T(2,5,"Latest release: "..(sys.remote and (sys.remote.." ("..tostring(sys.src)..")") or "(not checked)"),colors.gray)
  T(2,6,ghOk() and ("Source: github.com/"..cfg.user.."/"..cfg.repo) or "Source: not set (Settings tab)",colors.gray)
  btn(2,8,"Check for updates",function() checkUpdate() end,colors.blue,colors.white)
  if sys.done then
    btn(2,10,"Restart now",function() os.reboot() end,colors.green,colors.white)
  elseif sys.remote and newer(sys.remote,localVer()) then
    btn(2,10,"Update now",function() doUpdate() end,colors.orange,colors.black)
    T(2,12,"Your apps and settings are kept.",colors.gray)
  end
end

local FIELDS={
  {"GitHub user","user",false,true},{"Repository","repo",false,true},{"Branch","branch",false,true},
  {"Site URL (optional)","site",false,false},{"Inbox topic (ntfy)","topic",false,false},{"GitHub token","token",true,false},
  {"Discord webhook","webhook",true,false},{"Discord bot token","dbot",true,false},{"Discord channel ID","dchan",false,false},
}
local function drawSettings()
  for i,f in ipairs(FIELDS) do
    local y=3+i
    local label,key,secret,required=f[1],f[2],f[3],f[4]
    local cur=cfg[key]
    local shown
    if type(cur)~="string" or cur=="" then shown="(none)"
    elseif key=="token" then shown="****"..cur:sub(-4)
    elseif secret then shown="(set)"
    else shown=cur end
    T(2,y,label,colors.gray)
    T(22,y,clip(shown,W-30))
    btn(W-6,y,"Edit",function()
      local v=ask(label..(required and ":" or " (empty = clear):"),secret and "" or (cur or ""),secret and "*" or nil)
      if v and v~="" then cfg[key]=v saveCfg()
      elseif v and not required then cfg[key]=nil saveCfg() end
    end)
  end
  local y=5+#FIELDS
  for i,l in ipairs(wrap("GitHub token: publish apps and updates (this repo only). Inbox topic: where submissions arrive (free, ntfy.sh). Discord is optional.",W-2)) do
    T(2,y+i-1,l,colors.gray)
  end
end

-- ---------------------------------------------------------------- drawing
local TABS_L={{"home","Home"},{"apps","Apps"},{"games","Games"},{"library","Library"},{"system","Updates"},{"settings","Settings"}}
local TABS_M={{"home","Home"},{"apps","Apps"},{"games","Games"},{"library","Library"},{"system","Update"},{"settings","Cfg"}}
local TABS_S={{"home","Home"},{"apps","Apps"},{"games","Game"},{"library","Mine"},{"system","Upd"},{"settings","Cfg"}}

draw=function()
  hits={}
  term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
  T(1,1,string.rep(" ",W),colors.white,colors.blue)
  T(2,1,"WebOS Store",colors.white,colors.blue)
  local vs="v"..localVer()
  T(W-#vs,1,vs,colors.white,colors.blue)
  term.setBackgroundColor(colors.lightGray) term.setCursorPos(1,2) term.write(string.rep(" ",W))
  local tl=(W>=56) and TABS_L or ((W>=49) and TABS_M or TABS_S)
  local modal=(tab=="detail" or tab=="review" or tab=="code" or tab=="inbox" or tab=="submitted")
  local cur=modal and prev or tab
  local x=2
  for _,t in ipairs(tl) do
    local on=(t[1]==cur)
    T(x,2," "..t[2].." ",on and colors.blue or colors.black,on and colors.white or colors.lightGray)
    local key=t[1]
    hit(x,2,#t[2]+2,function() tab=key scroll=0 sel=nil setMsg("",colors.gray) end)
    x=x+#t[2]+3
  end

  if tab=="home" then drawCatalogTab("home")
  elseif tab=="apps" then drawCatalogTab("apps")
  elseif tab=="games" then drawCatalogTab("games")
  elseif tab=="library" then drawLibrary()
  elseif tab=="detail" then drawDetail()
  elseif tab=="submitted" then drawSubmitted()
  elseif tab=="inbox" then drawInbox()
  elseif tab=="review" then drawReview()
  elseif tab=="code" then drawCode()
  elseif tab=="system" then drawSystem()
  elseif tab=="settings" then drawSettings() end

  if msg~="" then T(1,H,(" "..msg..string.rep(" ",W)):sub(1,W),msgc,colors.white) end
end

-- ---------------------------------------------------------------- main
term.setCursorBlink(false)
draw()
if args[1]=="update" then
  tab="system" draw() checkUpdate()
else
  refresh()
end
while true do
  draw()
  local e,a,b,c=os.pullEvent()
  if e=="mouse_click" then
    for i=#hits,1,-1 do
      local h=hits[i]
      if b>=h[1] and b<=h[1]+h[3]-1 and c>=h[2] and c<=h[2]+h[4]-1 then h[5]() break end
    end
  elseif e=="mouse_scroll" then scroll=math.max(0,scroll+a)
  elseif e=="key" then
    if a==keys.down then scroll=scroll+1 elseif a==keys.up then scroll=math.max(0,scroll-1) end
  elseif e=="term_resize" then W,H=term.getSize() end
end
]=====]
local GROUPS={
  {name="WebOS Desktop",req=true,desc="Core: desktop, Explorer, Terminal, Settings.",
    files={"startup.lua","webos_desktop.lua","lang.lua","hs.lua","apps/welcome.lua","apps/explorer.lua","apps/cmd.lua","apps/settings.lua","apps/store.lua"}},
  {name="Accessories",desc="Notepad, WordPad, Paint, Calc, Clock, Calendar, To Do, Photos, Task Manager...",
    files={"apps/notepad.lua","apps/wordpad.lua","apps/paint.lua","apps/calc.lua","apps/snip.lua","apps/sticky.lua","apps/clock.lua","apps/calendar.lua","apps/taskman.lua","apps/todo.lua","apps/photos.lua","apps/stopwatch.lua","apps/sysinfo.lua","apps/converter.lua","apps/habits.lua","apps/budget.lua","apps/flashcards.lua","apps/passgen.lua","apps/events.lua","apps/alarm.lua","apps/journal.lua","apps/scicalc.lua","apps/quiz.lua"}},
  {name="Multimedia",desc="Media Player, Media Center and Camera (Computronics depth camera).",
    files={"apps/media.lua","apps/mediacenter.lua","apps/camera.lua"}},
  {name="Internet",desc="Text-mode web browser (needs the HTTP API).",
    files={"apps/browser.lua"}},
  {name="Utilities",desc="Call, Clock, Calendar, Stopwatch, Converter, Piano, Devices, Messenger, System Info.",
    files={"apps/clock.lua","apps/calendar.lua","apps/piano.lua","apps/devices.lua","apps/messenger.lua","apps/converter.lua","apps/stopwatch.lua","apps/sysinfo.lua","apps/call.lua","apps/redstone.lua","apps/diskuse.lua"}},
  {name="Games",desc="40 games (9 for two players): Wordle, Lights Out, Hangman, Breakout, Flappy... and 5 multiplayer.",
    files={"apps/minesweeper.lua","apps/solitaire.lua","apps/freecell.lua","apps/spider.lua","apps/soccer.lua","apps/racing.lua","apps/games.lua","apps/snake.lua","apps/game2048.lua","apps/tetris.lua","apps/memory.lua","apps/pong.lua","apps/connect4.lua","apps/tron.lua","apps/wordle.lua","apps/lightsout.lua","apps/hangman.lua","apps/breakout.lua","apps/flappy.lua","apps/ttt.lua","apps/simon.lua","apps/puzzle15.lua","apps/dodge.lua","apps/catch.lua","apps/sudoku.lua","apps/reversi.lua","apps/maze.lua","apps/whack.lua","apps/typing.lua","apps/mastermind.lua","apps/spaceinv.lua","apps/blackjack.lua","apps/dino.lua","apps/sokoban.lua","apps/slots.lua","apps/clicker.lua","apps/life.lua","apps/tttmp.lua","apps/reversimp.lua","apps/rps.lua","apps/wordlemp.lua"}},
  {name="Phone OS (pocket computer)",desc="One UI phone: boot, lock, modes, 40+ apps and games.",files={"phone/os.lua","phone/welcome.lua","lang.lua","hs.lua","apps/call.lua","apps/tttmp.lua","apps/reversimp.lua","apps/rps.lua","apps/wordlemp.lua","apps/sudoku.lua","apps/reversi.lua","apps/maze.lua","apps/whack.lua","apps/typing.lua","apps/mastermind.lua","apps/spaceinv.lua","apps/blackjack.lua","apps/dino.lua","apps/sokoban.lua","apps/slots.lua","apps/clicker.lua","apps/life.lua","apps/habits.lua","apps/budget.lua","apps/flashcards.lua","apps/passgen.lua","apps/events.lua","apps/alarm.lua","apps/diskuse.lua","apps/journal.lua","apps/scicalc.lua","apps/quiz.lua","apps/camera.lua","apps/calc.lua","apps/notepad.lua","apps/todo.lua","apps/stopwatch.lua","apps/sysinfo.lua","apps/converter.lua","apps/wordle.lua","apps/lightsout.lua","apps/hangman.lua","apps/piano.lua","phone/apps/settings.lua","phone/apps/messages.lua","phone/apps/gallery.lua","phone/apps/clock.lua","phone/apps/snake.lua","phone/apps/g2048.lua","phone/apps/memory.lua","phone/apps/files.lua","phone/apps/calendar.lua","phone/apps/music.lua","phone/apps/browser.lua","phone/apps/contacts.lua","phone/apps/tetris.lua","phone/apps/mines.lua","phone/apps/breakout.lua","phone/apps/flappy.lua","phone/apps/pong.lua","phone/apps/ttt.lua","phone/apps/weather.lua","phone/apps/flashlight.lua","phone/apps/paint.lua","phone/apps/radio.lua","phone/apps/timer.lua","phone/apps/dice.lua","phone/apps/simon.lua","phone/apps/puzzle15.lua","phone/apps/dodge.lua","phone/apps/catch.lua"}}}
for _,g in ipairs(GROUPS) do g.on=true end
GROUPS[#GROUPS].on=(pocket~=nil)

if _G.WEBOS_SILENT_UPDATE then
  _G.WEBOS_SILENT_UPDATE=nil
  local okc,bad=0,nil
  local names={}
  for f in pairs(DATA) do names[#names+1]=f end
  table.sort(names)
  for i,f in ipairs(names) do
    if fs.exists("/"..f) or f=="apps/store.lua" then
      local dd=fs.getDir("/"..f)
      if dd~="" and not fs.exists(dd) then fs.makeDir(dd) end
      local h=fs.open("/"..f,"w")
      if h then h.write(DATA[f]) h.close() okc=okc+1 else bad=bad or f end
      if i%10==0 then sleep(0) end
    end
  end
  local vh=fs.open("/.webos_version","w") if vh then vh.write(WEBOS_VERSION) vh.close() end
  _G.WEBOS_UPDATE_RESULT=bad and {err="cannot write /"..bad} or {ok=okc}
  return
end

-------------------------------------------------------------------------------
--  Setup UI  (Windows 11 style: navy backdrop, white window, blue accent)
-------------------------------------------------------------------------------
local C
if isColor then
  C={bg=colors.black,win=colors.white,bar=colors.lightGray,txt=colors.gray,sub=colors.brown,
     acc=colors.blue,sel=colors.cyan,ok=colors.green,err=colors.red,dim=colors.lightBlue}
else
  C={bg=colors.black,win=colors.white,bar=colors.lightGray,txt=colors.black,sub=colors.gray,
     acc=colors.black,sel=colors.lightGray,ok=colors.black,err=colors.black,dim=colors.lightGray}
end

local function setPal(on)
  if not isColor or not term.setPaletteColor then return end
  local P={[colors.black]=0x0B2447,[colors.white]=0xFFFFFF,[colors.lightGray]=0xEDEDED,[colors.gray]=0x1F1F1F,
    [colors.brown]=0x6B6B6B,[colors.blue]=0x0067C0,[colors.cyan]=0xCCE4F7,[colors.green]=0x107C10,
    [colors.red]=0xC42B1C,[colors.lightBlue]=0x4CC2FF}
  for c,v in pairs(P) do
    if on then pcall(term.setPaletteColor,c,v) else pcall(term.setPaletteColor,c,term.nativePaletteColor(c)) end
  end
end

local function paint(b,f) term.setBackgroundColor(b) term.setTextColor(f or colors.white) end
local function pad(s,n) s=tostring(s):sub(1,n) return s..string.rep(" ",n-#s) end
local function at(x,y,s,b,f) paint(b,f) term.setCursorPos(x,y) term.write(s) end
local function fill(x,y,w,h,b)
  paint(b,b)
  local s=string.rep(" ",math.max(0,w))
  for i=0,h-1 do term.setCursorPos(x,y+i) term.write(s) end
end
local function center(y,s,b,f) at(math.floor((W-#s)/2)+1,y,s,b,f) end
local function kb(n) return math.ceil(n/1024) end
local function wrap(s,n)
  local out={}
  for para in (s.."\n"):gmatch("(.-)\n") do
    local line=""
    for word in para:gmatch("%S+") do
      if line~="" and #line+1+#word>n then out[#out+1]=line line=word
      else line=(line=="" and word or line.." "..word) end
    end
    out[#out+1]=line
  end
  return out
end

-- window geometry
local wx,wy,ww,wh,cx,cy,cw,cl
local function layout()
  W,H=term.getSize()
  wx=W>=40 and 3 or 1
  wy=H>=18 and 2 or 1
  ww=W-(wx-1)*2
  wh=H-(wy-1)*2
  cx,cy,cw=wx+2,wy+1,ww-4
  cl=wy+wh-2                       -- last content row
end

-- clickable regions {x1,y1,x2,y2,id}
local hits={}
local function hitAt(x,y)
  for _,h in ipairs(hits) do
    if x>=h[1] and x<=h[3] and y>=h[2] and y<=h[4] then return h[5] end
  end
end

local function button(id,label,x,y,style,base)
  local s=" "..label.." "
  if style=="primary" then paint(C.acc,C.win)
  elseif style=="off" then paint(base,C.sub)
  else paint(base==C.win and C.bar or C.win,C.txt) end
  term.setCursorPos(x,y) term.write(s)
  if style~="off" then hits[#hits+1]={x,y,x+#s-1,y,id} end
end

local function frame()
  layout()
  fill(1,1,W,H,C.bg)
  fill(wx,wy,ww,wh,C.win)
  fill(wx,wy,ww,1,C.bar)
  at(wx+1,wy,"  ",C.acc,C.acc)
  at(wx+4,wy,"WebOS Setup",C.bar,C.txt)
  at(wx+ww-3,wy," X ",C.bar,C.txt)
  fill(wx,wy+wh-1,ww,1,C.bar)
  hits={{wx+ww-3,wy,wx+ww-1,wy,"close"}}
end

local function head(t,sub)
  at(cx,cy+1,pad(t,cw),C.win,C.acc)
  if sub then at(cx,cy+2,pad(sub,cw),C.win,C.sub) end
end

-- footer buttons.  o.back=true shows Back; o.next=true/false shows Next (enabled/disabled)
local function nav(o)
  local y=wy+wh-1
  local label=o.label or "Next"
  local nx=wx+ww-#label-3
  if o.next~=nil then button("next",label,nx,y,o.next and "primary" or "off",C.bar) end
  if o.back then button("back","Back",(o.next~=nil) and (nx-7) or (wx+ww-7),y,"normal",C.bar) end
  if o.hint and ww>=44 then at(wx+2,y,o.hint,C.bar,C.sub) end
end

local function drawLogo(x,y,c)
  fill(x,y,4,2,c) fill(x+5,y,4,2,c) fill(x,y+3,4,2,c) fill(x+5,y+3,4,2,c)
end

-- events: returns "key",k | "char",c | "btn",id | "click",x,y | "scroll",dir | "resize"
local function ev()
  while true do
    local e,a,b,c=os.pullEvent()
    if e=="key" then return "key",a
    elseif e=="char" then return "char",a
    elseif e=="mouse_click" then
      local id=hitAt(b,c)
      if id then return "btn",id end
      return "click",b,c
    elseif e=="mouse_scroll" then return "scroll",a
    elseif e=="term_resize" then return "resize" end
  end
end

-------------------------------------------------------------------------------
local function selected()
  local list,seen={},{}
  for _,g in ipairs(GROUPS) do
    if g.on then for _,f in ipairs(g.files) do
      if not seen[f] then seen[f]=true list[#list+1]=f end
    end end
  end
  return list
end
local function bytesOf(list) local n=0 for _,f in ipairs(list) do n=n+#DATA[f] end return n end
local function gbytes(g) return bytesOf(g.files) end

-------------------------------------------------------------------------------
local function confirmQuit()
  while true do
    layout()
    local dw=math.min(ww-2,40)
    local msg=wrap("Are you sure you want to cancel WebOS installation? WebOS will not be installed.",dw-4)
    local dh=#msg+6
    local dx,dy=math.floor((W-dw)/2)+1,math.floor((H-dh)/2)+1
    fill(dx+1,dy+1,dw,dh,C.sub)
    fill(dx,dy,dw,dh,C.win)
    fill(dx,dy,dw,1,C.bar)
    at(dx+2,dy,"WebOS Setup",C.bar,C.txt)
    for i,l in ipairs(msg) do at(dx+2,dy+1+i,pad(l,dw-4),C.win,C.txt) end
    hits={}
    button("yes","Yes",dx+dw-14,dy+dh-2,"normal",C.win)
    button("no","No",dx+dw-7,dy+dh-2,"primary",C.win)
    local e,a=ev()
    if e=="btn" then return a=="yes"
    elseif e=="key" then
      if a==keys.enter or a==ESC then return false elseif a==F3 then return true end
    elseif e=="char" then
      local c=a:lower()
      if c=="y" then return true elseif c=="n" then return false end
    end
  end
end

-- shared key/button handling.  returns "next" | "back" | "quit" | nil
local function common(e,a,nextOk,hasBack)
  if e=="btn" then
    if a=="next" then return nextOk and "next" or nil
    elseif a=="back" then return "back"
    elseif a=="close" then return confirmQuit() and "quit" or nil end
  elseif e=="key" then
    if a==keys.enter then return nextOk and "next" or nil
    elseif a==ESC then
      if hasBack then return "back" end
      return confirmQuit() and "quit" or nil
    elseif a==F3 then return confirmQuit() and "quit" or nil end
  end
end

-------------------------------------------------------------------------------
local function splash()
  layout()
  fill(1,1,W,H,C.bg)
  local ly=math.max(1,math.floor(H/2)-5)
  drawLogo(math.floor((W-9)/2)+1,ly,C.dim)
  center(ly+7,"Setup is starting",C.bg,C.win)
  for i=1,15 do
    local s=""
    for d=1,5 do s=s..((d==(i-1)%5+1) and "o " or ". ") end
    center(ly+9,s:sub(1,#s-1),C.bg,C.dim)
    sleep(0.12)
  end
end

local function pLang()
  while true do
    frame()
    head("WebOS Setup","Choose your preferences.")
    local fw=math.min(cw,36)
    local y=cy+4
    local function field(lbl,val)
      at(cx,y,pad(lbl,cw),C.win,C.sub)
      at(cx,y+1,pad(" "..val,fw),C.bar,C.txt)
      y=y+3
    end
    field("Language to install:","English (United States)")
    field("Time and currency format:","English (United States)")
    field("Keyboard or input method:","US")
    nav{next=true,hint="F3 Cancel"}
    local e,a=ev()
    local r=common(e,a,true,false)
    if r then return r end
  end
end

local function pStart()
  while true do
    frame()
    drawLogo(math.floor((W-9)/2)+1,cy+1,C.acc)
    center(cy+7,"WebOS 11",C.win,C.txt)
    center(cy+8,"Setup",C.win,C.sub)
    local bw=math.min(cw,19)
    local bx,by=math.floor((W-bw)/2)+1,cy+10
    fill(bx,by,bw,3,C.acc)
    at(bx+math.floor((bw-11)/2),by+1,"Install now",C.acc,C.win)
    hits[#hits+1]={bx,by,bx+bw-1,by+2,"next"}
    nav{back=true,hint="Free, fan-made software"}
    local e,a=ev()
    local r=common(e,a,true,true)
    if r then return r end
  end
end

local LICENSE=[[WEBOS LICENSE TERMS

WebOS is a free, fan-made desktop for ComputerCraft. It is not affiliated with or endorsed by Microsoft. It is provided "as is" without warranty of any kind.

Setup copies the components you select to this computer. An existing /startup.lua is saved as /startup.lua.bak, so you can get it back.

You use WebOS at your own risk. To remove it, delete the /apps and /phone folders and the files Setup created, then rename /startup.lua.bak back to /startup.lua.]]

local accepted=false
local function pLicense()
  local off=0
  while true do
    frame()
    head("License terms","Read and accept the terms to continue.")
    local by=cy+4
    local bh=math.max(3,cl-2-by+1)
    local lines=wrap(LICENSE,cw-3)
    local maxoff=math.max(0,#lines-bh)
    if off>maxoff then off=maxoff end
    fill(cx,by,cw,bh,C.bar)
    for i=1,bh do at(cx+1,by+i-1,pad(lines[off+i] or "",cw-3),C.bar,C.txt) end
    if #lines>bh then
      local th=math.max(1,math.floor(bh*bh/#lines))
      local ty=math.floor(off*(bh-th)/maxoff)
      fill(cx+cw-1,by+ty,1,th,C.sub)
    end
    at(cx,cl,accepted and "[x]" or "[ ]",C.win,accepted and C.acc or C.sub)
    at(cx+4,cl,pad("I accept the license terms",cw-4),C.win,C.txt)
    nav{back=true,next=accepted,hint="F8 Accept"}
    local e,a,b=ev()
    if e=="key" and a==F8 then accepted=true return "next"
    elseif e=="key" and a==keys.up then off=math.max(0,off-1)
    elseif e=="key" and a==keys.down then off=math.min(maxoff,off+1)
    elseif e=="key" and a==keys.pageUp then off=math.max(0,off-bh)
    elseif e=="key" and a==keys.pageDown then off=math.min(maxoff,off+bh)
    elseif e=="key" and a==keys.space then accepted=not accepted
    elseif e=="char" and (a=="a" or a=="y") then accepted=true
    elseif e=="scroll" then off=math.max(0,math.min(maxoff,off+a))
    elseif e=="click" and b==cl then accepted=not accepted
    else
      local r=common(e,a,accepted,true)
      if r then return r end
    end
  end
end

local function pComp()
  local sel=1
  while true do
    frame()
    head("Select components","Choose what to install on this computer.")
    local y0=cy+4
    local showSize=cw>=36
    for i,g in ipairs(GROUPS) do
      local row=y0+i-1
      local bg=(i==sel) and C.sel or C.win
      fill(cx,row,cw,1,bg)
      at(cx+1,row,g.on and "[x]" or "[ ]",bg,(g.on and not g.req) and C.acc or C.sub)
      local nw=showSize and (cw-15) or (cw-5)
      at(cx+5,row,pad(g.name,nw),bg,C.txt)
      if showSize then at(cx+cw-9,row,string.format("%6d KB",kb(gbytes(g))),bg,C.sub) end
    end
    local d=wrap(GROUPS[sel].desc..(GROUPS[sel].req and " (Required)" or ""),cw)
    for i=1,2 do at(cx,y0+#GROUPS+i,pad(d[i] or "",cw),C.win,C.sub) end
    at(cx,cl,pad("Space required: "..kb(bytesOf(selected())).." KB",cw),C.win,C.txt)
    nav{back=true,next=true,hint="Space Toggle"}
    local e,a,b=ev()
    local function toggle() if not GROUPS[sel].req then GROUPS[sel].on=not GROUPS[sel].on end end
    if e=="key" and a==keys.up then sel=math.max(1,sel-1)
    elseif e=="key" and a==keys.down then sel=math.min(#GROUPS,sel+1)
    elseif (e=="key" and a==keys.space) or (e=="char" and a:lower()=="t") then toggle()
    elseif e=="click" and a>=cx and a<=cx+cw-1 and b>=y0 and b<=y0+#GROUPS-1 then
      sel=b-y0+1 toggle()
    else
      local r=common(e,a,true,true)
      if r then return r end
    end
  end
end

local function pDrive()
  while true do
    local free=fs.getFreeSpace("/")
    local known=type(free)=="number" and free>0 and free<1e15
    local need=bytesOf(selected())+2048
    local prog=shell and shell.getRunningProgram and shell.getRunningProgram()
    local selfSize=(prog and fs.exists(prog)) and fs.getSize(prog) or 0
    local ok=(not known) or (free+selfSize)>=need
    frame()
    head("Select a drive","Where do you want to install WebOS?")
    local y=cy+4
    local fw=11
    at(cx,y,pad(" Name",cw-fw)..pad("Free space",fw),C.bar,C.sub)
    at(cx,y+1,pad(" Drive 0: Computer #"..os.getComputerID(),cw-fw)..pad(known and (kb(free).." KB") or "unknown",fw),C.sel,C.txt)
    local r=y+3
    for _,l in ipairs(wrap("WebOS needs about "..kb(need).." KB of free space.",cw)) do at(cx,r,pad(l,cw),C.win,C.txt) r=r+1 end
    for _,l in ipairs(wrap("An existing startup.lua is saved as startup.lua.bak.",cw)) do at(cx,r,pad(l,cw),C.win,C.sub) r=r+1 end
    if known and ok and free<need then
      r=r+1
      for _,l in ipairs(wrap("Space is tight, so Setup removes install.lua first (it is already loaded).",cw)) do at(cx,r,pad(l,cw),C.win,C.sub) r=r+1 end
    end
    if not ok then
      r=r+1
      for _,l in ipairs(wrap("There is not enough free space. Go back and clear some components.",cw)) do at(cx,r,pad(l,cw),C.win,C.err) r=r+1 end
    end
    nav{back=true,next=ok,label="Install",hint="F3 Cancel"}
    local e,a=ev()
    local res=common(e,a,ok,true)
    if res then return res end
  end
end

local function pInstall()
  local list=selected()
  local steps={"Preparing installation","Copying WebOS files","Applying settings","Finishing up"}
  frame()
  head("Installing WebOS","Please keep this computer turned on.")
  local y0=cy+4
  local function upd(si,pct,file)
    for i,s in ipairs(steps) do
      local mark,col="-",C.sub
      if i<si then mark,col="+",C.ok elseif i==si then mark,col=">",C.acc end
      at(cx,y0+i-1,mark,C.win,col)
      at(cx+2,y0+i-1,pad(s..(i==si and "..." or ""),cw-2),C.win,i<=si and C.txt or C.sub)
    end
    at(cx,cl-4,pad(pct.."%",cw),C.win,C.txt)
    fill(cx,cl-3,cw,2,C.bar)
    local n=math.floor(cw*pct/100)
    if n>0 then fill(cx,cl-3,n,2,C.acc) end
    at(cx,cl,pad(file or "",cw),C.win,C.sub)
    fill(wx,wy+wh-1,ww,1,C.acc)
    at(wx+2,wy+wh-1,pad("Installing WebOS  "..pct.."%",ww-4),C.acc,C.win)
  end
  do
    local prog=shell and shell.getRunningProgram and shell.getRunningProgram()
    local fr=fs.getFreeSpace("/")
    if prog and fs.exists(prog) and type(fr)=="number" and fr<bytesOf(list)+2048 then pcall(fs.delete,prog) end
  end
  upd(1,0) sleep(0.4)
  if fs.exists("/startup.lua") then
    if fs.exists("/startup.lua.bak") then fs.delete("/startup.lua.bak") end
    fs.move("/startup.lua","/startup.lua.bak")
  end
  if not fs.exists("/apps") then fs.makeDir("/apps") end
  upd(1,5) sleep(0.3)
  for i,f in ipairs(list) do
    upd(2,5+math.floor(i*85/#list),"/"..f)
    local dd=fs.getDir("/"..f)
    if dd~="" and not fs.exists(dd) then fs.makeDir(dd) end
    local h=fs.open("/"..f,"w")
    if not h then return false,f end
    h.write(DATA[f]) h.close()
    sleep(0.12)
  end
  upd(3,92) sleep(0.4)
  do
    local vh=fs.open("/.webos_version","w") if vh then vh.write(WEBOS_VERSION) vh.close() end
    if not fs.exists("/.webos_store_cfg") then
      local ch=fs.open("/.webos_store_cfg","w") if ch then ch.write(textutils.serialize(STORE_REPO)) ch.close() end
    end
  end
  if not os.getComputerLabel() then pcall(os.setComputerLabel,"WebOS") end
  upd(4,100) sleep(0.8)
  return true
end

local function pDone()
  local left=8
  local timer=os.startTimer(1)
  while true do
    frame()
    head("Installation complete","WebOS is ready to use.")
    local y=cy+4
    local text={"WebOS is now installed on this computer.","","If a floppy disk is in the disk drive, remove it now.","","Your computer will restart in "..left.." seconds."}
    for _,t in ipairs(text) do
      for _,l in ipairs(wrap(t,cw)) do at(cx,y,pad(l,cw),C.win,C.txt) y=y+1 end
    end
    nav{next=true,label="Restart now"}
    local e,a,b,c=os.pullEvent()
    if e=="timer" and a==timer then
      left=left-1
      if left<=0 then return end
      timer=os.startTimer(1)
    elseif e=="key" and a==keys.enter then return
    elseif e=="mouse_click" and hitAt(b,c)=="next" then return end
  end
end

local function main()
  splash()
  local st="lang"
  while true do
    if st=="lang" then
      if pLang()=="next" then st="start" else return "quit" end
    elseif st=="start" then
      local r=pStart()
      if r=="next" then st="license" elseif r=="back" then st="lang" else return "quit" end
    elseif st=="license" then
      local r=pLicense()
      if r=="next" then st="comp" elseif r=="back" then st="start" else return "quit" end
    elseif st=="comp" then
      local r=pComp()
      if r=="next" then st="drive" elseif r=="back" then st="license" else return "quit" end
    elseif st=="drive" then
      local r=pDrive()
      if r=="next" then break elseif r=="back" then st="comp" else return "quit" end
    end
  end
  local ok,f=pInstall()
  if not ok then return "fail",f end
  pDone()
  return "done"
end

setPal(true)
local ok,result,info=pcall(main)
setPal(false)
paint(colors.black,colors.white) term.clear() term.setCursorPos(1,1)
if not ok then
  print("WebOS Setup stopped: "..tostring(result))
elseif result=="done" then
  print("Restarting...") sleep(1) os.reboot()
elseif result=="fail" then
  print("Setup could not write /"..tostring(info)..".") print("The disk may be full or read-only.")
else print("WebOS Setup was not completed.") end
