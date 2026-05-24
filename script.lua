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

local scriptEnabled = true

--------------------------------------------------
-- محاولة تحميل OrionLib
--------------------------------------------------
local OrionLib
local success = pcall(function()
	OrionLib = loadstring(game:HttpGet('https://raw.githubusercontent.com/shlexware/Orion/main/source'))()
end)

if not success or not OrionLib then
	warn("⚠️ فشل تحميل OrionLib - سيتم تشغيل السكريبت بدون واجهة")
	OrionLib = nil
end

--------------------------------------------------
-- إنشاء القائمة إذا نجح التحميل
--------------------------------------------------
local Window, MainTab, ControlTab, AboutTab, SpeedLabel

if OrionLib then
	Window = OrionLib:MakeWindow({
		Name = "🚗 Kingdom World - Car Controller",
		HidePremium = false,
		SaveConfig = true,
		ConfigFolder = "OrionScript"
	})

	--------------------------------------------------
	-- التبويب الرئيسي
	--------------------------------------------------
	MainTab = Window:MakeTab({
		Name = "⚙️ التحكم",
		Icon = "rbxassetid://4483345998",
		PremiumOnly = false
	})

	--------------------------------------------------
	-- أقسام الإعدادات
	--------------------------------------------------
	MainTab:AddLabel("🎮 إعدادات السيارة")

	MainTab:AddSlider({
		Name = "السرعة القصوى",
		Min = 100,
		Max = 800,
		Default = 400,
		Color = Color3.fromRGB(255, 0, 0),
		Increment = 10,
		ValueChanged = function(Value)
			maxSpeed = Value
		end
	})

	MainTab:AddSlider({
		Name = "التسارع",
		Min = 1,
		Max = 20,
		Default = 8,
		Color = Color3.fromRGB(0, 255, 0),
		Increment = 0.5,
		ValueChanged = function(Value)
			acceleration = Value
		end
	})

	MainTab:AddSlider({
		Name = "الاحتكاك (السحب)",
		Min = 0.80,
		Max = 0.99,
		Default = 0.92,
		Color = Color3.fromRGB(0, 0, 255),
		Increment = 0.01,
		ValueChanged = function(Value)
			friction = Value
		end
	})

	MainTab:AddSlider({
		Name = "زاوية الدوران",
		Min = 10,
		Max = 90,
		Default = 45,
		Color = Color3.fromRGB(255, 165, 0),
		Increment = 5,
		ValueChanged = function(Value)
			maxSteeringAngle = Value
		end
	})

	MainTab:AddSlider({
		Name = "سرعة الدوران",
		Min = 0.05,
		Max = 0.5,
		Default = 0.1,
		Color = Color3.fromRGB(255, 0, 255),
		Increment = 0.05,
		ValueChanged = function(Value)
			steeringSpeed = Value
		end
	})

	--------------------------------------------------
	-- قسم التفعيل/التعطيل
	--------------------------------------------------
	MainTab:AddLabel("✋ التحكم بالسكريبت")

	MainTab:AddToggle({
		Name = "تفعيل السكريبت",
		Default = true,
		Color = Color3.fromRGB(0, 255, 0),
		Flag = "ScriptEnabled",
		Callback = function(Value)
			scriptEnabled = Value
		end
	})

	--------------------------------------------------
	-- قسم المعلومات
	--------------------------------------------------
	MainTab:AddLabel("📊 معلومات السيارة")

	SpeedLabel = MainTab:AddLabel("السرعة الحالية: 0 km/h")

	--------------------------------------------------
	-- التبويب الثاني - التحكم
	--------------------------------------------------
	ControlTab = Window:MakeTab({
		Name = "⌨️ التحكم",
		Icon = "rbxassetid://4483345998",
		PremiumOnly = false
	})

	ControlTab:AddLabel("🎮 التحكم بلوحة المفاتيح")
	ControlTab:AddParagraph("W", "تسارع للأمام")
	ControlTab:AddParagraph("S", "تسارع للخلف / فرامل")
	ControlTab:AddParagraph("A", "دوران يسار")
	ControlTab:AddParagraph("D", "دوران يمين")

	ControlTab:AddLabel("💡 نصائح")
	ControlTab:AddParagraph("جودة التحكم", "استخدم الإعدادات أعلاه لتخصيص السيارة حسب رغبتك")

	--------------------------------------------------
	-- التبويب الثالث - حول
	--------------------------------------------------
	AboutTab = Window:MakeTab({
		Name = "ℹ️ حول",
		Icon = "rbxassetid://4483345998",
		PremiumOnly = false
	})

	AboutTab:AddParagraph("Kingdom World Car Controller", "v2.0")
	AboutTab:AddParagraph("المطور", "TRFY30")
	AboutTab:AddParagraph("المميزات", "🚗 مشي طبيعي سلس\n🔄 دوران واقعي\n⚡ تسارع تدريجي\n🎚️ إعدادات قابلة للتخصيص")

	OrionLib:Init()
	print("✅ تم تحميل OrionLib بنجاح!")
end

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

	-- تحديث سرعة العرض (إذا كانت القائمة موجودة)
	if SpeedLabel then
		SpeedLabel:Set("السرعة الحالية: " .. math.floor(speed) .. " km/h")
	end
end)

print("✅ تم تشغيل Kingdom World Car Controller!")
print("استخدم W/A/S/D للتحكم بالسيارة")

--[[
========================================
ميزات السكريبت:
========================================
✅ واجهة OrionLib احترافية (اختيارية)
✅ المشي الطبيعي والسلس
✅ الدوران الطبيعي للسيارة
✅ إعدادات قابلة للتخصيص بالكامل
✅ حفظ الإعدادات تلقائياً
✅ عرض السرعة الحالية
✅ تفعيل/تعطيل السكريبت
✅ يعمل حتى بدون OrionLib

التحكم:
- W = تسارع للأمام
- S = تسارع للخلف / فرامل
- A = دوران يسار
- D = دوران يمين
========================================
--]]