--===== 最强战场 · WX =====
if game.PlaceId~=10449761463 then return end
local P=game:GetService("Players")
local LP=P.LocalPlayer
local TS=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local hui=game:GetService("CoreGui")
local BW=Color3.fromRGB(252,249,242)
local BD=Color3.fromRGB(18,18,18)
local vp=workspace.CurrentCamera.ViewportSize
local dead=false

local sg=Instance.new("ScreenGui")
sg.Name="zqzc_ui" sg.IgnoreGuiInset=true sg.ResetOnSpawn=false sg.DisplayOrder=300
if not pcall(function() sg.Parent=hui end) then sg.Parent=LP:WaitForChild("PlayerGui") end

local function B(c,p)
	local o=Instance.new(c)
	for k,v in pairs(p) do if k~="Parent" then o[k]=v end end
	if p.Parent then o.Parent=p.Parent end
	return o
end

-- 面板
local PW,PH=270,170
local pn=B("Frame",{Size=UDim2.fromOffset(PW,PH),Position=UDim2.fromOffset(vp.X-PW-14,100),BackgroundColor3=BW,BorderSizePixel=0,ZIndex=10,Parent=sg})
B("UIStroke",{Color=BD,Thickness=1.5,Parent=pn})
local sc=Instance.new("UIScale") sc.Scale=0.8 sc.Parent=pn
B("Frame",{Size=UDim2.fromOffset(PW,26),BackgroundColor3=BW,BorderSizePixel=0,ZIndex=11,Parent=pn})
B("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,26),BackgroundColor3=BD,BorderSizePixel=0,ZIndex=12,Parent=pn})
B("TextLabel",{Size=UDim2.new(1,-70,0,26),Position=UDim2.fromOffset(8,0),BackgroundTransparency=1,Text="WX · 最强战场",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=BD,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=13,Parent=pn})
local mn=B("TextButton",{Size=UDim2.fromOffset(28,26),Position=UDim2.new(1,-56,0,0),BackgroundTransparency=1,Text="－",Font=Enum.Font.GothamBold,TextSize=15,TextColor3=BD,AutoButtonColor=false,ZIndex=14,Parent=pn})
local cl=B("TextButton",{Size=UDim2.fromOffset(28,26),Position=UDim2.new(1,-28,0,0),BackgroundTransparency=1,Text="×",Font=Enum.Font.GothamBold,TextSize=16,TextColor3=BD,AutoButtonColor=false,ZIndex=14,Parent=pn})
local stt=B("TextLabel",{Size=UDim2.new(1,-16,0,18),Position=UDim2.fromOffset(8,34),BackgroundTransparency=1,Text="监控中 · 0 人",Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=BD,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=13,Parent=pn})

-- 图标
local ic=B("TextButton",{Size=UDim2.fromOffset(38,38),Position=UDim2.fromOffset(vp.X-52,100),BackgroundColor3=BW,Text="wx",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=BD,AutoButtonColor=false,BorderSizePixel=0,Visible=false,ZIndex=15,Parent=sg})
B("UICorner",{CornerRadius=UDim.new(1,0),Parent=ic})
B("UIStroke",{Color=BD,Thickness=1.4,Parent=ic})

local function openP()
	sc.Scale=0.85
	pn.Visible=true
	TS:Create(sc,TweenInfo.new(0.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
end
local function closeP()
	TS:Create(sc,TweenInfo.new(0.14,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Scale=0.85}):Play()
	task.delay(0.15,function() pn.Visible=false end)
end

-- 拖拽
local function onDrag(fr,hd)
	local dg=false
	hd.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dg=true end
	end)
	hd.InputEnded:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dg=false end
	end)
	UIS.InputChanged:Connect(function(i)
		if not dg then return end
		if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement then
			local p0=fr.Position
			local nx=math.clamp(p0.X.Offset+i.Delta.X,-10,vp.X-40)
			local ny=math.clamp(p0.Y.Offset+i.Delta.Y,-10,vp.Y-40)
			fr.Position=UDim2.fromOffset(nx,ny)
		end
	end)
end
local eT=B("Frame",{Size=UDim2.new(1,0,0,6),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=20,Parent=pn})
local eB=B("Frame",{Size=UDim2.new(1,0,0,6),Position=UDim2.new(0,0,1,-6),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=20,Parent=pn})
local eL=B("Frame",{Size=UDim2.new(0,6,1,0),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=20,Parent=pn})
local eR=B("Frame",{Size=UDim2.new(0,6,1,0),Position=UDim2.new(1,-6,0,0),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=20,Parent=pn})
for _,e in ipairs({eT,eB,eL,eR}) do onDrag(pn,e) end
onDrag(ic,ic)

mn.MouseButton1Click:Connect(function()
	closeP()
	task.delay(0.15,function() ic.Visible=true end)
end)
ic.MouseButton1Click:Connect(function()
	ic.Visible=false
	openP()
end)
cl.MouseButton1Click:Connect(function()
	dead=true
	pcall(function() sg:Destroy() end)
end)

-- 日志窗
local lg=B("Frame",{Size=UDim2.fromOffset(250,132),AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,10,1,-150),BackgroundColor3=Color3.fromRGB(0,0,0),BackgroundTransparency=0.12,BorderSizePixel=0,ZIndex=30,Parent=sg})
B("UIStroke",{Color=BD,Thickness=1,Transparency=0.35,Parent=lg})
B("Frame",{Size=UDim2.new(1,0,0,18),BackgroundColor3=Color3.fromRGB(0,46,14),BorderSizePixel=0,ZIndex=31,Parent=lg})
B("TextLabel",{Size=UDim2.new(1,-70,0,18),Position=UDim2.fromOffset(6,0),BackgroundTransparency=1,Text="日志",Font=Enum.Font.Code,TextSize=11,TextColor3=Color3.fromRGB(120,255,150),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=32,Parent=lg})
local lc=B("TextButton",{Size=UDim2.fromOffset(36,18),Position=UDim2.new(1,-62,0,0),BackgroundTransparency=1,Text="清空",Font=Enum.Font.Code,TextSize=10,TextColor3=Color3.fromRGB(120,255,150),AutoButtonColor=false,ZIndex=32,Parent=lg})
local lx=B("TextButton",{Size=UDim2.fromOffset(24,18),Position=UDim2.new(1,-24,0,0),BackgroundTransparency=1,Text="×",Font=Enum.Font.Code,TextSize=13,TextColor3=Color3.fromRGB(255,140,140),AutoButtonColor=false,ZIndex=32,Parent=lg})
local sf=B("ScrollingFrame",{Size=UDim2.new(1,-8,1,-24),Position=UDim2.fromOffset(4,22),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollBarImageColor3=Color3.fromRGB(0,160,70),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,ZIndex=31,Parent=lg})
local lt=B("TextLabel",{Size=UDim2.new(1,-4,0,0),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=10,TextColor3=Color3.fromRGB(0,255,90),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,AutomaticSize=Enum.AutomaticSize.Y,Text="",ZIndex=32,Parent=sf})
local lines={}
local function log(s)
	if dead then return end
	lines[#lines+1]=tostring(s)
	while #lines>200 do table.remove(lines,1) end
	lt.Text=table.concat(lines,"\n")
	task.defer(function()
		sf.CanvasPosition=Vector2.new(0,math.max(0,lt.AbsoluteSize.Y-sf.AbsoluteSize.Y))
	end)
end
lx.MouseButton1Click:Connect(function() pcall(function() lg:Destroy() end) end)
lc.MouseButton1Click:Connect(function() lines={} lt.Text="" end)

-- 距离
local function near(ch)
	local hr=ch:FindFirstChild("HumanoidRootPart")
	if not hr then return nil end
	local best=nil
	for _,p2 in ipairs(P:GetPlayers()) do
		local c2=p2.Character
		if c2 and c2~=ch then
			local t=c2:FindFirstChild("HumanoidRootPart")
			local h2=c2:FindFirstChildOfClass("Humanoid")
			if t and h2 and h2.Health>0 then
				local d=(t.Position-hr.Position).Magnitude
				if not best or d<best then best=d end
			end
		end
	end
	return best
end

local hk=setmetatable({},{__mode="k"})
local lastA=setmetatable({},{__mode="k"})
local function hook(pl)
	if dead then return end
	local ch=pl.Character
	if not ch or hk[ch] then return end
	local hum=ch:FindFirstChildOfClass("Humanoid")
	local an=hum and hum:FindFirstChildOfClass("Animator")
	if not an then return end
	hk[ch]=true
	an.AnimationPlayed:Connect(function(tr)
		local id="0"
		pcall(function() id=tr.Animation and tr.Animation.AnimationId or "0" end)
		local now=os.clock()
		lastA[ch]=lastA[ch] or {}
		if lastA[ch][id] and now-lastA[ch][id]<0.25 then return end
		lastA[ch][id]=now
		local d=near(ch)
		log(string.format("[%s] 动作 %s | 最近 %s",
			pl.Name,
			tostring(id):match("(%d+)$") or tostring(id),
			d and string.format("%.1fm",d) or "无目标"))
	end)
end

task.spawn(function()
	while not dead do
		local n=0
		for _,pl in ipairs(P:GetPlayers()) do
			if pl.Character then n=n+1 hook(pl) end
		end
		stt.Text="监控中 · "..n.." 人"
		task.wait(1)
	end
end)
P.PlayerAdded:Connect(function(pl)
	pl.CharacterAdded:Connect(function() task.wait(1) hook(pl) end)
end)
for _,pl in ipairs(P:GetPlayers()) do hook(pl) end

log("[WX] 已启动 · PlaceId "..game.PlaceId)
openP()
