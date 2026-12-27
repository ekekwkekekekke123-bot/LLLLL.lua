-- 轨道控制台 · 面板概念 v1.1（纯界面，无任何功能）
-- 背景=启动动画 v6 的太空站（去掉文案/代码/按钮）；开关=方形打勾；功能条=液态玻璃
do
	local RS=game:GetService("RunService")
	local TS=game:GetService("TweenService")
	local UIS=game:GetService("UserInputService")
	local LP=game:GetService("Players").LocalPlayer
	local PG=LP:WaitForChild("PlayerGui")
	local sin,cos,abs,pi,deg,floor,min,max=math.sin,math.cos,math.abs,math.pi,math.deg,math.floor,math.min,math.max
	local A,WHITE=Vector2.new(.5,.5),Color3.new(1,1,1)

	local CY=Color3.fromRGB(96,190,255)
	local CY2=Color3.fromRGB(170,230,255)
	local BG=Color3.fromRGB(7,11,20)
	local CARD=Color3.fromRGB(11,19,32)
	local TXT=Color3.fromRGB(214,232,255)
	local DIM=Color3.fromRGB(96,124,160)

	local function mk(cls,p,par)
		local o=Instance.new(cls)
		if o:IsA("GuiObject") then o.BorderSizePixel=0 end
		for k,v in pairs(p) do o[k]=v end
		if par then o.Parent=par end
		return o
	end
	local function rnd(o,r) return mk("UICorner",{CornerRadius=UDim.new(0,r)},o) end
	local function sk(o,c,t,w) return mk("UIStroke",{Color=c or CY,Thickness=w or 1,Transparency=t or 0},o) end
	local function lbl(par,p)
		p.BackgroundTransparency=1
		p.Font=p.Font or Enum.Font.Code
		p.TextSize=p.TextSize or 10
		p.TextColor3=p.TextColor3 or TXT
		p.ZIndex=p.ZIndex or 4
		return mk("TextLabel",p,par)
	end

	for _,v in ipairs(PG:GetChildren()) do if v.Name=="OrbitPanel" then v:Destroy() end end

	local gui=mk("ScreenGui",{Name="OrbitPanel",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=999,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},PG)
	local cam=workspace.CurrentCamera
	local vp=(cam and cam.ViewportSize) or Vector2.new(800,360)
	local PW,PH=430,330
	local scv=math.clamp(min((vp.X-20)/PW,(vp.Y-20)/PH),0.6,1)

	-- 外围旋转刻度环
	local ring=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(0,0),BackgroundTransparency=1,ZIndex=1,Parent=gui})
	for i=0,59 do
		local a=i/60*2*pi
		local ln=i%5==0 and 10 or 5
		mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(cos(a)*192,sin(a)*192),Size=UDim2.fromOffset(1.4,ln),Rotation=deg(a)+90,BackgroundColor3=CY,BackgroundTransparency=i%5==0 and 0.25 or 0.65,ZIndex=1,Parent=ring})
	end

	local wrap=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(PW,PH),BackgroundTransparency=1,ZIndex=5,Parent=gui})
	mk("UIScale",{Scale=scv},wrap)

	local glow=mk("Frame",{Position=UDim2.fromOffset(-7,-7),Size=UDim2.fromOffset(PW+14,PH+14),BackgroundColor3=CY,BackgroundTransparency=.93,ZIndex=1,Parent=wrap})
	rnd(glow,20)
	local root=mk("Frame",{Size=UDim2.fromOffset(PW,PH),BackgroundColor3=BG,BackgroundTransparency=.03,ClipsDescendants=true,ZIndex=2,Parent=wrap})
	rnd(root,14)
	sk(root,CY,.5,1)

	-- ===== 背景：启动动画 v6 的太空站（无文案/代码/按钮） =====
	local function clampf(x,a,b) return max(a,min(b,x)) end
	local function buildStation(holder)
		local SB=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromHex("05070D"),ClipsDescendants=true,ZIndex=1,Parent=holder})
		local SP=0.9
		local rnd2=Random.new()
		local count=0
		local function dot(p)
			count+=1
			if p.shape=="text" then
				p.f=mk("TextLabel",{AnchorPoint=A,Size=UDim2.fromOffset(16,16),BackgroundTransparency=1,
					Text=rnd2:NextInteger(0,1)==0 and "0" or "1",Font=Enum.Font.Code,Visible=false,ZIndex=2},SB)
				if count%2==0 then p.ph=rnd2:NextNumber(0,6.28) end
			else
				p.f=mk("Frame",{AnchorPoint=A,Visible=false,ZIndex=2},SB)
				if p.shape=="diamond" then p.f.Rotation=45 else mk("UICorner",{CornerRadius=UDim.new(1,0)},p.f) end
				if count%2==0 then p.g=mk("UIStroke",{LineJoinMode=Enum.LineJoinMode.Miter},p.f) p.ph=rnd2:NextNumber(0,6.28) end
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
		local function addDust(t0)
			local a,r=rnd2:NextNumber(0,2*pi),rnd2:NextNumber(1.8,6)
			dust[#dust+1]=dot({shape="text",x=rnd2:NextNumber(0,SPAN),y=r*cos(a),z=r*sin(a),born=t0})
		end
		for i=1,50 do addDust(0) end

		local warp={}
		local function makeWarp()
			warp={}
			for i=1,110 do
				local a=rnd2:NextNumber(0,2*pi)
				local f=mk("Frame",{AnchorPoint=A,Rotation=math.deg(a),Visible=false,
					BackgroundColor3=i%3==0 and WHITE or Color3.fromRGB(191,216,255),ZIndex=2},SB)
				warp[i]={f=f,c=cos(a),s=sin(a),ph=rnd2:NextNumber(),sp=rnd2:NextNumber(.8,1.6)}
			end
		end
		makeWarp()
		local core=mk("Frame",{AnchorPoint=A,BackgroundColor3=WHITE,ZIndex=3},SB)
		mk("UICorner",{CornerRadius=UDim.new(1,0)},core)
		local coreGlow=mk("UIStroke",{Color=Color3.fromRGB(191,216,255),Transparency=.7},core)
		local wave=mk("Frame",{AnchorPoint=A,BackgroundTransparency=1,Visible=false,ZIndex=3},SB)
		mk("UICorner",{CornerRadius=UDim.new(1,0)},wave)
		local waveLine=mk("UIStroke",{Color=WHITE,Thickness=3},wave)
		local flash=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=WHITE,BackgroundTransparency=1,ZIndex=4},SB)
		local beam=mk("Frame",{AnchorPoint=A,BackgroundColor3=WHITE,Visible=false,ZIndex=3},SB)
		mk("UIStroke",{Color=Color3.fromRGB(191,216,255),Thickness=6,Transparency=.75},beam)

		local W,H,S,t,cyw,syw,ct,stt,cam2,scanX=0,0,0,0,1,0,1,0,9,0
		local nextDust=0
		local t0=os.clock()

		local function intro()
			local cx,cy=W*.5,H*.43
			if warp then
				local power=clampf((t-.3)/1.5,0,1)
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
			local c=t<2 and 4+26*clampf(t/2,0,1)+3*sin(t*30) or 0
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
			scanX=W*1.1*clampf((t-2.1)/1.9,0,1)
			beam.Visible=t>2.1 and t<4.1
			beam.Position=UDim2.fromOffset(scanX,cy)
			beam.Size=UDim2.fromOffset(2,H*.85)
		end

		local function draw(p,x,y,z,A0,big)
			local x1,z1=x*cyw+z*syw,-x*syw+z*cyw
			local y2,z2=y*ct-z1*stt,y*stt+z1*ct
			local d=cam2+z2
			local fr=p.f
			if d<1.5 or A0<=0 then fr.Visible=false return end
			local s=7/d
			local px,py=W*.5+x1*s*S,H*.43-y2*s*S
			if px<-10 or px>W+10 or py<-10 or py>H+10 or (t<4.2 and px>scanX) then fr.Visible=false return end
			local f=clampf((cam2+4-d)/8,0,1)
			local sz=2+3.5*f+(big or 0)
			local col=big and WHITE or Color3.fromRGB(74,120,200):Lerp(Color3.fromRGB(191,216,255),f)
			local a=(0.4+0.6*f)*A0
			if t<4.2 and scanX-px<W*.07 then col=WHITE a=1 sz+=3 end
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

		RS.RenderStepped:Connect(function(dt)
			local now=os.clock()
			t=now-t0
			if not SB.Parent then return end
			W,H=SB.AbsoluteSize.X,SB.AbsoluteSize.Y
			if W<4 or H<4 then return end
			S=H*.3
			local yaw=-.8+.45*sin(t*.17)
			local tilt=.3+.15*sin(t*.23)
			cam2=9+1.5*sin(t*.31)
			cyw,syw,ct,stt=cos(yaw),sin(yaw),cos(tilt),sin(tilt)
			local travel=max(t-4,0)*SP
			local function edge(x) return clampf((SPAN/2-abs(x))/1.5,0,1) end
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
			if t>nextDust and count<900 then
				nextDust=t+.2
				for i=1,min(4,900-count) do addDust(t) end
			end
			for _,p in ipairs(dust) do
				local x=(p.x-travel*1.4)%SPAN-SPAN/2
				draw(p,x,p.y,p.z,edge(x)*.7*clampf(t-p.born,0,1))
			end
		end)

		local function resetStage()
			t0=os.clock()
			nextDust=0
			for _,p in ipairs(dust) do pcall(function() p.f:Destroy() end) end
			count=count-#dust
			dust={}
			for i=1,50 do addDust(0) end
			if warp then for _,w in ipairs(warp) do pcall(function() w.f:Destroy() end) end end
			makeWarp()
		end
		return resetStage
	end
	local stationReset=nil
	local bgHolder=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=1,Parent=root})
	stationReset=buildStation(bgHolder)


	-- 四角 HUD 括号
	local function bracket(ax,ay,px,py)
		local h=mk("Frame",{AnchorPoint=Vector2.new(ax,ay),Position=UDim2.fromOffset(px,py),Size=UDim2.fromOffset(0,0),BackgroundTransparency=1,ZIndex=7,Parent=root})
		local hx=ax==0 and 0 or -14
		local vy=ay==0 and 0 or -14
		mk("Frame",{Position=UDim2.fromOffset(hx,0),Size=UDim2.fromOffset(14,1),BackgroundColor3=CY2,BackgroundTransparency=.2,ZIndex=7,Parent=h})
		mk("Frame",{Position=UDim2.fromOffset(0,vy),Size=UDim2.fromOffset(1,14),BackgroundColor3=CY2,BackgroundTransparency=.2,ZIndex=7,Parent=h})
	end
	bracket(0,0,8,8)
	bracket(1,0,PW-8,8)
	bracket(0,1,8,PH-8)
	bracket(1,1,PW-8,PH-8)

	-- 标题栏
	local head=mk("Frame",{Size=UDim2.new(1,0,0,34),BackgroundTransparency=1,ZIndex=6,Parent=root})
	lbl(head,{Position=UDim2.fromOffset(14,10),Size=UDim2.fromOffset(250,14),Text="ORBIT CONSOLE  //  ZEN-NIN",Font=Enum.Font.GothamBold,TextSize=11,TextColor3=CY2,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6})
	local dots={}
	for i=1,3 do
		dots[i]=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(1,-62+(i-1)*13,.5,0),Size=UDim2.fromOffset(5,5),BackgroundColor3=CY,BackgroundTransparency=.3,ZIndex=6,Parent=head})
		rnd(dots[i],1)
	end
	lbl(head,{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-10,.5,0),Size=UDim2.fromOffset(46,12),Text="ONLINE",TextSize=8,TextColor3=DIM,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=6})
	mk("Frame",{Position=UDim2.fromOffset(0,34),Size=UDim2.new(1,0,0,1),BackgroundColor3=CY,BackgroundTransparency=.75,ZIndex=6,Parent=root})

	-- 侧边节点
	local TABS={"透视","自瞄","画面","其它"}
	local nodes={}
	lbl(root,{Position=UDim2.fromOffset(14,44),Size=UDim2.fromOffset(80,12),Text="// NODES",TextSize=8,TextColor3=DIM,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6})
	for i,nm in ipairs(TABS) do
		local y=64+(i-1)*44
		local btn=mk("TextButton",{Position=UDim2.fromOffset(8,y),Size=UDim2.fromOffset(84,38),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=6,Parent=root})
		local bar=mk("Frame",{AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(0,0,.5,0),Size=UDim2.fromOffset(2,22),BackgroundColor3=CY2,BackgroundTransparency=1,ZIndex=7,Parent=btn})
		local host=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(18,19),Size=UDim2.fromOffset(12,12),BackgroundTransparency=1,ZIndex=7,Parent=btn})
		local orb=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(0,0),BackgroundTransparency=1,ZIndex=8,Parent=host})
		mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(0,-9),Size=UDim2.fromOffset(3,3),BackgroundColor3=CY2,ZIndex=8,Parent=orb})
		local dot=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(7,7),BackgroundColor3=Color3.fromRGB(40,70,110),ZIndex=8,Parent=host})
		rnd(dot,1)
		local tx=lbl(btn,{Position=UDim2.fromOffset(34,12),Size=UDim2.fromOffset(50,14),Text=string.format("%02d %s",i,nm),TextSize=10,TextColor3=DIM,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=7})
		nodes[i]={btn=btn,bar=bar,orb=orb,dot=dot,tx=tx}
	end

	-- ===== 液态玻璃工具 =====
	local liquids={}
	local function glass(c,rad)
		c.BackgroundColor3=Color3.fromRGB(255,255,255)
		c.BackgroundTransparency=.9
		rnd(c,rad or 12)
		local g=Instance.new("UIGradient")
		g.Rotation=90
		g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(175,205,245))
		g.Transparency=NumberSequence.new{
			NumberSequenceKeypoint.new(0,.6),
			NumberSequenceKeypoint.new(.35,.84),
			NumberSequenceKeypoint.new(.5,.72),
			NumberSequenceKeypoint.new(.65,.88),
			NumberSequenceKeypoint.new(1,.97)}
		g.Parent=c
		local st=Instance.new("UIStroke")
		st.Color=Color3.fromRGB(255,255,255)
		st.Transparency=.72
		st.Thickness=1
		st.Parent=c
		liquids[#liquids+1]={g=g,ph=#liquids*1.7,sp=.5+.2*((#liquids)%3)}
		return c
	end
	local function duang(c,k)
		local us=c:FindFirstChildOfClass("UIScale")
		if not us then us=Instance.new("UIScale") us.Parent=c end
		us.Scale=k or .93
		TS:Create(us,TweenInfo.new(.45,Enum.EasingStyle.Elastic,Enum.EasingDirection.Out),{Scale=1}):Play()
	end

	-- 内容区
	local content=mk("Frame",{Position=UDim2.fromOffset(96,44),Size=UDim2.fromOffset(PW-96-12,PH-44-12),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=5,Parent=root})
	local toggles={}
	local function cardAt(par,y,h)
		local c=mk("Frame",{Position=UDim2.fromOffset(0,y),Size=UDim2.new(1,0,0,h),BackgroundColor3=CARD,BackgroundTransparency=.15,ZIndex=6,Parent=par})
		glass(c,12)
		return c
	end
	local function headAt(par,y,t)
		lbl(par,{Position=UDim2.fromOffset(2,y),Size=UDim2.new(1,0,0,13),Text="// "..t,TextSize=8,TextColor3=DIM,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6})
		return y+17
	end
	local function addToggle(par,y,name,on)
		local c=cardAt(par,y,34)
		lbl(c,{Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-60,1,0),Text=name,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=8})
		local hit=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=11,Parent=c})
		local box=mk("Frame",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-10,.5,0),Size=UDim2.fromOffset(20,20),BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=.94,ZIndex=9,Parent=c})
		rnd(box,5)
		sk(box,Color3.fromRGB(190,225,255),.3,1.2)
		local ck=mk("TextLabel",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(18,18),BackgroundTransparency=1,Text="✓",Font=Enum.Font.GothamBold,TextSize=13,TextColor3=WHITE,TextTransparency=1,ZIndex=10,Parent=box})
		local d={on=on and true or false,box=box,ck=ck}
		local function paint()
			if d.on then
				TS:Create(box,TweenInfo.new(.16),{BackgroundTransparency=.35,BackgroundColor3=CY}):Play()
				TS:Create(ck,TweenInfo.new(.16),{TextTransparency=0}):Play()
			else
				TS:Create(box,TweenInfo.new(.16),{BackgroundTransparency=.94,BackgroundColor3=Color3.fromRGB(255,255,255)}):Play()
				TS:Create(ck,TweenInfo.new(.16),{TextTransparency=1}):Play()
			end
		end
		hit.Activated:Connect(function() d.on=not d.on paint() duang(c) end)
		paint()
		toggles[#toggles+1]=d
		return y+38
	end
	local function addSlider(par,y,name,val)
		local c=cardAt(par,y,42)
		lbl(c,{Position=UDim2.fromOffset(12,0),Size=UDim2.new(0,100,1,0),Text=name,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=8})
		local vt=lbl(c,{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-12,.5,0),Size=UDim2.fromOffset(40,14),Text=tostring(val),TextSize=10,TextColor3=CY2,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=8})
		local track=mk("TextButton",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,30,.5,0),Size=UDim2.fromOffset(130,18),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=10,Parent=c})
		local line=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(130,3),BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=.7,ZIndex=9,Parent=track})
		rnd(line,1.5)
		local fill=mk("Frame",{Size=UDim2.new(val/100,0,1,0),BackgroundColor3=CY,ZIndex=10,Parent=line})
		local knob=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(val/100,0,.5,0),Size=UDim2.fromOffset(10,10),BackgroundColor3=CY2,ZIndex=11,Parent=line})
		rnd(knob,1)
		sk(knob,WHITE,.3,1)
		local drag=false
		local function setFrom(x)
			local rel=math.clamp((x-line.AbsolutePosition.X)/line.AbsoluteSize.X,0,1)
			knob.Position=UDim2.new(rel,0,.5,0)
			fill.Size=UDim2.new(rel,0,1,0)
			vt.Text=tostring(floor(rel*100))
		end
		track.InputBegan:Connect(function(ip)
			if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then drag=true setFrom(ip.Position.X) duang(c,.97) end
		end)
		track.InputChanged:Connect(function(ip)
			if drag and (ip.UserInputType==Enum.UserInputType.MouseMovement or ip.UserInputType==Enum.UserInputType.Touch) then setFrom(ip.Position.X) end
		end)
		UIS.InputEnded:Connect(function(ip)
			if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then drag=false end
		end)
		return y+46
	end

	local pages={}
	for i=1,#TABS do
		pages[i]=mk("CanvasGroup",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false,GroupTransparency=1,ZIndex=5,Parent=content})
	end

	-- 第 1 页：透视
	do
		local p=pages[1]
		local y=0
		y=headAt(p,y,"玩家")
		y=addToggle(p,y,"玩家方框",true)
		y=addToggle(p,y,"玩家名称",false)
		y=addToggle(p,y,"血量条",true)
		y=headAt(p,y,"全局")
		y=addToggle(p,y,"距离显示",false)
		y=addSlider(p,y,"视野距离",60)
	end
	-- 第 2 页：自瞄
	do
		local p=pages[2]
		local y=0
		y=headAt(p,y,"自瞄")
		y=addToggle(p,y,"启用自瞄",true)
		y=addToggle(p,y,"不锁队友",true)
		y=addSlider(p,y,"自瞄范围",55)
		y=headAt(p,y,"显示")
		y=addToggle(p,y,"显示范围圈",false)
	end
	-- 第 3 页：画面
	do
		local p=pages[3]
		local y=0
		y=headAt(p,y,"画面")
		y=addToggle(p,y,"夜景增强",true)
		y=addToggle(p,y,"去雾",false)
		y=addSlider(p,y,"亮度",50)
		y=headAt(p,y,"镜头")
		y=addToggle(p,y,"摄像机穿墙",false)
	end
	-- 第 4 页：其它
	do
		local p=pages[4]
		local y=0
		y=headAt(p,y,"其它")
		y=addToggle(p,y,"自动扳机",false)
		y=addToggle(p,y,"快捷自瞄按钮",false)
		y=addSlider(p,y,"点击频率",10)
		y=headAt(p,y,"配置")
		y=addToggle(p,y,"保存配置",false)
	end

	local beam=mk("Frame",{Size=UDim2.new(0,2,1,0),BackgroundColor3=Color3.fromRGB(200,240,255),BackgroundTransparency=.05,Visible=false,ZIndex=20,Parent=content})
	local cur=0
	local function switch(i)
		if cur==i then return end
		cur=i
		for k,n in ipairs(nodes) do
			local sel=k==i
			TS:Create(n.bar,TweenInfo.new(.15),{BackgroundTransparency=sel and 0 or 1}):Play()
			TS:Create(n.tx,TweenInfo.new(.15),{TextColor3=sel and CY2 or DIM}):Play()
			TS:Create(n.dot,TweenInfo.new(.15),{BackgroundColor3=sel and CY2 or Color3.fromRGB(40,70,110)}):Play()
			if sel then duang(n.btn,.94) end
		end
		for k,p in ipairs(pages) do p.Visible=false p.GroupTransparency=1 end
		if stationReset then pcall(stationReset) end
		local np=pages[i]
		np.Visible=true
		beam.Visible=true
		beam.Position=UDim2.new(1,0,0,0)
		TS:Create(beam,TweenInfo.new(.3,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(0,0,0,0)}):Play()
		task.delay(.16,function()
			if cur==i then TS:Create(np,TweenInfo.new(.22),{GroupTransparency=0}):Play() end
		end)
		task.delay(.32,function()
			if cur==i then beam.Visible=false end
		end)
	end
	for i,n in ipairs(nodes) do
		n.btn.Activated:Connect(function() switch(i) end)
	end
	switch(1)

	RS.RenderStepped:Connect(function(dt)
		local t=os.clock()
		ring.Rotation=(ring.Rotation+dt*8)%360
		for i=1,3 do
			dots[i].BackgroundTransparency=.25+.35*(0.5+0.5*sin(t*2.4-i*.7))
		end
		for i,n in ipairs(nodes) do
			if i==cur then n.orb.Rotation=(n.orb.Rotation+dt*160)%360 else n.orb.Rotation=0 end
		end
		for i,li in ipairs(liquids) do
			li.g.Offset=Vector2.new(sin(t*li.sp+li.ph)*.45,0)
		end
	end)
end
