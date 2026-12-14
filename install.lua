-- NovaOS Setup 5.0 for CC:Tweaked 1.12.2  -  run it with:  install
local WEBOS_VERSION="5.0.0"  -- bump this + version.txt on GitHub for every release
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
local TOP,TB=1,2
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
{"NovaOS AI","novaosai",colors.purple,"AI"},{"Files","explorer",colors.blue,"F"},{"Notepad","notepad",colors.yellow,"N"},
{"WordPad","wordpad",colors.blue,"W"},{"Paint","paint",colors.red,"P"},
{"Calculator","calc",colors.black,"C"},{"Media Player","media",colors.purple,"M"},
{"Browser","browser",colors.blue,"B"},{"Snipping Tool","snip",colors.magenta,"S"},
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
{"Nova Store","store",colors.blue,"S"},{"Settings","settings",colors.gray,"*"},{"Terminal","cmd",colors.black,">"}}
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
folder={".######.","#.#..#.#","########","###..###","#.####.#",".######."},
notes={"########","........","######..","######..","####....","########"},
brush={".######.","##....##","..####..","##....##",".######.","........"},
calc={"###..###","#.#..###","###..###","........","###..###","###..###"},
play={".##.....",".####...",".######.",".######.",".####...",".##....."},
globe={".######.","##...###","##..##.#","#.##..##","###...##",".######."},
sticky={"########","########","########","########","######..","######.."},
screen={"########","#......#","#......#","#......#","########","..####.."},
clock={".######.","##.#..##","##.###.#","##....##","##....##",".######."},
cal={"########","#......#","###..###","###..###","########","########"},
bars={"....##..","....##.#","##..##.#","##..####","##..####","########"},
check={"#..#####","........","#..#####","........","#..#####","........"},
photo={"..####..",".######.","##.##.##","##.##.##",".######.","..####.."},
pad={".######.","##.##.##","#..#.#.#","##.##.##","########",".##..##."},
gear={"..#..#..",".######.","###..###","###..###",".######.","..#..#.."},
prompt={"##......",".##.....","..##....",".##.....","##......","....####"},
chat={".######.","########","########","########",".######.","###....."},
note={"..######","..#....#","..#....#",".###.###","####.###",".##..##."},
person={"..####..","..####..","...##...",".######.","########","########"},
sun={"...##...","#.####.#","..#####.",".#######","########","........"},
bolt={"....###.","...###..","..#####.","....##..","...##...","..#....."},
radio={"......#.","....##..","########","#.####.#","#.####.#","########"},
dice={"########","##....##","...##...","##....##","########","........"},
snake={".#####..",".#......",".#####..",".....#..",".#####.#","........"},
tetris={"..##....",".####...","........","##......","###.....","........"},
mine={"#..##..#",".######.","########",".######.","#..##..#","........"},
brick={"###..###","........","...##...","........","..####..","........"},
pong={"#......#","#..##..#","#......#","......#.","......#.","........"},
hash={"..#..#..","########","..#..#..","########","..#..#..","..#..#.."},
apps={"##.##.##","........","##.##.##","........","##.##.##","........"},
info={"...##...","...##...","........","...##...","...##...","...##..."},
swap={"..#.....","######..","..#.....",".....#..","..######",".....#.."},
wordle={"##.##.##","##.##.##","........","##.##...","##.##...","........"},
bulb={"..####..",".######.",".######.","..####..","...##...","...##..."},
coin={"..####..",".#....#.","#..##..#","#..##..#",".#....#.","..####.."},
cam={"..####..","########","##....##","##.##.##","##....##","########"},
phone={"..###...",".###....",".##.....",".##.....",".###....","..###..."},
bag={"...##...","..####..",".##..##.","########",".#....#.","#......#"},
ai={"...##...","...##...",".######.","...##...","...##...","........"},
g2048={"###..###","#.#..#.#","###..###","........","###..###","###..###"},
piano={"#.#.#.#.","#.#.#.#.","#.#.#.#.","########","########","########"},
alarm={".#....#.","..####..",".##.###.",".######.","..####..",".#....#."},
invader={"..#..#..",".######.","##.##.##","########","#.####.#",".#....#."},
dino={"....###.","....####","...###..",".#####..",".##.##..",".#...#.."},
crate={"########","#.#..#.#","#..##..#","#..##..#","#.#..#.#","########"},
maze={"########","#...#..#","#.#.#.##","#.#....#","###.##.#","########"},
card={"..####..",".######.",".######.","########","...##...","..####.."},
quiz={"..####..",".#....#.","....##..","...##...","........","...##..."},
puzzle={".##..##.",".##..##.","........",".##.....",".##..##.","........"},
star={"...##...","...##...","########",".######.",".##..##.","#......#"},
drop={"...##...","..####..",".######.",".######.","..####..","........"},
basket={"...##...","........","........","#......#",".######.","........"},
whack={"..####..",".######.",".##..##.","########","########","........"},
typing={"########","#.#.#.#.","########",".#.#.#.#","..####..","........"},
pegs={".##..##.",".##..##.","........",".##..##.",".##..##.","........"},
slots={"##.##.##",".#..#..#","##.##.##","........","########","........"},
rps={"..##.#..",".###.#..","######..",".####...","..##....","........"},
journal={".##..##.","########","########","########",".######.","..####.."},
soccer={"..####..",".######.","##.##.##","##.##.##",".######.","..####.."},
car={"..####..",".######.","########","#.####.#","..####..","........"},
tron={"######..",".....#..",".....#..",".#####..",".#......",".#####.."},
snip={"#......#",".#....#.","..####..",".#....#.","#......#","........"},
word={"########","#......#","###.###.","###.###.","#......#","########"},
}
local GLID={explorer="folder",files="folder",notepad="notes",wordpad="word",paint="brush",calc="calc",media="play",browser="globe",
snip="snip",sticky="sticky",mediacenter="screen",clock="clock",timer="alarm",calendar="cal",taskman="bars",todo="check",
photos="photo",gallery="photo",games="pad",settings="gear",cmd="prompt",messages="chat",music="note",
contacts="person",weather="sun",flashlight="bolt",radio="radio",dice="dice",snake="snake",tetris="tetris",
mines="mine",minesweeper="mine",breakout="brick",pong="pong",ttt="hash",apps="apps",stopwatch="clock",sysinfo="info",converter="swap",piano="piano",messenger="chat",wordle="wordle",lightsout="bulb",camera="cam",call="phone",habits="check",budget="coin",clicker="coin",events="star",alarm="alarm",redstone="bolt",diskuse="bars",journal="journal",scicalc="calc",quiz="quiz",flashcards="card",sudoku="hash",reversi="pegs",life="apps",slots="slots",blackjack="card",sokoban="crate",dino="dino",tttmp="hash",reversimp="pegs",wordlemp="wordle",store="bag",
game2048="g2048",solitaire="card",freecell="card",spider="card",soccer="soccer",racing="car",memory="puzzle",connect4="pegs",tron="tron",hangman="quiz",flappy="play",simon="pegs",puzzle15="puzzle",dodge="drop",catch="basket",devices="screen",maze="maze",whack="whack",typing="typing",mastermind="pegs",spaceinv="invader",rps="rps",passgen="gear",novaosai="ai"}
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
local dragging,clickTarget,dragIcon,dragDock=nil,nil,nil,nil
local menuHits,quickHits,tbHits,startHit={},{},{},nil
local clockTimer
local DESK0={"novaosai","explorer","browser","notepad","cmd"}
local PINS0={"explorer","browser","novaosai","notepad","messenger","store","cmd"}
local function deskList() local d=settings.desk if type(d)=="table" and #d>0 then return d end return DESK0 end
local function pinList()
  if type(settings.pins)=="table" then return settings.pins end
  local t={} for _,v in ipairs(PINS0) do t[#t+1]=v end return t
end
local function ensurePins()
  if type(settings.pins)~="table" then settings.pins=pinList() end
  return settings.pins
end
local function isPinned(id)
  for _,v in ipairs(pinList()) do if v==id then return true end end
  return false
end
local function deskPos(i,f)
  local dp=settings.deskPos
  if type(dp)=="table" and type(dp[f])=="table" and dp[f].x and dp[f].y then
    local ix=math.max(2,math.min(math.max(2,W-8),dp[f].x))
    local iy=math.max(TOP+1,math.min(math.max(TOP+1,H-TB-3),dp[f].y))
    return ix,iy
  end
  local perCol=math.max(1,math.floor((H-TB-TOP-1)/4))
  local col=math.floor((i-1)/perCol)
  local row=(i-1)%perCol
  return math.min(math.max(2,W-8),2+col*10),TOP+1+row*4
end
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
local NO_DARK={games=1,minesweeper=1,solitaire=1,freecell=1,spider=1,soccer=1,racing=1,snake=1,game2048=1,g2048=1,tetris=1,memory=1,pong=1,connect4=1,tron=1,wordle=1,lightsout=1,hangman=1,breakout=1,flappy=1,ttt=1,simon=1,puzzle15=1,dodge=1,catch=1,sudoku=1,reversi=1,maze=1,whack=1,typing=1,mastermind=1,spaceinv=1,blackjack=1,dino=1,sokoban=1,slots=1,clicker=1,life=1,tttmp=1,reversimp=1,rps=1,wordlemp=1,mines=1}
local function makeProxy(real,noInv)
local p={}
local obg,ofg=colors.black,colors.white
local function mb(c)
if dark and not noInv then
if c==colors.white then return colors.black elseif c==colors.lightGray then return colors.gray end
end
return c
end
local function mf(f,b)
if dark and not noInv and (b==colors.white or b==colors.lightGray or b==colors.lightBlue) then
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
if w.max then w.x,w.y,w.w,w.h=1,TOP+1,W,H-TB-TOP
else
w.w=math.max(16,math.min(w.w,W)) w.h=math.max(4,math.min(w.h,H-TB-TOP))
w.x=math.max(1,math.min(w.x,W-w.w+1)) w.y=math.max(TOP+1,math.min(w.y,H-TB+1-w.h))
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
local _gid=(app and app[2]) or path:match("/apps/([%w_]+)%.lua")
w.buf=makeProxy(w.real,_gid and NO_DARK[_gid])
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
-- macOS style left traffic lights
root.setCursorPos(w.x+1,w.y) root.setTextColor(foc and colors.red or colors.gray) root.write("x ")
root.setTextColor(foc and colors.orange or colors.gray) root.write("- ")
root.setTextColor(foc and colors.green or colors.gray) root.write("+")
local ttl=w.title:sub(1,math.max(0,w.w-10))
local tx=w.x+math.max(8,math.floor((w.w-#ttl)/2))
root.setTextColor(tfg) root.setCursorPos(tx,w.y) root.write(ttl)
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
local lx,ly=math.floor(W/2)-4,math.floor((H-TB)/2)-1
root.setBackgroundColor(wall) root.setTextColor(dark and colors.cyan or colors.lightBlue)
root.setCursorPos(lx+3,ly) root.write(" * ")
root.setCursorPos(lx,ly+1) root.write("  NovaOS ")
end
if settings.icons~=false then
for i,f in ipairs(deskList()) do
local a=appByFile(f)
if a then
local ix,y=deskPos(i,f)
local st=settings.iconStyle
if st=="flat" or st=="tile" then drawIcon(root,ix,y,a[3],fgFor(a[3]),wall,a[2],a[4],st=="flat")
else
local gc=a[3]
if gc==wall or (light[gc] and light[wall]) or (not light[gc] and not light[wall]) then gc=fgFor(wall) end
drawIcon(root,ix,y,wall,gc,wall,a[2],a[4],false)
end
root.setBackgroundColor(selIcon==f and T(colors.lightBlue,colors.gray) or wall)
root.setTextColor(selIcon==f and T(colors.black,colors.white) or colors.white)
root.setCursorPos(ix,y+2) root.write(a[1]:sub(1,8))
end
end
end
end
local function bc(c) local i=0 while 2^i<c do i=i+1 end return string.format("%x",i) end
local topHits={}
local function drawTopBar()
topHits={}
local bar,fg,sel=T(colors.lightGray,colors.black),T(colors.black,colors.white),T(colors.white,colors.gray)
root.setBackgroundColor(bar) root.setTextColor(fg)
root.setCursorPos(1,1) root.write(string.rep(" ",W))
-- Left: Nova Menu pill
local nb=menuOpen and colors.blue or bar
local nf=menuOpen and colors.white or colors.cyan
root.setBackgroundColor(nb) root.setTextColor(nf)
root.setCursorPos(1,1) root.write(" * ")
root.setTextColor(menuOpen and colors.white or fg) root.write("Nova ")
topHits[#topHits+1]={1,9,function() menuOpen=not menuOpen quickOpen=false note=nil dirty=true end}
local t=topWin()
local actName=t and t.title:sub(1,14) or "Desktop"
root.setBackgroundColor(bar) root.setTextColor(T(colors.gray,colors.lightGray))
root.setCursorPos(11,1) root.write(actName)
-- Right: Quick Control Center + Clock
local c=clock()
local qx=W-#c-9
root.setBackgroundColor(quickOpen and sel or bar) root.setTextColor(fg)
root.setCursorPos(qx,1) root.write(" Quick ")
topHits[#topHits+1]={qx,qx+6,function() quickOpen=not quickOpen menuOpen=false dirty=true end}
root.setBackgroundColor(bar) root.setTextColor(fg)
root.setCursorPos(W-#c,1) root.write(c)
end
local function drawTaskbar()
drawTopBar()
tbHits={}
local wall=wallColor()
local dockBg,fg,sel=T(colors.lightGray,colors.gray),T(colors.black,colors.white),T(colors.white,colors.black)
root.setBackgroundColor(wall)
for r=H-TB+1,H do root.setCursorPos(1,r) root.write(string.rep(" ",W)) end
-- Dock items: pinned core apps + any extra open windows
local pins=pinList()
local items,seen={},{}
local t=topWin()
for _,id in ipairs(pins) do
  local a=appByFile(id)
  if a then
    local openW=nil
    for _,w in ipairs(wins) do if w.path=="/apps/"..id..".lua" then openW=w break end end
    items[#items+1]={app=a,win=openW,id=id,pinned=true}
    seen[id]=true
  end
end
local list={}
for _,w in ipairs(wins) do list[#list+1]=w end
table.sort(list,function(a,b) return a.id<b.id end)
for _,w in ipairs(list) do
  local id=(w.path or ""):match("/apps/([%w_]+)%.lua")
  if not (id and seen[id]) then items[#items+1]={win=w,id=id} end
end
local bw=7
local maxItems=math.max(1,math.floor((W-10)/bw))
while #items>maxItems do table.remove(items) end
local total=8+#items*bw
local x0=math.max(1,math.floor((W-total)/2)+1)
-- Draw floating dock pill background
root.setBackgroundColor(dockBg)
root.setCursorPos(x0,H-1) root.write(string.rep(" ",total))
root.setCursorPos(x0,H) root.write(string.rep(" ",total))
-- Launchpad button at dock start
local lpBg=menuOpen and colors.blue or dockBg
root.setBackgroundColor(lpBg) root.setTextColor(menuOpen and colors.white or colors.cyan)
root.setCursorPos(x0+1,H-1) root.write(" * * ")
root.setCursorPos(x0+1,H) root.write(" Apps")
startHit={x0+1,x0+6}
local x=x0+8
for _,it in ipairs(items) do
  local w=it.win
  local a=it.app
  local on=(w and w==t)
  local pb=on and sel or dockBg
  root.setBackgroundColor(pb)
  root.setCursorPos(x,H-1) root.write(string.rep(" ",bw-1))
  root.setCursorPos(x,H) root.write(string.rep(" ",bw-1))
  local col=w and w.color or (a and a[3] or colors.gray)
  local let=w and w.letter or (a and a[4] or "?")
  local gc=col
  if gc==pb or (light[gc] and light[pb]) or (not light[gc] and not light[pb]) then gc=fgFor(pb) end
  drawIcon(root,x,H-1,pb,gc,pb,it.id,let)
  if w then
    root.setBackgroundColor(on and colors.cyan or colors.blue)
    root.setCursorPos(x+2,H) root.write("  ")
  end
  local isDrag=(dragDock and dragDock.id==it.id)
  if isDrag then
    root.setBackgroundColor(colors.cyan) root.setTextColor(colors.black)
    root.setCursorPos(x,H) root.write("<"..string.rep(" ",math.max(0,bw-3))..">")
  end
  tbHits[#tbHits+1]={x,x+bw-2,function()
    if w then
      if w.min then w.min=false for i,v in ipairs(wins) do if v==w then table.remove(wins,i) break end end wins[#wins+1]=w
      elseif w==t then w.min=true
      else for i,v in ipairs(wins) do if v==w then table.remove(wins,i) break end end wins[#wins+1]=w end
    elseif a then
      launchApp(a)
    end
  end,id=it.id,pinned=it.pinned,win=w,app=a}
  x=x+bw
end
end
local function modeLabel() return modeMon and "Restart to PC" or "Restart to Monitor" end
local setTarget
local function drawStart()
menuHits={}
local mw,mh=47,16
local x0=2
local y0=TOP+1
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
local y0=TOP+1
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
native.setCursorPos(1,1) native.write("NovaOS is running on the monitor.")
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
local dh=nil
for _,h in ipairs(tbHits) do if x>=h[1] and x<=h[2] then dh=h break end end
if dh and dh.id then
  local id=dh.id
  items={}
  items[#items+1]={dh.win and "Focus" or "Open",dh[3]}
  if dh.pinned then
    local ps=pinList() local pidx=nil
    for i,v in ipairs(ps) do if v==id then pidx=i break end end
    if pidx and pidx>1 then items[#items+1]={"Move left",function() local p=ensurePins() p[pidx],p[pidx-1]=p[pidx-1],p[pidx] saveSettings() dirty=true end} end
    if pidx and pidx<#ps then items[#items+1]={"Move right",function() local p=ensurePins() p[pidx],p[pidx+1]=p[pidx+1],p[pidx] saveSettings() dirty=true end} end
    items[#items+1]={"Unpin from Dock",function() local p=ensurePins() for i,v in ipairs(p) do if v==id then table.remove(p,i) break end end saveSettings() dirty=true end}
  else
    items[#items+1]={"Pin to Dock",function() local p=ensurePins() p[#p+1]=id saveSettings() dirty=true end}
  end
  local onDesk=false for _,v in ipairs(deskList()) do if v==id then onDesk=true break end end
  if not onDesk then items[#items+1]={"Add to desktop",function() local d={} for _,v in ipairs(deskList()) do d[#d+1]=v end d[#d+1]=id settings.desk=d saveSettings() dirty=true end} end
  items[#items+1]={"-"}
  items[#items+1]={"Taskbar settings",sett(3)}
else
  items={{"Taskbar settings",sett(3)},{"Task Manager",open("taskman")},{"-"},{"Show desktop",function() for _,w in ipairs(wins) do w.min=true end dirty=true end}}
end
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
local ix,iy=deskPos(i,f)
if x>=ix and x<=ix+7 and y>=iy and y<=iy+2 then
local a=appByFile(f)
items={{"Open",function() if a then launchApp(a) end end}}
if isPinned(f) then
  items[#items+1]={"Unpin from Dock",function() local p=ensurePins() for k,v in ipairs(p) do if v==f then table.remove(p,k) break end end saveSettings() dirty=true end}
else
  items[#items+1]={"Pin to Dock",function() local p=ensurePins() p[#p+1]=f saveSettings() dirty=true end}
end
items[#items+1]={"Remove from desktop",function()
  local d={} for _,v in ipairs(deskList()) do if v~=f then d[#d+1]=v end end
  settings.desk=d if settings.deskPos then settings.deskPos[f]=nil end saveSettings() applySettings() dirty=true end}
break
end
end
end
if not items then
items={{"Refresh",function() dirty=true end},
{settings.icons~=false and "Hide desktop icons" or "Show desktop icons",function() settings.icons=(settings.icons==false) saveSettings() applySettings() dirty=true end},
{"Reset icon positions",function() settings.deskPos=nil saveSettings() dirty=true end},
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
if y<=TOP then
for _,h in ipairs(topHits) do if x>=h[1] and x<=h[2] then h[3]() dirty=true return end end
if overlay() then menuOpen=false quickOpen=false dirty=true end
return
end
if y>H-TB then
if startHit and x>=startHit[1] and x<=startHit[2] then menuOpen=not menuOpen quickOpen=false note=nil dirty=true return end
if overlay() then menuOpen=false quickOpen=false dirty=true end
for idx,h in ipairs(tbHits) do
  if x>=h[1] and x<=h[2] then
    if btn==1 and h.id then dragDock={id=h.id,pinned=h.pinned,sx=x,sy=y,moved=false,fn=h[3]} dirty=true
    else h[3]() dirty=true end
    return
  end
end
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
if x>=w.x+1 and x<=w.x+2 then w.dead=true
elseif x>=w.x+3 and x<=w.x+4 then w.min=true
elseif x>=w.x+5 and x<=w.x+6 then toggleMax(w)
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
local ix,iy=deskPos(i,f)
if x>=ix and x<=ix+7 and y>=iy and y<=iy+2 then
local a=appByFile(f)
local now=os.clock()
if btn==1 then dragIcon={id=f,ox=x-ix,oy=y-iy,sx=x,sy=y,moved=false} end
if lastIcon==f and now-lastClick<0.7 and a then launchApp(a) lastIcon=nil dragIcon=nil else selIcon=f lastIcon=f end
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
elseif dragIcon then
if math.abs(x-dragIcon.sx)>=1 or math.abs(y-dragIcon.sy)>=1 then dragIcon.moved=true end
if dragIcon.moved then
  if type(settings.deskPos)~="table" then settings.deskPos={} end
  local nx=math.max(2,math.min(math.max(2,W-8),x-dragIcon.ox))
  local ny=math.max(TOP+1,math.min(math.max(TOP+1,H-TB-3),y-dragIcon.oy))
  settings.deskPos[dragIcon.id]={x=nx,y=ny}
  lastIcon=nil dirty=true
end
elseif dragDock then
if math.abs(x-dragDock.sx)>=2 or math.abs(y-dragDock.sy)>=1 then dragDock.moved=true end
if dragDock.moved and dragDock.pinned and y>H-TB-1 then
  local p=ensurePins()
  local src=nil for i,v in ipairs(p) do if v==dragDock.id then src=i break end end
  local dst=nil
  for _,h in ipairs(tbHits) do
    if h.pinned and h.id~=dragDock.id and x>=h[1] and x<=h[2] then
      for i,v in ipairs(p) do if v==h.id then dst=i break end end
      break
    end
  end
  if src and dst and src~=dst then
    table.remove(p,src) table.insert(p,dst,dragDock.id)
    dirty=true
  end
end
elseif clickTarget and not clickTarget.dead then
resume(clickTarget,{"mouse_drag",btn,x-clickTarget.x+1,y-clickTarget.y})
end
end
local function onUp(btn,x,y)
if dragging then dragging=nil
elseif dragIcon then
  if dragIcon.moved then
    if y>H-TB and not isPinned(dragIcon.id) then
      local p=ensurePins() p[#p+1]=dragIcon.id
      settings.deskPos[dragIcon.id]=nil
    end
    saveSettings() dirty=true
  end
  dragIcon=nil
elseif dragDock then
  if dragDock.moved then
    if y<=H-TB-2 then
      local onDesk=false for _,v in ipairs(deskList()) do if v==dragDock.id then onDesk=true break end end
      if not onDesk then
        local d={} for _,v in ipairs(deskList()) do d[#d+1]=v end d[#d+1]=dragDock.id settings.desk=d
      end
      if type(settings.deskPos)~="table" then settings.deskPos={} end
      settings.deskPos[dragDock.id]={x=math.max(2,math.min(math.max(2,W-8),x-3)),y=math.max(TOP+1,math.min(math.max(TOP+1,H-TB-3),y-1))}
    end
    saveSettings() dirty=true
  elseif dragDock.fn then
    dragDock.fn() dirty=true
  end
  dragDock=nil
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
local name=os.getComputerLabel() or "NovaOS"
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
local function saveDeskMsg(from,msg,proto) local key,sender,text if proto=="webos-sms" and type(msg)=="table" and msg.t=="sms" then   key=tostring(from) sender="#"..tostring(from) text=tostring(msg.text or "") elseif proto=="webos-chat" and type(msg)=="table" and msg.t=="msg" then   key="all" sender=tostring(msg.name or ("#"..tostring(from))) text=tostring(msg.text or "") else return end if text=="" then return end local db={chats={},order={"all"}} if fs.exists("/.webos_messenger") then   local f=fs.open("/.webos_messenger","r")   if f then local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" and type(o.chats)=="table" then db=o end end end db.chats[key]=db.chats[key] or {name=(key=="all" and "All Chat" or ("#"..tostring(from))),msgs={},unread=0} local ch=db.chats[key] ch.msgs=ch.msgs or {} ch.msgs[#ch.msgs+1]={out=false,sender=sender,text=text,t=os.time()} while #ch.msgs>120 do table.remove(ch.msgs,1) end ch.unread=(ch.unread or 0)+1 local seen=false db.order=db.order or {"all"} for _,k in ipairs(db.order) do if k==key then seen=true break end end if not seen then table.insert(db.order,key=="all" and 1 or 2,key) end local f=fs.open("/.webos_messenger","w") if f then f.write(textutils.serialize(db)) f.close() end local openM=false for _,w in ipairs(wins) do if w.path=="/apps/messenger.lua" and not w.dead then openM=true resume(w,{"messenger_update"}) end end if not openM then note="New msg" dirty=true end end 
if n=="rednet_message" then saveDeskMsg(ev[2],ev[3],ev[4]) end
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
local cx,cy=math.floor(W/2),math.floor(H/2)-3
root.setTextColor(colors.cyan)
root.setCursorPos(cx-1,cy) root.write(" * ")
root.setCursorPos(cx-3,cy+1) root.write(" / \\ ")
root.setTextColor(colors.white) root.setCursorPos(cx-3,cy+3) root.write("NovaOS")
local bw=20
local bx=math.max(1,cx-math.floor(bw/2))
for i=1,bw do
  root.setBackgroundColor(colors.gray) root.setCursorPos(bx,cy+5) root.write(string.rep(" ",bw))
  root.setBackgroundColor(colors.cyan) root.setCursorPos(bx,cy+5) root.write(string.rep(" ",i))
  sleep(0.08)
end
root.setBackgroundColor(colors.black)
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
-- ===== page engine (shared by desktop Edge and phone Internet) =====
local UTFMAP={[8217]="'",[8216]="'",[8220]='"',[8221]='"',[8211]="-",[8212]="-",[8230]="...",[8226]="*",
  [169]="(c)",[174]="(r)",[8482]="TM",[160]=" ",[171]="<<",[187]=">>",[183]=".",[215]="x",[8203]="",
  [8206]="",[8207]="",[65279]="",[8250]=">",[8249]="<",[8364]="EUR",[163]="GBP",[176]="deg",
  [8594]="->",[8592]="<-",[9658]=">",[8722]="-",[8201]=" ",[8202]=" ",[8239]=" "}
local ENT={amp="&",lt="<",gt=">",quot='"',apos="'",nbsp=" ",copy="(c)",reg="(r)",hellip="...",mdash="-",
  ndash="-",lsquo="'",rsquo="'",ldquo='"',rdquo='"',bull="*",laquo="<<",raquo=">>",trade="TM",
  middot=".",times="x",euro="EUR"}
local function cpChar(n)
  if not n then return "?" end
  local r=UTFMAP[n]
  if r then return r end
  if n<128 then return string.char(n) end
  return "?"
end
local function utf8clean(s)
  s=s:gsub("[\194-\244][\128-\191]*",function(seq)
    local b1=seq:byte(1)
    local n
    if b1<224 and #seq>=2 then n=(b1-192)*64+(seq:byte(2)-128)
    elseif b1<240 and #seq>=3 then n=(b1-224)*4096+(seq:byte(2)-128)*64+(seq:byte(3)-128)
    elseif #seq>=4 then n=(b1-240)*262144+(seq:byte(2)-128)*4096+(seq:byte(3)-128)*64+(seq:byte(4)-128) end
    return cpChar(n)
  end)
  s=s:gsub("[\128-\255]","?")
  return s
end
local function decodeEnt(s)
  s=s:gsub("&#[xX](%x+);",function(h) return cpChar(tonumber(h,16)) end)
  s=s:gsub("&#(%d+);",function(d) return cpChar(tonumber(d)) end)
  s=s:gsub("&(%a+);",function(n) return ENT[n] or ENT[n:lower()] end)
  return s
end
local function urlenc(s) return (tostring(s):gsub("[^%w%-%._~]",function(c) return string.format("%%%02X",c:byte()) end)) end
local function ci(t) return (t:gsub("%a",function(c) return "["..c:lower()..c:upper().."]" end)) end

local function resolve(h,base)
  h=h:match("^%s*(.-)%s*$")
  h=h:gsub("&amp;","&")
  if h=="" or h:sub(1,1)=="#" or h:match("^[jJ]avascript:") or h:match("^mailto:") or h:match("^tel:") then return nil end
  if h:match("^%a[%w+.-]*://") then return h end
  local scheme,host,path=base:match("^(%a+://)([^/]+)(.*)$")
  if not scheme then return nil end
  if h:sub(1,2)=="//" then return scheme:sub(1,-3)..h end
  if h:sub(1,1)=="/" then return scheme..host..h end
  if h:sub(1,1)=="?" then return scheme..host..((path or ""):gsub("[?#].*$",""))..h end
  path=(path or ""):gsub("[?#].*$","")
  local dir=path:match("^(.*/)") or "/"
  return scheme..host..dir..h
end
local function unwrapDDG(u)
  local enc=u:match("duckduckgo%.com/l/%?.-uddg=([^&]+)")
  if enc then return (enc:gsub("%%(%x%x)",function(x) return string.char(tonumber(x,16)) end)) end
  return u
end
local function normalize(u)
  u=(u or ""):match("^%s*(.-)%s*$")
  if u=="" then return nil end
  if u:match("^about:") then return u end
  if u:match("^%a[%w+.-]*://") then return u end
  if not u:find(" ",1,true) and u:find(".",1,true) then return "https://"..u end
  return "https://lite.duckduckgo.com/lite/?q="..urlenc(u)
end

-- download a page: body or nil,error
local function fetch(u)
  if not http then return nil,"The HTTP API is disabled on this computer" end
  local hdr={["User-Agent"]="Mozilla/5.0 (compatible; NovaOS Edge; CC:Tweaked)",["Accept"]="text/html,*/*;q=0.8"}
  local ok,h,err,eh=pcall(http.get,{url=u,headers=hdr,binary=true})
  if not ok then ok,h,err,eh=pcall(http.get,u,hdr) end
  if not ok then return nil,tostring(h) end
  if not h then
    local code
    if eh and eh.getResponseCode then code=eh.getResponseCode() end
    if eh and eh.close then pcall(eh.close) end
    if code then return nil,"The server answered with HTTP error "..tostring(code) end
    return nil,tostring(err or "Could not connect")
  end
  local body=h.readAll() h.close()
  return body or ""
end

local HOME_HTML=[[<h1>Edge</h1>
<p>Type an address or some words in the address bar to browse or search.</p>
<h2>Quick links</h2>
<ul>
<li><a href="https://lite.duckduckgo.com/lite/">DuckDuckGo - search the web</a></li>
<li><a href="https://en.wikipedia.org/wiki/Main_Page">Wikipedia</a></li>
<li><a href="https://github.com/Moaz1kingXG/webos">NovaOS on GitHub</a></li>
<li><a href="https://example.com">example.com</a></li>
</ul>
<p>Links are blue - just click or tap them. Arabic and other non-English letters appear as ? because ComputerCraft cannot draw them.</p>]]

local function errHtml(msg)
  msg=tostring(msg):gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
  return "<h2>Cannot open this page</h2><p>"..msg.."</p><p>Check the address, and that HTTP is enabled and the site is allowed on this computer.</p>"
end

-- html -> lines of {text,fg,bg,linkIndex}
local function buildPage(html,base,width)
  local lines,links={},{}
  local title=html:match("<"..ci("title").."[^>]*>%s*(.-)%s*</"..ci("title")..">")
  if title then
    title=decodeEnt(utf8clean(title))
    title=title:gsub("%s+"," ")
  end
  if #html>250000 then html=html:sub(1,250000) end
  html=utf8clean(html)
  local plain=not html:find("<%a")
  html=html:gsub("<!%-%-.-%-%->","")
  for _,t in ipairs({"script","style","head","noscript","svg","template","iframe","select"}) do
    local c=ci(t)
    html=html:gsub("<"..c.."%f[%A][^>]*>.-</"..c..">","")
  end

  local cur,curLen={},0
  local inHead,link,pre,cellN=false,nil,plain,0
  local function flush()
    if #cur>0 then
      if cur[1][3]==colors.lightGray and curLen<width then
        cur[#cur+1]={string.rep(" ",width-curLen),colors.black,colors.lightGray,nil}
      end
      lines[#lines+1]=cur
    end
    cur,curLen={},0
  end
  local function blank()
    flush()
    local last=lines[#lines]
    if last and #last>0 then lines[#lines+1]={} end
  end
  local function style()
    local fg,bg=colors.black,colors.white
    if inHead then bg=colors.lightGray end
    if link then fg=colors.blue end
    return fg,bg
  end
  local function put(text,fg,bg,lk)
    while #text>width do
      if curLen>0 then flush() end
      cur[#cur+1]={text:sub(1,width),fg,bg,lk} curLen=width flush()
      text=text:sub(width+1)
    end
    if curLen>0 and curLen+1+#text>width then flush() end
    if curLen>0 then
      local pv=cur[#cur]
      cur[#cur+1]={" ",fg,bg,(pv and pv[4]==lk) and lk or nil}
      curLen=curLen+1
    end
    cur[#cur+1]={text,fg,bg,lk} curLen=curLen+#text
  end
  local function addText(s)
    if s=="" then return end
    if pre then
      local first=true
      for part in (s.."\n"):gmatch("([^\n]*)\n") do
        if not first then flush() end
        first=false
        part=part:gsub("\r",""):gsub("\t","  ")
        if #part>0 then
          part=part:sub(1,width)
          cur[#cur+1]={part,colors.gray,colors.white,nil} curLen=curLen+#part
        end
      end
      return
    end
    local fg,bg=style()
    for w in s:gmatch("%S+") do put(w,fg,bg,link) end
  end
  local function tagHandler(tag)
    local closing=tag:sub(1,1)=="/"
    local name=tag:match("^/?%s*(%a[%w]*)")
    if not name then return end
    name=name:lower()
    if name=="br" then flush()
    elseif name=="p" or name=="ul" or name=="ol" or name=="table" or name=="blockquote" or name=="dl" or name=="form" or name=="figure" then blank()
    elseif name=="div" or name=="section" or name=="article" or name=="main" or name=="aside" or name=="header" or name=="footer"
      or name=="nav" or name=="center" or name=="dd" or name=="dt" or name=="fieldset" then flush()
    elseif name=="tr" then flush() cellN=0
    elseif name=="td" or name=="th" then
      if not closing then
        cellN=cellN+1
        if cellN>1 then addText(" | ") end
      end
    elseif name=="li" then
      flush()
      if not closing then addText("* ") end
    elseif name:match("^h%d$") then
      blank() inHead=not closing
    elseif name=="a" then
      if closing then link=nil
      else
        local href=tag:match('[hH][rR][eE][fF]%s*=%s*"([^"]*)"') or tag:match("[hH][rR][eE][fF]%s*=%s*'([^']*)'")
          or tag:match("[hH][rR][eE][fF]%s*=%s*([^%s>]+)")
        local u=href and resolve(href,base)
        if u then u=unwrapDDG(u) links[#links+1]=u link=#links else link=nil end
      end
    elseif name=="img" then
      local alt=tag:match('[aA][lL][tT]%s*=%s*"([^"]*)"')
      if alt and alt~="" then addText("["..decodeEnt(alt).."]") end
    elseif name=="hr" then
      blank()
      lines[#lines+1]={{string.rep("-",width),colors.gray,colors.white,nil}}
    elseif name=="pre" then
      flush() pre=not closing
      if closing then blank() end
    end
  end

  if plain then
    addText(decodeEnt(html))
  else
    local pos,n,len=1,0,#html
    while pos<=len do
      local s=html:find("<",pos,true)
      if not s then addText(decodeEnt(html:sub(pos))) break end
      if s>pos then addText(decodeEnt(html:sub(pos,s-1))) end
      local te=html:find(">",s,true)
      if not te then break end
      tagHandler(html:sub(s+1,te-1))
      pos=te+1
      n=n+1
      if n%120==0 then sleep(0) end
    end
  end
  flush()
  while #lines>0 and #lines[#lines]==0 do table.remove(lines) end
  while #lines>0 and #lines[1]==0 do table.remove(lines,1) end
  if #lines==0 then lines[1]={{"(Nothing to show on this page)",colors.gray,colors.white,nil}} end
  return lines,links,title
end

local function drawScroll(x,y0,rows,top,total)
  local th=math.max(1,math.floor(rows*rows/math.max(total,1)))
  local range=math.max(1,total-rows)
  local tp=math.floor((top-1)/range*(rows-th)+0.5)
  for i=0,rows-1 do
    term.setCursorPos(x,y0+i)
    term.setBackgroundColor((total>rows and i>=tp and i<tp+th) and colors.gray or colors.lightGray)
    term.write(" ")
  end
end

local function drawLines(lines,top,y0,rows)
  for i=0,rows-1 do
    local ln=lines[top+i]
    if ln then
      local x=1
      for _,sg in ipairs(ln) do
        term.setCursorPos(x,y0+i) term.setBackgroundColor(sg[3]) term.setTextColor(sg[2]) term.write(sg[1])
        x=x+#sg[1]
      end
    end
  end
end

local function linkAt(lines,links,row,x)
  local ln=lines[row]
  if not ln then return nil end
  local cx=1
  for _,sg in ipairs(ln) do
    if x>=cx and x<cx+#sg[1] then return sg[4] and links[sg[4]] or nil end
    cx=cx+#sg[1]
  end
  return nil
end
-- ===== end of page engine =====

local HOME="about:home"
local url,title,lines,links,top,hist,status=nil,nil,{},{},1,{},"Ready"
local raw,rawBase,layW=nil,nil,0
local btns,running={},true
local draw

local function ask(msg)
  term.setBackgroundColor(colors.black) term.setTextColor(colors.white)
  term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
  return read()
end

local function layout()
  if not raw then return end
  layW=W
  lines,links,title=buildPage(raw,rawBase,math.max(10,W-1))
end

local function go(u,nohist)
  u=normalize(u)
  if not u then return end
  if not nohist and url and url~=u then hist[#hist+1]=url end
  url=u top=1 title=nil
  status="Loading..." draw()
  local failed=false
  if u==HOME then
    raw=HOME_HTML rawBase="https://home.local/"
  else
    local body,err=fetch(u)
    if not body then raw=errHtml(err) rawBase=u failed=true
    else raw=body rawBase=u end
  end
  layout()
  status=failed and "Failed" or ("Done - "..#links.." links")
  if title and webos_title then pcall(webos_title,title:sub(1,20).." - Edge") end
end

local function back() if #hist>0 then go(table.remove(hist),true) end end
local function askUrl() local u=ask("Address or search:") if u and u~="" then go(u) end end

local BMF="/.webos_bm"
local bms={}
if fs.exists(BMF) then
  local f=fs.open(BMF,"r") local o=textutils.unserialize(f.readAll()) f.close()
  if type(o)=="table" then bms=o end
end
local function saveBm() local f=fs.open(BMF,"w") f.write(textutils.serialize(bms)) f.close() end
local function addBm()
  if not url then return end
  for _,u in ipairs(bms) do if u==url then status="Already bookmarked" return end end
  bms[#bms+1]=url saveBm() status="Bookmarked"
end
local function showBm()
  while true do
    W,H=term.getSize()
    term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
    term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
    term.write(" Bookmarks   (click to open, x = delete, click here to close)")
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
  local nW,nH=term.getSize()
  if nW~=W or nH~=H then W,H=nW,nH end
  if layW~=W then layout() end
  btns={}
  term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
  term.setBackgroundColor(colors.lightGray) term.setCursorPos(1,1) term.clearLine()
  term.setBackgroundColor(colors.white) term.setCursorPos(2,1)
  term.write(" "..((title or url or "Edge"):sub(1,math.max(4,math.min(30,W-8)))).." ")
  term.setBackgroundColor(colors.white) term.setCursorPos(1,2) term.clearLine()
  local x=1
  local function b(l,fn)
    term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
    term.setCursorPos(x,2) term.write(" "..l.." ") btns[#btns+1]={x,#l+2,fn} x=x+#l+2
  end
  b("<",back) b("R",function() if url then go(url,true) end end)
  local ax=x+1
  local aw=math.max(6,W-ax-10)
  term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
  term.setCursorPos(ax,2) term.write((" "..tostring(url or "")..string.rep(" ",W)):sub(1,aw))
  btns[#btns+1]={ax,aw,askUrl}
  x=ax+aw+1
  b("*",addBm) b("B",function() local u=showBm() if u then go(u) end end) b("H",function() go(HOME) end)
  local rows=H-3
  local maxTop=math.max(1,#lines-rows+1)
  if top>maxTop then top=maxTop end
  if top<1 then top=1 end
  term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
  drawLines(lines,top,3,rows)
  drawScroll(W,3,rows,top,#lines)
  term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
  term.setCursorPos(1,H) term.clearLine() term.write(" "..status:sub(1,W-2))
end

go(args[1] or HOME,true)
while running do
  draw()
  local e,a,b,c=os.pullEvent()
  local rows=H-3
  if e=="mouse_click" then
    if c==2 then
      for _,bt in ipairs(btns) do if b>=bt[1] and b<bt[1]+bt[2] then bt[3]() break end end
    elseif c>=3 and c<H then
      if b==W then
        top=math.max(1,math.floor((c-3)/math.max(1,rows)*#lines)+1)
      else
        local u=linkAt(lines,links,top+c-3,b)
        if u then go(u) end
      end
    end
  elseif e=="mouse_scroll" then top=math.max(1,top+a*3)
  elseif e=="key" then
    if a==keys.down then top=top+1
    elseif a==keys.up then top=math.max(1,top-1)
    elseif a==keys.pageDown or a==keys.space then top=top+rows-1
    elseif a==keys.pageUp then top=math.max(1,top-rows+1)
    elseif a==keys.home then top=1
    elseif a==keys["end"] then top=math.max(1,#lines)
    elseif a==keys.backspace then back() end
  elseif e=="term_resize" then
    W,H=term.getSize()
  end
end
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear() term.setCursorPos(1,1)
]=====]
DATA["apps/calc.lua"]=[=====[
local W,H=term.getSize()
local expr,res,hexl,mode,showHist="","","",1,false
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
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.clearLine()
term.setTextColor(colors.orange) term.setCursorPos(2,1) term.write("* "..modes[mode])
btns[#btns+1]={1,1,16,function() mode=mode%4+1 showHist=false res,hexl="","" end}
term.setBackgroundColor(showHist and colors.orange or colors.black)
term.setTextColor(showHist and colors.black or colors.white)
term.setCursorPos(W-6,1) term.write(" Hist ")
btns[#btns+1]={W-6,1,6,function() showHist=not showHist end}
if mem~=0 then term.setTextColor(colors.cyan) term.setCursorPos(W-16,1) term.write("M="..tostring(mem):sub(1,5)) end
term.setBackgroundColor(colors.black) term.setTextColor(colors.gray)
local h=hist[1] or ""
term.setCursorPos(math.max(2,W-#h-1),2) term.write(h:sub(-(W-3)))
term.setTextColor(colors.lightGray)
term.setCursorPos(math.max(2,W-#expr-1),3) term.write(expr:sub(-(W-3)))
term.setTextColor(colors.cyan)
term.setCursorPos(math.max(2,W-#res-1),4) term.write(res)
term.setTextColor(colors.gray) term.setCursorPos(2,5) term.write(hexl:sub(1,W-2))
local bw=math.floor((W-1)/5)-1
local rows=math.ceil(#ext[mode]/5)+5
local stride=(7+(rows-1)*2<=H) and 2 or 1
local y=7
if showHist then
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,7) term.write("History (tap to reuse):")
for i=1,math.min(#hist,H-8) do
local hy=7+i
local item=hist[i]
term.setBackgroundColor(colors.gray) term.setTextColor(colors.white)
term.setCursorPos(2,hy) term.write((" "..item..string.rep(" ",W)):sub(1,W-2))
local val=item:match("=%s*(.+)$") or ""
btns[#btns+1]={2,hy,W-2,function() expr=expr..val showHist=false end}
end
else
local function grid(list)
for i,l in ipairs(list) do
local bg,fg=colors.gray,colors.white
if l=="=" or l=="+" or l=="-" or l=="*" or l=="/" then bg,fg=colors.orange,colors.black
elseif l=="AC" or l=="<-" or l=="+/-" then bg,fg=colors.lightGray,colors.black
elseif l=="MC" or l=="MR" or l=="M+" or l=="Ans" then bg,fg=colors.black,colors.orange
elseif not l:match("^[%d%.]$") then bg,fg=colors.blue,colors.white end
cell(2+((i-1)%5)*(bw+1),y+math.floor((i-1)/5)*stride,bw,l,function() press(l) end,bg,fg)
end
y=y+math.ceil(#list/5)*stride
end
grid(ext[mode]) grid(base)
end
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
x=button(x,1,"Clock",function() tab=1 end,tab==1 and colors.cyan or colors.gray,tab==1 and colors.black or colors.white)
x=button(x,1,"Stopwatch",function() tab=2 end,tab==2 and colors.cyan or colors.gray,tab==2 and colors.black or colors.white)
button(x,1,"Timer",function() tab=3 end,tab==3 and colors.cyan or colors.gray,tab==3 and colors.black or colors.white)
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
print("NovaOS Terminal   -   type exit to close")
print("")
shell.run("shell")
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
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.clearLine()
local x=1
local function b(l,fn,y,bg)
local useBg=bg or ((y or 1)==1 and colors.gray or colors.white)
local useFg=((useBg==colors.gray or useBg==colors.black) and colors.white or colors.black)
if l=="<" then useBg=colors.black useFg=colors.cyan end
term.setBackgroundColor(useBg) term.setTextColor(useFg)
term.setCursorPos(x,y or 1) term.write(" "..l.." ") btns[#btns+1]={x,y or 1,#l+2,fn} x=x+#l+2
end
b("<",up)
b("+Dir",function() local n=ask("New folder:") if n~="" then fs.makeDir(fs.combine(cwd,n)) refresh() end end)
b("+File",function() local n=ask("New file:") if n~="" then local f=fs.open(fs.combine(cwd,n),"w") if f then f.close() end refresh() end end)
b("Ren",function() local it,p=cur() if it then local n=ask("Rename to:") if n~="" then fs.move(p,fs.combine(cwd,n)) refresh() end end end)
b("Del",function() local it,p=cur() if it then if confirm==it.name then fs.delete(p) refresh() else confirm=it.name end end end,1,confirm and colors.cyan or nil)
b("Copy",function() local it,p=cur() if it then clip={path=p,cut=false} end end)
b("Cut",function() local it,p=cur() if it then clip={path=p,cut=true} end end)
b("Paste",doPaste,1,clip and colors.cyan or nil)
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
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.clearLine() term.setTextColor(colors.cyan) term.setCursorPos(2,1) term.write("* 2048  ") term.setTextColor(colors.white) term.write("Score "..score.."  Best "..best..(over and "  GAME OVER" or ""))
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
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.clearLine()
term.setTextColor(colors.cyan) term.setCursorPos(2,1) term.write("* NovaOS Arcade")
term.setTextColor(colors.white) term.setCursorPos(W-10,1) term.write(#list.." Games")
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
DATA["apps/messenger.lua"]=[=====[
-- Modern WebOS Messenger (Windows 11 style, compatible with WebOS Phone)
local DBF="/.webos_messenger"
local PROTO_CHAT,PROTO_SMS="webos-chat","webos-sms"
local myId=os.getComputerID()
local ACCTF,ACCTS="/.webos_account","/.webos_accounts"
local function loadTbl(p)
  if fs.exists(p) then
    local f=fs.open(p,"r")
    if f then local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then return o end end
  end
  return {}
end
local function saveTbl(p,t)
  local f=fs.open(p,"w") if f then f.write(textutils.serialize(t)) f.close() end
end
local acct=loadTbl(ACCTF)
local function saveAcct(a) saveTbl(ACCTF,a) end
local function isSignedIn() return type(acct)=="table" and acct.signedIn==true and type(acct.name)=="string" and acct.name~="" end
local function hashPw(u,p)
  local s=tostring(u):lower()..":"..tostring(p)
  local h1,h2=5381,52711
  for i=1,#s do local c=s:byte(i) h1=(h1*33+c)%4294967296 h2=(h2*131+c+h1)%4294967296 end
  return string.format("%08x%08x",h1,h2)
end
local function getSyncTopic()
  local c=loadTbl("/.webos_store_cfg")
  if type(c.topic)=="string" and c.topic~="" then return c.topic end
  if type(c.user)=="string" and c.user~="" and type(c.repo)=="string" and c.repo~="" then
    return "webos-"..c.user:lower():gsub("[^%w_]","_").."-"..c.repo:lower():gsub("[^%w_]","_")
  end
  return nil
end
local function syncMsgAccts()
  local db=loadTbl(ACCTS)
  local tp=getSyncTopic()
  if tp and http then
    local ok,h=pcall(http.get,"https://ntfy.sh/"..tp.."/json?poll=1&since=all",{["User-Agent"]="WebOS-Msg"})
    if ok and h then
      local b=h.readAll() or "" h.close()
      for line in b:gmatch('WOSACC|[^"\\]+') do
        local f={}
        for part in (line:sub(8).."|"):gmatch("([^|]*)|") do f[#f+1]=part end
        local k,nm,pw=f[1],f[2],f[3]
        if k and k~="" and nm and nm~="" and pw and pw~="" and not db[k] then db[k]={name=nm,pw=pw} end
      end
      saveTbl(ACCTS,db)
    end
  end
  return db
end
local function pushMsgAcct(k,rec)
  local tp=getSyncTopic()
  if tp and http then
    pcall(http.post,"https://ntfy.sh/"..tp,"WOSACC|"..k.."|"..rec.name:gsub("|","/").."|"..rec.pw,{["Title"]="WebOS account"})
  end
end
local myName=(isSignedIn() and acct.name) or os.getComputerLabel() or ("PC"..myId)
local W,H=term.getSize()
local online=false
for _,n in ipairs(peripheral.getNames()) do
  if peripheral.getType(n)=="modem" then
    if not rednet.isOpen(n) then pcall(rednet.open,n) end
    if rednet.isOpen(n) then online=true end
  end
end

local contacts={}
local function loadContacts()
  contacts={}
  for _,p in ipairs({"/.phone_contacts","/.webos_contacts"}) do
    if fs.exists(p) then
      local f=fs.open(p,"r")
      if f then
        local o=textutils.unserialize(f.readAll()) f.close()
        if type(o)=="table" then
          for _,c in ipairs(o) do
            if type(c)=="table" and c[2] then contacts[tostring(c[2])]=tostring(c[1] or ("#"..c[2])) end
          end
        end
      end
    end
  end
end
loadContacts()

local db={chats={},order={"all"}}
local function saveDB()
  local f=fs.open(DBF,"w")
  if f then f.write(textutils.serialize(db)) f.close() end
end
local function loadDB()
  if fs.exists(DBF) then
    local f=fs.open(DBF,"r")
    if f then
      local o=textutils.unserialize(f.readAll()) f.close()
      if type(o)=="table" and type(o.chats)=="table" then db=o end
    end
  end
  db.chats=db.chats or {}
  db.order=db.order or {"all"}
  if not db.chats["all"] then
    db.chats["all"]={name="All Chat",msgs={},unread=0}
  end
  local hasAll=false
  for _,k in ipairs(db.order) do if k=="all" then hasAll=true break end end
  if not hasAll then table.insert(db.order,1,"all") end
end
loadDB()

local activeKey="all"
local input,scroll,listScroll="",0,0
local viewMode="auto" -- "auto", "list", "chat"
local hits={}

local function clip(s,n)
  s=tostring(s or "")
  if n<=0 then return "" end
  if #s>n then return s:sub(1,math.max(0,n-1)).."~" end
  return s
end
local function T(x,y,s,fg,bg)
  if y<1 or y>H or x>W then return end
  term.setCursorPos(x,y)
  term.setBackgroundColor(bg or colors.white)
  term.setTextColor(fg or colors.black)
  term.write(clip(s,W-x+1))
end
local function fill(x,y,w,h,bg)
  term.setBackgroundColor(bg)
  local sp=string.rep(" ",math.max(0,w))
  for r=0,h-1 do
    if y+r>=1 and y+r<=H then term.setCursorPos(x,y+r) term.write(sp) end
  end
end
local function hit(x,y,w,h,fn) hits[#hits+1]={x,y,w,h,fn} end

local function chatTitle(key)
  if key=="all" then return "All Chat (Broadcast)" end
  local ch=db.chats[key]
  return contacts[key] or (ch and ch.name) or ("Phone/PC #"..key)
end

local function ensureChat(key,name)
  if not db.chats[key] then
    db.chats[key]={name=name or chatTitle(key),msgs={},unread=0}
    table.insert(db.order,2,key)
  elseif name and name~="" and not contacts[key] then
    db.chats[key].name=name
  end
end

local function addMessage(key,out,sender,text)
  ensureChat(key)
  local ch=db.chats[key]
  ch.msgs=ch.msgs or {}
  ch.msgs[#ch.msgs+1]={out=out,sender=sender,text=text,t=os.time()}
  while #ch.msgs>120 do table.remove(ch.msgs,1) end
  if key~=activeKey then ch.unread=(ch.unread or 0)+1 else ch.unread=0 end
  saveDB()
end

local function wrap(s,w)
  w=math.max(6,w)
  local out,cur={},""
  for word in tostring(s):gmatch("%S+") do
    if #word>w then
      if cur~="" then out[#out+1]=cur cur="" end
      for i=1,#word,w do out[#out+1]=word:sub(i,i+w-1) end
    elseif #cur+#word+(#cur>0 and 1 or 0)>w then
      out[#out+1]=cur cur=word
    else
      cur=(cur=="" and word or (cur.." "..word))
    end
  end
  if cur~="" then out[#out+1]=cur end
  if #out==0 then out[1]="" end
  return out
end

local statusMsg=""
local function readBar(prompt,mask)
  term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
  term.setCursorPos(1,H) term.clearLine() term.write(" "..prompt.." ")
  term.setCursorBlink(true)
  local r=read(mask)
  term.setCursorBlink(false)
  return r
end
local function signUpPrompt()
  local nm=readBar("New username:")
  if not nm or not nm:match("%S") then return false end
  nm=nm:match("^%s*(.-)%s*$"):gsub("|","")
  if nm:find("%s") then statusMsg="No spaces in username." return false end
  local pw=readBar("Password:","*")
  if not pw or pw=="" then statusMsg="Password required." return false end
  local db=syncMsgAccts()
  local k=nm:lower()
  if db[k] then statusMsg="Account exists! Use Sign in." return false end
  local rec={name=nm,pw=hashPw(k,pw)}
  db[k]=rec saveTbl(ACCTS,db)
  pushMsgAcct(k,rec)
  acct={signedIn=true,name=nm}
  saveAcct(acct) myName=nm statusMsg=""
  return true
end
local function signInPrompt()
  local nm=readBar("Username:")
  if not nm or not nm:match("%S") then return false end
  nm=nm:match("^%s*(.-)%s*$")
  local pw=readBar("Password:","*")
  if not pw or pw=="" then statusMsg="Password required." return false end
  local k=nm:lower()
  local db=loadTbl(ACCTS)
  if not db[k] then db=syncMsgAccts() end
  local rec=db[k]
  if not rec then statusMsg="No account. Use Sign up!" return false end
  if hashPw(k,pw)~=rec.pw then statusMsg="Wrong password!" return false end
  acct={signedIn=true,name=rec.name}
  saveAcct(acct) myName=rec.name statusMsg=""
  return true
end
local function ask(prompt,def)
  term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
  term.setCursorPos(1,H) term.clearLine() term.write(" "..clip(prompt,W-4).." ")
  term.setCursorBlink(true)
  local r=read(nil,nil,nil,def)
  term.setCursorBlink(false)
  return r
end

local function newChatPrompt()
  local idStr=ask("Phone/PC ID (number):","")
  local id=tonumber(idStr)
  if not id then return end
  local key=tostring(id)
  local nm=contacts[key] or ("#"..key)
  ensureChat(key,nm)
  activeKey=key
  db.chats[key].unread=0
  scroll=0
  viewMode="chat"
  saveDB()
end

local function sendMsg(txt)
  if not isSignedIn() then return end
  if not txt or txt=="" then return end
  local toid,ttext=txt:match("^/to%s+(%d+)%s+(.+)$")
  if toid then
    local key=tostring(tonumber(toid))
    if online then pcall(rednet.send,tonumber(toid),{t="sms",text=ttext},PROTO_SMS) end
    addMessage(key,true,myName,ttext)
    activeKey=key
    db.chats[key].unread=0
    scroll=0
    return
  end
  if activeKey=="all" then
    if online then pcall(rednet.broadcast,{t="msg",name=myName,text=txt},PROTO_CHAT) end
    addMessage("all",true,myName,txt)
  else
    local tid=tonumber(activeKey)
    if online and tid then pcall(rednet.send,tid,{t="sms",text=txt},PROTO_SMS) end
    addMessage(activeKey,true,myName,txt)
  end
  scroll=0
end

local function drawSidebar(sx,sw,showListOnly)
  fill(sx,2,sw,H-1,colors.lightGray)
  T(sx+1,2,clip("Chats",sw-8),colors.black,colors.lightGray)
  T(sx+sw-6,2," +New ",colors.white,colors.blue)
  hit(sx+sw-6,2,6,1,newChatPrompt)
  local y=3
  local maxRows=math.floor((H-3)/2)
  local maxLs=math.max(0,#db.order-maxRows)
  if listScroll>maxLs then listScroll=maxLs end
  for i=1,maxRows do
    local key=db.order[listScroll+i]
    if not key then break end
    local ch=db.chats[key]
    if ch then
      local sel=(key==activeKey)
      local bg=sel and colors.blue or colors.lightGray
      local fg=sel and colors.white or colors.black
      local subFg=sel and colors.lightBlue or colors.gray
      fill(sx,y,sw,2,bg)
      local title=(key=="all" and "# All Chat" or chatTitle(key))
      local badge=((ch.unread or 0)>0) and ("*"..ch.unread) or ""
      T(sx+1,y,clip(title,sw-#badge-2),fg,bg)
      if badge~="" then T(sx+sw-#badge-1,y,badge,colors.yellow,bg) end
      local last=ch.msgs and ch.msgs[#ch.msgs]
      local preview=last and ((last.out and "You: " or "")..last.text) or "No messages"
      T(sx+1,y+1,clip(preview,sw-2),subFg,bg)
      hit(sx,y,sw,2,function()
        activeKey=key
        ch.unread=0
        scroll=0
        if showListOnly then viewMode="chat" end
        saveDB()
      end)
      y=y+2
    end
  end
end

local function drawChatPane(cx,cw,showBack)
  fill(cx,2,cw,H-1,colors.white)
  -- Chat header
  fill(cx,2,cw,1,colors.white)
  local hx=cx+1
  if showBack then
    T(cx+1,2," < ",colors.black,colors.lightGray)
    hit(cx+1,2,3,1,function() viewMode="list" end)
    hx=cx+5
  end
  T(hx,2,clip(chatTitle(activeKey),cw-(hx-cx)-8),colors.blue,colors.white)
  T(cx+cw-7,2," Clear ",colors.red,colors.lightGray)
  hit(cx+cw-7,2,7,1,function()
    if db.chats[activeKey] then db.chats[activeKey].msgs={} scroll=0 saveDB() end
  end)

  -- Messages area (rows 3 .. H-2)
  local ch=db.chats[activeKey] or {msgs={}}
  local lines={}
  local maxBw=math.max(10,cw-6)
  for _,m in ipairs(ch.msgs or {}) do
    if not m.out and activeKey=="all" then
      lines[#lines+1]={txt=tostring(m.sender or "?"),hdr=true,out=false}
    end
    for _,wl in ipairs(wrap(m.text,maxBw)) do
      lines[#lines+1]={txt=wl,out=m.out}
    end
    lines[#lines+1]={gap=true}
  end
  local rows=math.max(1,H-4)
  local maxSc=math.max(0,#lines-rows)
  if scroll>maxSc then scroll=maxSc end
  local first=math.max(1,#lines-rows+1-scroll)
  for r=0,rows-1 do
    local it=lines[first+r]
    local py=3+r
    if it and not it.gap then
      if it.hdr then
        T(cx+1,py,clip(it.txt,cw-2),colors.gray,colors.white)
      else
        local btxt=" "..it.txt.." "
        local bg=it.out and colors.blue or colors.lightGray
        local fg=it.out and colors.white or colors.black
        local bx=it.out and math.max(cx+1,cx+cw-#btxt-1) or (cx+1)
        T(bx,py,btxt,fg,bg)
      end
    end
  end

  -- Input bar (row H)
  if not isSignedIn() then
    fill(cx,H,cw,1,colors.lightGray)
    local msgTxt=(statusMsg~="") and statusMsg or "To write, sign in account"
    local bw=19
    T(cx+1,H,clip(msgTxt,cw-bw-1),colors.red,colors.lightGray)
    T(cx+cw-19,H," Sign in ",colors.white,colors.blue)
    hit(cx+cw-19,H,9,1,function() signInPrompt() end)
    T(cx+cw-9,H," Sign up ",colors.white,colors.green)
    hit(cx+cw-9,H,9,1,function() signUpPrompt() end)
  else
    local sendW=6
    local inpW=math.max(6,cw-sendW-1)
    fill(cx,H,cw,1,colors.lightGray)
    local shown=(input=="") and "Type a message..." or (input.."_")
    local disp=shown:sub(-math.max(1,inpW-2))
    T(cx+1,H,clip(disp,inpW-1),(input=="") and colors.gray or colors.black,colors.lightGray)
    T(cx+cw-sendW,H," Send ",colors.white,online and colors.blue or colors.gray)
    hit(cx+cw-sendW,H,sendW,1,function()
      if input~="" then local t=input input="" sendMsg(t) end
    end)
  end
end

local function draw()
  W,H=term.getSize()
  hits={}
  term.setBackgroundColor(colors.white) term.clear()
  -- Top bar
  fill(1,1,W,1,colors.blue)
  local titleTxt=isSignedIn() and ("Messenger - "..acct.name.." (#"..myId..")") or ("Messenger (#"..myId..")")
  T(2,1,clip(titleTxt,W-18),colors.white,colors.blue)
  if isSignedIn() then
    T(W-16,1," Sign out ",colors.white,colors.red)
    hit(W-16,1,10,1,function() acct={} saveAcct(acct) myName=os.getComputerLabel() or ("PC"..myId) statusMsg="" end)
  else
    T(W-24,1," Sign in ",colors.white,colors.cyan)
    hit(W-24,1,9,1,function() signInPrompt() end)
    T(W-14,1," Sign up ",colors.white,colors.green)
    hit(W-14,1,9,1,function() signUpPrompt() end)
  end
  local st=online and "On" or "Off"
  T(W-#st-1,1,st,online and colors.lime or colors.orange,colors.blue)

  if W>=40 then
    local sw=math.min(20,math.floor(W*0.36))
    drawSidebar(1,sw,false)
    drawChatPane(sw+1,W-sw,false)
  else
    if viewMode=="list" or (viewMode=="auto" and activeKey=="all" and #(db.order)>1 and #(db.chats["all"].msgs)==0) then
      drawSidebar(1,W,true)
    else
      drawChatPane(1,W,true)
    end
  end
end

while true do
  draw()
  local e,a,b,c=os.pullEvent()
  if e=="char" then
    if isSignedIn() then input=input..a end
  elseif e=="paste" then
    if isSignedIn() then input=input..tostring(a):gsub("[\r\n]","") end
  elseif e=="key" then
    if a==keys.backspace then input=input:sub(1,-2)
    elseif a==keys.enter or a==(keys.numPadEnter or 156) then
      if not isSignedIn() then signInPrompt()
      elseif input~="" then local t=input input="" sendMsg(t) end
    elseif a==keys.up then scroll=scroll+1
    elseif a==keys.down then scroll=math.max(0,scroll-1) end
  elseif e=="mouse_click" then
    for i=#hits,1,-1 do
      local h=hits[i]
      if b>=h[1] and b<h[1]+h[3] and c>=h[2] and c<h[2]+h[4] then h[5]() break end
    end
  elseif e=="mouse_scroll" then
    if W>=40 and b<=math.min(20,math.floor(W*0.36)) then
      listScroll=math.max(0,listScroll+a)
    else
      scroll=math.max(0,scroll-a)
    end
  elseif e=="messenger_update" then
    loadDB()
    if db.chats[activeKey] then db.chats[activeKey].unread=0 saveDB() end
  elseif e=="rednet_message" then
    if c==PROTO_SMS and type(b)=="table" and b.t=="sms" then
      local key=tostring(a)
      addMessage(key,false,contacts[key] or ("#"..key),tostring(b.text or ""))
    elseif c==PROTO_CHAT and type(b)=="table" and b.t=="msg" then
      addMessage("all",false,tostring(b.name or ("#"..a)),tostring(b.text or ""))
    end
  elseif e=="term_resize" then
    W,H=term.getSize()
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
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.clearLine()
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
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.clearLine()
local function m(l,x,name)
term.setBackgroundColor(menu==name and colors.cyan or colors.gray) term.setTextColor(menu==name and colors.black or colors.white)
term.setCursorPos(x,1) term.write(" "..l.." ")
btns[#btns+1]={x,#l+2,function() menu=(menu==name) and nil or name end}
end
m("File",1,"file") m("Edit",7,"edit")
term.setBackgroundColor(colors.gray) term.setTextColor(colors.lightGray)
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
local pages={"System","Personalize","Dock","Desktop","Display","Sound","Network","Lock screen","Account","Shortcuts","Language","Themes","Quick panel"}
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
for r=1,H do term.setBackgroundColor(colors.gray) term.setCursorPos(1,r) term.write(string.rep(" ",15)) end
term.setBackgroundColor(colors.black) term.setTextColor(colors.cyan)
term.setCursorPos(1,1) term.write(" * NovaOS      ")
for i,n in ipairs(pages) do
local y=3+(i-1)*((H>=2*#pages+3) and 2 or 1)
if y<=H then
local sel=(i==page)
term.setBackgroundColor(sel and colors.cyan or colors.gray)
term.setTextColor(sel and colors.black or colors.white)
term.setCursorPos(1,y) term.write(((sel and " > " or "   ")..tr(n)..string.rep(" ",15)):sub(1,15))
hot(1,y,15,function() page=i end)
end
end
local x=18
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(16,1) term.write(string.rep(" ",math.max(0,W-15)))
term.setCursorPos(x,1) term.write("* "..tr(pages[page]))
if page==1 then
text(x,3,"NovaOS")
local wv="?" if fs.exists("/.webos_version") then local vf=fs.open("/.webos_version","r") wv=vf.readLine() or "?" vf.close() end
text(x,9,"Version: "..wv)
text(x,5,"Device:  "..(os.getComputerLabel() or ("Computer "..os.getComputerID())))
text(x,6,"ID:      "..os.getComputerID())
text(x,7,"System:  "..tostring(os.version()))
text(x,8,"Screen:  "..W.."x"..H)
local bx=button(x,10,"Rename PC",function() local n=ask("New name:") if n~="" then os.setComputerLabel(n) end end)
button(bx,10,"Reset settings",function() if checkCurrent() then fs.delete(SET) loadS() os.queueEvent("webos_settings") end end)
button(x,12,"Check for updates",function() if webos_launch then webos_launch("/apps/store.lua","App Store","update") end end,colors.cyan,colors.black)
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
text(x,9,"Dock buttons")
local tb1=button(x,10,"Icons",function() settings.taskStyle=nil save() end,settings.taskStyle~="text" and colors.lightBlue or colors.lightGray)
button(tb1,10,"Text",function() settings.taskStyle="text" save() end,settings.taskStyle=="text" and colors.lightBlue or colors.lightGray)
text(x,12,"Alignment")
local tb2=button(x,13,"Center",function() settings.taskAlign=nil save() end,settings.taskAlign~="left" and colors.lightBlue or colors.lightGray)
button(tb2,13,"Left",function() settings.taskAlign="left" save() end,settings.taskAlign=="left" and colors.lightBlue or colors.lightGray)
text(x,15,"Tip: drag icons on Desktop/Dock or right-click.",colors.gray)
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
local b1=button(x,14,"NovaOS",function() settings.iconStyle=nil save() end,(ist==nil) and colors.lightBlue or colors.lightGray)
local b2=button(b1,14,"Tile",function() settings.iconStyle="tile" save() end,ist=="tile" and colors.lightBlue or colors.lightGray)
button(b2,14,"Classic",function() settings.iconStyle="flat" save() end,ist=="flat" and colors.lightBlue or colors.lightGray)
elseif page==11 then
text(x,3,tr("Choose your language"))
local order=LT and LT.order or {"en"}
for i,code in ipairs(order) do
local sel=(settings.lang or "en")==code
button(x,3+i*2-1,(LT and LT.name[code]) or code,function() settings.lang=code save() end,sel and colors.blue or colors.lightGray,sel and colors.white or colors.black)
end
elseif page==12 then
text(x,3,"One tap changes theme, colors and wallpaper")
local PRE={
{"Nova Cyan",{theme="dark",accent=0x00B7C3,wall=colors.black,style="dots"}},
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
DATA["apps/taskman.lua"]=[=====[
local W,H=term.getSize()
local sel
local btns={}
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.clearLine() term.setTextColor(colors.cyan) term.setCursorPos(2,1) term.write("* NovaOS Task Manager") term.setBackgroundColor(colors.black)
local tasks=(webos_tasks and webos_tasks()) or {}
term.setTextColor(colors.lightGray) term.setCursorPos(2,2)
term.write(#tasks.." windows   uptime "..math.floor(os.clock()/60).." min   computer #"..os.getComputerID())
for i,t in ipairs(tasks) do
if i+3<=H-3 then
local on=t.id==sel
term.setBackgroundColor(on and colors.cyan or colors.black) term.setTextColor(colors.white)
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
b(x,"Switch to",function() if sel and webos_focus then webos_focus(sel) end end,colors.cyan)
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
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.clearLine() term.setTextColor(colors.cyan) term.setCursorPos(2,1) term.write("* NovaOS Task Manager") term.setBackgroundColor(colors.black)
if not webos_tasks then
term.setTextColor(colors.lightGray) term.setCursorPos(2,3) term.write("Open this from the NovaOS desktop.")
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
local BASE={[colors.white]=0xFFFFFF,[colors.orange]=0xFF9F0A,[colors.magenta]=0xBF5AF2,[colors.lightBlue]=0xDCEBFF,
[colors.yellow]=0xFFD60A,[colors.lime]=0x30D158,[colors.pink]=0xFF375F,[colors.gray]=0x2C2C2E,
[colors.lightGray]=0xE5E5EA,[colors.cyan]=0x5AC8FA,[colors.purple]=0x8944AB,[colors.blue]=0x0A84FF,
[colors.brown]=0xC7B8A1,[colors.green]=0x30D158,[colors.red]=0xFF453A,[colors.black]=0x000000}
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
if type(S.dock)~="table" or #S.dock==0 then S.dock={"call","messages","browser","camera"} end
if S.appsBtn==nil then S.appsBtn=false end
if type(S.shadeTiles)~="table" or #S.shadeTiles==0 then
S.shadeTiles={"wifi","sound","dark","aod","dnd","lock","apps","settings"}
end
dark=S.dark~=false
for k,v in pairs(BASE) do PAL[k]=v end
PAL[colors.blue]=S.accent or 0x0A84FF
if dark then PAL[colors.black]=0x000000 PAL[colors.gray]=0x1C1C1E PAL[colors.lightGray]=0x98A2B3 PAL[colors.lightBlue]=0x13263E end
end
local function saveS() local f=fs.open(SETF,"w") f.write(textutils.serialize(S)) f.close() end
loadS()
local function iosVer() return S.iosVer or "NovaOS" end
local function T(l,d) if dark then return d end return l end
local light={[colors.lightBlue]=1,[colors.yellow]=1,[colors.lime]=1,[colors.orange]=1,[colors.pink]=1,[colors.white]=1,[colors.lightGray]=1,[colors.cyan]=1}
local function fgFor(c)
if dark and (c==colors.lightBlue or c==colors.lightGray) then return colors.white end
if c==colors.white then return colors.blue end
return light[c] and colors.black or colors.white
end
local drawIcon
do
local GLYPH={
appstore={"...##...","..####..",".##..##.","########",".#....#.","#......#"},
folder={"###.....","########","########","########","########","########"},
notes={"########","........","######..","######..","####....","########"},
brush={".######.","##....##","..####..","##....##",".######.","........"},
calc={"###..###","#.#..###","###..###","........","###..###","###..###"},
play={".##.....",".####...",".######.",".######.",".####...",".##....."},
safari={".######.","##...###","##..##.#","#.##..##","###...##",".######."},
sticky={"########","########","########","########","######..","######.."},
screen={"########","#......#","#......#","#......#","########","..####.."},
clock={".######.","##.#..##","##.###.#","##....##","##....##",".######."},
cal={"########","#......#","###..###","###..###","########","########"},
bars={"....##..","....##.#","##..##.#","##..####","##..####","########"},
check={"#..#####","........","#..#####","........","#..#####","........"},
photo={"..####..",".######.","##.##.##","##.##.##",".######.","..####.."},
pad={".######.","##.##.##","#..#.#.#","##.##.##","########",".##..##."},
gear={"..#..#..",".######.","###..###","###..###",".######.","..#..#.."},
prompt={"##......",".##.....","..##....",".##.....","##......","....####"},
chat={".######.","########","########","########",".######.","###....."},
music={"..######","..#....#","..#....#",".###.###","####.###",".##..##."},
person={"..####..","..####..","...##...",".######.","########","########"},
weather={"...##...","#.####.#","..#####.",".#######","########","........"},
torch={"..####..","..####..","...##...","...##...","...##...","...##..."},
radio={"......#.","....##..","########","#.####.#","#.####.#","########"},
dice={"########","##....##","...##...","##....##","########","........"},
snake={".#####..",".#......",".#####..",".....#..",".#####.#","........"},
tetris={"..##....",".####...","........","##......","###.....","........"},
mine={"#..##..#",".######.","########",".######.","#..##..#","........"},
brick={"###..###","........","...##...","........","..####..","........"},
pong={"#......#","#..##..#","#......#","......#.","......#.","........"},
hash={"..#..#..","########","..#..#..","########","..#..#..","..#..#.."},
apps={"##.##.##","........","##.##.##","........","##.##.##","........"},
info={"...##...","...##...","........","...##...","...##...","...##..."},
swap={"..#.....","######..","..#.....",".....#..","..######",".....#.."},
wordle={"##.##.##","##.##.##","........","##.##...","##.##...","........"},
bulb={"..####..",".######.",".######.","..####..","...##...","...##..."},
coin={"..####..",".#....#.","#..##..#","#..##..#",".#....#.","..####.."},
cam={"..####..","########","##....##","##.##.##","##....##","########"},
phone={"..###...",".###....",".##.....",".##.....",".###....","..###..."},
ai={"...##...","...##...",".######.","...##...","...##...","........"},
g2048={"###..###","#.#..#.#","###..###","........","###..###","###..###"},
piano={"#.#.#.#.","#.#.#.#.","#.#.#.#.","########","########","########"},
key={"..###...",".#...#..","..###...","...#....","...###..","...#...."},
alarm={".#....#.","..####..",".##.###.",".######.","..####..",".#....#."},
invader={"..#..#..",".######.","##.##.##","########","#.####.#",".#....#."},
dino={"....###.","....####","...###..",".#####..",".##.##..",".#...#.."},
crate={"########","#.#..#.#","#..##..#","#..##..#","#.#..#.#","########"},
maze={"########","#...#..#","#.#.#.##","#.#....#","###.##.#","########"},
card={"..####..",".######.",".######.","########","...##...","..####.."},
quiz={"..####..",".#....#.","....##..","...##...","........","...##..."},
puzzle={".##..##.",".##..##.","........",".##.....",".##..##.","........"},
star={"...##...","...##...","########",".######.",".##..##.","#......#"},
drop={"...##...","..####..",".######.",".######.","..####..","........"},
basket={"...##...","........","........","#......#",".######.","........"},
whack={"..####..",".######.",".##..##.","########","########","........"},
typing={"########","#.#.#.#.","########",".#.#.#.#","..####..","........"},
pegs={".##..##.",".##..##.","........",".##..##.",".##..##.","........"},
slots={"##.##.##",".#..#..#","##.##.##","........","########","........"},
rps={"..##.#..",".###.#..","######..",".####...","..##....","........"},
journal={".##..##.","########","########","########",".######.","..####.."},
}
local GLID={store="appstore",explorer="folder",files="folder",notepad="notes",paint="brush",calc="calc",media="play",browser="safari",
sticky="sticky",mediacenter="screen",clock="clock",timer="alarm",calendar="cal",taskman="bars",todo="check",
photos="photo",gallery="photo",games="pad",settings="gear",cmd="prompt",messages="chat",music="music",
contacts="person",weather="weather",flashlight="torch",radio="radio",dice="dice",snake="snake",tetris="tetris",
mines="mine",breakout="brick",pong="pong",ttt="hash",apps="apps",stopwatch="clock",sysinfo="info",converter="swap",piano="piano",messenger="chat",wordle="wordle",lightsout="bulb",camera="cam",call="phone",habits="check",budget="coin",clicker="coin",events="star",alarm="alarm",redstone="torch",diskuse="bars",journal="journal",scicalc="calc",quiz="quiz",flashcards="card",sudoku="hash",reversi="pegs",life="apps",slots="slots",blackjack="card",sokoban="crate",dino="dino",tttmp="hash",reversimp="pegs",wordlemp="wordle",g2048="g2048",game2048="g2048",memory="puzzle",puzzle15="puzzle",dodge="drop",catch="basket",hangman="quiz",simon="pegs",maze="maze",whack="whack",typing="typing",mastermind="pegs",spaceinv="invader",rps="rps"}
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
local WP={
{"Nova Liquid",{colors.black,colors.blue,colors.cyan}},
{"Nova Prism",{colors.purple,colors.magenta,colors.blue}},
{"Titanium",{colors.black,colors.gray,colors.brown}},
{"Desert Gold",{colors.brown,colors.orange,colors.yellow}},
{"Aurora",{colors.purple,colors.blue,colors.cyan}},{"Sunset",{colors.magenta,colors.red,colors.orange}},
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
{"Messages","messages",colors.green,"Ms"},{"Browser","browser",colors.blue,"Br"},{"Photos","gallery",colors.white,"Ph"},
{"Settings","settings",colors.gray,"St"},{"Nova Store","store",colors.blue,"NS"},{"Notes","notepad",colors.yellow,"No"},{"Calculator","calc",colors.black,"Ca"},
{"Clock","clock",colors.black,"Cl"},{"Files","files",colors.white,"Fi"},{"Calendar","calendar",colors.red,"Ca"},
{"Reminders","todo",colors.white,"Re"},{"Music","music",colors.red,"Mu"},{"Contacts","contacts",colors.brown,"Co"},
{"Weather","weather",colors.lightBlue,"We"},{"Torch","flashlight",colors.black,"Fl"},{"Paint","paint",colors.cyan,"Pa"},
{"Radio","radio",colors.pink,"Ra"},{"Timer","timer",colors.orange,"Ti"},{"Dice","dice",colors.red,"Di",true},
{"Snake","snake",colors.lime,"Sn",true},{"2048","g2048",colors.orange,"20",true},{"Memory","memory",colors.purple,"Me",true},
{"Tetris","tetris",colors.blue,"Te",true},{"Mines","mines",colors.gray,"Mi",true},{"Breakout","breakout",colors.orange,"Br",true},
{"Flappy","flappy",colors.cyan,"Fl",true},{"Pong","pong",colors.black,"Po",true},{"TicTacToe","ttt",colors.pink,"TT",true},
{"Simon","simon",colors.magenta,"Si",true},{"15-Puzzle","puzzle15",colors.blue,"15",true},{"Dodge","dodge",colors.red,"Do",true},
{"Catch","catch",colors.yellow,"Ca",true},
{"Stopwatch","stopwatch",colors.black,"Sw"},{"About","sysinfo",colors.gray,"Ab"},{"Converter","converter",colors.green,"Cv"},
{"Wordle","wordle",colors.green,"Wd",true},{"Lights Out","lightsout",colors.yellow,"Lo",true},{"Hangman","hangman",colors.red,"Hm",true},{"Piano","piano",colors.black,"Pi"},
{"Phone","call",colors.green,"Ph"},{"Camera","camera",colors.lightGray,"Cm"},
{"Sudoku","sudoku",colors.blue,"Su",true},{"Reversi","reversi",colors.green,"Rv",true},{"Maze","maze",colors.brown,"Mz",true},{"Whack","whack",colors.orange,"Wh",true},{"Typing","typing",colors.cyan,"Ty",true},{"Mastermind","mastermind",colors.purple,"Mm",true},{"Invaders","spaceinv",colors.black,"In",true},{"Blackjack","blackjack",colors.green,"Bj",true},{"Dino","dino",colors.lime,"Di",true},{"Sokoban","sokoban",colors.brown,"Sk",true},{"Slots","slots",colors.yellow,"Sl",true},{"Coin Miner","clicker",colors.yellow,"Co",true},{"Life","life",colors.green,"Lf",true},{"Tic-Tac-Toe","tttmp",colors.pink,"TT",true},{"Reversi MP","reversimp",colors.green,"RM",true},{"RPS","rps",colors.orange,"RP",true},{"Wordle MP","wordlemp",colors.green,"WR",true},{"Habits","habits",colors.green,"Hb"},{"Budget","budget",colors.yellow,"Bu"},{"Flashcards","flashcards",colors.purple,"Fc"},{"Passwords","passgen",colors.gray,"Pw"},{"Events","events",colors.red,"Ev"},{"Alarm","alarm",colors.orange,"Al"},{"Disk","diskuse",colors.cyan,"Dk"},{"Journal","journal",colors.purple,"Jr"},{"Calc Pro","scicalc",colors.blue,"Cp"},{"Quiz","quiz",colors.magenta,"Qz",true}}
local DOCK={call=1,messages=1,browser=1,camera=1}
local SHARED={calc=1,notepad=1,todo=1,stopwatch=1,sysinfo=1,converter=1,wordle=1,lightsout=1,hangman=1,piano=1,call=1,camera=1,sudoku=1,reversi=1,maze=1,whack=1,typing=1,mastermind=1,spaceinv=1,blackjack=1,dino=1,sokoban=1,slots=1,clicker=1,life=1,tttmp=1,reversimp=1,rps=1,wordlemp=1,habits=1,budget=1,flashcards=1,passgen=1,events=1,alarm=1,diskuse=1,journal=1,scicalc=1,quiz=1}
local EXTRA={}
local function pathFor(f) return "/phone/apps/"..f..".lua" end
local APPS={}
local STORE_COLS={colors.blue,colors.green,colors.purple,colors.red,colors.cyan,colors.magenta,colors.brown,colors.orange}
local function rebuildApps()
APPS={}
EXTRA={}
local have={}
for _,a in ipairs(ALL) do if fs.exists(pathFor(a[2])) then APPS[#APPS+1]=a have[a[2]]=true end end
local reg
if fs.exists("/.webos_store_apps") then
local f=fs.open("/.webos_store_apps","r") if f then reg=textutils.unserialize(f.readAll()) f.close() end
end
if type(reg)=="table" then
local ids={}
for id in pairs(reg) do ids[#ids+1]=id end
table.sort(ids)
for _,id in ipairs(ids) do
local r=reg[id]
if type(id)=="string" and type(r)=="table" and not have[id] and fs.exists("/phone/apps/"..id..".lua") then
local name=tostring(r.name or id)
local n=0
for i=1,#id do n=n+id:byte(i) end
EXTRA[id]=true
APPS[#APPS+1]={name,id,STORE_COLS[n%#STORE_COLS+1],name:sub(1,2)}
end
end
end
end
rebuildApps()
local state,shade,shadeTab="lock",false,"ctrl"
local islandOpen=false
local drawerCat="all"
local procs,fg={},nil
local notes,unread={},false
local pinBuf,searchBuf="", ""
local patSeq,patUsed,patDragged,lockFails,lockUntil={},{},false,0,0
local dirty,running,clickTarget=true,true,nil
local hits={}
local clockTimer
local current
local dragStart,lastAct,lockMsg,drawerTop,homePage=nil,os.clock(),"",0,1
local islandBox=nil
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
local function big(str,x,y,col)
root.setBackgroundColor(col or colors.white)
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
for i=#hits,1,-1 do local h=hits[i] if x>=h[1] and x<h[1]+h[3] and y>=h[2] and y<h[2]+h[4] then return h end end
end
local function addHit(x,y,w,h,fn) hits[#hits+1]={x,y,w,h,fn} end
local NO_DARK={games=1,minesweeper=1,solitaire=1,freecell=1,spider=1,soccer=1,racing=1,snake=1,game2048=1,g2048=1,tetris=1,memory=1,pong=1,connect4=1,tron=1,wordle=1,lightsout=1,hangman=1,breakout=1,flappy=1,ttt=1,simon=1,puzzle15=1,dodge=1,catch=1,sudoku=1,reversi=1,maze=1,whack=1,typing=1,mastermind=1,spaceinv=1,blackjack=1,dino=1,sokoban=1,slots=1,clicker=1,life=1,tttmp=1,reversimp=1,rps=1,wordlemp=1,mines=1}
local function makeProxy(real,noInv)
local p={}
local obg,ofg=colors.black,colors.white
local function mb(c) if dark and not noInv then if c==colors.white then return colors.black elseif c==colors.lightGray then return colors.gray end end return c end
local function mf(f,b)
if dark and not noInv and (b==colors.white or b==colors.lightGray or b==colors.lightBlue) then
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
local drawIslandPopup
local function resume(p,ev)
if p.dead or coroutine.status(p.co)=="dead" then p.dead=true return end
if p.filter and ev[1]~=p.filter and ev[1]~="terminate" then return end
local buffered=(state=="app" and fg==p and not shade)
if buffered then p.real.setVisible(false) end
local prev=current current=p
local old=term.redirect(p.buf)
local ok,res=coroutine.resume(p.co,unp(ev,1,#ev))
term.redirect(old) current=prev
if buffered then p.real.setVisible(true) if islandOpen and drawIslandPopup then drawIslandPopup() end end
if not ok or coroutine.status(p.co)=="dead" then p.dead=true else p.filter=res end
end
local function openApp(a,args)
islandOpen=false
for i,p in ipairs(procs) do
if not args and p.file==a[2] then table.remove(procs,i) procs[#procs+1]=p fg=p state="app" shade=false dirty=true return end
end
local p={file=a[2],title=a[1],color=a[3],dead=false}
p.real=window.create(root,1,2,W,H-2,false)
palette(p.real,true)
p.buf=makeProxy(p.real,NO_DARK[a[2]])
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
_G.phone_home=function() state="home" islandOpen=false dirty=true end
_G.phone_rescan=function() rebuildApps() dirty=true end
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
local function activeMedia()
for _,p in ipairs(procs) do if (p.file=="music" or p.file=="radio" or p.file=="call" or p.file=="timer") and not p.dead then return p end end
end
local function statusBar()
if S.sbHide then islandBox=nil return end
local onApp=(state=="app" and fg and not shade)
local bg=onApp and T(colors.white,colors.black) or (shade and T(colors.lightGray,colors.black) or wpColor(1))
local fgc=(onApp or (shade and not dark)) and T(colors.black,colors.white) or colors.white
root.setBackgroundColor(bg) root.setTextColor(fgc)
root.setCursorPos(1,1) root.write(string.rep(" ",W))
local left=2
if S.sbClock~=false then
local c=clockStr()
root.setCursorPos(2,1) root.write(c)
left=3+#c
end
local mp=activeMedia()
local playing,actApp=mp and mp.title or false,mp and mp.file or nil
local islandTxt,islandFg=" (o) ",colors.lightGray
if unread and #notes>0 then
islandTxt=" * "..(notes[1][1] or "Alert"):sub(1,6).." " islandFg=colors.orange
elseif playing then
local eq=(math.floor(os.clock()*2)%2==0) and "~" or "="
islandTxt=" "..eq.." "..playing:sub(1,6).." " islandFg=(actApp=="call" and colors.lime or colors.cyan)
elseif S.dnd and S.sbDnd~=false then
islandTxt=" (DND) " islandFg=colors.purple
elseif S.mute and S.sbMute~=false then
islandTxt=" Mute " islandFg=colors.red
end
local iw=#islandTxt
local ix=math.floor((W-iw)/2)+1
islandBox=nil
if S.island~=false and ix>left and ix+iw<W-6 then
root.setBackgroundColor(colors.black) root.setTextColor(islandFg)
root.setCursorPos(ix,1) root.write(islandTxt)
islandBox={ix,ix+iw-1,actApp}
end
root.setBackgroundColor(bg) root.setTextColor(fgc)
local parts={}
if S.sbWifi~=false and netOpen() then parts[#parts+1]="5G" end
if S.sbBatt~=false then parts[#parts+1]=(S.sbBattText or "100%") end
local r=table.concat(parts," ")
if #r>0 then root.setCursorPos(math.max(1,W-#r),1) root.write(r) end
end
drawIslandPopup=function()
if not islandOpen then return end
hits={}
local iw=math.min(W-2,24)
local ix=math.floor((W-iw)/2)+1
local iy=2
for r=0,3 do
root.setBackgroundColor(colors.black) root.setTextColor(colors.white)
root.setCursorPos(ix,iy+r) root.write(string.rep(" ",iw))
end
local mp=activeMedia()
if mp then
root.setTextColor(colors.cyan) root.setCursorPos(ix+1,iy) root.write(("~ "..mp.title):sub(1,iw-5))
root.setBackgroundColor(colors.gray) root.setTextColor(colors.white)
root.setCursorPos(ix+iw-4,iy) root.write(" x ")
addHit(ix+iw-4,iy,3,1,function() islandOpen=false end)
root.setBackgroundColor(colors.black) root.setTextColor(colors.lightGray)
root.setCursorPos(ix+1,iy+1) root.write("Live Activity")
root.setBackgroundColor(colors.blue) root.setTextColor(colors.white)
root.setCursorPos(ix+1,iy+2) root.write(" Open ")
addHit(ix+1,iy+2,6,1,function() islandOpen=false openApp({mp.title,mp.file,mp.color}) end)
root.setBackgroundColor(colors.red) root.setTextColor(colors.white)
root.setCursorPos(ix+8,iy+2) root.write(" End ")
addHit(ix+8,iy+2,5,1,function() killProc(mp) islandOpen=false end)
root.setBackgroundColor(colors.purple) root.setTextColor(colors.white)
root.setCursorPos(ix+14,iy+2) root.write(" AI ")
addHit(ix+14,iy+2,4,1,function() islandOpen=false openApp({"NovaOS AI",colors.purple,"AI"}) end)
elseif #notes>0 then
local n=notes[1]
root.setTextColor(colors.orange) root.setCursorPos(ix+1,iy) root.write(("* "..tostring(n[1])):sub(1,iw-5))
root.setBackgroundColor(colors.gray) root.setTextColor(colors.white)
root.setCursorPos(ix+iw-4,iy) root.write(" x ")
addHit(ix+iw-4,iy,3,1,function() islandOpen=false end)
root.setBackgroundColor(colors.black) root.setTextColor(colors.white)
root.setCursorPos(ix+1,iy+1) root.write(tostring(n[2] or ""):sub(1,iw-2))
root.setBackgroundColor(colors.blue) root.setTextColor(colors.white)
root.setCursorPos(ix+1,iy+2) root.write(" View ")
addHit(ix+1,iy+2,6,1,function() islandOpen=false shade=true shadeTab="notif" unread=false end)
root.setBackgroundColor(colors.gray) root.setTextColor(colors.white)
root.setCursorPos(ix+8,iy+2) root.write(" Clear ")
addHit(ix+8,iy+2,7,1,function() table.remove(notes,1) unread=false islandOpen=false end)
root.setBackgroundColor(colors.purple) root.setTextColor(colors.white)
root.setCursorPos(ix+16,iy+2) root.write(" AI ")
addHit(ix+16,iy+2,4,1,function() islandOpen=false openApp({"NovaOS AI",colors.purple,"AI"}) end)
else
root.setTextColor(colors.cyan) root.setCursorPos(ix+1,iy) root.write("Live Pill")
root.setBackgroundColor(colors.gray) root.setTextColor(colors.white)
root.setCursorPos(ix+iw-4,iy) root.write(" x ")
addHit(ix+iw-4,iy,3,1,function() islandOpen=false end)
root.setBackgroundColor(colors.black) root.setTextColor(colors.lightGray)
root.setCursorPos(ix+1,iy+1) root.write("NovaPhone")
local bx=ix+1
local function qpill(lbl,on,fn)
root.setBackgroundColor(on and colors.blue or colors.gray) root.setTextColor(colors.white)
root.setCursorPos(bx,iy+2) root.write(lbl)
addHit(bx,iy+2,#lbl,1,fn)
bx=bx+#lbl+1
end
qpill("Mute",S.mute,function() S.mute=not S.mute saveS() end)
qpill("DND",S.dnd,function() S.dnd=not S.dnd saveS() end)
qpill(" AI ",false,function() islandOpen=false for _,a in ipairs(APPS) do if a[2]=="novaosai" then openApp(a) return end end openApp({"NovaOS AI",colors.magenta,"AI"}) end)
end
end
local function navBar()
local isLockOrHome=(state=="lock" or state=="home") and not shade
local bg=(state=="lock" and not shade) and wpColor(H) or (state=="home" and not shade and wpColor(H) or T(colors.white,colors.black))
local fgc=(isLockOrHome) and colors.white or T(colors.gray,colors.lightGray)
root.setBackgroundColor(bg) root.setTextColor(fgc)
root.setCursorPos(1,H) root.write(string.rep(" ",W))
if not isLockOrHome then
root.setCursorPos(2,H) root.write("||")
end
local bw=math.min(10,math.max(8,math.floor(W/3)))
local bx=math.floor((W-bw)/2)+1
root.setTextColor(isLockOrHome and colors.white or T(colors.black,colors.white))
root.setCursorPos(bx,H) root.write(string.rep("=",bw))
if not isLockOrHome then
root.setTextColor(fgc)
root.setCursorPos(W-2,H) root.write("x")
end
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
if type(ids)~="table" or #ids==0 then ids={"call","messages","browser","camera"} end
local maxn=4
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
local cols=(W>=26) and 4 or 3
local cwid=math.floor((W-2)/cols)
local coff=math.floor((cwid-6)/2)
local rowsAvail=math.max(1,math.floor((H-8)/4))
local perPage1=math.max(cols,cols*math.max(1,rowsAvail-1))
local perPageN=cols*rowsAvail
local totalPages=1
if #APPS>perPage1 then totalPages=1+math.ceil((#APPS-perPage1)/perPageN) end
homePage=homePage or 1
if homePage<1 then homePage=1 elseif homePage>totalPages then homePage=totalPages end
local startIdx,endIdx,gridY
if homePage==1 then
local sea,wcol,base=("Spring"),colors.lime,22
local d=os.day()%120
if d<30 then sea,wcol,base="Spring",colors.lime,22
elseif d<60 then sea,wcol,base="Summer",colors.yellow,32
elseif d<90 then sea,wcol,base="Autumn",colors.orange,18
else sea,wcol,base="Winter",colors.lightBlue,8 end
local okT,tm=pcall(os.time,"local") if not okT then tm=os.time() end
local hh=math.floor(tm)
local temp=base+(hh>10 and hh<16 and 3 or -2)
local wbg=T(colors.lightBlue,colors.gray)
local wfg=T(colors.black,colors.white)
local half=math.floor((W-3)/2)
local x2=2+half+1
local w2=W-x2
for wy=3,5 do root.setBackgroundColor(wbg) root.setCursorPos(2,wy) root.write(string.rep(" ",half)) end
root.setBackgroundColor(wbg) root.setTextColor(wcol)
root.setCursorPos(3,3) root.write(string.format("%dC",temp))
root.setTextColor(wfg)
root.setCursorPos(3,4) root.write(sea:sub(1,half-2))
root.setTextColor(T(colors.gray,colors.lightGray))
root.setCursorPos(3,5) root.write("Weather")
for wy=3,5 do root.setBackgroundColor(wbg) root.setCursorPos(x2,wy) root.write(string.rep(" ",w2)) end
local cs=clockStr()
root.setBackgroundColor(wbg) root.setTextColor(colors.cyan)
root.setCursorPos(x2+1,3) root.write(cs:sub(1,w2-2))
local okd,ds=pcall(os.date,"%a %d")
root.setTextColor(wfg)
root.setCursorPos(x2+1,4) root.write((okd and type(ds)=="string" and ds or iosVer()):sub(1,w2-2))
root.setTextColor(colors.blue)
root.setCursorPos(x2+1,5) root.write((iosVer().." >"):sub(1,w2-2))
addHit(2,3,half,3,function() for _,a in ipairs(APPS) do if a[2]=="weather" then openApp(a) return end end end)
addHit(x2,3,w2,2,function() for _,a in ipairs(APPS) do if a[2]=="clock" then openApp(a) return end end end)
addHit(x2,5,w2,1,function() state="drawer" end)
startIdx=1 endIdx=math.min(#APPS,perPage1) gridY=7
else
startIdx=perPage1+(homePage-2)*perPageN+1
endIdx=math.min(#APPS,startIdx+perPageN-1)
gridY=3
end
for idx=startIdx,endIdx do
local k=idx-startIdx
local a=APPS[idx]
local cx=2+(k%cols)*cwid+coff
local cy=gridY+math.floor(k/cols)*4
if cy+2<=H-6 then
icon(cx,cy,a,wpColor(cy+2),colors.white)
addHit(cx,cy,6,3,function() openApp(a) end)
end
end
local py=H-5
local pill=" o Search "
if totalPages>1 then
if homePage>1 then
root.setBackgroundColor(wpColor(py)) root.setTextColor(colors.white)
root.setCursorPos(2,py) root.write("<")
addHit(1,py,3,1,function() homePage=homePage-1 end)
end
local px=math.floor((W-#pill)/2)+1
root.setBackgroundColor(T(colors.lightGray,colors.gray)) root.setTextColor(T(colors.black,colors.lightGray))
root.setCursorPos(px,py) root.write(pill)
addHit(px,py,#pill,1,function() searchBuf="" state="search" end)
if homePage<totalPages then
root.setBackgroundColor(wpColor(py)) root.setTextColor(colors.white)
root.setCursorPos(W-2,py) root.write(">")
addHit(W-3,py,3,1,function() homePage=homePage+1 end)
end
else
local px=math.floor((W-#pill)/2)+1
root.setBackgroundColor(T(colors.lightGray,colors.gray)) root.setTextColor(T(colors.black,colors.lightGray))
root.setCursorPos(px,py) root.write(pill)
addHit(px,py,#pill,1,function() searchBuf="" state="search" end)
end
local dock=dockApps()
local dockBg=T(colors.lightGray,colors.gray)
for y=H-4,H-2 do root.setBackgroundColor(dockBg) root.setCursorPos(2,y) root.write(string.rep(" ",W-2)) end
local slots=math.max(1,#dock)
local gap=math.max(6,math.floor((W-2)/slots))
local doff=math.floor((gap-6)/2)
for i,a in ipairs(dock) do
local cx=2+(i-1)*gap+doff
if cx+5<=W-1 then
icon(cx,H-4,a,nil)
addHit(cx,H-4,6,3,function() openApp(a) end)
end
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
local function drawAOD()
root.setBackgroundColor(colors.black) root.clear()
center(2,"NovaPhone",colors.gray,colors.black)
local okd,d=pcall(os.date,"%a, %b %d")
if okd and type(d)=="string" then center(4,d,colors.lightGray,colors.black) end
local h,m=timeParts()
if S.h24==false then h=h%12 if h==0 then h=12 end end
big(string.format("%02d:%02d",h,m),math.floor((W-19)/2)+1,6,colors.gray)
local bstr=(S.sbBattText or "100%").."  "..(#notes>0 and ("* "..#notes) or "NovaOS")
center(13,bstr,colors.gray,colors.black)
center(H-2,"Tap to wake",colors.gray,colors.black)
local bw=math.min(10,math.max(8,math.floor(W/3)))
root.setCursorPos(math.floor((W-bw)/2)+1,H) root.setTextColor(colors.gray) root.write(string.rep("=",bw))
addHit(1,1,W,H,function() state="lock" end)
end
local function drawLock()
wall(1,H)
center(2,"[o] Lock  "..iosVer(),colors.cyan,wpColor(2))
local okd,d=pcall(os.date,"%a, %b %d")
if okd and type(d)=="string" then center(3,d,colors.white,wpColor(3)) end
local h,m=timeParts()
if S.h24==false then h=h%12 if h==0 then h=12 end end
do
local cs=S.lockClock or "big"
if cs=="big" then big(string.format("%02d:%02d",h,m),math.floor((W-19)/2)+1,4)
elseif cs=="small" then center(5,string.format("%02d:%02d",h,m),colors.white,wpColor(5)) end
end
if S.patHash then
local left=lockUntil-os.clock()
local msg=lockMsg
if left>0 then msg="Try again in "..math.ceil(left).."s" elseif msg=="" then msg=tr("Draw your pattern") end
center(11,msg,colors.white,wpColor(11))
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
local d=os.day()%120
local base=(d<30 and 22) or (d<60 and 32) or (d<90 and 18) or 8
local wt=base.."C"
local wbg=T(colors.lightGray,colors.gray)
local wfg=T(colors.black,colors.white)
local pill1=" * "..wt.." "
local pill2=" "..(S.name and S.name~="" and S.name:sub(1,8) or "18 Pro").." "
local p1x=3
local p2x=W-#pill2-2
if S.lockWidgets~=false and p2x>p1x+#pill1 then
root.setBackgroundColor(wbg) root.setTextColor(colors.yellow)
root.setCursorPos(p1x,10) root.write(" * ")
root.setTextColor(wfg) root.write(wt.." ")
root.setCursorPos(p2x,10) root.write(pill2)
end
if #notes>0 then
local nb=T(colors.lightGray,colors.gray)
local nf=T(colors.black,colors.white)
for k=1,math.min(2,#notes) do
local ny=12+(k-1)*3
if ny+1<H-4 then
root.setBackgroundColor(nb) root.setTextColor(nf)
root.setCursorPos(2,ny) root.write((" "..notes[k][1]..string.rep(" ",W)):sub(1,W-2))
root.setTextColor(T(colors.gray,colors.lightGray))
root.setCursorPos(2,ny+1) root.write((" "..notes[k][2]..string.rep(" ",W)):sub(1,W-2))
end
end
end
root.setBackgroundColor(colors.gray) root.setTextColor(colors.white)
root.setCursorPos(2,H-2) root.write(" * ")
addHit(2,H-2,3,1,function() for _,a in ipairs(APPS) do if a[2]=="flashlight" then openApp(a) return end end end)
root.setBackgroundColor(colors.gray) root.setTextColor(colors.white)
root.setCursorPos(W-4,H-2) root.write(" O ")
addHit(W-4,H-2,3,1,function() for _,a in ipairs(APPS) do if a[2]=="camera" then openApp(a) return end end end)
center(H-2,tr("Swipe or Tap"),colors.white,wpColor(H-2))
local bw=math.min(10,math.max(8,math.floor(W/3)))
root.setBackgroundColor(wpColor(H)) root.setTextColor(colors.white)
root.setCursorPos(math.floor((W-bw)/2)+1,H) root.write(string.rep("=",bw))
addHit(1,2,W,H-2,function() state="home" end)
end
end
local function drawRecents()
root.setBackgroundColor(T(colors.lightGray,colors.black))
for y=2,H-1 do root.setCursorPos(1,y) root.write(string.rep(" ",W)) end
root.setTextColor(colors.cyan) root.setCursorPos(2,2) root.write("App Switcher")
root.setTextColor(colors.lightGray) root.setCursorPos(W-6,2) root.write(iosVer())
if #procs==0 then center(10,tr("No recent apps"),T(colors.gray,colors.lightGray),T(colors.lightGray,colors.black)) return end
for k=0,3 do
local p=procs[#procs-k]
if not p then break end
local y=3+k*4
if y+2<=H-3 then
root.setBackgroundColor(p.color) root.setTextColor(colors.white)
root.setCursorPos(2,y) root.write((" "..p.title..string.rep(" ",W)):sub(1,W-5))
root.setBackgroundColor(colors.red) root.setTextColor(colors.white)
root.setCursorPos(W-3,y) root.write(" x ")
root.setBackgroundColor(T(colors.white,colors.gray)) root.setTextColor(T(colors.black,colors.white))
root.setCursorPos(2,y+1) root.write(string.rep(" ",W-2))
root.setTextColor(T(colors.gray,colors.lightGray))
root.setCursorPos(3,y+1) root.write("Tap card to resume")
addHit(W-3,y,3,1,function() killProc(p) end)
addHit(2,y,W-5,2,function() for i,q in ipairs(procs) do if q==p then table.remove(procs,i) break end end procs[#procs+1]=p fg=p state="app" end)
end
end
root.setBackgroundColor(colors.gray) root.setTextColor(colors.white)
center(H-2,"[ Close All Apps ]",colors.white,colors.gray)
addHit(4,H-2,W-6,1,function() procs={} fg=nil end)
end
local function drawerList()
if drawerCat=="all" then return APPS end
local out={}
for _,a in ipairs(APPS) do
local isG=a[5]==true
if (drawerCat=="games" and isG) or (drawerCat=="apps" and not isG) then out[#out+1]=a end
end
return out
end
local function drawDrawer()
root.setBackgroundColor(T(colors.white,colors.black))
for y=2,H-1 do root.setCursorPos(1,y) root.write(string.rep(" ",W)) end
local list=drawerList()
root.setTextColor(colors.cyan) root.setCursorPos(2,2) root.write("App Library")
root.setTextColor(T(colors.gray,colors.lightGray)) root.setCursorPos(14,2) root.write("("..#list..")")
local tabs={{"All","all"},{"Apps","apps"},{"Arcade","games"}}
local tx=2
for _,tb in ipairs(tabs) do
local on=(drawerCat==tb[2])
local lbl=" "..tb[1].." "
root.setBackgroundColor(on and colors.blue or T(colors.lightGray,colors.gray))
root.setTextColor(on and colors.white or T(colors.black,colors.white))
root.setCursorPos(tx,3) root.write(lbl)
addHit(tx,3,#lbl,1,function() drawerCat=tb[2] drawerTop=0 end)
tx=tx+#lbl+1
end
local cols=S.drawerCols or 4
local cwid=(cols==4) and 6 or ((cols==3) and 8 or 12)
local coff=math.floor((cwid-6)/2)
local maxTop=math.max(0,math.floor((#list-1)/cols)-2)
drawerTop=math.max(0,math.min(maxTop,drawerTop))
for i,a in ipairs(list) do
local row=math.floor((i-1)/cols)-drawerTop
local cx,cy=1+((i-1)%cols)*cwid+coff,5+row*4
if cy>=5 and cy+2<=H-1 then
icon(cx,cy,a,T(colors.white,colors.black),T(colors.black,colors.white))
addHit(cx,cy,6,3,function() openApp(a) end)
end
end
root.setBackgroundColor(T(colors.lightGray,colors.gray)) root.setTextColor(colors.white)
root.setCursorPos(W-6,2) root.write(" ^ ") addHit(W-6,2,3,1,function() drawerTop=math.max(0,drawerTop-1) end)
root.setCursorPos(W-3,2) root.write(" v ") addHit(W-3,2,3,1,function() drawerTop=math.min(maxTop,drawerTop+1) end)
end
local function filteredApps()
local q=searchBuf:lower()
if q=="" then return APPS end
local out={}
for _,a in ipairs(APPS) do
if a[1]:lower():find(q,1,true) or a[2]:lower():find(q,1,true) then out[#out+1]=a end
end
return out
end
local function evalMath(s)
if not s:match("^[%d%+%-%*/%.%(%)%s]+$") then return nil end
if not s:match("%d") then return nil end
local fn=load and load("return ("..s..")","calc","t",{}) or loadstring and loadstring("return ("..s..")")
if not fn then return nil end
local ok,res=pcall(fn)
if ok and type(res)=="number" and res==res and res~=math.huge and res~=-math.huge then
return tostring(math.floor(res*10000+0.5)/10000)
end
end
local function drawSearch()
local bg,fgc,card=T(colors.white,colors.black),T(colors.black,colors.white),T(colors.lightGray,colors.gray)
root.setBackgroundColor(bg)
for y=2,H-1 do root.setCursorPos(1,y) root.write(string.rep(" ",W)) end
root.setTextColor(colors.cyan) root.setCursorPos(2,2) root.write("Search")
root.setBackgroundColor(card) root.setTextColor(fgc)
root.setCursorPos(W-7,2) root.write(" Cancel ")
addHit(W-7,2,8,1,function() searchBuf="" state="home" end)
root.setBackgroundColor(card) root.setTextColor(fgc)
root.setCursorPos(2,4) root.write((" > "..searchBuf.."_"..string.rep(" ",W)):sub(1,W-2))
local y0=6
local mres=evalMath(searchBuf)
if mres then
root.setBackgroundColor(colors.blue) root.setTextColor(colors.white)
root.setCursorPos(2,y0) root.write((" = "..mres..string.rep(" ",W)):sub(1,W-2))
y0=y0+2
end
local list=filteredApps()
for i=1,math.min(#list,H-y0-1) do
local a=list[i]
local y=y0+i-1
root.setBackgroundColor(a[3] or colors.gray) root.setTextColor(fgFor(a[3] or colors.gray))
root.setCursorPos(2,y) root.write(" "..(a[4] or a[1]:sub(1,2)):sub(1,2).." ")
root.setBackgroundColor(bg) root.setTextColor(fgc)
root.setCursorPos(7,y) root.write(a[1]:sub(1,W-8))
addHit(2,y,W-2,1,function() searchBuf="" openApp(a) end)
end
if #list==0 and not mres then center(8,"No apps found",T(colors.gray,colors.lightGray),bg) end
end
local function drawShade()
root.setBackgroundColor(T(colors.gray,colors.black)) root.setTextColor(T(colors.black,colors.white))
for y=2,H-1 do root.setCursorPos(1,y) root.write(string.rep(" ",W)) end
local function sv(k,v) S[k]=v saveS() applyAll() end
local function openFile(f)
return function()
shade=false
for _,x in ipairs(APPS) do if x[2]==f then openApp(x) return end end
if f=="novaosai" then openApp({"NovaOS AI",colors.purple,"AI"}) end
end
end
-- iOS 28 Control Center / Notifications Segmented Header
root.setBackgroundColor(shadeTab=="ctrl" and colors.blue or T(colors.lightGray,colors.gray))
root.setTextColor(shadeTab=="ctrl" and colors.white or T(colors.black,colors.white))
root.setCursorPos(2,2) root.write(" Controls ")
addHit(2,2,10,1,function() shadeTab="ctrl" end)
local nlbl=" Notifs("..#notes..") "
root.setBackgroundColor(shadeTab=="notif" and colors.blue or T(colors.lightGray,colors.gray))
root.setTextColor(shadeTab=="notif" and colors.white or T(colors.black,colors.white))
root.setCursorPos(13,2) root.write(nlbl)
addHit(13,2,#nlbl,1,function() shadeTab="notif" unread=false end)
local vb=" "..iosVer():gsub(" ","").." "
if 13+#nlbl<W-#vb then
root.setBackgroundColor(colors.cyan) root.setTextColor(colors.black)
root.setCursorPos(W-#vb+1,2) root.write(vb)
end
if shadeTab=="notif" then
if #notes==0 then
center(9,"No Notifications",T(colors.gray,colors.lightGray),T(colors.gray,colors.black))
else
for k=1,math.min(4,#notes) do
local ny=4+(k-1)*3
if ny+1<H-2 then
root.setBackgroundColor(T(colors.white,colors.gray)) root.setTextColor(T(colors.black,colors.white))
root.setCursorPos(2,ny) root.write((" "..tostring(notes[k][1])..string.rep(" ",W)):sub(1,W-5))
root.setBackgroundColor(colors.red) root.setTextColor(colors.white)
root.setCursorPos(W-3,ny) root.write(" x ")
addHit(W-3,ny,3,1,function() table.remove(notes,k) end)
root.setBackgroundColor(T(colors.white,colors.gray)) root.setTextColor(T(colors.gray,colors.lightGray))
root.setCursorPos(2,ny+1) root.write((" "..tostring(notes[k][2])..string.rep(" ",W)):sub(1,W-2))
end
end
end
root.setBackgroundColor(T(colors.gray,colors.black))
center(H-1,"[ Clear all ]",T(colors.black,colors.white),T(colors.lightGray,colors.gray))
addHit(5,H-1,W-8,1,function() notes={} unread=false end)
return
end
local on=netOpen()
local mode=S.mode or "Normal"
local catalog={
wifi={"Wi-Fi",on and "On" or "Off",on,function() if on then closeModems() else openModems() end dirty=true end},
sound={"Sound",S.mute and "Mute" or "On",not S.mute,function() sv("mute",not S.mute) end},
dark={"Dark",dark and "On" or "Off",dark,function() sv("dark",not dark) end},
night={"Night",S.night and "On" or "Off",S.night,function() sv("night",not S.night) end},
dnd={"Focus",S.dnd and "On" or "Off",S.dnd,function() sv("dnd",not S.dnd) end},
lock={"Lock","",false,function() shade=false state="lock" patSeq={} patUsed={} end},
aod={"AlwaysOn",S.aod~=false and "On" or "Off",S.aod~=false,function() sv("aod",S.aod==false) end},
mode={"Mode",mode,mode~="Normal",function() local k=1 for n,v in ipairs(MODE_ORDER) do if v==mode then k=n end end setMode(MODE_ORDER[k%#MODE_ORDER+1]) end},
apps={"Apps","",false,function() shade=false state="drawer" end},
settings={"Settings","",false,openFile("settings")},
messages={"Msgs","",false,openFile("messages")},
gallery={"Photos","",false,openFile("gallery")},
files={"Files","",false,openFile("files")},
music={"Music","",false,openFile("music")},
clock={"Clock","",false,openFile("clock")},
contacts={"Contacts","",false,openFile("contacts")},
calendar={"Calendar","",false,openFile("calendar")},
browser={"Browser","",false,openFile("browser")},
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
local L={0x0A84FF,0x30D158,0x8944AB,0xFF9F0A,0xFF453A,0x5AC8FA,0xFF375F,0xFFD60A,0x34C759,0xBF5AF2}
local i=0 for k,v in ipairs(L) do if v==(S.accent or 0x0A84FF) then i=k end end
sv("accent",L[i%#L+1]) end},
focus={"Focus",(S.dnd and S.mute) and "On" or "Off",(S.dnd and S.mute),function()
local v=not (S.dnd and S.mute) S.dnd=v S.mute=v saveS() applyAll() end},
}
local order=S.shadeTiles
if type(order)~="table" or #order==0 then
order={"wifi","sound","dark","aod","dnd","lock","apps","settings"}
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
local startY=4
for i,tl in ipairs(tiles) do
if i>maxTiles then break end
local col=(i-1)%cols
local row=math.floor((i-1)/cols)
local x=2+col*tw
local y=startY+row*(th+1)
if y+th-1<=H-5 then
local a=tl[3]
root.setBackgroundColor(a and colors.blue or T(colors.white,colors.gray))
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
root.setBackgroundColor(T(colors.gray,colors.black)) root.setTextColor(T(colors.black,colors.white))
root.setCursorPos(2,by) root.write(tr("Brightness"))
local sx,sl=2,W-3
root.setBackgroundColor(colors.gray) root.setCursorPos(sx,by+1) root.write(string.rep(" ",sl))
local pos=math.floor(((S.bright or 1)-0.4)/0.6*(sl-1))
root.setBackgroundColor(colors.white) root.setCursorPos(sx,by+1) root.write(string.rep(" ",math.max(1,pos+1)))
addHit(sx,by+1,sl,1,function(cx) local v=0.4+(cx-sx)/(sl-1)*0.6 sv("bright",math.max(0.4,math.min(1,math.floor(v*10+0.5)/10))) end)
by=by+3
end
local qx=2
local quickRow={{"Torch","flashlight"},{"Calc","calc"},{"Cam","camera"},{"Set","settings"}}
for _,qr in ipairs(quickRow) do
if qx+#qr[1]+2<W then
root.setBackgroundColor(T(colors.lightGray,colors.gray)) root.setTextColor(T(colors.black,colors.white))
root.setCursorPos(qx,H-1) root.write(" "..qr[1].." ")
addHit(qx,H-1,#qr[1]+2,1,openFile(qr[2]))
qx=qx+#qr[1]+3
end
end
end
local function redraw()
root.setVisible(false)
hits={}
for _,p in ipairs(procs) do p.real.setVisible(false) end
if state=="app" and fg and not shade then
fg.real.setVisible(true) fg.real.redraw()
elseif state=="aod" then drawAOD()
elseif state=="lock" then drawLock()
elseif state=="recents" then drawRecents()
elseif state=="drawer" then drawDrawer()
elseif state=="search" then drawSearch()
else drawHome() end
if shade then hits={} drawShade() end
if state~="aod" or shade then statusBar() drawIslandPopup() end
if (state~="lock" and state~="aod") or shade then navBar() end
root.setVisible(true)
end
local function onClick(btn,x,y)
if islandOpen then
local h=hit(x,y)
if h then h[5](x) else islandOpen=false end
dirty=true return
end
if y==1 then
if islandBox and x>=islandBox[1] and x<=islandBox[2] then
islandOpen=not islandOpen shade=false dirty=true return
end
if state~="lock" or shade then
shade=not shade
if shade then shadeTab=(x<=math.floor(W/2)) and "notif" or "ctrl" if shadeTab=="notif" then unread=false end end
dirty=true
end
return
end
if y==H and (state~="lock" or shade) then
shade=false
if x<=math.floor(W/3) and not ((state=="lock" or state=="home") and not shade) then state="recents"
elseif x<=math.floor(W*2/3) then state="home"
elseif not ((state=="lock" or state=="home") and not shade) then
if state=="app" and fg then killProc(fg) state="home" elseif state=="recents" or state=="drawer" or state=="search" then state="home" end
else
state="home"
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
if state=="app" and fg and not shade and not islandOpen then resume(fg,{"mouse_drag",ev[2],ev[3],ev[4]-1})
elseif state=="lock" and S.patHash and not shade then
patDragged=true patAdd(patNodeAt(ev[3],ev[4])) dirty=true
elseif state=="lock" and not S.patHash and not S.pin and not S.password and dragStart and dragStart[2]>=H-3 and ev[4]<=dragStart[2]-3 then
state="home" dragStart=nil dirty=true
elseif state=="home" and dragStart and dragStart[2]>=H-5 and ev[4]<=dragStart[2]-4 then state="drawer" dragStart=nil dirty=true
elseif state=="home" and dragStart and ev[3]<=dragStart[1]-4 then homePage=homePage+1 dragStart=nil dirty=true
elseif state=="home" and dragStart and ev[3]>=dragStart[1]+4 then homePage=math.max(1,homePage-1) dragStart=nil dirty=true end
elseif n=="mouse_up" then
if state=="app" and fg and not shade and not islandOpen then resume(fg,{"mouse_up",ev[2],ev[3],ev[4]-1})
elseif state=="lock" and S.patHash and patDragged and #patSeq>0 then patDragged=false patFail() dirty=true end
elseif n=="mouse_scroll" then
if state=="drawer" then drawerTop=math.max(0,drawerTop+ev[2]) dirty=true
elseif state=="app" and fg and not shade and not islandOpen then resume(fg,{"mouse_scroll",ev[2],ev[3],ev[4]-1}) end
elseif n=="key" or n=="char" or n=="key_up" or n=="paste" then
if state=="app" and fg and not shade and not islandOpen then resume(fg,ev)
elseif state=="search" then
if n=="char" then searchBuf=searchBuf..ev[2] dirty=true
elseif n=="key" and ev[2]==keys.backspace then searchBuf=searchBuf:sub(1,-2) dirty=true
elseif n=="key" and ev[2]==keys.enter then local l=filteredApps() if l[1] then searchBuf="" openApp(l[1]) end dirty=true
elseif n=="key" and ev[2]==keys.escape then searchBuf="" state="home" dirty=true end
elseif state=="lock" and S.pin and n=="char" and ev[2]:match("%d") then
pinBuf=pinBuf..ev[2]
if #pinBuf>=#tostring(S.pin) then if pinBuf==tostring(S.pin) then state="home" end pinBuf="" end
dirty=true
elseif n=="key" and ev[2]==keys.enter and state=="lock" and not S.pin and not S.password and not S.patHash then state="home" dirty=true end
elseif n=="terminate" then
if state=="app" and fg then killProc(fg) state="home" dirty=true else running=false end
elseif n=="timer" and ev[2]==clockTimer then
clockTimer=os.startTimer(1)
if S.aod~=false and state=="lock" and not shade and os.clock()-lastAct>12 then state="aod" dirty=true end
if S.autolock and S.autolock>0 and state~="lock" and state~="aod" and os.clock()-lastAct>S.autolock*60 then state=(S.aod~=false) and "aod" or "lock" shade=false islandOpen=false pinBuf="" patSeq={} patUsed={} dirty=true end
if S.bedtime then
local h=timeParts()
local night=(h>=22 or h<7)
if night and S.mode~="Sleep" then setMode("Sleep") S.routineOn=true saveS()
elseif (not night) and S.mode=="Sleep" and S.routineOn then S.routineOn=nil setMode("Normal") end
end
if state~="app" or shade or islandOpen then dirty=true else statusBar() end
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
local function drawApple(x,y,fgc)
local pix={
".....##.....",
"....####....",
"..########..",
".##########.",
"..########..",
"....####....",
".....##.....",
"............"
}
local function hx(c) local i=0 while 2^i<c do i=i+1 end return string.format("%x",i) end
local hf,hb=hx(fgc),hx(colors.black)
for cy=1,2 do
local t,f,b={},{},{}
for cx=1,6 do
local sp,any={},false
for r=1,3 do for c=1,2 do
local v=pix[(cy-1)*3+r]:sub((cx-1)*2+c,(cx-1)*2+c)=="#"
sp[#sp+1]=v if v then any=true end
end end
if not any then t[cx]=" " f[cx]=hb b[cx]=hb
else
local bits=0
for i=1,5 do if sp[i] then bits=bits+2^(i-1) end end
if sp[6] then t[cx]=string.char(159-bits) f[cx]=hb b[cx]=hf
else t[cx]=string.char(128+bits) f[cx]=hf b[cx]=hb end
end
end
root.setCursorPos(x,y+cy-1) root.blit(table.concat(t),table.concat(f),table.concat(b))
end
end
local function bootAnim()
local function clr() root.setBackgroundColor(colors.black) root.clear() end
local function ctr(y,t,c) root.setBackgroundColor(colors.black) root.setTextColor(c) root.setCursorPos(math.floor((W-#t)/2)+1,y) root.write(t) end
clr()
local ax=math.floor((W-6)/2)+1
local ay=math.max(3,math.floor(H/2)-4)
for _,c in ipairs({colors.gray,colors.lightGray,colors.white}) do
drawApple(ax,ay,c)
ctr(ay+4,"NovaPhone",c)
ctr(ay+5,iosVer(),colors.cyan)
sleep(0.18)
end
sleep(0.25)
local bw=math.max(8,W-8)
local bx=math.floor((W-bw)/2)+1
for i=1,12 do
root.setBackgroundColor(colors.gray) root.setCursorPos(bx,H-3) root.write(string.rep(" ",bw))
root.setBackgroundColor(colors.white) root.setCursorPos(bx,H-3) root.write(string.rep(" ",math.max(1,math.floor(bw*i/12))))
sleep(0.06)
end
sleep(0.15)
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
_G.phone_notify=nil _G.phone_home=nil _G.phone_rescan=nil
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
-- ===== page engine (shared by desktop Edge and phone Internet) =====
local UTFMAP={[8217]="'",[8216]="'",[8220]='"',[8221]='"',[8211]="-",[8212]="-",[8230]="...",[8226]="*",
  [169]="(c)",[174]="(r)",[8482]="TM",[160]=" ",[171]="<<",[187]=">>",[183]=".",[215]="x",[8203]="",
  [8206]="",[8207]="",[65279]="",[8250]=">",[8249]="<",[8364]="EUR",[163]="GBP",[176]="deg",
  [8594]="->",[8592]="<-",[9658]=">",[8722]="-",[8201]=" ",[8202]=" ",[8239]=" "}
local ENT={amp="&",lt="<",gt=">",quot='"',apos="'",nbsp=" ",copy="(c)",reg="(r)",hellip="...",mdash="-",
  ndash="-",lsquo="'",rsquo="'",ldquo='"',rdquo='"',bull="*",laquo="<<",raquo=">>",trade="TM",
  middot=".",times="x",euro="EUR"}
local function cpChar(n)
  if not n then return "?" end
  local r=UTFMAP[n]
  if r then return r end
  if n<128 then return string.char(n) end
  return "?"
end
local function utf8clean(s)
  s=s:gsub("[\194-\244][\128-\191]*",function(seq)
    local b1=seq:byte(1)
    local n
    if b1<224 and #seq>=2 then n=(b1-192)*64+(seq:byte(2)-128)
    elseif b1<240 and #seq>=3 then n=(b1-224)*4096+(seq:byte(2)-128)*64+(seq:byte(3)-128)
    elseif #seq>=4 then n=(b1-240)*262144+(seq:byte(2)-128)*4096+(seq:byte(3)-128)*64+(seq:byte(4)-128) end
    return cpChar(n)
  end)
  s=s:gsub("[\128-\255]","?")
  return s
end
local function decodeEnt(s)
  s=s:gsub("&#[xX](%x+);",function(h) return cpChar(tonumber(h,16)) end)
  s=s:gsub("&#(%d+);",function(d) return cpChar(tonumber(d)) end)
  s=s:gsub("&(%a+);",function(n) return ENT[n] or ENT[n:lower()] end)
  return s
end
local function urlenc(s) return (tostring(s):gsub("[^%w%-%._~]",function(c) return string.format("%%%02X",c:byte()) end)) end
local function ci(t) return (t:gsub("%a",function(c) return "["..c:lower()..c:upper().."]" end)) end

local function resolve(h,base)
  h=h:match("^%s*(.-)%s*$")
  h=h:gsub("&amp;","&")
  if h=="" or h:sub(1,1)=="#" or h:match("^[jJ]avascript:") or h:match("^mailto:") or h:match("^tel:") then return nil end
  if h:match("^%a[%w+.-]*://") then return h end
  local scheme,host,path=base:match("^(%a+://)([^/]+)(.*)$")
  if not scheme then return nil end
  if h:sub(1,2)=="//" then return scheme:sub(1,-3)..h end
  if h:sub(1,1)=="/" then return scheme..host..h end
  if h:sub(1,1)=="?" then return scheme..host..((path or ""):gsub("[?#].*$",""))..h end
  path=(path or ""):gsub("[?#].*$","")
  local dir=path:match("^(.*/)") or "/"
  return scheme..host..dir..h
end
local function unwrapDDG(u)
  local enc=u:match("duckduckgo%.com/l/%?.-uddg=([^&]+)")
  if enc then return (enc:gsub("%%(%x%x)",function(x) return string.char(tonumber(x,16)) end)) end
  return u
end
local function normalize(u)
  u=(u or ""):match("^%s*(.-)%s*$")
  if u=="" then return nil end
  if u:match("^about:") then return u end
  if u:match("^%a[%w+.-]*://") then return u end
  if not u:find(" ",1,true) and u:find(".",1,true) then return "https://"..u end
  return "https://lite.duckduckgo.com/lite/?q="..urlenc(u)
end

-- download a page: body or nil,error
local function fetch(u)
  if not http then return nil,"The HTTP API is disabled on this computer" end
  local hdr={["User-Agent"]="Mozilla/5.0 (compatible; NovaOS Edge; CC:Tweaked)",["Accept"]="text/html,*/*;q=0.8"}
  local ok,h,err,eh=pcall(http.get,{url=u,headers=hdr,binary=true})
  if not ok then ok,h,err,eh=pcall(http.get,u,hdr) end
  if not ok then return nil,tostring(h) end
  if not h then
    local code
    if eh and eh.getResponseCode then code=eh.getResponseCode() end
    if eh and eh.close then pcall(eh.close) end
    if code then return nil,"The server answered with HTTP error "..tostring(code) end
    return nil,tostring(err or "Could not connect")
  end
  local body=h.readAll() h.close()
  return body or ""
end

local HOME_HTML=[[<h1>Edge</h1>
<p>Type an address or some words in the address bar to browse or search.</p>
<h2>Quick links</h2>
<ul>
<li><a href="https://lite.duckduckgo.com/lite/">DuckDuckGo - search the web</a></li>
<li><a href="https://en.wikipedia.org/wiki/Main_Page">Wikipedia</a></li>
<li><a href="https://github.com/Moaz1kingXG/webos">NovaOS on GitHub</a></li>
<li><a href="https://example.com">example.com</a></li>
</ul>
<p>Links are blue - just click or tap them. Arabic and other non-English letters appear as ? because ComputerCraft cannot draw them.</p>]]

local function errHtml(msg)
  msg=tostring(msg):gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
  return "<h2>Cannot open this page</h2><p>"..msg.."</p><p>Check the address, and that HTTP is enabled and the site is allowed on this computer.</p>"
end

-- html -> lines of {text,fg,bg,linkIndex}
local function buildPage(html,base,width)
  local lines,links={},{}
  local title=html:match("<"..ci("title").."[^>]*>%s*(.-)%s*</"..ci("title")..">")
  if title then
    title=decodeEnt(utf8clean(title))
    title=title:gsub("%s+"," ")
  end
  if #html>250000 then html=html:sub(1,250000) end
  html=utf8clean(html)
  local plain=not html:find("<%a")
  html=html:gsub("<!%-%-.-%-%->","")
  for _,t in ipairs({"script","style","head","noscript","svg","template","iframe","select"}) do
    local c=ci(t)
    html=html:gsub("<"..c.."%f[%A][^>]*>.-</"..c..">","")
  end

  local cur,curLen={},0
  local inHead,link,pre,cellN=false,nil,plain,0
  local function flush()
    if #cur>0 then
      if cur[1][3]==colors.lightGray and curLen<width then
        cur[#cur+1]={string.rep(" ",width-curLen),colors.black,colors.lightGray,nil}
      end
      lines[#lines+1]=cur
    end
    cur,curLen={},0
  end
  local function blank()
    flush()
    local last=lines[#lines]
    if last and #last>0 then lines[#lines+1]={} end
  end
  local function style()
    local fg,bg=colors.black,colors.white
    if inHead then bg=colors.lightGray end
    if link then fg=colors.blue end
    return fg,bg
  end
  local function put(text,fg,bg,lk)
    while #text>width do
      if curLen>0 then flush() end
      cur[#cur+1]={text:sub(1,width),fg,bg,lk} curLen=width flush()
      text=text:sub(width+1)
    end
    if curLen>0 and curLen+1+#text>width then flush() end
    if curLen>0 then
      local pv=cur[#cur]
      cur[#cur+1]={" ",fg,bg,(pv and pv[4]==lk) and lk or nil}
      curLen=curLen+1
    end
    cur[#cur+1]={text,fg,bg,lk} curLen=curLen+#text
  end
  local function addText(s)
    if s=="" then return end
    if pre then
      local first=true
      for part in (s.."\n"):gmatch("([^\n]*)\n") do
        if not first then flush() end
        first=false
        part=part:gsub("\r",""):gsub("\t","  ")
        if #part>0 then
          part=part:sub(1,width)
          cur[#cur+1]={part,colors.gray,colors.white,nil} curLen=curLen+#part
        end
      end
      return
    end
    local fg,bg=style()
    for w in s:gmatch("%S+") do put(w,fg,bg,link) end
  end
  local function tagHandler(tag)
    local closing=tag:sub(1,1)=="/"
    local name=tag:match("^/?%s*(%a[%w]*)")
    if not name then return end
    name=name:lower()
    if name=="br" then flush()
    elseif name=="p" or name=="ul" or name=="ol" or name=="table" or name=="blockquote" or name=="dl" or name=="form" or name=="figure" then blank()
    elseif name=="div" or name=="section" or name=="article" or name=="main" or name=="aside" or name=="header" or name=="footer"
      or name=="nav" or name=="center" or name=="dd" or name=="dt" or name=="fieldset" then flush()
    elseif name=="tr" then flush() cellN=0
    elseif name=="td" or name=="th" then
      if not closing then
        cellN=cellN+1
        if cellN>1 then addText(" | ") end
      end
    elseif name=="li" then
      flush()
      if not closing then addText("* ") end
    elseif name:match("^h%d$") then
      blank() inHead=not closing
    elseif name=="a" then
      if closing then link=nil
      else
        local href=tag:match('[hH][rR][eE][fF]%s*=%s*"([^"]*)"') or tag:match("[hH][rR][eE][fF]%s*=%s*'([^']*)'")
          or tag:match("[hH][rR][eE][fF]%s*=%s*([^%s>]+)")
        local u=href and resolve(href,base)
        if u then u=unwrapDDG(u) links[#links+1]=u link=#links else link=nil end
      end
    elseif name=="img" then
      local alt=tag:match('[aA][lL][tT]%s*=%s*"([^"]*)"')
      if alt and alt~="" then addText("["..decodeEnt(alt).."]") end
    elseif name=="hr" then
      blank()
      lines[#lines+1]={{string.rep("-",width),colors.gray,colors.white,nil}}
    elseif name=="pre" then
      flush() pre=not closing
      if closing then blank() end
    end
  end

  if plain then
    addText(decodeEnt(html))
  else
    local pos,n,len=1,0,#html
    while pos<=len do
      local s=html:find("<",pos,true)
      if not s then addText(decodeEnt(html:sub(pos))) break end
      if s>pos then addText(decodeEnt(html:sub(pos,s-1))) end
      local te=html:find(">",s,true)
      if not te then break end
      tagHandler(html:sub(s+1,te-1))
      pos=te+1
      n=n+1
      if n%120==0 then sleep(0) end
    end
  end
  flush()
  while #lines>0 and #lines[#lines]==0 do table.remove(lines) end
  while #lines>0 and #lines[1]==0 do table.remove(lines,1) end
  if #lines==0 then lines[1]={{"(Nothing to show on this page)",colors.gray,colors.white,nil}} end
  return lines,links,title
end

local function drawScroll(x,y0,rows,top,total)
  local th=math.max(1,math.floor(rows*rows/math.max(total,1)))
  local range=math.max(1,total-rows)
  local tp=math.floor((top-1)/range*(rows-th)+0.5)
  for i=0,rows-1 do
    term.setCursorPos(x,y0+i)
    term.setBackgroundColor((total>rows and i>=tp and i<tp+th) and colors.gray or colors.lightGray)
    term.write(" ")
  end
end

local function drawLines(lines,top,y0,rows)
  for i=0,rows-1 do
    local ln=lines[top+i]
    if ln then
      local x=1
      for _,sg in ipairs(ln) do
        term.setCursorPos(x,y0+i) term.setBackgroundColor(sg[3]) term.setTextColor(sg[2]) term.write(sg[1])
        x=x+#sg[1]
      end
    end
  end
end

local function linkAt(lines,links,row,x)
  local ln=lines[row]
  if not ln then return nil end
  local cx=1
  for _,sg in ipairs(ln) do
    if x>=cx and x<cx+#sg[1] then return sg[4] and links[sg[4]] or nil end
    cx=cx+#sg[1]
  end
  return nil
end
-- ===== end of page engine =====

local HOME="about:home"
local url,title,lines,links,top,hist,status=nil,nil,{},{},1,{},"Ready"
local raw,rawBase,layW=nil,nil,0
local btns={}
local draw

local function ask(msg)
  term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
  term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
  return read()
end

local function layout()
  if not raw then return end
  layW=W
  lines,links,title=buildPage(raw,rawBase,math.max(10,W-1))
end

local function go(u,nohist)
  u=normalize(u)
  if not u then return end
  if not nohist and url and url~=u then hist[#hist+1]=url end
  url=u top=1 title=nil
  status="Loading..." draw()
  local failed=false
  if u==HOME then
    raw=HOME_HTML rawBase="https://home.local/"
  else
    local body,err=fetch(u)
    if not body then raw=errHtml(err) rawBase=u failed=true
    else raw=body rawBase=u end
  end
  layout()
  status=failed and "Failed" or (#links.." links")
end

local function back() if #hist>0 then go(table.remove(hist),true) end end

function draw()
  local nW,nH=term.getSize()
  if nW~=W or nH~=H then W,H=nW,nH end
  if layW~=W then layout() end
  btns={}
  term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
  -- top bar
  term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
  term.setCursorPos(1,1) term.clearLine()
  term.setCursorPos(2,1) term.write(tostring(title or url or "Internet"):sub(1,math.max(1,W-9)))
  btns[#btns+1]={1,1,W-8,function() local u=ask("URL or search:") if u and u~="" then go(u) end end}
  term.setCursorPos(W-6,1) term.write(" < ") btns[#btns+1]={W-6,1,3,back}
  term.setCursorPos(W-3,1) term.write(" R ") btns[#btns+1]={W-3,1,3,function() if url then go(url,true) end end}
  -- page
  local rows=H-2
  local maxTop=math.max(1,#lines-rows+1)
  if top>maxTop then top=maxTop end
  if top<1 then top=1 end
  term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
  drawLines(lines,top,2,rows)
  drawScroll(W,2,rows,top,#lines)
  -- bottom bar
  term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
  term.setCursorPos(1,H) term.clearLine() term.write(" "..status:sub(1,math.max(1,W-14)))
  term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
  term.setCursorPos(W-11,H) term.write(" H ") btns[#btns+1]={W-11,H,3,function() go(HOME) end}
  term.setCursorPos(W-7,H) term.write(" ^ ") btns[#btns+1]={W-7,H,3,function() top=math.max(1,top-(H-4)) end}
  term.setCursorPos(W-3,H) term.write(" v ") btns[#btns+1]={W-3,H,3,function() top=top+(H-4) end}
end

go(args[1] or HOME,true)
while true do
  draw()
  local e,a,x,y=os.pullEvent()
  if e=="mouse_click" then
    local done=false
    for i=#btns,1,-1 do
      local bt=btns[i]
      if y==bt[2] and x>=bt[1] and x<bt[1]+bt[3] then bt[4]() done=true break end
    end
    if not done and y>=2 and y<=H-1 then
      if x==W then
        top=math.max(1,math.floor((y-2)/math.max(1,H-2)*#lines)+1)
      else
        local u=linkAt(lines,links,top+y-2,x)
        if u then go(u) end
      end
    end
  elseif e=="mouse_scroll" then top=math.max(1,top+a*2)
  elseif e=="term_resize" then W,H=term.getSize() end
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
local sw={run=false,t0=0,acc=0,laps={}}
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
local function button(x,y,label,fn,bg,fg)
term.setBackgroundColor(bg or colors.gray) term.setTextColor(fg or colors.white)
term.setCursorPos(x,y) term.write(" "..label.." ") btns[#btns+1]={x,y,#label+2,fn}
return x+#label+3
end
local function swT() return sw.acc+(sw.run and os.clock()-sw.t0 or 0) end
local function tmL() return math.max(0,tm.len-(tm.acc+(tm.run and os.clock()-tm.t0 or 0))) end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
local x=1
x=button(x,1,"Clock",function() tab=1 end,tab==1 and colors.orange or colors.gray,tab==1 and colors.black or colors.white)
x=button(x,1,"Stopw",function() tab=2 end,tab==2 and colors.orange or colors.gray,tab==2 and colors.black or colors.white)
button(x,1,"Timer",function() tab=3 end,tab==3 and colors.orange or colors.gray,tab==3 and colors.black or colors.white)
term.setBackgroundColor(colors.black)
if tab==1 then
local ok,t=pcall(os.time,"local") if not ok then t=os.time() end
local h=math.floor(t) local m=math.floor((t-h)*60)
big(string.format("%02d:%02d",h,m),math.floor((W-19)/2)+1,5,colors.orange)
term.setTextColor(colors.lightGray) local d=select(2,pcall(os.date,"%A %d/%m/%Y"))
if type(d)=="string" then term.setBackgroundColor(colors.black) term.setCursorPos(math.floor((W-#d)/2)+1,12) term.write(d) end
elseif tab==2 then
local s=swT()
local str=string.format("%02d:%02d.%d",math.floor(s/60),math.floor(s%60),math.floor((s*10)%10))
term.setTextColor(colors.white) term.setCursorPos(math.floor((W-#str)/2)+1,4) term.write(str)
local bx=2
bx=button(bx,6,sw.run and "Stop" or "Start",function() if sw.run then sw.acc=swT() sw.run=false else sw.t0=os.clock() sw.run=true end end,sw.run and colors.red or colors.green)
bx=button(bx,6,"Lap",function() table.insert(sw.laps,1,str) if #sw.laps>6 then table.remove(sw.laps) end end,colors.orange,colors.black)
button(bx,6,"Reset",function() sw={run=false,t0=0,acc=0,laps={}} end)
for i,lp in ipairs(sw.laps) do
if 8+i<=H then
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,8+i) term.write(string.format("Lap %d",#sw.laps-i+1))
term.setTextColor(colors.white)
term.setCursorPos(W-#lp-1,8+i) term.write(lp)
end
end
else
local l=tmL()
local str=string.format("%02d:%02d",math.floor(l/60),math.floor(l%60))
term.setTextColor(l==0 and colors.red or colors.orange)
term.setCursorPos(math.floor((W-#str)/2)+1,4) term.write(str)
local bx=2
bx=button(bx,6,tm.run and "Pause" or "Start",function() if tm.run then tm.acc=tm.acc+(os.clock()-tm.t0) tm.run=false else tm.t0=os.clock() tm.run=true end end,tm.run and colors.red or colors.green)
bx=button(bx,6,"+1m",function() tm.len=tm.len+60 end,colors.gray)
button(bx,6,"-1m",function() tm.len=math.max(60,tm.len-60) end,colors.gray)
local px=2
for _,p in ipairs({{1,"1m"},{3,"3m"},{5,"5m"},{10,"10m"}}) do
px=button(px,8,p[2],function() tm={len=p[1]*60,run=false,t0=0,acc=0} end,colors.gray)
end
button(2,10,"Reset",function() tm={len=300,run=false,t0=0,acc=0} end,colors.gray)
end
end
local tmr=os.startTimer(0.2)
while true do
draw()
local e,a,b,c=os.pullEvent()
if e=="timer" and a==tmr then tmr=os.startTimer(0.2)
elseif e=="mouse_click" then
for _,bt in ipairs(btns) do
if c==bt[2] and b>=bt[1] and b<bt[1]+bt[3] then bt[4]() break end
end
end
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
local ACCTF,ACCTS="/.webos_account","/.webos_accounts"
local function loadTbl(p)
  if fs.exists(p) then
    local f=fs.open(p,"r")
    if f then local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then return o end end
  end
  return {}
end
local function saveTbl(p,t)
  local f=fs.open(p,"w") if f then f.write(textutils.serialize(t)) f.close() end
end
local acct=loadTbl(ACCTF)
local function saveAcct(a) saveTbl(ACCTF,a) end
local function isSignedIn() return type(acct)=="table" and acct.signedIn==true and type(acct.name)=="string" and acct.name~="" end
local function hashPw(u,p)
  local s=tostring(u):lower()..":"..tostring(p)
  local h1,h2=5381,52711
  for i=1,#s do local c=s:byte(i) h1=(h1*33+c)%4294967296 h2=(h2*131+c+h1)%4294967296 end
  return string.format("%08x%08x",h1,h2)
end
local function getSyncTopic()
  local c=loadTbl("/.webos_store_cfg")
  if type(c.topic)=="string" and c.topic~="" then return c.topic end
  if type(c.user)=="string" and c.user~="" and type(c.repo)=="string" and c.repo~="" then
    return "webos-"..c.user:lower():gsub("[^%w_]","_").."-"..c.repo:lower():gsub("[^%w_]","_")
  end
  return nil
end
local function syncMsgAccts()
  local db=loadTbl(ACCTS)
  local tp=getSyncTopic()
  if tp and http then
    local ok,h=pcall(http.get,"https://ntfy.sh/"..tp.."/json?poll=1&since=all",{["User-Agent"]="WebOS-Msg"})
    if ok and h then
      local b=h.readAll() or "" h.close()
      for line in b:gmatch('WOSACC|[^"\\]+') do
        local f={}
        for part in (line:sub(8).."|"):gmatch("([^|]*)|") do f[#f+1]=part end
        local k,nm,pw=f[1],f[2],f[3]
        if k and k~="" and nm and nm~="" and pw and pw~="" and not db[k] then db[k]={name=nm,pw=pw} end
      end
      saveTbl(ACCTS,db)
    end
  end
  return db
end
local function pushMsgAcct(k,rec)
  local tp=getSyncTopic()
  if tp and http then
    pcall(http.post,"https://ntfy.sh/"..tp,"WOSACC|"..k.."|"..rec.name:gsub("|","/").."|"..rec.pw,{["Title"]="WebOS account"})
  end
end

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
local function ask(msg,mask)
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write(msg.." ")
return read(mask)
end
local function phoneSignUp()
  local nm=ask("New username:")
  if not nm or not nm:match("%S") then return end
  nm=nm:match("^%s*(.-)%s*$"):gsub("|","")
  if nm:find("%s") then ask("No spaces! Enter:") return end
  local pw=ask("Password:","*")
  if not pw or pw=="" then return end
  local db=syncMsgAccts()
  local k=nm:lower()
  if db[k] then ask("Exists! Use Sign in:") return end
  local rec={name=nm,pw=hashPw(k,pw)}
  db[k]=rec saveTbl(ACCTS,db)
  pushMsgAcct(k,rec)
  acct={signedIn=true,name=nm} saveAcct(acct)
end
local function phoneSignIn()
  local nm=ask("Username:")
  if not nm or not nm:match("%S") then return end
  nm=nm:match("^%s*(.-)%s*$")
  local pw=ask("Password:","*")
  if not pw or pw=="" then return end
  local k=nm:lower()
  local db=loadTbl(ACCTS)
  if not db[k] then db=syncMsgAccts() end
  local rec=db[k]
  if not rec then ask("Not found! Use Sign up:") return end
  if hashPw(k,pw)~=rec.pw then ask("Wrong password! Enter:") return end
  acct={signedIn=true,name=rec.name} saveAcct(acct)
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
if isSignedIn() then term.setCursorPos(W-9,1) term.write(" Out ") btns[#btns+1]={W-9,1,5,function() acct={} saveAcct(acct) end} end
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
if not isSignedIn() then
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.red)
term.setCursorPos(1,H) term.clearLine() term.write(" To write, sign in account")
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(W-13,H) term.write(" In ")
btns[#btns+1]={W-13,H,4,function() phoneSignIn() end}
term.setBackgroundColor(colors.green) term.setTextColor(colors.white)
term.setCursorPos(W-8,H) term.write(" Up ")
btns[#btns+1]={W-8,H,4,function() phoneSignUp() end}
else
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
term.setCursorPos(1,H) term.clearLine() term.write(" Tap to type a message...")
btns[#btns+1]={1,H,W,function()
local t=ask("Message:") if t~="" then send(peer,t) end end}
end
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
local ACCTF="/.webos_account"
local function getAcct()
if fs.exists(ACCTF) then local f=fs.open(ACCTF,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" and o.signedIn and type(o.name)=="string" and o.name~="" then return o end end
end
local S={}
if fs.exists(SET) then local f=fs.open(SET,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then S=o end end
local function save() local f=fs.open(SET,"w") f.write(textutils.serialize(S)) f.close() os.queueEvent("phone_settings") end
local page,scroll,btns="home",0,{}
local LT=nil
if fs.exists("/lang.lua") then local lok,lr=pcall(dofile,"/lang.lua") if lok and type(lr)=="table" then LT=lr end end
local accents={{0x3E91FF,colors.lightBlue},{0x30B24F,colors.green},{0x7D5BED,colors.purple},{0xFF9500,colors.orange},{0xFF3B30,colors.red},{0x32ADE6,colors.cyan},{0xFF5E9E,colors.pink},{0xFFCC00,colors.yellow},{0x34C759,colors.lime},{0xC239B3,colors.magenta},{0x0A84FF,colors.blue},{0x64D2FF,colors.lightBlue},{0xAC8E68,colors.brown},{0x8E8E93,colors.gray}}
local wps={"Nova Liquid","Nova Prism","Titanium","Desert Gold","Aurora","Sunset","Forest","Midnight","Blossom","Ocean","Dusk","Mint","Candy","Lava","Arctic","Dawn","Jungle","Neon"}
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
local function drawP()
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
term.setCursorPos(2,1) term.write("Set pattern")
term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
term.setCursorPos(2,3) term.write(first and "Draw again to confirm" or "Connect at least 4 dots")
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
drawP()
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
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(1,H) term.clearLine() term.write(" "..msg.." ")
return read()
end
local function go(pg) page=pg scroll=0 end
local function draw()
W,H=term.getSize() btns={}
term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
local y=3-scroll
local function ok(h) return y>=2 and y+h-1<=H end
local function head(t)
if ok(1) then term.setBackgroundColor(colors.white) term.setTextColor(colors.blue) term.setCursorPos(2,y) term.write(t:upper()) end
y=y+1
end
local function btn(x,label,fn,on,bg)
if ok(1) then
term.setBackgroundColor(bg or (on and colors.blue or colors.lightGray))
term.setTextColor((bg or on) and colors.white or colors.black)
term.setCursorPos(x,y) term.write(" "..label.." ")
btns[#btns+1]={x,y,#label+2,fn}
end
return x+#label+3
end
local function toggle(label,key,def)
local on=S[key] if on==nil then on=def end
if ok(1) then
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(2,y) term.write((" "..label..string.rep(" ",W)):sub(1,W-8))
term.setBackgroundColor(on and colors.green or colors.gray) term.setTextColor(colors.white)
term.setCursorPos(W-5,y) term.write(on and " ON  " or " OFF ")
btns[#btns+1]={2,y,W-2,function() S[key]=not on save() end}
end
y=y+1
end
local function step(label,key,def,mn,mx,st)
local v=S[key] or def
if ok(1) then
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(2,y) term.write((" "..label..": "..string.format("%.1f",v)..string.rep(" ",W)):sub(1,W-10))
end
local x=btn(W-7,"-",function() S[key]=math.max(mn,math.floor((v-st)*10+0.5)/10) save() end,false,colors.gray)
btn(x,"+",function() S[key]=math.min(mx,math.floor((v+st)*10+0.5)/10) save() end,false,colors.blue)
y=y+1
end
local function catRow(badge,bcol,title,sub,pg)
if ok(2) then
term.setBackgroundColor(bcol) term.setTextColor(colors.white)
term.setCursorPos(2,y) term.write(badge)
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(5,y) term.write((" "..title..string.rep(" ",W)):sub(1,W-7))
term.setTextColor(colors.gray) term.setCursorPos(W-2,y) term.write("> ")
term.setBackgroundColor(colors.white) term.setTextColor(colors.gray)
term.setCursorPos(5,y+1) term.write((" "..sub):sub(1,W-6))
btns[#btns+1]={2,y,W-2,function() go(pg) end}
end
y=y+2
end
if page=="home" then
if ok(3) then
local ac=getAcct()
local nm=(ac and ac.name) or ((S.name and S.name~="") and S.name) or "Nova Account"
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(2,y) term.write(" "..nm:sub(1,1):upper().." ")
term.setCursorPos(2,y+1) term.write("   ")
term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.black)
term.setCursorPos(6,y) term.write((" "..nm..string.rep(" ",W)):sub(1,W-8))
term.setTextColor(colors.gray)
local subTxt=ac and ("Nova Account · "..(S.iosVer or "NovaOS")) or ("Tap to sign in · "..(S.iosVer or "NovaOS"))
term.setCursorPos(6,y+1) term.write((" "..subTxt..string.rep(" ",W)):sub(1,W-8))
term.setCursorPos(W-2,y) term.write("> ")
btns[#btns+1]={2,y,W-2,function() go("general") end}
end
y=y+3
catRow("Wi",colors.blue,"Wi-Fi & Network","Modem, Auto-connect","net")
catRow("Di",colors.orange,"Display & AOD","Dark, Bright, Always-On","display")
catRow("Wp",colors.cyan,"Wallpaper & Icons","Themes, Accent, Grid","style")
catRow("Is",colors.purple,"Live Pill","Status bar, Clock, Apps","island")
catRow("Lk",colors.green,"Lock & Security","PIN, Pattern, Widgets","lock")
catRow("CC",colors.gray,"Control Center","Tiles, Layout, Dock","cc")
catRow("Fc",colors.red,"Focus & Sound","Modes, Mute, Volume","focus")
catRow("Gn",colors.brown,"General & About","NovaOS, Language, ID","general")
elseif page=="net" then
head("Connectivity")
toggle("Wi-Fi at startup","net",true)
local any=false
for _,n in ipairs(peripheral.getNames()) do if peripheral.getType(n)=="modem" and rednet.isOpen(n) then any=true end end
if ok(1) then
btn(2,any and "Turn Wi-Fi Off" or "Turn Wi-Fi On",function()
for _,n in ipairs(peripheral.getNames()) do if peripheral.getType(n)=="modem" then if any then rednet.close(n) else rednet.open(n) end end end
end,any)
end
y=y+1
elseif page=="display" then
head("Appearance")
toggle("Dark mode","dark",true)
toggle("Always-On Display","aod",true)
step("Brightness","bright",1,0.4,1,0.1)
toggle("Night Light","night",false)
head("Quick Themes")
local PRE={
{"Classic",{dark=true,accent=0x3E91FF,wp=1}},{"Daylight",{dark=false,accent=0x3E91FF,wp=6}},
{"Sunset",{dark=true,accent=0xFF9500,wp=2}},{"Forest",{dark=true,accent=0x30B24F,wp=3}},
{"Midnight",{dark=true,accent=0x7D5BED,wp=4}},{"Blossom",{dark=false,accent=0xFF5E9E,wp=5}},
{"Lava",{dark=true,accent=0xFF3B30,wp=10}},{"Neon",{dark=true,accent=0xC239B3,wp=14}}}
for i=1,#PRE,2 do
local a,b=PRE[i],PRE[i+1]
local x=btn(2,a[1],function() for k,v in pairs(a[2]) do S[k]=v end save() end)
if b then btn(x,b[1],function() for k,v in pairs(b[2]) do S[k]=v end save() end) end
y=y+1
end
elseif page=="style" then
head("Wallpaper")
local x=2
for i,n in ipairs(wps) do
if x+#n+3>W then x=2 y=y+1 end
x=btn(x,n,function() S.wp=i save() end,(S.wp or 1)==i)
end
y=y+1
head("Accent Color")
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
head("Home Screen Icons")
toggle("Classic flat icons","iconFlat",false)
toggle("Hide app labels","noLabels",false)
btn(2,"Grid columns: "..(S.drawerCols or 4),function() local c=S.drawerCols or 4 S.drawerCols=(c==4) and 3 or ((c==3) and 2 or 4) save() end)
y=y+1
elseif page=="island" then
head("Live Pill & Bar")
toggle("Live Pill","island",true)
toggle("Hide status bar","sbHide",false)
toggle("Show clock","sbClock",true)
toggle("24-hour clock","h24",true)
toggle("Show notifications","sbNotif",true)
toggle("Show Wi-Fi","sbWifi",true)
toggle("Show battery","sbBatt",true)
toggle("Show mute icon","sbMute",true)
toggle("Show DND icon","sbDnd",true)
head("Status Bar Apps")
if type(S.sbApps)~="table" then S.sbApps={} end
local sbChoices={{"Messages","messages"},{"Browser","browser"},{"Photos","gallery"},{"Files","files"},{"Music","music"},{"Clock","clock"},{"Contacts","contacts"},{"Calendar","calendar"},{"Settings","settings"}}
for _,c in ipairs(sbChoices) do
local on=S.sbApps[c[2]] and true or false
local name,id=c[1],c[2]
btn(2,(on and "[x] " or "[ ] ")..name,function() if S.sbApps[id] then S.sbApps[id]=nil else S.sbApps[id]=true end save() end,on)
y=y+1
end
elseif page=="lock" then
head("Security")
local px=btn(2,"PIN",function() local p=ask("PIN (digits):") if p:match("^%d+$") then S.pin=p S.password=nil S.patHash=nil S.patSalt=nil S.patLen=nil save() end end,S.pin~=nil)
px=btn(px,"Pass",function() term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.setCursorPos(1,H) term.clearLine() term.write("Password: ") local p=read("*") if p~="" then S.password=p S.pin=nil S.patHash=nil S.patSalt=nil S.patLen=nil save() end end,S.password~=nil)
btn(px,"None",function() S.pin=nil S.password=nil S.patHash=nil S.patSalt=nil S.patLen=nil save() end,not S.pin and not S.password and not S.patHash)
y=y+1
btn(2,"Pattern Lock",function() patternSetup() end,S.patHash~=nil)
y=y+1
head("Lock Screen Layout")
toggle("Lock screen widgets","lockWidgets",true)
btn(2,"Clock style: "..(S.lockClock or "big"),function() local c=S.lockClock or "big" S.lockClock=(c=="big") and "small" or ((c=="small") and "none" or "big") save() end)
y=y+1
step("Auto-lock (min,0=off)","autolock",0,0,30,1)
elseif page=="cc" then
head("Control Center Layout")
local function cycle(key,vals,lab)
local cur=S[key] if cur==nil then cur=vals[1] end
local idx=1 for i,v in ipairs(vals) do if v==cur then idx=i break end end
btn(2,lab..": "..tostring(cur),function() idx=idx%#vals+1 S[key]=vals[idx] save() end) y=y+1
end
cycle("qsCols",{2,3,4},"Columns")
cycle("qsRows",{1,2,3,4},"Rows")
toggle("Compact tiles","qsCompact",false)
toggle("Brightness slider","qsBright",true)
toggle("Notifications tab","qsNotif",true)
head("Control Center Tiles")
if type(S.shadeTiles)~="table" then S.shadeTiles={"wifi","sound","dark","aod","dnd","novaosai","lock","apps","settings"} end
local allTiles={{"wifi","Wi-Fi"},{"sound","Sound"},{"dark","Dark"},{"aod","AlwaysOn"},{"dnd","Focus"},{"night","Night"},{"lock","Lock"},{"mode","Mode"},{"apps","Apps"},{"settings","Settings"},{"messages","Messages"},{"gallery","Photos"},{"files","Files"},{"music","Music"},{"clock","Clock"},{"browser","Safari"},{"camera","Camera"},{"flash","Torch"},{"calc","Calc"},{"weather","Weather"}}
local function hasTile(id) for _,x in ipairs(S.shadeTiles) do if x==id then return true end end return false end
local function toggleTile(id)
if hasTile(id) then local n={} for _,x in ipairs(S.shadeTiles) do if x~=id then n[#n+1]=x end end S.shadeTiles=n
else S.shadeTiles[#S.shadeTiles+1]=id end save()
end
for _,c in ipairs(allTiles) do
local on=hasTile(c[1])
btn(2,(on and "[x] " or "[ ] ")..c[2],function() toggleTile(c[1]) end,on) y=y+1
end
head("Home Dock")
if type(S.dock)~="table" then S.dock={"call","messages","browser","camera"} end
local choices={{"Phone","call"},{"Messages","messages"},{"Browser","browser"},{"Camera","camera"},{"Music","music"},{"Settings","settings"},{"Notes","notepad"},{"Calc","calc"},{"Photos","gallery"}}
local function labelOf(id) for _,c in ipairs(choices) do if c[2]==id then return c[1] end end return id end
for slot=1,4 do
local id=S.dock[slot] or "settings"
local s=slot
btn(2,slot..". "..labelOf(id),function()
local cur=1 for i,c in ipairs(choices) do if c[2]==(S.dock[s] or "") then cur=i break end end
cur=cur%#choices+1 S.dock[s]=choices[cur][2] save()
end) y=y+1
end
elseif page=="focus" then
head("Focus Modes")
local MODES={Normal={dnd=false,mute=false,night=false,bright=1},Sleep={dnd=true,mute=true,night=true,bright=0.5},Work={dnd=false,mute=true,night=false,bright=0.8},Relax={dnd=true,mute=false,night=true,bright=0.7},Driving={dnd=true,mute=false,night=false,bright=1}}
local mx=2
for _,n in ipairs({"Normal","Sleep","Work","Relax","Driving"}) do
if mx+#n+3>W then mx=2 y=y+1 end
mx=btn(mx,n,function() S.mode=n for k,v in pairs(MODES[n]) do S[k]=v end save() end,(S.mode or "Normal")==n)
end
y=y+1
toggle("Bedtime (22:00-07:00)","bedtime",false)
head("Sound")
toggle("Silent / Mute","mute",false)
step("Volume","vol",1,0,3,0.5)
elseif page=="general" then
head("Nova Account & Device")
local ac=getAcct()
if ok(1) then term.setBackgroundColor(colors.white) term.setTextColor(ac and colors.green or colors.gray) term.setCursorPos(2,y) term.write(ac and ("Signed in: "..ac.name) or "Not signed in (Nova Store)") end y=y+1
if ac then
local x=btn(2,"Sign out",function() local f=fs.open(ACCTF,"w") if f then f.write(textutils.serialize({signedIn=false})) f.close() end end,false,colors.red)
btn(x,"Manage",function() if _G.phone_launch then _G.phone_launch("store") end end)
else
btn(2,"Sign in / Create Account",function() if _G.phone_launch then _G.phone_launch("store") end end,true)
end
y=y+1
btn(2,"Display Name: "..((S.name and S.name~="") and S.name or "Not set"),function() local n=ask("Your name:") if n~="" then S.name=n:sub(1,20) save() end end) y=y+1
btn(2,"Version: "..(S.iosVer or "NovaOS"),function() S.iosVer=(S.iosVer=="iOS 27") and "iOS 28" or "iOS 27" save() end) y=y+1
toggle("Boot animation","boot",true)
btn(2,"Reset Welcome Setup",function() S.welcomed=nil save() end) y=y+1
head("Language")
for _,code in ipairs(LT and LT.order or {"en"}) do
btn(2,(LT and LT.name[code]) or code,function() S.lang=code save() end,(S.lang or "en")==code) y=y+1
end
head("About")
if ok(1) then term.setBackgroundColor(colors.white) term.setTextColor(colors.gray) term.setCursorPos(2,y) term.write("NovaPhone · ID "..os.getComputerID()) end
end
-- Top Header Bar (drawn last so it stays pinned)
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white) term.setCursorPos(1,1) term.clearLine()
if page=="home" then
term.setCursorPos(2,1) term.write("Settings")
else
term.setCursorPos(1,1) term.write(" < Back ")
btns[#btns+1]={1,1,8,function() go("home") end}
local titles={net="Network",display="Display",style="Wallpaper",island="Dynamic Isl",lock="Lock & PIN",cc="Control Ctr",focus="Focus",general="General"}
term.setCursorPos(10,1) term.write(titles[page] or "Settings")
end
term.setCursorPos(W-6,1) term.write(" ^ v ")
btns[#btns+1]={W-6,1,3,function() scroll=math.max(0,scroll-3) end}
btns[#btns+1]={W-3,1,3,function() scroll=scroll+3 end}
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
if d<30 then return "Spring",colors.lime,22,"Partly Cloudy",55,12
elseif d<60 then return "Summer",colors.yellow,32,"Sunny",35,9
elseif d<90 then return "Autumn",colors.orange,18,"Breezy",62,18
else return "Winter",colors.lightBlue,8,"Clear & Cold",70,15 end
end
local function draw()
W,H=term.getSize()
local sea,col,base,cond,hum,wind=season()
local ok,t=pcall(os.time,"local") if not ok then t=os.time() end
local h=math.floor(t)
local temp=base+(h>10 and h<16 and 3 or -2)+math.floor(math.sin(os.day())*2)
local hi,lo=base+4,base-5
term.setBackgroundColor(colors.black) term.clear()
term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
term.setCursorPos(1,1) term.clearLine()
term.setCursorPos(2,1) term.write("Weather")
term.setCursorPos(W-7,1) term.write("Day "..os.day())
term.setBackgroundColor(colors.black)
term.setTextColor(colors.white)
term.setCursorPos(2,3) term.write(string.format("%d C",temp))
term.setTextColor(col) term.setCursorPos(8,3) term.write(cond)
term.setTextColor(colors.lightGray)
term.setCursorPos(2,4) term.write(string.format("H:%dC  L:%dC  %s",hi,lo,sea))
-- Hourly strip
term.setBackgroundColor(colors.gray)
for y=6,8 do term.setCursorPos(2,y) term.write(string.rep(" ",W-2)) end
local hrs={"Now","+3h","+6h","+9h"}
for i,lbl in ipairs(hrs) do
local hx=3+(i-1)*math.max(5,math.floor((W-4)/4))
local ht=temp+((i==2 and 2) or (i==3 and 0) or (i==4 and -3) or 0)
term.setTextColor(colors.lightGray) term.setCursorPos(hx,6) term.write(lbl)
term.setTextColor(col) term.setCursorPos(hx,7) term.write(ht.."C")
end
-- 5-Day Forecast
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,10) term.write("5-DAY FORECAST")
local days={"Today","D+1","D+2","D+3","D+4"}
for i,dn in ipairs(days) do
local y=10+i
if y>H-2 then break end
local dlo=lo+math.floor(math.sin(os.day()+i)*2)
local dhi=hi+math.floor(math.cos(os.day()+i)*2)
term.setTextColor(colors.white) term.setCursorPos(2,y) term.write(dn)
term.setTextColor(colors.lightBlue) term.setCursorPos(9,y) term.write(string.format("%2d",dlo))
term.setBackgroundColor(col) term.setCursorPos(12,y) term.write(string.rep(" ",math.max(2,math.min(6,W-18))))
term.setBackgroundColor(colors.black) term.setTextColor(colors.orange)
term.setCursorPos(W-4,y) term.write(string.format("%2dC",dhi))
end
term.setTextColor(colors.gray) term.setCursorPos(2,H)
term.write(string.format("Humidity %d%%  Wind %dkm/h",hum,wind))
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

DATA["apps/novaosai.lua"]=[=====[
local W,H=term.getSize()
local SET="/.webos_settings"
local function loadS()
  local S={}
  if fs.exists(SET) then local f=fs.open(SET,"r") local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then S=o end end
  return S
end
local function saveS(S) local f=fs.open(SET,"w") f.write(textutils.serialize(S)) f.close() end
if _G.webos_title then pcall(_G.webos_title,"NovaOS AI") end

local msgs={
  {role="ai",text="Welcome to NovaOS AI (Desktop). I can launch apps/games, control system settings, inspect files & disk space, list running tasks, save notes, and solve math."}
}
local chips={"Tasks","Disk","Files","Time","Dark","Open Snake"}
local inputBuf=""
local scroll,hits=0,{}

local function wrap(s,w)
  local out={}
  for p in (tostring(s).."\n"):gmatch("(.-)\n") do
    local l=""
    for wd in p:gmatch("%S+") do
      if l~="" and #l+1+#wd>w then out[#out+1]=l l=wd else l=(l=="" and wd or l.." "..wd) end
    end
    if l~="" then out[#out+1]=l end
  end
  return #out>0 and out or {""}
end

local function evalMath(s)
  local expr=s:gsub("pi","math.pi"):gsub("sqrt","math.sqrt"):gsub("abs","math.abs"):gsub("sin","math.sin"):gsub("cos","math.cos"):gsub("floor","math.floor"):gsub("ceil","math.ceil")
  if not expr:match("^[%d%+%-%*/%.%(%)%smath%.pisqrtabscosinflorcel]+$") or not expr:match("%d") then return nil end
  local env={math=math}
  local fn=load and load("return ("..expr..")","ai","t",env) or loadstring and loadstring("return ("..expr..")")
  if not fn then return nil end
  local ok,r=pcall(fn)
  if ok and type(r)=="number" and r==r and r~=math.huge and r~=-math.huge then
    return tostring(math.floor(r*10000+0.5)/10000)
  end
end

local function replyFor(q)
  local S=loadS()
  local raw=q:gsub("^%s+",""):gsub("%s+$","")
  local l=raw:lower()

  local m=evalMath(l)
  if m then return "Result: "..m end

  if l=="help" or l=="?" then
    return "Commands: open <app/game>, dark/light, wifi on/off, mute/unmute, night, bright <0.4-1>, tasks, disk, files, note <text>, time, weather, or any math."
  end

  if l=="dark" or l=="dark on" then S.theme="dark" saveS(S) return "Dark mode enabled (reopen or refresh desktop to apply)." end
  if l=="light" or l=="dark off" then S.theme="light" saveS(S) return "Light mode enabled." end
  if l:find("night") then S.night=not S.night saveS(S) return "Night light: "..(S.night and "On" or "Off") end
  if l:find("mute off") or l:find("unmute") then S.mute=false saveS(S) return "Sound enabled." end
  if l:find("mute") then S.mute=true saveS(S) return "Sound muted." end

  local br=l:match("bright%s+([%d%.]+)")
  if br then
    local v=tonumber(br)
    if v then
      if v>1 then v=v/100 end
      v=math.max(0.4,math.min(1,v))
      S.bright=v saveS(S)
      return "Brightness set to "..math.floor(v*100).."%."
    end
  end

  if l:find("wifi on") then for _,n in ipairs(peripheral.getNames()) do if peripheral.getType(n)=="modem" then rednet.open(n) end end return "Modem / Wi-Fi opened." end
  if l:find("wifi off") then for _,n in ipairs(peripheral.getNames()) do if peripheral.getType(n)=="modem" then rednet.close(n) end end return "Modem / Wi-Fi closed." end

  if l:find("disk") or l:find("space") or l:find("storage") then
    local fr=fs.getFreeSpace("/")
    return "Free disk space: "..(type(fr)=="number" and (math.floor(fr/1024).." KB") or "unknown").." (Computer #"..os.getComputerID()..")."
  end

  if l=="files" or l=="ls" or l=="dir" then
    local list=fs.list("/")
    table.sort(list)
    local out={}
    for i=1,math.min(10,#list) do out[#out+1]=list[i] end
    return "Root files ("..#list.."): "..table.concat(out,", ")
  end

  if l=="tasks" or l=="apps" then
    if _G.webos_tasks then
      local ts=_G.webos_tasks()
      local names={}
      for _,t in ipairs(ts) do names[#names+1]=t.title end
      return "Open windows ("..#names.."): "..(#names>0 and table.concat(names,", ") or "none")
    end
    return "Task list unavailable."
  end

  local ntxt=raw:match("^[Nn]ote%s+(.+)$")
  if ntxt then
    local h=fs.open("/ai_notes.txt","a")
    if h then h.writeLine("["..textutils.formatTime(os.time(),true).."] "..ntxt) h.close() return "Saved note to /ai_notes.txt" end
    return "Could not save note."
  end

  if l:find("time") or l:find("clock") then
    local ok,t=pcall(os.time,"local") if not ok then t=os.time() end
    return "Time: "..textutils.formatTime(t,S.h24~=false).." (Day "..os.day()..")"
  end

  if l:find("weather") or l:find("temp") then
    local d=os.day()%120
    local sea=(d<30 and "Spring 22C") or (d<60 and "Summer 32C") or (d<90 and "Autumn 18C") or "Winter 8C"
    return "Weather: "..sea
  end

  local app=l:match("^open%s+(.+)$") or l:match("^launch%s+(.+)$") or l:match("^play%s+(.+)$")
  if app and _G.webos_launch then
    app=app:gsub("%s+","")
    local map={finder="explorer",files="explorer",safari="browser",edge="browser",notes="notepad",terminal="cmd",shell="cmd",mines="minesweeper",["2048"]="game2048",["ttt"]="ttt"}
    local id=map[app] or app
    local p="/apps/"..id..".lua"
    if fs.exists(p) then
      _G.webos_launch(p,id:sub(1,1):upper()..id:sub(2))
      return "Launched "..id.."!"
    end
    return "App not found: "..id
  end

  if l:find("hi") or l:find("hello") or l:find("salam") then
    return "Hello! I am NovaOS AI for NovaOS Desktop. Type 'help' to see everything I can do."
  end

  return "NovaOS AI: Try 'help', 'tasks', 'disk', 'files', 'open snake', 'note <text>', or math!"
end

local function send(q)
  q=tostring(q or ""):gsub("^%s+",""):gsub("%s+$","")
  if q=="" then return end
  msgs[#msgs+1]={role="user",text=q}
  msgs[#msgs+1]={role="ai",text=replyFor(q)}
  inputBuf=""
  scroll=9999
end

local function draw()
  W,H=term.getSize() hits={}
  term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
  term.setBackgroundColor(colors.purple) term.setTextColor(colors.white)
  term.setCursorPos(1,1) term.clearLine()
  term.setCursorPos(2,1) term.write("* NovaOS AI  (Desktop Smart Assistant)")
  term.setBackgroundColor(colors.gray) term.setCursorPos(W-7,1) term.write(" Clear ")
  hits[#hits+1]={W-7,1,7,1,function() msgs={{role="ai",text="Chat cleared. Type 'help' or ask anything!"}} scroll=0 end}

  local lines={}
  for _,m in ipairs(msgs) do
    local isU=(m.role=="user")
    for _,ln in ipairs(wrap(m.text,math.max(10,W-6))) do lines[#lines+1]={ln,isU} end
    lines[#lines+1]={"",nil}
  end
  local viewH=math.max(1,H-5)
  local maxS=math.max(0,#lines-viewH)
  if scroll>maxS then scroll=maxS end
  for i=1,viewH do
    local item=lines[i+scroll]
    if not item then break end
    local y=1+i
    if item[2]~=nil then
      term.setBackgroundColor(item[2] and colors.blue or colors.lightGray)
      term.setTextColor(item[2] and colors.white or colors.black)
      term.setCursorPos(item[2] and 5 or 2,y)
      term.write((" "..item[1].." "):sub(1,W-6))
    end
  end

  local cx=2
  for _,ch in ipairs(chips) do
    if cx+#ch+2<=W-1 then
      term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.blue)
      term.setCursorPos(cx,H-2) term.write(" "..ch.." ")
      hits[#hits+1]={cx,H-2,#ch+2,1,function() send(ch) end}
      cx=cx+#ch+3
    end
  end

  local barW=W-6
  local shown=(inputBuf=="" and "Ask NovaOS AI (or type 'help')..." or inputBuf.."_")
  if #shown>barW-2 then shown=shown:sub(-(barW-2)) end
  term.setBackgroundColor(colors.lightGray) term.setTextColor(inputBuf=="" and colors.gray or colors.black)
  term.setCursorPos(1,H) term.write((" "..shown..string.rep(" ",barW)):sub(1,barW))
  term.setBackgroundColor(colors.blue) term.setTextColor(colors.white)
  term.setCursorPos(W-5,H) term.write(" Send ")
  hits[#hits+1]={W-5,H,6,1,function() send(inputBuf) end}
end

while true do
  draw()
  local e,a,b,c=os.pullEvent()
  if e=="mouse_click" then
    for _,h in ipairs(hits) do if b>=h[1] and b<h[1]+h[3] and c>=h[2] and c<h[2]+h[4] then h[5]() break end end
  elseif e=="mouse_scroll" then scroll=math.max(0,scroll+a)
  elseif e=="char" then inputBuf=inputBuf..a
  elseif e=="paste" then inputBuf=inputBuf..tostring(a)
  elseif e=="key" then
    if a==keys.backspace then inputBuf=inputBuf:sub(1,-2)
    elseif a==keys.enter then send(inputBuf) end
  elseif e=="term_resize" then W,H=term.getSize()
  end
end
]=====]
DATA["phone/apps/call.lua"]=[=====[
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
DATA["phone/apps/camera.lua"]=[=====[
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
DATA["phone/apps/calc.lua"]=[=====[
local W,H=term.getSize()
local expr,res,hexl,mode,showHist="","","",1,false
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
term.setBackgroundColor(colors.black) term.setTextColor(colors.white) term.clear()
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.clearLine()
term.setTextColor(colors.orange) term.setCursorPos(2,1) term.write("* "..modes[mode])
btns[#btns+1]={1,1,16,function() mode=mode%4+1 showHist=false res,hexl="","" end}
term.setBackgroundColor(showHist and colors.orange or colors.black)
term.setTextColor(showHist and colors.black or colors.white)
term.setCursorPos(W-6,1) term.write(" Hist ")
btns[#btns+1]={W-6,1,6,function() showHist=not showHist end}
if mem~=0 then term.setTextColor(colors.cyan) term.setCursorPos(W-16,1) term.write("M="..tostring(mem):sub(1,5)) end
term.setBackgroundColor(colors.black) term.setTextColor(colors.gray)
local h=hist[1] or ""
term.setCursorPos(math.max(2,W-#h-1),2) term.write(h:sub(-(W-3)))
term.setTextColor(colors.lightGray)
term.setCursorPos(math.max(2,W-#expr-1),3) term.write(expr:sub(-(W-3)))
term.setTextColor(colors.cyan)
term.setCursorPos(math.max(2,W-#res-1),4) term.write(res)
term.setTextColor(colors.gray) term.setCursorPos(2,5) term.write(hexl:sub(1,W-2))
local bw=math.floor((W-1)/5)-1
local rows=math.ceil(#ext[mode]/5)+5
local stride=(7+(rows-1)*2<=H) and 2 or 1
local y=7
if showHist then
term.setBackgroundColor(colors.black) term.setTextColor(colors.lightGray)
term.setCursorPos(2,7) term.write("History (tap to reuse):")
for i=1,math.min(#hist,H-8) do
local hy=7+i
local item=hist[i]
term.setBackgroundColor(colors.gray) term.setTextColor(colors.white)
term.setCursorPos(2,hy) term.write((" "..item..string.rep(" ",W)):sub(1,W-2))
local val=item:match("=%s*(.+)$") or ""
btns[#btns+1]={2,hy,W-2,function() expr=expr..val showHist=false end}
end
else
local function grid(list)
for i,l in ipairs(list) do
local bg,fg=colors.gray,colors.white
if l=="=" or l=="+" or l=="-" or l=="*" or l=="/" then bg,fg=colors.orange,colors.black
elseif l=="AC" or l=="<-" or l=="+/-" then bg,fg=colors.lightGray,colors.black
elseif l=="MC" or l=="MR" or l=="M+" or l=="Ans" then bg,fg=colors.black,colors.orange
elseif not l:match("^[%d%.]$") then bg,fg=colors.blue,colors.white end
cell(2+((i-1)%5)*(bw+1),y+math.floor((i-1)/5)*stride,bw,l,function() press(l) end,bg,fg)
end
y=y+math.ceil(#list/5)*stride
end
grid(ext[mode]) grid(base)
end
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
DATA["phone/apps/notepad.lua"]=[=====[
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
term.setBackgroundColor(colors.gray) term.setCursorPos(1,1) term.clearLine()
local function m(l,x,name)
term.setBackgroundColor(menu==name and colors.cyan or colors.gray) term.setTextColor(menu==name and colors.black or colors.white)
term.setCursorPos(x,1) term.write(" "..l.." ")
btns[#btns+1]={x,#l+2,function() menu=(menu==name) and nil or name end}
end
m("File",1,"file") m("Edit",7,"edit")
term.setBackgroundColor(colors.gray) term.setTextColor(colors.lightGray)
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
DATA["phone/apps/reversi.lua"]=[=====[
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
DATA["phone/apps/reversimp.lua"]=[=====[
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
{tr("Show desktop icons"),"icons",true},{tr("Show the NovaOS logo on the desktop"),"logo",true},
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
if AR then AR.drawCentered(term,"اهلا بك",W,8,colors.cyan,bg) end
center(11,tr("Welcome to NovaOS"),bg,fg)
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
center(11,tr("NovaOS is ready to use."),bg,fg)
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
center(13,"NovaPhone (NovaOS)",bg,fg)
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
local tips={{tr("Control Center"),tr("Tap top bar or Live Pill.")},{tr("Navigation"),tr("Swipe up to unlock, = Home bar.")},
{tr("App Library"),tr("Swipe up on Dock for All & Arcade.")},{tr("Make it yours"),tr("Settings: wallpaper, accent, tiles.")}}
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
center(14,tr("NovaPhone is ready."),bg,subc)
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
["Welcome to NovaOS"]="Bienvenido a NovaOS",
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
["Show the NovaOS logo on the desktop"]="Mostrar el logo de NovaOS",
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
["NovaOS is ready to use."]="NovaOS est\225 listo.",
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
["NovaOS Phone is ready."]="NovaOS Phone est\225 listo.",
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
["Welcome to NovaOS"]="Bienvenue dans NovaOS",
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
["Show the NovaOS logo on the desktop"]="Afficher le logo NovaOS",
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
["NovaOS is ready to use."]="NovaOS est pr\234t.",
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
["NovaOS Phone is ready."]="NovaOS Phone est pr\234t.",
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
["Welcome to NovaOS"]="Willkommen bei NovaOS",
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
["Show the NovaOS logo on the desktop"]="NovaOS-Logo anzeigen",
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
["NovaOS is ready to use."]="NovaOS ist bereit.",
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
["NovaOS Phone is ready."]="NovaOS Phone ist bereit.",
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
["Welcome to NovaOS"]="Bem-vindo ao NovaOS",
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
["Show the NovaOS logo on the desktop"]="Mostrar o logo do NovaOS",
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
["NovaOS is ready to use."]="O NovaOS est\225 pronto.",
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
["NovaOS Phone is ready."]="NovaOS Phone est\225 pronto.",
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
["Welcome to NovaOS"]="Benvenuto in NovaOS",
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
["Show the NovaOS logo on the desktop"]="Mostra il logo NovaOS",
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
["NovaOS is ready to use."]="NovaOS \232 pronto.",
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
["NovaOS Phone is ready."]="NovaOS Phone \232 pronto.",
}
return L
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
local syncTopic,parseNtfyRevs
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

-- owner: remove an app from store.db on GitHub
local function unpublish(id)
  if not ghOk() then return nil,"Set GitHub user + repo in Settings" end
  if not tokenSet() then return nil,"No GitHub token (Settings tab)" end
  local br=cfg.branch or "main"
  local body,err,_,eb=fetch(apiUrl().."?ref="..urlenc(br),"GET",ghHeaders())
  if not body then return nil,ghError(err,eb) end
  local sha=body:match('"sha"%s*:%s*"(%x+)"')
  local c=body:match('"content"%s*:%s*"([^"]*)"')
  local db=c and textutils.unserialize(b64dec(c))
  if type(db)~="table" or type(db.apps)~="table" or not sha then return nil,"Cannot read store.db" end
  local found
  for i,a in ipairs(db.apps) do if cleanId(a.id)==id then found=i end end
  if not found then return nil,"That app is not in the store" end
  local name=db.apps[found].name or id
  table.remove(db.apps,found)
  local json='{"message":"'..jesc("Remove "..tostring(name))..'","content":"'..b64enc(textutils.serialize(db))..'","sha":"'..sha..'","branch":"'..jesc(br)..'"}'
  local r,err2,_,eb2=fetch(apiUrl(),"PUT",ghHeaders(),json,40)
  if not r then return nil,ghError(err2,eb2) end
  return true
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
  remoteRevs=(type(t.reviews)=="table") and t.reviews or {}
  local tp=syncTopic()
  if tp then
    local nb=fetch("https://ntfy.sh/"..urlenc(tp).."/json?poll=1&since=all","GET",{["User-Agent"]="WebOS-Store"},nil,10)
    if nb then parseNtfyRevs(nb) end
  end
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
      local ver=tag and tag:match("%d+%.%d[%d%.]*")
      local label="Release "..tostring(tag)
      if not ver then
        local rname=body:match('"tag_name".-"name"%s*:%s*"([^"]*)"')
        ver=rname and rname:match("%d+%.%d[%d%.]*")
        if ver then label="Release "..rname end
      end
      if not ver then
        local vurl=body:match('"browser_download_url"%s*:%s*"([^"]*version%.txt)"')
        if vurl then
          local vb=fetch(vurl,"GET")
          ver=vb and vb:match("%d+%.%d[%d%.]*")
          if ver then label="Release version.txt" end
        end
      end
      if ver then
        local url=body:match('"browser_download_url"%s*:%s*"([^"]*install%.lua)"')
        return ver,url or ("https://github.com/"..cfg.user.."/"..cfg.repo.."/releases/latest/download/install.lua"),label
      end
      return nil,"No version found: name the release like 4.3.3"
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
  if id=="" or (not e.pb and not e.file and not e.url) then return false,"Bad catalog entry" end
  if fs.exists("/apps/"..id..".lua") and not reg[id] then return false,"Name clashes with a built-in app" end
  setMsg("Downloading "..tostring(e.name).."...",colors.gray) draw()
  local dlUrl=e.url or (e.file and raw(e.file)) or ("https://pastebin.com/raw/"..tostring(e.pb))
  local body,err=fetch(dlUrl,"GET")
  if not body then return false,"Download failed: "..tostring(err) end
  local fn,cerr2=load(body,"="..id)
  if not fn then return false,"Not a valid Lua program: "..tostring(cerr2):sub(1,40) end
  if not fs.exists("/apps") then fs.makeDir("/apps") end
  if not wr("/apps/"..id..".lua",body) then return false,"Cannot write /apps/"..id..".lua" end
  reg[id]={name=e.name,ver=tonumber(e.ver) or 1,author=e.author,pb=e.pb,file=e.file,url=e.url,desc=e.desc,cat=normCat(e.cat)}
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
local ACCTF,ACCTS="/.webos_account","/.webos_accounts"
local acct=rdt(ACCTF)
local function saveAcct() wrt(ACCTF,acct) end
local function isSignedIn() return type(acct)=="table" and acct.signedIn==true and type(acct.name)=="string" and acct.name~="" end
local function hashPw(u,p)
  local s=tostring(u):lower()..":"..tostring(p)
  local h1,h2=5381,52711
  for i=1,#s do local c=s:byte(i) h1=(h1*33+c)%4294967296 h2=(h2*131+c+h1)%4294967296 end
  return string.format("%08x%08x",h1,h2)
end
syncTopic=function()
  return topicOf() or ("webos-"..cleanId(cfg.user or "Moaz1kingXG").."-"..cleanId(cfg.repo or "webos"))
end
local function syncAccounts()
  local db=rdt(ACCTS)
  local tp=syncTopic()
  if tp then
    local b=fetch("https://ntfy.sh/"..urlenc(tp).."/json?poll=1&since=all","GET",{["User-Agent"]="WebOS-Store"},nil,20)
    if type(b)=="string" then
      for line in b:gmatch('WOSACC|[^"\\]+') do
        local f={}
        for part in (line:sub(8).."|"):gmatch("([^|]*)|") do f[#f+1]=part end
        local k,nm,pw=f[1],f[2],f[3]
        if k and k~="" and nm and nm~="" and pw and pw~="" and not db[k] then
          db[k]={name=nm,pw=pw}
        end
      end
    end
  end
  if repoOk() then
    local body=fetch(raw(DBFILE),"GET",nil,nil,10)
    if type(body)=="string" then
      local t=textutils.unserialize(body)
      if type(t)=="table" and type(t.accounts)=="table" then
        for k,v in pairs(t.accounts) do
          if type(k)=="string" and type(v)=="table" and v.name and v.pw and not db[k] then db[k]=v end
        end
      end
    end
  end
  wrt(ACCTS,db)
  return db
end
local function pushAccount(k,rec)
  local tp=syncTopic()
  if tp then
    local line=table.concat({"WOSACC",k,nopipe(rec.name),rec.pw},"|")
    fetch("https://ntfy.sh/"..urlenc(tp),"POST",{["Title"]="WebOS account"},line,20)
  end
  if ghOk() and tokenSet() then
    local br=cfg.branch or "main"
    local body,err,code=fetch(apiUrl().."?ref="..urlenc(br),"GET",ghHeaders())
    local db,sha={apps={}},nil
    if body then
      sha=body:match('"sha"%s*:%s*"(%x+)"')
      local c=body:match('"content"%s*:%s*"([^"]*)"')
      if c then local t=textutils.unserialize(b64dec(c)) if type(t)=="table" and type(t.apps)=="table" then db=t end end
    end
    if type(db)=="table" then
      db.accounts=type(db.accounts)=="table" and db.accounts or {}
      db.accounts[k]=rec
      local json='{"message":"'..jesc("Register "..rec.name)..'","content":"'..b64enc(textutils.serialize(db))..'"'
        ..(sha and (',"sha":"'..sha..'"') or "")..',"branch":"'..jesc(br)..'"}'
      fetch(apiUrl(),"PUT",ghHeaders(),json,20)
    end
  end
end
local function signUpUser()
  local nm=ask("New username (no spaces):","")
  if not nm or not nm:match("%S") then return false,"Cancelled" end
  nm=nm:match("^%s*(.-)%s*$"):gsub("|","")
  if nm:find("%s") then return false,"No spaces allowed in username" end
  local pw=ask("Create password:","","*")
  if not pw or pw=="" then return false,"Password required" end
  setMsg("Checking username...",colors.gray) draw()
  local db=syncAccounts()
  local k=nm:lower()
  if db[k] then return false,"Account '"..nm.."' already exists. Use Sign in." end
  local rec={name=nm,pw=hashPw(k,pw)}
  db[k]=rec
  wrt(ACCTS,db)
  setMsg("Saving account...",colors.gray) draw()
  pushAccount(k,rec)
  acct={signedIn=true,name=nm}
  saveAcct()
  cfg.author=nm saveCfg()
  return true
end
local function signInUser()
  local nm=ask("Username:","")
  if not nm or not nm:match("%S") then return false,"Cancelled" end
  nm=nm:match("^%s*(.-)%s*$")
  local pw=ask("Password:","","*")
  if not pw or pw=="" then return false,"Password required" end
  local k=nm:lower()
  local db=rdt(ACCTS)
  if not db[k] then
    setMsg("Checking accounts...",colors.gray) draw()
    db=syncAccounts()
  end
  local rec=db[k]
  if not rec then return false,"Username not found! Use Sign up." end
  if hashPw(k,pw)~=rec.pw then return false,"Wrong password!" end
  acct={signedIn=true,name=rec.name}
  saveAcct()
  cfg.author=rec.name saveCfg()
  return true
end
local function signOutUser()
  acct={}
  saveAcct()
end
parseNtfyRevs=function(body)
  if type(body)~="string" then return end
  for line in body:gmatch('WOSREV|[^"\\]+') do
    local f={}
    for part in (line:sub(8).."|"):gmatch("([^|]*)|") do f[#f+1]=part end
    local id,st,usr,txt=cleanId(f[1]),tonumber(f[2]),f[3],f[4]
    if id~="" and st and usr and usr~="" and txt and txt~="" then
      remoteRevs[id]=remoteRevs[id] or {}
      local dup=false
      for _,r in ipairs(remoteRevs[id]) do
        if r.user==usr and tonumber(r.stars)==st and r.text==txt then dup=true break end
      end
      if not dup then table.insert(remoteRevs[id],1,{user=usr,stars=math.max(1,math.min(5,st)),text=txt,t=0}) end
    end
  end
end
local REVF="/.webos_store_reviews"
local localRevs=rdt(REVF)
local remoteRevs={}
local draftStars=5
local function saveRevs() wrt(REVF,localRevs) end
local function reviewsFor(id)
  local out,seen={},{}
  local function addList(lst)
    if type(lst)~="table" then return end
    for _,r in ipairs(lst) do
      if type(r)=="table" and tonumber(r.stars) then
        local k=tostring(r.user or "").."|"..tostring(r.stars).."|"..tostring(r.text or "")
        if not seen[k] then seen[k]=true out[#out+1]=r end
      end
    end
  end
  addList(remoteRevs[id])
  addList(localRevs[id])
  return out
end
local function ratingStats(id)
  local list=reviewsFor(id)
  if #list==0 then return 0,0 end
  local sum=0
  for _,r in ipairs(list) do sum=sum+math.max(1,math.min(5,tonumber(r.stars) or 5)) end
  return math.floor((sum/#list)*10+0.5)/10,#list
end
local function starsStr(avg)
  local n=math.floor(avg+0.5)
  return string.rep("*",n)..string.rep(".",5-n)
end
local function postReview(e,stars,text)
  if not isSignedIn() then return false,"To write, sign in account" end
  local id=rid(e)
  local user=tostring(acct.name)
  stars=math.max(1,math.min(5,tonumber(stars) or 5))
  text=tostring(text or ""):gsub("%c"," ")
  local entry={user=user,stars=stars,text=text,t=os.time()}
  localRevs[id]=localRevs[id] or {}
  table.insert(localRevs[id],1,entry)
  saveRevs()
  if ghOk() and tokenSet() then
    local br=cfg.branch or "main"
    local body,err,code,eb=fetch(apiUrl().."?ref="..urlenc(br),"GET",ghHeaders())
    local db,sha={apps={}},nil
    if body then
      sha=body:match('"sha"%s*:%s*"(%x+)"')
      local c=body:match('"content"%s*:%s*"([^"]*)"')
      if c then local t=textutils.unserialize(b64dec(c)) if type(t)=="table" and type(t.apps)=="table" then db=t end end
    end
    if type(db)=="table" then
      db.reviews=type(db.reviews)=="table" and db.reviews or {}
      db.reviews[id]=type(db.reviews[id])=="table" and db.reviews[id] or {}
      table.insert(db.reviews[id],1,entry)
      remoteRevs=db.reviews
      local json='{"message":"'..jesc("Review "..tostring(e.name or id))..'","content":"'..b64enc(textutils.serialize(db))..'"'
        ..(sha and (',"sha":"'..sha..'"') or "")..',"branch":"'..jesc(br)..'"}'
      fetch(apiUrl(),"PUT",ghHeaders(),json,40)
    end
  elseif syncTopic() then
    local line=table.concat({"WOSREV",id,tostring(stars),nopipe(user),nopipe(text)},"|")
    fetch("https://ntfy.sh/"..urlenc(syncTopic()),"POST",{["Title"]="WebOS review"},line,15)
  end
  return true
end
local function openDetail(e)
  if tab~="detail" then prev=tab end
  sel=e tab="detail" scroll=0 draftStars=5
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
        local avg,rc=ratingStats(rid(e))
        if rc>0 then T(x+4+#tag+1,y+2,clip("*"..avg.."("..rc..")",tw-5-#tag),colors.orange) end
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
  local bw=owner and 33 or 19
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
    bx=btn(bx,3,"Review",function() openInbox() end,colors.orange,colors.black)
    btn(bx,3,"Submit",function() submitApp() end)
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
  local id=rid(e)
  btn(2,3,"< Back",function() tab=prev sel=nil scroll=0 end)
  local rows={}
  local function addRow(fn) rows[#rows+1]=fn end
  addRow(function(y)
    icon(2,y,e)
    T(7,y,clip(e.name or e.id,W-7),colors.black)
    T(7,y+1,clip(catLabel(e).." - "..tostring(e.author or "?").." - v"..tostring(e.ver or 1),W-7),colors.gray)
  end)
  addRow(function() end)
  addRow(function(y)
    local avg,rc=ratingStats(id)
    T(2,y,starsStr(avg),avg>0 and colors.orange or colors.gray)
    T(8,y,rc>0 and (avg.." / 5 ("..rc.." review"..(rc==1 and "" or "s")..")") or "No ratings yet",colors.gray)
  end)
  addRow(function(y)
    local bx=2
    if not reg[id] then
      bx=btn(bx,y,"Get",function()
        local ok,err=install(e)
        if ok then setMsg(tostring(e.name).." installed",colors.green) else setMsg(err,colors.red) end
      end,colors.blue,colors.white)
    else
      if hasUpdate(e) then
        bx=btn(bx,y,"Update",function()
          local ok,err=install(e)
          if ok then setMsg(tostring(e.name).." updated",colors.green) else setMsg(err,colors.red) end
        end,colors.orange,colors.black)
      end
      bx=btn(bx,y,"Open",function() openApp(id) end,colors.green,colors.white)
      bx=btn(bx,y,"Remove",function() remove(id) setMsg("Removed "..tostring(e.name),colors.gray) tab=prev sel=nil end,colors.red,colors.white)
    end
    if tokenSet() and catEntry(id) then
      btn(bx,y,"Delete",function()
        local v=ask("Type YES to delete '"..tostring(e.name).."' from the store:","")
        if v and v:upper()=="YES" then
          setMsg("Deleting...",colors.gray) draw()
          local ok,err=unpublish(id)
          if ok then
            for i=#catalog,1,-1 do if rid(catalog[i])==id then table.remove(catalog,i) end end
            tab=prev sel=nil scroll=0
            setMsg("Deleted "..tostring(e.name).." from the store",colors.green)
          else
            setMsg(tostring(err),colors.red)
          end
        else
          setMsg("Cancelled",colors.gray)
        end
      end,colors.red,colors.white)
    end
  end)
  for _,l in ipairs(wrap((e.desc and e.desc~="") and e.desc or "No description.",W-2)) do
    local line=l
    addRow(function(y) T(2,y,line,colors.black) end)
  end
  if e.pb then addRow(function(y) T(2,y,"pastebin get "..e.pb,colors.gray) end) end
  addRow(function(y)
    if not isSignedIn() then
      T(2,y,"To write, sign in account",colors.red)
      local bx2=btn(28,y,"Sign in",function()
        local ok,err=signInUser()
        if ok then setMsg("Signed in as "..acct.name,colors.green) else setMsg(tostring(err),colors.red) end
      end,colors.blue,colors.white)
      btn(bx2,y,"Sign up",function()
        local ok,err=signUpUser()
        if ok then setMsg("Account created: "..acct.name,colors.green) else setMsg(tostring(err),colors.red) end
      end,colors.green,colors.white)
    else
      T(2,y,"Rate:",colors.black)
      local sx=8
      for s=1,5 do
        local st=s
        local on=(s<=draftStars)
        T(sx,y,"*",on and colors.orange or colors.gray,colors.lightGray)
        hit(sx,y,1,function() draftStars=st end)
        sx=sx+2
      end
      btn(sx+1,y,"Add comment",function()
        local txt=ask("Comment ("..draftStars.." stars):","")
        if txt and txt~="" then
          setMsg("Posting review...",colors.gray) draw()
          local ok,perr=postReview(e,draftStars,txt)
          if ok then setMsg("Review posted!",colors.green) else setMsg(tostring(perr),colors.red) end
        end
      end,colors.blue,colors.white)
    end
  end)
  local revs=reviewsFor(id)
  addRow(function(y) T(2,y,"Reviews ("..#revs..")",colors.blue) end)
  if #revs==0 then
    addRow(function(y) T(2,y,"No comments yet. Be the first!",colors.gray) end)
  else
    for _,rv in ipairs(revs) do
      local st=tonumber(rv.stars) or 5
      local hdr=starsStr(st).."  "..tostring(rv.user or "User")
      addRow(function(y)
        T(2,y,starsStr(st),colors.orange)
        T(8,y,clip(tostring(rv.user or "User"),W-9),colors.black)
      end)
      for _,cl in ipairs(wrap(rv.text or "",W-4)) do
        local cline=cl
        addRow(function(y) T(3,y,cline,colors.gray) end)
      end
    end
  end
  local topY,vis=5,math.max(1,H-6)
  local maxsc=math.max(0,#rows-vis)
  if scroll>maxsc then scroll=maxsc end
  for i=1,vis do
    local fn=rows[scroll+i]
    if fn then fn(topY+i-1) end
  end
  if #rows>vis then T(W,topY,"^",colors.gray) T(W,H-1,"v",colors.gray) end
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
  T(2,4,"NovaOS version: "..localVer())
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
local function drawAccount()
  T(2,4,"NovaOS Account",colors.blue)
  if isSignedIn() then
    T(2,6,"Signed in as: "..tostring(acct.name),colors.green)
    T(2,7,"Your name is used for Store reviews & Messenger.",colors.gray)
    btn(2,9,"Sign out",function()
      signOutUser()
      setMsg("Signed out",colors.gray)
    end,colors.red,colors.white)
  else
    T(2,6,"Not signed in.",colors.red)
    T(2,7,"To write comments or send messages, sign in account.",colors.gray)
    local bx=btn(2,9,"Sign in",function()
      local ok,err=signInUser()
      if ok then setMsg("Signed in as "..acct.name,colors.green) else setMsg(tostring(err),colors.red) end
    end,colors.blue,colors.white)
    btn(bx,9,"Sign up",function()
      local ok,err=signUpUser()
      if ok then setMsg("Account created: "..acct.name,colors.green) else setMsg(tostring(err),colors.red) end
    end,colors.green,colors.white)
  end
end

local TABS_L={{"home","Home"},{"apps","Apps"},{"games","Games"},{"library","Library"},{"account","Account"},{"system","Updates"},{"settings","Settings"}}
local TABS_M={{"home","Home"},{"apps","Apps"},{"games","Games"},{"library","Mine"},{"account","Acct"},{"system","Upd"},{"settings","Cfg"}}
local TABS_S={{"home","Home"},{"apps","App"},{"games","Game"},{"library","Lib"},{"account","User"},{"system","Upd"},{"settings","Cfg"}}

draw=function()
  hits={}
  term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
  T(1,1,string.rep(" ",W),colors.white,colors.blue)
  T(2,1,"* NovaOS Store",colors.cyan,colors.gray)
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
  elseif tab=="account" then drawAccount()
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
DATA["phone/apps/store.lua"]=[=====[
-- WebOS Play (Google Play style store for the phone) + System Updater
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
local syncTopic,parseNtfyRevs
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
local function rescan() if _G.phone_rescan then pcall(_G.phone_rescan) end end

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
    ["User-Agent"]="WebOS-Play",["Content-Type"]="application/json",["X-GitHub-Api-Version"]="2022-11-28"}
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

-- owner: remove an app from store.db on GitHub
local function unpublish(id)
  if not ghOk() then return nil,"Set GitHub user + repo in Settings" end
  if not tokenSet() then return nil,"No GitHub token (Settings tab)" end
  local br=cfg.branch or "main"
  local body,err,_,eb=fetch(apiUrl().."?ref="..urlenc(br),"GET",ghHeaders())
  if not body then return nil,ghError(err,eb) end
  local sha=body:match('"sha"%s*:%s*"(%x+)"')
  local c=body:match('"content"%s*:%s*"([^"]*)"')
  local db=c and textutils.unserialize(b64dec(c))
  if type(db)~="table" or type(db.apps)~="table" or not sha then return nil,"Cannot read store.db" end
  local found
  for i,a in ipairs(db.apps) do if cleanId(a.id)==id then found=i end end
  if not found then return nil,"That app is not in the store" end
  local name=db.apps[found].name or id
  table.remove(db.apps,found)
  local json='{"message":"'..jesc("Remove "..tostring(name))..'","content":"'..b64enc(textutils.serialize(db))..'","sha":"'..sha..'","branch":"'..jesc(br)..'"}'
  local r,err2,_,eb2=fetch(apiUrl(),"PUT",ghHeaders(),json,40)
  if not r then return nil,ghError(err2,eb2) end
  return true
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
  remoteRevs=(type(t.reviews)=="table") and t.reviews or {}
  local tp=syncTopic()
  if tp then
    local nb=fetch("https://ntfy.sh/"..urlenc(tp).."/json?poll=1&since=all","GET",{["User-Agent"]="WebOS-Store"},nil,10)
    if nb then parseNtfyRevs(nb) end
  end
  return t.apps
end

-- latest WebOS release: version, download url, source label
local function latestRelease()
  if ghOk() then
    local h={["User-Agent"]="WebOS-Play",Accept="application/vnd.github+json"}
    if tokenSet() then h.Authorization="Bearer "..cfg.token end
    local body,err,code,eb=fetch("https://api.github.com/repos/"..cfg.user.."/"..cfg.repo.."/releases/latest","GET",h)
    if body then
      local tag=body:match('"tag_name"%s*:%s*"([^"]+)"')
      local ver=tag and tag:match("%d+%.%d[%d%.]*")
      local label="Release "..tostring(tag)
      if not ver then
        local rname=body:match('"tag_name".-"name"%s*:%s*"([^"]*)"')
        ver=rname and rname:match("%d+%.%d[%d%.]*")
        if ver then label="Release "..rname end
      end
      if not ver then
        local vurl=body:match('"browser_download_url"%s*:%s*"([^"]*version%.txt)"')
        if vurl then
          local vb=fetch(vurl,"GET")
          ver=vb and vb:match("%d+%.%d[%d%.]*")
          if ver then label="Release version.txt" end
        end
      end
      if ver then
        local url=body:match('"browser_download_url"%s*:%s*"([^"]*install%.lua)"')
        return ver,url or ("https://github.com/"..cfg.user.."/"..cfg.repo.."/releases/latest/download/install.lua"),label
      end
      return nil,"No version found: name the release like 4.3.3"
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
    local b,err=fetch("https://ntfy.sh/"..urlenc(tp).."/json?poll=1&since=all","GET",{["User-Agent"]="WebOS-Play"},nil,25)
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


-- ================================================================ Play style UI
local ACC=colors.green
local CW=W-2
local scr,stack,lastMain="home",{},"home"
local catalog,cerr=nil,nil
local msg,msgc="",colors.gray
local query=""
local scroll,maxScroll=0,0
local sel=nil
local hits={}
local sys={remote=nil,url=nil,src=nil,done=false}
local submitted,review,inbox=nil,nil,{items={}}
local down,tmr=nil,nil
local cTop,cBot,oy=1,H,0
local draw
local MAIN={home=true,games=true,apps=true,library=true,search=true}

local function setMsg(s,c) msg=s or "" msgc=c or colors.gray end
local function clip(s,n)
  s=tostring(s)
  if n<=0 then return "" end
  if #s>n then return s:sub(1,math.max(0,n-1)).."~" end
  return s
end
local function padr(s,n) s=clip(s,n) return s..string.rep(" ",n-#s) end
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

-- drawing: y is a "virtual" row, the scroll offset is subtracted and the result is clipped to the content area
local function T(x,y,s,fg,bg)
  local sy=y-oy
  if sy<cTop or sy>cBot or x>W or x<1 then return end
  term.setCursorPos(x,sy) term.setBackgroundColor(bg or colors.white) term.setTextColor(fg or colors.black)
  term.write(clip(s,W-x+1))
end
local function hit(x,y,w,h,fn)
  local y1,y2=y-oy,y-oy+(h or 1)-1
  if y1<cTop then y1=cTop end
  if y2>cBot then y2=cBot end
  if y2>=y1 then hits[#hits+1]={x,y1,w,y2-y1+1,fn} end
end
local function btn(x,y,label,fn,bg,fg)
  T(x,y," "..label.." ",fg or colors.white,bg or ACC)
  hit(x,y,#label+2,1,fn)
  return x+#label+3
end
local function wbtn(x,y,w,label,fn,bg,fg,h)
  h=h or 1
  local lab=clip(label,w-2)
  local s=string.rep(" ",math.floor((w-#lab)/2))..lab
  s=s..string.rep(" ",w-#s)
  for r=0,h-1 do
    if r==math.floor((h-1)/2) then T(x,y+r,s,fg or colors.white,bg or ACC)
    else T(x,y+r,string.rep(" ",w),fg or colors.white,bg or ACC) end
  end
  hit(x,y,w,h,fn)
end
local function ctr(x,y,w,s,fg,bg)
  s=clip(s,w)
  T(x,y,string.rep(" ",w),fg,bg)
  T(x+math.floor((w-#s)/2),y,s,fg,bg)
end

local ICOL={colors.blue,colors.green,colors.purple,colors.red,colors.cyan,colors.magenta,colors.brown,colors.orange}
local function icolor(e)
  local id=tostring(e.id or e.name or "x") local n=0
  for i=1,#id do n=n+id:byte(i) end
  return ICOL[n%#ICOL+1]
end
local function icon(x,y,e,w,h,col)
  w=w or 4 h=h or 2
  local bg=col or icolor(e)
  for r=0,h-1 do T(x,y+r,string.rep(" ",w),colors.white,bg) end
  local l=(tostring(e.name or e.id or "?"):sub(1,1)):upper()
  T(x+math.floor((w-1)/2),y+math.floor(h/2),l,colors.white,bg)
end

-- ---------------------------------------------------------------- catalog helpers
local function rid(e) return cleanId(e.id) end
local function regSorted()
  local l={}
  for id,r in pairs(reg) do l[#l+1]={id=id,name=r.name or id,ver=r.ver,author=r.author,pb=r.pb,desc=r.desc,cat=r.cat} end
  table.sort(l,function(a,b) return tostring(a.name):lower()<tostring(b.name):lower() end)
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
local function stateOf(e)
  if reg[rid(e)] then return hasUpdate(e) and "update" or "installed" end
  return "get"
end
local function filtered(kind,q)
  local out={}
  if not catalog then return out end
  q=tostring(q or ""):lower()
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

-- ---------------------------------------------------------------- app actions
local function install(e)
  local id=rid(e)
  if id=="" or (not e.pb and not e.file and not e.url) then return false,"Bad catalog entry" end
  if (fs.exists("/apps/"..id..".lua") or fs.exists("/phone/apps/"..id..".lua")) and not reg[id] then
    return false,"Name clashes with a built-in app"
  end
  setMsg("Downloading "..tostring(e.name).."...",colors.gray) draw()
  local dlUrl=e.url or (e.file and raw(e.file)) or ("https://pastebin.com/raw/"..tostring(e.pb))
  local body,err=fetch(dlUrl,"GET")
  if not body then return false,"Download failed: "..tostring(err) end
  local fn,cerr2=load(body,"="..id)
  if not fn then return false,"Not a valid Lua program: "..tostring(cerr2):sub(1,40) end
  if not fs.exists("/apps") then fs.makeDir("/apps") end
  if not wr("/apps/"..id..".lua",body) then return false,"Cannot write /apps/"..id..".lua" end
  reg[id]={name=e.name,ver=tonumber(e.ver) or 1,author=e.author,pb=e.pb,file=e.file,url=e.url,desc=e.desc,cat=normCat(e.cat)}
  saveReg() rescan()
  return true
end
local function remove(id)
  pcall(fs.delete,"/apps/"..id..".lua")
  reg[id]=nil saveReg() rescan()
end
local function openApp(id)
  if _G.phone_launch then _G.phone_launch(id) end
end
local function act(e)
  local id=rid(e)
  if reg[id] and not hasUpdate(e) then openApp(id) return end
  local upd=reg[id]~=nil
  local ok,err=install(e)
  if ok then setMsg(tostring(e.name)..(upd and " updated" or " installed"),colors.green) else setMsg(err,colors.red) end
end
local function refresh()
  setMsg("Loading store...",colors.gray) draw()
  catalog,cerr=loadCatalog()
  if catalog then setMsg("",colors.gray) scroll=0 else setMsg(cerr,colors.red) end
end

-- ---------------------------------------------------------------- navigation
local function go(name) stack[#stack+1]={scr,scroll} scr=name scroll=0 setMsg("") end
local function back()
  local t=table.remove(stack)
  if t then scr=t[1] scroll=t[2] else scr="home" scroll=0 end
  setMsg("")
end
local function tab(name) scr=name stack={} scroll=0 query="" lastMain=name setMsg("") end
local ACCTF,ACCTS="/.webos_account","/.webos_accounts"
local acct=rdt(ACCTF)
local function saveAcct()
  wrt(ACCTF,acct)
  if type(acct)=="table" and acct.signedIn and type(acct.name)=="string" and acct.name~="" then
    local ps=rdt("/.phone_settings") or {}
    ps.name=acct.name:sub(1,20)
    wrt("/.phone_settings",ps)
    os.queueEvent("phone_settings")
  end
end
local function isSignedIn() return type(acct)=="table" and acct.signedIn==true and type(acct.name)=="string" and acct.name~="" end
local function hashPw(u,p)
  local s=tostring(u):lower()..":"..tostring(p)
  local h1,h2=5381,52711
  for i=1,#s do local c=s:byte(i) h1=(h1*33+c)%4294967296 h2=(h2*131+c+h1)%4294967296 end
  return string.format("%08x%08x",h1,h2)
end
syncTopic=function()
  return topicOf() or ("webos-"..cleanId(cfg.user or "Moaz1kingXG").."-"..cleanId(cfg.repo or "webos"))
end
local function syncAccounts()
  local db=rdt(ACCTS)
  local tp=syncTopic()
  if tp then
    local b=fetch("https://ntfy.sh/"..urlenc(tp).."/json?poll=1&since=all","GET",{["User-Agent"]="WebOS-Store"},nil,20)
    if type(b)=="string" then
      for line in b:gmatch('WOSACC|[^"\\]+') do
        local f={}
        for part in (line:sub(8).."|"):gmatch("([^|]*)|") do f[#f+1]=part end
        local k,nm,pw=f[1],f[2],f[3]
        if k and k~="" and nm and nm~="" and pw and pw~="" and not db[k] then
          db[k]={name=nm,pw=pw}
        end
      end
    end
  end
  if repoOk() then
    local body=fetch(raw(DBFILE),"GET",nil,nil,10)
    if type(body)=="string" then
      local t=textutils.unserialize(body)
      if type(t)=="table" and type(t.accounts)=="table" then
        for k,v in pairs(t.accounts) do
          if type(k)=="string" and type(v)=="table" and v.name and v.pw and not db[k] then db[k]=v end
        end
      end
    end
  end
  wrt(ACCTS,db)
  return db
end
local function pushAccount(k,rec)
  local tp=syncTopic()
  if tp then
    local line=table.concat({"WOSACC",k,nopipe(rec.name),rec.pw},"|")
    fetch("https://ntfy.sh/"..urlenc(tp),"POST",{["Title"]="WebOS account"},line,20)
  end
  if ghOk() and tokenSet() then
    local br=cfg.branch or "main"
    local body,err,code=fetch(apiUrl().."?ref="..urlenc(br),"GET",ghHeaders())
    local db,sha={apps={}},nil
    if body then
      sha=body:match('"sha"%s*:%s*"(%x+)"')
      local c=body:match('"content"%s*:%s*"([^"]*)"')
      if c then local t=textutils.unserialize(b64dec(c)) if type(t)=="table" and type(t.apps)=="table" then db=t end end
    end
    if type(db)=="table" then
      db.accounts=type(db.accounts)=="table" and db.accounts or {}
      db.accounts[k]=rec
      local json='{"message":"'..jesc("Register "..rec.name)..'","content":"'..b64enc(textutils.serialize(db))..'"'
        ..(sha and (',"sha":"'..sha..'"') or "")..',"branch":"'..jesc(br)..'"}'
      fetch(apiUrl(),"PUT",ghHeaders(),json,20)
    end
  end
end
local function signUpUser()
  local nm=ask("New username (no spaces):","")
  if not nm or not nm:match("%S") then return false,"Cancelled" end
  nm=nm:match("^%s*(.-)%s*$"):gsub("|","")
  if nm:find("%s") then return false,"No spaces allowed in username" end
  local pw=ask("Create password:","","*")
  if not pw or pw=="" then return false,"Password required" end
  setMsg("Checking username...",colors.gray) draw()
  local db=syncAccounts()
  local k=nm:lower()
  if db[k] then return false,"Account '"..nm.."' already exists. Use Sign in." end
  local rec={name=nm,pw=hashPw(k,pw)}
  db[k]=rec
  wrt(ACCTS,db)
  setMsg("Saving account...",colors.gray) draw()
  pushAccount(k,rec)
  acct={signedIn=true,name=nm}
  saveAcct()
  cfg.author=nm saveCfg()
  return true
end
local function signInUser()
  local nm=ask("Username:","")
  if not nm or not nm:match("%S") then return false,"Cancelled" end
  nm=nm:match("^%s*(.-)%s*$")
  local pw=ask("Password:","","*")
  if not pw or pw=="" then return false,"Password required" end
  local k=nm:lower()
  local db=rdt(ACCTS)
  if not db[k] then
    setMsg("Checking accounts...",colors.gray) draw()
    db=syncAccounts()
  end
  local rec=db[k]
  if not rec then return false,"Username not found! Use Sign up." end
  if hashPw(k,pw)~=rec.pw then return false,"Wrong password!" end
  acct={signedIn=true,name=rec.name}
  saveAcct()
  cfg.author=rec.name saveCfg()
  return true
end
local function signOutUser()
  acct={}
  saveAcct()
end
parseNtfyRevs=function(body)
  if type(body)~="string" then return end
  for line in body:gmatch('WOSREV|[^"\\]+') do
    local f={}
    for part in (line:sub(8).."|"):gmatch("([^|]*)|") do f[#f+1]=part end
    local id,st,usr,txt=cleanId(f[1]),tonumber(f[2]),f[3],f[4]
    if id~="" and st and usr and usr~="" and txt and txt~="" then
      remoteRevs[id]=remoteRevs[id] or {}
      local dup=false
      for _,r in ipairs(remoteRevs[id]) do
        if r.user==usr and tonumber(r.stars)==st and r.text==txt then dup=true break end
      end
      if not dup then table.insert(remoteRevs[id],1,{user=usr,stars=math.max(1,math.min(5,st)),text=txt,t=0}) end
    end
  end
end
local REVF="/.webos_store_reviews"
local localRevs=rdt(REVF)
local remoteRevs={}
local draftStars=5
local function saveRevs() wrt(REVF,localRevs) end
local function reviewsFor(id)
  local out,seen={},{}
  local function addList(lst)
    if type(lst)~="table" then return end
    for _,r in ipairs(lst) do
      if type(r)=="table" and tonumber(r.stars) then
        local k=tostring(r.user or "").."|"..tostring(r.stars).."|"..tostring(r.text or "")
        if not seen[k] then seen[k]=true out[#out+1]=r end
      end
    end
  end
  addList(remoteRevs[id])
  addList(localRevs[id])
  return out
end
local function ratingStats(id)
  local list=reviewsFor(id)
  if #list==0 then return 0,0 end
  local sum=0
  for _,r in ipairs(list) do sum=sum+math.max(1,math.min(5,tonumber(r.stars) or 5)) end
  return math.floor((sum/#list)*10+0.5)/10,#list
end
local function starsStr(avg)
  local n=math.floor(avg+0.5)
  return string.rep("*",n)..string.rep(".",5-n)
end
local function postReview(e,stars,text)
  if not isSignedIn() then return false,"To write, sign in account" end
  local id=rid(e)
  local user=tostring(acct.name)
  stars=math.max(1,math.min(5,tonumber(stars) or 5))
  text=tostring(text or ""):gsub("%c"," ")
  local entry={user=user,stars=stars,text=text,t=os.time()}
  localRevs[id]=localRevs[id] or {}
  table.insert(localRevs[id],1,entry)
  saveRevs()
  if ghOk() and tokenSet() then
    local br=cfg.branch or "main"
    local body,err,code,eb=fetch(apiUrl().."?ref="..urlenc(br),"GET",ghHeaders())
    local db,sha={apps={}},nil
    if body then
      sha=body:match('"sha"%s*:%s*"(%x+)"')
      local c=body:match('"content"%s*:%s*"([^"]*)"')
      if c then local t=textutils.unserialize(b64dec(c)) if type(t)=="table" and type(t.apps)=="table" then db=t end end
    end
    if type(db)=="table" then
      db.reviews=type(db.reviews)=="table" and db.reviews or {}
      db.reviews[id]=type(db.reviews[id])=="table" and db.reviews[id] or {}
      table.insert(db.reviews[id],1,entry)
      remoteRevs=db.reviews
      local json='{"message":"'..jesc("Review "..tostring(e.name or id))..'","content":"'..b64enc(textutils.serialize(db))..'"'
        ..(sha and (',"sha":"'..sha..'"') or "")..',"branch":"'..jesc(br)..'"}'
      fetch(apiUrl(),"PUT",ghHeaders(),json,40)
    end
  elseif syncTopic() then
    local line=table.concat({"WOSREV",id,tostring(stars),nopipe(user),nopipe(text)},"|")
    fetch("https://ntfy.sh/"..urlenc(syncTopic()),"POST",{["Title"]="WebOS review"},line,15)
  end
  return true
end
local function openDetail(e) sel=e draftStars=5 go("detail") end

local function ask(prompt,default,mask)
  term.setBackgroundColor(colors.lightGray) term.setTextColor(colors.gray)
  term.setCursorPos(1,H-1) term.clearLine() term.write(" "..clip(prompt,W-1))
  term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
  term.setCursorPos(1,H) term.clearLine() term.write("> ")
  term.setCursorBlink(true)
  local r=read(mask,nil,nil,default)
  term.setCursorBlink(false)
  return r
end
local function askSearch()
  local v=ask("Search apps and games:",query)
  query=v or ""
  scroll=0
  if query~="" then
    if scr~="search" then
      if MAIN[scr] then lastMain=scr end
      stack={} scr="search"
    end
  elseif scr=="search" then
    scr=lastMain
  end
end

-- ---------------------------------------------------------------- file picker / owner tools
local function pickFile()
  local dir,sc="/",0
  oy=0 cTop,cBot=1,H
  while true do
    W,H=term.getSize() cBot=H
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
    term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
    T(1,1,padr(" Choose a .lua file",W),colors.white,ACC)
    T(1,2,padr(" "..dir,W),colors.gray,colors.lightGray)
    for i=1,rows do
      local it=items[sc+i]
      if it then T(2,2+i,clip((it[2] and "[+] " or "    ")..it[1],W-2),it[2] and ACC or colors.black,colors.white) end
    end
    T(2,H," Cancel ",colors.black,colors.lightGray)
    T(W-6,H," ^ ",ACC,colors.lightGray) T(W-3,H," v ",ACC,colors.lightGray)
    local e,a,b,c=os.pullEvent()
    if e=="mouse_click" then
      if c==H then
        if b>=2 and b<=9 then return nil
        elseif b>=W-6 and b<=W-4 then sc=math.max(0,sc-3)
        elseif b>=W-3 then sc=math.min(maxsc,sc+3) end
      else
        local it=items[sc+(c-2)]
        if it and c>=3 and c<=H-2 then
          if it[1]==".." then dir=fs.getDir(dir) if dir=="" then dir="/" end
          elseif it[2] then dir=fs.combine(dir,it[1])
          else return fs.combine(dir,it[1]) end
          sc=0
        end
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
  if (fs.exists("/apps/"..id..".lua") or fs.exists("/phone/apps/"..id..".lua")) and not reg[id] then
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
    local manual=ask("Upload failed. Pastebin code:","")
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
    setMsg("Pastebin "..pb.." ok, not in store: "..tostring(perr2),colors.red)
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
  go("submitted")
  setMsg(sent and "Submitted!" or "Uploaded. Send the code to the owner",sent and colors.green or colors.gray)
end

-- owner: review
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
  if (fs.exists("/apps/"..p.id..".lua") or fs.exists("/phone/apps/"..p.id..".lua")) and not reg[p.id] then
    setMsg("'"..p.id.."' is a built-in app name",colors.red) return
  end
  local flags,seen={},{}
  for _,fl in ipairs(FLAGS) do
    if code:find(fl[1],1,true) and not seen[fl[2]] then seen[fl[2]]=true flags[#flags+1]=fl[2] end
  end
  local lines={}
  for l in (code.."\n"):gmatch("([^\n]*)\n") do lines[#lines+1]=(l:gsub("\r",""):gsub("\t","  ")) end
  review={e={id=p.id,name=p.name,desc=p.desc or "",author=p.author,pb=p.pb,cat=normCat(p.cat)},code=code,flags=flags,lines=lines,from=from}
  go("review")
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
  if err then setMsg(#out.." pending ("..err..")",colors.gray) else setMsg(#out.." pending submission(s)",colors.gray) end
end

local function openInbox()
  go("inbox")
  fetchInbox()
end

local function finishReview(mark)
  local pb=review.e.pb
  if mark then done[pb]=true saveDone() pend[pb]=nil wrt(PENDF,pend) end
  for i=#inbox.items,1,-1 do if inbox.items[i].pb==pb then table.remove(inbox.items,i) end end
  review=nil
  back()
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

-- ---------------------------------------------------------------- system update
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
  if newer(ver,localVer()) then setMsg("Update available: "..ver,colors.green)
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

-- ---------------------------------------------------------------- list pieces
local function card(x,y,w,e)
  hit(x,y,w,5,function() openDetail(e) end)
  icon(x+math.floor((w-4)/2),y,e,4,2)
  local lines=wrap(e.name or e.id,w-1)
  if #lines==0 then lines={tostring(e.id)} end
  for i=1,2 do
    local n=lines[i]
    if n then
      if i==2 and lines[3] then n=n.."~" end
      n=clip(n,w-1)
      T(x+math.floor((w-#n)/2),y+1+i,n,colors.black)
    end
  end
  local st=stateOf(e)
  local tag,fg=catLabel(e),colors.gray
  if st=="installed" then tag,fg="Open",ACC elseif st=="update" then tag,fg="Update",colors.orange end
  tag=clip(tag,w-1)
  T(x+math.floor((w-#tag)/2),y+4,tag,fg)
end

local function drawItems(items,y)
  for _,e in ipairs(items) do
    hit(2,y,CW,3,function() openDetail(e) end)
    icon(2,y,e,4,2)
    T(7,y,clip(e.name or e.id,W-7),colors.black)
    T(7,y+1,clip(catLabel(e).." - "..tostring(e.author or "?"),W-7),colors.gray)
    local st=stateOf(e)
    local bx
    if st=="installed" then bx=btn(7,y+2,"Open",function() act(e) end,colors.lightGray,ACC)
    else bx=btn(7,y+2,st=="update" and "Update" or "Install",function() act(e) end,ACC,colors.white) end
    local avg,rc=ratingStats(rid(e))
    T(bx,y+2,rc>0 and ("*"..avg.." v"..tostring(e.ver or 1)) or ("v"..tostring(e.ver or 1)),rc>0 and colors.orange or colors.gray)
    y=y+4
  end
  return y
end

local function notLoaded(y)
  T(2,y,"Can't load the store",colors.black) y=y+1
  for _,l in ipairs(wrap(tostring(cerr or "Loading..."),CW)) do T(2,y,l,colors.red) y=y+1 end
  y=y+1
  btn(2,y,"Retry",function() refresh() end,ACC,colors.white)
  return y+2
end

-- ---------------------------------------------------------------- screens
local function drawHome()
  local y=cTop
  if not catalog then return notLoaded(y) end
  if #catalog==0 then
    T(2,y+1,"The store is empty.",colors.gray)
    return y+3
  end
  local f=catalog[#catalog]
  local bg=icolor(f)
  for r=0,4 do T(2,y+r,string.rep(" ",CW),colors.white,bg) end
  T(3,y,"Featured",colors.white,bg)
  T(3,y+1,clip(f.name or f.id,CW-2),colors.white,bg)
  T(3,y+2,clip(tostring(f.desc or ""),CW-2),colors.white,bg)
  hit(2,y,CW,5,function() openDetail(f) end)
  local st=stateOf(f)
  local lab=(st=="get") and "Install" or ((st=="update") and "Update" or "Open")
  T(3,y+4," "..lab.." ",bg,colors.white)
  hit(3,y+4,#lab+2,1,function() act(f) end)
  y=y+6
  local cols=math.max(2,math.floor((W-2)/8))
  local cw=math.floor((W-2)/cols)
  local function sect(title,list,more)
    if #list==0 then return end
    T(2,y,title,colors.black)
    T(W-3,y,">",ACC)
    hit(W-8,y,8,1,more)
    y=y+1
    for i=1,math.min(cols,#list) do card(2+(i-1)*cw,y,cw,list[i]) end
    y=y+6
  end
  local newest={}
  for i=#catalog-1,1,-1 do newest[#newest+1]=catalog[i] end
  sect("New & updated",newest,function() tab("apps") end)
  sect("Top games",filtered("games"),function() tab("games") end)
  sect("Top apps",filtered("apps"),function() tab("apps") end)
  return y
end

local function drawListScreen(kind)
  local y=cTop
  if not catalog then return notLoaded(y) end
  local items=filtered(kind,(kind=="search") and query or "")
  if kind=="search" then items=filtered("all",query) end
  if #items==0 then
    T(2,y+1,(#catalog==0) and "The store is empty." or "Nothing found.",colors.gray)
    return y+3
  end
  return drawItems(items,y)
end

local function drawLibrary()
  local y=cTop
  -- WebOS system row
  local lv=localVer()
  hit(2,y,CW,3,function() go("system") end)
  icon(2,y,{name="N",id="novaos"},4,2,colors.blue)
  T(7,y,"NovaOS System",colors.black)
  T(7,y+1,"Version "..lv,colors.gray)
  if sys.remote and newer(sys.remote,lv) then
    btn(7,y+2,"Update to "..sys.remote,function() go("system") end,ACC,colors.white)
  else
    btn(7,y+2,"Check",function() go("system") checkUpdate() end,colors.lightGray,ACC)
  end
  y=y+4
  local ups,ins={},{}
  for _,r in ipairs(regSorted()) do
    local ce=catEntry(r.id)
    if ce and hasUpdate(ce) then ups[#ups+1]=ce else ins[#ins+1]=ce or r end
  end
  if #ups>0 then
    T(2,y,"Updates ("..#ups..")",colors.black)
    btn(W-12,y,"Update all",function()
      for _,e in ipairs(ups) do
        local ok,err=install(e)
        if not ok then setMsg(err,colors.red) return end
      end
      setMsg("All apps updated",colors.green)
    end,ACC,colors.white)
    y=y+2
    y=drawItems(ups,y)
  end
  T(2,y,"Installed ("..#ins..")",colors.black) y=y+2
  if #ins==0 then
    T(2,y,(#ups>0) and "Nothing else installed." or "Nothing installed yet.",colors.gray)
    T(2,y+1,"Browse Home to find apps.",colors.gray)
    return y+3
  end
  return drawItems(ins,y)
end

local function drawDetail()
  local e=sel
  if not e then return cTop end
  local id=rid(e)
  local y=cTop+1
  icon(2,y,e,6,3)
  T(9,y,clip(e.name or e.id,W-10),colors.black)
  T(9,y+1,clip(tostring(e.author or "?"),W-10),ACC)
  T(9,y+2,clip(catLabel(e)..(reg[id] and " - Installed" or ""),W-10),colors.gray)
  y=y+4
  local bw=CW
  local st=stateOf(e)
  if st=="get" then
    wbtn(2,y,bw,"Install",function() act(e) end,ACC,colors.white,3)
  else
    local half=math.floor((bw-1)/2)
    wbtn(2,y,half,"Uninstall",function()
      remove(id) setMsg("Removed "..tostring(e.name),colors.gray)
    end,colors.lightGray,colors.red,3)
    if st=="update" then
      wbtn(3+half,y,bw-half-1,"Update",function() act(e) end,ACC,colors.white,3)
    else
      wbtn(3+half,y,bw-half-1,"Open",function() act(e) end,ACC,colors.white,3)
    end
  end
  y=y+4
  if st=="update" then
    wbtn(2,y,bw,"Open",function() openApp(id) end,colors.lightGray,ACC,1)
    y=y+2
  end
  -- stat boxes
  local avg,rc=ratingStats(id)
  local c3=math.floor(CW/3)
  local vals={rc>0 and (avg.."*") or "--","v"..tostring(e.ver or 1),(e.cat=="game") and "Game" or "App"}
  local labs={rc.." rev"..(rc==1 and "" or "s"),"Version","Type"}
  for i=1,3 do
    local x=2+(i-1)*c3
    local w=(i==3) and (CW-2*c3) or c3
    ctr(x,y,w,vals[i],(i==1 and rc>0) and colors.orange or colors.black,colors.white)
    ctr(x,y+1,w,labs[i],colors.gray,colors.white)
    if i>1 then T(x,y,"|",colors.lightGray) T(x,y+1,"|",colors.lightGray) end
  end
  y=y+3
  T(2,y,"About this app",colors.black) y=y+1
  for _,l in ipairs(wrap((e.desc and e.desc~="") and e.desc or "No description.",CW)) do T(2,y,l,colors.gray) y=y+1 end
  y=y+1
  T(2,y,"Developer",colors.black) y=y+1
  T(2,y,clip(tostring(e.author or "?"),CW),colors.gray) y=y+2
  if e.pb then
    T(2,y,"Source",colors.black) y=y+1
    T(2,y,clip("pastebin.com/"..tostring(e.pb),CW),colors.gray) y=y+2
  end
  T(2,y,"Rate & Review",colors.black) y=y+1
  if not isSignedIn() then
    T(2,y,"To write, sign in account",colors.red) y=y+1
    local hw=math.floor((CW-1)/2)
    wbtn(2,y,hw,"Sign in",function()
      local ok,err=signInUser()
      if ok then setMsg("Signed in as "..acct.name,colors.green) else setMsg(tostring(err),colors.red) end
    end,ACC,colors.white,1)
    wbtn(3+hw,y,CW-hw-1,"Sign up",function()
      local ok,err=signUpUser()
      if ok then setMsg("Account created: "..acct.name,colors.green) else setMsg(tostring(err),colors.red) end
    end,colors.green,colors.white,1)
    y=y+2
  else
    local sx=2
    for s=1,5 do
      local st=s
      local on=(s<=draftStars)
      T(sx,y," * ",on and colors.orange or colors.gray,colors.lightGray)
      hit(sx,y,3,1,function() draftStars=st end)
      sx=sx+4
    end
    y=y+2
    wbtn(2,y,CW,"Write a comment ("..draftStars.."*)",function()
      local txt=ask("Comment ("..draftStars.." stars):","")
      if txt and txt~="" then
        setMsg("Posting...",colors.gray) draw()
        local ok,perr=postReview(e,draftStars,txt)
        if ok then setMsg("Review posted!",colors.green) else setMsg(tostring(perr),colors.red) end
      end
    end,ACC,colors.white,1)
    y=y+2
  end
  local revs=reviewsFor(id)
  T(2,y,"Comments ("..#revs..")",colors.black) y=y+1
  if #revs==0 then
    T(2,y,"No comments yet.",colors.gray) y=y+2
  else
    for _,rv in ipairs(revs) do
      local st=tonumber(rv.stars) or 5
      T(2,y,starsStr(st),colors.orange)
      T(8,y,clip(tostring(rv.user or "User"),CW-6),colors.black)
      y=y+1
      for _,cl in ipairs(wrap(rv.text or "",CW)) do T(2,y,cl,colors.gray) y=y+1 end
      y=y+1
    end
  end
  if tokenSet() and catEntry(id) then
    wbtn(2,y,bw,"Delete from store",function()
      local v=ask("Type YES to delete from the store:","")
      if v and v:upper()=="YES" then
        setMsg("Deleting...",colors.gray) draw()
        local ok,err=unpublish(id)
        if ok then
          for i=#catalog,1,-1 do if rid(catalog[i])==id then table.remove(catalog,i) end end
          back()
          setMsg("Deleted "..tostring(e.name).." from the store",colors.green)
        else
          setMsg(tostring(err),colors.red)
        end
      else
        setMsg("Cancelled",colors.gray)
      end
    end,colors.red,colors.white,1)
    y=y+2
  end
  return y
end

local function menuRow(y,title,sub,fn)
  hit(1,y,W-1,2,fn)
  T(2,y,clip(title,W-5),colors.black)
  T(W-2,y,">",colors.gray)
  T(2,y+1,clip(sub,W-3),colors.gray)
  return y+3
end

local function drawAccount()
  local y=cTop+1
  local nm=isSignedIn() and acct.name or "Guest"
  icon(2,y,{name=nm,id="acct"},6,3,isSignedIn() and colors.blue or colors.gray)
  T(9,y,clip(nm,W-10),colors.black)
  T(9,y+1,clip("NovaOS ("..localVer()..")",W-10),colors.gray)
  T(9,y+2,isSignedIn() and (tokenSet() and "Signed in (Owner)" or "Signed in") or "Not signed in",isSignedIn() and ACC or colors.red)
  y=y+4
  if isSignedIn() then
    y=menuRow(y,"Sign out","Sign out of "..acct.name,function()
      signOutUser() setMsg("Signed out",colors.gray)
    end)
  else
    y=menuRow(y,"Sign in","Log in to an existing account",function()
      local ok,err=signInUser()
      if ok then setMsg("Signed in as "..acct.name,colors.green) else setMsg(tostring(err),colors.red) end
    end)
    y=menuRow(y,"Sign up","Create a new account",function()
      local ok,err=signUpUser()
      if ok then setMsg("Account created: "..acct.name,colors.green) else setMsg(tostring(err),colors.red) end
    end)
  end
  y=menuRow(y,"My apps & games","Installed apps and updates",function() tab("library") end)
  y=menuRow(y,"Software Update","Check for NovaOS updates",function() go("system") checkUpdate() end)
  y=menuRow(y,"Refresh store","Reload the app catalog",function() tab("home") refresh() end)
  y=menuRow(y,"Submit an app","Send your app for review",function() submitApp() end)
  if tokenSet() then
    y=menuRow(y,"Publish an app","Add an app to the store",function() addApp() end)
    y=menuRow(y,"Review submissions","Approve apps from users",function() openInbox() end)
  end
  y=menuRow(y,"Settings","GitHub repo and tokens",function() go("settings") end)
  return y
end

local function drawSystem()
  local y=cTop+1
  icon(2,y,{name="N",id="novaos"},6,3,colors.blue)
  T(9,y,"NovaOS",colors.black)
  T(9,y+1,"Version "..localVer(),colors.gray)
  T(9,y+2,"System update",ACC)
  y=y+5
  T(2,y,"Latest release",colors.black) y=y+1
  T(2,y,clip(sys.remote and (sys.remote.." ("..tostring(sys.src)..")") or "(not checked)",CW),colors.gray) y=y+2
  T(2,y,"Source",colors.black) y=y+1
  T(2,y,clip(ghOk() and ("github.com/"..cfg.user.."/"..cfg.repo) or "not set (Settings)",CW),colors.gray) y=y+2
  wbtn(2,y,CW,"Check for updates",function() checkUpdate() end,colors.lightGray,ACC,1) y=y+2
  if sys.done then
    wbtn(2,y,CW,"Restart now",function() os.reboot() end,ACC,colors.white,3) y=y+4
  elseif sys.remote and newer(sys.remote,localVer()) then
    wbtn(2,y,CW,"Update now",function() doUpdate() end,ACC,colors.white,3) y=y+4
    T(2,y,"Your apps and settings are kept.",colors.gray) y=y+1
  end
  return y
end

local FIELDS={
  {"GitHub user","user",false,true},{"Repository","repo",false,true},{"Branch","branch",false,true},
  {"Site URL (optional)","site",false,false},{"Inbox topic (ntfy)","topic",false,false},{"GitHub token","token",true,false},
  {"Discord webhook","webhook",true,false},{"Discord bot token","dbot",true,false},{"Discord channel ID","dchan",false,false},
}
local function drawSettings()
  local y=cTop+1
  for _,f in ipairs(FIELDS) do
    local label,key,secret,required=f[1],f[2],f[3],f[4]
    local cur=cfg[key]
    local shown
    if type(cur)~="string" or cur=="" then shown="(none)"
    elseif key=="token" then shown="****"..cur:sub(-4)
    elseif secret then shown="(set)"
    else shown=cur end
    T(2,y,label,colors.gray)
    T(2,y+1,clip(shown,CW-8),colors.black)
    btn(W-7,y+1,"Edit",function()
      local v=ask(label..(required and ":" or " (empty = clear):"),secret and "" or (cur or ""),secret and "*" or nil)
      if v and v~="" then cfg[key]=v saveCfg()
      elseif v and not required then cfg[key]=nil saveCfg() end
    end,colors.lightGray,ACC)
    y=y+3
  end
  for _,l in ipairs(wrap("GitHub token: publish apps and updates (this repo only). Inbox topic: where submissions arrive (ntfy.sh). Discord is optional.",CW)) do
    T(2,y,l,colors.gray) y=y+1
  end
  return y
end

local function drawSubmitted()
  if not submitted then return cTop end
  local y=cTop+1
  T(2,y,"Your app was uploaded.",ACC) y=y+2
  if submitted.sent then
    for _,l in ipairs(wrap("The store owner got it and will review it.",CW)) do T(2,y,l,colors.gray) y=y+1 end
  else
    T(2,y,"Send this code to the store owner:",colors.gray) y=y+2
    for _,l in ipairs(chunks(submitted.line,CW)) do T(2,y,l,colors.black) y=y+1 end
  end
  y=y+1
  wbtn(2,y,CW,"Done",function() submitted=nil tab("home") end,ACC,colors.white,1)
  return y+2
end

local function drawInbox()
  local y=cTop
  local bx=btn(2,y,"Fetch",function() fetchInbox() end,ACC,colors.white)
  btn(bx,y,"Enter code",function() reviewStart() end,colors.lightGray,ACC)
  y=y+2
  local items=inbox.items
  if #items==0 then
    for _,l in ipairs(wrap(inbox.note or "No pending submissions.",CW)) do T(2,y,l,colors.gray) y=y+1 end
    return y
  end
  for _,e in ipairs(items) do
    hit(1,y,W-1,3,function() reviewLoad(e,"inbox") end)
    T(2,y,clip(tostring(e.name).." ["..catLabel(e).."]",CW),colors.black)
    T(2,y+1,clip("by "..tostring(e.author),CW),ACC)
    T(2,y+2,clip(tostring(e.desc),CW),colors.gray)
    y=y+4
  end
  return y
end

local function drawReview()
  if not review then return cTop end
  local e=review.e
  local y=cTop+1
  icon(2,y,e,6,3)
  T(9,y,clip(e.name,W-10),colors.black)
  T(9,y+1,clip(tostring(e.author),W-10),ACC)
  T(9,y+2,clip(catLabel(e).." - id "..e.id,W-10),colors.gray)
  y=y+4
  T(2,y,#review.code.." bytes, "..#review.lines.." lines",colors.gray) y=y+2
  for _,l in ipairs(wrap(e.desc~="" and e.desc or "No description.",CW)) do T(2,y,l,colors.black) y=y+1 end
  y=y+1
  if #review.flags>0 then
    for _,l in ipairs(wrap("Uses: "..table.concat(review.flags,", "),CW)) do T(2,y,l,colors.orange) y=y+1 end
  else
    T(2,y,"No risky calls found",colors.green) y=y+1
    T(2,y,"(not a guarantee)",colors.gray) y=y+1
  end
  y=y+1
  wbtn(2,y,CW,"Approve & publish",function() approve() end,ACC,colors.white,3) y=y+4
  wbtn(2,y,CW,"View code",function() go("code") end,colors.lightGray,ACC,1) y=y+2
  wbtn(2,y,CW,"Reject",function() finishReview(true) setMsg("Rejected",colors.gray) end,colors.lightGray,colors.red,1)
  return y+2
end

local function drawCode()
  if not review then return cTop end
  local y=cTop
  for i,l in ipairs(review.lines) do
    local sy=y-oy
    if sy>=cTop and sy<=cBot then
      T(1,y,string.format("%3d ",i),colors.gray)
      T(5,y,l,colors.black)
    end
    y=y+1
  end
  return y
end

-- ---------------------------------------------------------------- chrome (header, nav, snackbar, scrollbar)
local NAV={{"home","Home"},{"games","Games"},{"apps","Apps"},{"library","Library"}}
local TITLES={home="For you",games="Games",apps="Apps",library="Library"}
local INNER={detail=true,account="Account",settings="Settings",system="Software Update",inbox="Submissions",review="Review app",code="Code",submitted="Submitted"}

local function chrome()
  oy=0 cTop,cBot=1,H
  local main=MAIN[scr]
  term.setBackgroundColor(colors.white) term.setTextColor(colors.black)
  if main then
    local pw=W-6
    T(1,1,string.rep(" ",W),colors.black,colors.white)
    local label=(query~="") and query or "Search apps & games"
    T(2,1,padr(" Q "..label,pw),(query~="") and colors.black or colors.gray,colors.lightGray)
    hit(2,1,pw,1,function() askSearch() end)
    if query~="" then
      T(2+pw-3,1," x ",colors.red,colors.lightGray)
      hit(2+pw-3,1,3,1,function() query="" if scr=="search" then scr=lastMain end scroll=0 end)
    end
    local nm=tostring(cfg.author or os.getComputerLabel() or "W")
    T(W-3,1," "..nm:sub(1,1):upper().." ",colors.white,colors.blue)
    hit(W-3,1,3,1,function() go("account") end)
    T(1,2,string.rep(" ",W),colors.black,colors.white)
    local title=(scr=="search") and "Search results" or TITLES[scr] or ""
    T(2,2,clip(title,W-12),ACC,colors.white)
    T(W-8,2," Reload ",colors.gray,colors.lightGray)
    hit(W-8,2,8,1,function() refresh() end)
    for i,n in ipairs(NAV) do
      local x1=math.floor((i-1)*W/4)+1
      local x2=math.floor(i*W/4)
      local w=x2-x1+1
      local on=(scr==n[1]) or (scr=="search" and lastMain==n[1])
      local lab=clip(n[2],w)
      local s=string.rep(" ",math.floor((w-#lab)/2))..lab
      s=s..string.rep(" ",w-#s)
      T(x1,H,s,on and ACC or colors.gray,on and colors.lightGray or colors.white)
      hit(x1,H,w,1,function() tab(n[1]) end)
    end
  else
    T(1,1,string.rep(" ",W),colors.black,colors.white)
    T(1,1," < ",colors.black,colors.lightGray)
    hit(1,1,4,1,function() back() end)
    local t=INNER[scr]
    if scr=="detail" then t="" end
    if type(t)=="string" then T(5,1,clip(t,W-5),colors.black,colors.white) end
  end
  if maxScroll>0 then
    local ch=H
    local top2=(main and 3 or 2)
    local bot2=(main and H-1 or H)
    local h=bot2-top2+1
    local th=math.max(1,math.floor(h*h/(h+maxScroll)))
    local ty=top2+math.floor((h-th)*scroll/maxScroll)
    for r=top2,bot2 do T(W,r," ",colors.black,colors.lightGray) end
    for r=ty,math.min(bot2,ty+th-1) do T(W,r," ",colors.black,ACC) end
  end
  if msg~="" then
    local row=MAIN[scr] and H-1 or H
    local bg=(msgc==colors.red) and colors.red or ((msgc==colors.green) and ACC or colors.gray)
    T(1,row,padr(" "..msg,W),colors.white,bg)
    hits[#hits+1]={1,row,W,1,function() msg="" end}
  end
end

local function drawContent()
  if scr=="home" then return drawHome()
  elseif scr=="games" then return drawListScreen("games")
  elseif scr=="apps" then return drawListScreen("apps")
  elseif scr=="search" then return drawListScreen("search")
  elseif scr=="library" then return drawLibrary()
  elseif scr=="detail" then return drawDetail()
  elseif scr=="account" then return drawAccount()
  elseif scr=="system" then return drawSystem()
  elseif scr=="settings" then return drawSettings()
  elseif scr=="submitted" then return drawSubmitted()
  elseif scr=="inbox" then return drawInbox()
  elseif scr=="review" then return drawReview()
  elseif scr=="code" then return drawCode() end
  return cTop
end

draw=function()
  W,H=term.getSize()
  CW=W-2
  for pass=1,2 do
    hits={}
    term.setBackgroundColor(colors.white) term.setTextColor(colors.black) term.clear()
    local main=MAIN[scr]
    cTop=main and 3 or 2
    cBot=main and H-1 or H
    oy=scroll
    local ye=drawContent() or cTop
    maxScroll=math.max(0,ye-1-cBot)
    if scroll<=maxScroll then break end
    scroll=maxScroll
  end
  chrome()
end

-- ---------------------------------------------------------------- main
local function fire(x,y)
  for i=#hits,1,-1 do
    local h=hits[i]
    if x>=h[1] and x<=h[1]+h[3]-1 and y>=h[2] and y<=h[2]+h[4]-1 then h[5]() return end
  end
end
local function clamp(v) return math.max(0,math.min(maxScroll,v)) end

term.setCursorBlink(false)
if args[1]=="update" then
  scr="system"
  draw()
  checkUpdate()
else
  draw()
  refresh()
end
while true do
  draw()
  local e,a,b,c=os.pullEvent()
  if e=="mouse_click" then
    down={x=b,y=c,sc=scroll,moved=false}
    tmr=os.startTimer(0.3)
  elseif e=="mouse_drag" then
    if down and maxScroll>0 and math.abs(c-down.y)>=1 then
      down.moved=true
      scroll=clamp(down.sc+(down.y-c))
    end
  elseif e=="mouse_up" then
    if down and not down.moved then local d=down down=nil fire(d.x,d.y) end
    down=nil
  elseif e=="timer" and a==tmr then
    if down and not down.moved then local d=down down=nil fire(d.x,d.y) end
    tmr=nil
  elseif e=="mouse_scroll" then scroll=clamp(scroll+a*3)
  elseif e=="key" then
    if a==keys.down then scroll=clamp(scroll+1)
    elseif a==keys.up then scroll=clamp(scroll-1)
    elseif a==keys.pageDown then scroll=clamp(scroll+math.max(1,cBot-cTop-1))
    elseif a==keys.pageUp then scroll=clamp(scroll-math.max(1,cBot-cTop-1)) end
  elseif e=="term_resize" then W,H=term.getSize() end
end
]=====]
local GROUPS={
  {name="NovaOS Desktop",req=true,desc="Core: desktop, Files, NovaOS AI, Terminal, Settings, Store.",
    files={"startup.lua","webos_desktop.lua","lang.lua","hs.lua","apps/welcome.lua","apps/explorer.lua","apps/novaosai.lua","apps/cmd.lua","apps/settings.lua","apps/store.lua"}},
  {name="Accessories",desc="Notepad, Calculator, Clock, Task Manager and System Monitor.",
    files={"apps/notepad.lua","apps/calc.lua","apps/clock.lua","apps/taskman.lua","apps/taskmgr.lua"}},
  {name="Multimedia",desc="Camera (Computronics depth camera) and visual tools.",
    files={"apps/camera.lua"}},
  {name="Internet",desc="Browser (text-mode web browser, needs the HTTP API).",
    files={"apps/browser.lua"}},
  {name="Utilities",desc="Call, Clock, Messenger and communication tools.",
    files={"apps/clock.lua","apps/messenger.lua","apps/call.lua"}},
  {name="Games",desc="Arcade suite: Minesweeper, Snake, 2048, Tetris, Reversi, Multiplayer and 40+ mini-games.",
    files={"apps/minesweeper.lua","apps/games.lua","apps/snake.lua","apps/game2048.lua","apps/tetris.lua","apps/reversi.lua","apps/reversimp.lua"}},
  {name="Phone OS (pocket computer)",desc="NovaPhone OS: Live Pill, Lock Screen, Control Center, Nova Store, 40+ apps and games.",files={"phone/os.lua","phone/welcome.lua","phone/apps/store.lua","lang.lua","hs.lua","phone/apps/call.lua","phone/apps/reversimp.lua","phone/apps/reversi.lua","phone/apps/camera.lua","phone/apps/calc.lua","phone/apps/notepad.lua","phone/apps/settings.lua","phone/apps/messages.lua","phone/apps/gallery.lua","phone/apps/clock.lua","phone/apps/snake.lua","phone/apps/g2048.lua","phone/apps/memory.lua","phone/apps/files.lua","phone/apps/calendar.lua","phone/apps/music.lua","phone/apps/browser.lua","phone/apps/contacts.lua","phone/apps/tetris.lua","phone/apps/mines.lua","phone/apps/breakout.lua","phone/apps/flappy.lua","phone/apps/pong.lua","phone/apps/ttt.lua","phone/apps/weather.lua","phone/apps/flashlight.lua","phone/apps/paint.lua","phone/apps/radio.lua","phone/apps/timer.lua","phone/apps/dice.lua","phone/apps/simon.lua","phone/apps/puzzle15.lua","phone/apps/dodge.lua","phone/apps/catch.lua"}}}
for _,g in ipairs(GROUPS) do g.on=true end
GROUPS[#GROUPS].on=(pocket~=nil)

local MOVED_APPS={"wordpad","paint","media","mediacenter","snip","sticky","calendar","todo","photos","stopwatch","sysinfo","converter","piano","devices","habits","budget","flashcards","passgen","events","alarm","redstone","diskuse","journal","scicalc","quiz","messages","connect4","freecell","memory","pong","racing","soccer","solitaire","spider","tron","wordle","lightsout","hangman","sudoku","maze","whack","typing","mastermind","spaceinv","blackjack","dino","sokoban","slots","clicker","life","tttmp","rps","wordlemp"}
local function cleanupMovedApps()
  local reg={}
  if fs.exists("/.webos_store_apps") then
    local f=fs.open("/.webos_store_apps","r")
    if f then local o=textutils.unserialize(f.readAll()) f.close() if type(o)=="table" then reg=o end end
  end
  for _,id in ipairs(MOVED_APPS) do
    if not reg[id] and fs.exists("/apps/"..id..".lua") then pcall(fs.delete,"/apps/"..id..".lua") end
  end
end
if _G.WEBOS_SILENT_UPDATE then
  _G.WEBOS_SILENT_UPDATE=nil
  local okc,bad=0,nil
  local names={}
  for f in pairs(DATA) do names[#names+1]=f end
  table.sort(names)
  local onPocket=(pocket~=nil)
  local hasDesk=fs.exists("/webos_desktop.lua")
  for i,f in ipairs(names) do
    local isPhone=(f:sub(1,6)=="phone/")
    local take=onPocket and (isPhone or f=="startup.lua" or f=="lang.lua" or f=="hs.lua" or fs.exists("/"..f))
      or ((not onPocket) and (fs.exists("/"..f) or (hasDesk and (f=="apps/store.lua" or f=="apps/novaosai.lua"))))
    if take then
      local dd=fs.getDir("/"..f)
      if dd~="" and not fs.exists(dd) then fs.makeDir(dd) end
      local h=fs.open("/"..f,"w")
      if h then h.write(DATA[f]) h.close() okc=okc+1 else bad=bad or f end
      if i%10==0 then sleep(0) end
    end
  end
  cleanupMovedApps()
  local vh=fs.open("/.webos_version","w") if vh then vh.write(WEBOS_VERSION) vh.close() end
  _G.WEBOS_UPDATE_RESULT=bad and {err="cannot write /"..bad} or {ok=okc}
  return
end

-------------------------------------------------------------------------------
--  Setup UI  (NovaOS 5.0 Modern Dark Theme: obsidian backdrop, slate card, cyan accent)
-------------------------------------------------------------------------------
local C
if isColor then
  C={bg=colors.black,win=colors.gray,bar=colors.brown,txt=colors.white,sub=colors.lightGray,
     acc=colors.blue,sel=colors.cyan,ok=colors.green,err=colors.red,dim=colors.lightBlue}
else
  C={bg=colors.black,win=colors.black,bar=colors.gray,txt=colors.white,sub=colors.lightGray,
     acc=colors.white,sel=colors.gray,ok=colors.white,err=colors.white,dim=colors.lightGray}
end

local function setPal(on)
  if not isColor or not term.setPaletteColor then return end
  local P={[colors.black]=0x090D16,[colors.gray]=0x111827,[colors.brown]=0x1E293B,[colors.white]=0xF8FAFC,
    [colors.lightGray]=0x94A3B8,[colors.blue]=0x38BDF8,[colors.cyan]=0x0284C7,[colors.green]=0x22C55E,
    [colors.red]=0xEF4444,[colors.lightBlue]=0x1D4ED8}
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
  if style=="primary" then paint(C.acc,C.bg)
  elseif style=="off" then paint(base,C.sub)
  else paint(base==C.win and C.bar or C.win,C.txt) end
  term.setCursorPos(x,y) term.write(s)
  if style~="off" then hits[#hits+1]={x,y,x+#s-1,y,id} end
end

local function frame(step)
  layout()
  fill(1,1,W,H,C.bg)
  fill(wx,wy,ww,wh,C.win)
  fill(wx,wy,ww,1,C.bar)
  at(wx+1,wy,"*",C.bar,C.err)
  at(wx+3,wy,"*",C.bar,C.acc)
  at(wx+5,wy,"*",C.bar,C.ok)
  local ttl=(ww>=32) and ("NovaOS "..WEBOS_VERSION.." Setup") or "NovaOS Setup"
  at(wx+math.max(7,math.floor((ww-#ttl)/2)),wy,ttl,C.bar,C.txt)
  if step and ww>=34 then
    local st="Step "..step.."/5"
    at(wx+ww-#st-1,wy,st,C.bar,C.sub)
  end
  fill(wx,wy+wh-1,ww,1,C.bar)
  hits={{wx+1,wy,wx+2,wy,"close"}}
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

local function drawLogo(x,y,c,c2)
  fill(x+3,y,3,1,c)
  fill(x+1,y+1,7,1,c)
  fill(x,y+2,9,1,c)
  fill(x+1,y+3,7,1,c)
  fill(x+3,y+4,3,1,c)
  if c2 then
    fill(x+4,y+1,1,3,c2)
    fill(x+3,y+2,3,1,c2)
  end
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
      if DATA[f] and not seen[f] then seen[f]=true list[#list+1]=f end
    end end
  end
  return list
end
local function bytesOf(list) local n=0 for _,f in ipairs(list) do if DATA[f] then n=n+#DATA[f] end end return n end
local function gbytes(g) return bytesOf(g.files) end

-------------------------------------------------------------------------------
local function confirmQuit()
  while true do
    layout()
    local dw=math.min(ww-2,40)
    local msg=wrap("Cancel NovaOS "..WEBOS_VERSION.." Setup? No changes will be made.",dw-4)
    local dh=#msg+6
    local dx,dy=math.floor((W-dw)/2)+1,math.floor((H-dh)/2)+1
    fill(dx+1,dy+1,dw,dh,C.bg)
    fill(dx,dy,dw,dh,C.win)
    fill(dx,dy,dw,1,C.bar)
    at(dx+2,dy,"NovaOS Setup",C.bar,C.txt)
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
  drawLogo(math.floor((W-9)/2)+1,ly,C.acc,C.txt)
  center(ly+6,"NovaOS "..WEBOS_VERSION,C.bg,C.txt)
  center(ly+7,"Starting installer...",C.bg,C.sub)
  local bw=math.min(W-4,24)
  local bx=math.floor((W-bw)/2)+1
  for i=1,12 do
    fill(bx,ly+9,bw,1,C.bar)
    local fw=math.max(1,math.floor(bw*i/12))
    fill(bx,ly+9,fw,1,C.acc)
    sleep(0.08)
  end
end

local function pLang()
  while true do
    frame(1)
    head("Welcome to NovaOS "..WEBOS_VERSION,"Desktop & Pocket OS for CC:Tweaked")
    local fw=math.min(cw,38)
    local y=cy+4
    local function field(lbl,val)
      at(cx,y,pad(lbl,cw),C.win,C.sub)
      at(cx,y+1,pad(" "..val,fw),C.bar,C.txt)
      y=y+3
    end
    field("Language:","English (United States)")
    field("Time & currency format:","English (United States)")
    field("Keyboard / input:","Standard US")
    nav{next=true,hint="F3 Cancel  |  Enter Next"}
    local e,a=ev()
    local r=common(e,a,true,false)
    if r then return r end
  end
end

local function pStart()
  while true do
    frame(2)
    drawLogo(math.floor((W-9)/2)+1,cy+1,C.acc,C.txt)
    center(cy+7,"NovaOS "..WEBOS_VERSION,C.win,C.txt)
    center(cy+8,"Modern Desktop & NovaPhone OS",C.win,C.sub)
    local bw=math.min(cw,21)
    local bx,by=math.floor((W-bw)/2)+1,cy+10
    fill(bx,by,bw,3,C.acc)
    at(bx+math.floor((bw-14)/2),by+1,"Install NovaOS",C.acc,C.bg)
    hits[#hits+1]={bx,by,bx+bw-1,by+2,"next"}
    nav{back=true,hint="Free, open CC:Tweaked OS"}
    local e,a=ev()
    local r=common(e,a,true,true)
    if r then return r end
  end
end

local LICENSE=[[NOVAOS LICENSE TERMS

NovaOS is a free, fan-made operating system for CC:Tweaked / ComputerCraft. It is provided "as is" without warranty of any kind.

Setup installs the selected Desktop and NovaPhone components onto this computer. Any existing /startup.lua is backed up as /startup.lua.bak so you can restore it anytime.

You use NovaOS at your own risk. To uninstall, delete /apps, /phone, and the NovaOS files created by Setup, then rename /startup.lua.bak back to /startup.lua.]]

local accepted=false
local function pLicense()
  local off=0
  while true do
    frame(3)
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
      fill(cx+cw-1,by+ty,1,th,C.acc)
    end
    at(cx,cl,accepted and "[x]" or "[ ]",C.win,accepted and C.acc or C.sub)
    at(cx+4,cl,pad("I accept the license terms",cw-4),C.win,C.txt)
    nav{back=true,next=accepted,hint="F8 Accept  |  Space Toggle"}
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
    frame(4)
    head("Select components","Choose what to install on this device.")
    local y0=cy+4
    local showSize=cw>=36
    for i,g in ipairs(GROUPS) do
      local row=y0+i-1
      local bg=(i==sel) and C.sel or C.win
      fill(cx,row,cw,1,bg)
      at(cx+1,row,g.on and "[x]" or "[ ]",bg,(g.on and not g.req) and C.acc or (i==sel and C.txt or C.sub))
      local nw=showSize and (cw-15) or (cw-5)
      at(cx+5,row,pad(g.name,nw),bg,C.txt)
      if showSize then at(cx+cw-9,row,string.format("%6d KB",kb(gbytes(g))),bg,i==sel and C.txt or C.sub) end
    end
    local d=wrap(GROUPS[sel].desc..(GROUPS[sel].req and " (Required)" or ""),cw)
    for i=1,2 do at(cx,y0+#GROUPS+i,pad(d[i] or "",cw),C.win,C.sub) end
    at(cx,cl,pad("Total size: "..kb(bytesOf(selected())).." KB ("..#selected().." files)",cw),C.win,C.acc)
    nav{back=true,next=true,hint="Space Toggle  |  Enter Next"}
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
    frame(5)
    head("Ready to install","Review target drive and storage space.")
    local y=cy+4
    local fw=11
    at(cx,y,pad(" Target Drive",cw-fw)..pad("Free space",fw),C.bar,C.sub)
    at(cx,y+1,pad(" Drive 0: Computer #"..os.getComputerID(),cw-fw)..pad(known and (kb(free).." KB") or "unknown",fw),C.sel,C.txt)
    local r=y+3
    for _,l in ipairs(wrap("Required space: ~"..kb(need).." KB ("..#selected().." files).",cw)) do at(cx,r,pad(l,cw),C.win,C.txt) r=r+1 end
    for _,l in ipairs(wrap("Existing /startup.lua will be backed up to /startup.lua.bak.",cw)) do at(cx,r,pad(l,cw),C.win,C.sub) r=r+1 end
    if known and ok and free<need then
      r=r+1
      for _,l in ipairs(wrap("Space is tight: Setup will remove the installer script first (already in memory).",cw)) do at(cx,r,pad(l,cw),C.win,C.sub) r=r+1 end
    end
    if not ok then
      r=r+1
      for _,l in ipairs(wrap("Not enough free space. Go back and uncheck some components.",cw)) do at(cx,r,pad(l,cw),C.win,C.err) r=r+1 end
    end
    nav{back=true,next=ok,label="Install",hint="F3 Cancel  |  Enter Install"}
    local e,a=ev()
    local res=common(e,a,ok,true)
    if res then return res end
  end
end

local function pInstall()
  local list=selected()
  local steps={"Preparing environment","Installing NovaOS files","Saving configuration","Finalizing setup"}
  frame()
  head("Installing NovaOS "..WEBOS_VERSION,"Do not turn off this computer.")
  local y0=cy+4
  local function upd(si,pct,file)
    for i,s in ipairs(steps) do
      local mark,col="-",C.sub
      if i<si then mark,col="+",C.ok elseif i==si then mark,col=">",C.acc end
      at(cx,y0+i-1,mark,C.win,col)
      at(cx+2,y0+i-1,pad(s..(i==si and "..." or ""),cw-2),C.win,i<=si and C.txt or C.sub)
    end
    at(cx,cl-4,pad(pct.."%",cw),C.win,C.acc)
    fill(cx,cl-3,cw,2,C.bar)
    local n=math.floor(cw*pct/100)
    if n>0 then fill(cx,cl-3,n,2,C.acc) end
    at(cx,cl,pad(file or "",cw),C.win,C.sub)
    fill(wx,wy+wh-1,ww,1,C.acc)
    at(wx+2,wy+wh-1,pad("Installing NovaOS "..WEBOS_VERSION.."  "..pct.."%",ww-4),C.acc,C.bg)
  end
  do
    local prog=shell and shell.getRunningProgram and shell.getRunningProgram()
    local fr=fs.getFreeSpace("/")
    if prog and fs.exists(prog) and type(fr)=="number" and fr<bytesOf(list)+2048 then pcall(fs.delete,prog) end
  end
  upd(1,0) sleep(0.3)
  if fs.exists("/startup.lua") then
    if fs.exists("/startup.lua.bak") then fs.delete("/startup.lua.bak") end
    fs.move("/startup.lua","/startup.lua.bak")
  end
  if not fs.exists("/apps") then fs.makeDir("/apps") end
  cleanupMovedApps()
  upd(1,5) sleep(0.25)
  for i,f in ipairs(list) do
    upd(2,5+math.floor(i*85/#list),"/"..f)
    local dd=fs.getDir("/"..f)
    if dd~="" and not fs.exists(dd) then fs.makeDir(dd) end
    local h=fs.open("/"..f,"w")
    if not h then return false,f end
    h.write(DATA[f]) h.close()
    sleep(0.08)
  end
  upd(3,92) sleep(0.3)
  do
    local vh=fs.open("/.webos_version","w") if vh then vh.write(WEBOS_VERSION) vh.close() end
    if not fs.exists("/.webos_store_cfg") then
      local ch=fs.open("/.webos_store_cfg","w") if ch then ch.write(textutils.serialize(STORE_REPO)) ch.close() end
    end
  end
  if not os.getComputerLabel() then pcall(os.setComputerLabel,"NovaOS") end
  upd(4,100) sleep(0.6)
  return true
end

local function pDone()
  local left=8
  local timer=os.startTimer(1)
  while true do
    frame()
    head("Installation complete","NovaOS "..WEBOS_VERSION.." is ready to use.")
    local y=cy+4
    local text={"NovaOS "..WEBOS_VERSION.." has been installed on this device.","","If a floppy disk is inserted, remove it now.","","Restarting automatically in "..left.." seconds."}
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
  print("NovaOS Setup stopped: "..tostring(result))
elseif result=="done" then
  print("Restarting...") sleep(1) os.reboot()
elseif result=="fail" then
  print("Setup could not write /"..tostring(info)..".") print("The disk may be full or read-only.")
else print("NovaOS Setup was not completed.") end
