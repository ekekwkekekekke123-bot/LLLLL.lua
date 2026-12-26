-- 无限递进太空站
local MAX=900          -- 粒子上限：卡就改600，手机好可改1500
local SPEED=0.9        -- 前进速度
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

local gui=new("ScreenGui",{Name="OrbitBoot",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=999},pg)
local conn
local function kill()
 if conn then conn:Disconnect() conn=nil end
 if gui then gui:Destroy() gui=nil end
end
local bg=new("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromHex("05070D"),ClipsDescendants=true},gui)
local ui=new("CanvasGroup",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=5},gui)

local count=0
local function dot()
 count+=1
 local f=new("Frame",{AnchorPoint=A,Visible=false},bg)
 new("UICorner",{CornerRadius=UDim.new(1,0)},f)
 return f
end
local function scatter(p)
 p.sx,p.sy,p.sz=rnd:NextNumber(-7,7),rnd:NextNumber(-5,5),rnd:NextNumber(-4,4)
 p.d=rnd:NextNumber(0,1.2)
 return p
end

-- 舱段（回收循环 = 无限延伸）
local NSEG,L=11,1.2
local SPAN=NSEG*L
local segs={}
for i=0,NSEG-1 do
 local s={k=i,pts={}}
 for j=0,21 do s.pts[#s.pts+1]=scatter({f=dot(),ring=true,a=j/22*2*pi,off=0}) end
 for h=0,1 do for j=0,9 do s.pts[#s.pts+1]=scatter({f=dot(),a=(j+h*.5)/10*2*pi,off=h*L*.5}) end end
 segs[#segs+1]=s
end
-- 彗星轨道
local comets={}
for i,o in ipairs({{3,1.7,.6,.9},{2.4,1.5,-.5,-.7},{3.4,2,1.1,.5}}) do
 for k=0,19 do comets[#comets+1]=scatter({f=dot(),o=o,n=k}) end
end
-- 星尘（随时间不断增加，直到 MAX）
local dust={}
local function addDust(t)
 local a,r=rnd:NextNumber(0,2*pi),rnd:NextNumber(1.8,6)
 dust[#dust+1]={f=dot(),x=rnd:NextNumber(0,SPAN),y=r*cos(a),z=r*sin(a),born=t}
end
for i=1,60 do addDust(0) end

-- 文字与按钮
local function label(props) props.BackgroundTransparency=1 props.TextColor3=props.TextColor3 or WHITE return new("TextLabel",props,ui) end
local code=label({Position=UDim2.fromScale(.04,.2),Size=UDim2.fromScale(.45,.35),Text="",Font=Enum.Font.Code,TextSize=14,
 TextColor3=Color3.fromRGB(111,168,255),TextTransparency=.35,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
local title=label({AnchorPoint=A,Position=UDim2.fromScale(.5,.735),Size=UDim2.fromScale(.8,.12),Text="ORBITAL STATION",Font=Enum.Font.GothamBold,TextSize=36,TextTransparency=1})
local sub=label({AnchorPoint=A,Position=UDim2.fromScale(.5,.805),Size=UDim2.fromScale(.8,.06),Text="",Font=Enum.Font.GothamMedium,TextSize=17,TextTransparency=1})
local function button(props,par)
 props.Font=Enum.Font.GothamBold props.TextColor3=WHITE
 local b=new("TextButton",props,par)
 new("UICorner",{CornerRadius=UDim.new(0,12)},b)
 return b
end
local btn=button({AnchorPoint=A,Position=UDim2.fromScale(.5,.915),Size=UDim2.fromScale(.22,.09),BackgroundColor3=Color3.fromHex("B05448"),
 BackgroundTransparency=1,Text="访 问",TextSize=20,TextTransparency=1},ui)
local skip=button({AnchorPoint=Vector2.new(1,0),Position=UDim2.new(.97,0,0,16),Size=UDim2.fromOffset(90,34),
 BackgroundColor3=Color3.fromHex("0B1020"),Text="SKIP >",TextSize=14,ZIndex=10},gui)
skip.Activated:Connect(kill)

local t0,closeT,shown=os.clock(),nil,false
btn.Activated:Connect(function() if shown and not closeT then closeT=os.clock() end end)

local lines,nextLog,nextDust={},0,0
local W,H,S,t,fo,cyw,syw,ct,st,cam

local function draw(p,x,y,z,alpha,big,born)
 if born then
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
 local sz=2+4*f+(big or 0)
 fr.Visible=true
 fr.Position=UDim2.fromOffset(px,py)
 fr.Size=UDim2.fromOffset(sz,sz)
 fr.BackgroundColor3=big and WHITE or DARKC:Lerp(LIGHTC,f)
 fr.BackgroundTransparency=1-(0.4+0.6*f)*alpha*(1-fo)
end

local function step()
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

 local top=0
 for _,s in ipairs(segs) do
  if s.k*L-travel<-SPAN/2 then s.k+=NSEG end
  local k=s.k
  local R=(k%5==0) and 2 or .85+.55*abs(sin(k*1.7))
  local hr=.42+.14*sin(k*.9)
  local spin=t*(k%2==0 and .4 or -.4)
  top=max(top,k)
  for _,p in ipairs(s.pts) do
   local x=k*L-travel+p.off
   local r=p.ring and R or hr
   local a=p.a+(p.ring and spin or 0)
   draw(p,x,r*cos(a),r*sin(a),edge(x),nil,true)
  end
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

 if t>nextLog then
  nextLog=t+.6
  lines[#lines+1]=string.format("station.extend(seg=%d, dust=%d)",top,#dust)
  if #lines>7 then table.remove(lines,1) end
  code.Text=table.concat(lines,"\n")
 end
 sub.Text=string.format("航行节段 %d // 粒子 %d",top,count)
 if t>7.5 and not shown then
  shown=true
  local ti=TweenInfo.new(.6)
  TS:Create(title,ti,{TextTransparency=0}):Play()
  TS:Create(sub,ti,{TextTransparency=.1}):Play()
  TS:Create(btn,ti,{BackgroundTransparency=0,TextTransparency=0}):Play()
 end
end

conn=RS.RenderStepped:Connect(function()
 local ok,err=pcall(step)
 if not ok then warn("[OrbitBoot]",err) kill() end
end)
