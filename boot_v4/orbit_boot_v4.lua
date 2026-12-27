-- 无限递进太空站 v6（跃迁开场 + 扫描成形）
local MAX=1000
local SPEED=0.9
local TYPE_SPEED=650   -- 代码打字速度（字/秒）
local RS=game:GetService("RunService")
local TS=game:GetService("TweenService")
local pg=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local rnd=Random.new()
local pi,sin,cos,abs,floor,max,min=math.pi,math.sin,math.cos,math.abs,math.floor,math.max,math.min
local A,WHITE=Vector2.new(.5,.5),Color3.new(1,1,1)
local DARKC,LIGHTC=Color3.fromRGB(74,120,200),Color3.fromRGB(191,216,255)
local function clamp(x,a,b) return max(a,min(b,x)) end
local function new(cls,p,par)
 local o=Instance.new(cls)
 if o:IsA("GuiObject") then o.BorderSizePixel=0 end
 for k,v in pairs(p) do o[k]=v end
 o.Parent=par return o
end
local function round(f) new("UICorner",{CornerRadius=UDim.new(1,0)},f) end

local gui=new("ScreenGui",{Name="OrbitBoot",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=999,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},pg)
local conn
local function kill()
 if conn then conn:Disconnect() conn=nil end
 if gui then gui:Destroy() gui=nil end
end
local bg=new("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromHex("05070D"),ClipsDescendants=true,ZIndex=1},gui)
local ui=new("CanvasGroup",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=5},gui)

-- 粒子：偶数号发光
local count=0
local function dot(p)
 count+=1
 if p.shape=="text" then
  p.f=new("TextLabel",{AnchorPoint=A,Size=UDim2.fromOffset(16,16),BackgroundTransparency=1,
   Text=rnd:NextInteger(0,1)==0 and "0" or "1",Font=Enum.Font.Code,Visible=false},bg)
  if count%2==0 then p.ph=rnd:NextNumber(0,6.28) end
 else
  p.f=new("Frame",{AnchorPoint=A,Visible=false},bg)
  if p.shape=="diamond" then p.f.Rotation=45 else round(p.f) end
  if count%2==0 then p.g=new("UIStroke",{LineJoinMode=Enum.LineJoinMode.Miter},p.f) p.ph=rnd:NextNumber(0,6.28) end
 end
 return p
end

local NSEG,L=11,1.2
local SPAN=NSEG*L
local segs={}
for i=0,NSEG-1 do
 local s={k=i,pts={}}
 for j=0,21 do s.pts[#s.pts+1]=dot({ring=true,a=j/22*2*pi,off=0}) end
 for h=0,1 do for j=0,9 do s.pts[#s.pts+1]=dot({shape="diamond",a=(j+h*.5)/10*2*pi,off=h*L*.5}) end end
 segs[#segs+1]=s
end
local axis={}
for i=1,200 do axis[i]=dot({x=i*SPAN/200}) end
local comets={}
for _,o in ipairs({{3,1.7,.6,.9},{2.4,1.5,-.5,-.7},{3.4,2,1.1,.5}}) do
 for k=0,19 do comets[#comets+1]=dot({o=o,n=k}) end
end
local dust={}
local function addDust(t)
 local a,r=rnd:NextNumber(0,2*pi),rnd:NextNumber(1.8,6)
 dust[#dust+1]=dot({shape="text",x=rnd:NextNumber(0,SPAN),y=r*cos(a),z=r*sin(a),born=t})
end
for i=1,50 do addDust(0) end

-- 开场元素：跃迁星线、奇点、冲击波、闪光、扫描束
local warp={}
for i=1,110 do
 local a=rnd:NextNumber(0,2*pi)
 local f=new("Frame",{AnchorPoint=A,Rotation=math.deg(a),Visible=false,
  BackgroundColor3=i%3==0 and WHITE or LIGHTC},bg)
 warp[i]={f=f,c=cos(a),s=sin(a),ph=rnd:NextNumber(),sp=rnd:NextNumber(.8,1.6)}
end
local core=new("Frame",{AnchorPoint=A,BackgroundColor3=WHITE,ZIndex=2},bg)
round(core)
local coreGlow=new("UIStroke",{Color=LIGHTC,Transparency=.7},core)
local wave=new("Frame",{AnchorPoint=A,BackgroundTransparency=1,Visible=false,ZIndex=2},bg)
round(wave)
local waveLine=new("UIStroke",{Color=WHITE,Thickness=3},wave)
local flash=new("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=WHITE,BackgroundTransparency=1,ZIndex=3},bg)
local beam=new("Frame",{AnchorPoint=A,BackgroundColor3=WHITE,Visible=false,ZIndex=2},bg)
new("UIStroke",{Color=LIGHTC,Thickness=6,Transparency=.75},beam)

-- 左侧代码：绿白混合的启动程序
local SRC=[[
-- ORBITAL STATION // boot sequence v6.2
local Station = require("core.station")
local Reactor = require("core.reactor")
local station = Station.new({ name = "LLL-01", rings = 11 })
-- phase 1: power on
local reactor = Reactor.start({ output = 0.85, cooling = "helium" })
assert(reactor:isStable(), "reactor unstable, abort boot")
station:attachPower(reactor)
-- phase 2: build the hull
for i = 1, station.rings do
    local ring = station:createRing(i, { radius = 1.25, spin = 0.4 })
    ring:sealAirlock()
    ring:connect(station.spine)
end
-- phase 3: life support
local air = station:getModule("life_support")
while air.pressure < 101.3 do
    air:pump(4.2)
    task.wait(0.03)
end
-- phase 4: navigation
local orbit = station.nav:computeOrbit(408000, 51.6)
if orbit.drift > 0.002 then
    station.thrusters:correct(orbit.drift)
end
-- phase 5: uplink
local link = station.comms:handshake("earth.relay", { secure = true })
link:onReceive(function(packet)
    station.log:write(packet.time, packet.body)
end)
print("all systems nominal, welcome aboard")
]]
local KW={["local"]=1,["for"]=1,["do"]=1,["end"]=1,["if"]=1,["then"]=1,["while"]=1,["function"]=1,["true"]=1,["require"]=1}
local function paint(s)
 local e=s:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
 if s:match("^%s*%-%-") then return '<font color="#3DFF8A">'..e..'</font>' end
 return (e:gsub("([%a_][%w_]*)(%(?)",function(w,br)
  if KW[w] or br=="(" then return '<font color="#3DFF8A">'..w..'</font>'..br end
 end))
end
local src={}
for line in SRC:gmatch("[^\n]+") do src[#src+1]={raw=line,rich=paint(line)} end

local NL=26
local rows,hist={},{}
for i=1,NL do
 rows[i]=new("TextLabel",{Position=UDim2.fromScale(.03,.17+(i-1)*.0305),Size=UDim2.fromScale(.4,.0305),BackgroundTransparency=1,
  RichText=true,Text="",Font=Enum.Font.Code,TextSize=11,TextColor3=WHITE,TextTransparency=.1,TextXAlignment=Enum.TextXAlignment.Left},ui)
end
local li,chars=1,0
local function refresh()
 hist[#hist+1]=src[li]
 if #hist>NL then table.remove(hist,1) end
 for i=1,NL do
  rows[i].Text=hist[i] and hist[i].rich or ""
  rows[i].MaxVisibleGraphemes=(i==#hist) and 0 or -1
 end
end
refresh()
local function typeCode(dt)
 chars+=dt*TYPE_SPEED
 while chars>=#src[li].raw do
  chars-=#src[li].raw
  rows[#hist].MaxVisibleGraphemes=-1
  li=li%#src+1
  refresh()
 end
 rows[#hist].MaxVisibleGraphemes=floor(chars)
end

local function label(p) p.BackgroundTransparency=1 p.TextColor3=WHITE p.TextTransparency=1 return new("TextLabel",p,ui) end
local title=label({AnchorPoint=A,Position=UDim2.fromScale(.5,.735),Size=UDim2.fromScale(.8,.12),Text="ORBITAL STATION",Font=Enum.Font.GothamBold,TextSize=36})
local sub=label({AnchorPoint=A,Position=UDim2.fromScale(.5,.805),Size=UDim2.fromScale(.8,.06),Text="粒子轨道系统 // 加载完成",Font=Enum.Font.GothamMedium,TextSize=17})

-- 直角液态玻璃按钮
local function glass(par,text,anchor,pos,size,textSize)
 local h=new("CanvasGroup",{AnchorPoint=anchor,Position=pos,Size=size,BackgroundTransparency=1,ZIndex=10},par)
 local function layer(z)
  return new("Frame",{AnchorPoint=A,Position=UDim2.fromScale(.5,.5),Size=UDim2.new(1,-4,1,-4),BackgroundColor3=WHITE,ZIndex=z},h)
 end
 local base=layer(1)
 new("UIGradient",{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.68),
  NumberSequenceKeypoint.new(.45,.9),NumberSequenceKeypoint.new(1,.78)})},base)
 local edge=new("UIStroke",{Color=WHITE,Thickness=1.5},base)
 new("UIGradient",{Rotation=55,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),
  NumberSequenceKeypoint.new(.5,.8),NumberSequenceKeypoint.new(1,.15)})},edge)
 local sheen=layer(2)
 local g=new("UIGradient",{Rotation=20,Offset=Vector2.new(-1,0),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),
  NumberSequenceKeypoint.new(.4,1),NumberSequenceKeypoint.new(.5,.7),NumberSequenceKeypoint.new(.6,1),NumberSequenceKeypoint.new(1,1)})},sheen)
 TS:Create(g,TweenInfo.new(2.2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1),{Offset=Vector2.new(1,0)}):Play()
 local b=new("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text=text,Font=Enum.Font.GothamBold,
  TextSize=textSize,TextColor3=WHITE,ZIndex=3},h)
 return b,h
end
local btn,btnBox=glass(ui,"访 问",A,UDim2.fromScale(.5,.915),UDim2.fromScale(.22,.095),20)
btnBox.Visible=false btnBox.GroupTransparency=1

local t0,closeT,shown=os.clock(),nil,false
btn.Activated:Connect(function() if shown and not closeT then closeT=os.clock() end end)

local nextDust=0
local W,H,S,t,fo,cyw,syw,ct,st,cam,scanX

local function intro()
 local cx,cy=W*.5,H*.43
 if warp then
  local power=clamp((t-.3)/1.5,0,1)
  for _,w in ipairs(warp) do
   local u=(w.ph+t*w.sp*(.5+power))%1
   local r=u*u*W*.7
   local len=4+u*u*W*.16*power
   w.f.Visible=t>.3 and t<2.2
   w.f.Position=UDim2.fromOffset(cx+w.c*r,cy+w.s*r)
   w.f.Size=UDim2.fromOffset(len,1+u*2)
   w.f.BackgroundTransparency=1-u*power
  end
  if t>2.2 then
   for _,w in ipairs(warp) do w.f:Destroy() end
   warp=nil
  end
 end
 local c=t<2 and 4+26*clamp(t/2,0,1)+3*sin(t*30) or 0
 core.Visible=c>0
 core.Position=UDim2.fromOffset(cx,cy)
 core.Size=UDim2.fromOffset(c,c)
 coreGlow.Thickness=c*.6
 flash.BackgroundTransparency=(t>=2 and t<2.6) and .1+.9*(t-2)/.6 or 1
 local u=(t-2)/1
 wave.Visible=u>0 and u<1
 if wave.Visible then
  local d=W*1.3*(1-(1-u)^3)
  wave.Position=UDim2.fromOffset(cx,cy)
  wave.Size=UDim2.fromOffset(d,d)
  waveLine.Transparency=u
 end
 scanX=W*1.1*clamp((t-2.1)/1.9,0,1)
 beam.Visible=t>2.1 and t<4.1
 beam.Position=UDim2.fromOffset(scanX,cy)
 beam.Size=UDim2.fromOffset(2,H*.85)
end

local function draw(p,x,y,z,alpha,big)
 local x1,z1=x*cyw+z*syw,-x*syw+z*cyw
 local y2,z2=y*ct-z1*st,y*st+z1*ct
 local d=cam+z2
 local fr=p.f
 if d<1.5 or alpha<=0 then fr.Visible=false return end
 local s=7/d
 local px,py=W*.5+x1*s*S,H*.43-y2*s*S
 if px<-10 or px>W+10 or py<-10 or py>H+10 or (t<4.2 and px>scanX) then fr.Visible=false return end
 local f=clamp((cam+4-d)/8,0,1)
 local sz=2+3.5*f+(big or 0)
 local col=big and WHITE or DARKC:Lerp(LIGHTC,f)
 local a=(0.4+0.6*f)*alpha*(1-fo)
 if t<4.2 and scanX-px<W*.07 then col=WHITE a=1-fo sz+=3 end
 fr.Visible=true
 fr.Position=UDim2.fromOffset(px,py)
 if p.shape=="text" then
  local ts=floor(7+sz*1.4)
  if p.ts~=ts then p.ts=ts fr.TextSize=ts end
  fr.TextColor3=col
  fr.TextTransparency=1-a
  if p.ph then fr.TextStrokeColor3=col fr.TextStrokeTransparency=1-a*.35 end
  return
 end
 fr.Size=UDim2.fromOffset(sz,sz)
 fr.BackgroundColor3=col
 fr.BackgroundTransparency=1-a
 if p.g then
  p.g.Color=col
  p.g.Thickness=sz*.9
  p.g.Transparency=1-a*(.22+.12*sin(t*3+p.ph))
 end
end

local function step(dt)
 local now=os.clock()
 t=now-t0
 fo=closeT and clamp((now-closeT)/.6,0,1) or 0
 if fo>=1 then kill() return end
 bg.BackgroundTransparency=fo ui.GroupTransparency=fo
 W,H=bg.AbsoluteSize.X,bg.AbsoluteSize.Y
 S=H*.3
 local yaw=-.8+.45*sin(t*.17)
 local tilt=.3+.15*sin(t*.23)
 cam=9+1.5*sin(t*.31)
 cyw,syw,ct,st=cos(yaw),sin(yaw),cos(tilt),sin(tilt)
 local travel=max(t-4,0)*SPEED
 local function edge(x) return clamp((SPAN/2-abs(x))/1.5,0,1) end
 intro()

 for _,s in ipairs(segs) do
  if s.k*L-travel<-SPAN/2 then s.k+=NSEG end
  local k=s.k
  local R=(k%5==0) and 2 or .85+.55*abs(sin(k*1.7))
  local hr=.42+.14*sin(k*.9)
  local spin=t*(k%2==0 and .4 or -.4)
  for _,p in ipairs(s.pts) do
   local x=k*L-travel+p.off
   local r=p.ring and R or hr
   local a=p.a+(p.ring and spin or 0)
   draw(p,x,r*cos(a),r*sin(a),edge(x))
  end
 end
 for _,p in ipairs(axis) do
  local x=(p.x-travel)%SPAN-SPAN/2
  draw(p,x,0,0,edge(x),1)
 end
 for _,p in ipairs(comets) do
  local o=p.o
  local th=o[4]*t-p.n*.15*(o[4]>0 and 1 or -1)
  local zz=o[2]*sin(th)
  draw(p,o[1]*cos(th),zz*sin(o[3]),zz*cos(o[3]),1-p.n/20,p.n==0 and 3 or nil)
 end
 if t>nextDust and count<MAX then
  nextDust=t+.2
  for i=1,min(4,MAX-count) do addDust(t) end
 end
 for _,p in ipairs(dust) do
  local x=(p.x-travel*1.4)%SPAN-SPAN/2
  draw(p,x,p.y,p.z,edge(x)*.7*clamp(t-p.born,0,1))
 end
 typeCode(dt)
 if t>7.5 and not shown then
  shown=true
  btnBox.Visible=true
  local ti=TweenInfo.new(.6)
  TS:Create(title,ti,{TextTransparency=0}):Play()
  TS:Create(sub,ti,{TextTransparency=.1}):Play()
  TS:Create(btnBox,ti,{GroupTransparency=0}):Play()
 end
end

conn=RS.RenderStepped:Connect(function(dt)
 local ok,err=pcall(step,dt)
 if not ok then warn("[OrbitBoot]",err) kill() end
end)
