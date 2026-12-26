--== Blind people and vision ==
do local G=_G if type(G.gethui)~="function" then G.getgenv=G.getgenv or function() return G end G.gethui=function() local ok,h=pcall(function() return game:GetService("CoreGui") end) if ok and h then return h end return game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui",5) end end end
local P=game:GetService("Players")
local TS=game:GetService("TweenService")
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local LP=P.LocalPlayer
local function B(c,p) local o=Instance.new(c) for k,v in pairs(p) do if k~="Parent" then o[k]=v end end if p.Parent then o.Parent=p.Parent end return o end
local function SP() local ok,h=pcall(function() return gethui() end) if ok and typeof(h)=="Instance" then return h end local ok2,c=pcall(function() return game:GetService("CoreGui") end) if ok2 and typeof(c)=="Instance" then return c end return LP.PlayerGui end
for _,g in ipairs(SP():GetChildren()) do local n=g.Name if n=="blind_ui" or n=="blind_pick" or string.sub(n,1,9)=="blind_esp" then pcall(function() g:Destroy() end) end end
if game.PlaceId~=112270456220062 then
	local sg=B("ScreenGui",{IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=9000,Parent=SP()})
	B("TextLabel",{Size=UDim2.fromScale(1,0.12),Position=UDim2.fromScale(0,0.44),BackgroundColor3=Color3.fromRGB(20,20,24),TextColor3=Color3.fromRGB(255,140,140),Font=Enum.Font.GothamBold,TextSize=16,Text="此脚本不支持当前游戏 · "..tostring(game.PlaceId),Parent=sg})
	task.delay(6,function() pcall(function() sg:Destroy() end) end)
	return
end
local C={bg=Color3.fromRGB(238,233,223),row=Color3.fromRGB(243,237,227),off=Color3.fromRGB(212,204,191),accent=Color3.fromRGB(190,74,64),txt=Color3.fromRGB(38,38,38),dim=Color3.fromRGB(108,103,95)}
local F={TrPos="顶部",BoxMd="2D"}
local gui=B("ScreenGui",{Name="blind_ui",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=60})
gui.Parent=SP()
local vp=workspace.CurrentCamera.ViewportSize
local PW,PH=340,250
local pn=B("Frame",{Size=UDim2.fromOffset(PW,PH),Position=UDim2.fromOffset(math.floor((vp.X-PW)/2),math.floor((vp.Y-PH)/2)),BackgroundColor3=C.bg,BackgroundTransparency=0.03,BorderSizePixel=0,ZIndex=100,Parent=gui})
B("UIStroke",{Color=Color3.fromRGB(120,110,98),Transparency=0.5,Parent=pn})
local bar=B("Frame",{Size=UDim2.new(1,0,0,32),BackgroundTransparency=1,ZIndex=120,Parent=pn})
B("TextLabel",{Size=UDim2.new(1,-80,1,0),Position=UDim2.fromOffset(14,0),BackgroundTransparency=1,Text="Blind people and vision",Font=Enum.Font.GothamBold,TextSize=13,TextColor3=C.accent,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=122,Parent=bar})
local minBtn=B("TextButton",{Size=UDim2.fromOffset(34,32),Position=UDim2.new(1,-68,0.5,0),AnchorPoint=Vector2.new(0,0.5),BackgroundTransparency=1,Text="－",Font=Enum.Font.GothamBold,TextSize=16,TextColor3=C.dim,ZIndex=125,Parent=bar})
local close=B("TextButton",{Size=UDim2.fromOffset(34,32),Position=UDim2.new(1,-34,0.5,0),AnchorPoint=Vector2.new(0,0.5),BackgroundTransparency=1,Text="×",Font=Enum.Font.GothamBold,TextSize=18,TextColor3=C.dim,ZIndex=125,Parent=bar})
B("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,32),BackgroundColor3=C.off,BackgroundTransparency=0.1,BorderSizePixel=0,ZIndex=118,Parent=pn})
local side=B("Frame",{Size=UDim2.new(0,74,1,-33),Position=UDim2.fromOffset(0,33),BackgroundColor3=Color3.fromRGB(230,222,210),BorderSizePixel=0,ZIndex=300,Parent=pn})
local slay=Instance.new("UIListLayout") slay.Padding=UDim.new(0,4) slay.SortOrder=Enum.SortOrder.LayoutOrder slay.Parent=side
local spad=Instance.new("UIPadding") spad.PaddingLeft=UDim.new(0,6) spad.PaddingRight=UDim.new(0,6) spad.PaddingTop=UDim.new(0,6) spad.Parent=side
local function mkPageBtn(txt,order) return B("TextButton",{Size=UDim2.new(1,0,0,26),BackgroundColor3=C.row,BorderSizePixel=0,Text=txt,Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=C.txt,AutoButtonColor=false,LayoutOrder=order,ZIndex=301,Parent=side}) end
local espBtn=mkPageBtn("ESP",1)
local baseBtn=mkPageBtn("基础功能",2)
local blindBtn=mkPageBtn("失明者功能",3)
local function mkPage() return B("ScrollingFrame",{Size=UDim2.new(1,-84,1,-44),Position=UDim2.fromOffset(80,38),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollBarImageColor3=C.off,CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,ZIndex=108,Visible=false,Parent=pn}) end
local bodyE=mkPage()
local bodyB=mkPage()
local bodyK=mkPage()
local cur=bodyE
local function showPage(p,btn)
	bodyE.Visible=(p==bodyE) bodyB.Visible=(p==bodyB) bodyK.Visible=(p==bodyK) cur=p
	for _,x in ipairs({espBtn,baseBtn,blindBtn}) do
		x.BackgroundColor3=(x==btn) and C.accent or C.row
		x.TextColor3=(x==btn) and Color3.new(1,1,1) or C.txt
	end
end
espBtn.MouseButton1Click:Connect(function() showPage(bodyE,espBtn) end)
baseBtn.MouseButton1Click:Connect(function() showPage(bodyB,baseBtn) end)
blindBtn.MouseButton1Click:Connect(function() showPage(bodyK,blindBtn) end)
showPage(bodyE,espBtn)
local function title(par,txt,yRef)
	B("TextLabel",{Size=UDim2.new(1,0,0,14),Position=UDim2.fromOffset(10,yRef.v),BackgroundTransparency=1,Text=txt,Font=Enum.Font.GothamMedium,TextSize=9,TextColor3=C.dim,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=131,Parent=par})
	yRef.v=yRef.v+18
end
local function rowToggle(par,yRef,label,key,cb)
	local row=B("TextButton",{Size=UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,yRef.v),BackgroundColor3=C.row,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=130,Parent=par})
	yRef.v=yRef.v+34
	B("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.4,Parent=row})
	B("TextLabel",{Size=UDim2.new(1,-56,1,0),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,Text=label,Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=C.txt,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=131,Parent=row})
	local sw=B("Frame",{Size=UDim2.fromOffset(32,18),Position=UDim2.new(1,-42,0.5,-9),BackgroundColor3=F[key] and C.accent or C.off,BorderSizePixel=0,ZIndex=131,Parent=row})
	B("UIStroke",{Color=Color3.fromRGB(95,88,80),Transparency=0.3,Parent=sw})
	local kn=B("Frame",{Size=UDim2.fromOffset(14,14),Position=UDim2.fromOffset(F[key] and 16 or 2,2),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=132,Parent=sw})
	row.MouseButton1Click:Connect(function()
		F[key]=not F[key]
		sw.BackgroundColor3=F[key] and C.accent or C.off
		TS:Create(kn,TweenInfo.new(0.18,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.fromOffset(F[key] and 16 or 2,2)}):Play()
		if cb then pcall(cb,F[key]) end
	end)
end
local openPick local yE={v=4} local yB={v=4} local yK={v=4}
title(bodyE,"基础 ESP",yE)
rowToggle(bodyE,yE,"名称（失明者看不到）","eNm")
rowToggle(bodyE,yE,"射线（通用）","eTr")
local pRow=B("TextButton",{Size=UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,yE.v),BackgroundColor3=C.row,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=130,Parent=bodyE})
yE.v=yE.v+34
B("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.4,Parent=pRow})
B("TextLabel",{Size=UDim2.new(1,-56,1,0),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,Text="射线位置",Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=C.txt,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=131,Parent=pRow})
local pVal=B("TextLabel",{Size=UDim2.new(0,52,1,0),Position=UDim2.new(1,-58,0,0),BackgroundTransparency=1,Text=F.TrPos,Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=C.accent,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=131,Parent=pRow})
rowToggle(bodyE,yE,"方框（通用）","eBx")
local bxRow=B("TextButton",{Size=UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,yE.v),BackgroundColor3=C.row,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=130,Parent=bodyE})
yE.v=yE.v+34
B("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.4,Parent=bxRow})
B("TextLabel",{Size=UDim2.new(1,-56,1,0),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,Text="方框模式",Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=C.txt,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=131,Parent=bxRow})
local bxVal=B("TextLabel",{Size=UDim2.new(0,52,1,0),Position=UDim2.new(1,-58,0,0),BackgroundTransparency=1,Text=F.BoxMd,Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=C.accent,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=131,Parent=bxRow})
-- 方框模式点击在下方 pick 区统一绑定
rowToggle(bodyE,yE,"距离（失明者看不到）","eDs")
rowToggle(bodyE,yE,"高亮（失明者看不到）","eHl")
title(bodyE,"其他 ESP",yE)
rowToggle(bodyE,yE,"香蕉 高亮","eBanHl")
rowToggle(bodyE,yE,"香蕉 名称","eBanNm")
rowToggle(bodyE,yE,"香蕉 距离","eBanDs")
rowToggle(bodyE,yE,"香蕉 射线","eBanTr")
rowToggle(bodyE,yE,"陷阱 ESP","eTrp")
rowToggle(bodyE,yE,"陷阱 ESP 射线","eTrpTr")
title(bodyE,"特殊模式",yE)
rowToggle(bodyE,yE,"ESP盲人（红）","eBlind")
rowToggle(bodyE,yE,"ESP有枪的人（蓝）","eGun")
local smNote=B("TextLabel",{Size=UDim2.new(1,0,0,26),Position=UDim2.fromOffset(8,yE.v),BackgroundTransparency=1,Text="只在特殊模式开启这两个，不然会很乱",Font=Enum.Font.GothamMedium,TextSize=8,TextColor3=C.dim,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,ZIndex=131,Parent=bodyE})
yE.v=yE.v+30
local SMHL=setmetatable({},{__mode="k"})
local function smRole(pl)
	local bat,gun=false,false
	local function scan(n)
		n=string.lower(tostring(n))
		if string.find(n,"batte",1,true) or string.find(n,"batter",1,true) or string.find(n,"baseball",1,true) or string.find(n,"棒球",1,true) then bat=true end
		if string.find(n,"fusil",1,true) or string.find(n,"pompe",1,true) or string.find(n,"shotgun",1,true) or string.find(n,"枪",1,true) then gun=true end
	end
	local ch=pl.Character
	local bp=pl:FindFirstChild("Backpack")
	for _,c in ipairs({bp,ch}) do
		if c then
			for _,d in ipairs(c:GetChildren()) do
				if d:IsA("Tool") then
					if d:FindFirstChild("ClientBatte") then bat=true end
					if d:FindFirstChild("ClientFusil") then gun=true end
					scan(d.Name)
					for _,x in ipairs(d:GetChildren()) do scan(x.Name) end
				end
			end
		end
	end
	pcall(function()
		if pl.Team then scan(pl.Team.Name) end
		for _,k in ipairs({"Role","role","Class","Type","Team","Rank"}) do
			local v=pl:GetAttribute(k)
			if type(v)=="string" then scan(v) end
		end
	end)
	if gun then return "gun" end
	if bat then return "bat" end
	return nil
end
local smT=0
RS.Heartbeat:Connect(function(dt)
	if not gui.Parent then return end
	smT=smT+dt
	if smT<0.3 then return end
	smT=0
	for _,pl in ipairs(P:GetPlayers()) do
		local h=SMHL[pl]
		if pl==LP then
			if h then h.Enabled=false end
		else
			local r=smRole(pl)
			local col=nil
			if r=="bat" and F.eBlind then col=Color3.fromRGB(255,60,60)
			elseif r=="gun" and F.eGun then col=Color3.fromRGB(60,120,255) end
			local c2=pl.Character
			if col and c2 then
				if not h or not h.Parent then
					h=Instance.new("Highlight")
					h.Name="bdsm"
					h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
					h.Parent=workspace
					SMHL[pl]=h
				end
				h.Adornee=c2
				h.FillColor=col
				h.OutlineColor=col
				h.FillTransparency=0.35
				h.OutlineTransparency=0
				h.Enabled=true
				pcall(function() c2:SetAttribute("wxsm",r) end)
			else
				if h then h.Enabled=false end
				pcall(function() if c2 then c2:SetAttribute("wxsm","") end end)
			end
		end
	end
end)
title(bodyB,"基础功能",yB)
rowToggle(bodyB,yB,"防滑","antiSlip")
rowToggle(bodyB,yB,"防布娃娃","noRag",function(v) local f=F["_on_noRag"] if f then pcall(f,v) end end)
rowToggle(bodyB,yB,"防抱","noGrab")
rowToggle(bodyB,yB,"防香蕉","noBanana",function(v) local f=F["_on_touch"] if f then pcall(f,v) end end)
rowToggle(bodyB,yB,"防陷阱","noTrap",function(v) local f=F["_on_touch"] if f then pcall(f,v) end end)
title(bodyK,"失明者功能",yK)
local TP_WAIT=0.25
local HIT_HOLD=0.35
local SWING_GAP=1.3
local function rowBtn(par,yRef,label,cb)
	local row=B("TextButton",{Size=UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,yRef.v),BackgroundColor3=C.row,BorderSizePixel=0,Text=label,Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=C.txt,AutoButtonColor=false,ZIndex=130,Parent=par})
	yRef.v=yRef.v+34
	B("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.4,Parent=row})
	row.MouseButton1Click:Connect(function() pcall(cb) end)
end
local function myTool()
	local ch=LP.Character
	local t=ch and ch:FindFirstChildOfClass("Tool")
	if t then return t end
	local bp=LP:FindFirstChild("Backpack")
	return bp and bp:FindFirstChildOfClass("Tool")
end
local function tp(cf)
	local ch=LP.Character
	local hr=ch and ch:FindFirstChild("HumanoidRootPart")
	if hr then hr.CFrame=cf pcall(function() hr.AssemblyLinearVelocity=Vector3.zero end) end
end
local function tgt(p)
	local c=p and p.Character
	if not c then return nil end
	return c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
end
local function glueTo(p,dur,swing)
	local ch=LP.Character
	local hr=ch and ch:FindFirstChild("HumanoidRootPart")
	if not hr then return end
	local w=ch and ch:FindFirstChildOfClass("Tool")
	local t0=os.clock()
	while os.clock()-t0<dur do
		local t=tgt(p)
		if not (t and t.Parent and hr.Parent) then break end
		pcall(function()
			hr.CFrame=t.CFrame
			hr.AssemblyLinearVelocity=Vector3.zero
		end)
		if swing and w then pcall(function() w:Activate() end) end
		task.wait()
	end
end
local function ready()
	local ch=LP.Character
	if not ch then return nil end
	local w=myTool()
	if not w then return nil end
	if w.Parent~=ch then pcall(function() w.Parent=ch end) task.wait(0.06) end
	return w,ch
end
rowBtn(bodyK,yK,"击杀所有人",function()
	local w,ch=ready()
	if not w then return end
	local hr=ch:FindFirstChild("HumanoidRootPart")
	if not hr then return end
	local home=hr.CFrame
	local list={}
	for _,p in ipairs(P:GetPlayers()) do
		if p~=LP then
			local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			if h and h.Health>0 then list[#list+1]=p end
		end
	end
	for _,p in ipairs(list) do
		local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if h and h.Health>0 then
			glueTo(p,0.18,false)
			glueTo(p,HIT_HOLD,true)
			pcall(function() w:Activate() end)
			task.wait(math.max(SWING_GAP-(0.18+HIT_HOLD),0))
		end
	end
	tp(home)
end)
rowBtn(bodyK,yK,"击杀最近的人",function()
	local w,ch=ready()
	if not w then return end
	local hr=ch:FindFirstChild("HumanoidRootPart")
	if not hr then return end
	local best,bd=nil,1e9
	for _,p in ipairs(P:GetPlayers()) do
		if p~=LP then
			local t=tgt(p)
			local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			if t and h and h.Health>0 then
				local d=(t.Position-hr.Position).Magnitude
				if d<bd then bd=d best=p end
			end
		end
	end
	if not best then return end
	local home=hr.CFrame
	glueTo(best,0.18,false)
	glueTo(best,HIT_HOLD,true)
	pcall(function() w:Activate() end)
	tp(home)
end)
rowToggle(bodyK,yK,"恢复视野","seeFix",function(v) local f=F["_on_seeFix"] if f then pcall(f,v) end end)
local pickGui=B("ScreenGui",{Name="blind_pick",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=9000,Enabled=false,Parent=SP()})
gui.Destroying:Connect(function() pcall(function() pickGui:Destroy() end) end)
local shade=B("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=1,Parent=pickGui})
local box=B("Frame",{Size=UDim2.fromOffset(130,216),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=C.bg,BackgroundTransparency=1,BorderSizePixel=0,ZIndex=2,Parent=pickGui})
B("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.35,Parent=box})
local opts={}
local function closePick()
	TS:Create(box,TweenInfo.new(0.15,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{BackgroundTransparency=1}):Play()
	for _,b in ipairs(opts) do TS:Create(b,TweenInfo.new(0.13),{BackgroundTransparency=1,TextTransparency=1}):Play() end
	task.delay(0.16,function() pickGui.Enabled=false end)
end
openPick=function(list,cur,cb)
	for _,b in ipairs(opts) do pcall(function() b:Destroy() end) end
	opts={}
	local n=#list
	box.Size=UDim2.fromOffset(130,n*50+16)
	for i=1,n do
		local val=list[i]
		local b=B("TextButton",{Size=UDim2.new(1,-16,0,44),Position=UDim2.fromOffset(8,(i-1)*50+8),BackgroundColor3=C.row,BorderSizePixel=0,Text=val,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=(val==cur) and C.accent or C.txt,AutoButtonColor=false,BackgroundTransparency=1,TextTransparency=1,ZIndex=3,Parent=box})
		B("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.4,Parent=b})
		opts[#opts+1]=b
		b.MouseButton1Click:Connect(function()
			for _,o in ipairs(opts) do o.TextColor3=(o==b) and C.accent or C.txt end
			closePick()
			if cb then pcall(cb,val) end
		end)
	end
	pickGui.Enabled=true
	box.BackgroundTransparency=1
	TS:Create(box,TweenInfo.new(0.24,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundTransparency=0.03}):Play()
	task.delay(0.04,function()
		for _,b in ipairs(opts) do TS:Create(b,TweenInfo.new(0.2),{BackgroundTransparency=0,TextTransparency=0}):Play() end
	end)
end
shade.MouseButton1Click:Connect(closePick)
pRow.MouseButton1Click:Connect(function()
	openPick({"顶部","底部","头部","跟随"},F.TrPos,function(v) F.TrPos=v pVal.Text=v end)
end)
bxRow.MouseButton1Click:Connect(function()
	openPick({"2D","3D"},F.BoxMd,function(v) F.BoxMd=v bxVal.Text=v end)
end)
local ESPG=B("ScreenGui",{Name="blind_esp_"..tostring(math.random(100000,999999)),ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=998,Parent=SP()})
local ES={} local cam=nil
local function newText() return B("TextLabel",{BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=12,TextStrokeTransparency=0.45,TextColor3=Color3.new(1,1,1),Size=UDim2.fromOffset(180,14),AnchorPoint=Vector2.new(0.5,0),Visible=false,Parent=ESPG}) end
local function anchorOf(o) if o:IsA("BasePart") then return o end local h=o:FindFirstChild("Handle") or o.PrimaryPart or o:FindFirstChild("Head") if h and h:IsA("BasePart") then return h end return o:FindFirstChildWhichIsA("BasePart",true) end
local function getES(inst)
	local d=ES[inst]
	if d then return d end
	d={}
	d.n=newText() d.d=newText()
	d.b=B("Frame",{BackgroundTransparency=1,BorderSizePixel=0,Visible=false,AnchorPoint=Vector2.new(0,0),Parent=ESPG})
	d.bs=B("UIStroke",{Thickness=1.2,Parent=d.b})
	d.t=B("Frame",{BorderSizePixel=0,Visible=false,AnchorPoint=Vector2.new(0.5,0.5),Parent=ESPG})
	ES[inst]=d
	return d
end
local function dropES(inst)
	local d=ES[inst]
	if not d then return end
	for _,o in pairs(d) do
		if type(o)=="table" then for _,f in ipairs(o) do pcall(function() f:Destroy() end) end
		else pcall(function() o:Destroy() end) end
	end
	ES[inst]=nil
end
local function hideES(d)
	if not d then return end
	d.n.Visible=false d.d.Visible=false d.b.Visible=false d.t.Visible=false
	if d.e then for i=1,12 do d.e[i].Visible=false end end
	if d.hl then pcall(function() d.hl:Destroy() end) d.hl=nil end
end
local function setHL(inst,d,col)
	if not inst then return end
	local ad=inst
	if inst:IsA("Tool") then ad=anchorOf(inst) or inst end
	if not ad then return end
	if d.hl and d.hl.Adornee~=ad then pcall(function() d.hl:Destroy() end) d.hl=nil end
	if not d.hl or not d.hl.Parent then
		d.hl=B("Highlight",{Name="blindhl",Adornee=ad,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillTransparency=0.6,Parent=ad})
	end
	d.hl.Enabled=true d.hl.FillColor=col d.hl.OutlineColor=col
end
local function draw(inst,hp,rp,d,col,label,trOv,noBox,ov)
	local a=cam:WorldToViewportPoint(hp)
	local b=cam:WorldToViewportPoint(rp)
	local vpv=cam.ViewportSize
	local cx=(a.X+b.X)/2
	local on=(a.Z>0 and b.Z>0 and a.X>-120 and a.X<vpv.X+120 and a.Y>-120 and a.Y<vpv.Y+120)
	local showNm=F.eNm local showDs=F.eDs
	if ov then showNm=ov.nm showDs=ov.ds end
	d.n.Visible=false d.d.Visible=false
	if showNm and on then
		d.n.Text=label d.n.TextColor3=col
		d.n.Position=UDim2.fromOffset(cx,a.Y-30) d.n.Visible=true
	end
	if showDs and on then
		local fb=cam:WorldToViewportPoint(rp-Vector3.new(0,3,0))
		d.d.Text=math.floor((cam.CFrame.Position-rp).Magnitude).."m" d.d.TextColor3=col
		d.d.Position=UDim2.fromOffset(cx,fb.Y+6) d.d.Visible=true
	end
	if F.eBx and on and not noBox then
		if F.BoxMd=="3D" then
			d.b.Visible=false
			if not d.e then
				d.e={}
				for i=1,12 do d.e[i]=B("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BorderSizePixel=0,Visible=false,ZIndex=900,Parent=ESPG}) end
			end
			local lk=cam.CFrame.LookVector
			local yaw=math.atan2(-lk.X,-lk.Z)
			local base=CFrame.new(rp)*CFrame.Angles(0,yaw,0)
			local sz=Vector3.new(2.4,3.6,2.4)
			local cs={} local ci=1
			for sx=-1,1,2 do for sy=-1,1,2 do for szn=-1,1,2 do
				local wp=base*CFrame.new(sx*sz.X*0.5,sy*sz.Y*0.5,szn*sz.Z*0.5)
				local s,vis=cam:WorldToViewportPoint(wp.Position)
				cs[ci]={X=s.X,Y=s.Y,Z=s.Z,on=vis} ci=ci+1
			end end end
			local EDGES={{1,5},{2,6},{3,7},{4,8},{1,3},{2,4},{5,7},{6,8},{1,2},{3,4},{5,6},{7,8}}
			for k,e in ipairs(EDGES) do
				local c1,c2=cs[e[1]],cs[e[2]]
				local f=d.e[k]
				if c1.on and c2.on and c1.Z>0 and c2.Z>0 then
					local dx,dy=c2.X-c1.X,c2.Y-c1.Y
					f.Size=UDim2.new(0,math.max(math.sqrt(dx*dx+dy*dy),1),0,1.5)
					f.Position=UDim2.fromOffset((c1.X+c2.X)/2,(c1.Y+c2.Y)/2)
					f.Rotation=math.deg(math.atan2(dy,dx))
					f.BackgroundColor3=col f.Visible=true
				else f.Visible=false end
			end
		else
			if d.e then for i=1,12 do d.e[i].Visible=false end end
			local rv=cam.CFrame.RightVector
			local pt=cam:WorldToViewportPoint(hp+Vector3.new(0,0.6,0))
			local pb=cam:WorldToViewportPoint(rp-Vector3.new(0,2.6,0))
			if pt.Z>0 and pb.Z>0 then
				local a1=cam:WorldToViewportPoint(rp+rv*2.4)
				local a2=cam:WorldToViewportPoint(rp-rv*2.4)
				local x1=math.min(a1.X,a2.X) local x2=math.max(a1.X,a2.X)
				local y1=math.min(pt.Y,pb.Y) local y2=math.max(pt.Y,pb.Y)
				d.b.Position=UDim2.fromOffset(x1,y1)
				d.b.Size=UDim2.fromOffset(math.max(x2-x1,1),math.max(y2-y1,1))
				d.bs.Color=col d.b.Visible=true
			else d.b.Visible=false end
		end
	else
		d.b.Visible=false
		if d.e then for i=1,12 do d.e[i].Visible=false end end
	end
	local doTr=(trOv==nil) and F.eTr or trOv
	if doTr and on then
		local ax,ay=vpv.X/2,vpv.Y
		if F.TrPos=="顶部" then ax,ay=vpv.X/2,0
		elseif F.TrPos=="底部" then ax,ay=vpv.X/2,vpv.Y
		elseif F.TrPos=="头部" then
			local hd=LP.Character and LP.Character:FindFirstChild("Head")
			if hd then local s=cam:WorldToViewportPoint(hd.Position) ax,ay=s.X,s.Y end
		else ax,ay=F.TX or vpv.X/2,F.TY or vpv.Y end
		local tx,ty=cx,(a.Y+b.Y)/2 local dx,dy=tx-ax,ty-ay
		d.t.Size=UDim2.new(0,math.sqrt(dx*dx+dy*dy),0,1.2)
		d.t.Position=UDim2.new(0,(ax+tx)/2,0,(ay+ty)/2)
		d.t.Rotation=math.deg(math.atan2(dy,dx))
		d.t.BackgroundColor3=col d.t.Visible=true
	else d.t.Visible=false end
end
local BAN={} local TRA={}
local KB={"banana","banane","peel","peau"}
local KT={"beartrap","trap","piège","piege","machoire","夹"}
local function hasAny(n,t) for _,k in ipairs(t) do if string.find(n,k,1,true) then return true end end return false end
local function reg(o)
	if not (o:IsA("BasePart") or o:IsA("Model") or o:IsA("Tool")) then return end
	local n=string.lower(o.Name)
	if string.find(n,"apercu",1,true) or string.find(n,"viewmodel",1,true) or string.find(n,"camera",1,true) then return end
	if hasAny(n,KB) then BAN[o]=true return end
	if hasAny(n,KT) then TRA[o]=true return end
	if o:FindFirstChild("ClientBanana") then BAN[o]=true return end
	if o:FindFirstChild("ClientBearTrap") then TRA[o]=true return end
end
workspace.DescendantAdded:Connect(reg)
for _,o in ipairs(workspace:GetDescendants()) do reg(o) end
for _,pl in ipairs(P:GetPlayers()) do
	local bp=pl:FindFirstChild("Backpack")
	if bp then for _,o in ipairs(bp:GetDescendants()) do reg(o) end end
	local c=pl.Character
	if c then for _,o in ipairs(c:GetDescendants()) do reg(o) end end
end
local function posOf(o)
	local h=anchorOf(o)
	if not h then return nil end
	local r=o:FindFirstChild("HumanoidRootPart") or h
	if not r:IsA("BasePart") then r=h end
	return h.Position,r.Position
end
local function dead(o)
	if not o or not o.Parent then return true end
	if o:IsA("BasePart") and o.Transparency>=1 then return true end
	if o:IsA("Model") and not o:FindFirstChildWhichIsA("BasePart",true) then return true end
	return false
end
local function tickSet(set,on,col,label,tr,ov)
	for inst in pairs(set) do
		if dead(inst) then
			set[inst]=nil dropES(inst)
		elseif not inst:IsDescendantOf(workspace) then
			set[inst]=nil dropES(inst)
		elseif inst:IsDescendantOf(workspace.CurrentCamera) then
			hideES(ES[inst])
		elseif LP.Character and inst:IsDescendantOf(LP.Character) then
			hideES(ES[inst])
		else
			local d=ES[inst]
			if not on then hideES(d) else
				local hp,rp=posOf(inst)
				if hp then
					d=getES(inst)
					draw(inst,hp,rp,d,col,label,tr,true,ov)
					if not ov or ov.hl then setHL(inst,d,col)
					elseif d.hl then pcall(function() d.hl:Destroy() end) d.hl=nil end
				else hideES(d) end
			end
		end
	end
end
RS.RenderStepped:Connect(function()
	if not gui.Parent then return end
	cam=workspace.CurrentCamera
	if not cam then return end
	for _,p in ipairs(P:GetPlayers()) do
		if p~=LP then
			local ch=p.Character
			local hd=ch and ch:FindFirstChild("Head")
			local rt=ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso"))
			local hu=ch and ch:FindFirstChildOfClass("Humanoid")
			if hd and rt and hu and hu.Health>0 then
				local d=getES(p)
				draw(p,hd.Position,rt.Position,d,Color3.fromRGB(255,255,255),p.Name)
				if F.eHl and (not ch:GetAttribute("wxsm") or ch:GetAttribute("wxsm")=="") then
					setHL(ch,d,Color3.fromRGB(255,255,255))
				elseif d.hl and ch:GetAttribute("wxsm") and ch:GetAttribute("wxsm")~="" then
					d.hl.Enabled=false
				elseif d.hl and not F.eHl then
					pcall(function() d.hl:Destroy() end) d.hl=nil
				end
			else hideES(ES[p]) end
		end
	end
	tickSet(BAN,F.eBanHl,Color3.fromRGB(250,238,150),"banana",F.eBanTr or false,{nm=F.eBanNm,ds=F.eBanDs,hl=F.eBanHl})
	tickSet(TRA,F.eTrp,Color3.fromRGB(0,200,255),"trap",F.eTrpTr or false)
	for inst in pairs(ES) do if inst:IsA("Player") and not inst.Parent then dropES(inst) end end
end)
UIS.InputBegan:Connect(function(i,g)
	if g then return end
	if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then F.TX,F.TY=i.Position.X,i.Position.Y end
end)
local function slipKill()
	local ch=LP.Character
	local hu=ch and ch:FindFirstChildOfClass("Humanoid")
	local hr=ch and ch:FindFirstChild("HumanoidRootPart")
	if not (hu and hr) then return end
	for _,v in ipairs(ch:GetDescendants()) do
		if v:IsA("LinearVelocity") or v:IsA("AlignPosition") or v:IsA("BodyVelocity") or v:IsA("VectorForce") then
			pcall(function() v.Enabled=false end)
		elseif v:IsA("BasePart") then
			local pp=v.CustomPhysicalProperties
			if not pp or pp.FrictionWeight<90 then pcall(function() v.CustomPhysicalProperties=PhysicalProperties.new(1.2,20,0,200,200) end) end
		end
	end
	local mv=hu.MoveDirection
	local v=hr.AssemblyLinearVelocity
	local sp=hu.WalkSpeed
	if mv.Magnitude<0.05 then
		hr.AssemblyLinearVelocity=Vector3.new(0,math.min(v.Y,0),0)
		hr.AssemblyAngularVelocity=Vector3.zero
	else
		local u=mv.Unit
		hr.AssemblyLinearVelocity=Vector3.new(u.X*sp,v.Y,u.Z*sp)
	end
end
RS.RenderStepped:Connect(function() if gui.Parent and F.antiSlip then pcall(slipKill) end end)
RS.Stepped:Connect(function() if gui.Parent and F.antiSlip then pcall(slipKill) end end)
F["_on_noRag"]=function(on)
	local hu=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if hu then
		pcall(function() hu:SetStateEnabled(Enum.HumanoidStateType.Physics,not on) end)
		pcall(function() hu:SetStateEnabled(Enum.HumanoidStateType.FallingDown,not on) end)
		pcall(function() hu:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,not on) end)
	end
end
RS.RenderStepped:Connect(function()
	if not gui.Parent or not F.noRag then return end
	local ch=LP.Character
	if not ch then return end
	local hum=ch:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if hum.PlatformStand then pcall(function() hum.PlatformStand=false end) end
	local st=hum:GetState()
	if st==Enum.HumanoidStateType.Physics or st==Enum.HumanoidStateType.FallingDown then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end) end
	for _,d in ipairs(ch:GetDescendants()) do
		if d:IsA("Attachment") and string.find(d.Name,"RagA",1,true) then pcall(function() d:Destroy() end) end
		if d:IsA("BallSocketConstraint") or d:IsA("HingeConstraint") then pcall(function() d:Destroy() end) end
	end
	pcall(function() ch:SetAttribute("Ragdoll",false) end)
end)
local function inCh(v,ch) return v~=nil and typeof(v)=="Instance" and v:IsDescendantOf(ch) end
local function freeFrom()
	local ch=LP.Character
	if not ch then return end
	local hum=ch:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local function chk(o)
		local ok,a,b=pcall(function() return o.Attachment0 or o.Part0,o.Attachment1 or o.Part1 end)
		if not ok or not a or not b then return end
		local am,bm=inCh(a,ch),inCh(b,ch)
		if (am and not bm) or (bm and not am) then pcall(function() o:Destroy() end) end
	end
	for _,p in ipairs(P:GetPlayers()) do
		if p~=LP then
			local c=p.Character
			if c and c.Parent then
				for _,o in ipairs(c:GetDescendants()) do
					if o:IsA("AlignPosition") or o:IsA("AlignOrientation") or o:IsA("BallSocketConstraint") or o:IsA("HingeConstraint") or o:IsA("Weld") or o:IsA("WeldConstraint") or o:IsA("Motor6D") then chk(o) end
				end
			end
		end
	end
	for _,o in ipairs(ch:GetDescendants()) do
		if o:IsA("AlignPosition") or o:IsA("AlignOrientation") or o:IsA("Weld") or o:IsA("WeldConstraint") or o:IsA("Motor6D") then chk(o) end
	end
	pcall(function() hum.PlatformStand=false end)
	pcall(function() hum.Sit=false end)
	local st=hum:GetState()
	if st==Enum.HumanoidStateType.Physics or st==Enum.HumanoidStateType.FallingDown then
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
	end
	local cm=workspace.CurrentCamera
	if cm and cm.CameraSubject~=hum then pcall(function() cm.CameraSubject=hum end) end
	pcall(function() hum.Jump=true end)
	for _,d in ipairs(ch:GetDescendants()) do
		if d:IsA("ProximityPrompt") then pcall(function() fireproximityprompt(d) end) end
	end
end
F["_on_touch"]=function(on)
	local ch=LP.Character
	if not ch then return end
	if on then return end
	if F.noBanana or F.noTrap then return end
	for _,v in ipairs(ch:GetDescendants()) do
		if v:IsA("BasePart") then pcall(function() v.CanTouch=true end) end
	end
end
local VIM=game:GetService("VirtualInputManager")
local ESCK={"escap","break","struggle","grab","挣脱","挣扎","点击","连点","clique","liberer"}
local function hitKey(n)
	n=string.lower(tostring(n))
	for _,k in ipairs(ESCK) do if string.find(n,k,1,true) then return true end end
	return false
end
local function tapBtn(b)
	local ok=pcall(function()
		local ap=b.AbsolutePosition local az=b.AbsoluteSize
		local x=ap.X+az.X*0.5 local y=ap.Y+az.Y*0.5
		VIM:SendMouseButtonEvent(x,y,0,true,game,1)
		VIM:SendMouseButtonEvent(x,y,0,false,game,1)
	end)
	if not ok then pcall(function() b:Activate() end) end
end
local function escBtn()
	local pg=LP:FindFirstChild("PlayerGui")
	if not pg then return nil end
	local best=nil
	for _,d in ipairs(pg:GetDescendants()) do
		if d:IsA("GuiButton") and d.Visible and d.AbsoluteSize.X>8 and d.AbsoluteSize.Y>8 then
			if hitKey(d.Name) then return d end
			if not best and d.AbsoluteSize.X<320 and d.AbsoluteSize.Y<180 then best=d end
		end
	end
	return best
end
local grabClock=0
RS.Heartbeat:Connect(function()
	if not gui.Parent then return end
	if not (F.noGrab or F.noTrap) then return end
	local t=os.clock()
	if t-grabClock<0.02 then return end
	grabClock=t
	local ch=LP.Character
	if not ch then return end
	local hum=ch:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local bad=false
	if hum.PlatformStand then bad=true end
	local st=hum:GetState()
	if st==Enum.HumanoidStateType.Physics or st==Enum.HumanoidStateType.FallingDown then bad=true end
	if not bad then
		for _,p in ipairs(P:GetPlayers()) do
			if p~=LP then
				local c=p.Character
				if c and c.Parent then
					for _,o in ipairs(c:GetChildren()) do
						if o:IsA("AlignPosition") or o:IsA("Weld") or o:IsA("WeldConstraint") then
							local ok,a,b=pcall(function() return o.Attachment0 or o.Part0,o.Attachment1 or o.Part1 end)
							if ok and ((inCh(a,ch) and not inCh(b,ch)) or (inCh(b,ch) and not inCh(a,ch))) then bad=true break end
						end
					end
				end
			end
		end
	end
	if not bad then return end
	local b=escBtn()
	if b then tapBtn(b) tapBtn(b) end
	pcall(function() hum.PlatformStand=false end)
	pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
end)
F["_on_seeFix"]=function(on)
	local L=game:GetService("Lighting")
	local SELF={Head=1,Torso=1,["Left Arm"]=1,["Right Arm"]=1,["Left Leg"]=1,["Right Leg"]=1,HumanoidRootPart=1,
	UpperTorso=1,LowerTorso=1,LeftUpperArm=1,LeftLowerArm=1,RightUpperArm=1,RightLowerArm=1,
	LeftUpperLeg=1,LeftLowerLeg=1,RightUpperLeg=1,RightLowerLeg=1,LeftHand=1,RightHand=1,LeftFoot=1,RightFoot=1}
	if not on then
		if F._sv then for k,v in pairs(F._sv) do pcall(function() L[k]=v end) end end
		F._sv=nil
		pcall(function() RS:UnbindFromRenderStep("blindSee") end)
		return
	end
	F._sv={ExposureCompensation=L.ExposureCompensation,Ambient=L.Ambient,OutdoorAmbient=L.OutdoorAmbient,Brightness=L.Brightness}
	pcall(function() RS:UnbindFromRenderStep("blindSee") end)
	local op=OverlapParams.new()
	op.FilterType=Enum.RaycastFilterType.Exclude
	RS:BindToRenderStep("blindSee",2000,function()
		if not F.seeFix or not gui.Parent then return end
		pcall(function()
			L.ExposureCompensation=0
			L.Ambient=Color3.fromRGB(180,180,180)
			L.OutdoorAmbient=Color3.fromRGB(180,180,180)
			L.Brightness=3
			L.FogEnd=100000
			L.FogStart=0
			for _,v in ipairs(L:GetChildren()) do
				if v:IsA("ColorCorrectionEffect") or v:IsA("BlurEffect") or v:IsA("SunRaysEffect") then v.Enabled=false end
				if v:IsA("Atmosphere") then v.Density=0 v.Haze=0 end
			end
		end)
		local ch=LP.Character
		local cm=workspace.CurrentCamera
		if ch then
			local hum=ch:FindFirstChildOfClass("Humanoid")
			if hum and cm and cm.CameraSubject~=hum then pcall(function() cm.CameraSubject=hum end) end
		end
		local function kill(o)
			if not o:IsA("BasePart") then return end
			if SELF[o.Name] then return end
			local c=o.Color
			if c.R<0.3 and c.G<0.3 and c.B<0.3 and o.Size.Magnitude>1.2 then
				pcall(function() o.LocalTransparencyModifier=1 end)
				pcall(function() o.Transparency=1 end)
				pcall(function() o.CanCollide=false end)
				pcall(function() o.CanTouch=false end)
				pcall(function() o.CanQuery=false end)
			end
		end
		if cm then for _,v in ipairs(cm:GetDescendants()) do kill(v) end end
		if ch then
			for _,v in ipairs(ch:GetDescendants()) do kill(v) end
			local hd=ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
			if hd then
				op.FilterDescendantsInstances={ch}
				local ok,parts=pcall(function() return workspace:GetPartBoundsInRadius(hd.Position,25,op) end)
				if ok and parts then
					for _,v in ipairs(parts) do kill(v) end
				end
			end
		end
	end)
end
local icon=B("TextButton",{Size=UDim2.fromOffset(32,32),Position=pn.Position,BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=0.58,BorderSizePixel=0,ZIndex=100,Visible=false,Text="",AutoButtonColor=false,Parent=gui})
B("UICorner",{CornerRadius=UDim.new(0.5,0),Parent=icon})
B("UIStroke",{Color=Color3.fromRGB(255,255,255),Transparency=0.4,Thickness=1.4,Parent=icon})
B("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="ZEN-NIN",Font=Enum.Font.GothamBold,TextSize=10,TextColor3=C.accent,Parent=icon})
local idrag=false local i0=nil local iP=nil
icon.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then idrag=true i0=i.Position iP=icon.Position end end)
UIS.InputChanged:Connect(function(i) if not idrag then return end if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement then local d=i.Position-i0 icon.Position=UDim2.new(iP.X.Scale,iP.X.Offset+d.X,iP.Y.Scale,iP.Y.Offset+d.Y) end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then idrag=false end end)
local minOn=false
local pnHome=pn.Position
local iconHome=nil
minBtn.MouseButton1Click:Connect(function()
	if minOn then return end
	minOn=true
	pnHome=pn.Position
	side.Visible=false bodyE.Visible=false bodyB.Visible=false bodyK.Visible=false bar.Visible=false
	TS:Create(pn,TweenInfo.new(0.22,Enum.EasingStyle.Back,Enum.EasingDirection.In),{Size=UDim2.fromOffset(4,4),BackgroundTransparency=1}):Play()
	task.delay(0.22,function()
		pn.Visible=false
		if not iconHome then iconHome=pnHome end
		icon.Size=UDim2.fromOffset(6,6) icon.Position=iconHome icon.Visible=true
		TS:Create(icon,TweenInfo.new(0.24,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(32,32)}):Play()
	end)
end)
icon.MouseButton1Click:Connect(function()
	if not minOn then return end
	icon.Visible=false
	iconHome=icon.Position
	pn.Position=pnHome
	pn.Visible=true pn.BackgroundTransparency=0.03 pn.Size=UDim2.fromOffset(4,4)
	bar.Visible=true side.Visible=true
	TS:Create(pn,TweenInfo.new(0.26,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(PW,PH)}):Play()
	task.delay(0.08,function() if cur==bodyE then bodyE.Visible=true elseif cur==bodyB then bodyB.Visible=true else bodyK.Visible=true end end)
	minOn=false
end)
local drag=false local d0=nil local dP=nil
bar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true d0=i.Position dP=pn.Position end end)
UIS.InputChanged:Connect(function(i) if not drag then return end if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement then local d=i.Position-d0 pn.Position=UDim2.new(dP.X.Scale,dP.X.Offset+d.X,dP.Y.Scale,dP.Y.Offset+d.Y) end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
close.MouseButton1Click:Connect(function()
	for inst in pairs(ES) do dropES(inst) end
	pcall(function() ESPG:Destroy() end) pcall(function() pickGui:Destroy() end) gui:Destroy()
end)
