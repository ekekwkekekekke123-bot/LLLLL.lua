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
	aimOn=false,aimRange=60,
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
	if parent then o.Parent=parent elseif props.Parent then o.Parent=props.Parent end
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
local synth=false
local CAP={}
local SEEN={}
local dbg
local function fire(p)
	local r=comm()
	if not r then return false end
	synth=true
	local ok=pcall(function() r:FireServer(p) end)
	synth=false
	return ok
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
	-- 自瞄时 MousePos 取角色前方近点（避免把 60 格外目标点当成鼠标点导致服务端判定距离过远）
	if S.aimOn and tgt and tgt.hrp and tgt.hrp.Parent then
		local ch,root=me()
		if root then
			local tp=tgt.hrp.Position
			local d=Vector3.new(tp.X-root.Position.X,0,tp.Z-root.Position.Z)
			if d.Magnitude>0.05 then
				d=d.Unit
				local p=root.Position+Vector3.new(0,1.5,0)+d*4
				return CFrame.lookAt(p,p+d)
			end
		end
	end
	return camCF()
end

--==== 劫持 Communicate：采样真实载荷 + 自瞄 ====
pcall(function()
	if type(getrawmetatable)~="function" or type(getnamecallmethod)~="function" then return end
	local mt=getrawmetatable(game)
	if not mt or type(mt.__namecall)~="function" then return end
	if type(setreadonly)=="function" then pcall(setreadonly,mt,false) end
	local old=mt.__namecall
	local wrap=(type(newcclosure)=="function" and newcclosure) or function(f) return f end
	mt.__namecall=wrap(function(self,...)
		if getnamecallmethod()=="FireServer" and typeof(self)=="Instance" and self.Name=="Communicate" then
			local a=table.pack(...)
			if a.n>0 and type(a[1])=="table" then
				local t=a[1]
				local goal=t.Goal
				if goal then
					if not synth then
						if not SEEN[goal] then
							SEEN[goal]=true
							local ks={}
							for k,v in pairs(t) do ks[#ks+1]=tostring(k).."="..tostring(typeof(v)) end
							table.sort(ks)
							if dbg then pcall(dbg,"采样 "..tostring(goal).."："..table.concat(ks," ")) end
						end
						if not CAP[goal] then
							local n=0
							for _ in pairs(t) do n=n+1 end
							if n>=2 then
								local cp={}
								for k,v in pairs(t) do cp[k]=v end
								CAP[goal]=cp
							end
						end
					end
					if S.aimOn and goal=="LeftClick" and t.MousePos~=nil then
						local cf=mouseCF()
						if cf then t.MousePos=cf end
					end
				end
			end
			return old(self,table.unpack(a,1,a.n))
		end
		return old(self,...)
	end)
end)

local function buildPayload(goal,over)
	local tpl=CAP[goal]
	local t={}
	if tpl then
		for k,v in pairs(tpl) do t[k]=v end
		if type(t.Tick)=="number" then t.Tick=(tick and tick() or os.clock()) end
	end
	t.Goal=goal
	if t.MousePos~=nil then
		local cf=mouseCF()
		if cf then t.MousePos=cf end
	end
	if over then
		for k,v in pairs(over) do t[k]=v end
	end
	return t
end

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
local RS=game:GetService("RunService")
local camBound=false
local function camTick()
	if not S.aimOn then return end
	local cam=WS.CurrentCamera
	if not cam then return end
	local t=tgt
	if not (t and t.hrp and t.hrp.Parent) then return end
	local tp=t.hrp.Position+Vector3.new(0,1.5,0)
	pcall(function()
		local pos=cam.CFrame.Position
		local want=CFrame.lookAt(pos,tp)
		cam.CFrame=cam.CFrame:Lerp(want,0.35)
	end)
end
local function camLock(t)
	-- 只锁镜头方向：保留游戏自己的相机（Custom），不改角色朝向，不影响按键/技能
	if not camBound then
		camBound=true
		pcall(function() RS:BindToRenderStep("zqzc_cam",Enum.RenderPriority.Camera.Value+1,camTick) end)
	end
end
local function camUnlock()
	if not camBound then return end
	camBound=false
	pcall(function() RS:UnbindFromRenderStep("zqzc_cam") end)
end

local function doM1()
	-- 出手瞬间把角色朝向掰向目标（不改相机锁；只在出拳这一下，平时不转）
	if S.aimOn and tgt and tgt.hrp and tgt.hrp.Parent and tgt.dist<=S.aimRange then
		pcall(faceTarget,tgt)
	end
	local ok=fire(buildPayload("LeftClick"))
	if ok then
		task.wait(0.05)
		fire(buildPayload("LeftClickRelease"))
	end
	return ok
end
local function pressF()
	local ok=fire(buildPayload("KeyPress",{Key=Enum.KeyCode.F}))
	if ok then blockHeld=true end
	return ok
end
local function releaseF()
	blockHeld=false
	fire(buildPayload("KeyRelease",{Key=Enum.KeyCode.F}))
end

local nextUlt=0
local function tryUlt()
	if os.clock()<nextUlt then return end
	local u=LP:GetAttribute("Ultimate") or 0
	if type(u)=="number" and u>=100 then
		nextUlt=os.clock()+1.2
		fire(buildPayload("KeyPress",{Key=Enum.KeyCode.G,MoveDirection=Vector3.new(0,0,0)}))
		task.spawn(function()
			task.wait(0.15)
			fire(buildPayload("KeyRelease",{Key=Enum.KeyCode.G}))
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
	fire(buildPayload("Console Move",{Tool=tool,ToolName=sel}))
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

--==== 攻击检测（弹反 / 格挡共用） ====
local selfHurtAt=0
local lastHealth=nil
local blockHoldUntil=0

local function enemyAnimAttacking(hum)
	local an=hum:FindFirstChildOfClass("Animator") or hum:FindFirstChild("Animator")
	if not an then return nil end
	local ok,tracks=pcall(function() return an:GetPlayingAnimationTracks() end)
	if not ok or not tracks then return nil end
	for _,tr in ipairs(tracks) do
		local anim=tr.Animation
		local id=anim and anim.AnimationId
		local d=id and PARRY[id]
		if d and tr.TimePosition>=d[1] and tr.TimePosition<=d[2] then
			return d
		end
	end
	return nil
end

-- 返回：目标信息 {pl,char,hrp,hum,dist,kind,dur}；kind = anim/state/hurt
local function attackNear(range)
	local ch,root,hum=me()
	if not ch or not root or not hum or hum.Health<=0 then return nil end
	local mp=root.Position
	local hurt=(selfHurtAt>0 and os.clock()-selfHurtAt<0.9)
	local best=nil
	for _,pl in ipairs(Players:GetPlayers()) do
		if isEnemy(pl) then
			local c=pl.Character
			local r=c and c:FindFirstChild("HumanoidRootPart")
			local h=c and c:FindFirstChildOfClass("Humanoid")
			if r and h and h.Health>0 then
				local d=(r.Position-mp).Magnitude
				if d<=range then
					local kind,dur=nil,nil
					if c:FindFirstChild("M1ing") or c:GetAttribute("M1ing") or c:FindFirstChild("BarrageBind") then
						kind,dur="state",0.35
					else
						local a=enemyAnimAttacking(h)
						if a then kind,dur="anim",a[3] end
					end
					if not kind then
						local v=0
						pcall(function() v=r.AssemblyLinearVelocity.Magnitude end)
						if v>45 then kind,dur="dash",0.35 end
					end
					if not kind and hurt then kind,dur="hurt",0.4 end
					if kind and (not best or d<best.dist) then
						best={pl=pl,char=c,hrp=r,hum=h,dist=d,kind=kind,dur=dur}
					end
				end
			end
		end
	end
	return best
end

local parryBusy=false
local function tryParry()
	if parryBusy or not S.autoParry then return end
	local ch,root,hum=me()
	if not ch or not root or not hum or hum.Health<=0 then return end
	if ch:FindFirstChild("M1ing") then return end
	local a=attackNear(S.parryRange)
	if not a then return end
	parryBusy=true
	fire(buildPayload("KeyPress",{Key=Enum.KeyCode.Four}))
	task.spawn(function()
		task.wait(0.1)
		fire(buildPayload("KeyRelease",{Key=Enum.KeyCode.Four}))
		task.wait(0.25)
		parryBusy=false
	end)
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
	local bb=mk("BillboardGui",{Name="ZQZC_ESP",Size=UDim2.fromOffset(130,46),AlwaysOnTop=true,MaxDistance=900,Adornee=hrp,Parent=gui})
	bb.StudsOffsetWorldSpace=Vector3.new(0,3.4,0)
	mk("TextLabel",{Size=UDim2.new(1,0,0,14),BackgroundTransparency=1,Text=pl.Name,Font=Enum.Font.GothamSemibold,TextSize=11,TextColor3=C.txt,TextStrokeColor3=Color3.new(0,0,0),TextStrokeTransparency=0.35,TextYAlignment=Enum.TextYAlignment.Center,Parent=bb})
	local hpbg=mk("Frame",{Size=UDim2.new(1,-16,0,5),Position=UDim2.fromOffset(8,15),BackgroundColor3=Color3.fromRGB(30,30,36),BackgroundTransparency=0.2,BorderSizePixel=0,Parent=bb})
	corner(hpbg,2)
	local hpf=mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=C.green,BorderSizePixel=0,Parent=hpbg})
	corner(hpf,2)
	return {pl=pl,char=c,bb=bb,hpbg=hpbg,hpf=hpf}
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
	for _,e in ipairs(espList) do
		local hum=e.char:FindFirstChildOfClass("Humanoid")
		if hum then
			local f=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
			e.hpf.Size=UDim2.new(f,0,1,0)
			e.hpf.BackgroundColor3=(f>0.6 and C.green) or (f>0.3 and C.accent) or C.red
			e.hpbg.Visible=S.espHp
		end
	end
end
local hlInst=nil
local hlBox=nil
local hlChar=nil
local function hlClear()
	if hlInst then pcall(function() hlInst:Destroy() end) hlInst=nil end
	if hlBox then pcall(function() hlBox:Destroy() end) hlBox=nil end
	hlChar=nil
end
local function hlSync()
	local t=(S.hlTarget and tgt) or nil
	if t and t.char and t.char.Parent then
		if hlChar~=t.char or not hlInst then
			hlClear()
			hlInst=Instance.new("Highlight")
			hlInst.Name="ZQZC_TGT"
			hlInst.FillColor=Color3.fromRGB(255,210,90)
			hlInst.FillTransparency=0.82
			hlInst.OutlineColor=Color3.fromRGB(255,210,90)
			hlInst.OutlineSize=3
			hlInst.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
			hlInst.Adornee=t.char
			hlInst.Parent=t.char
			local hrp=t.hrp
			if hrp then
				hlBox=Instance.new("BoxHandleAdornment")
				hlBox.Name="ZQZC_TGT_BOX"
				hlBox.Adornee=hrp
				hlBox.AlwaysOnTop=true
				hlBox.ZIndex=5
				hlBox.Transparency=0.75
				hlBox.Color3=Color3.fromRGB(255,210,90)
				hlBox.Size=Vector3.new(4.2,5.6,4.2)
				hlBox.Parent=gui
			end
			hlChar=t.char
		end
	else
		hlClear()
	end
end

--================ 面板 UI（照搬 mm2：顶栏 + 左栏页签 + 右功能） ================
local U={bg=Color3.fromRGB(238,233,223),row=Color3.fromRGB(243,237,227),off=Color3.fromRGB(212,204,191),accent=Color3.fromRGB(190,74,64),txt=Color3.fromRGB(38,38,38),dim=Color3.fromRGB(108,103,95)}

gui=mk("ScreenGui",{Name="ZQZC_Panel",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=60},core)
local vp=(WS.CurrentCamera and WS.CurrentCamera.ViewportSize) or Vector2.new(800,360)
local PW,PH=340,250
local x0=math.floor((vp.X-PW)/2)
local y0=math.floor((vp.Y-PH)/2)
local pn=mk("Frame",{Size=UDim2.fromOffset(PW,PH),Position=UDim2.fromOffset(x0,y0),BackgroundColor3=U.bg,BackgroundTransparency=0.03,BorderSizePixel=0,ZIndex=100},gui)
mk("UIStroke",{Color=Color3.fromRGB(120,110,98),Transparency=0.5},pn)
local bar=mk("Frame",{Size=UDim2.new(1,0,0,32),BackgroundTransparency=1,ZIndex=120},pn)
mk("TextLabel",{Size=UDim2.new(1,-80,1,0),Position=UDim2.fromOffset(14,0),BackgroundTransparency=1,Text="最强战场 · ZEN-NIN",Font=Enum.Font.GothamBold,TextSize=13,TextColor3=U.accent,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=122},bar)
local minBtn=mk("TextButton",{Size=UDim2.fromOffset(34,32),Position=UDim2.new(1,-68,0.5,0),AnchorPoint=Vector2.new(0,0.5),BackgroundTransparency=1,Text="－",Font=Enum.Font.GothamBold,TextSize=16,TextColor3=U.dim,ZIndex=125},bar)
local closeBtn=mk("TextButton",{Size=UDim2.fromOffset(34,32),Position=UDim2.new(1,-34,0.5,0),AnchorPoint=Vector2.new(0,0.5),BackgroundTransparency=1,Text="×",Font=Enum.Font.GothamBold,TextSize=18,TextColor3=U.dim,ZIndex=125},bar)
mk("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,32),BackgroundColor3=U.off,BackgroundTransparency=0.1,BorderSizePixel=0,ZIndex=118},pn)
local side=mk("Frame",{Size=UDim2.new(0,74,1,-33),Position=UDim2.fromOffset(0,33),BackgroundColor3=Color3.fromRGB(230,222,210),BorderSizePixel=0,ZIndex=300},pn)
local slay=Instance.new("UIListLayout") slay.Padding=UDim.new(0,4) slay.SortOrder=Enum.SortOrder.LayoutOrder slay.Parent=side
local spad=Instance.new("UIPadding") spad.PaddingLeft=UDim.new(0,6) spad.PaddingRight=UDim.new(0,6) spad.PaddingTop=UDim.new(0,6) spad.Parent=side

--==== 屏幕日志 + 弹条（照搬 mm2） ====
local DBG={lines={}}
dbg=function(msg)
	pcall(function()
		msg=tostring(msg)
		print("[ZEN-NIN] "..msg)
		DBG.lines[#DBG.lines+1]=msg
		if #DBG.lines>16 then table.remove(DBG.lines,1) end
		if not DBG.gui then
			local sg=mk("ScreenGui",{Name="zqzc_dbg",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=9500},core)
			local f=mk("Frame",{Size=UDim2.fromOffset(360,170),Position=UDim2.new(0,8,1,-178),BackgroundColor3=Color3.fromRGB(18,18,18),BorderSizePixel=0,ZIndex=9000},sg)
			mk("UIStroke",{Color=Color3.fromRGB(210,210,210),Transparency=0.35},f)
			DBG.label=mk("TextLabel",{Size=UDim2.new(1,-26,1,-10),Position=UDim2.fromOffset(8,6),BackgroundTransparency=1,Text="",Font=Enum.Font.Code,TextSize=11,TextColor3=Color3.fromRGB(235,235,235),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,ZIndex=9001},f)
			local xb=mk("TextButton",{Size=UDim2.fromOffset(20,20),Position=UDim2.new(1,-23,0,2),BackgroundTransparency=1,Text="×",Font=Enum.Font.GothamBold,TextSize=14,TextColor3=Color3.fromRGB(205,205,205),AutoButtonColor=false,ZIndex=9002},f)
			xb.MouseButton1Click:Connect(function() pcall(function() sg.Enabled=false end) end)
			DBG.gui=sg
		end
		DBG.gui.Enabled=true
		DBG.label.Text=table.concat(DBG.lines,"\n")
	end)
end
local function toastMsg(msg)
	pcall(function()
		local g=mk("ScreenGui",{IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=7000},core)
		local f=mk("Frame",{Size=UDim2.fromOffset(168,28),Position=UDim2.new(1,-180,0,58),BackgroundColor3=U.bg,BackgroundTransparency=1,ZIndex=10},g)
		local s=mk("UIStroke",{Color=Color3.fromRGB(25,25,25),Transparency=1},f)
		local t=mk("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text=tostring(msg),Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=Color3.fromRGB(190,150,60),TextTransparency=1,ZIndex=11},f)
		TS:Create(f,TweenInfo.new(0.22),{BackgroundTransparency=0.05}):Play()
		TS:Create(s,TweenInfo.new(0.22),{Transparency=0}):Play()
		TS:Create(t,TweenInfo.new(0.22),{TextTransparency=0}):Play()
		task.delay(2.6,function()
			TS:Create(f,TweenInfo.new(0.22),{BackgroundTransparency=1}):Play()
			TS:Create(s,TweenInfo.new(0.22),{Transparency=1}):Play()
			TS:Create(t,TweenInfo.new(0.22),{TextTransparency=1}):Play()
		end)
		task.delay(3.0,function() pcall(function() g:Destroy() end) end)
	end)
end

--==== 选项选择栏（点开列表选，mm2 风格） ====
local pickGui=nil
local function closePicker()
	if pickGui then pcall(function() pickGui:Destroy() end) pickGui=nil end
end
local function openPicker(title,opts,cur,cb)
	closePicker()
	local sg=mk("ScreenGui",{Name="zqzc_pick",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=9000},core)
	pickGui=sg
	local shade=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.4,Text="",AutoButtonColor=false,ZIndex=1},sg)
	shade.MouseButton1Click:Connect(closePicker)
	local w=math.min(260,math.max(180,math.floor(vp.X*0.72)))
	local rowH=32
	local show=math.min(#opts,8)
	local h=show*rowH+72
	local bx=math.floor((vp.X-w)/2)
	local by=math.floor((vp.Y-h)/2)
	local box=mk("Frame",{Size=UDim2.fromOffset(w,h),Position=UDim2.fromOffset(bx,by),BackgroundColor3=U.bg,BorderSizePixel=0,Active=true,ZIndex=2},sg)
	mk("UIStroke",{Color=Color3.fromRGB(120,110,98),Transparency=0.2},box)
	mk("TextLabel",{Size=UDim2.new(1,-20,0,26),Position=UDim2.fromOffset(12,6),BackgroundTransparency=1,Text=title,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=U.accent,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=3},box)
	local sf=mk("ScrollingFrame",{Size=UDim2.new(1,-16,h-66),Position=UDim2.fromOffset(8,36),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(0,0,0,#opts*rowH),ScrollBarThickness=2,ScrollBarImageColor3=U.off,ScrollingDirection=Enum.ScrollingDirection.Y,ZIndex=3},box)
	for i,o in ipairs(opts) do
		local sel=(o==cur)
		local b=mk("TextButton",{Size=UDim2.new(1,-4,0,rowH-4),Position=UDim2.fromOffset(2,(i-1)*rowH+2),BackgroundColor3=sel and U.accent or U.row,BorderSizePixel=0,Text=tostring(o),Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=sel and Color3.new(1,1,1) or U.txt,AutoButtonColor=false,ZIndex=4},sf)
		mk("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.4},b)
		local val=o
		b.MouseButton1Click:Connect(function()
			closePicker()
			pcall(cb,val)
		end)
	end
	local cb2=mk("TextButton",{Size=UDim2.fromOffset(84,26),Position=UDim2.new(1,-96,1,-36),BackgroundColor3=U.off,BorderSizePixel=0,Text="取消",Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=U.txt,AutoButtonColor=false,ZIndex=4},box)
	mk("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.4},cb2)
	cb2.MouseButton1Click:Connect(closePicker)
end

--==== 控件（mm2 那套：30 高行 + 32×18 开关 + 细滑条） ====
local uiSet={}
local function rowToggle(page,y,label,key,onChange)
	local row=mk("TextButton",{Size=UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,y),BackgroundColor3=U.row,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=130},page)
	mk("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.4},row)
	mk("TextLabel",{Size=UDim2.new(1,-56,1,0),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,Text=label,Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=U.txt,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=131},row)
	local sw=mk("Frame",{Size=UDim2.fromOffset(32,18),Position=UDim2.new(1,-42,0.5,-9),BackgroundColor3=S[key] and U.accent or U.off,BorderSizePixel=0,ZIndex=131},row)
	mk("UIStroke",{Color=Color3.fromRGB(95,88,80),Transparency=0.3},sw)
	local kn=mk("Frame",{Size=UDim2.fromOffset(14,14),Position=UDim2.fromOffset(S[key] and 16 or 2,2),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=132},sw)
	local function render()
		TS:Create(kn,TweenInfo.new(0.2,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.fromOffset(S[key] and 16 or 2,2)}):Play()
		TS:Create(sw,TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundColor3=S[key] and U.accent or U.off}):Play()
	end
	row.MouseButton1Click:Connect(function()
		S[key]=not S[key]
		render()
		if onChange then pcall(onChange,S[key]) end
	end)
	uiSet[key]=function(v)
		if S[key]~=v then
			S[key]=v
			render()
			if onChange then pcall(onChange,v) end
		end
	end
	return y+34
end

local function fmtVal(v,step,unit)
	if unit=="%" then return string.format("%d%%",math.floor(v+0.5)) end
	if unit=="s" then return string.format("%.2fs",v) end
	if unit=="格" then return string.format("%d 格",math.floor(v+0.5)) end
	if step>=1 then return string.format("%d",math.floor(v+0.5)) end
	if step>=0.1 then return string.format("%.1f",v) end
	return string.format("%.2f",v)
end

local function rowSlider(page,y,label,key,mn,mx,step,unit,cb)
	local row=mk("TextButton",{Size=UDim2.new(1,0,0,28),Position=UDim2.fromOffset(0,y),BackgroundColor3=U.row,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=130},page)
	mk("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.4},row)
	mk("TextLabel",{Size=UDim2.new(1,-84,1,0),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,Text=label,Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=U.txt,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=131},row)
	local val=mk("TextLabel",{Size=UDim2.fromOffset(70,28),Position=UDim2.new(1,-72,0,0),BackgroundTransparency=1,Text="",Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=U.accent,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=131},row)
	local trk=mk("TextButton",{Size=UDim2.new(1,-20,0,14),Position=UDim2.fromOffset(10,y+32),BackgroundColor3=U.off,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=130},page)
	mk("UIStroke",{Color=Color3.fromRGB(95,88,80),Transparency=0.35},trk)
	local fill=mk("Frame",{Size=UDim2.new(0,0,1,0),BackgroundColor3=U.accent,BorderSizePixel=0,ZIndex=131},trk)
	local grip=mk("Frame",{Size=UDim2.fromOffset(16,16),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0,0,0.5,0),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=132},trk)
	local function set(v,notify)
		v=math.clamp(tonumber(v) or mn,mn,mx)
		if step and step>0 then v=math.floor((v-mn)/step+0.5)*step+mn end
		S[key]=v
		local f=(v-mn)/(mx-mn)
		fill.Size=UDim2.new(f,0,1,0)
		grip.Position=UDim2.new(f,0,0.5,0)
		val.Text=fmtVal(v,step,unit)
		if notify and cb then pcall(cb,v) end
	end
	local drag=false
	local function fromX(x)
		local ax=trk.AbsolutePosition.X
		local aw=math.max(trk.AbsoluteSize.X,1)
		set(mn+math.clamp((x-ax)/aw,0,1)*(mx-mn),true)
	end
	trk.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			drag=true fromX(i.Position.X)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
			fromX(i.Position.X)
		end
	end)
	UIS.InputEnded:Connect(function() drag=false end)
	uiSet[key]=function(v) set(v,false) end
	set(S[key] or mn,false)
	return y+54
end

local function rowCycle(page,y,label,optsFn,key,onChange)
	local row=mk("TextButton",{Size=UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,y),BackgroundColor3=U.row,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=130},page)
	mk("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.4},row)
	mk("TextLabel",{Size=UDim2.new(1,-100,1,0),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,Text=label,Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=U.txt,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=131},row)
	local val=mk("TextLabel",{Size=UDim2.fromOffset(88,30),Position=UDim2.new(1,-90,0,0),BackgroundTransparency=1,Text="",Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=U.accent,TextXAlignment=Enum.TextXAlignment.Right,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=131},row)
	local function render()
		local v=S[key]
		val.Text=(v==nil or v=="") and "—" or tostring(v)
	end
	row.MouseButton1Click:Connect(function()
		local opts=optsFn and optsFn() or {}
		if #opts==0 then return end
		openPicker(label,opts,S[key],function(v)
			S[key]=v
			render()
			if onChange then pcall(onChange,v) end
		end)
	end)
	uiSet[key]=function(v) S[key]=v render() end
	render()
	return y+34
end

local function rowButton(page,y,label,act,cb)
	local row=mk("TextButton",{Size=UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,y),BackgroundColor3=U.row,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=130},page)
	mk("UIStroke",{Color=Color3.fromRGB(150,140,128),Transparency=0.4},row)
	mk("TextLabel",{Size=UDim2.new(1,-70,1,0),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,Text=label,Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=U.txt,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=131},row)
	mk("TextLabel",{Size=UDim2.fromOffset(56,30),Position=UDim2.new(1,-58,0,0),BackgroundTransparency=1,Text=act,Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=U.accent,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=131},row)
	row.MouseButton1Click:Connect(function() pcall(cb) end)
	return y+34
end

local function rowNote(page,y,text)
	mk("TextLabel",{Size=UDim2.new(1,0,0,16),Position=UDim2.fromOffset(10,y),BackgroundTransparency=1,Text=text,Font=Enum.Font.GothamMedium,TextSize=9,TextColor3=U.dim,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=131},page)
	return y+18
end

local function unloadAll()
	if blockHeld then pcall(releaseF) end
	pcall(flyStop)
	pcall(camUnlock)
	for _,e in ipairs(espList) do
		if e.bb then pcall(function() e.bb:Destroy() end) end
	end
	pcall(hlClear)
	pcall(function() if DBG.gui then DBG.gui:Destroy() end end)
	pcall(function() gui:Destroy() end)
end

--==== 页面 ====
local pages={}
local function mkPage(k)
	local pg=mk("ScrollingFrame",{Size=UDim2.new(1,-84,1,-44),Position=UDim2.fromOffset(80,38),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollBarImageColor3=U.off,CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,ZIndex=108,Visible=false},pn)
	pages[k]=pg
	return pg
end

do
	local pg=mkPage("combat")
	local y=2
	y=rowToggle(pg,y,"自动攻击","autoM1")
	y=rowToggle(pg,y,"自动格挡","autoBlock",function(on) if not on then pcall(releaseF) end end)
	y=rowToggle(pg,y,"自动弹反","autoParry")
	y=rowSlider(pg,y,"弹反距离","parryRange",8,80,2,"格")
	y=rowToggle(pg,y,"自瞄玩家","aimOn",function(on) if not on then pcall(camUnlock) end end)
	y=rowSlider(pg,y,"自瞄距离","aimRange",1,100,1,"格")
	y=rowToggle(pg,y,"自动开大","autoUlt")
	y=rowToggle(pg,y,"自动放技能","autoSkill")
	y=rowNote(pg,y,"自动战斗 / 光环")
	y=rowToggle(pg,y,"自动战斗","farmOn")
	y=rowCycle(pg,y,"优先目标",function() return {"最近","残血","最高击杀"} end,"farmPrio")
	y=rowSlider(pg,y,"搜索距离","farmRange",40,1500,10,"格")
	y=rowSlider(pg,y,"贴身距离","tpOff",1,8,0.5,"格")
	y=rowToggle(pg,y,"攻击光环","auraOn")
	y=rowSlider(pg,y,"光环范围","auraRange",4,40,1,"格")
	rowNote(pg,y,"")
end

do
	local pg=mkPage("esp")
	local y=2
	y=rowToggle(pg,y,"玩家透视","espOn")
	y=rowToggle(pg,y,"显示血条","espHp")

	y=rowToggle(pg,y,"高亮目标","hlTarget")
	rowNote(pg,y,"")
end

do
	local pg=mkPage("base")
	local y=2
	y=rowToggle(pg,y,"移动速度","spdOn",function(on)
		local _,_,h=me()
		if h then h.WalkSpeed=on and S.spd or 16 end
	end)
	y=rowSlider(pg,y,"速度值","spd",16,300,2,"")
	y=rowToggle(pg,y,"防定身","noStun")
	y=rowToggle(pg,y,"飞行","flyOn",function(on) if not on then pcall(flyStop) end end)
	y=rowSlider(pg,y,"飞行速度","flySpd",20,300,5,"")
	y=rowNote(pg,y,"传送")
	y=rowCycle(pg,y,"目标玩家",function()
		local t={}
		for _,pl in ipairs(Players:GetPlayers()) do
			if pl~=LP then t[#t+1]=pl.Name end
		end
		return t
	end,"tpPlayer")
	y=rowButton(pg,y,"传送到玩家","传送",function()
		local pl=S.tpPlayer~="" and Players:FindFirstChild(S.tpPlayer) or nil
		if pl then tpToPlayer(pl) toastMsg("已传送到 "..pl.Name) else toastMsg("先选一个玩家") end
	end)
	y=rowToggle(pg,y,"跟随玩家","tpFollow",function(on)
		if on and (S.tpPlayer=="" or not Players:FindFirstChild(S.tpPlayer)) then toastMsg("先选一个玩家") end
	end)
	y=rowCycle(pg,y,"地标点",function()
		local t={}
		for _,l in ipairs(LANDS) do t[#t+1]=l[1] end
		return t
	end,"land")
	y=rowButton(pg,y,"传送到地标","传送",function()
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
	y=rowButton(pg,y,"标记原位","标记",function()
		local root=myRoot()
		if root then markedCF=root.CFrame toastMsg("已标记原位") end
	end)
	y=rowButton(pg,y,"回到原位","回去",function()
		local root=myRoot()
		if root and markedCF then root.CFrame=markedCF toastMsg("已回到原位") else toastMsg("还没有标记") end
	end)
	y=rowButton(pg,y,"传送到最近敌人","过去",function()
		local t=pickTarget(3000,"最近")
		if t then tpBeside(t) toastMsg("已贴身") else toastMsg("附近没有敌人") end
	end)
	y=rowNote(pg,y,"面板")
	y=rowSlider(pg,y,"面板透明度","panelTr",0,80,5,"%",function(v)
		pn.BackgroundTransparency=0.03+v/100
	end)
	y=rowButton(pg,y,"还原角色","还原",function()
		if blockHeld then releaseF() end
		flyStop()
		if uiSet.flyOn then uiSet.flyOn(false) end
		if uiSet.spdOn then uiSet.spdOn(false) end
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
	y=rowButton(pg,y,"卸载面板","卸载",function() unloadAll() end)
	rowNote(pg,y,"")
end
--==== 左栏页签 ====
local TABS={ {"combat","战斗功能"}, {"esp","ESP"}, {"base","基础功能"} }
local tabBtns={}
for i,t in ipairs(TABS) do
	local b=mk("TextButton",{Size=UDim2.new(1,0,0,26),BackgroundColor3=U.row,BorderSizePixel=0,Text=t[2],Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=U.txt,AutoButtonColor=false,LayoutOrder=i,ZIndex=301},side)
	tabBtns[t[1]]=b
end
local function showPage(k)
	for tk,b in pairs(tabBtns) do
		local on=(tk==k)
		b.BackgroundColor3=on and U.accent or U.row
		b.TextColor3=on and Color3.new(1,1,1) or U.txt
	end
	for tk,pg in pairs(pages) do pg.Visible=(tk==k) end
end
for tk,b in pairs(tabBtns) do
	b.MouseButton1Click:Connect(function() showPage(tk) end)
end

--==== 收起图标（mm2 同款圆玻璃，里面换成 Z 素材） ====
local iconPos=Vector2.new(12,12)
local holder=mk("Frame",{Name="iconHolder",Size=UDim2.fromOffset(64,64),Position=UDim2.fromOffset(iconPos.X,iconPos.Y),BackgroundTransparency=1,ZIndex=900,Visible=false},gui)
local hit=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",AutoButtonColor=false,Active=true,Selectable=true,ZIndex=901},holder)
local ib=mk("TextButton",{Size=UDim2.fromOffset(36,36),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=0.45,Text="",AutoButtonColor=false,Active=false,ClipsDescendants=true,ZIndex=902},holder)
mk("UICorner",{CornerRadius=UDim.new(1,0)},ib)
mk("UIStroke",{Color=Color3.fromRGB(255,255,255),Transparency=0.25,Thickness=1.5},ib)
mk("UIGradient",{Rotation=125,Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(190,205,225))},ib)
mk("ImageLabel",{Size=UDim2.fromOffset(26,26),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,Image="rbxassetid://114937044381235",ScaleType=Enum.ScaleType.Fit,ZIndex=903},ib)
local holderScale=Instance.new("UIScale") holderScale.Scale=1 holderScale.Parent=holder

local dragging,moved=false,0
hit.InputBegan:Connect(function(i)
	if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
		dragging=true moved=0
	end
end)
hit.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then
		moved=moved+math.abs(i.Delta.X)+math.abs(i.Delta.Y)
		local p=holder.Position
		holder.Position=UDim2.fromOffset(p.X.Offset+i.Delta.X,p.Y.Offset+i.Delta.Y)
		iconPos=Vector2.new(holder.Position.X.Offset,holder.Position.Y.Offset)
	end
end)
hit.InputEnded:Connect(function()
	if not dragging then return end
	dragging=false
	if moved>=8 then return end
	holder.Visible=false
	pn.Visible=true
	pn.Size=UDim2.fromOffset(math.floor(PW*0.92),math.floor(PH*0.92))
	pn.Position=UDim2.fromOffset(x0+math.floor(PW*0.04),y0+math.floor(PH*0.04))
	pn.BackgroundTransparency=1
	TS:Create(pn,TweenInfo.new(0.24,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(PW,PH),Position=UDim2.fromOffset(x0,y0),BackgroundTransparency=0.03}):Play()
end)

minBtn.MouseButton1Click:Connect(function()
	pn.Visible=false
	holder.Position=UDim2.fromOffset(iconPos.X,iconPos.Y)
	holder.Visible=true
	holderScale.Scale=0.4
	TS:Create(holderScale,TweenInfo.new(0.24,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
end)
closeBtn.MouseButton1Click:Connect(function() unloadAll() end)

pn.BackgroundTransparency=0.03+S.panelTr/100
showPage("combat")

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
				lastHealth=nil
			end
			if hum then
				if lastHealth and hum.Health<lastHealth-0.5 then selfHurtAt=os.clock() end
				lastHealth=hum.Health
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
				if S.autoSkill then want=math.max(want,20) end
				if S.autoM1 then want=math.max(want,12) end
				if S.hlTarget then want=math.max(want,600) end
				if want>0 then
					local nr=pickTarget(want,S.farmPrio)
					if nr then
						if tgt and tgt.pl~=nr.pl and tgt.hrp and tgt.hrp.Parent and tgt.hum and tgt.hum.Health>0 and tgt.dist<=want and S.farmPrio=="最近" and nr.dist>tgt.dist*0.75 then
							local _,myr=me()
							if myr then tgt.dist=(tgt.hrp.Position-myr.Position).Magnitude end
						else
							tgt=nr
						end
					else
						tgt=nil
					end
				else
					tgt=nil
				end
				if S.aimOn and tgt and tgt.hrp and tgt.hrp.Parent and tgt.dist<=S.aimRange then
					pcall(camLock,tgt)
				else
					camUnlock()
				end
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
					if attackNear(S.parryRange) then
						blockHoldUntil=os.clock()+0.35
					end
					if os.clock()<blockHoldUntil then
						if not blockHeld then pressF() end
					elseif blockHeld then
						releaseF()
					end
				elseif blockHeld and not parryBusy then
					releaseF()
				end
				if S.autoParry and not parryBusy then
					tryParry()
				end
				if S.autoUlt then tryUlt() end
				if S.autoSkill and tgt and tgt.dist<=20 then trySkill() end
				local wantAtk=false
				if S.autoM1 and tgt and tgt.dist<=12 then wantAtk=true end
				if S.farmOn and tgt then wantAtk=true end
				if S.auraOn and tgt and tgt.dist<=S.auraRange then wantAtk=true end
				if wantAtk and not m1Busy then
					m1Busy=true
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
		task.wait(0.05)
		pcall(espSync)
		pcall(hlSync)
	end
end)

-- 初始提示
toastMsg("ZEN-NIN · 最强战场 已加载")
print("[ZEN-NIN] zqzc.lua loaded · TSB panel")
--====== 结束 ======
