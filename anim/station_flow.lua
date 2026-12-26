-- 无限递进太空站 v3（带错误显示）
local function __showErr(msg)
	pcall(function()
		local pg=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui",5)
		if not pg then return end
		local old=pg:FindFirstChild("OrbitErr")
		if old then old:Destroy() end
		local sg=Instance.new("ScreenGui")
		sg.Name="OrbitErr" sg.ResetOnSpawn=false sg.DisplayOrder=99999 sg.IgnoreGuiInset=true sg.Parent=pg
		local l=Instance.new("TextLabel")
		l.Size=UDim2.new(1,0,0,80) l.Position=UDim2.new(0,0,0.1,0)
		l.BackgroundColor3=Color3.new(0,0,0) l.BackgroundTransparency=0.15
		l.TextColor3=Color3.fromRGB(255,120,120) l.Font=Enum.Font.Code l.TextSize=13
		l.TextWrapped=true l.Text="OrbitBoot ERR:\n"..tostring(msg)
		l.Parent=sg
	end)
end
local __ok,__err=xpcall(function()
-- 无限递进太空站 v3
local MAX=1000   -- 粒子上限：卡就改800
local SPEED=0.9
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
 p.f=new("Frame",{AnchorPoint=A,Visible=false},bg)
 new("UICorner",{CornerRadius=UDim.new(1,0)},p.f)
 if count%2==0 then p.g=new("UIStroke",{},p.f) p.ph=rnd:NextNumber(0,6.28) end
 p.sx,p.sy,p.sz=rnd:NextNumber(-7,7),rnd:NextNumber(-5,5),rnd:NextNumber(-4,4)
 p.d=rnd:NextNumber(0,1.2)
 return p
end

local NSEG,L=11,1.2
local SPAN=NSEG*L
local segs={}
for i=0,NSEG-1 do
 local s={k=i,pts={}}
 for j=0,21 do s.pts[#s.pts+1]=dot({ring=true,a=j/22*2*pi,off=0}) end
 for h=0,1 do for j=0,9 do s.pts[#s.pts+1]=dot({a=(j+h*.5)/10*2*pi,off=h*L*.5}) end end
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
 dust[#dust+1]=dot({x=rnd:NextNumber(0,SPAN),y=r*cos(a),z=r*sin(a),born=t})
end
for i=1,50 do addDust(0) end

-- 左侧飞速代码
local code=new("TextLabel",{Position=UDim2.fromScale(.03,.2),Size=UDim2.fromScale(.32,.6),BackgroundTransparency=1,Text="",
 Font=Enum.Font.Code,TextSize=12,TextColor3=Color3.fromRGB(111,168,255),TextTransparency=.25,
 TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},ui)
local T={"local vec_%X = matrix:invert(0x%X)","for i = 0x%X, 0x%X do sync(i) end","if core.hash ~= 0x%X%X then patch() end",
 "kernel.inject(\"node_%X\", 0x%X)","orbit[%d].phase += delta * %d","await uplink:handshake(%d, 0x%X)",
 "mov eax, 0x%X ; xor ebx, 0x%X","stream >> decrypt(key_%X) >> buf[%d]"}
local lines,cur,shownN={}, "", 0
local function nextLine() return string.format(T[rnd:NextInteger(1,#T)],rnd:NextInteger(16,4095),rnd:NextInteger(16,4095)) end
cur=nextLine()
local function typeCode(dt)
 shownN+=dt*220
 if shownN>=#cur then
  lines[#lines+1]=cur
  if #lines>14 then table.remove(lines,1) end
  cur,shownN=nextLine(),0
 end
 code.Text=table.concat(lines,"\n").."\n"..string.sub(cur,1,floor(shownN)).."_"
end

local function label(p) p.BackgroundTransparency=1 p.TextColor3=WHITE p.TextTransparency=1 return new("TextLabel",p,ui) end
local title=label({AnchorPoint=A,Position=UDim2.fromScale(.5,.735),Size=UDim2.fromScale(.8,.12),Text="ORBITAL STATION",Font=Enum.Font.GothamBold,TextSize=36})
local sub=label({AnchorPoint=A,Position=UDim2.fromScale(.5,.805),Size=UDim2.fromScale(.8,.06),Text="粒子轨道系统 // 加载完成",Font=Enum.Font.GothamMedium,TextSize=17})

-- 直角液态玻璃按钮
local function glass(par,text,anchor,pos,size,textSize)
 local h=new("CanvasGroup",{AnchorPoint=anchor,Position=pos,Size=size,BackgroundTransparency=1,ZIndex=10},par)
 local function layer(z,alpha)
  return new("Frame",{AnchorPoint=A,Position=UDim2.fromScale(.5,.5),Size=UDim2.new(1,-4,1,-4),BackgroundColor3=WHITE,BackgroundTransparency=alpha,ZIndex=z},h)
 end
 local base=layer(1,0)
 new("UIGradient",{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.68),
  NumberSequenceKeypoint.new(.45,.9),NumberSequenceKeypoint.new(1,.78)})},base)
 local edge=new("UIStroke",{Color=WHITE,Thickness=1.5},base)
 new("UIGradient",{Rotation=55,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),
  NumberSequenceKeypoint.new(.5,.8),NumberSequenceKeypoint.new(1,.15)})},edge)
 local sheen=layer(2,0)
 local g=new("UIGradient",{Rotation=20,Offset=Vector2.new(-1,0),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),
  NumberSequenceKeypoint.new(.4,1),NumberSequenceKeypoint.new(.5,.7),NumberSequenceKeypoint.new(.6,1),NumberSequenceKeypoint.new(1,1)})},sheen)
 TS:Create(g,TweenInfo.new(2.2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1),{Offset=Vector2.new(1,0)}):Play()
 local b=new("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text=text,Font=Enum.Font.GothamBold,
  TextSize=textSize,TextColor3=WHITE,ZIndex=3},h)
 return b,h
end
local btn,btnBox=glass(ui,"访 问",A,UDim2.fromScale(.5,.915),UDim2.fromScale(.22,.095),20)
btnBox.Visible=false btnBox.GroupTransparency=1
local skip=glass(gui,"SKIP >",Vector2.new(1,0),UDim2.new(.97,0,0,16),UDim2.fromOffset(94,38),14)
skip.Activated:Connect(kill)

local t0,closeT,shown=os.clock(),nil,false
btn.Activated:Connect(function() if shown and not closeT then closeT=os.clock() end end)

local nextDust=0
local W,H,S,t,fo,cyw,syw,ct,st,cam
local function draw(p,x,y,z,alpha,big,scattered)
 if scattered then
  local e=1-(1-clamp((t-p.d)/1.6,0,1))^3
  x,y,z=p.sx+(x-p.sx)*e,p.sy+(y-p.sy)*e,p.sz+(z-p.sz)*e
 end
 local x1,z1=x*cyw+z*syw,-x*syw+z*cyw
 local y2,z2=y*ct-z1*st,y*st+z1*ct
 local d=cam+z2
 local fr=p.f
 if d<1.5 or alpha<=0 then fr.Visible=false return end
 local s=7/d
 local px,py=W*.5+x1*s*S,H*.43-y2*s*S
 if px<-10 or px>W+10 or py<-10 or py>H+10 then fr.Visible=false return end
 local f=clamp((cam+4-d)/8,0,1)
 local sz=2+3.5*f+(big or 0)
 local col=big and WHITE or DARKC:Lerp(LIGHTC,f)
 local a=(0.4+0.6*f)*alpha*(1-fo)
 fr.Visible=true
 fr.Position=UDim2.fromOffset(px,py)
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
 local travel=max(t-2,0)*SPEED
 local function edge(x) return clamp((SPAN/2-abs(x))/1.5,0,1) end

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
   draw(p,x,r*cos(a),r*sin(a),edge(x),nil,true)
  end
 end
 for _,p in ipairs(axis) do
  local x=(p.x-travel)%SPAN-SPAN/2
  draw(p,x,0,0,edge(x),1,true)
 end
 for _,p in ipairs(comets) do
  local o=p.o
  local th=o[4]*t-p.n*.15*(o[4]>0 and 1 or -1)
  local zz=o[2]*sin(th)
  draw(p,o[1]*cos(th),zz*sin(o[3]),zz*cos(o[3]),1-p.n/20,p.n==0 and 3 or nil,true)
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
 if not ok then warn("[OrbitBoot]",err) __showErr(err) kill() end
end)
end, function(e) return tostring(e).."\n"..debug.traceback("",2) end)
if not __ok then __showErr(__err) warn("[OrbitBoot]",__err) end
