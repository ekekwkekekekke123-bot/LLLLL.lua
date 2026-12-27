-- 暖白面板 v2（概念，纯界面，无任何功能）
-- 直角色块 + 四角 HUD 括号；侧栏无底色液态玻璃(带边框) + 选中旋转方块；
-- 右区液态玻璃无边框；方形勾选框；滑条 + 数值输入框联动；
-- 切栏目有扫描线；顶栏液态玻璃，原分区线保留
do
	local RS=game:GetService("RunService")
	local TS=game:GetService("TweenService")
	local UIS=game:GetService("UserInputService")
	local LP=game:GetService("Players").LocalPlayer
	local PG=LP:WaitForChild("PlayerGui")
	local sin,cos,pi,floor,min,max=math.sin,math.cos,math.pi,math.floor,math.min,math.max
	local A=Vector2.new(.5,.5)
	local WGT=Color3.new(1,1,1)

	-- 暖白配色（沿用主面板）
	local BG=Color3.fromRGB(238,233,223)
	local BG2=Color3.fromRGB(229,222,210)
	local CARD=Color3.fromRGB(255,255,255)
	local ACC=Color3.fromRGB(190,74,64)
	local TXT=Color3.fromRGB(38,38,38)
	local DIM=Color3.fromRGB(108,103,95)
	local BC=Color3.fromRGB(120,110,98)
	local LINE=Color3.fromRGB(214,205,191)
	local FIELD=Color3.fromRGB(246,241,232)

	local function mk(cls,p,par)
		local o=Instance.new(cls)
		if o:IsA("GuiObject") then o.BorderSizePixel=0 end
		for k,v in pairs(p) do o[k]=v end
		if par then o.Parent=par end
		return o
	end
	local function rnd(o,r)
		if r and r>0 then mk("UICorner",{CornerRadius=UDim.new(0,r)},o) end
		return o
	end
	local function sk(o,c,t,w) return mk("UIStroke",{Color=c or BC,Thickness=w or 1,Transparency=t or 0},o) end
	local function lbl(par,p)
		p.BackgroundTransparency=1
		p.Font=p.Font or Enum.Font.GothamMedium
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

	local wrap=mk("Frame",{AnchorPoint=A,Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(PW,PH),BackgroundTransparency=1,ZIndex=5,Parent=gui})
	mk("UIScale",{Scale=scv},wrap)

	-- 面板：直角 + 暖白渐变底 + 细描边
	local root=mk("Frame",{Size=UDim2.fromOffset(PW,PH),BackgroundColor3=BG,BackgroundTransparency=.03,ClipsDescendants=true,ZIndex=2,Parent=wrap})
	local rg=Instance.new("UIGradient")
	rg.Rotation=90
	rg.Color=ColorSequence.new(Color3.fromRGB(248,244,236),BG2)
	rg.Parent=root
	sk(root,BC,.55,1)

	-- 四角 HUD 括号（贴直角）
	local function bracket(ax,ay,px,py)
		local h=mk("Frame",{AnchorPoint=Vector2.new(ax,ay),Position=UDim2.fromOffset(px,py),Size=UDim2.fromOffset(0,0),BackgroundTransparency=1,ZIndex=7,Parent=root})
		local hx=ax==0 and 0 or -16
		local vy=ay==0 and 0 or -16
		mk("Frame",{Position=UDim2.fromOffset(hx,0),Size=UDim2.fromOffset(16,1.5),BackgroundColor3=ACC,BackgroundTransparency=.25,ZIndex=7,Parent=h})
		mk("Frame",{Position=UDim2.fromOffset(0,vy),Size=UDim2.fromOffset(1.5,16),BackgroundColor3=ACC,BackgroundTransparency=.25,ZIndex=7,Parent=h})
	end
	bracket(0,0,7,7)
	bracket(1,0,PW-7,7)
	bracket(0,1,7,PH-7)
	bracket(1,1,PW-7,PH-7)

	-- ===== 液态玻璃工具 =====
	local liquids={}
	local function glass(c,rad,border)
		c.BackgroundColor3=CARD
		c.BackgroundTransparency=.9
		if rad and rad>0 then rnd(c,rad) end
		local g=Instance.new("UIGradient")
		g.Rotation=90
		g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(224,214,198))
		g.Transparency=NumberSequence.new{
			NumberSequenceKeypoint.new(0,.6),
			NumberSequenceKeypoint.new(.35,.84),
			NumberSequenceKeypoint.new(.5,.72),
			NumberSequenceKeypoint.new(.65,.88),
			NumberSequenceKeypoint.new(1,.97)}
		g.Parent=c
		if border then
			local st=Instance.new("UIStroke")
			st.Color=BC st.Transparency=.45 st.Thickness=1
			st.Parent=c
		end
		liquids[#liquids+1]={g=g,ph=#liquids*1.7,sp=.5+.2*((#liquids)%3)}
		return c
	end
	local function duang(c,k)
		local us=c:FindFirstChildOfClass("UIScale")
		if not us then us=Instance.new("UIScale") us.Parent=c end
		us.Scale=k or .93
		TS:Create(us,TweenInfo.new(.45,Enum.EasingStyle.Elastic,Enum.EasingDirection.Out),{Scale=1}):Play()
	end

	-- 顶栏：液态玻璃（无边框），分区线保留
	local head=mk("Frame",{Position=UDim2.fromOffset(8,5),Size=UDim2.fromOffset(PW-16,24),BackgroundTransparency=1,ZIndex=6,Parent=root})
	glass(head,6,false)
	lbl(head,{Position=UDim2.fromOffset(10,5),Size=UDim2.fromOffset(260,14),Text="ZEN-NIN  //  控制台",Font=Enum.Font.GothamBold,TextSize=11,TextColor3=TXT,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=7})
	lbl(head,{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-10,.5,0),Size=UDim2.fromOffset(60,12),Text="ONLINE",TextSize=8,TextColor3=ACC,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=7})
	-- 原本的分区线
	mk("Frame",{Position=UDim2.fromOffset(0,33),Size=UDim2.new(1,0,0,1),BackgroundColor3=LINE,BackgroundTransparency=.15,ZIndex=6,Parent=root})

	-- ===== 侧栏：无底色液态玻璃(带边框) + 选中旋转方块 =====
	local TABS={"透视","自瞄","画面","其它"}
	local nodes={}
	for i,nm in ipairs(TABS) do
		local y=44+(i-1)*42
		local btn=mk("TextButton",{Position=UDim2.fromOffset(8,y),Size=UDim2.fromOffset(84,36),BackgroundTransparency=0,BackgroundColor3=CARD,Text="",AutoButtonColor=false,ZIndex=6,Parent=root})
		glass(btn,0,true)
		local sq=mk("Frame",{AnchorPoint=A,Position=UDim2.fromOffset(14,18),Size=UDim2.fromOffset(7,7),BackgroundColor3=ACC,Visible=false,ZIndex=8,Parent=btn})
		local tx=lbl(btn,{Position=UDim2.fromOffset(26,9),Size=UDim2.fromOffset(54,18),Text=nm,TextSize=10,TextColor3=DIM,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=8})
		nodes[i]={btn=btn,sq=sq,tx=tx,rot=0}
	end

	-- ===== 内容区 =====
	local content=mk("Frame",{Position=UDim2.fromOffset(96,44),Size=UDim2.fromOffset(PW-96-12,PH-44-12),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=5,Parent=root})
	local function cardAt(par,y,h)
		local c=mk("Frame",{Position=UDim2.fromOffset(0,y),Size=UDim2.new(1,0,0,h),BackgroundTransparency=0,ZIndex=6,Parent=par})
		glass(c,8,false)
		return c
	end
	local function headAt(par,y,t)
		lbl(par,{Position=UDim2.fromOffset(2,y),Size=UDim2.new(1,0,0,13),Text="// "..t,TextSize=8,TextColor3=DIM,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6})
		return y+17
	end

	local function addToggle(par,y,name,on)
		local c=cardAt(par,y,34)
		lbl(c,{Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-56,1,0),Text=name,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=8})
		local hit=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=11,Parent=c})
		local box=mk("Frame",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-10,.5,0),Size=UDim2.fromOffset(20,20),BackgroundColor3=WGT,BackgroundTransparency=1,ZIndex=9,Parent=c})
		sk(box,BC,.35,1.2)
		local ck=lbl(box,{AnchorPoint=A,Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(18,18),Text="✓",Font=Enum.Font.GothamBold,TextSize=13,TextColor3=ACC,TextTransparency=1,ZIndex=10})
		local on0=on and true or false
		ck.TextTransparency=(on0 and 0 or 1)
		hit.Activated:Connect(function()
			on0=not on0
			TS:Create(ck,TweenInfo.new(.16),{TextTransparency=on0 and 0 or 1}):Play()
			duang(c)
		end)
		return y+38
	end

	-- 滑条 + 数值输入框联动
	local drag=nil
	local function addSlider(par,y,name,val,maxv)
		maxv=maxv or 100
		local c=cardAt(par,y,42)
		lbl(c,{Position=UDim2.fromOffset(12,0),Size=UDim2.new(0,72,1,0),Text=name,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=8})
		local track=mk("TextButton",{AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(0,92,.5,0),Size=UDim2.fromOffset(120,24),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=9,Parent=c})
		local line=mk("Frame",{AnchorPoint=A,Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(120,3),BackgroundColor3=LINE,ZIndex=9,Parent=track})
		rnd(line,1.5)
		local fill=mk("Frame",{Size=UDim2.new(val/maxv,0,1,0),BackgroundColor3=ACC,ZIndex=10,Parent=line})
		local knob=mk("Frame",{AnchorPoint=A,Position=UDim2.new(val/maxv,0,.5,0),Size=UDim2.fromOffset(10,10),BackgroundColor3=WGT,ZIndex=11,Parent=line})
		rnd(knob,1) sk(knob,ACC,.3,1.5)
		local box=mk("TextBox",{Position=UDim2.fromOffset(232,11),Size=UDim2.fromOffset(66,20),BackgroundColor3=FIELD,Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=TXT,Text=tostring(val),ClearTextOnFocus=false,ZIndex=10,Parent=c})
		rnd(box,5) sk(box,BC,.75,1)
		local function setv(v)
			v=math.clamp(tonumber(v) or 0,0,maxv)
			local rel=v/maxv
			knob.Position=UDim2.new(rel,0,.5,0)
			fill.Size=UDim2.new(rel,0,1,0)
			box.Text=tostring(floor(v+.5))
		end
		track.InputBegan:Connect(function(ip)
			if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then
				drag={track=track,set=function(rel) setv(rel*maxv) end}
				local rel=math.clamp((ip.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
				setv(rel*maxv)
			end
		end)
		box.FocusLost:Connect(function() setv(box.Text) end)
		return y+46
	end
	UIS.InputChanged:Connect(function(ip)
		if drag and (ip.UserInputType==Enum.UserInputType.MouseMovement or ip.UserInputType==Enum.UserInputType.Touch) then
			local rel=math.clamp((ip.Position.X-drag.track.AbsolutePosition.X)/drag.track.AbsoluteSize.X,0,1)
			drag.set(rel)
		end
	end)
	UIS.InputEnded:Connect(function(ip)
		if drag and (ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch) then drag=nil end
	end)

	local pages={}
	for i=1,#TABS do
		pages[i]=mk("CanvasGroup",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false,GroupTransparency=1,ZIndex=5,Parent=content})
	end

	do
		local p=pages[1]
		local y=0
		y=headAt(p,y,"玩家")
		y=addToggle(p,y,"玩家方框",true)
		y=addToggle(p,y,"玩家名称",false)
		y=addToggle(p,y,"血量条",true)
		y=headAt(p,y,"全局")
		y=addToggle(p,y,"距离显示",false)
		y=addSlider(p,y,"视野距离",60,500)
	end
	do
		local p=pages[2]
		local y=0
		y=headAt(p,y,"自瞄")
		y=addToggle(p,y,"启用自瞄",true)
		y=addToggle(p,y,"不锁队友",true)
		y=addSlider(p,y,"自瞄范围",55,250)
		y=headAt(p,y,"显示")
		y=addToggle(p,y,"显示范围圈",false)
	end
	do
		local p=pages[3]
		local y=0
		y=headAt(p,y,"画面")
		y=addToggle(p,y,"夜景增强",true)
		y=addToggle(p,y,"去雾",false)
		y=addSlider(p,y,"亮度",50,100)
		y=headAt(p,y,"镜头")
		y=addToggle(p,y,"摄像机穿墙",false)
	end
	do
		local p=pages[4]
		local y=0
		y=headAt(p,y,"其它")
		y=addToggle(p,y,"自动扳机",false)
		y=addToggle(p,y,"快捷自瞄按钮",false)
		y=addSlider(p,y,"点击频率",10,20)
		y=headAt(p,y,"配置")
		y=addToggle(p,y,"保存配置",false)
	end

	-- 切栏目扫描线
	local beam=mk("Frame",{Size=UDim2.new(0,2,1,0),BackgroundColor3=ACC,BackgroundTransparency=.05,Visible=false,ZIndex=20,Parent=content})
	local cur=0
	local function switch(i)
		if cur==i then return end
		cur=i
		for k,n in ipairs(nodes) do
			local sel=k==i
			n.sq.Visible=sel
			TS:Create(n.tx,TweenInfo.new(.15),{TextColor3=sel and ACC or DIM}):Play()
			TS:Create(n.btn,TweenInfo.new(.15),{BackgroundTransparency=sel and .8 or .9}):Play()
			if sel then duang(n.btn,.94) end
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
		for i,n in ipairs(nodes) do
			if i==cur then n.sq.Rotation=(n.sq.Rotation+dt*170)%360 end
		end
		for _,l in ipairs(liquids) do
			l.g.Offset=Vector2.new(sin(t*l.sp+l.ph)*.4,0)
		end
	end)
end
