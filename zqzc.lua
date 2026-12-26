--====== ZEN-NIN · 最强战场 面板 zqzc.lua（全重写）======
-- 暗色玻璃面板 · 6 页签 · 攻击/弹反/自瞄/透视/传送/飞行
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local TS=game:GetService("TweenService")
local WS=game:GetService("Workspace")
local LP=Players.LocalPlayer

local C={
	bg=Color3.fromRGB(12,12,16),
	card=Color3.fromRGB(26,26,33),
	card2=Color3.fromRGB(38,38,48),
	line=Color3.fromRGB(60,57,52),
	txt=Color3.fromRGB(240,238,232),
	dim=Color3.fromRGB(146,143,136),
	accent=Color3.fromRGB(226,178,104),
	red=Color3.fromRGB(196,84,74),
	green=Color3.fromRGB(118,206,150),
}

local S={
	-- 战斗
	autoM1=false,m1Int=0.22,
	autoBlock=false,
	autoParry=false,parryRange=32,
	autoUlt=false,autoSkill=false,
	aimOn=false,aimRange=160,
	-- 自动
	farmOn=false,farmPrio="最近",farmRange=400,tpOff=3,
	auraOn=false,auraRange=14,
	-- 移动
	spdOn=false,spd=16,
	jmpOn=false,jmp=50,
	infJump=false,noStun=false,
	flyOn=false,flySpd=70,
	-- 传送
	tpPlayer="",tpFollow=false,land="地图",
	-- 视觉
	espOn=false,espHp=true,espDist=true,hlTarget=false,
	-- 面板
	panelTr=0,
}
_G.ZQZC_STATE=S

--==== 清理旧面板 ====
local core=(gethui and gethui()) or game:GetService("CoreGui")
pcall(function()
	for _,n in ipairs({"ZQZC_Panel","ZQZC_Icon"}) do
		local o=core:FindFirstChild(n)
		if o then o:Destroy() end
	end
end)

--==== 小工具 ====
local function mk(cls,props,parent)
	local o=Instance.new(cls)
	for k,v in pairs(props) do if k~="Parent" then o[k]=v end end
	if parent then o.Parent=parent end
	return o
end
local function corner(o,r)
	return mk("UICorner",{CornerRadius=UDim.new(0,r)},o)
end
local function stroke(o,col,tr,th)
	return mk("UIStroke",{Color=col,Transparency=tr or 0,Thickness=th or 1},o)
end
local function me()
	local ch=LP.Character
	if not ch then return nil,nil,nil end
	return ch,ch:FindFirstChild("HumanoidRootPart"),ch:FindFirstChildOfClass("Humanoid")
end
local function myRoot()
	local ch=LP.Character
	return ch and ch:FindFirstChild("HumanoidRootPart")
end
local function isEnemy(pl)
	return pl~=LP and not (LP.Team and pl.Team and LP.Team==pl.Team)
end

--==== 远程 Communicate ====
local RS=game:GetService("ReplicatedStorage")
local commCache=nil
local commPath="未检测"
local function comm()
	local ch=LP.Character
	if ch then
		local c=ch:FindFirstChild("Communicate")
		if c and c:IsA("RemoteEvent") then
			commCache=c
			commPath="Character.Communicate"
			return c
		end
		local d=ch:FindFirstChild("Communicate",true)
		if d and d:IsA("RemoteEvent") then
			commCache=d
			commPath="Character>…>Communicate"
			return d
		end
	end
	local live=WS:FindFirstChild("Live")
	if live then
		local any=nil
		for _,d in ipairs(live:GetDescendants()) do
			if d:IsA("RemoteEvent") and d.Name=="Communicate" then
				local m=d:FindFirstAncestorOfClass("Model")
				if m and (m.Name==LP.Name or Players:GetPlayerFromCharacter(m)==LP) then
					commCache=d
					commPath="Live>"..m.Name..">Communicate"
					return d
				end
				any=any or d
			end
		end
		if any then
			commCache=any
			commPath="Live>…>Communicate"
			return any
		end
	end
	local g=RS:FindFirstChild("Communicate",true)
	if g and g:IsA("RemoteEvent") then
		commCache=g
		commPath="ReplicatedStorage>…>Communicate"
		return g
	end
	if commCache and commCache.Parent then return commCache end
	commPath="未找到 Communicate"
	return nil
end
local function fire(p)
	local r=comm()
	if not r then return false end
	return pcall(function() r:FireServer(p) end)
end

--==== 目标选择 ====
local tgt=nil
local function pickTarget(range,prio)
	local ch,root,hum=me()
	if not ch or not root or not hum or hum.Health<=0 then return nil end
	local mp=root.Position
	local best,bestKey=nil,nil
	for _,pl in ipairs(Players:GetPlayers()) do
		if isEnemy(pl) then
			local c=pl.Character
			local h=c and c:FindFirstChildOfClass("Humanoid")
			local r=c and c:FindFirstChild("HumanoidRootPart")
			if h and r and h.Health>0 then
				local d=(r.Position-mp).Magnitude
				if d<=range then
					local k
					if prio=="残血" then k=h.Health+d*0.001
					elseif prio=="最高击杀" then k=-(pl:GetAttribute("Kills") or 0)+d*0.001
					else k=d end
					if not bestKey or k<bestKey then
						bestKey=k
						best={pl=pl,char=c,hrp=r,hum=h,dist=d}
					end
				end
			end
		end
	end
	return best
end

--==== 鼠标/瞄准 CFrame ====
local function camCF()
	local cam=WS.CurrentCamera
	if not cam then return nil end
	local o=cam.CFrame.Position
	local d=cam.CFrame.LookVector
	local pos=o+d*120
	local ok,res=pcall(function()
		local rp=RaycastParams.new()
		rp.FilterType=Enum.RaycastFilterType.Exclude
		local ch=LP.Character
		if ch then rp.FilterDescendantsInstances={ch} end
		local hit=WS:Raycast(o,d*300,rp)
		return hit and hit.Position or nil
	end)
	if ok and res then pos=res end
	return CFrame.lookAt(pos,pos+d)
end
local function aimAt(t)
	local ch,root=me()
	if not ch or not root or not t or not t.hrp or not t.hrp.Parent then return nil end
	local tp=t.hrp.Position
	local d=tp-root.Position
	if d.Magnitude<0.05 then return CFrame.new(tp) end
	d=d.Unit
	return CFrame.lookAt(tp,tp+d)
end
local function mouseCF()
	if S.aimOn then
		if tgt and tgt.hrp and tgt.hrp.Parent and tgt.hum and tgt.hum.Health>0 and tgt.dist<=S.aimRange then
			local cf=aimAt(tgt)
			if cf then return cf end
		end
		local t=pickTarget(S.aimRange,"最近")
		if t then
			tgt=t
			local cf=aimAt(t)
			if cf then return cf end
		end
	end
	return camCF()
end

--==== 劫持 M1 方向（自瞄） ====
pcall(function()
	if type(getrawmetatable)~="function" or type(getnamecallmethod)~="function" then return end
	local mt=getrawmetatable(game)
	if not mt or type(mt.__namecall)~="function" then return end
	if type(setreadonly)=="function" then pcall(setreadonly,mt,false) end
	local old=mt.__namecall
	local wrap=(type(newcclosure)=="function" and newcclosure) or function(f) return f end
	mt.__namecall=wrap(function(self,...)
		if S.aimOn and getnamecallmethod()=="FireServer" and typeof(self)=="Instance" and self.Name=="Communicate" then
			local a=table.pack(...)
			if a.n>0 and type(a[1])=="table" then
				local t=a[1]
				if t.Goal=="LeftClick" then
					local cf=mouseCF()
					if cf then t.MousePos=cf end
				end
			end
			return old(self,table.unpack(a,1,a.n))
		end
		return old(self,...)
	end)
end)

--==== 基本动作 ====
local blockHeld=false
local function faceTarget(t)
	local ch,root=me()
	if not root or not t or not t.hrp or not t.hrp.Parent then return false end
	local tp=t.hrp.Position
	local d=Vector3.new(tp.X-root.Position.X,0,tp.Z-root.Position.Z)
	if d.Magnitude<0.05 then return false end
	root.CFrame=CFrame.lookAt(root.Position,root.Position+d.Unit)
	return true
end
local function doM1()
	if S.aimOn and tgt and tgt.hrp and tgt.hrp.Parent and tgt.dist<=S.aimRange then
		pcall(faceTarget,tgt)
	end
	local payload={Goal="LeftClick"}
	local cf=mouseCF()
	if cf then payload.MousePos=cf end
	local ok=fire(payload)
	if ok then
		task.wait(0.05)
		fire({Goal="LeftClickRelease"})
	end
	return ok
end
local function pressF()
	local ok=fire({Goal="KeyPress",Key=Enum.KeyCode.F})
	if ok then blockHeld=true end
	return ok
end
local function releaseF()
	blockHeld=false
	fire({Goal="KeyRelease",Key=Enum.KeyCode.F})
end

local nextUlt=0
local function tryUlt()
	if os.clock()<nextUlt then return end
	local u=LP:GetAttribute("Ultimate") or 0
	if type(u)=="number" and u>=100 then
		nextUlt=os.clock()+1.2
		fire({MoveDirection=Vector3.new(0,0,0),Key=Enum.KeyCode.G,Goal="KeyPress"})
		task.spawn(function()
			task.wait(0.15)
			fire({Key=Enum.KeyCode.G,Goal="KeyRelease"})
		end)
	end
end

local nextSkill=0
local function trySkill()
	if os.clock()<nextSkill then return end
	local pg=LP:FindFirstChild("PlayerGui")
	local hb=pg and pg:FindFirstChild("Hotbar")
	local bk=hb and hb:FindFirstChild("Backpack")
	local list=bk and bk:FindFirstChild("Hotbar")
	if not list then nextSkill=os.clock()+0.3 return end
	local names={}
	for _,v in ipairs(list:GetChildren()) do
		if v:IsA("GuiObject") then
			local base=v:FindFirstChild("Base")
			local tn=base and base:FindFirstChild("ToolName")
			if v.Visible and tn and type(tn.Text)=="string" and tn.Text~="N/A" and not base:FindFirstChild("Cooldown") then
				names[#names+1]=tn.Text
			end
		end
	end
	if #names==0 then nextSkill=os.clock()+0.3 return end
	local sel=names[math.random(1,#names)]
	local bp=LP:FindFirstChild("Backpack")
	local tool=bp and bp:FindFirstChild(sel)
	if not tool and LP.Character then tool=LP.Character:FindFirstChild(sel) end
	if not tool then nextSkill=os.clock()+0.3 return end
	fire({Tool=tool,Goal="Console Move",ToolName=sel})
	nextSkill=os.clock()+0.5
end

--==== 自动弹反（动作检测） ====
local PARRY={}
local function addAnim(ids,a,b,d)
	for _,id in ipairs(ids) do PARRY["rbxassetid://"..id]={a,b,d} end
end
addAnim({10469493270,10469630950,10469639222,10469643643,13532562418,13532600125,13532604085,13294471966,13491635433,13296577783,13295919399,13295936866,13370310513,13390230973,13378751717,13378708199},0,0.30,0.30)
PARRY["rbxassetid://13500000000"]={0,0.35,0.30}
PARRY["rbxassetid://13500000001"]={0.1,0.4,0.30}
PARRY["rbxassetid://13500000002"]={0.05,0.35,0.30}
addAnim({10479335397,13380255751,13500000003},0,0.5,0.9)
PARRY["rbxassetid://13500000004"]={0.1,0.6,0.9}
addAnim({10466974800,12534735382},0.2,1.8,0.9)
addAnim({13500000005},0.15,1.75,0.9)
addAnim({13500000006},0.25,1.85,0.9)
addAnim({10468665991},0.15,0.6,0.6)
addAnim({13376869471,12296882427,13309500827,13365849295,13377153603},0.05,1,0.6)
addAnim({13376962659},0,2,0.6)
addAnim({12509505723},0.09,2,0.6)
PARRY["rbxassetid://13500000007"]={0.1,0.65,0.6}
PARRY["rbxassetid://13500000008"]={0.05,1.1,0.6}

local parryBusy=false
local function tryParry()
	if parryBusy or S.autoBlock or not S.autoParry then return end
	local ch,root,hum=me()
	if not ch or not root or not hum or hum.Health<=0 then return end
	if ch:FindFirstChild("M1ing") then return end
	local mp=root.Position
	for _,pl in ipairs(Players:GetPlayers()) do
		if isEnemy(pl) then
			local c=pl.Character
			local r=c and c:FindFirstChild("HumanoidRootPart")
			local h=c and c:FindFirstChildOfClass("Humanoid")
			if r and h and h.Health>0 and (r.Position-mp).Magnitude<=S.parryRange then
				local an=h:FindFirstChildOfClass("Animator") or h:FindFirstChild("Animator")
				if an then
					local ok,tracks=pcall(function() return an:GetPlayingAnimationTracks() end)
					if ok and tracks then
						for _,tr in ipairs(tracks) do
							local anim=tr.Animation
							local id=anim and anim.AnimationId
							local d=id and PARRY[id]
							if d and tr.TimePosition>=d[1] and tr.TimePosition<=d[2] then
								parryBusy=true
								fire({Goal="KeyPress",Key=Enum.KeyCode.F})
								task.spawn(function()
									task.wait(d[3])
									fire({Goal="KeyRelease",Key=Enum.KeyCode.F})
									parryBusy=false
								end)
								return
							end
						end
					end
				end
			end
		end
	end
end

--==== 移动 / 飞行 ====
local STUNS={"Freeze","ComboStun"}
local flyBV=nil
local flyUpUntil=0
UIS.JumpRequest:Connect(function()
	if S.flyOn then flyUpUntil=os.clock()+0.25 end
end)
local function flyStop()
	if flyBV then
		pcall(function() flyBV:Destroy() end)
		flyBV=nil
	end
	local ch=LP.Character
	local hum=ch and ch:FindFirstChildOfClass("Humanoid")
	if hum then pcall(function() hum.PlatformStand=false end) end
end
local function flyTick(ch,root,hum)
	if not root or not hum then return end
	if not flyBV or flyBV.Parent~=root then
		if flyBV then pcall(function() flyBV:Destroy() end) end
		flyBV=Instance.new("BodyVelocity")
		flyBV.Name="ZQZC_FLY"
		flyBV.MaxForce=Vector3.new(1e5,1e5,1e5)
		flyBV.Velocity=Vector3.zero
		flyBV.Parent=root
	end
	hum.PlatformStand=true
	local md=hum.MoveDirection
	local dir=Vector3.new(md.X,0,md.Z)
	if dir.Magnitude<0.05 then
		local k=Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then k=k+Vector3.new(0,0,-1) end
		if UIS:IsKeyDown(Enum.KeyCode.S) then k=k+Vector3.new(0,0,1) end
		if UIS:IsKeyDown(Enum.KeyCode.A) then k=k+Vector3.new(-1,0,0) end
		if UIS:IsKeyDown(Enum.KeyCode.D) then k=k+Vector3.new(1,0,0) end
		if k.Magnitude>0.05 then
			local cam=WS.CurrentCamera
			dir=(cam and cam.CFrame.LookVector*Vector3.new(1,0,1) or Vector3.new(0,0,-1))
			if dir.Magnitude<0.01 then dir=Vector3.new(0,0,-1) end
			dir=dir.Unit
			local right=Vector3.new(-dir.Z,0,dir.X)
			dir=dir*((-k.Z)) + right*(k.X)
		end
	end
	if dir.Magnitude>0.05 then dir=dir.Unit*S.flySpd else dir=Vector3.zero end
	local vy=0
	if UIS:IsKeyDown(Enum.KeyCode.Space) or os.clock()<flyUpUntil then vy=S.flySpd*0.8 end
	if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.LeftShift) then vy=-S.flySpd*0.8 end
	flyBV.Velocity=dir+Vector3.new(0,vy,0)
end

local function applyMove(hum)
	if not hum then return end
	if S.flyOn then return end
	if S.spdOn and math.abs(hum.WalkSpeed-S.spd)>0.05 then hum.WalkSpeed=S.spd end
	if S.jmpOn then
		if hum.UseJumpPower==false then hum.UseJumpPower=true end
		if math.abs(hum.JumpPower-S.jmp)>0.05 then hum.JumpPower=S.jmp end
	end
end

--==== 传送 ====
local markedCF=nil
local function tpBeside(t)
	local r=myRoot()
	if not r or not t or not t.hrp or not t.hrp.Parent then return end
	local tp=t.hrp.Position
	local dir=r.Position-tp
	dir=Vector3.new(dir.X,0,dir.Z)
	if dir.Magnitude<0.3 then dir=t.hrp.CFrame.LookVector*-1 end
	dir=dir.Unit
	r.CFrame=CFrame.lookAt(tp+dir*S.tpOff,tp)
end
local function tpToPlayer(pl)
	if not pl or pl==LP then return end
	local c=pl.Character
	local r=c and c:FindFirstChild("HumanoidRootPart")
	local mr=myRoot()
	if r and mr then
		local dir=mr.Position-r.Position
		dir=Vector3.new(dir.X,0,dir.Z)
		if dir.Magnitude<0.3 then dir=r.CFrame.LookVector*-1 end
		mr.CFrame=CFrame.lookAt(r.Position+dir.Unit*S.tpOff,r.Position)
	end
end
local LANDS={
	{"地图",Vector3.new(63.49,440.51,-92.92)},
	{"山脉",Vector3.new(253.52,699.10,420.53)},
	{"安全港",Vector3.new(-774.45,-137.24,126.38)},
	{"秘密房间1",Vector3.new(-62,29,20338)},
	{"秘密房间2",Vector3.new(1068,133,23015)},
}

--==== 透视 / 高亮 ====
local gui
local espList={}
local function makeESP(pl,c)
	local hrp=c:FindFirstChild("HumanoidRootPart")
	local hum=c:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return nil end
	local bb=mk("BillboardGui",{Name="ZQZC_ESP",Size=UDim2.fromOffset(130,40),AlwaysOnTop=true,MaxDistance=900,Adornee=hrp,Parent=gui})
	bb.StudsOffsetWorldSpace=Vector3.new(0,3.4,0)
	local nm=mk("TextLabel",{Size=UDim2.new(1,0,0,14),BackgroundTransparency=1,Text=pl.Name,Font=Enum.Font.GothamSemibold,TextSize=11,TextColor3=C.txt,TextStrokeColor3=Color3.new(0,0,0),TextStrokeTransparency=0.35,TextYAlignment=Enum.TextYAlignment.Center,Parent=bb})
	local hpbg=mk("Frame",{Size=UDim2.new(1,-16,0,5),Position=UDim2.fromOffset(8,15),BackgroundColor3=Color3.fromRGB(30,30,36),BackgroundTransparency=0.2,BorderSizePixel=0,Parent=bb})
	corner(hpbg,2)
	local hpf=mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=C.green,BorderSizePixel=0,Parent=hpbg})
	corner(hpf,2)
	local ds=mk("TextLabel",{Size=UDim2.new(1,0,0,12),Position=UDim2.fromOffset(0,22),BackgroundTransparency=1,Text="",Font=Enum.Font.Code,TextSize=10,TextColor3=C.dim,TextStrokeColor3=Color3.new(0,0,0),TextStrokeTransparency=0.4,Parent=bb})
	return {pl=pl,char=c,bb=bb,hpbg=hpbg,hpf=hpf,ds=ds}
end
local function espClean()
	for i=#espList,1,-1 do
		local e=espList[i]
		local alive=e.pl.Parent and e.pl.Character==e.char and e.char.Parent
		if not S.espOn or not alive then
			if e.bb then e.bb:Destroy() end
			table.remove(espList,i)
		end
	end
end
local function espSync()
	if not S.espOn then espClean() return end
	espClean()
	for _,pl in ipairs(Players:GetPlayers()) do
		if isEnemy(pl) then
			local c=pl.Character
			local hrp=c and c:FindFirstChild("HumanoidRootPart")
			local hum=c and c:FindFirstChildOfClass("Humanoid")
			if hrp and hum and hum.Health>0 then
				local found=nil
				for _,e in ipairs(espList) do
					if e.pl==pl and e.char==c then found=e break end
				end
				if not found then
					found=makeESP(pl,c)
					if found then espList[#espList+1]=found end
				end
			end
		end
	end
	local ch,root=me()
	local mp=root and root.Position
	for _,e in ipairs(espList) do
		local hum=e.char:FindFirstChildOfClass("Humanoid")
		local hrp=e.char:FindFirstChild("HumanoidRootPart")
		if hum and hrp then
			local f=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
			e.hpf.Size=UDim2.new(f,0,1,0)
			e.hpf.BackgroundColor3=(f>0.6 and C.green) or (f>0.3 and C.accent) or C.red
			e.hpbg.Visible=S.espHp
			if S.espDist and mp then
				e.ds.Visible=true
				e.ds.Text=string.format("%d 格",math.floor((hrp.Position-mp).Magnitude+0.5))
			else
				e.ds.Visible=false
			end
		end
	end
end
local hlInst=nil
local hlChar=nil
local function hlSync()
	local t=(S.hlTarget and tgt) or nil
	if t and t.char and t.char.Parent then
		if hlChar~=t.char or not hlInst then
			if hlInst then hlInst:Destroy() end
			hlInst=Instance.new("Highlight")
			hlInst.Name="ZQZC_TGT"
			hlInst.FillColor=C.accent
			hlInst.FillTransparency=0.8
			hlInst.OutlineColor=C.accent
			hlInst.OutlineSize=2
			hlInst.Adornee=t.char
			hlInst.Parent=gui
			hlChar=t.char
		end
	else
		if hlInst then hlInst:Destroy() hlInst=nil end
		hlChar=nil
	end
end

--================ 面板 UI ================
gui=mk("ScreenGui",{Name="ZQZC_Panel",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=20},core)

local PX,PY=24,60
local shadow=mk("Frame",{Name="shadow",Size=UDim2.fromOffset(520,400),Position=UDim2.fromOffset(PX+8,PY+10),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.55,BorderSizePixel=0,ZIndex=1},gui)
corner(shadow,20)
local main=mk("Frame",{Name="main",Size=UDim2.fromOffset(520,400),Position=UDim2.fromOffset(PX,PY),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0,BorderSizePixel=0,ClipsDescendants=true,ZIndex=2},gui)
corner(main,16)
stroke(main,Color3.fromRGB(255,248,235),0.82,1)
mk("UIGradient",{Rotation=90,Color=ColorSequence.new({
	ColorSequenceKeypoint.new(0,Color3.fromRGB(24,24,31)),
	ColorSequenceKeypoint.new(0.5,Color3.fromRGB(13,13,17)),
	ColorSequenceKeypoint.new(1,Color3.fromRGB(9,9,12)),
})},main)

-- 顶栏
local head=mk("Frame",{Size=UDim2.new(1,0,0,44),BackgroundTransparency=1,Active=true,ZIndex=3},main)
local logoTile=mk("Frame",{Size=UDim2.fromOffset(28,28),Position=UDim2.fromOffset(14,8),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.7,BorderSizePixel=0,ClipsDescendants=true,ZIndex=4,Parent=head})
corner(logoTile,9)
stroke(logoTile,Color3.fromRGB(255,250,240),0.25,1)
mk("UIGradient",{Rotation=105,Color=ColorSequence.new({
	ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),
	ColorSequenceKeypoint.new(0.5,Color3.fromRGB(226,226,226)),
	ColorSequenceKeypoint.new(1,Color3.fromRGB(176,176,176)),
}),Transparency=NumberSequence.new({
	NumberSequenceKeypoint.new(0,0.35),
	NumberSequenceKeypoint.new(0.5,0.8),
	NumberSequenceKeypoint.new(1,0.65),
})},logoTile)
mk("ImageLabel",{Size=UDim2.fromOffset(22,22),Position=UDim2.fromOffset(3,3),BackgroundTransparency=1,Image="rbxassetid://114937044381235",ScaleType=Enum.ScaleType.Fit,ZIndex=5,Parent=logoTile})
mk("TextLabel",{Size=UDim2.fromOffset(220,18),Position=UDim2.fromOffset(50,7),BackgroundTransparency=1,Text="ZEN-NIN",Font=Enum.Font.GothamBold,TextSize=14,TextColor3=C.txt,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=4,Parent=head})
mk("TextLabel",{Size=UDim2.fromOffset(300,14),Position=UDim2.fromOffset(50,24),BackgroundTransparency=1,Text="最强战场 · THE STRONGEST BATTLEGROUNDS",Font=Enum.Font.Gotham,TextSize=9,TextColor3=C.dim,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=4,Parent=head})
local headLine=mk("Frame",{Size=UDim2.new(1,-28,0,1),Position=UDim2.fromOffset(14,43),BackgroundColor3=C.accent,BackgroundTransparency=0.6,BorderSizePixel=0,ZIndex=3,Parent=main})
mk("UIGradient",{Transparency=NumberSequence.new({
	NumberSequenceKeypoint.new(0,1),
	NumberSequenceKeypoint.new(0.28,0.35),
	NumberSequenceKeypoint.new(0.72,0.35),
	NumberSequenceKeypoint.new(1,1),
})},headLine)

local function winBtn(txt,order,cb)
	local b=mk("TextButton",{AnchorPoint=Vector2.new(1,0),Size=UDim2.fromOffset(26,26),Position=UDim2.new(1,-(10+order*30),0,9),BackgroundColor3=C.card,BackgroundTransparency=0.15,BorderSizePixel=0,Text=txt,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=C.txt,AutoButtonColor=false,ZIndex=5,Parent=head})
	corner(b,7)
	b.MouseButton1Click:Connect(function() pcall(cb) end)
	return b
end

-- 顶部横排页签
local nav=mk("Frame",{Size=UDim2.new(1,-24,0,34),Position=UDim2.fromOffset(12,48),BackgroundTransparency=1,ZIndex=3},main)

-- 内容区
local body=mk("Frame",{Size=UDim2.new(1,-24,1,-102),Position=UDim2.fromOffset(12,90),BackgroundTransparency=1,ZIndex=3},main)
local scroll=mk("ScrollingFrame",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(0,0,0,0),ScrollBarThickness=3,ScrollBarImageColor3=C.dim,ScrollBarImageTransparency=0.5,ScrollingDirection=Enum.ScrollingDirection.Y,ClipsDescendants=true,ZIndex=4},body)

-- 底部提示
local toast=mk("TextLabel",{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,-10),Size=UDim2.fromOffset(340,26),BackgroundColor3=Color3.fromRGB(20,20,26),BackgroundTransparency=0.15,Text="",Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=C.accent,Visible=false,ZIndex=30,Parent=main})
corner(toast,13)
local toastToken=0
local function toastMsg(s)
	toastToken=toastToken+1
	local my=toastToken
	toast.Text=s
	toast.Visible=true
	toast.TextTransparency=0
	toast.BackgroundTransparency=0.15
	task.spawn(function()
		task.wait(1.3)
		if toastToken~=my then return end
		local info=TweenInfo.new(0.3)
		TS:Create(toast,info,{TextTransparency=1,BackgroundTransparency=1}):Play()
		task.wait(0.32)
		if toastToken==my then toast.Visible=false end
	end)
end

--==== 组件 ====
local function rowCard(parent,y,h)
	local r=mk("Frame",{Size=UDim2.new(1,-6,0,h),Position=UDim2.fromOffset(0,y),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.12,BorderSizePixel=0,ZIndex=1,Parent=parent})
	corner(r,11)
	stroke(r,C.line,0.55,1)
	mk("UIGradient",{Rotation=90,Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,Color3.fromRGB(34,34,42)),
		ColorSequenceKeypoint.new(1,Color3.fromRGB(23,23,29)),
	})},r)
	return r
end

local function makeSwitch(parent,initial,onChange)
	local sw=mk("Frame",{Size=UDim2.fromOffset(46,26),Position=UDim2.new(1,-58,0.5,-13),BackgroundColor3=Color3.fromRGB(52,52,62),BorderSizePixel=0,ZIndex=3,Parent=parent})
	corner(sw,13)
	local knob=mk("Frame",{Size=UDim2.fromOffset(20,20),Position=UDim2.fromOffset(3,3),BackgroundColor3=Color3.fromRGB(198,196,190),BorderSizePixel=0,ZIndex=4,Parent=sw})
	corner(knob,10)
	local hit=mk("TextButton",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=5,Parent=sw})
	local state=initial and true or false
	local info=TweenInfo.new(0.15,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
	local function render()
		TS:Create(sw,info,{BackgroundColor3=state and C.accent or Color3.fromRGB(52,52,62)}):Play()
		TS:Create(knob,info,{Position=UDim2.fromOffset(state and 23 or 3,3),BackgroundColor3=state and Color3.fromRGB(16,16,20) or Color3.fromRGB(198,196,190)}):Play()
	end
	local function flip()
		state=not state
		render()
		if onChange then pcall(onChange,state) end
	end
	hit.MouseButton1Click:Connect(flip)
	render()
	return sw,flip
end

local uiSet={}
local uiTile={}
local function addToggle(parent,y,title,sub,key,onChange)
	local h=sub and 56 or 44
	local r=rowCard(parent,y,h)
	mk("TextLabel",{Size=UDim2.new(1,-84,0,17),Position=UDim2.fromOffset(14,sub and 9 or 13),BackgroundTransparency=1,Text=title,Font=Enum.Font.GothamSemibold,TextSize=13,TextColor3=C.txt,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=1,Parent=r})
	if sub then
		mk("TextLabel",{Size=UDim2.new(1,-84,0,14),Position=UDim2.fromOffset(14,29),BackgroundTransparency=1,Text=sub,Font=Enum.Font.Gotham,TextSize=10,TextColor3=C.dim,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=1,Parent=r})
	end
	local hit=mk("TextButton",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=2,Parent=r})
	local sw,flip=makeSwitch(r,S[key],function(v)
		S[key]=v
		if onChange then pcall(onChange,v) end
		if uiTile[key] then pcall(uiTile[key]) end
	end)
	hit.MouseButton1Click:Connect(function() flip() end)
	uiSet[key]=function(v)
		if S[key]~=v then flip() end
	end
	return y+h+8
end

local function addSlider(parent,y,title,key,mn,mx,step,unit,cb)
	local h=60
	local r=rowCard(parent,y,h)
	mk("TextLabel",{Size=UDim2.new(1,-110,0,16),Position=UDim2.fromOffset(14,8),BackgroundTransparency=1,Text=title,Font=Enum.Font.GothamSemibold,TextSize=13,TextColor3=C.txt,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=1,Parent=r})
	local val=mk("TextLabel",{Size=UDim2.fromOffset(96,16),Position=UDim2.new(1,-110,0,8),BackgroundTransparency=1,Text="",Font=Enum.Font.Code,TextSize=11,TextColor3=C.accent,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=1,Parent=r})
	local track=mk("Frame",{Size=UDim2.new(1,-28,0,6),Position=UDim2.fromOffset(14,38),BackgroundColor3=Color3.fromRGB(52,52,62),BorderSizePixel=0,ZIndex=2,Parent=r})
	corner(track,3)
	local fill=mk("Frame",{Size=UDim2.new(0,0,1,0),BackgroundColor3=C.accent,BorderSizePixel=0,ZIndex=3,Parent=track})
	corner(fill,3)
	local knob=mk("Frame",{Size=UDim2.fromOffset(14,14),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0,0,0.5,0),BackgroundColor3=C.txt,BorderSizePixel=0,ZIndex=4,Parent=track})
	corner(knob,7)
	local hit=mk("TextButton",{Size=UDim2.new(1,-16,0,28),Position=UDim2.fromOffset(8,27),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=5,Parent=r})
	local function fmt(v)
		if unit=="%" then return string.format("%d%%",math.floor(v+0.5)) end
		if unit=="s" then return string.format("%.2fs",v) end
		if unit=="格" then return string.format("%d 格",math.floor(v+0.5)) end
		if step>=1 then return string.format("%d",math.floor(v+0.5)) end
		if step>=0.1 then return string.format("%.1f",v) end
		return string.format("%.2f",v)
	end
	local function set(v,notify)
		v=math.clamp(v,mn,mx)
		if step and step>0 then v=math.floor((v-mn)/step+0.5)*step+mn end
		S[key]=v
		local a=(v-mn)/(mx-mn)
		fill.Size=UDim2.new(a,0,1,0)
		knob.Position=UDim2.new(a,0,0.5,0)
		val.Text=fmt(v)
		if notify and cb then pcall(cb,v) end
	end
	local dragging=false
	local lastX=nil
	local function fromX(px)
		local ap=track.AbsolutePosition
		local aw=track.AbsoluteSize.X
		if aw<1 then return end
		set(mn+math.clamp((px-ap.X)/aw,0,1)*(mx-mn),true)
	end
	hit.InputBegan:Connect(function(ip)
		if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then
			dragging=true
			lastX=ip.Position.X
			fromX(ip.Position.X)
		end
	end)
	UIS.InputChanged:Connect(function(ip)
		if dragging and (ip.UserInputType==Enum.UserInputType.MouseMovement or ip.UserInputType==Enum.UserInputType.Touch) then
			fromX(ip.Position.X)
		end
	end)
	UIS.InputEnded:Connect(function(ip)
		if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then
			dragging=false
		end
	end)
	uiSet[key]=function(v) set(v,false) end
	set(S[key] or mn,false)
	return y+h+8
end

local dropClose={}
local function closeAllDropdowns()
	for _,f in pairs(dropClose) do pcall(f) end
end
local function addDropdown(parent,y,title,getOpts,key,onChange)
	local h=50
	local r=rowCard(parent,y,h)
	mk("TextLabel",{Size=UDim2.new(1,-190,0,16),Position=UDim2.fromOffset(14,17),BackgroundTransparency=1,Text=title,Font=Enum.Font.GothamSemibold,TextSize=13,TextColor3=C.txt,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=1,Parent=r})
	local btn=mk("TextButton",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-12,0.5,0),Size=UDim2.fromOffset(160,30),BackgroundColor3=C.card2,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=3,Parent=r})
	corner(btn,8)
	local btxt=mk("TextLabel",{Size=UDim2.new(1,-26,1,0),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,Text="",Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.txt,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=4,Parent=btn})
	mk("TextLabel",{Size=UDim2.fromOffset(16,30),Position=UDim2.new(1,-18,0,0),BackgroundTransparency=1,Text="▼",Font=Enum.Font.GothamBold,TextSize=8,TextColor3=C.dim,ZIndex=4,Parent=btn})
	local popup=nil
	local backdrop=nil
	local function renderLabel()
		local v=S[key]
		btxt.Text=(v==nil or v=="") and "—" or tostring(v)
	end
	local function close()
		if popup then popup:Destroy() popup=nil end
		if backdrop then backdrop:Destroy() backdrop=nil end
	end
	local function open()
		if popup then close() return end
		local opts=getOpts and getOpts() or {}
		if #opts==0 then opts={"（空）"} end
		backdrop=mk("TextButton",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=40,Parent=main})
		backdrop.MouseButton1Click:Connect(close)
		local rowH=28
		local show=math.min(#opts,8)
		local ph=show*rowH+8
		local px=btn.AbsolutePosition.X-main.AbsolutePosition.X
		local py=btn.AbsolutePosition.Y-main.AbsolutePosition.Y+btn.AbsoluteSize.Y+4
		local maxX=main.AbsoluteSize.X-160-8
		if px>maxX then px=maxX end
		if px<8 then px=8 end
		local maxY=main.AbsoluteSize.Y-ph-8
		if py>maxY then py=maxY end
		if py<8 then py=8 end
		popup=mk("Frame",{Size=UDim2.fromOffset(160,ph),Position=UDim2.fromOffset(px,py),BackgroundColor3=Color3.fromRGB(22,22,28),BorderSizePixel=0,ZIndex=42,Parent=main})
		corner(popup,10)
		stroke(popup,C.line,0.4,1)
		local sc=mk("ScrollingFrame",{Size=UDim2.new(1,-8,1,-8),Position=UDim2.fromOffset(4,4),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(0,0,0,#opts*rowH),ScrollBarThickness=2,ScrollBarImageColor3=C.dim,ScrollBarImageTransparency=0.4,Parent=popup})
		for i,o in ipairs(opts) do
			local sel=(S[key]==o)
			local t=mk("TextButton",{Size=UDim2.new(1,-4,0,rowH-4),Position=UDim2.fromOffset(2,(i-1)*rowH+2),BackgroundColor3=sel and C.card2 or Color3.fromRGB(22,22,28),BackgroundTransparency=sel and 0.1 or 0.55,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=43,Parent=sc})
			corner(t,6)
			mk("TextLabel",{Size=UDim2.new(1,-14,1,0),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,Text=tostring(o),Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=sel and C.accent or C.txt,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=44,Parent=t})
			local val=o
			t.MouseButton1Click:Connect(function()
				S[key]=val
				renderLabel()
				close()
				if onChange then pcall(onChange,val) end
			end)
		end
	end
	btn.MouseButton1Click:Connect(open)
	dropClose[key]=close
	renderLabel()
	uiSet[key]=function(v)
		S[key]=v
		renderLabel()
	end
	return y+h+8
end

local function addButton(parent,y,title,sub,btnText,cb)
	local h=sub and 54 or 44
	local r=rowCard(parent,y,h)
	mk("TextLabel",{Size=UDim2.new(1,-120,0,17),Position=UDim2.fromOffset(14,sub and 9 or 13),BackgroundTransparency=1,Text=title,Font=Enum.Font.GothamSemibold,TextSize=13,TextColor3=C.txt,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=1,Parent=r})
	if sub then
		mk("TextLabel",{Size=UDim2.new(1,-120,0,14),Position=UDim2.fromOffset(14,29),BackgroundTransparency=1,Text=sub,Font=Enum.Font.Gotham,TextSize=10,TextColor3=C.dim,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=1,Parent=r})
	end
	local b=mk("TextButton",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-12,0.5,0),Size=UDim2.fromOffset(92,30),BackgroundColor3=C.accent,BorderSizePixel=0,Text=btnText,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=Color3.fromRGB(18,14,8),AutoButtonColor=false,ZIndex=3,Parent=r})
	corner(b,8)
	b.MouseButton1Click:Connect(function() pcall(cb) end)
	return y+h+8
end

local function addSection(parent,y,text)
	mk("TextLabel",{Size=UDim2.new(1,-6,0,16),Position=UDim2.fromOffset(2,y),BackgroundTransparency=1,Text=text,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=C.accent,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=1,Parent=parent})
	return y+22
end

local function addText(parent,y,text)
	local n=1
	for _ in string.gmatch(text,"\n") do n=n+1 end
	local h=n*16+6
	mk("TextLabel",{Size=UDim2.new(1,-6,0,h),Position=UDim2.fromOffset(2,y),BackgroundTransparency=1,Text=text,Font=Enum.Font.Gotham,TextSize=10,TextColor3=C.dim,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,ZIndex=1,Parent=parent})
	return y+h+6
end

-- 快捷开关磁贴（两列）
local function addQuickRow(parent,y,items)
	local h=62
	for c=1,2 do
		local item=items[c]
		if item then
			local key,title=item[1],item[2]
			local t=mk("TextButton",{Size=UDim2.new(0.5,-5,0,h),Position=UDim2.new((c-1)*0.5,(c-1)*6,0,y),BackgroundColor3=Color3.fromRGB(26,26,33),BackgroundTransparency=0.25,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=2,Parent=parent})
			corner(t,12)
			local st=stroke(t,C.line,0.55,1)
			local dot=mk("Frame",{Size=UDim2.fromOffset(6,6),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(16,19),BackgroundColor3=Color3.fromRGB(84,82,78),BorderSizePixel=0,ZIndex=4,Parent=t})
			corner(dot,3)
			mk("TextLabel",{Size=UDim2.new(1,-64,0,16),Position=UDim2.fromOffset(26,11),BackgroundTransparency=1,Text=title,Font=Enum.Font.GothamSemibold,TextSize=13,TextColor3=C.txt,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=3,Parent=t})
			local stt=mk("TextLabel",{Size=UDim2.fromOffset(40,16),Position=UDim2.new(1,-48,0,11),BackgroundTransparency=1,Text="OFF",Font=Enum.Font.GothamBold,TextSize=10,TextColor3=C.dim,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=3,Parent=t})
			local bar=mk("Frame",{Size=UDim2.new(1,-24,0,3),Position=UDim2.fromOffset(12,46),BackgroundColor3=Color3.fromRGB(52,52,62),BorderSizePixel=0,ZIndex=3,Parent=t})
			corner(bar,2)
			local function render()
				local on=S[key] and true or false
				t.BackgroundColor3=on and Color3.fromRGB(54,43,22) or Color3.fromRGB(26,26,33)
				t.BackgroundTransparency=on and 0.05 or 0.25
				st.Color=on and C.accent or C.line
				st.Transparency=on and 0.25 or 0.55
				stt.Text=on and "ON" or "OFF"
				stt.TextColor3=on and C.accent or C.dim
				dot.BackgroundColor3=on and C.accent or Color3.fromRGB(84,82,78)
				bar.BackgroundColor3=on and Color3.fromRGB(122,96,56) or Color3.fromRGB(52,52,62)
			end
			uiTile[key]=render
			t.MouseButton1Click:Connect(function()
				local f=uiSet[key]
				if f then f(not S[key]) else S[key]=not S[key] render() end
			end)
			render()
		end
	end
	return y+h+8
end

--==== 页签 ====
local TABS={
	{k="combat",n="战斗"},
	{k="auto",n="自动"},
	{k="move",n="移动"},
	{k="tp",n="传送"},
	{k="visual",n="视觉"},
	{k="misc",n="其他"},
}
local pages={}
local function buildPage(k,fn)
	local p=mk("Frame",{Size=UDim2.new(1,-6,0,0),Position=UDim2.fromOffset(0,0),BackgroundTransparency=1,Visible=false,Parent=scroll})
	pages[k]=p
	fn(p)
end

buildPage("combat",function(p)
	local y=2
	y=addSection(p,y,"快捷开关")
	y=addQuickRow(p,y,{{"autoM1","自动攻击"},{"autoParry","自动弹反"}})
	y=addQuickRow(p,y,{{"autoBlock","自动格挡"},{"aimOn","自瞄玩家"}})
	y=addSection(p,y,"攻击")
	y=addToggle(p,y,"自动攻击","按间隔连打 M1 · 方向跟随自瞄","autoM1")
	y=addSlider(p,y,"攻击间隔","m1Int",0.12,0.60,0.02,"s")
	y=addToggle(p,y,"自动格挡","持续按住 F 防御","autoBlock",function(on)
		if not on then pcall(releaseF) end
	end)
	y=addToggle(p,y,"自动弹反","检测对手起手瞬间按 F","autoParry")
	y=addSlider(p,y,"弹反距离","parryRange",8,80,2,"格")
	y=addSection(p,y,"目标")
	y=addToggle(p,y,"自瞄玩家","M1 方向强制对准最近对手（360°）","aimOn")
	y=addSlider(p,y,"自瞄距离","aimRange",20,600,10,"格")
	y=addToggle(p,y,"自动开大","能量满 100 自动按 G","autoUlt")
	y=addToggle(p,y,"自动放技能","自动按快捷栏里可用的技能","autoSkill")
	p.Size=UDim2.new(1,-6,0,y+4)
end)

buildPage("auto",function(p)
	local y=2
	y=addSection(p,y,"自动战斗")
	y=addToggle(p,y,"自动战斗","瞬移到目标身侧 · 连击（配技能/大招）","farmOn")
	y=addDropdown(p,y,"优先目标",function() return {"最近","残血","最高击杀"} end,"farmPrio")
	y=addSlider(p,y,"搜索距离","farmRange",40,1500,10,"格")
	y=addSlider(p,y,"贴身距离","tpOff",1,8,0.5,"格")
	y=addSection(p,y,"光环")
	y=addToggle(p,y,"攻击光环","进入范围才打，不追人","auraOn")
	y=addSlider(p,y,"光环范围","auraRange",4,40,1,"格")
	p.Size=UDim2.new(1,-6,0,y+4)
end)

buildPage("move",function(p)
	local y=2
	y=addSection(p,y,"基础")
	y=addToggle(p,y,"移动速度","","spdOn",function(on)
		local _,_,h=me()
		if h then h.WalkSpeed=on and S.spd or 16 end
	end)
	y=addSlider(p,y,"速度值","spd",16,300,2,"")
	y=addToggle(p,y,"跳跃高度","","jmpOn",function(on)
		local _,_,h=me()
		if h then
			if on then h.UseJumpPower=true h.JumpPower=S.jmp
			else h.UseJumpPower=false h.JumpPower=50 end
		end
	end)
	y=addSlider(p,y,"跳跃值","jmp",50,400,10,"")
	y=addToggle(p,y,"无限跳跃","空中可再次起跳","infJump")
	y=addToggle(p,y,"解除定身","持续清除 Freeze / ComboStun","noStun")
	y=addSection(p,y,"飞行")
	y=addToggle(p,y,"飞行","摇杆移动 · 空格/跳跃键上升 · Ctrl 下潜","flyOn",function(on)
		if not on then flyStop() end
	end)
	y=addSlider(p,y,"飞行速度","flySpd",20,300,5,"")
	p.Size=UDim2.new(1,-6,0,y+4)
end)

buildPage("tp",function(p)
	local y=2
	y=addSection(p,y,"玩家")
	y=addDropdown(p,y,"目标玩家",function()
		local t={}
		for _,pl in ipairs(Players:GetPlayers()) do
			if pl~=LP then t[#t+1]=pl.Name end
		end
		return t
	end,"tpPlayer")
	y=addButton(p,y,"传送到玩家","","传送",function()
		local pl=S.tpPlayer~="" and Players:FindFirstChild(S.tpPlayer) or nil
		if pl then tpToPlayer(pl) toastMsg("已传送到 "..pl.Name) else toastMsg("先选一个玩家") end
	end)
	y=addToggle(p,y,"跟随玩家","持续跟在所选玩家身侧","tpFollow",function(on)
		if on and (S.tpPlayer=="" or not Players:FindFirstChild(S.tpPlayer)) then toastMsg("先选一个玩家") end
	end)
	y=addSection(p,y,"地标")
	y=addDropdown(p,y,"地标点",function()
		local t={}
		for _,l in ipairs(LANDS) do t[#t+1]=l[1] end
		return t
	end,"land")
	y=addButton(p,y,"传送到地标","","传送",function()
		local root=myRoot()
		if not root then return end
		for _,l in ipairs(LANDS) do
			if l[1]==S.land then
				root.CFrame=CFrame.new(l[2])
				toastMsg("已传送到「"..l[1].."」")
				return
			end
		end
		toastMsg("先选一个地标")
	end)
	y=addButton(p,y,"标记原位","记录当前位置","标记",function()
		local root=myRoot()
		if root then markedCF=root.CFrame toastMsg("已标记原位") end
	end)
	y=addButton(p,y,"回到原位","回到上次标记的位置","回去",function()
		local root=myRoot()
		if root and markedCF then root.CFrame=markedCF toastMsg("已回到原位") else toastMsg("还没有标记") end
	end)
	y=addButton(p,y,"传送到最近敌人","","过去",function()
		local t=pickTarget(3000,"最近")
		if t then tpBeside(t) toastMsg("已贴身") else toastMsg("附近没有敌人") end
	end)
	p.Size=UDim2.new(1,-6,0,y+4)
end)

buildPage("visual",function(p)
	local y=2
	y=addSection(p,y,"透视")
	y=addToggle(p,y,"玩家透视","头顶显示名字 / 血条 / 距离","espOn")
	y=addToggle(p,y,"显示血条","","espHp")
	y=addToggle(p,y,"显示距离","","espDist")
	y=addToggle(p,y,"高亮目标","给当前锁定的目标描边","hlTarget")
	p.Size=UDim2.new(1,-6,0,y+4)
end)

buildPage("misc",function(p)
	local y=2
	y=addSection(p,y,"面板")
	y=addSlider(p,y,"面板透明度","panelTr",0,80,5,"%",function(v)
		main.BackgroundTransparency=v/100
	end)
	y=addButton(p,y,"诊断","检查 Communicate 远程 / 角色 / 坐标","检测",function()
		local r=comm()
		local ch,root,hum=me()
		local hp=hum and string.format("%d",math.floor(hum.Health)) or "无"
		local pos="无"
		if root then
			pos=string.format("%d,%d,%d",math.floor(root.Position.X),math.floor(root.Position.Y),math.floor(root.Position.Z))
		end
		local ok=fire({Goal="LeftClick"})
		task.wait(0.05)
		fire({Goal="LeftClickRelease"})
		print("[ZEN-NIN] comm=",commPath,"found=",r~=nil,"fire=",ok,"char=",ch and ch.Name,"hp=",hp,"pos=",pos)
		toastMsg("远程 "..commPath.." · 发包"..(ok and "成功" or "失败").." · HP "..hp)
	end)
	y=addButton(p,y,"还原角色","恢复速度/跳跃/飞行 · 停止格挡","还原",function()
		if blockHeld then releaseF() end
		flyStop()
		if uiSet.flyOn then uiSet.flyOn(false) end
		if uiSet.spdOn then uiSet.spdOn(false) end
		if uiSet.jmpOn then uiSet.jmpOn(false) end
		if uiSet.noStun then uiSet.noStun(false) end
		if uiSet.autoBlock then uiSet.autoBlock(false) end
		local _,_,hum=me()
		if hum then
			hum.PlatformStand=false
			hum.WalkSpeed=16
			hum.JumpPower=50
		end
		toastMsg("已还原角色")
	end)
	y=addButton(p,y,"卸载面板","关闭脚本并还原","卸载",function()
		if blockHeld then releaseF() end
		flyStop()
		for _,e in ipairs(espList) do if e.bb then e.bb:Destroy() end end
		if hlInst then hlInst:Destroy() hlInst=nil end
		pcall(function() shadow:Destroy() end)
		pcall(function() gui:Destroy() end)
	end)
	y=addSection(p,y,"说明")
	y=addText(p,y,"· 自动弹反与自动格挡别同时开，开格挡时弹反不生效\n· 技能读快捷栏，大招按 G（能量 100）\n· 加载入口：wx → 服务器 → 最强战场")
	p.Size=UDim2.new(1,-6,0,y+4)
end)

--==== 页签按钮（横排胶囊） ====
local selectTab
local tabBtns={}
local TABW,TABGAP=77,6
for i,t in ipairs(TABS) do
	local b=mk("TextButton",{Size=UDim2.fromOffset(TABW,34),Position=UDim2.fromOffset(2+(i-1)*(TABW+TABGAP),0),BackgroundColor3=C.card,BackgroundTransparency=0.55,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=3,Parent=nav})
	corner(b,10)
	local lab=mk("TextLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text=t.n,Font=Enum.Font.GothamSemibold,TextSize=13,TextColor3=C.dim,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=4,Parent=b})
	local info={bg=b,lab=lab,on=false}
	tabBtns[t.k]=info
	b.MouseEnter:Connect(function()
		if not info.on then
			b.BackgroundTransparency=0.3
			lab.TextColor3=C.txt
		end
	end)
	b.MouseLeave:Connect(function()
		if not info.on then
			b.BackgroundTransparency=0.55
			lab.TextColor3=C.dim
		end
	end)
	b.MouseButton1Click:Connect(function() if selectTab then selectTab(t.k) end end)
end
function selectTab(k)
	for tk,b in pairs(tabBtns) do
		local on=(tk==k)
		b.on=on
		b.bg.BackgroundTransparency=on and 0 or 0.55
		b.bg.BackgroundColor3=on and C.accent or C.card
		b.lab.TextColor3=on and Color3.fromRGB(20,15,8) or C.dim
	end
	for tk,pg in pairs(pages) do pg.Visible=(tk==k) end
	local pg=pages[k]
	if pg then scroll.CanvasSize=UDim2.new(0,0,0,pg.Size.Y.Offset+8) end
	scroll.CanvasPosition=Vector2.zero
	closeAllDropdowns()
end

--==== 拖动 ====
local function makeDrag(handle,frame,withShadow,state)
	local dragging=false
	local bx,by,sx,sy=0,0,0,0
	handle.InputBegan:Connect(function(ip)
		if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then
			dragging=true
			if state then state.moved=false end
			bx=frame.Position.X.Offset
			by=frame.Position.Y.Offset
			sx=ip.Position.X
			sy=ip.Position.Y
			ip.Changed:Connect(function()
				if ip.UserInputState==Enum.UserInputState.End then dragging=false end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(ip)
		if dragging and (ip.UserInputType==Enum.UserInputType.MouseMovement or ip.UserInputType==Enum.UserInputType.Touch) then
			local dx=ip.Position.X-sx
			local dy=ip.Position.Y-sy
			if state and (math.abs(dx)>6 or math.abs(dy)>6) then state.moved=true end
			local nx=bx+dx
			local ny=by+dy
			frame.Position=UDim2.fromOffset(nx,ny)
			if withShadow and shadow then
				shadow.Position=UDim2.fromOffset(nx+8,ny+10)
			end
		end
	end)
end

--==== 收起图标（液态玻璃 + 扫光 + 上传的 Z logo） ====
local icon=mk("TextButton",{Name="ZQZC_Icon",Size=UDim2.fromOffset(52,52),Position=UDim2.fromOffset(PX,PY),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.68,BorderSizePixel=0,Text="",AutoButtonColor=false,Visible=false,ClipsDescendants=true,ZIndex=6,Parent=gui})
corner(icon,16)
stroke(icon,Color3.fromRGB(255,255,255),0.08,1)
mk("UIGradient",{Rotation=105,Color=ColorSequence.new({
	ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),
	ColorSequenceKeypoint.new(0.5,Color3.fromRGB(226,226,226)),
	ColorSequenceKeypoint.new(1,Color3.fromRGB(176,176,176)),
}),Transparency=NumberSequence.new({
	NumberSequenceKeypoint.new(0,0.45),
	NumberSequenceKeypoint.new(0.5,0.88),
	NumberSequenceKeypoint.new(1,0.7),
})},icon)
local iconSweep=mk("Frame",{Name="zn_sweep",Size=UDim2.new(0.34,0,1,0),Position=UDim2.new(-0.4,0,0,0),BackgroundColor3=Color3.fromRGB(255,255,255),BorderSizePixel=0,ZIndex=7,Parent=icon})
mk("UIGradient",{Transparency=NumberSequence.new({
	NumberSequenceKeypoint.new(0,1),
	NumberSequenceKeypoint.new(0.5,0.35),
	NumberSequenceKeypoint.new(1,1),
})},iconSweep)
mk("ImageLabel",{Name="zn_logo_img",Size=UDim2.fromOffset(34,34),Position=UDim2.fromOffset(9,9),BackgroundTransparency=1,Image="rbxassetid://114937044381235",ScaleType=Enum.ScaleType.Fit,ZIndex=8,Parent=icon})
task.spawn(function()
	while iconSweep.Parent do
		iconSweep.Position=UDim2.new(-0.4,0,0,0)
		local tw=TS:Create(iconSweep,TweenInfo.new(1.6,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),{Position=UDim2.new(1.05,0,0,0)})
		tw:Play()
		tw.Completed:Wait()
		task.wait(1.1)
	end
end)
local iconState={moved=false}
makeDrag(icon,icon,false,iconState)

local function minimize()
	main.Visible=false
	shadow.Visible=false
	icon.Position=main.Position
	icon.Visible=true
end
local function restorePanel()
	main.Visible=true
	shadow.Visible=true
	icon.Visible=false
end
icon.MouseButton1Click:Connect(function()
	if not icon.Visible then return end
	if iconState.moved then iconState.moved=false return end
	restorePanel()
end)

winBtn("—",1,minimize)
winBtn("×",0,function()
	if blockHeld then releaseF() end
	flyStop()
	for _,e in ipairs(espList) do if e.bb then e.bb:Destroy() end end
	if hlInst then hlInst:Destroy() hlInst=nil end
	gui:Destroy()
end)

makeDrag(head,main,true)
selectTab("combat")

--==== 主循环 ====
local lastChar=nil
local nextM1=0
local nextTp=0
local m1Busy=false
local noTpWarn=false
task.spawn(function()
	while gui.Parent do
		local now=os.clock()
		task.wait(0.03)
		pcall(function()
			local ch,root,hum=me()
			if ch~=lastChar then
				lastChar=ch
				blockHeld=false
			end
			if S.flyOn then
				flyTick(ch,root,hum)
			elseif flyBV then
				flyStop()
			end
			if ch and root and hum and hum.Health>0 then
				applyMove(hum)
				if S.noStun then
					for _,n in ipairs(STUNS) do
						local o=ch:FindFirstChild(n)
						if o then o:Destroy() end
					end
				end
				local want=0
				if S.aimOn then want=math.max(want,S.aimRange) end
				if S.farmOn then want=math.max(want,S.farmRange) end
				if S.auraOn then want=math.max(want,S.auraRange) end
				if S.autoSkill then want=math.max(want,200) end
				if S.hlTarget then want=math.max(want,600) end
				if want>0 then tgt=pickTarget(want,S.farmPrio) else tgt=nil end
				if S.farmOn and tgt and now>=nextTp then
					nextTp=now+0.12
					tpBeside(tgt)
				end
				if S.tpFollow and S.tpPlayer~="" and now>=nextTp then
					nextTp=now+0.15
					local pl=Players:FindFirstChild(S.tpPlayer)
					if pl then
						tpToPlayer(pl)
						noTpWarn=false
					elseif not noTpWarn then
						noTpWarn=true
						toastMsg("跟随目标已离开")
					end
				end
				if S.autoBlock then
					if not blockHeld then pressF() end
				elseif blockHeld and not parryBusy then
					releaseF()
				end
				if S.autoParry and not S.autoBlock and not parryBusy then
					tryParry()
				end
				if S.autoUlt then tryUlt() end
				if S.autoSkill and tgt then trySkill() end
				local wantAtk=false
				if S.autoM1 then wantAtk=true end
				if S.farmOn and tgt then wantAtk=true end
				if S.auraOn and tgt and tgt.dist<=S.auraRange then wantAtk=true end
				if wantAtk and not m1Busy and now>=nextM1 then
					m1Busy=true
					nextM1=now+math.max(0.12,S.m1Int)
					task.spawn(function()
						pcall(doM1)
						m1Busy=false
					end)
				end
			end
		end)
	end
end)

task.spawn(function()
	while gui.Parent do
		task.wait(0.25)
		pcall(espSync)
		pcall(hlSync)
	end
end)

-- 初始提示
main.BackgroundTransparency=S.panelTr/100
toastMsg("ZEN-NIN · 最强战场 已加载")
print("[ZEN-NIN] zqzc.lua loaded · TSB panel")
--====== 结束 ======
