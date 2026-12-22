-- ============================================================================
-- MODULE: core/02_config_defaults.lua
-- Конфигурация по умолчанию (defaultConfig).
-- ============================================================================
(function()
-- ============================================================================
-- DEFAULT CONFIG
-- ============================================================================
local function defaultConfig()
    return {
        Language = "RU",
        Theme = "Violet",
        ToggleKey = Enum.KeyCode.RightShift,
        Notifications = true,
        Sounds = true,
        Indicator = true,
        Sky = {
            Enabled = false,
            Selected = "15983996673",
        },
        Fog = {
            Enabled = false,
            Preset = "192296030",
            Color = Color3.fromRGB(178, 205, 235),
            Density = 0.28,
        },
        FullBright = {
            Enabled = false,
        },
        ESP = {
            Enabled = false,
            MaxDistance = 1000,
            Police = true,
            Criminals = true,
            Peaceful = true,
            Box = true,
            Fill = true,
            Health = true,
            Names = true,
            Distance = true,
            Role = true,
            Glow = true,
            Tracer = true,
            BulletTrace = true,
            Color = Color3.fromRGB(235, 240, 250),
            PoliceColor = Color3.fromRGB(70, 150, 255),
            CriminalColor = Color3.fromRGB(255, 75, 85),
            Cash = true,
            Resources = true,
            ResourceColor = Color3.fromRGB(255, 200, 70),
            TungSkin = false,
            WireframeChams = false,
            WeaponChamsColor = Color3.fromRGB(74, 204, 255),
            WeaponChamsRGB = true,
            WeaponChamsRGBSpeed = 0.45,
        },
        Aim = {
            Enabled = false,
            Silent = false,
            VisibleCheck = true,
            Part = "Head",
            Priority = "Crosshair",
            Prediction = false,
            PredictionTime = 100,
            ShowFov = true,
            ShowMeters = true,
            Police = true,
            Criminals = true,
            Peaceful = false,
            NoKnockout = true,
            HighlightTarget = true,
            Fov = 180,
            Smoothness = 70,
            MaxDistance = 500,
            TargetColor = Color3.fromRGB(255, 215, 90),
            Crosshair = true,
            CrosshairStyle = "Classic",
            CrosshairColor = Color3.fromRGB(255, 255, 255),
        },
        Rage = {
            Spin = false,
            SpinSpeed = 720,
            AntiAim = false,
            NoSpread = false,
            NoRecoil = false,
            AutoFire = false,
            AutoFireKey = Enum.KeyCode.H,
            AutoFireDelay = 100,
            RapidFire = false,
            RapidFireDelay = 35,
            Trigger = false,
            TriggerDelay = 60,
            TriggerRadius = 28,
            Speed = false,
            SpeedValue = 50,
            AutoArrest = false,
            AutoArrestRadius = 24,
            AutoLoot = false,
            AutoLootRadius = 24,
            CarFly = false,
            CarFlySpeed = 120,
            CarFlyKey = Enum.KeyCode.G,
        },
        Camera = {
            Freecam = false,
            FreecamSpeed = 60,
            FreecamKey = Enum.KeyCode.F,
            Aspect43 = false,
            FovEnabled = false,
            FovValue = 70,
        },
        Hit = {
            Sound = true,
            Effect = true,
        },
        Alerts = {
            Police = true,
            Criminals = true,
            Distance = 150,
        },
    }
end
Config = defaultConfig()


end)();
