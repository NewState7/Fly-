-- LocalScript trong ScreenGui "FlyControlPanel"
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- Trạng thái bay
local flying = false
local speed = 80
local accel = 1.5
local minSpeed, maxSpeed = 20, 200

local character, hrp, humanoid
local bv, bg

--============================
-- Tạo GUI
--============================
local screenGui = script.Parent

-- Panel nền
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 220, 0, 140)
panel.Position = UDim2.new(0.05, 0, 0.7, 0)
panel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
panel.BorderSizePixel = 0
panel.Parent = screenGui

-- Tiêu đề
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "Fly Control Panel"
title.Font = Enum.Font.SourceSansBold
title.TextSize = 20
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Parent = panel

-- Nút bật/tắt fly
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0.9, 0, 0, 40)
toggleBtn.Position = UDim2.new(0.05, 0, 0.25, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 255)
toggleBtn.Text = "Fly OFF"
toggleBtn.TextScaled = true
toggleBtn.Font = Enum.Font.SourceSansBold
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Parent = panel

-- Nhãn tốc độ
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0.9, 0, 0, 20)
speedLabel.Position = UDim2.new(0.05, 0, 0.55, 0)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Speed: " .. speed
speedLabel.Font = Enum.Font.SourceSans
speedLabel.TextSize = 18
speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
speedLabel.Parent = panel

-- Thanh trượt tốc độ
local sliderBg = Instance.new("Frame")
sliderBg.Size = UDim2.new(0.9, 0, 0, 10)
sliderBg.Position = UDim2.new(0.05, 0, 0.7, 0)
sliderBg.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
sliderBg.BorderSizePixel = 0
sliderBg.Parent = panel

local sliderBtn = Instance.new("Frame")
sliderBtn.Size = UDim2.new(0, 10, 0, 20)
sliderBtn.Position = UDim2.new((speed - minSpeed) / (maxSpeed - minSpeed), -5, -0.5, 0)
sliderBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderBtn.Parent = sliderBg

--============================
-- Xử lý nhân vật
--============================
local function setupCharacter(char)
	character = char
	humanoid = character:WaitForChild("Humanoid")
	hrp = character:WaitForChild("HumanoidRootPart")
end

if player.Character then setupCharacter(player.Character) end
player.CharacterAdded:Connect(setupCharacter)

local function enableFly()
	if not hrp or flying then return end
	flying = true

	bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	bv.Velocity = Vector3.new(0, 0, 0)
	bv.Parent = hrp

	bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	bg.CFrame = hrp.CFrame
	bg.Parent = hrp

	if humanoid then humanoid.PlatformStand = false end

	toggleBtn.Text = "Fly ON"
	toggleBtn.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
end

local function disableFly()
	flying = false
	if bv then bv:Destroy() end
	if bg then bg:Destroy() end
	toggleBtn.Text = "Fly OFF"
	toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 255)
end

--============================
-- Điều khiển GUI
--============================
toggleBtn.MouseButton1Click:Connect(function()
	if flying then disableFly() else enableFly() end
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F then
		if flying then disableFly() else enableFly() end
	end
end)

-- Kéo slider chỉnh tốc độ
local dragging = false

sliderBg.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local mouseX = math.clamp(input.Position.X - sliderBg.AbsolutePosition.X, 0, sliderBg.AbsoluteSize.X)
		local percent = mouseX / sliderBg.AbsoluteSize.X
		speed = math.floor(minSpeed + percent * (maxSpeed - minSpeed))
		speedLabel.Text = "Speed: " .. speed
		sliderBtn.Position = UDim2.new(percent, -5, -0.5, 0)
	end
end)

--============================
-- Bay mượt
--============================
RunService.RenderStepped:Connect(function(dt)
	if not flying or not hrp then return end
	local cam = workspace.CurrentCamera
	local move = Vector3.new(0,0,0)

	if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end

	local y = 0
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then y = y + 1 end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then y = y - 1 end

	local horizontal = Vector3.new(move.X, 0, move.Z)
	local hv = Vector3.new(0,0,0)
	if horizontal.Magnitude > 0 then
		hv = horizontal.Unit * speed
	end
	local targetVel = Vector3.new(hv.X, y * speed, hv.Z)

	if bv then
		bv.Velocity = bv.Velocity:Lerp(targetVel, math.clamp(accel * dt, 0, 1))
	end

	if bg then
		local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
		if look.Magnitude > 0 then
			bg.CFrame = CFrame.new(hrp.Position, hrp.Position + look)
		end
	end
end)

player.CharacterRemoving:Connect(function()
	disableFly()
	character, hrp, humanoid = nil, nil, nil
end)
