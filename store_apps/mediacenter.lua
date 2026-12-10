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
