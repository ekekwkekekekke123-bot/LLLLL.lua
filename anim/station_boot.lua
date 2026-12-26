--[[
	ORBITAL STATION · 粒子点云启动动画（测试版）
	放 StarterGui 下的 LocalScript；纯代码绘制，无素材 ID，无 Part / ViewportFrame
]]

-- ============================== config ==============================
local CFG = {
	bg        = Color3.fromRGB(5, 7, 13),      -- #05070D
	partCol   = Color3.fromRGB(191, 216, 255), -- #BFD8FF
	brightCol = Color3.fromRGB(255, 255, 255), -- #FFFFFF
	farCol    = Color3.fromRGB(74, 120, 200),  -- #4A78C8
	codeCol   = Color3.fromRGB(111, 168, 255), -- #6FA8FF
	btnCol    = Color3.fromRGB(176, 84, 72),   -- #B05448
	fovScale  = 1.4,
	camNear   = 13.0,
	camFar    = 13.0 * 0.85, -- 推近 15%
	angSpeed  = 0.4,
	pitch     = math.rad(15),
	tMerge    = 2.5,
	tRunEnd   = 7.5,
	maxDots   = 450,
}

local Players = game:GetService("Players")
local RS      = game:GetService("RunService")
local TS      = game:GetService("TweenService")
local LP      = Players.LocalPlayer

-- ============================== 工具函数 ==============================
local function new(cls, props, parent)
	local o = Instance.new(cls)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function tween(obj, sec, style, dir, goal)
	local t = TS:Create(obj, TweenInfo.new(sec, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function later(sec, fn)
	task.delay(sec, fn)
end

local function lerp(a, b, t) return a + (b - a) * t end

local function clamp01(x)
	if x < 0 then return 0 elseif x > 1 then return 1 end
	return x
end

local function easeOutCubic(x)
	local u = 1 - x
	return 1 - u * u * u
end

local function colLerp(a, b, t)
	return Color3.new(lerp(a.R, b.R, t), lerp(a.G, b.G, t), lerp(a.B, b.B, t))
end

-- 3D 旋转
local function rotY(x, y, z, a)
	local c, s = math.cos(a), math.sin(a)
	return x * c + z * s, y, -x * s + z * c
end

local function rotX(x, y, z, a)
	local c, s = math.cos(a), math.sin(a)
	return x, y * c - z * s, y * s + z * c
end

-- 椭圆轨道上的点（roll 绕 Z，tilt 绕 X）
local function orbitPos(d, th)
	local x = d.r * math.cos(th)
	local y = d.r * 0.55 * math.sin(th)
	local z = 0
	local cr, sr = math.cos(d.roll), math.sin(d.roll)
	x, y = x * cr - y * sr, x * sr + y * cr
	local ct, st = math.cos(d.tilt), math.sin(d.tilt)
	y, z = y * ct - z * st, y * st + z * ct
	return x, y, z
end

local function randomDir()
	local th = math.random() * math.pi * 2
	local cz = math.random() * 2 - 1
	local sz = math.sqrt(math.max(0, 1 - cz * cz))
	return math.cos(th) * sz, cz, math.sin(th) * sz
end

-- ============================== 全局状态 ==============================
local gui, root, dots, conn
local dead = false
local closing = false

local function cleanup()
	if dead then return end
	dead = true
	if conn then
		pcall(function() conn:Disconnect() end)
		conn = nil
	end
	if gui then
		pcall(function() gui:Destroy() end)
		gui = nil
	end
end

-- 出错时在屏幕上暴错（测试期用，方便手机看）
local function showErr(msg)
	pcall(function()
		local pg = LP:FindFirstChild("PlayerGui")
		if not pg then return end
		local old = pg:FindFirstChild("OrbitalErr")
		if old then old:Destroy() end
		local sg = new("ScreenGui", { Name = "OrbitalErr", ResetOnSpawn = false, DisplayOrder = 9999, IgnoreGuiInset = true }, pg)
		new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 40),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.new(0, 0, 0.08, 0),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.2,
			TextColor3 = Color3.fromRGB(255, 130, 130),
			TextWrapped = true,
			Font = Enum.Font.Code,
			TextSize = 14,
			Text = "ORBITAL ERR: " .. tostring(msg),
		}, sg)
	end)
end

-- ============================== 主流程 ==============================
local ok, err = pcall(function()
	local playerGui = LP:WaitForChild("PlayerGui", 10)
	if not playerGui then return end

	-- ---- 界面骨架 ----
	gui = new("ScreenGui", {
		Name = "OrbitalBoot",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 900,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)

	-- 根容器：优先 CanvasGroup（用于整体淡出）
	local cgOk, cg = pcall(function() return Instance.new("CanvasGroup") end)
	if cgOk and cg then
		root = cg
		root.Name = "Root"
		root.Size = UDim2.fromScale(1, 1)
		root.BackgroundTransparency = 1
		root.BorderSizePixel = 0
		root.GroupTransparency = 0
		root.Parent = gui
	else
		root = new("Frame", { Name = "Root", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0 }, gui)
	end

	-- 背景
	new("Frame", {
		Name = "Bg",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = CFG.bg,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, root)

	-- 粒子容器
	dots = new("Frame", { Name = "Dots", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5 }, root)

	-- ---- 顶部 SKIP（不随淡出，ZIndex 最高） ----
	local skip = new("TextButton", {
		Name = "Skip",
		Size = UDim2.fromOffset(78, 30),
		Position = UDim2.new(1, -90, 0, 14),
		BackgroundColor3 = Color3.fromRGB(18, 24, 38),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Text = "SKIP ▸",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(205, 220, 245),
		AutoButtonColor = false,
		ZIndex = 5000,
	}, gui)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, skip)
	skip.MouseButton1Click:Connect(function()
		pcall(cleanup)
	end)

	-- ============================== generatePoints ==============================
	local pts = {}
	local function addPt(x, y, z, kind, opts)
		opts = opts or {}
		local a1 = math.random() * math.pi * 2
		local a2 = math.random() * math.pi * 2
		local dist = 18 + math.random() * 16
		local p = {
			x = x, y = y, z = z, kind = kind,
			phase = opts.phase or (math.random() * math.pi * 2),
			spd = opts.spd or 1,
			ch = opts.ch,
			orbit = opts.orbit,
			glow = opts.glow and true or false,
			-- 聚合阶段的起始偏离（飞入）
			ox = math.cos(a1) * dist,
			oy = math.sin(a2) * dist * 0.8,
			oz = (math.random() * 2 - 1) * 10,
		}
		pts[#pts + 1] = p
		return p
	end

	-- 1) 主舱体：沿 Z 轴的圆柱，180 点
	do
		local N = 180
		for i = 1, N do
			local t = (i - 1) / (N - 1)
			local z = -3 + 6 * t
			local base = 1.2 + 0.75 * math.sin(math.pi * t)
			local bump = 0.10 * math.sin(t * math.pi * 9)
			local r = base + bump
			local a = i * 2.3999632 -- 黄金角，分布均匀
			addPt(r * math.cos(a), r * math.sin(a), z, "body", { glow = (i == 1 or i == 91) })
		end
	end

	-- 2) 圆环：5 个位置，各 24 点；其中 2 圈再加稀疏外环
	do
		local ringZ = { -2.2, -1.1, 0, 1.1, 2.2 }
		for ri = 1, 5 do
			local r = 1.55 + 0.2 * (ri - 1)
			local z = ringZ[ri]
			for j = 1, 24 do
				local a = (j - 1) / 24 * math.pi * 2
				addPt(r * math.cos(a), r * math.sin(a), z, "ring", { glow = (j % 8 == 1) })
			end
			if ri == 2 or ri == 4 then
				local r2 = r + 0.85
				for j = 1, 12 do
					local a = (j - 1) / 12 * math.pi * 2
					addPt(r2 * math.cos(a), r2 * math.sin(a), z, "ring2")
				end
			end
		end
	end

	-- 3) 轨道：3 条倾斜椭圆，各 30 点 + 1 颗沿轨道运动的亮点
	local orbits = {}
	do
		local defs = {
			{ r = 4.4, tilt = 0.42, roll = 0.0, spd = 0.55 },
			{ r = 3.8, tilt = -0.65, roll = 0.9, spd = -0.40 },
			{ r = 3.2, tilt = 1.00, roll = 2.0, spd = 0.70 },
		}
		for _, d in ipairs(defs) do
			orbits[#orbits + 1] = d
			for j = 1, 30 do
				local th = (j - 1) / 30 * math.pi * 2
				local x, y, z = orbitPos(d, th)
				addPt(x, y, z, "orbit")
			end
			addPt(0, 0, 0, "orbitBright", { orbit = d, phase = math.random() * math.pi * 2, glow = true })
		end
	end

	-- 4) 星星：25 个 "✦"
	do
		for i = 1, 25 do
			local dx, dy, dz = randomDir()
			local r = 7 + math.random() * 7
			addPt(dx * r, dy * r * 0.75, dz * r, "star", {
				phase = math.random() * math.pi * 2,
				spd = 0.7 + math.random() * 1.5,
			})
		end
	end

	-- 5) 几何小图标：8 个
	do
		local chars = { "△", "◇", "⬡", "○" }
		for i = 1, 8 do
			local dx, dy, dz = randomDir()
			local r = 5.5 + math.random() * 4
			addPt(dx * r, dy * r, dz * r, "icon", {
				phase = math.random() * math.pi * 2,
				spd = 0.5 + math.random() * 0.7,
				ch = chars[((i - 1) % 4) + 1],
			})
		end
	end

	assert(#pts <= CFG.maxDots, "粒子数超过上限: " .. tostring(#pts))

	-- ---- 预创建所有粒子对象（之后只改属性） ----
	local glowCount = 0
	for i = 1, #pts do
		local p = pts[i]
		if p.kind == "star" then
			p.obj = new("TextLabel", {
				Text = "✦",
				Font = Enum.Font.GothamBold,
				TextSize = 12,
				TextColor3 = CFG.partCol,
				TextTransparency = 1,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(40, 40),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				ZIndex = 10,
			}, dots)
		elseif p.kind == "icon" then
			p.obj = new("TextLabel", {
				Text = p.ch,
				Font = Enum.Font.GothamBold,
				TextSize = 18,
				TextColor3 = CFG.partCol,
				TextTransparency = 1,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(60, 60),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				ZIndex = 11,
			}, dots)
		else
			p.obj = new("Frame", {
				Size = UDim2.fromOffset(3, 3),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundColor3 = CFG.partCol,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 10,
			}, dots)
			new("UICorner", { CornerRadius = UDim.new(1, 0) }, p.obj)
			if p.glow and glowCount < 20 then
				glowCount = glowCount + 1
				p.glowObj = new("Frame", {
					Size = UDim2.fromScale(3, 3),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					BackgroundColor3 = CFG.brightCol,
					BackgroundTransparency = 0.85,
					BorderSizePixel = 0,
					ZIndex = 9,
				}, p.obj)
				new("UICorner", { CornerRadius = UDim.new(1, 0) }, p.glowObj)
			end
		end
	end

	-- ============================== 光线 / 文字 / 标题 / 按钮 ==============================
	local rays = {}
	for i = 1, 4 do
		local r = new("Frame", {
			Size = UDim2.new(0, 2, 1.6, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(-0.4, 0.2),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			Rotation = -25,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 6,
		}, root)
		new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.35),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, r)
		rays[i] = r
	end

	local codeLines = {
		"def build_station(ring_count=5):",
		"    hull = cylinder(length=6, radius=1.9)",
		"    for i in range(ring_count):",
		"        hull.add_ring(z=i*1.2, r=1.6+0.2*i)",
		"    orbit = ellipse(tilt=19 deg, r=4.2)",
		"    return assemble(hull, orbit)",
	}
	local codeText = table.concat(codeLines, "\n")
	local code = new("TextLabel", {
		Size = UDim2.new(0.34, 0, 0.44, 0),
		Position = UDim2.new(0.04, 0, 0.18, 0),
		BackgroundTransparency = 1,
		Text = "",
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = CFG.codeCol,
		TextTransparency = 0.85,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		ZIndex = 20,
	}, root)

	local title = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 34),
		Position = UDim2.new(0, 0, 0.72, 0),
		BackgroundTransparency = 1,
		Text = "ORBITAL STATION",
		Font = Enum.Font.GothamBold,
		TextSize = 26,
		TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = 1,
		ZIndex = 20,
	}, root)

	local sub = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.new(0, 0, 0.72, 34),
		BackgroundTransparency = 1,
		Text = "粒子轨道系统 // 加载完成",
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = Color3.fromRGB(230, 236, 248),
		TextTransparency = 1,
		ZIndex = 20,
	}, root)

	local btn = new("TextButton", {
		Size = UDim2.fromOffset(110, 34),
		Position = UDim2.new(0.5, 0, 0.72, 66),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = CFG.btnCol,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "访 问",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = 1,
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 21,
	}, root)
	new("UICorner", { CornerRadius = UDim.new(0, 17) }, btn)

	btn.MouseButton1Click:Connect(function()
		if closing or dead then return end
		closing = true
		if root:IsA("CanvasGroup") then
			local tw = tween(root, 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { GroupTransparency = 1 })
			tw.Completed:Connect(function()
				pcall(cleanup)
			end)
		else
			pcall(cleanup)
		end
	end)

	-- ============================== project ==============================
	-- 透视投影由 render 内直接计算：
	-- scale = fov / (z + camDist)；屏幕坐标 = 中心 + (x, y) * scale

	-- ============================== 阶段控制 + 渲染循环 ==============================
	local t0 = os.clock()
	local lastCodeLen = -1
	local lastTitleA = -1
	local lastBtnA = -1
	local btnShown = false

	local function render(dt)
		if dead then return end
		local t = os.clock() - t0

		-- 阶段进度
		local em = easeOutCubic(clamp01(t / CFG.tMerge)) -- 0~2.5s 聚合
		local runP = clamp01((t - CFG.tMerge) / (CFG.tRunEnd - CFG.tMerge)) -- 2.5~7.5s 运转

		-- 相机推进（camDist 减小 15%）
		local camDist = lerp(CFG.camNear, CFG.camFar, runP)

		-- 整体旋转 + 俯仰 + 摆动
		local angY = t * CFG.angSpeed
		local pitch = CFG.pitch + math.sin(t * 0.8) * 0.05
		local sway = math.sin(t * 0.55) * 0.07

		-- 聚合阶段整体从小放大
		local gScale = 0.35 + 0.65 * em

		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		local vw, vh = vp.X, vp.Y
		if vw < 2 or vh < 2 then return end
		local cx, cy = vw * 0.5, vh * 0.5
		local fov = math.min(vw, vh) * CFG.fovScale

		for i = 1, #pts do
			local p = pts[i]
			local kind = p.kind
			local x, y, z = p.x, p.y, p.z

			-- 轨道亮点的位置随时刷新
			if kind == "orbitBright" then
				x, y, z = orbitPos(p.orbit, t * p.spd + p.phase)
			elseif kind == "icon" then
				-- 缓慢漂浮
				x = x + math.sin(t * 0.4 * p.spd + p.phase) * 0.35
				y = y + math.cos(t * 0.33 * p.spd + p.phase) * 0.30
			end

			-- 旋转（星星转得慢一点，制造视差）
			local spin = (kind == "star") and 0.25 or 1
			x, y, z = rotY(x, y, z, angY * spin)
			x, y, z = rotX(x, y, z, pitch)
			x, y, z = rotY(x, y, z, sway)

			-- 聚合：从屏幕外随机位置飞入
			if em < 1 then
				local off = 1 - em
				x = x + p.ox * off
				y = y + p.oy * off
				z = z + p.oz * off
			end

			-- 整体缩放
			x = x * gScale
			y = y * gScale
			z = z * gScale

			local obj = p.obj
			local depth = z + camDist
			if depth < 0.6 then
				obj.Visible = false
			else
				local sc = fov / depth
				local px = (cx + x * sc) / vw
				local py = (cy + y * sc) / vh
				local df = clamp01((depth - 4) / 16) -- 0 近 → 1 远

				obj.Position = UDim2.fromScale(px, py)

				if kind == "star" then
					local ts = math.clamp(sc * 0.16, 8, 22)
					obj.TextSize = ts
					local tw = 0.5 + 0.5 * math.sin(t * 2.2 * p.spd + p.phase)
					local targetTr = 0.25 + 0.55 * df + 0.30 * tw
					obj.TextTransparency = math.clamp(1 - em * (1 - targetTr), 0, 1)
					obj.TextColor3 = colLerp(CFG.brightCol, CFG.farCol, df * 0.85)
				elseif kind == "icon" then
					local ts = math.clamp(sc * 0.42, 14, 34)
					obj.TextSize = ts
					local targetTr = 0.20 + 0.50 * df
					obj.TextTransparency = math.clamp(1 - em * (1 - targetTr), 0, 1)
					obj.TextColor3 = colLerp(CFG.partCol, CFG.farCol, df)
				else
					local sz = math.clamp(sc * 0.075, 2, 5)
					if kind == "orbitBright" then
						sz = sz * 1.7
					elseif kind == "ring2" then
						sz = sz * 0.75
					end
					obj.Size = UDim2.fromOffset(sz, sz)

					local targetTr, col
					if kind == "orbit" then
						targetTr = lerp(0.6, 0.88, df)
						col = CFG.brightCol
					elseif kind == "orbitBright" then
						targetTr = 0.05
						col = CFG.brightCol
					else
						targetTr = 0.06 + 0.60 * df
						col = colLerp(CFG.partCol, CFG.farCol, df)
					end
					obj.BackgroundTransparency = math.clamp(1 - em * (1 - targetTr), 0, 1)
					obj.BackgroundColor3 = col
				end

				obj.Visible = true
			end
		end

		-- ---- 4 条斜向光线：3~7s 依次划过 ----
		for i = 1, 4 do
			local r = rays[i]
			local st = 3.0 + (i - 1) * 0.85
			local p = (t - st) / 0.9
			if p >= 0 and p <= 1 then
				local e
				if p < 0.5 then
					e = 2 * p * p
				else
					local q = -2 * p + 2
					e = 1 - q * q / 2
				end
				r.Visible = true
				r.Position = UDim2.fromScale(lerp(-0.4, 1.4, e), 0.12 + (i - 1) * 0.18)
				r.BackgroundTransparency = 0
			else
				r.Visible = false
			end
		end

		-- ---- 左侧代码：逐行打字机 ----
		local shown = math.floor(clamp01((t - CFG.tMerge) / 4.5) * #codeText)
		shown = math.min(shown, #codeText)
		if shown ~= lastCodeLen then
			lastCodeLen = shown
			code.Text = string.sub(codeText, 1, shown)
		end

		-- ---- 标题 / 按钮：7.5s 后淡入 ----
		local ta = clamp01((t - CFG.tRunEnd) / 1.0)
		if ta ~= lastTitleA then
			lastTitleA = ta
			title.TextTransparency = 1 - ta
			sub.TextTransparency = 1 - ta * 0.85
		end

		local ba = clamp01((t - 8.1) / 0.7)
		if ba > 0 and not btnShown then
			btnShown = true
			btn.Visible = true
		end
		if ba ~= lastBtnA then
			lastBtnA = ba
			btn.BackgroundTransparency = 1 - ba
			btn.TextTransparency = 1 - ba
		end
	end

	conn = RS.RenderStepped:Connect(function(dt)
		-- 主循环整体包 pcall：出错立刻清理
		local rok, rerr = pcall(render, dt)
		if not rok then
			warn("[ORBITAL] render error: " .. tostring(rerr))
			pcall(showErr, rerr)
			pcall(cleanup)
		end
	end)
end)

if not ok then
	warn("[ORBITAL] init error: " .. tostring(err))
	pcall(showErr, err)
	pcall(cleanup)
end
