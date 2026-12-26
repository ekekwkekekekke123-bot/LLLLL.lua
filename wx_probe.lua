--==== wx 加载探针：判断 语法 / 编译 / 运行 哪一步失败 ====
local URL = "https://raw.githubusercontent.com/ekekwkekekekke123-bot/LLLLL.lua/main/wx?v=" .. os.time()

-- 把探针结果挂到最上层（CoreGui），保证盖住任何启动动画
local host = nil
pcall(function() if gethui then host = gethui() end end)
if not host then pcall(function() host = game:GetService("CoreGui") end) end
if not host then host = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui", 5) end

local sg = Instance.new("ScreenGui")
sg.Name = "WXProbe"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.DisplayOrder = 100000
pcall(function() sg.Parent = host end)

local box = Instance.new("Frame")
box.Size = UDim2.new(1, 0, 0, 360)
box.Position = UDim2.fromOffset(0, 0)
box.BackgroundColor3 = Color3.new(0, 0, 0)
box.BackgroundTransparency = 0.08
box.BorderSizePixel = 0
box.Parent = sg

local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(1, -16, 1, -16)
lbl.Position = UDim2.fromOffset(8, 8)
lbl.BackgroundTransparency = 1
lbl.TextColor3 = Color3.fromRGB(140, 255, 160)
lbl.Font = Enum.Font.Code
lbl.TextSize = 12
lbl.TextWrapped = true
lbl.TextXAlignment = Enum.TextXAlignment.Left
lbl.TextYAlignment = Enum.TextYAlignment.Top
lbl.Text = ""
lbl.Parent = box

local lines = {}
local function log(s)
	lines[#lines + 1] = tostring(s)
	if #lines > 40 then table.remove(lines, 1) end
	lbl.Text = table.concat(lines, "\n")
end

-- 1) 环境信息
log("== WX LOAD PROBE ==")
log("executor: " .. tostring((identifyexecutor and identifyexecutor()) or "?"))
log("loadstring=" .. tostring(loadstring ~= nil) .. "  task=" .. tostring(task ~= nil) .. "  getgenv=" .. tostring(getgenv ~= nil) .. "  gethui=" .. tostring(gethui ~= nil))

-- 2) 下载
log("fetching wx ...")
local grabbed, src = pcall(function() return game:HttpGet(URL) end)
log("HttpGet pcall=" .. tostring(grabbed) .. "  type=" .. type(src) .. "  len=" .. tostring(type(src) == "string" and #src or "-"))
if not grabbed or type(src) ~= "string" then
	log("== FETCH FAIL ==  " .. tostring(src))
	return
end
if #src < 100 or string.find(src, "404: Not Found", 1, true) then
	log("== BAD CONTENT == len=" .. #src)
	return
end

-- 3) 编译
local fn, cerr = loadstring(src)
if not fn then
	log("== COMPILE FAIL (语法/编译问题) ==")
	log(tostring(cerr))
	return
end
log("== COMPILE OK ==")

-- 4) 运行
log("running wx (xpcall) ...")
local rok, rerr = xpcall(fn, function(e)
	local tb = ""
	pcall(function() tb = debug.traceback("", 2) end)
	return tostring(e) .. "\n" .. tb
end)
if not rok then
	log("== RUNTIME FAIL (运行问题) ==")
	log(tostring(rerr))
else
	log("== RUN OK (no error) ==")
end
