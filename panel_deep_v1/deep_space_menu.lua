-- 深空菜单：黑洞 + 旋涡星系 + 流星（本地草稿，未推送）
-- 背景/结构来自新稿；沿用已固定的设定：仅黑白、勾选框只√无填充、液态玻璃无边框
local RS=game:GetService("RunService")
local TS=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local pg=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local rgb,at,V=Color3.fromRGB,UDim2.fromOffset,Vector2.new
local BG,WHITE,GREEN,BLACK=rgb(0,0,0),rgb(255,255,255),rgb(255,255,255),rgb(0,0,0)
local HOT,WARM,COLD=rgb(255,255,255),rgb(190,190,190),rgb(130,130,130)
local pi,sin,cos,floor,clamp=math.pi,math.sin,math.cos,math.floor,math.clamp
local R=Random.new()

local function new(cls,p,par)
 local o=Instance.new(cls)
 if o:IsA("GuiObject") then o.BorderSizePixel=0 end
 for k,v in pairs(p) do o[k]=v end
 o.Parent=par return o
end
local function box(par,x,y,w,h,col,a,z)
 return new("Frame",{Position=at(x,y),Size=at(w,h),BackgroundColor3=col,BackgroundTransparency=a or 0,ZIndex=z or 1},par)
end
local function round(o) new("UICorner",{CornerRadius=UDim.new(1,0)},o) return o end
local function dot(par,s,col,a) local f=round(box(par,0,0,s,s,col,a)) f.AnchorPoint=V(.5,.5) return f end
local function text(par,s,x,y,w,h,size,col,align)
 return new("TextLabel",{Position=at(x,y),Size=at(w,h),BackgroundTransparency=1,Text=s,TextSize=size,
  Font=Enum.Font.Code,TextColor3=col or WHITE,TextXAlignment=align or Enum.TextXAlignment.Left},par)
end
local function click(par,x,w,h)
 return new("TextButton",{Position=at(x,0),Size=at(w,h),BackgroundTransparency=1,Text="",ZIndex=5},par)
end

-- 玻璃异形板：左上、右下圆角，右上、左下直角
-- line 传入表格则描边；不传（nil）则纯玻璃无边框，并带缓慢流动的明暗渐变
local glassGrads={}
local function plate(par,x,y,w,h,r,col,alpha,line)
 local root=box(par,x,y,w,h,col,1)
 local fills={box(root,r,0,w-2*r,h,col,alpha),box(root,0,r,r,h-r,col,alpha),box(root,w-r,0,r,h-r,col,alpha)}
 local edges={}
 if line then
  for _,e in ipairs({{r,0,w-r,1},{w-1,0,1,h-r},{0,h-1,w-r,1},{0,r,1,h-r}}) do
   table.insert(edges,box(root,e[1],e[2],e[3],e[4],line,.65))
  end
 end
 for _,c in ipairs({{0,0,0},{w-r,h-r,-r}}) do
  local clip=box(root,c[1],c[2],r,r,col,1) clip.ClipsDescendants=true
  table.insert(fills,round(box(clip,c[3],c[3],2*r,2*r,col,alpha)))
  if line then
   local ring=round(box(clip,c[3]+1,c[3]+1,2*r-2,2*r-2,col,1))
   table.insert(edges,new("UIStroke",{Color=line,Transparency=.65},ring))
  end
 end
 if not line then
  for i,f in ipairs(fills) do
   local g=new("UIGradient",{Rotation=90,Transparency=NumberSequence.new{
    NumberSequenceKeypoint.new(0,0),
    NumberSequenceKeypoint.new(.35,.28),
    NumberSequenceKeypoint.new(.5,.12),
    NumberSequenceKeypoint.new(.65,.32),
    NumberSequenceKeypoint.new(1,.62)}},f)
   glassGrads[#glassGrads+1]={g=g,ph=#glassGrads*1.6,sp=.5+(i%3)*.15}
  end
 end
 return root,function(a,lineCol)
  for _,f in ipairs(fills) do f.BackgroundTransparency=a end
  for _,e in ipairs(edges) do
   if e:IsA("UIStroke") then e.Color=lineCol else e.BackgroundColor3=lineCol end
  end
 end
end

local gui=new("ScreenGui",{Name="DeepSpaceMenu",IgnoreGuiInset=true,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},pg)
local panel=new("Frame",{AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.5),Size=at(430,330),BackgroundTransparency=1},gui)
local scale=new("UIScale",{},panel)
local function fit()
 local s=gui.AbsoluteSize
 scale.Scale=clamp(math.min((s.X-20)/430,(s.Y-20)/330),.6,1)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit) fit()

-- 外圈星尘环
local halo={}
for i=1,60 do halo[i]=dot(panel,2,WHITE,.5) end

-- 面板底与背景
plate(panel,-7,-7,444,344,21,COLD,.9,COLD)
plate(panel,0,0,430,330,14,BG,0,WHITE)
local sky=box(panel,5,5,420,320,BG,1) sky.ClipsDescendants=true
local function put(f,x,y)
 local vis=x>2 and x<418 and y>2 and y<318
 f.Visible=vis
 if vis then f.Position=at(x,y) end
end

local stars={}
for i=1,55 do
 local s=R:NextInteger(1,2)
 stars[i]={f=dot(sky,s,WHITE,.5),ph=R:NextNumber(0,6.28),sp=R:NextNumber(1,3)}
 stars[i].f.Position=at(R:NextInteger(4,416),R:NextInteger(4,316))
end

-- 旋涡星系（左下）
local galaxy={}
for i=1,110 do
 local r=R:NextNumber()^.8*68
 galaxy[i]={f=dot(sky,r<14 and 3 or 2,HOT:Lerp(COLD,clamp(r/45,0,1)),.15+r/100),
  r=r,a=(i%2)*pi+r*.075+R:NextNumber(-.3,.3)}
end

-- 黑洞（右下）
local HX,HY=292,246
for _,v in ipairs({{86,12,.93},{74,6,.82},{64,2,.25}}) do
 local f=dot(sky,v[1],BLACK,1) f.ZIndex=2 f.Position=at(HX,HY)
 new("UIStroke",{Color=v[2]==2 and HOT or WARM,Thickness=v[2],Transparency=v[3]},f)
end
local hole=dot(sky,62,BLACK,0) hole.ZIndex=2 hole.Position=at(HX,HY)

local function spawn(p,anywhere)
 p.r=anywhere and R:NextNumber(40,190) or R:NextNumber(150,190)
 p.a=R:NextNumber(0,6.28)
 p.j=R:NextNumber(-4,4)
end
local disk={}
for i=1,300 do
 local p={f=dot(sky,2,WARM,.2),s=R:NextInteger(1,3)} spawn(p,true) disk[i]=p
end
local lens={}
for i=1,90 do
 lens[i]={f=dot(sky,R:NextInteger(1,2),HOT:Lerp(WARM,R:NextNumber()),.3),u=R:NextNumber(),r=R:NextNumber(35,48),sp=R:NextNumber(.08,.2)}
 lens[i].f.ZIndex=3
end

local meteor=box(sky,0,0,46,1,WHITE) meteor.AnchorPoint=V(.5,.5) meteor.Rotation=28
new("UIGradient",{Transparency=NumberSequence.new(1,0)},meteor)

-- 标题栏
box(panel,14,34,402,1,WHITE,.82)
box(panel,14,33,56,2,GREEN)
box(panel,15,14,7,7,GREEN).Rotation=45
text(panel,"DEEP SPACE // 控制台",30,2,220,30,14)
text(panel,"ONLINE",290,2,124,30,11,GREEN,Enum.TextXAlignment.Right)

local function page() return box(panel,96,44,322,274,BG,1) end

local function switchRow(par,y,name)
 local card=plate(par,0,y,322,34,12,WHITE,.88)
 text(card,name,14,0,220,34,13)
 local chk=box(card,290,7,20,20,WHITE,1)
 new("UICorner",{CornerRadius=UDim.new(0,5)},chk)
 new("UIStroke",{Color=WHITE,Transparency=.45,Thickness=1.2},chk)
 local mark=text(chk,"√",1,1,18,18,13,WHITE,Enum.TextXAlignment.Center)
 mark.Visible=false
 local on=false
 click(card,0,322,34).Activated:Connect(function()
  on=not on mark.Visible=on
  local us=card:FindFirstChildOfClass("UIScale")
  if not us then us=Instance.new("UIScale") us.Parent=card end
  us.Scale=.94
  TS:Create(us,TweenInfo.new(.4,Enum.EasingStyle.Elastic,Enum.EasingDirection.Out),{Scale=1}):Play()
 end)
end

local drag
local function move(i) drag.set((i.Position.X-drag.track.AbsolutePosition.X)/drag.track.AbsoluteSize.X) end
local function sliderRow(par,y,name,val)
 local card=plate(par,0,y,322,42,12,WHITE,.88)
 text(card,name,14,0,100,42,13)
 local track=box(card,140,20,130,3,WHITE,.8)
 local fill=box(track,0,0,0,3,GREEN)
 local knob=dot(track,10,WHITE,0)
 local num=text(card,"",276,0,36,42,12,GREEN,Enum.TextXAlignment.Right)
 local function set(a)
  a=clamp(a,0,1)
  fill.Size=UDim2.fromScale(a,1) knob.Position=UDim2.new(a,0,0,1)
  num.Text=tostring(floor(a*100+.5))
 end
 set(val)
 click(card,132,146,42).InputBegan:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
   drag={input=i,track=track,set=set} move(i)
  end
 end)
end
UIS.InputChanged:Connect(function(i)
 if drag and (i==drag.input or i.UserInputType==Enum.UserInputType.MouseMovement) then move(i) end
end)
UIS.InputEnded:Connect(function(i)
 if drag and (i==drag.input or i.UserInputType==Enum.UserInputType.MouseButton1) then drag=nil end
end)

-- 侧边节点与页面
local pages,nodes={},{}
local function select(n)
 for i,p in ipairs(pages) do
  p.Visible=i==n
  nodes[i].paint(i==n and .78 or .93,i==n and GREEN or WHITE)
  nodes[i].bar.Visible=i==n
 end
end
for i,name in ipairs({"主功能","视觉","移动","设置"}) do
 local node,paint=plate(panel,4,64+(i-1)*44,84,38,12,WHITE,.88)
 nodes[i]={paint=paint,bar=box(node,1,13,2,12,GREEN)}
 text(node,name,0,0,84,38,13,WHITE,Enum.TextXAlignment.Center)
 click(node,0,84,38).Activated:Connect(function() select(i) end)
 local p=page() pages[i]=p
 switchRow(p,0,name.." · 开关一")
 switchRow(p,38,name.." · 开关二")
 switchRow(p,76,name.." · 开关三")
 sliderRow(p,114,"数值一",.5)
 sliderRow(p,160,"数值二",.8)
end
select(1)

local t,ct,st,nextZ=0,cos(-.22),sin(-.22),nil
RS.RenderStepped:Connect(function(dt)
 if not gui.Enabled then return end
 dt=math.min(dt,.05)
 t+=dt
 for i,f in ipairs(halo) do
  local a=i/60*2*pi+t*.08
  f.Position=at(215+cos(a)*192,165+sin(a)*192)
  f.BackgroundTransparency=.55+.4*sin(i*.42-t*2.4)
 end
 for _,s in ipairs(stars) do s.f.BackgroundTransparency=.5+.45*sin(t*s.sp+s.ph) end
 for _,g in ipairs(galaxy) do
  local a=g.a+t*.25
  put(g.f,66+cos(a)*g.r,276+sin(a)*g.r*.55)
 end
 for _,p in ipairs(disk) do
  p.a+=dt*420/p.r^1.4
  p.r-=dt*(5+260/p.r)
  if p.r<40 then spawn(p) end
  local x,y=cos(p.a)*p.r,sin(p.a)*(p.r*.26)+p.j*.5
  local px,py=HX+x*ct-y*st,HY+x*st+y*ct
  local front=sin(p.a)>0
  if not front and (px-HX)^2+(py-HY)^2<31^2 then
   p.f.Visible=false
  else
   put(p.f,px,py)
   local z=front and 3 or 1
   if p.z~=z then p.z=z p.f.ZIndex=z end
   local k=clamp((p.r-40)/120,0,1)
   p.f.BackgroundColor3=k<.3 and HOT:Lerp(WARM,k/.3) or WARM:Lerp(COLD,(k-.3)/.7)
   p.f.BackgroundTransparency=clamp((p.r-130)/60,0,.9)
   local s=k<.25 and p.s+1 or p.s
   if p.cur~=s then p.cur=s p.f.Size=at(s,s) end
  end
 end
 for _,l in ipairs(lens) do
  local u=(l.u+t*l.sp)%1
  local a=pi+u*pi
  put(l.f,HX+cos(a)*l.r,HY+sin(a)*l.r*.95)
  l.f.BackgroundTransparency=1-sin(u*pi)*.85
 end
 local m=(t%5)/.9
 meteor.Visible=m<1
 if m<1 then meteor.Position=at(150+m*200,50+m*106) end
 for _,gg in ipairs(glassGrads) do
  gg.g.Offset=V(sin(t*gg.sp+gg.ph)*.4,0)
 end
end)
