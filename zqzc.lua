--====== 最强战场 面板 zqzc.lua ======
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local BG = Color3.fromRGB(238, 233, 223)
local BG_DARK = Color3.fromRGB(226, 219, 207)
local BLACK = Color3.fromRGB(20, 20, 20)
local ACCENT = Color3.fromRGB(190, 74, 64)
local WHITE = Color3.fromRGB(248, 246, 241)

local state = {
    autoPunch = false,
    autoBlock = false,
    autoAim = false,
}
local AIM_RANGE = 60
local currentTarget = nil
local blockHeld = false
local lastChar = nil
local cachedRemote = nil

-- 清理旧面板
local core = (gethui and gethui()) or game:GetService("CoreGui")
pcall(function()
    local old = core:FindFirstChild("ZQZC_Panel")
    if old then old:Destroy() end
end)

-- 找 Communicate
local function getRemote()
    if cachedRemote and cachedRemote.Parent then
        return cachedRemote
    end
    cachedRemote = nil
    local live = workspace:FindFirstChild("Live")
    if live then
        for _, d in ipairs(live:GetDescendants()) do
            if d:IsA("RemoteEvent") and d.Name == "Communicate" then
                cachedRemote = d
                break
            end
        end
    end
    return cachedRemote
end

local function fireComm(tbl)
    local r = getRemote()
    if not r then return false end
    local ok = pcall(function()
        r:FireServer(tbl)
    end)
    return ok
end

-- 找 60 格内最近的活玩家（无 FOV / 360°）
local function findTarget()
    local char = LP.Character
    if not char then return nil end
    local myHrp = char:FindFirstChild("HumanoidRootPart")
    local myHum = char:FindFirstChildOfClass("Humanoid")
    if not myHrp or not myHum or myHum.Health <= 0 then return nil end

    local myPos = myHrp.Position
    local best, bestDist = nil, AIM_RANGE

    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP then
            local c = pl.Character
            if c then
                local hum = c:FindFirstChildOfClass("Humanoid")
                local hrp = c:FindFirstChild("HumanoidRootPart")
                if hum and hrp and hum.Health > 0 then
                    local sameTeam = (LP.Team ~= nil and pl.Team ~= nil and LP.Team == pl.Team)
                    if not sameTeam then
                        local d = (hrp.Position - myPos).Magnitude
                        if d <= AIM_RANGE and d < bestDist then
                            bestDist = d
                            best = { pl = pl, hrp = hrp, hum = hum, dist = d }
                        end
                    end
                end
            end
        end
    end
    return best
end

-- 没锁目标时用相机方向造一个 MousePos
local function cameraMouseCFrame()
    local cam = workspace.CurrentCamera
    if not cam then return CFrame.new(0, 0, 0) end
    local origin = cam.CFrame.Position
    local dir = cam.CFrame.LookVector
    local pos
    local ok, res = pcall(function()
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        local ch = LP.Character
        if ch then rp.FilterDescendantsInstances = { ch } end
        local hit = workspace:Raycast(origin, dir * 300, rp)
        return hit and hit.Position or (origin + dir * 100)
    end)
    if ok and res then pos = res else pos = origin + dir * 100 end
    return CFrame.lookAt(pos, pos + dir)
end

-- 朝目标造 MousePos CFrame
local function aimCFrame(target)
    local char = LP.Character
    local myHrp = char and char:FindFirstChild("HumanoidRootPart")
    if not myHrp or not target or not target.hrp or not target.hrp.Parent then
        return nil
    end
    local tp = target.hrp.Position
    local dir = tp - myHrp.Position
    if dir.Magnitude < 0.05 then
        return CFrame.new(tp)
    end
    dir = dir.Unit
    return CFrame.lookAt(tp, tp + dir)
end

local function getAimCFrame()
    if state.autoAim then
        if currentTarget and currentTarget.hrp and currentTarget.hrp.Parent
            and currentTarget.hum and currentTarget.hum.Health > 0 then
            local cf = aimCFrame(currentTarget)
            if cf then return cf end
        end
        local t = findTarget()
        if t then
            currentTarget = t
            local cf = aimCFrame(t)
            if cf then return cf end
        end
    end
    return cameraMouseCFrame()
end

-- 改手动平A的 MousePos 实现无死角强锁
local hookedNC = false
pcall(function()
    if type(getrawmetatable) == "function" and type(getnamecallmethod) == "function" then
        local mt = getrawmetatable(game)
        if mt and type(mt.__namecall) == "function" then
            pcall(setreadonly, mt, false)
            local oldNC = mt.__namecall
            mt.__namecall = function(self, ...)
                local m = getnamecallmethod()
                if m == "FireServer" and state.autoAim and self and self.Name == "Communicate" then
                    local n = select("#", ...)
                    local args = {...}
                    local modified = false
                    if n > 0 and typeof(args[1]) == "table" then
                        local tbl = args[1]
                        if tbl.Goal == "LeftClick" then
                            pcall(function()
                                local cf = getAimCFrame()
                                if cf then
                                    tbl.MousePos = cf
                                    modified = true
                                end
                            end)
                        end
                    end
                    if modified then
                        return oldNC(self, table.unpack(args, 1, n))
                    end
                end
                return oldNC(self, ...)
            end
            hookedNC = true
        end
    end
end)

-- 发包封装
local function sendLeftClick()
    local cf = getAimCFrame()
    fireComm({ Tick = 1, Mobile = true, Goal = "LeftClick", MousePos = cf })
    fireComm({ Mobile = true, Goal = "LeftClickRelease", Tick = 1 })
end

local function sendBlockPress()
    local cf = getAimCFrame()
    return fireComm({ Tick = 1, Goal = "KeyPress", Key = Enum.KeyCode.F, MousePos = cf })
end

local function sendBlockRelease()
    return fireComm({ Goal = "KeyRelease", Key = Enum.KeyCode.F, Tick = 1 })
end

-- ================= 面板 UI =================
local gui = Instance.new("ScreenGui")
gui.Name = "ZQZC_Panel"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = core

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(460, 284)
main.Position = UDim2.fromOffset(24, 70)
main.BackgroundColor3 = BG
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = BLACK
mainStroke.Thickness = 2
mainStroke.Parent = main

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 34)
header.BackgroundColor3 = BG_DARK
header.BorderSizePixel = 0
header.Parent = main

local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, 0, 0, 2)
headerLine.Position = UDim2.new(0, 0, 1, -2)
headerLine.BackgroundColor3 = BLACK
headerLine.BorderSizePixel = 0
headerLine.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -96, 1, 0)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Active = true
title.Text = "最强战场  |  ZQZC"
title.Font = Enum.Font.SourceSansSemibold
title.TextSize = 17
title.TextColor3 = BLACK
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local function windowBtn(txt, right, cb)
    local b = Instance.new("TextButton")
    b.AnchorPoint = Vector2.new(1, 0)
    b.Size = UDim2.fromOffset(26, 22)
    b.Position = UDim2.new(1, -right, 0, 6)
    b.BackgroundColor3 = BG
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Font = Enum.Font.SourceSansSemibold
    b.TextSize = 16
    b.TextColor3 = BLACK
    b.Text = txt
    b.Parent = header
    local st = Instance.new("UIStroke")
    st.Color = BLACK
    st.Thickness = 2
    st.Parent = b
    b.MouseButton1Click:Connect(cb)
    return b
end

-- 左栏
local left = Instance.new("Frame")
left.Size = UDim2.new(0, 96, 1, -34)
left.Position = UDim2.fromOffset(0, 34)
left.BackgroundTransparency = 1
left.Parent = main

local vline = Instance.new("Frame")
vline.Size = UDim2.new(0, 2, 1, -34)
vline.Position = UDim2.fromOffset(96, 34)
vline.BackgroundColor3 = BLACK
vline.BorderSizePixel = 0
vline.Parent = main

local tab = Instance.new("TextButton")
tab.Size = UDim2.new(1, 0, 0, 40)
tab.Position = UDim2.fromOffset(0, 0)
tab.BackgroundColor3 = ACCENT
tab.BorderSizePixel = 0
tab.AutoButtonColor = false
tab.Font = Enum.Font.SourceSansSemibold
tab.TextSize = 15
tab.TextColor3 = WHITE
tab.Text = "基础功能"
tab.Parent = left

local tabLine = Instance.new("Frame")
tabLine.Size = UDim2.new(1, 0, 0, 2)
tabLine.Position = UDim2.new(0, 0, 1, -2)
tabLine.BackgroundColor3 = BLACK
tabLine.BorderSizePixel = 0
tabLine.Parent = tab

-- 右区
local right = Instance.new("Frame")
right.Size = UDim2.new(1, -98, 1, -34)
right.Position = UDim2.fromOffset(98, 34)
right.BackgroundTransparency = 1
right.Parent = main

local secTitle = Instance.new("TextLabel")
secTitle.Size = UDim2.new(1, -24, 0, 32)
secTitle.Position = UDim2.fromOffset(14, 4)
secTitle.BackgroundTransparency = 1
secTitle.Text = "基础功能"
secTitle.Font = Enum.Font.SourceSansSemibold
secTitle.TextSize = 18
secTitle.TextColor3 = BLACK
secTitle.TextXAlignment = Enum.TextXAlignment.Left
secTitle.Parent = right

local secLine = Instance.new("Frame")
secLine.Size = UDim2.new(1, -24, 0, 1)
secLine.Position = UDim2.fromOffset(12, 38)
secLine.BackgroundColor3 = BLACK
secLine.BorderSizePixel = 0
secLine.Parent = right

local function makeSwitch(parent, pos, key, onChange)
    local sw = Instance.new("Frame")
    sw.Size = UDim2.fromOffset(52, 26)
    sw.Position = pos
    sw.BackgroundColor3 = BG
    sw.BorderSizePixel = 0
    sw.Parent = parent
    local st = Instance.new("UIStroke")
    st.Color = BLACK
    st.Thickness = 2
    st.Parent = sw

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(20, 18)
    knob.Position = UDim2.fromOffset(3, 4)
    knob.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    knob.BorderSizePixel = 0
    knob.Parent = sw

    local click = Instance.new("TextButton")
    click.Size = UDim2.new(1, 0, 1, 0)
    click.BackgroundTransparency = 1
    click.Text = ""
    click.AutoButtonColor = false
    click.Parent = sw

    local function render()
        if state[key] then
            sw.BackgroundColor3 = ACCENT
            knob.Position = UDim2.fromOffset(29, 4)
            knob.BackgroundColor3 = WHITE
        else
            sw.BackgroundColor3 = BG
            knob.Position = UDim2.fromOffset(3, 4)
            knob.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        end
    end

    click.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        render()
        if onChange then pcall(onChange, state[key]) end
    end)
    render()
    return sw
end

local function makeRow(parent, y, text, key, onChange)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -24, 0, 54)
    row.Position = UDim2.fromOffset(12, y)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local lab = Instance.new("TextLabel")
    lab.Size = UDim2.new(1, -78, 1, 0)
    lab.BackgroundTransparency = 1
    lab.Text = text
    lab.Font = Enum.Font.SourceSansSemibold
    lab.TextSize = 16
    lab.TextColor3 = BLACK
    lab.TextXAlignment = Enum.TextXAlignment.Left
    lab.Parent = row

    makeSwitch(row, UDim2.new(1, -56, 0.5, -13), key, onChange)

    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, 0, 0, 1)
    line.Position = UDim2.new(0, 0, 1, 0)
    line.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    line.BorderSizePixel = 0
    line.Parent = row
end

makeRow(right, 50, "自动挥拳", "autoPunch", function(on) end)

makeRow(right, 104, "自动格挡", "autoBlock", function(on)
    if on then
        lastChar = LP.Character
        blockHeld = sendBlockPress()
    else
        if blockHeld then
            blockHeld = false
            sendBlockRelease()
        end
    end
end)

makeRow(right, 158, "自瞄玩家", "autoAim", function(on)
    if on then
        currentTarget = findTarget()
    else
        currentTarget = nil
    end
end)

-- 收起图标
local icon = Instance.new("TextButton")
icon.Name = "ZQZC_Icon"
icon.Size = UDim2.fromOffset(46, 46)
icon.Position = main.Position
icon.BackgroundColor3 = BG
icon.BorderSizePixel = 0
icon.AutoButtonColor = false
icon.Font = Enum.Font.SourceSansSemibold
icon.TextSize = 18
icon.TextColor3 = BLACK
icon.Text = "ZEN-NIN"
icon.Visible = false
icon.Parent = gui
local iconStroke = Instance.new("UIStroke")
iconStroke.Color = BLACK
iconStroke.Thickness = 2
iconStroke.Parent = icon
icon.MouseButton1Click:Connect(function()
    icon.Visible = false
    main.Visible = true
end)

windowBtn("－", 36, function()
    main.Visible = false
    icon.Position = main.Position
    icon.Visible = true
end)

windowBtn("×", 6, function()
    if blockHeld then
        blockHeld = false
        pcall(sendBlockRelease)
    end
    gui:Destroy()
end)

-- 拖动
do
    local dragging, dragStart, startPos
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + (input.Position.X - dragStart.X),
                startPos.Y.Scale, startPos.Y.Offset + (input.Position.Y - dragStart.Y)
            )
        end
    end)
end

-- 0.1 秒战斗扫描循环
task.spawn(function()
    while gui.Parent do
        task.wait(0.1)
        pcall(function()
            if state.autoAim then
                currentTarget = findTarget()
            else
                currentTarget = nil
            end

            local char = LP.Character
            if char ~= lastChar then
                lastChar = char
                blockHeld = false
            end

            if state.autoBlock and not blockHeld then
                if sendBlockPress() then
                    blockHeld = true
                end
            end

            if state.autoPunch then
                sendLeftClick()
            end
        end)
    end
end)
--====== 结束 ======
