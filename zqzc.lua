--====== 最强战场 全远程抓取探针 v3 ======
-- 只记录，不拦功能、不改参数
local MAX_ROWS, MAX_STR, MAX_DEPTH, MAX_PER_REMOTE = 130, 170, 3, 10

local UIS = game:GetService("UserInputService")
local core = (gethui and gethui()) or game:GetService("CoreGui")

pcall(function()
    for _, v in ipairs(core:GetChildren()) do
        if v.Name == "WX_ZQZC_Probe" then v:Destroy() end
    end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "WX_ZQZC_Probe"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = core

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(314, 296)
main.Position = UDim2.fromOffset(10, 86)
main.BackgroundColor3 = Color3.fromRGB(9, 12, 9)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(48, 230, 130)
stroke.Thickness = 1.5
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -112, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(16, 26, 18)
title.BorderSizePixel = 0
title.Active = true
title.Font = Enum.Font.SourceSansSemibold
title.TextSize = 14
title.TextColor3 = Color3.fromRGB(80, 255, 150)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = " ZQZC 全远程抓取  0"
title.Parent = main

local listFrame = Instance.new("ScrollingFrame")
listFrame.Size = UDim2.new(1, -8, 1, -36)
listFrame.Position = UDim2.fromOffset(4, 32)
listFrame.BackgroundTransparency = 1
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 3
listFrame.CanvasSize = UDim2.new()
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 3)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = listFrame

local seq, total = 0, 0
local entries, keyMap = {}, {}
local remoteCount, remoteLatest = {}, {}

local function clearAll()
    for _, e in ipairs(entries) do
        pcall(function() e.lbl:Destroy() end)
    end
    entries, keyMap = {}, {}
    remoteCount, remoteLatest = {}, {}
    seq, total = 0, 0
    title.Text = " ZQZC 全远程抓取  0"
end

local function addRow(text, color)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -6, 0, 0)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 11
    lbl.TextColor3 = color
    lbl.TextWrapped = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.LayoutOrder = -seq
    lbl.Text = text
    lbl.Parent = listFrame
    return lbl
end

local function mkBtn(text, x, w, cb)
    local b = Instance.new("TextButton")
    b.AnchorPoint = Vector2.new(1, 0)
    b.Size = UDim2.new(0, w, 0, 30)
    b.Position = UDim2.new(1, -x, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(20, 32, 24)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.SourceSans
    b.TextSize = 13
    b.TextColor3 = Color3.fromRGB(120, 255, 180)
    b.Text = text
    b.Parent = main
    b.MouseButton1Click:Connect(cb)
    return b
end

local collapsed = false
mkBtn("－", 0, 26, function()
    collapsed = not collapsed
    listFrame.Visible = not collapsed
    main.Size = collapsed and UDim2.fromOffset(314, 30) or UDim2.fromOffset(314, 296)
end)
mkBtn("复制", 28, 40, function()
    local out = {}
    for _, e in ipairs(entries) do
        out[#out + 1] = string.format("[%s] %s x%d (%s)", e.method, e.name, e.count, e.args)
    end
    local text = table.concat(out, "\n")
    local ok = pcall(function() setclipboard(text) end)
    title.Text = ok and (" 已复制 " .. #entries .. " 条") or " setclipboard 不可用"
    task.delay(1.2, function()
        if title.Parent then title.Text = " ZQZC 全远程抓取  " .. total end
    end)
end)
mkBtn("清空", 70, 40, clearAll)

-- 拖动标题栏
do
    local dragging, dragStart, startPos
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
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

-- 参数格式化
local function fmt(v, d, seen)
    local t = type(v)
    if t == "string" then
        local s = v:gsub("\n", "\\n")
        if #s > MAX_STR then s = s:sub(1, MAX_STR) .. "..." end
        return '"' .. s .. '"'
    elseif t == "number" or t == "boolean" or t == "nil" then
        return tostring(v)
    elseif t == "Instance" then
        local ok, s = pcall(function() return v.ClassName .. ":" .. v.Name end)
        return "<" .. (ok and s or "Instance") .. ">"
    elseif t == "table" then
        if d >= MAX_DEPTH then return "{...}" end
        if seen[v] then return "{cycle}" end
        seen[v] = true
        local out, n = {}, 0
        for k, val in pairs(v) do
            n = n + 1
            if n > 16 then out[#out + 1] = "..."; break end
            out[#out + 1] = tostring(k) .. "=" .. fmt(val, d + 1, seen)
        end
        seen[v] = nil
        return "{" .. table.concat(out, ", ") .. "}"
    elseif t == "Vector3" or t == "Vector2" or t == "CFrame" or t == "UDim2" or t == "Color3" then
        local ok, s = pcall(tostring, v)
        return ok and s or t
    else
        local ok, s = pcall(tostring, v)
        return ok and s or ("<" .. t .. ">")
    end
end

local function onCall(obj, method, argsPack)
    local ok, full = pcall(function()
        local parts, cur = {}, obj
        local guard = 0
        while cur and cur ~= game and guard < 12 do
            parts[#parts + 1] = tostring(cur.Name)
            cur = cur.Parent
            guard = guard + 1
        end
        if #parts == 0 then return "<remote>" end
        local rev = {}
        for i = #parts, 1, -1 do rev[#rev + 1] = parts[i] end
        return table.concat(rev, ".")
    end)
    if not ok then full = "<destroyed>" end

    local n = argsPack.n
    local parts = {}
    for i = 1, n do
        parts[i] = fmt(argsPack[i], 0, {})
    end
    local argText = n > 0 and table.concat(parts, ", ") or "无参数"

    local now = os.clock()
    total = total + 1
    title.Text = " ZQZC 全远程抓取  " .. total

    local key = method .. "|" .. full .. "|" .. argText
    local e = keyMap[key]
    if e and (now - e.last) < 0.4 then
        e.count = e.count + 1
        e.last = now
        if e.lbl and e.lbl.Parent then
            e.lbl.Text = string.format("[%s] %s\n x%d (%s)", e.method, e.name, e.count, e.args)
        end
        return
    end

    local cnt = remoteCount[full] or 0
    if cnt >= MAX_PER_REMOTE and remoteLatest[full] then
        local le = remoteLatest[full]
        le.args = argText
        le.count = le.count + 1
        le.last = now
        if le.lbl and le.lbl.Parent then
            le.lbl.Text = string.format("[%s] %s\n x%d (%s)", le.method, le.name, le.count, le.args)
        end
        return
    end

    seq = seq + 1
    local color = (method == "InvokeServer") and Color3.fromRGB(255, 205, 90) or Color3.fromRGB(95, 255, 165)
    local lbl = addRow("", color)
    lbl.Text = string.format("[%s] %s\n (%s)", method, full, argText)
    e = { key = key, method = method, name = full, args = argText, count = 1, last = now, lbl = lbl }
    keyMap[key] = e
    entries[#entries + 1] = e
    remoteCount[full] = cnt + 1
    remoteLatest[full] = e

    if #entries > MAX_ROWS then
        local old = table.remove(entries, 1)
        if old.key and keyMap[old.key] == old then keyMap[old.key] = nil end
        pcall(function() old.lbl:Destroy() end)
    end
end

-- 安装全局 __namecall 挂钩（记得 pcall 包住，绝不 yield）
local hooked = false
if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
    local oldNamecall
    local busy = false
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local m = getnamecallmethod()
        if not busy and (m == "FireServer" or m == "InvokeServer") then
            busy = true
            local args = table.pack(...)
            pcall(onCall, self, m, args)
            busy = false
        end
        return oldNamecall(self, ...)
    end)
    hooked = true
end

if not hooked then
    local err = Instance.new("TextLabel")
    err.Size = UDim2.new(1, -12, 0, 44)
    err.Position = UDim2.fromOffset(6, 38)
    err.BackgroundTransparency = 1
    err.TextColor3 = Color3.fromRGB(255, 90, 90)
    err.Font = Enum.Font.SourceSans
    err.TextSize = 14
    err.TextWrapped = true
    err.Text = "hookmetamethod 不可用，Delta 环境不对。"
    err.Parent = main
end
--====== 结束 ======
