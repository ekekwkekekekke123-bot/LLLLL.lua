-- 轨道面板 探针：加载 panel_orbit_v1/orbit_console_panel.lua，出错直接把错误画在屏幕上
local URL="https://raw.githubusercontent.com/ekekwkekekekke123-bot/LLLLL.lua/main/panel_orbit_v1/orbit_console_panel.lua"
local pg=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")

local function show(msg)
	local old=pg:FindFirstChild("OrbitProbe")
	if old then old:Destroy() end
	local g=Instance.new("ScreenGui")
	g.Name="OrbitProbe" g.IgnoreGuiInset=true g.DisplayOrder=100000 g.ResetOnSpawn=false
	local f=Instance.new("Frame")
	f.AnchorPoint=Vector2.new(0.5,0.5) f.Position=UDim2.new(0.5,0,0.5,0)
	f.Size=UDim2.new(0.92,0,0.5,0)
	f.BackgroundColor3=Color3.fromRGB(0,0,0) f.BackgroundTransparency=0.1
	f.Parent=g
	local t=Instance.new("TextLabel")
	t.Size=UDim2.new(1,-16,1,-16) t.Position=UDim2.fromOffset(8,8)
	t.BackgroundTransparency=1 t.Text=msg
	t.TextColor3=Color3.fromRGB(255,90,90) t.TextWrapped=true t.TextSize=12
	t.Font=Enum.Font.Code
	t.TextXAlignment=Enum.TextXAlignment.Left t.TextYAlignment=Enum.TextYAlignment.Top
	t.Parent=f
	local ok,gp=pcall(function() g.Parent=pg end)
	if not ok then g.Parent=pg end
end

local src
do
	local ok,res=pcall(function() return game:HttpGet(URL.."?v="..tostring(os.time())) end)
	if not ok then show("HttpGet 失败："..tostring(res)) return end
	src=res
end
local fn,cerr=loadstring(src)
if not fn then show("编译失败："..tostring(cerr)) return end
local ok,res=xpcall(fn,function(e) return tostring(e).."\n"..debug.traceback("",2) end)
if not ok then show("运行出错：\n"..tostring(res)) end
