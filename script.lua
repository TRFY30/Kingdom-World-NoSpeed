local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local throttle = 0
local speed = 0
local maxSpeed = 400
local acceleration = 8
local friction = 0.92

local steering = 0
local maxSteeringAngle = 45
local steeringSpeed = 0.1

--------------------------------------------------
-- جلب السيارة
--------------------------------------------------
local function getCar()
	local char = player.Character
	if not char then return end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or not hum.SeatPart then return end

	local seat = hum.SeatPart
	local car = seat:FindFirstAncestorOfClass("Model")
	return car, seat
end

--------------------------------------------------
-- دواسات (W = بنزين / S = فرامل) + التوجيه (A = يسار / D = يمين)
--------------------------------------------------
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end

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
	local car, seat = getCar()
	if not car or not seat then return end

	if not car.PrimaryPart then
		car.PrimaryPart = seat
	end

	local root = car.PrimaryPart

	-- تسارع تدريجي طبيعي (واقعي)
	if throttle ~= 0 then
		speed = math.clamp(speed + acceleration * throttle, -maxSpeed * 0.5, maxSpeed)
	else
		-- احتكاك طبيعي (المشي السلس)
		speed = speed * friction
	end

	-- الدوران السلس والطبيعي
	local currentSteeringAngle = steering * maxSteeringAngle
	
	-- حساب الاتجاه الجديد مع الدوران
	local newCFrame = root.CFrame * CFrame.Angles(0, math.rad(currentSteeringAngle * steeringSpeed), 0)
	
	-- تطبيق الحركة الطبيعية
	local direction = root.CFrame.LookVector
	if steering ~= 0 then
		direction = newCFrame.LookVector
		root.CFrame = newCFrame
	end

	-- تطبيق السرعة والاتجاه
	seat.AssemblyLinearVelocity = direction * speed

end)

--[[
========================================
ميزات السكريبت:
========================================
✅ المشي الطبيعي والسلس - لا يتوقف فوراً
✅ الدوران الطبيعي للسيارة (A و D للتحكم)
✅ التسارع التدريجي الواقعي
✅ الاحتكاك الطبيعي عند رفع القدم
✅ السرعة العكسية (S للخلف)
✅ تحكم سلس وطبيعي

التحكم:
- W = تسارع للأمام
- S = تسارع للخلف / فرامل
- A = دوران يسار
- D = دوران يمين
========================================
--]]