local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local plr = Players.LocalPlayer
local char = plr.Character or plr.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")

local remotes = ReplicatedStorage:WaitForChild("remotes")
local onHit = remotes:WaitForChild("onHit")
local swing = remotes:WaitForChild("swing")
local block = remotes:WaitForChild("block")

local auraEnabled = true
local auraRadius = math.huge
local auraDelay = 0
local autoBlock = true
local walkSpeed = 21

local gui = Instance.new("ScreenGui")
gui.Name = "KillauraGUI"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 320)
frame.Position = UDim2.new(0.02, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(30, 130, 255)
title.Text = "KILL AURA"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = frame

local function createToggle(name, y, default, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.9, 0, 0, 35)
	btn.Position = UDim2.new(0.05, 0, 0, y)
	btn.BackgroundColor3 = default and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
	btn.Text = name .. (default and " [ON]" or " [OFF]")
	btn.TextColor3 = Color3.new(1,1,1)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 16
	btn.Parent = frame
	
	btn.MouseButton1Click:Connect(function()
		default = not default
		btn.BackgroundColor3 = default and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
		btn.Text = name .. (default and " [ON]" or " [OFF]")
		callback(default)
	end)
	return btn
end

local function createSlider(name, y, min, max, default, callback)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.9, 0, 0, 30)
	label.Position = UDim2.new(0.05, 0, 0, y)
	label.BackgroundTransparency = 1
	label.Text = name .. ": " .. default
	label.TextColor3 = Color3.new(1,1,1)
	label.Font = Enum.Font.Gotham
	label.TextSize = 15
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = frame
	
	local slider = Instance.new("TextButton")
	slider.Size = UDim2.new(0.9, 0, 0, 15)
	slider.Position = UDim2.new(0.05, 0, 0, y + 25)
	slider.BackgroundColor3 = Color3.fromRGB(255,255,255)
	slider.Text = ""
	slider.Parent = frame
	
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((default - min)/(max - min), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(30, 130, 255)
	fill.BorderSizePixel = 0
	fill.Parent = slider
	
	local dragging = false
	slider.MouseButton1Down:Connect(function()
		dragging = true
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local mouse = plr:GetMouse()
			local rel = math.clamp((mouse.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
			local value = math.floor(min + (max - min) * rel)
			fill.Size = UDim2.new(rel, 0, 1, 0)
			label.Text = name .. ": " .. value
			callback(value)
		end
	end)
end

createToggle("Kill Aura", 55, true, function(v) auraEnabled = v end)
createToggle("Auto Block", 100, true, function(v) autoBlock = v end)

createSlider("Radius", 145, 50, 9999, 1000, function(v) auraRadius = v == 9999 and math.huge or v end)
createSlider("Attack Delay (ms)", 205, 0, 200, 0, function(v) auraDelay = v / 1000 end)
createSlider("WalkSpeed", 265, 16, 100, 21, function(v) walkSpeed = v end)

local function getNearby()
	local list = {}
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return list end
	for _, p in pairs(Players:GetPlayers()) do
		if p ~= plr and p.Character then
			local hrp = p.Character:FindFirstChild("HumanoidRootPart")
			local h = p.Character:FindFirstChild("Humanoid")
			if hrp and h and h.Health > 0 then
				local dist = (root.Position - hrp.Position).Magnitude
				if dist <= (auraRadius == math.huge and 999999 or auraRadius) then
					table.insert(list, p.Character)
				end
			end
		end
	end
	return list
end

task.spawn(function()
	while task.wait(0.1) do
		if autoBlock then
			block:FireServer(true)
		end
		if char:FindFirstChild("SpeedValue") then
			char.SpeedValue.Value = walkSpeed
		end
	end
end)

RunService.Heartbeat:Connect(function()
	if hum then hum.WalkSpeed = walkSpeed end
end)

task.spawn(function()
	while true do
		task.wait(auraDelay)
		if auraEnabled and char.Parent then
			local targets = getNearby()
			if #targets > 0 then
				swing:FireServer()
				for _, enemy in pairs(targets) do
					local eh = enemy:FindFirstChild("Humanoid")
					if eh then
						onHit:FireServer(eh, 9999999999, {}, 0)
					end
				end
			end
		end
	end
end)