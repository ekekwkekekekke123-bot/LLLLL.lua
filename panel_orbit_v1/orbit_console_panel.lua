-- 轨道控制台 · 面板概念 v1（纯界面，无任何功能）
-- 配合启动动画 v6：深空蓝黑底 + 细网格 + 刻度环 + 侧边节点 + 扫描切换
do
	local RS=game:GetService("RunService")
	local TS=game:GetService("TweenService")
	local UIS=game:GetService("UserInputService")
	local LP=game:GetService("Players").LocalPlayer
	local PG=LP:WaitForChild("PlayerGui")
	local sin,cos,pi,deg,floor,min,max=math.sin,math.cos,math.pi,math.deg,math.floor,math.min,math.max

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

	-- 细网格
	for x=24,PW-1,28 do
		mk("Frame",{Position=UDim2.fromOffset(x,0),Size=UDim2.new(0,1,1,0),BackgroundColor3=CY,BackgroundTransparency=.94,ZIndex=3,Parent=root})
	end
	for y=24,PH-1,28 do
		mk("Frame",{Position=UDim2.fromOffset(0,y),Size=UDim2.new(1,0,0,1),BackgroundColor3=CY,BackgroundTransparency=.94,ZIndex=3,Parent=root})
	end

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

	-- 内容区
	local content=mk("Frame",{Position=UDim2.fromOffset(96,44),Size=UDim2.fromOffset(PW-96-12,PH-44-12),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=5,Parent=root})
	local toggles={}
	local function cardAt(par,y,h)
		local c=mk("Frame",{Position=UDim2.fromOffset(0,y),Size=UDim2.new(1,0,0,h),BackgroundColor3=CARD,BackgroundTransparency=.15,ZIndex=6,Parent=par})
		rnd(c,8)
		sk(c,Color3.fromRGB(70,120,190),.8,1)
		return c
	end
	local function headAt(par,y,t)
		lbl(par,{Position=UDim2.fromOffset(2,y),Size=UDim2.new(1,0,0,13),Text="// "..t,TextSize=8,TextColor3=DIM,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6})
		return y+17
	end
	local function addToggle(par,y,name,on)
		local c=cardAt(par,y,32)
		lbl(c,{Position=UDim2.fromOffset(10,0),Size=UDim2.new(1,-70,1,0),Text=name,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=7})
		local hit=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=8,Parent=c})
		local cap=mk("Frame",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-8,.5,0),Size=UDim2.fromOffset(40,18),BackgroundColor3=Color3.fromRGB(22,36,58),ZIndex=7,Parent=c})
		rnd(cap,9)
		sk(cap,CY,.7,1)
		local knob=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(0,9,.5,0),Size=UDim2.fromOffset(14,14),BackgroundColor3=Color3.fromRGB(120,160,200),ZIndex=8,Parent=cap})
		rnd(knob,1)
		local d={on=on and true or false,knob=knob,cap=cap}
		local function paint()
			if d.on then
				TS:Create(knob,TweenInfo.new(.15),{Position=UDim2.new(1,-9,.5,0),BackgroundColor3=CY2}):Play()
				TS:Create(cap,TweenInfo.new(.15),{BackgroundColor3=Color3.fromRGB(24,64,96)}):Play()
			else
				TS:Create(knob,TweenInfo.new(.15),{Position=UDim2.new(0,9,.5,0),BackgroundColor3=Color3.fromRGB(120,160,200)}):Play()
				TS:Create(cap,TweenInfo.new(.15),{BackgroundColor3=Color3.fromRGB(22,36,58)}):Play()
			end
		end
		hit.Activated:Connect(function() d.on=not d.on paint() end)
		paint()
		toggles[#toggles+1]=d
		return y+36
	end
	local function addSlider(par,y,name,val)
		local c=cardAt(par,y,40)
		lbl(c,{Position=UDim2.fromOffset(10,0),Size=UDim2.new(0,100,1,0),Text=name,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=7})
		local vt=lbl(c,{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-10,.5,0),Size=UDim2.fromOffset(40,14),Text=tostring(val),TextSize=10,TextColor3=CY2,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=7})
		local track=mk("TextButton",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,30,.5,0),Size=UDim2.fromOffset(130,18),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=8,Parent=c})
		local line=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(130,3),BackgroundColor3=Color3.fromRGB(36,58,92),ZIndex=8,Parent=track})
		rnd(line,1.5)
		local fill=mk("Frame",{Size=UDim2.new(val/100,0,1,0),BackgroundColor3=CY,ZIndex=9,Parent=line})
		local knob=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(val/100,0,.5,0),Size=UDim2.fromOffset(10,10),BackgroundColor3=CY2,ZIndex=10,Parent=line})
		rnd(knob,1)
		sk(knob,CY,.4,1)
		local drag=false
		local function setFrom(x)
			local rel=math.clamp((x-line.AbsolutePosition.X)/line.AbsoluteSize.X,0,1)
			knob.Position=UDim2.new(rel,0,.5,0)
			fill.Size=UDim2.new(rel,0,1,0)
			vt.Text=tostring(floor(rel*100))
		end
		track.InputBegan:Connect(function(ip)
			if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then drag=true setFrom(ip.Position.X) end
		end)
		track.InputChanged:Connect(function(ip)
			if drag and (ip.UserInputType==Enum.UserInputType.MouseMovement or ip.UserInputType==Enum.UserInputType.Touch) then setFrom(ip.Position.X) end
		end)
		UIS.InputEnded:Connect(function(ip)
			if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then drag=false end
		end)
		return y+44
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
		end
		for k,p in ipairs(pages) do p.Visible=false p.GroupTransparency=1 end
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
		for i,d in ipairs(toggles) do
			if d.on then d.knob.BackgroundTransparency=.1+.2*(0.5+0.5*sin(t*3+i*.5)) else d.knob.BackgroundTransparency=0 end
		end
	end)
end
