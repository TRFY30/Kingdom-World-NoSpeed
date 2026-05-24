local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
if not player then
	print("❌ خطأ: لم يتم العثور على اللاعب")
	return
end

local throttle = 0
local speed = 0
local maxSpeed = 400
local acceleration = 8
local friction = 0.92

local steering = 0
local maxSteeringAngle = 45
local steeringSpeed = 0.1

local scriptEnabled = true
local inCar = false

print("✅ تم تشغيل السكريبت بنجاح!")

--------------------------------------------------
-- جلب السيارة
--------------------------------------------------
local function getCar()
	local char = player.Character
	if not char then 
		return nil, nil
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or not hum.SeatPart then 
		if inCar then
			inCar = false
			print("❌ خرجت من السيارة")
		end
		return nil, nil
	end

	local seat = hum.SeatPart
	if not seat then
		return nil, nil
	end

	local car = seat:FindFirstAncestorOfClass("Model")
	
	if car and not inCar then
		inCar = true
		print("✅ دخلت السيارة - استخدم W/A/S/D للتحكم")
	end

	return car, seat
end

--------------------------------------------------
-- دواسات (W = بنزين / S = فرامل) + التوجيه (A = يسار / D = يمين)
--------------------------------------------------
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if not scriptEnabled then return end

	if input.KeyCode == Enum.KeyCode.W then
		throttle = 1
	elseif input.KeyCode == Enum.KeyCode.S then
		throttle = -1
	elseif input.KeyCode == Enum.KeyCode.A then
		steering = -1
	elseif input.KeyCode == Enum.KeyCode.D then
		steering = 1
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.S then
		throttle = 0
	elseif input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.D then
		steering = 0
	end
end)

--------------------------------------------------
-- تشغيل السيارة مع المشي الطبيعي والدوران السلس
--------------------------------------------------
RunService.RenderStepped:Connect(function()
	if not scriptEnabled then return end

	local car, seat = getCar()
	if not car or not seat then 
		return 
	end

	pcall(function()
		if not car.PrimaryPart then
			car.PrimaryPart = seat
		end

		local root = car.PrimaryPart
		if not root then return end

		-- تسارع تدريجي طبيعي (واقعي)
		if throttle ~= 0 then
			speed = math.clamp(speed + acceleration * throttle, -maxSpeed * 0.5, maxSpeed)
		else
			-- احتكاك طبيعي (المشي السلس)
			speed = speed * friction
		end

		-- الدوران السلس والطبيعي
		if steering ~= 0 then
			local rotationAmount = math.rad(steering * maxSteeringAngle * steeringSpeed)
			root.CFrame = root.CFrame * CFrame.Angles(0, rotationAmount, 0)
		end

		-- تطبيق السرعة والاتجاه
		local direction = root.CFrame.LookVector
		local velocity = direction * speed
		
		seat.AssemblyLinearVelocity = velocity
	end)
end)

print("✅ دخل السيارة والبدء بالتحكم!")
print("🎮 التحكم: W = للأمام | S = للخلف | A = يسار | D = يمين")

--[[
========================================
ميزات السكريبت:
========================================
✅ المشي الطبيعي والسلس
✅ الدوران الطبيعي للسيارة
✅ تسارع تدريجي واقعي
✅ احتكاك طبيعي عند التوقف
✅ بسيط وفعال

التحكم:
- W = تسارع للأمام
- S = تسارع للخلف / فرامل
- A = دوران يسار
- D = دوران يمين
========================================
--]]