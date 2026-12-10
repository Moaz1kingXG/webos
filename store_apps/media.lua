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
