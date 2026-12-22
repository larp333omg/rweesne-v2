--[[
    RWEESNE v2 — собранный однофайловый бандл.

    ЭТОТ ФАЙЛ СГЕНЕРИРОВАН АВТОМАТИЧЕСКИ.
    Редактируйте исходники в src/ и пересобирайте: python build.py

    Порядок модулей:
--   core/00_prelude.lua
--   core/01_state.lua
--   core/02_config_defaults.lua
--   core/03_themes.lua
--   core/04_locale.lua
--   core/05_utils.lua
--   core/06_storage.lua
--   features/07_esp.lua
--   features/08_markers.lua
--   features/08_cash_esp.lua
--   features/09_aim.lua
--   features/10_combat.lua
--   features/11_freecam.lua
--   features/12_aspect43.lua
--   features/12_camera_fov.lua
--   features/13_hit_feedback.lua
--   features/14_skin.lua
--   features/15_weapon_chams.lua
--   features/16_car_fly.lua
--   features/17_interactions.lua
--   features/18_alerts.lua
--   ui/19_framework.lua
--   world/20_custom_sky.lua
--   world/21_custom_fog.lua
--   world/22_fullbright.lua
--   ui/22_sounds_notifications.lua
--   ui/23_menu_shell.lua
--   ui/24_menu_build.lua
--   ui/24_menu_snow.lua
--   ui/25_controls.lua
--   ui/26_pages.lua
--   app/27_input.lua
--   app/28_unload.lua
--   app/29_runtime.lua
--   app/30_bootstrap.lua
]]

-- ============================================================================
-- MODULE: core/00_prelude.lua
-- Сервисы Roblox, LocalPlayer и PlayerGui.
-- ============================================================================
local Players, RunService, TweenService, UserInputService, CollectionService, Lighting, LocalPlayer, PlayerGui = (function()
--[[
    RWEESNE v2.0  —  clean rewrite for ROB RUSH
    Features: Player ESP, Level-3 bank Cash ESP (money icon + respawn timer), Resource ESP,
              Aimlock, Silent Aim, Auto Fire, Trigger Bot, Rapid Fire,
              No Spread, No Recoil, Spin, Anti-Aim, Speed, Auto Arrest, Auto Loot,
              Car Fly, Freecam, 4:3 aspect ratio, Alerts, Configs,
              local bank-cash respawn timer, explicit RRWeaponVisuals Chams, Custom Sky/Fog,
              press-reactive controls, spring-drag glass menu + island.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")


return Players, RunService, TweenService, UserInputService, CollectionService, Lighting, LocalPlayer, PlayerGui
end)();

-- ============================================================================
-- MODULE: core/01_state.lua
-- Общие таблицы состояния (State, Config, Themes, Locale, UIRefs, Util) и список кастомных небес.
-- ============================================================================
local State, Config, Themes, Locale, UIRefs, Util, CUSTOM_SKY_OPTIONS, CUSTOM_SKY_VALUES = (function()
local State = {
    Alive = true,
    Connections = {},
    RenderSteps = {},
    Entities = {},
    Target = nil,
    MouseDown = false,
    LastFireStamp = 0,
    RedirectUntil = 0,
    RedirectPart = nil,
    RedirectPos = nil,
    RedirectModel = nil,
    RedirectVehicle = nil,
    RayBypass = false,
}
local Config = {}
local Themes = {}
local Locale = { current = "RU" }
local UIRefs = {}
local Util = {}

-- Local-only sky presets. Each asset is resolved to a Sky instance or image/decal,
-- then copied into a single reversible Sky object under Lighting.
local CUSTOM_SKY_OPTIONS = {
    { Id = "15983996673", Name = "Sky 15983996673" },
}
local CUSTOM_SKY_VALUES = {}
for _, option in ipairs(CUSTOM_SKY_OPTIONS) do
    table.insert(CUSTOM_SKY_VALUES, option.Id)
end


return State, Config, Themes, Locale, UIRefs, Util, CUSTOM_SKY_OPTIONS, CUSTOM_SKY_VALUES
end)();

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

-- ============================================================================
-- MODULE: core/03_themes.lua
-- Палитры тем оформления (Violet, Dark, AMOLED, Glass, Midnight).
-- ============================================================================
local THEME_ORDER = (function()
-- ============================================================================
-- THEMES (classic design: Violet default, old palette + alpha/blur fields)
-- ============================================================================
local function makeTheme(bg, sidebar, element, stroke, text, sub, accent, off, bgA, sideA, elemA, blur)
    return {
        Background = Color3.fromRGB(table.unpack(bg)), Sidebar = Color3.fromRGB(table.unpack(sidebar)),
        Element = Color3.fromRGB(table.unpack(element)), Input = Color3.fromRGB(table.unpack(bg)),
        Stroke = Color3.fromRGB(table.unpack(stroke)), Text = Color3.fromRGB(table.unpack(text)),
        SubText = Color3.fromRGB(table.unpack(sub)), Accent = Color3.fromRGB(table.unpack(accent)),
        AccentText = Color3.fromRGB(250, 246, 255), Off = Color3.fromRGB(table.unpack(off)),
        Danger = Color3.fromRGB(255, 95, 105), Success = Color3.fromRGB(95, 230, 140),
        BgAlpha = bgA, SidebarAlpha = sideA, ElementAlpha = elemA, Blur = blur,
        WindowAlpha = bgA, InputAlpha = 0.35, StrokeAlpha = 0.5,
    }
end
Themes = {
    Dark = makeTheme({18, 18, 22}, {23, 23, 28}, {30, 30, 36}, {45, 45, 54}, {235, 235, 240}, {140, 140, 152}, {110, 170, 255}, {55, 55, 64}, 0, 0.3, 0, 16),
    AMOLED = makeTheme({0, 0, 0}, {6, 6, 8}, {15, 15, 18}, {36, 36, 42}, {240, 240, 245}, {130, 130, 142}, {110, 170, 255}, {42, 42, 48}, 0, 0.2, 0, 16),
    Glass = makeTheme({24, 32, 46}, {34, 44, 62}, {52, 66, 90}, {170, 195, 230}, {245, 248, 255}, {175, 190, 215}, {130, 205, 255}, {90, 106, 136}, 0.45, 0.62, 0.55, 30),
    Midnight = makeTheme({12, 15, 26}, {16, 20, 34}, {22, 27, 44}, {38, 46, 72}, {225, 232, 250}, {125, 138, 170}, {120, 140, 255}, {46, 54, 84}, 0, 0.3, 0, 16),
    Violet = makeTheme({18, 14, 26}, {23, 18, 34}, {31, 25, 45}, {52, 42, 76}, {240, 232, 250}, {150, 136, 172}, {176, 120, 255}, {58, 48, 84}, 0, 0.3, 0, 16),
}
local THEME_ORDER = {"Violet", "Dark", "AMOLED", "Glass", "Midnight"}



return THEME_ORDER
end)();

-- ============================================================================
-- MODULE: core/04_locale.lua
-- Локализация интерфейса RU/EN (STRINGS, Locale.t).
-- ============================================================================
local STRINGS = (function()
-- ============================================================================
-- LOCALIZATION (RU / EN)
-- ============================================================================
local STRINGS = {
    EN = {
        ["tab.visuals"] = "Visuals", ["tab.visuals.sub"] = "ESP, cash and valuables",
        ["tab.aim"] = "Aim", ["tab.aim.sub"] = "Aimlock, silent aim, crosshair",
        ["tab.rage"] = "Rage", ["tab.rage.sub"] = "Combat, automation, movement",
        ["tab.settings"] = "Settings", ["tab.settings.sub"] = "Interface, alerts, configs",
        ["sec.esp"] = "PLAYER ESP", ["sec.cash"] = "CASH & RESOURCES", ["sec.colors"] = "COLORS", ["sec.skin"] = "CHARACTER SKIN", ["sec.chams"] = "WEAPON CHAMS",
        ["sec.aim"] = "AIMBOT", ["sec.targets"] = "TARGET SELECTION", ["sec.hud"] = "CROSSHAIR & HUD",
        ["sec.combat"] = "COMBAT MODIFIERS", ["sec.firing"] = "FIRING", ["sec.utility"] = "AUTOMATION", ["sec.move"] = "MOVEMENT & VEHICLE",
        ["sec.camera"] = "CAMERA", ["sec.hit"] = "HIT FEEDBACK",
        ["sec.interface"] = "INTERFACE", ["sec.alerts"] = "ALERTS", ["sec.configs"] = "CONFIGS", ["sec.session"] = "SESSION",
        ["sec.fog"] = "CUSTOM FOG", ["sec.lighting"] = "LIGHTING",
        ["label.fullbright"] = "Fullbright",
        ["label.customsky"] = "Custom Sky", ["label.customskychoice"] = "Sky preset", ["label.customskyhint"] = "RMB to choose",
        ["label.esp"] = "ESP", ["label.maxesp"] = "Max ESP distance", ["label.policeesp"] = "Police ESP",
        ["label.criminals"] = "Criminal ESP", ["label.peaceful"] = "Peaceful ESP", ["label.box"] = "Box", ["label.fill"] = "Box fill",
        ["label.health"] = "Health bar", ["label.names"] = "Names", ["label.distance"] = "Distance", ["label.role"] = "Role badge",
        ["label.glow"] = "Glow", ["label.tracer"] = "Tracer", ["label.bullettrace"] = "Bullet trace",
        ["label.cash"] = "Cash ESP (Level 3 bank)",
        ["label.fogenabled"] = "Custom Fog", ["label.fogpreset"] = "Fog profile", ["label.fogcolor"] = "Fog color", ["label.fogdensity"] = "Fog density",
        ["label.resources"] = "Resource ESP", ["label.resourcecolor"] = "Resource color", ["label.tungskin"] = "Tung Tung Tung Sahur skin", ["label.wirechams"] = "Wireframe Chams", ["label.weaponchamscolor"] = "Weapon Chams color",
        ["label.weaponchamsrgb"] = "RGB Weapon Chams", ["label.weaponchamsrgbspeed"] = "RGB speed",
        ["label.color"] = "Peaceful color", ["label.policecolor"] = "Police color", ["label.criminalcolor"] = "Criminal color",
        ["label.aimlock"] = "Aimlock", ["label.silent"] = "Silent aim", ["label.visible"] = "Visible check",
        ["label.aimpart"] = "Aim part", ["label.priority"] = "Target priority", ["label.prediction"] = "Prediction",
        ["label.predtime"] = "Prediction (ms)", ["label.showfov"] = "Show FOV circle", ["label.meters"] = "Meters indicator",
        ["label.fov"] = "FOV radius", ["label.smooth"] = "Smoothness", ["label.aimdist"] = "Max distance",
        ["label.targetcolor"] = "Target color", ["label.crosshair"] = "Crosshair", ["label.crossstyle"] = "Crosshair style", ["label.crosscolor"] = "Crosshair color",
        ["label.targetpolice"] = "Target police", ["label.targetcriminals"] = "Target criminals", ["label.targetpeaceful"] = "Target peaceful",
        ["label.noknock"] = "No target knockout", ["label.aimhighlight"] = "Highlight target",
        ["label.spin"] = "Spin", ["label.spinspeed"] = "Spin speed", ["label.antiaim"] = "Anti-aim (upside down)", ["label.nospread"] = "No spread", ["label.norecoil"] = "No recoil",
        ["label.autofire"] = "Auto fire", ["label.autofirekey"] = "Auto fire key", ["label.autofiredelay"] = "Auto fire delay (ms)",
        ["label.rapidfire"] = "Rapid fire", ["label.rapiddelay"] = "Rapid fire delay (ms)",
        ["label.trigger"] = "Trigger bot", ["label.triggerdelay"] = "Trigger delay (ms)", ["label.triggerradius"] = "Trigger radius",
        ["label.speed"] = "Speed", ["label.speedvalue"] = "Speed value",
        ["label.arrest"] = "Auto arrest", ["label.arrestradius"] = "Auto arrest radius",
        ["label.loot"] = "Auto loot", ["label.lootradius"] = "Auto loot radius",
        ["label.carfly"] = "Car fly", ["label.carflyspeed"] = "Car fly speed", ["label.carflykey"] = "Car fly key",
        ["label.freecam"] = "Freecam", ["label.freecamspeed"] = "Freecam speed", ["label.freecamkey"] = "Freecam key", ["label.aspect43"] = "4:3 aspect ratio",
        ["label.fovenabled"] = "FOV changer", ["label.fovvalue"] = "Camera FOV",
        ["label.hitsound"] = "Hit sound", ["label.hiteffect"] = "Hit effect",
        ["label.language"] = "Language", ["label.theme"] = "Theme", ["label.menukey"] = "Menu key",
        ["label.indicator"] = "Indicator", ["label.notifications"] = "Notifications", ["label.sounds"] = "Sounds",
        ["label.alertpolice"] = "Police nearby alert", ["label.alertcriminals"] = "Criminal nearby alert", ["label.alertdist"] = "Alert distance",
        ["label.configname"] = "Config name", ["btn.create"] = "Create", ["btn.save"] = "Save", ["btn.load"] = "Load", ["btn.delete"] = "Delete",
        ["btn.unload"] = "Unload script", ["btn.confirm"] = "Confirm unload?",
        ["search.ph"] = "Search features...", ["search.title"] = "Search", ["search.results"] = "%d results for \"%s\"", ["search.none"] = "Nothing found",
        ["menu.welcome"] = "Welcome back", ["menu.brand"] = "ROB RUSH • v2.0", ["menu.online"] = "Online", ["menu.active"] = "%d active",
        ["status.on"] = "ON", ["status.off"] = "OFF", ["key.press"] = "Press a key...", ["key.cancel"] = "Escape to cancel",
        ["config.created"] = "Created", ["config.saved"] = "Saved", ["config.loaded"] = "Loaded", ["config.deleted"] = "Deleted",
        ["config.exists"] = "Already exists", ["config.missing"] = "Not found", ["config.invalid"] = "Invalid config",
        ["config.failed"] = "Failed", ["config.nofs"] = "No file access", ["config.autosave"] = "Auto-save is always on",
        ["toast.config"] = "Config", ["toast.alert.police"] = "Police nearby", ["toast.alert.criminal"] = "Criminal nearby",
        ["hit.none"] = "No name", ["hud.target"] = "Target", ["hud.vehicle"] = "VEHICLE",
        ["role.Police"] = "POLICE", ["role.Criminal"] = "CRIMINAL", ["role.Peaceful"] = "PEACEFUL",
        ["ind.ESP"] = "ESP", ["ind.AIMLOCK"] = "AIMLOCK", ["ind.SILENT"] = "SILENT", ["ind.AUTO FIRE"] = "AUTO FIRE",
        ["ind.TRIGGER"] = "TRIGGER", ["ind.ARREST"] = "ARREST", ["ind.LOOT"] = "LOOT", ["ind.CAR FLY"] = "CAR FLY",
        ["ind.SPEED"] = "SPEED", ["ind.SPIN"] = "SPIN", ["ind.ANTI AIM"] = "ANTI-AIM", ["ind.SKIN"] = "SKIN", ["ind.CHAMS"] = "CHAMS", ["ind.NO SPREAD"] = "NO SPREAD", ["ind.NO RECOIL"] = "NO RECOIL",
        ["ind.FREECAM"] = "FREECAM", ["ind.4:3"] = "4:3", ["ind.HIT SOUND"] = "HIT SOUND", ["ind.HIT FX"] = "HIT FX", ["ind.FULLBRIGHT"] = "FULLBRIGHT",
        ["opt.Head"] = "Head", ["opt.Body"] = "Body", ["opt.Legs"] = "Legs", ["opt.Closest"] = "Closest",
        ["opt.Crosshair"] = "Crosshair", ["opt.Distance"] = "Distance", ["opt.Low HP"] = "Low HP",
        ["opt.Classic"] = "Classic", ["opt.Dot"] = "Dot", ["opt.Ring"] = "Ring", ["opt.Hybrid"] = "Hybrid", ["opt.Sniper"] = "Sniper", ["opt.X"] = "X",
        ["opt.Glass"] = "Glass", ["opt.Midnight"] = "Midnight", ["opt.Violet"] = "Violet", ["opt.AMOLED"] = "AMOLED", ["opt.Dark"] = "Dark",
        ["opt.RU"] = "Русский", ["opt.EN"] = "English",
        ["opt.192296030"] = "Fog profile 1", ["opt.14672879682"] = "Fog profile 2", ["badge.you"] = "YOU",
    },
    RU = {
        ["tab.visuals"] = "Визуал", ["tab.visuals.sub"] = "ESP, деньги и ценности",
        ["tab.aim"] = "Аим", ["tab.aim.sub"] = "Aimlock, silent aim, прицел",
        ["tab.rage"] = "Рейдж", ["tab.rage.sub"] = "Бой, автоматизация, движение",
        ["tab.settings"] = "Настройки", ["tab.settings.sub"] = "Интерфейс, оповещения, конфиги",
        ["sec.esp"] = "ESP ИГРОКОВ", ["sec.cash"] = "ДЕНЬГИ И РЕСУРСЫ", ["sec.colors"] = "ЦВЕТА", ["sec.skin"] = "СКИН ПЕРСОНАЖА", ["sec.chams"] = "ЧАМСЫ НА ОРУЖИЕ",
        ["sec.aim"] = "АИМБОТ", ["sec.targets"] = "ВЫБОР ЦЕЛЕЙ", ["sec.hud"] = "ПРИЦЕЛ И HUD",
        ["sec.combat"] = "БОЕВЫЕ МОДИФИКАТОРЫ", ["sec.firing"] = "СТРЕЛЬБА", ["sec.utility"] = "АВТОМАТИЗАЦИЯ", ["sec.move"] = "ДВИЖЕНИЕ И ТРАНСПОРТ",
        ["sec.camera"] = "КАМЕРА", ["sec.hit"] = "ПОПАДАНИЯ",
        ["sec.interface"] = "ИНТЕРФЕЙС", ["sec.alerts"] = "ОПОВЕЩЕНИЯ", ["sec.configs"] = "КОНФИГИ", ["sec.session"] = "СЕССИЯ",
        ["sec.fog"] = "КАСТОМНЫЙ ТУМАН", ["sec.lighting"] = "ОСВЕЩЕНИЕ",
        ["label.fullbright"] = "Fullbright (яркое освещение)",
        ["label.customsky"] = "Кастомное небо", ["label.customskychoice"] = "Вариант неба", ["label.customskyhint"] = "ПКМ — выбор",
        ["label.esp"] = "ESP", ["label.maxesp"] = "Макс. дистанция ESP", ["label.policeesp"] = "ESP полиции",
        ["label.criminals"] = "ESP преступников", ["label.peaceful"] = "ESP мирных", ["label.box"] = "Бокс", ["label.fill"] = "Заливка бокса",
        ["label.health"] = "Полоса здоровья", ["label.names"] = "Имена", ["label.distance"] = "Дистанция", ["label.role"] = "Метка роли",
        ["label.glow"] = "Подсветка (Glow)", ["label.tracer"] = "Трейсер", ["label.bullettrace"] = "Трасса пуль",
        ["label.cash"] = "Cash ESP (банк, ур. 3)",
        ["label.fogenabled"] = "Custom Fog", ["label.fogpreset"] = "Профиль тумана", ["label.fogcolor"] = "Цвет тумана", ["label.fogdensity"] = "Плотность тумана",
        ["label.resources"] = "Resource ESP", ["label.resourcecolor"] = "Цвет ресурсов", ["label.tungskin"] = "Скин Tung Tung Tung Sahur", ["label.wirechams"] = "Wireframe Chams", ["label.weaponchamscolor"] = "Цвет подсветки оружия",
        ["label.weaponchamsrgb"] = "RGB-чамсы оружия", ["label.weaponchamsrgbspeed"] = "Скорость RGB",
        ["label.color"] = "Цвет мирных", ["label.policecolor"] = "Цвет полиции", ["label.criminalcolor"] = "Цвет преступников",
        ["label.aimlock"] = "Aimlock", ["label.silent"] = "Silent aim", ["label.visible"] = "Проверка видимости",
        ["label.aimpart"] = "Часть для аима", ["label.priority"] = "Приоритет цели", ["label.prediction"] = "Предсказание",
        ["label.predtime"] = "Предсказание (мс)", ["label.showfov"] = "Показывать круг FOV", ["label.meters"] = "Индикатор дистанции",
        ["label.fov"] = "Радиус FOV", ["label.smooth"] = "Плавность", ["label.aimdist"] = "Макс. дистанция",
        ["label.targetcolor"] = "Цвет цели", ["label.crosshair"] = "Прицел", ["label.crossstyle"] = "Стиль прицела", ["label.crosscolor"] = "Цвет прицела",
        ["label.targetpolice"] = "Целиться в полицию", ["label.targetcriminals"] = "Целиться в преступников", ["label.targetpeaceful"] = "Целиться в мирных",
        ["label.noknock"] = "Не целиться в лежачих", ["label.aimhighlight"] = "Подсвечивать цель",
        ["label.spin"] = "Spin", ["label.spinspeed"] = "Скорость Spin", ["label.antiaim"] = "Анти-Аим (вверх ногами)", ["label.nospread"] = "No spread", ["label.norecoil"] = "No recoil",
        ["label.autofire"] = "Auto fire", ["label.autofirekey"] = "Клавиша Auto fire", ["label.autofiredelay"] = "Задержка Auto fire (мс)",
        ["label.rapidfire"] = "Rapid fire", ["label.rapiddelay"] = "Задержка Rapid fire (мс)",
        ["label.trigger"] = "Trigger bot", ["label.triggerdelay"] = "Задержка Trigger (мс)", ["label.triggerradius"] = "Радиус Trigger",
        ["label.speed"] = "Speed", ["label.speedvalue"] = "Скорость ходьбы",
        ["label.arrest"] = "Auto arrest", ["label.arrestradius"] = "Радиус Auto arrest",
        ["label.loot"] = "Auto loot", ["label.lootradius"] = "Радиус Auto loot",
        ["label.carfly"] = "Car fly", ["label.carflyspeed"] = "Скорость Car fly", ["label.carflykey"] = "Клавиша Car fly",
        ["label.freecam"] = "Freecam", ["label.freecamspeed"] = "Скорость Freecam", ["label.freecamkey"] = "Клавиша Freecam", ["label.aspect43"] = "Формат 4:3",
        ["label.fovenabled"] = "Изменение FOV", ["label.fovvalue"] = "FOV камеры",
        ["label.hitsound"] = "Звук попадания", ["label.hiteffect"] = "Эффект попадания",
        ["label.language"] = "Язык", ["label.theme"] = "Тема", ["label.menukey"] = "Клавиша меню",
        ["label.indicator"] = "Индикатор", ["label.notifications"] = "Уведомления", ["label.sounds"] = "Звуки",
        ["label.alertpolice"] = "Оповещение о полиции", ["label.alertcriminals"] = "Оповещение о преступниках", ["label.alertdist"] = "Дистанция оповещения",
        ["label.configname"] = "Имя конфига", ["btn.create"] = "Создать", ["btn.save"] = "Сохранить", ["btn.load"] = "Загрузить", ["btn.delete"] = "Удалить",
        ["btn.unload"] = "Выгрузить скрипт", ["btn.confirm"] = "Точно выгрузить?",
        ["search.ph"] = "Поиск функций...", ["search.title"] = "Поиск", ["search.results"] = "Найдено %d по запросу \"%s\"", ["search.none"] = "Ничего не найдено",
        ["menu.welcome"] = "С возвращением", ["menu.brand"] = "ROB RUSH • v2.0", ["menu.online"] = "Онлайн", ["menu.active"] = "Активно: %d",
        ["status.on"] = "ВКЛ", ["status.off"] = "ВЫКЛ", ["key.press"] = "Нажмите клавишу...", ["key.cancel"] = "Escape — отмена",
        ["config.created"] = "Создан", ["config.saved"] = "Сохранён", ["config.loaded"] = "Загружен", ["config.deleted"] = "Удалён",
        ["config.exists"] = "Уже существует", ["config.missing"] = "Не найден", ["config.invalid"] = "Неверный конфиг",
        ["config.failed"] = "Ошибка", ["config.nofs"] = "Нет доступа к файлам", ["config.autosave"] = "Автосохранение всегда включено",
        ["toast.config"] = "Конфиг", ["toast.alert.police"] = "Полиция рядом", ["toast.alert.criminal"] = "Преступник рядом",
        ["hit.none"] = "Без имени", ["hud.target"] = "Цель", ["hud.vehicle"] = "ТРАНСПОРТ",
        ["role.Police"] = "ПОЛИЦИЯ", ["role.Criminal"] = "ПРЕСТУПНИК", ["role.Peaceful"] = "МИРНЫЙ",
        ["ind.ESP"] = "ESP", ["ind.AIMLOCK"] = "AIMLOCK", ["ind.SILENT"] = "SILENT", ["ind.AUTO FIRE"] = "AUTO FIRE",
        ["ind.TRIGGER"] = "TRIGGER", ["ind.ARREST"] = "ARREST", ["ind.LOOT"] = "LOOT", ["ind.CAR FLY"] = "CAR FLY",
        ["ind.SPEED"] = "SPEED", ["ind.SPIN"] = "SPIN", ["ind.ANTI AIM"] = "ANTI-AIM", ["ind.SKIN"] = "SKIN", ["ind.CHAMS"] = "CHAMS", ["ind.NO SPREAD"] = "NO SPREAD", ["ind.NO RECOIL"] = "NO RECOIL",
        ["ind.FREECAM"] = "FREECAM", ["ind.4:3"] = "4:3", ["ind.HIT SOUND"] = "HIT SOUND", ["ind.HIT FX"] = "HIT FX", ["ind.FULLBRIGHT"] = "FULLBRIGHT",
        ["opt.Head"] = "Голова", ["opt.Body"] = "Туловище", ["opt.Legs"] = "Ноги", ["opt.Closest"] = "Ближайшая",
        ["opt.Crosshair"] = "Прицел", ["opt.Distance"] = "Дистанция", ["opt.Low HP"] = "Мало HP",
        ["opt.Classic"] = "Классика", ["opt.Dot"] = "Точка", ["opt.Ring"] = "Кольцо", ["opt.Hybrid"] = "Гибрид", ["opt.Sniper"] = "Снайпер", ["opt.X"] = "X",
        ["opt.Glass"] = "Стекло", ["opt.Midnight"] = "Полночь", ["opt.Violet"] = "Фиолетовая", ["opt.AMOLED"] = "AMOLED", ["opt.Dark"] = "Тёмная",
        ["opt.RU"] = "Русский", ["opt.EN"] = "English",
        ["opt.192296030"] = "Профиль тумана 1", ["opt.14672879682"] = "Профиль тумана 2", ["badge.you"] = "ВЫ",
    },
}

function Locale.t(key, ...)
    local pack = STRINGS[Locale.current] or STRINGS.EN
    local text = pack[key] or STRINGS.EN[key] or key
    if select("#", ...) > 0 then
        local ok, formatted = pcall(string.format, text, ...)
        if ok then return formatted end
    end
    return text
end


return STRINGS
end)();

-- ============================================================================
-- MODULE: core/05_utils.lua
-- Вспомогательные функции: UI-хелперы, работа с текстом и числами, ключи, списки.
-- ============================================================================
local new, corner, stroke, connect, bindRender, tween, NON_WORD_BYTES = (function()
-- ============================================================================
-- HELPERS
-- ============================================================================
function Util.new(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    for _, child in ipairs(children or {}) do
        child.Parent = inst
    end
    return inst
end
local new = Util.new

function Util.corner(radius)
    return new("UICorner", { CornerRadius = typeof(radius) == "UDim" and radius or UDim.new(0, radius or 8) })
end
function Util.stroke(color, thickness, transparency, mode)
    return new("UIStroke", {
        Color = color or Color3.fromRGB(255, 255, 255), Thickness = thickness or 1,
        Transparency = transparency or 0, ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border,
    })
end
local corner, stroke = Util.corner, Util.stroke

function Util.connect(signal, fn)
    local conn = signal:Connect(function(...)
        if State.Alive then
            return fn(...)
        end
    end)
    table.insert(State.Connections, conn)
    return conn
end
local connect = Util.connect

function Util.bindRender(name, priority, fn)
    RunService:BindToRenderStep(name, priority, fn)
    table.insert(State.RenderSteps, name)
end
local bindRender = Util.bindRender

function Util.tween(inst, info, props, noPlay)
    local t = TweenService:Create(inst, info, props)
    if not noPlay then t:Play() end
    return t
end
local tween = Util.tween

function Util.lighten(c, t)
    return c:Lerp(Color3.new(1, 1, 1), t or 0.25)
end
function Util.darken(c, t)
    return c:Lerp(Color3.new(0, 0, 0), t or 0.25)
end
function Util.hex(c)
    return "#" .. string.upper(c:ToHex())
end
function Util.parseHex(text)
    local s = tostring(text or ""):gsub("[^%x]", "")
    if #s == 3 then
        s = s:sub(1, 1):rep(2) .. s:sub(2, 2):rep(2) .. s:sub(3, 3):rep(2)
    end
    if #s ~= 6 then return nil end
    local r = tonumber(s:sub(1, 2), 16)
    local g = tonumber(s:sub(3, 4), 16)
    local b = tonumber(s:sub(5, 6), 16)
    if r and g and b then
        return Color3.fromRGB(r, g, b)
    end
    return nil
end

function Util.isTyping()
    if State.CaptureKey then return true end
    local ok, box = pcall(function() return UserInputService:GetFocusedTextBox() end)
    if ok then return box ~= nil end
    -- FocusCount is only a fallback: a leaked counter must not permanently
    -- suppress HUD/FOV and aim logic.
    return (State.FocusCount or 0) > 0
end

function Util.getLocalCharacter()
    local char = LocalPlayer.Character
    if char and char.Parent then return char end
    return nil
end
function Util.getLocalRoot()
    local char = Util.getLocalCharacter()
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root end
    return nil
end
function Util.getLocalHumanoid()
    local char = Util.getLocalCharacter()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then return hum end
    return nil
end
function Util.isPlayerObject(inst)
    local cur = inst
    for _ = 1, 5 do
        if not cur or cur == workspace then break end
        if cur:IsA("Model") then
            local plr = Players:GetPlayerFromCharacter(cur)
            if plr then return plr end
        end
        cur = cur.Parent
    end
    return nil
end
function Util.isLocalCharacter(inst)
    local char = LocalPlayer.Character
    if not char or not inst then return false end
    return inst == char or inst:IsDescendantOf(char)
end

-- text / attribute utils -----------------------------------------------------
local NON_WORD_BYTES = string.char(128) .. "-" .. string.char(255)

function Util.compact(text)
    return (Util.lowerText(text):gsub("[^%w" .. NON_WORD_BYTES .. "]", ""))
end
function Util.words(text)
    local s = tostring(text or "")
    s = s:gsub("(%l)(%u)", "%1 %2")
    s = s:gsub("(%a)(%d)", "%1 %2")
    s = Util.lowerText(s):gsub("[^%w" .. NON_WORD_BYTES .. "]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    local list, set = {}, {}
    for w in s:gmatch("%S+") do
        if not set[w] then
            set[w] = true
            table.insert(list, w)
        end
    end
    return list, set, (s:gsub("%s+", ""))
end
function Util.lowerText(text)
    local s = tostring(text or ""):lower()
    -- Luau's string.lower only folds ASCII; fold Cyrillic uppercase bytes too.
    s = s:gsub("\208([\144-\159])", function(b)
        return "\208" .. string.char(string.byte(b) + 32)
    end)
    s = s:gsub("\208([\160-\175])", function(b)
        return "\209" .. string.char(string.byte(b) - 32)
    end)
    s = s:gsub("\208\129", "\209\145")
    return s
end
function Util.lower(text)
    return Util.lowerText(text)
end
function Util.contains(text, word)
    return string.find(Util.lower(text), Util.lower(word), 1, true) ~= nil
end
function Util.containsAny(text, list)
    local s = Util.lower(text)
    for _, w in ipairs(list) do
        if s:find(w, 1, true) then return true end
    end
    return false
end
function Util.hasFlag(value)
    if value == true then return true end
    if type(value) == "number" then return value > 0 end
    if type(value) == "string" then
        local s = Util.lowerText(value)
        return s ~= "" and s ~= "false" and s ~= "0" and s ~= "none" and s ~= "no"
    end
    return false
end
function Util.attrNameMatches(names, key)
    if type(names) ~= "table" then return names == key end
    if names[key] then return true end
    for _, n in ipairs(names) do
        if n == key then return true end
    end
    return false
end
function Util.attrFlag(inst, names)
    if not inst then return false end
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return false end
    for k, v in pairs(attrs) do
        if Util.attrNameMatches(names, Util.compact(k)) and Util.hasFlag(v) then return true end
    end
    return false
end
function Util.attrValue(inst, names)
    if not inst then return nil end
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return nil end
    for k, v in pairs(attrs) do
        if Util.attrNameMatches(names, Util.compact(k)) then return v end
    end
    return nil
end

function Util.parseNumber(value)
    if type(value) == "number" then
        if value > 0 and value == value then return value end
        return nil
    end
    if type(value) ~= "string" then return nil end
    local s = value:gsub(",", ""):gsub("_", "")
    local numStr, suffix = s:match("(%d+%.?%d*)%s*([KkMmBb]?)")
    if not numStr then return nil end
    local num = tonumber(numStr)
    if not num or num <= 0 then return nil end
    if suffix == "K" or suffix == "k" then num = num * 1000
    elseif suffix == "M" or suffix == "m" then num = num * 1000000
    elseif suffix == "B" or suffix == "b" then num = num * 1000000000 end
    return num
end
function Util.formatNumber(num)
    if type(num) ~= "number" then return tostring(num or 0) end
    local rounded = math.floor(num + 0.5)
    if math.abs(num - rounded) > 0.004 then
        return string.format("%.2f", num)
    end
    local s = tostring(rounded)
    local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return (formatted:gsub("^,", ""))
end
function Util.parseMoneyText(text)
    if type(text) ~= "string" or text == "" then return nil end
    local clean = text:gsub("<[^>]*>", " ")
    -- Collapse space / NBSP grouped thousands ("1 250 000" -> "1250000").
    for _ = 1, 4 do
        local collapsed = clean:gsub("(%d)\194\160(%d%d%d)", "%1%2"):gsub("(%d) (%d%d%d)", "%1%2")
        if collapsed == clean then break end
        clean = collapsed
    end
    -- K/M/B only counts as a multiplier when it is not the first letter of a
    -- word: "50 bucks" is 50, not 50 billion.
    local function parseToken(tok)
        if not tok then return nil end
        local digits, suffix, after = tok:match("^([%d][%d,%.]*)%s*([KkMmBb]?)(%a?)$")
        if not digits then return nil end
        if suffix ~= "" and after ~= "" then return Util.parseNumber(digits) end
        return Util.parseNumber(digits .. suffix)
    end
    local function afterDollar(s)
        local i = s:find("$", 1, true)
        while i do
            local tok = s:sub(i + 1):match("^%s*([%d][%d,%.]*%s*[KkMmBb]?%a?)")
            if tok then
                local n = parseToken((tok:gsub("%s+$", "")))
                if n then return n end
            end
            i = s:find("$", i + 1, true)
        end
        return nil
    end
    local n = afterDollar(clean)
    if n then return n end
    local beforeDollar = clean:match("([%d][%d,%.]*%s*[KkMmBb]?%a?)%s*%$")
    if beforeDollar then
        n = parseToken((beforeDollar:gsub("%s+$", "")))
        if n then return n end
    end
    local low = Util.lowerText(clean)
    if low:find("cash", 1, true) or low:find("money", 1, true) or low:find("dollar", 1, true) or low:find("bill", 1, true) or low:find("buck", 1, true)
        or low:find("coin", 1, true) or low:find("cent", 1, true)
        or low:find("налич", 1, true) or low:find("денег", 1, true) or low:find("руб", 1, true) or low:find("монет", 1, true) then
        local from = 1
        while true do
            local a, b, tok = clean:find("([%d][%d,%.]*%s*[KkMmBb]?%a?)", from)
            if not a then break end
            local prev = a > 1 and clean:sub(a - 1, a - 1):lower() or ""
            if prev ~= "x" then
                local num = parseToken((tok:gsub("%s+$", "")))
                if num then return num end
            end
            from = b + 1
        end
    end
    local bare = clean:match("^%s*[xX]?%s*([%d][%d,%.]*%s*[KkMmBb]?%a?)%s*[xX]?%s*$")
    if bare then
        return parseToken((bare:gsub("%s+$", "")))
    end
    return nil
end

function Util.keyName(key)
    if key == nil then return "None" end
    if key == Enum.UserInputType.MouseButton2 then return "Right Mouse" end
    if key == Enum.UserInputType.MouseButton3 then return "Middle Mouse" end
    if typeof(key) == "EnumItem" then
        if key.Name == "MouseButton2" then return "Right Mouse" end
        if key.Name == "MouseButton3" then return "Middle Mouse" end
        return key.Name
    end
    return tostring(key)
end

function Util.makeList(parent, props, children)
    local list = new("UIListLayout", props or {})
    list.SortOrder = Enum.SortOrder.LayoutOrder
    if children then for _, c in ipairs(children) do c.Parent = list end end
    return list
end

function Util.isDescendant(inst, ancestor)
    if not inst or not ancestor then return false end
    return inst == ancestor or inst:IsDescendantOf(ancestor)
end

function Util.soundEnabled()
    return Config.Sounds == true
end


return new, corner, stroke, connect, bindRender, tween, NON_WORD_BYTES
end)();

-- ============================================================================
-- MODULE: core/06_storage.lua
-- Схема конфигурации и сохранение/загрузка/удаление конфигов.
-- ============================================================================
local CONFIG_SCHEMA, SCHEMA_BY_PATH = (function()
-- ============================================================================
-- CONFIG SCHEMA + PERSISTENCE
-- ============================================================================
UIRefs.UIApply = UIRefs.UIApply or {}
UIRefs.ThemeHooks = UIRefs.ThemeHooks or {}
UIRefs.LocaleHooks = UIRefs.LocaleHooks or {}
UIRefs.SearchRows = UIRefs.SearchRows or {}

local CONFIG_SCHEMA = {
    { path = "Language", values = {"RU", "EN"} },
    { path = "Theme", values = THEME_ORDER },
    { path = "ToggleKey", key = true },
    { path = "Notifications" }, { path = "Sounds" }, { path = "Indicator" },
    { path = "Sky.Enabled" }, { path = "Sky.Selected", values = CUSTOM_SKY_VALUES, hidden = true },
    { path = "Fog.Enabled" }, { path = "Fog.Preset", values = {"192296030", "14672879682"} },
    { path = "Fog.Color", color = true }, { path = "Fog.Density", min = 0.05, max = 0.8, step = 0.01 },
    { path = "FullBright.Enabled" },

    { path = "ESP.Enabled" }, { path = "ESP.MaxDistance", min = 100, max = 3000, step = 50 },
    { path = "ESP.Police" }, { path = "ESP.Criminals" }, { path = "ESP.Peaceful" },
    { path = "ESP.Box" }, { path = "ESP.Fill" }, { path = "ESP.Health" }, { path = "ESP.Names" },
    { path = "ESP.Distance" }, { path = "ESP.Role" }, { path = "ESP.Glow" }, { path = "ESP.Tracer" }, { path = "ESP.BulletTrace" },
    { path = "ESP.Color", color = true }, { path = "ESP.PoliceColor", color = true }, { path = "ESP.CriminalColor", color = true },
    { path = "ESP.Cash" },
    { path = "ESP.Resources" }, { path = "ESP.ResourceColor", color = true }, { path = "ESP.TungSkin" },
    { path = "ESP.WireframeChams" }, { path = "ESP.WeaponChamsColor", color = true },
    { path = "ESP.WeaponChamsRGB" }, { path = "ESP.WeaponChamsRGBSpeed", min = 0.1, max = 3, step = 0.05 },

    { path = "Aim.Enabled" }, { path = "Aim.Silent" }, { path = "Aim.VisibleCheck" },
    { path = "Aim.Part", values = {"Head", "Body", "Legs", "Closest"} },
    { path = "Aim.Priority", values = {"Crosshair", "Distance", "Low HP"} },
    { path = "Aim.Prediction" }, { path = "Aim.PredictionTime", min = 0, max = 300, step = 5 },
    { path = "Aim.ShowFov" }, { path = "Aim.ShowMeters" },
    { path = "Aim.Police" }, { path = "Aim.Criminals" }, { path = "Aim.Peaceful" },
    { path = "Aim.NoKnockout" }, { path = "Aim.HighlightTarget" },
    { path = "Aim.Fov", min = 30, max = 600, step = 5 },
    { path = "Aim.Smoothness", min = 0, max = 95, step = 1 },
    { path = "Aim.MaxDistance", min = 50, max = 1500, step = 10 },
    { path = "Aim.TargetColor", color = true },
    { path = "Aim.Crosshair" }, { path = "Aim.CrosshairStyle", values = {"Classic", "Dot", "Ring", "Hybrid", "Sniper", "X"} },
    { path = "Aim.CrosshairColor", color = true },

    { path = "Rage.Spin" }, { path = "Rage.SpinSpeed", min = 60, max = 3600, step = 10 },
    { path = "Rage.AntiAim" },
    { path = "Rage.NoSpread" }, { path = "Rage.NoRecoil" },
    { path = "Rage.AutoFire" }, { path = "Rage.AutoFireKey", key = true },
    { path = "Rage.AutoFireDelay", min = 50, max = 500, step = 10 },
    { path = "Rage.RapidFire" }, { path = "Rage.RapidFireDelay", min = 10, max = 200, step = 5 },
    { path = "Rage.Trigger" }, { path = "Rage.TriggerDelay", min = 0, max = 500, step = 10 },
    { path = "Rage.TriggerRadius", min = 5, max = 300, step = 1 },
    { path = "Rage.Speed" }, { path = "Rage.SpeedValue", min = 16, max = 300, step = 1 },
    { path = "Rage.AutoArrest" }, { path = "Rage.AutoArrestRadius", min = 5, max = 80, step = 1 },
    { path = "Rage.AutoLoot" }, { path = "Rage.AutoLootRadius", min = 5, max = 80, step = 1 },
    { path = "Rage.CarFly" }, { path = "Rage.CarFlySpeed", min = 20, max = 500, step = 5 },
    { path = "Rage.CarFlyKey", key = true },

    { path = "Camera.Freecam" }, { path = "Camera.FreecamSpeed", min = 10, max = 400, step = 5 },
    { path = "Camera.FreecamKey", key = true },
    { path = "Camera.Aspect43" },
    { path = "Camera.FovEnabled" }, { path = "Camera.FovValue", min = 30, max = 120, step = 1 },

    { path = "Hit.Sound" }, { path = "Hit.Effect" },

    { path = "Alerts.Police" }, { path = "Alerts.Criminals" }, { path = "Alerts.Distance", min = 20, max = 500, step = 5 },
}
local SCHEMA_BY_PATH = {}
for _, f in ipairs(CONFIG_SCHEMA) do SCHEMA_BY_PATH[f.path] = f end

function Util.getPath(path)
    local node = Config
    for part in string.gmatch(path, "[^%.]+") do
        if type(node) ~= "table" then return nil end
        node = node[part]
    end
    return node
end
function Util.setPath(path, value)
    local parts = {}
    for part in string.gmatch(path, "[^%.]+") do table.insert(parts, part) end
    if #parts == 0 then return false end
    local node = Config
    for i = 1, #parts - 1 do
        node = node[parts[i]]
        if type(node) ~= "table" then return false end
    end
    node[parts[#parts]] = value
    return true
end

local function encodeValue(v)
    local tv = typeof(v)
    if tv == "boolean" then return "b:" .. (v and "1" or "0")
    elseif tv == "number" then
        if v ~= v then return nil end
        return "n:" .. tostring(v)
    elseif tv == "string" then
        return "s:" .. tostring(v):gsub("[\r\n=]", " ")
    elseif tv == "Color3" then
        return string.format("c:%.6f,%.6f,%.6f", v.R, v.G, v.B)
    elseif tv == "EnumItem" then
        return "e:" .. tostring(v)
    end
    return nil
end

local function decodeValue(raw, current, field)
    if type(raw) ~= "string" or #raw < 2 then return nil end
    local tag, rest = raw:sub(1, 1), raw:sub(3)
    if field.color then
        if tag ~= "c" then return nil end
        local r, g, b = rest:match("^([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)$")
        r, g, b = tonumber(r), tonumber(g), tonumber(b)
        if not (r and g and b) then return nil end
        return Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
    elseif field.key then
        if tag ~= "e" then return nil end
        local enumName, itemName = rest:match("^Enum%.([%w_]+)%.([%w_]+)$")
        if enumName ~= "KeyCode" or not itemName then return nil end
        local ok, item = pcall(function() return Enum.KeyCode[itemName] end)
        if ok and item then return item end
        return nil
    elseif field.values then
        if tag ~= "s" then return nil end
        for _, allowed in ipairs(field.values) do
            if rest == allowed then return rest end
        end
        return nil
    end
    local tc = type(current)
    if tc == "boolean" then
        if tag ~= "b" then return nil end
        return rest == "1"
    elseif tc == "number" then
        if tag ~= "n" then return nil end
        local n = tonumber(rest)
        if not n or n ~= n then return nil end
        n = math.clamp(n, field.min or n, field.max or n)
        if field.step and field.step > 0 then
            local base = field.min or 0
            n = math.clamp(base + math.floor(((n - base) / field.step) + 0.5) * field.step, field.min or n, field.max or n)
        end
        return n
    elseif tc == "string" then
        if tag ~= "s" then return nil end
        return rest
    end
    return nil
end

function Util.configSerialize()
    local lines = {"rweesne-v2-config"}
    for _, field in ipairs(CONFIG_SCHEMA) do
        local val = Util.getPath(field.path)
        local enc = encodeValue(val)
        if enc then table.insert(lines, field.path .. "=" .. enc) end
    end
    return table.concat(lines, "\n")
end

function Util.configApplyData(data)
    local map = {}
    for line in string.gmatch(tostring(data or ""), "[^\r\n]+") do
        local k, raw = line:match("^([^=]+)=(.*)$")
        if k and raw then map[k] = raw end
    end
    local prevTheme, prevLang = Config.Theme, Config.Language
    local applied = 0
    for _, field in ipairs(CONFIG_SCHEMA) do
        local raw = map[field.path]
        if raw then
            local val = decodeValue(raw, Util.getPath(field.path), field)
            if val ~= nil and Util.setPath(field.path, val) then
                applied += 1
                local fn = UIRefs.UIApply[field.path]
                if fn then pcall(fn, val) end
            end
        end
    end
    if Config.Theme ~= prevTheme or Config.Theme ~= nil then
        if UIRefs.applyTheme then pcall(UIRefs.applyTheme, Config.Theme, applied > 0) end
    end
    if Config.Language ~= prevLang or Config.Language ~= nil then
        if UIRefs.applyLanguage then pcall(UIRefs.applyLanguage, Config.Language, applied > 0) end
    end
    return applied
end

function Util.storageReady()
    return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end
function Util.sanitizeConfigName(name)
    local s = tostring(name or ""):gsub("%s+", "_"):lower():gsub("[^%w_%-]", "")
    if s == "" then s = "default" end
    return s:sub(1, 32)
end
function Util.configPathFor(name)
    return "rweesne_v2_cfg_" .. Util.sanitizeConfigName(name) .. ".txt"
end
local AUTO_SAVE_PATH = "rweesne_v2_autosave.txt"

function Util.configAutoSave()
    if not Util.storageReady() then return false end
    local ok = pcall(writefile, AUTO_SAVE_PATH, Util.configSerialize())
    return ok
end
function Util.configAutoLoad()
    if not Util.storageReady() then return 0 end
    local exists = false
    pcall(function() exists = isfile(AUTO_SAVE_PATH) and true or false end)
    if not exists then return 0 end
    local ok, data = pcall(readfile, AUTO_SAVE_PATH)
    if not ok or type(data) ~= "string" then return 0 end
    local ok2, count = pcall(Util.configApplyData, data)
    return (ok2 and type(count) == "number") and count or 0
end
function Util.configFileExists(path)
    local exists = false
    pcall(function() exists = isfile(path) and true or false end)
    return exists
end
function Util.configWriteNamed(name)
    if not Util.storageReady() then return false, "nofs" end
    local ok = pcall(writefile, Util.configPathFor(name), Util.configSerialize())
    return ok and true or false, (not ok) and "failed" or nil
end
function Util.configReadNamed(name)
    if not Util.storageReady() then return nil, "nofs" end
    local path = Util.configPathFor(name)
    if not Util.configFileExists(path) then return nil, "missing" end
    local ok, data = pcall(readfile, path)
    if not ok or type(data) ~= "string" then return nil, "failed" end
    local ok2, count = pcall(Util.configApplyData, data)
    if not ok2 or type(count) ~= "number" or count == 0 then return nil, "invalid" end
    return count
end
function Util.configDeleteNamed(name)
    if not Util.storageReady() then return false, "nofs" end
    local path = Util.configPathFor(name)
    if not Util.configFileExists(path) then return false, "missing" end
    local done = false
    if type(delfile) == "function" then
        done = pcall(delfile, path)
    elseif type(os) == "table" and type(os.remove) == "function" then
        done = pcall(os.remove, path)
    else
        done = pcall(writefile, path, "")
    end
    return done and true or false, (not done) and "failed" or nil
end


return CONFIG_SCHEMA, SCHEMA_BY_PATH
end)();

-- ============================================================================
-- MODULE: features/07_esp.lua
-- Overlay-слои, классификация ролей, безопасные зоны и Player ESP.
-- ============================================================================
local Entities, compact, roleAllowed, roleLocale = (function()
-- ============================================================================
-- OVERLAY LAYERS + ENTITY / ROLE CLASSIFICATION + PLAYER ESP
-- ============================================================================
function Util.ensureOverlay()
    local gui = State.Overlay
    if gui and gui.Parent then return gui end
    gui = new("ScreenGui", {
        Name = "RWEESNE_Overlay_v2", IgnoreGuiInset = true, ResetOnSpawn = false,
        DisplayOrder = 40, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = PlayerGui,
    })
    local layers = {}
    local names = {"Tracers", "Markers", "ESP", "HUD"}
    for i, n in ipairs(names) do
        layers[n] = new("Frame", {
            Name = n, BackgroundTransparency = 1, BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1), ZIndex = i, Parent = gui,
        })
    end
    State.Overlay = gui
    State.Layers = layers
    return gui
end

function Util.drawLine(frame, from, to, thickness, color, transparency)
    if not frame or not frame.Parent then return end
    local delta = to - from
    local len = delta.Magnitude
    if len < 0.5 then
        frame.Visible = false
        return
    end
    frame.Visible = true
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.fromOffset((from.X + to.X) * 0.5, (from.Y + to.Y) * 0.5)
    frame.Size = UDim2.fromOffset(len, thickness or 1)
    frame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
    frame.BackgroundColor3 = color or Color3.new(1, 1, 1)
    frame.BackgroundTransparency = transparency or 0
end

local Entities = {}
State.Players = {}
State.PlayerList = {}

local ROLE_COLORS = {
    Police = Color3.fromRGB(70, 150, 255),
    Criminal = Color3.fromRGB(255, 75, 85),
    Peaceful = Color3.fromRGB(235, 240, 250),
}
local POLICE_WORDS = { "police", "cop", "cops", "officer", "sheriff", "swat", "trooper", "patrol", "detective", "marshal", "lawman", "lawenforcement", "policeman", "policewoman", "blue", "полиция", "полицейский", "полицейские", "офицер", "шериф", "спецназ", "патруль", "детектив" }
local CRIMINAL_WORDS = { "criminal", "criminals", "robber", "robbers", "thief", "thieves", "outlaw", "outlaws", "wanted", "prisoner", "prisoners", "inmate", "inmates", "gangster", "bandit", "heist", "suspect", "convict", "offender", "red", "преступник", "преступники", "грабитель", "грабители", "разыскивается", "заключенный", "заключённый", "бандит", "бандиты", "налетчик", "налётчик" }
local PEACEFUL_WORDS = { "peaceful", "civilian", "citizen", "innocent", "bystander", "neutral", "guest", "visitor", "default", "мирный", "гражданский", "гражданин", "невиновный", "прохожий", "нейтральный" }
local POLICE_DESC = { "handcuff", "handcuffs", "cuff", "cuffs", "taser", "stun gun", "stungun", "baton", "badge", "police", "cop", "radar", "spike strip", "spikes" }
local CRIMINAL_DESC = { "lootbag", "loot bag", "duffel", "duffelbag", "crowbar", "lockpick", "lock pick", "drill", "loot", "stolen", "robbery", "mask", "ski mask", "sack", "money bag", "moneybag", "briefcase" }
local POLICE_TAGS = { "police", "cop", "officer", "law", "lawenforcement" }
local CRIMINAL_TAGS = { "criminal", "robber", "wanted", "outlaw", "prisoner", "thief" }

local function compact(text)
    return Util.compact(text)
end

local function wordListContains(text, list)
    local low = Util.lowerText(text)
    if low == "" then return false end
    local packed = " " .. low:gsub("[^%w" .. NON_WORD_BYTES .. "]+", " ") .. " "
    for _, word in ipairs(list) do
        if packed:find(" " .. Util.lowerText(word) .. " ", 1, true) then return true end
    end
    return false
end

local function normContains(text, list, minLen)
    local c = compact(text)
    if c == "" then return false end
    for _, word in ipairs(list) do
        local w = compact(word)
        if #w >= (minLen or 4) and c:find(w, 1, true) then return true end
    end
    return false
end

local function truthyFlag(value)
    if value == true then return true end
    if type(value) == "number" then return value > 0 end
    if type(value) == "string" then
        local s = value:lower()
        return s ~= "" and s ~= "false" and s ~= "0" and s ~= "none" and s ~= "no" and s ~= "peaceful" and s ~= "civilian"
    end
    return false
end

-- Safe-zone tracker (used as a role hint, matching the game's colored nametags).
local SafeZones = { Parts = setmetatable({}, { __mode = "k" }), Started = false }
local SAFE_WORDS = { "safezone", "safe zone", "peacezone", "peace zone", "greenzone", "green zone", "безопаснаязона", "безопасная зона", "мирнаязона", "мирная зона", "зеленаязона", "зелёнаязона" }

local function addSafeZoneInstance(inst)
    if not inst or inst == workspace then return end
    if inst:IsA("BasePart") then
        local cur, depth = inst, 0
        while cur and cur ~= workspace and depth < 6 do
            if normContains(cur.Name, SAFE_WORDS, 5) then
                SafeZones.Parts[inst] = true
                return
            end
            cur = cur.Parent
            depth += 1
        end
    elseif inst:IsA("Model") or inst:IsA("Folder") or inst:IsA("Configuration") then
        if normContains(inst.Name, SAFE_WORDS, 5) then
            for _, d in ipairs(inst:GetDescendants()) do
                if d:IsA("BasePart") then SafeZones.Parts[d] = true end
            end
        end
    end
end

function Entities.startSafeZones()
    if SafeZones.Started then return end
    SafeZones.Started = true
    local okList, list = pcall(function() return workspace:GetDescendants() end)
    if okList and type(list) == "table" then
        local count = 0
        for _, inst in ipairs(list) do
            count += 1
            if count > 30000 then break end
            addSafeZoneInstance(inst)
        end
    end
    local okTag, tagged = pcall(function() return CollectionService:GetTagged("SafeZone") end)
    if okTag and type(tagged) == "table" then
        for _, inst in ipairs(tagged) do
            if inst:IsA("BasePart") then
                SafeZones.Parts[inst] = true
            else
                for _, d in ipairs(inst:GetDescendants()) do
                    if d:IsA("BasePart") then SafeZones.Parts[d] = true end
                end
            end
        end
    end
    Util.connect(workspace.DescendantAdded, addSafeZoneInstance)
    local okSig, sig = pcall(function() return CollectionService:GetInstanceAddedSignal("SafeZone") end)
    if okSig and sig then
        Util.connect(sig, function(inst)
            if inst:IsA("BasePart") then
                SafeZones.Parts[inst] = true
            else
                for _, d in ipairs(inst:GetDescendants()) do
                    if d:IsA("BasePart") then SafeZones.Parts[d] = true end
                end
            end
        end)
    end
end

local function insideSafeZone(pos)
    for part in pairs(SafeZones.Parts) do
        if part.Parent then
            local localPos = part.CFrame:PointToObjectSpace(pos)
            local half = part.Size * 0.5
            if math.abs(localPos.X) <= half.X + 1 and math.abs(localPos.Z) <= half.Z + 1 and math.abs(localPos.Y) <= half.Y + 9 then
                return true
            end
        else
            SafeZones.Parts[part] = nil
        end
    end
    return false
end

local nameLabelCache = setmetatable({}, { __mode = "k" })
local function findNameLabel(char, player)
    local cached = nameLabelCache[char]
    if cached and cached.Parent and cached:IsDescendantOf(char) then return cached end
    local first, count = nil, 0
    local pname = player and Util.lowerText(player.Name or "") or ""
    local dname = player and Util.lowerText(player.DisplayName or "") or ""
    for _, d in ipairs(char:GetDescendants()) do
        count += 1
        if count > 160 then break end
        if d:IsA("TextLabel") and d:FindFirstAncestorWhichIsA("BillboardGui") then
            local txt = d.Text
            if txt and txt ~= "" then
                first = first or d
                local low = Util.lowerText(txt)
                if (pname ~= "" and low:find(pname, 1, true)) or (dname ~= "" and low:find(dname, 1, true)) then
                    nameLabelCache[char] = d
                    return d
                end
            end
        end
    end
    if first then nameLabelCache[char] = first end
    return first
end

-- The game tints overhead nametags: blue = police, red = criminal.
-- White/yellow tags are left to the team / attribute / tag heuristics below,
-- with "Peaceful" as the final fallback, so a white nametag can never hide
-- an explicit police/criminal flag.
local function roleFromColor(color)
    if typeof(color) ~= "Color3" then return nil end
    local h, s, v = color:ToHSV()
    if s < 0.25 and v > 0.6 then return nil end
    if s >= 0.4 and v >= 0.4 then
        if h <= 0.05 or h >= 0.94 then return "Criminal" end
        if h >= 0.5 and h <= 0.75 then return "Police" end
    end
    return nil
end

local CRIM_FLAG_KEYS = {
    iscriminal = true, criminal = true, wanted = true, iswanted = true, wantedlevel = true, bounty = true,
    arrested = true, isarrested = true, isrobber = true, robber = true, outlaw = true, isoutlaw = true,
    prisoner = true, isprisoner = true, isheist = true, heist = true, handcuffed = true, cuffed = true,
}
local POLICE_FLAG_KEYS = { ispolice = true, police = true, iscop = true, cop = true, isofficer = true, officer = true, isguard = true }
local ROLE_VALUE_KEYS = { role = true, rrrole = true, team = true, job = true, side = true, class = true, profession = true, occupation = true, faction = true, status = true, roletype = true, playertype = true, teamname = true }

-- Explicit role text such as Rob Rush's authoritative "RRRole" attribute
-- (Civilian / Police / Criminal). Never let colour/team/safe-zone guesses
-- override an explicit role.
local function roleFromExplicitText(value)
    if type(value) ~= "string" then return nil end
    local low = Util.lowerText(value)
    if low == "" then return nil end
    if low == "police" or low == "cop" or low == "officer" then return "Police" end
    if low == "criminal" or low == "robber" or low == "wanted" then return "Criminal" end
    if low == "civilian" or low == "peaceful" or low == "innocent" then return "Peaceful" end
    if normContains(value, POLICE_WORDS, 3) and not normContains(value, CRIMINAL_WORDS, 4) then return "Police" end
    if normContains(value, CRIMINAL_WORDS, 4) then return "Criminal" end
    if normContains(value, PEACEFUL_WORDS, 3) then return "Peaceful" end
    return nil
end

local function roleFromRRRole(inst)
    if not inst then return nil end
    local ok, value = pcall(function() return inst:GetAttribute("RRRole") end)
    if ok and value ~= nil then
        return roleFromExplicitText(tostring(value))
    end
    return nil
end

local function valueFlags(inst, flagKeys)
    if not inst then return false end
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if ok and type(attrs) == "table" then
        for k, v in pairs(attrs) do
            if flagKeys[compact(k)] and truthyFlag(v) then return true end
        end
    end
    local function checkContainer(container)
        if not container then return false end
        for _, c in ipairs(container:GetChildren()) do
            if c:IsA("ValueBase") and flagKeys[compact(c.Name)] and truthyFlag(c.Value) then return true end
        end
        return false
    end
    if checkContainer(inst) then return true end
    local ls = inst:FindFirstChild("leaderstats")
    return checkContainer(ls)
end

function Entities.classify(player, char)
    -- 0) Authoritative game role attribute on the Player (and character).
    local rrRole = roleFromRRRole(player) or roleFromRRRole(char)
    if rrRole then return rrRole end
    -- 1) Nametag color (fallback hint in Rob Rush).
    if char then
        local label = findNameLabel(char, player)
        if label then
            local byColor = roleFromColor(label.TextColor3)
            if byColor then return byColor end
        end
    end
    -- 2) Team color then team name.
    if player.Team then
        if not player.Neutral then
            local tc = player.Team.TeamColor and player.Team.TeamColor.Color
            local byTeamColor = roleFromColor(tc)
            if byTeamColor then return byTeamColor end
        end
        local tn = player.Team.Name
        if normContains(tn, POLICE_WORDS, 3) and not normContains(tn, CRIMINAL_WORDS, 4) then return "Police" end
        if normContains(tn, CRIMINAL_WORDS, 4) then return "Criminal" end
    end
    -- 3) Explicit role attributes / role values on player and character.
    local function inspectRoleAttrs(inst)
        if not inst then return nil end
        local ok, attrs = pcall(function() return inst:GetAttributes() end)
        if not ok or type(attrs) ~= "table" then return nil end
        for key, value in pairs(attrs) do
            local k = compact(key)
            if ROLE_VALUE_KEYS[k] or POLICE_FLAG_KEYS[k] or CRIM_FLAG_KEYS[k] then
                if type(value) == "string" then
                    if normContains(value, POLICE_WORDS, 3) and not normContains(value, CRIMINAL_WORDS, 4) then return "Police" end
                    if normContains(value, CRIMINAL_WORDS, 4) or normContains(value, { "arrested", "handcuffed", "cuffed", "wanted" }, 5) then return "Criminal" end
                end
                if (POLICE_FLAG_KEYS[k] or ROLE_VALUE_KEYS[k]) and (type(value) == "number" or type(value) == "boolean") and truthyFlag(value) and POLICE_FLAG_KEYS[k] then return "Police" end
                if (CRIM_FLAG_KEYS[k] or ROLE_VALUE_KEYS[k]) and truthyFlag(value) and CRIM_FLAG_KEYS[k] then return "Criminal" end
            end
        end
        return nil
    end
    local attrRole = inspectRoleAttrs(player) or inspectRoleAttrs(char)
    if attrRole then return attrRole end
    -- 4) CollectionService tags.
    local function inspectTags(inst)
        if not inst then return nil end
        local ok, tags = pcall(function() return CollectionService:GetTags(inst) end)
        if not ok or type(tags) ~= "table" then return nil end
        for _, tag in ipairs(tags) do
            if normContains(tag, POLICE_TAGS, 3) then return "Police" end
            if normContains(tag, CRIMINAL_TAGS, 4) then return "Criminal" end
        end
        return nil
    end
    local tagRole = inspectTags(char) or inspectTags(player)
    if tagRole then return tagRole end
    -- 5) Explicit police flags / folders / leaderstats.
    if valueFlags(player, POLICE_FLAG_KEYS) or valueFlags(char, POLICE_FLAG_KEYS) then return "Police" end
    local anc = player.Parent
    while anc and anc ~= game do
        if anc ~= Players and normContains(anc.Name, POLICE_WORDS, 4) then return "Police" end
        if anc == Players then break end
        anc = anc.Parent
    end
    -- 6) Characters standing inside a safe zone (or flagged as safe) are treated as peaceful.
    local safeAttr = false
    for _, inst in ipairs({ char, player }) do
        if inst then
            local okA, attrs = pcall(function() return inst:GetAttributes() end)
            if okA and type(attrs) == "table" then
                for key, value in pairs(attrs) do
                    local k = compact(key)
                    if (k == "insafezone" or k == "safezone" or k == "inpeacezone" or k == "peacezone") and truthyFlag(value) then
                        safeAttr = true
                        break
                    end
                end
            end
        end
        if safeAttr then break end
    end
    if safeAttr then return "Peaceful" end
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head"))
    if root and root:IsA("BasePart") and insideSafeZone(root.Position) then return "Peaceful" end
    -- 7) Criminal flags / leaderstats.
    if valueFlags(player, CRIM_FLAG_KEYS) or valueFlags(char, CRIM_FLAG_KEYS) then return "Criminal" end
    -- 8) Tools / accessories / carried items.
    if char then
        local count = 0
        for _, desc in ipairs(char:GetDescendants()) do
            count += 1
            if count > 100 then break end
            local name = desc.Name
            if desc:IsA("Tool") or desc:IsA("Accessory") or desc:IsA("Model") or desc:IsA("BillboardGui") or desc:IsA("StringValue") or desc:IsA("ObjectValue") then
                if wordListContains(name, POLICE_DESC) then return "Police" end
                if wordListContains(name, CRIMINAL_DESC) then return "Criminal" end
            end
        end
    end
    return "Peaceful"
end

function Entities.refreshRole(entry, now)
    if now < (entry.NextRole or 0) then return end
    -- Stagger classification costs across players (up to 0.25s spread), but
    -- refresh often enough that role changes (wanted/civilian) show promptly.
    entry.NextRole = now + 0.35 + (entry.RolePhase or 0)
    entry.Role = Entities.classify(entry.Player, entry.Model)
end

local function destroyEntry(entry)
    if entry.Gui then pcall(function() entry.Gui:Destroy() end) end
    if entry.Glow then pcall(function() entry.Glow:Destroy() end) end
    if entry.Tracer then pcall(function() entry.Tracer:Destroy() end) end
    State.Players[entry.Player] = nil
end

local function createPlayerEntry(player, char, hum, root)
    local layers = State.Layers
    local role = "Peaceful"
    local gui = new("Frame", {
        Name = "ESP_" .. player.Name, BackgroundTransparency = 1, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0), ZIndex = 3, Visible = false, Parent = layers.ESP,
    })
    local boxStroke = new("UIStroke", { Color = ROLE_COLORS[role], Thickness = 1.5, Transparency = 0.05, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = gui })
    local nameLabel = new("TextLabel", {
        Name = "Name", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(0, -5),
        Size = UDim2.fromOffset(220, 18), Font = Enum.Font.GothamBold, TextSize = 13.5, TextColor3 = Color3.fromRGB(255, 255, 255),
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0), TextStrokeTransparency = 0.45, Text = "", ZIndex = 5, Parent = gui,
    })
    local roleLabel = new("TextLabel", {
        Name = "Role", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 3),
        Size = UDim2.fromOffset(160, 14), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = ROLE_COLORS[role],
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0), TextStrokeTransparency = 0.5, Text = "", ZIndex = 5, Parent = gui,
    })
    local distLabel = new("TextLabel", {
        Name = "Distance", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 18),
        Size = UDim2.fromOffset(120, 14), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromRGB(225, 235, 250),
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0), TextStrokeTransparency = 0.5, Text = "", ZIndex = 5, Parent = gui,
    })
    local hBack = new("Frame", {
        Name = "HealthBack", BackgroundColor3 = Color3.fromRGB(10, 12, 18), BackgroundTransparency = 0.35,
        BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0, -5, 0, 0),
        Size = UDim2.fromOffset(4, 0), ZIndex = 4, Parent = gui,
    }, { corner(2) })
    local hFill = new("Frame", {
        Name = "HealthFill", BackgroundColor3 = Color3.fromRGB(95, 230, 145), BackgroundTransparency = 0,
        BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 1, 0), ZIndex = 5, Parent = hBack,
    }, { corner(2) })
    local glow = new("Frame", {
        Name = "ESPGlow_" .. player.Name, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
        AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2, Parent = layers.ESP,
    }, {
        new("UIStroke", { Color = ROLE_COLORS[role], Thickness = 4.5, Transparency = 0.72, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
    })
    local tracer = new("Frame", {
        Name = "Tracer_" .. player.Name, BackgroundTransparency = 0.35, BorderSizePixel = 0, Visible = false,
        ZIndex = 1, Parent = layers.Tracers,
    })
    local entry = {
        Player = player, Model = char, Humanoid = hum, Root = root,
        Name = (player.DisplayName ~= "" and player.DisplayName or player.Name),
        Role = role, Gui = gui, Glow = glow, Tracer = tracer, BoxStroke = boxStroke,
        NameLabel = nameLabel, RoleLabel = roleLabel, DistLabel = distLabel,
        HealthBack = hBack, HealthFill = hFill, NextRole = 0, Visible = false,
        RolePhase = ((player.UserId % 100) / 100) * 0.5,
    }
    State.Players[player] = entry
    return entry
end

function Entities.updatePlayers()
    Util.ensureOverlay()
    local now = os.clock()
    local seen = State.SeenPlayers
    if not seen then seen = {}; State.SeenPlayers = seen end
    table.clear(seen)
    local list = State.PlayerList
    table.clear(list)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("Head"))
            local valid = char and char:IsDescendantOf(workspace) and hum and hum.Health > 0 and root and root:IsA("BasePart")
            local entry = State.Players[player]
            if valid then
                if not entry or entry.Model ~= char or (entry.Gui and not entry.Gui.Parent) then
                    if entry then
                        pcall(function() entry.Gui:Destroy() end)
                        pcall(function() entry.Glow:Destroy() end)
                        pcall(function() entry.Tracer:Destroy() end)
                    end
                    entry = createPlayerEntry(player, char, hum, root)
                end
                entry.Model, entry.Humanoid, entry.Root = char, hum, root
                entry.Name = (player.DisplayName ~= "" and player.DisplayName or player.Name)
                Entities.refreshRole(entry, now)
                seen[player] = true
                table.insert(list, entry)
            elseif entry then
                destroyEntry(entry)
            end
        end
    end
    for player, entry in pairs(State.Players) do
        if not seen[player] then
            destroyEntry(entry)
        end
    end
end

local function roleColor(role)
    if role == "Police" then return Config.ESP.PoliceColor end
    if role == "Criminal" then return Config.ESP.CriminalColor end
    return Config.ESP.Color
end

local function roleAllowed(role)
    if role == "Police" then return Config.ESP.Police end
    if role == "Criminal" then return Config.ESP.Criminals end
    return Config.ESP.Peaceful
end

local function roleLocale(role)
    if role == "Police" then return Locale.t("role.Police") end
    if role == "Criminal" then return Locale.t("role.Criminal") end
    return Locale.t("role.Peaceful")
end
Entities.roleColor = roleColor
Entities.roleAllowed = roleAllowed
Entities.roleLocale = roleLocale

local ESP_PARTS = { "Head", "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot", "Left Leg", "Right Leg", "Left Arm", "Right Arm" }

local function buildEspKeyParts(entry)
    local parts = {}
    local model = entry.Model
    if model then
        for _, child in ipairs(model:GetChildren()) do
            if child:IsA("BasePart") then
                local n = child.Name
                if #n > 0 and (n == "Head" or n:find("Torso") or n:find("Root") or n:find("Leg") or n:find("Arm") or n == "LeftFoot" or n == "RightFoot") then
                    table.insert(parts, child)
                end
            end
        end
    end
    if #parts == 0 and entry.Root and entry.Root:IsA("BasePart") then parts[1] = entry.Root end
    entry.KeyParts = parts
    return parts
end

local function hideEspEntry(e)
    if e.Visible then e.Visible = false end
    if e.Gui and e.Gui.Visible then e.Gui.Visible = false end
    if e.Glow and e.Glow.Visible then e.Glow.Visible = false end
    if e.Tracer and e.Tracer.Visible then e.Tracer.Visible = false end
end

function Entities.renderEsp(cam, localPos)
    local esp = Config.ESP
    local layers = State.Layers
    local root = layers and layers.ESP
    local tracers = layers and layers.Tracers
    if not root or not cam then return end
    if not esp.Enabled then
        if not State.EspWasActive then return end
        State.EspWasActive = false
        for _, e in ipairs(State.PlayerList) do hideEspEntry(e) end
        return
    end
    State.EspWasActive = true
    local vp = cam.ViewportSize
    local bottomCenter = Vector2.new(vp.X * 0.5, vp.Y - 2)
    local maxDist = tonumber(esp.MaxDistance) or 1000
    local maxDist2 = maxDist * maxDist
    local showBox, showFill, showHealth = esp.Box == true, esp.Fill == true, esp.Health == true
    local showNames, showRole, showDist = esp.Names == true, esp.Role == true, esp.Distance == true
    local showGlow, showTracer = esp.Glow == true, esp.Tracer == true
    for _, e in ipairs(State.PlayerList) do
        local entryOk = e.Gui and e.Gui.Parent and e.Model and e.Model.Parent and e.Humanoid and e.Humanoid.Health > 0 and e.Root and e.Root.Parent
        local ok = false
        local role, dist, color, minX, minY, maxX, maxY
        if entryOk then
            role = e.Role or "Peaceful"
            if roleAllowed(role) then
                local rp = e.Root.Position
                local dx, dy, dz = rp.X - localPos.X, rp.Y - localPos.Y, rp.Z - localPos.Z
                local d2 = dx * dx + dy * dy + dz * dz
                if d2 <= maxDist2 then
                    local parts = e.KeyParts
                    if not parts or #parts == 0 or not parts[1] or not parts[1].Parent then
                        parts = buildEspKeyParts(e)
                    end
                    local aMinX, aMinY, aMinZ = math.huge, math.huge, math.huge
                    local aMaxX, aMaxY, aMaxZ = -math.huge, -math.huge, -math.huge
                    local gotPart = false
                    for i = 1, #parts do
                        local part = parts[i]
                        if part and part.Parent then
                            gotPart = true
                            local cf = part.CFrame
                            local sz = part.Size * 0.5
                            local rv, uv, lv = cf.RightVector, cf.UpVector, cf.LookVector
                            local ex = math.abs(rv.X) * sz.X + math.abs(uv.X) * sz.Y + math.abs(lv.X) * sz.Z
                            local ey = math.abs(rv.Y) * sz.X + math.abs(uv.Y) * sz.Y + math.abs(lv.Y) * sz.Z
                            local ez = math.abs(rv.Z) * sz.X + math.abs(uv.Z) * sz.Y + math.abs(lv.Z) * sz.Z
                            local pos = cf.Position
                            local px, py, pz = pos.X, pos.Y, pos.Z
                            if px - ex < aMinX then aMinX = px - ex end
                            if px + ex > aMaxX then aMaxX = px + ex end
                            if py - ey < aMinY then aMinY = py - ey end
                            if py + ey > aMaxY then aMaxY = py + ey end
                            if pz - ez < aMinZ then aMinZ = pz - ez end
                            if pz + ez > aMaxZ then aMaxZ = pz + ez end
                        end
                    end
                    if gotPart then
                        -- Project only the 8 corners of the combined world AABB.
                        for xi = 0, 1 do
                            local wx = xi == 0 and aMinX or aMaxX
                            for yi = 0, 1 do
                                local wy = yi == 0 and aMinY or aMaxY
                                for zi = 0, 1 do
                                    local sp, on = cam:WorldToViewportPoint(Vector3.new(wx, wy, zi == 0 and aMinZ or aMaxZ))
                                    if on and sp.Z > 0 then
                                        if not ok then
                                            ok = true
                                            minX, minY, maxX, maxY = sp.X, sp.Y, sp.X, sp.Y
                                        else
                                            if sp.X < minX then minX = sp.X end
                                            if sp.X > maxX then maxX = sp.X end
                                            if sp.Y < minY then minY = sp.Y end
                                            if sp.Y > maxY then maxY = sp.Y end
                                        end
                                    end
                                end
                            end
                        end
                        if ok then
                            dist = math.sqrt(d2)
                            color = roleColor(role)
                        end
                    end
                end
            end
        end
        if ok then
            local w = math.max(maxX - minX, 12) + 8
            local h = math.max(maxY - minY, 16) + 8
            local boxX, boxY = minX - 4, minY - 4
            local cx = (minX + maxX) * 0.5
            e.Visible = true
            local gui = e.Gui
            if not gui.Visible then gui.Visible = true end
            gui.Position = UDim2.fromOffset(boxX, boxY)
            gui.Size = UDim2.fromOffset(w, h)
            gui.BackgroundColor3 = color
            gui.BackgroundTransparency = showFill and 0.82 or 1
            e.BoxStroke.Color = color
            e.BoxStroke.Enabled = showBox
            e.BoxStroke.Thickness = 1.6
            if e.NameLabel.Visible ~= showNames then e.NameLabel.Visible = showNames end
            if showNames then
                if e.LastNameText ~= e.Name then e.LastNameText = e.Name; e.NameLabel.Text = e.Name end
                e.NameLabel.Position = UDim2.fromOffset(w * 0.5, -5)
            end
            if e.RoleLabel.Visible ~= showRole then e.RoleLabel.Visible = showRole end
            if showRole then
                local roleText = roleLocale(role)
                if e.LastRoleText ~= roleText or e.LastRoleColor ~= color then
                    e.LastRoleText, e.LastRoleColor = roleText, color
                    e.RoleLabel.Text = roleText
                    e.RoleLabel.TextColor3 = color
                end
                e.RoleLabel.Position = UDim2.new(0.5, 0, 1, 2)
            end
            if e.DistLabel.Visible ~= showDist then e.DistLabel.Visible = showDist end
            if showDist then
                local distText = string.format("%dm", math.floor(dist + 0.5))
                if e.LastDistText ~= distText then e.LastDistText = distText; e.DistLabel.Text = distText end
                e.DistLabel.Position = UDim2.new(0.5, 0, 1, showRole and 16 or 2)
            end
            if showHealth then
                local hp = math.clamp(e.Humanoid.Health / math.max(e.Humanoid.MaxHealth, 1), 0, 1)
                if not e.HealthBack.Visible then e.HealthBack.Visible = true end
                e.HealthBack.Size = UDim2.fromOffset(4, h)
                e.HealthFill.Size = UDim2.new(1, 0, hp, 0)
                e.HealthFill.BackgroundColor3 = Color3.fromRGB(235, 65, 75):Lerp(Color3.fromRGB(80, 225, 130), hp)
            elseif e.HealthBack.Visible then
                e.HealthBack.Visible = false
            end
            if showGlow then
                local glow = e.Glow
                if not glow.Visible then glow.Visible = true end
                glow.Position = UDim2.fromOffset(cx, boxY + h * 0.5)
                glow.Size = UDim2.fromOffset(w + 4, h + 4)
                if e.LastGlowColor ~= color then
                    e.LastGlowColor = color
                    local gs = glow:FindFirstChildOfClass("UIStroke")
                    if gs then gs.Color = color; gs.Transparency = 0.74 end
                end
            elseif e.Glow.Visible then
                e.Glow.Visible = false
            end
            if showTracer then
                local targetX = math.clamp(cx, 0, vp.X)
                local targetY = math.clamp(boxY, 0, vp.Y)
                Util.drawLine(e.Tracer, bottomCenter, Vector2.new(targetX, targetY), 1.4, color, 0.35)
            elseif e.Tracer.Visible then
                e.Tracer.Visible = false
            end
        else
            hideEspEntry(e)
        end
    end
end


return Entities, compact, roleAllowed, roleLocale
end)();

-- ============================================================================
-- MODULE: features/08_markers.lua
-- Resource ESP: поиск ресурсов и отрисовка маркеров.
-- ============================================================================
local Markers, MARKER_KINDS, ownedByCharacter = (function()
-- ============================================================================
-- RESOURCE ESP  (scanning + slim pill markers)
-- ============================================================================
local Markers = { Resources = {} }
local MarkerClassCache = setmetatable({}, { __mode = "k" })
local MARKER_CACHE_TTL = 45
local MARKER_KINDS = { "Resources" }
State.Markers = Markers
State.MarkerScanAt = 0
State.MarkerScan = { Active = false, Stack = nil, List = nil, Index = 0, Total = 0 }
State.MarkerAdded = {}
State.MarkerAddedList = {}
State.MarkerAddedHead = 1
State.MarkerNextFull = 0
State.MarkerNextRender = 0
State.MarkerNextCleanup = 0
State.MarkerMask = nil
State.MarkerWasActive = false
State.MarkerDescStarted = false

-- Cash classification is kept only for Auto Loot's touch fallback
-- (see features/17_interactions.lua); Cash ESP itself lives in 08_cash_esp.lua.
local CASH_WORDS = { "cash", "money", "banknote", "dollarbill", "dollar", "moneystack", "cashstack", "moneypile", "cashpile", "loosecash", "loosemoney", "droppedcash", "droppedmoney", "moneybag", "cashbag", "lootbag", "duffelbag", "duffel", "bill", "bills", "buck", "bucks", "coin", "coins", "payday", "paycheck", "stack", "налич", "деньг", "денег", "денеж", "доллар", "монет", "банкнот", "купюр", "мешокденег", "рубл" }
local RESOURCE_WORDS = { "jewel", "jewelry", "jewellery", "diamond", "diamonds", "gold", "goldbar", "necklace", "ring", "rings", "watch", "watches", "ruby", "rubies", "emerald", "sapphire", "gem", "gems", "crystal", "crystals", "artifact", "artifacts", "painting", "relic", "treasure", "valuable", "valuables", "silver", "platinum", "ingot", "ingots", "ore", "loot", "crate", "lockbox", "vault", "briefcase", "register", "stash", "package", "parcel", "reward", "supply", "airdrop", "amethyst", "topaz", "opal", "pearl", "quartz", "uranium", "plutonium", "titanium", "copper", "cobalt", "obsidian", "bullion", "nugget", "mineral", "resource", "token", "алмаз", "бриллиант", "золот", "слит", "ожерель", "кольц", "часы", "часов", "рубин", "изумруд", "сапфир", "кристалл", "артефакт", "картин", "реликви", "сокровищ", "ценност", "серебр", "платин", "руда", "лут", "сундук", "сейф", "чемодан", "посылк", "наград", "припас", "аметист", "топаз", "опал", "жемчуг", "кварц", "уран", "титан", "медь", "кобальт", "обсидиан", "минерал", "самородок", "самоцвет" }
local PICKUP_EXCLUDE = { "cashier", "cashregister", "cashmachine", "cashback", "moneytree", "billboard", "billiard", "machine", "store", "shop", "button", "frame", "icon", "sound", "particle", "effect", "spawn", "safezone", "hitbox", "objective", "teleport", "door", "prompt", "detector", "ui", "gui", "hud", "display", "sign", "label", "кассир", "касса", "банкомат", "магазин", "вывеска", "витрина", "терминал", "кнопка", "табличк" }
local AMOUNT_KEYS = { "amount", "value", "count", "price", "reward", "cash", "money", "worth", "stack", "total", "quantity", "qty", "val", "sum", "score" }
local CASH_TAGS = { "cash", "money", "cashdrop", "moneydrop", "droppedcash", "droppedmoney", "lootbag", "moneybag" }
local CASH_PRIORITY_WORDS = { "cash", "money", "banknote", "dollarbill", "dollar", "moneystack", "cashstack", "payday", "paycheck", "loosecash", "loosemoney", "droppedcash", "droppedmoney", "coin", "buck", "lootbag", "duffelbag", "duffel", "cashbag", "moneybag", "bag", "sack", "bill" }
local RESOURCE_TAGS = { "resource", "loot", "valuable", "jewel", "jewelry", "gem", "gold", "diamond", "artifact", "treasure", "collectible", "rare", "legendary", "mythic" }
local RES_ATTR_FLAGS = { resource = true, isresource = true, resourcetype = true, valuable = true, isvaluable = true, valuableitem = true, isvaluableitem = true, collectible = true, iscollectible = true, isgem = true, isgold = true, isdiamond = true, isore = true, ore = true, gem = true, gemtype = true }
local RES_ATTR_RARITY = { rarity = true, tier = true, quality = true }
local RES_ATTR_VALUES = { lootvalue = true, sellvalue = true, resourcevalue = true, resourceamount = true, valuables = true }
local RES_ATTR_COMMON = { [""] = true, ["false"] = true, none = true, ["0"] = true, ["1"] = true, common = true, basic = true, normal = true, standard = true, poor = true }

local function matchPickupWords(text, words)
    local low = Util.lowerText(text)
    if low == "" then return false end
    local packed = " " .. low:gsub("[^%w" .. NON_WORD_BYTES .. "]+", " ") .. " "
    local flat = low:gsub("[^%w" .. NON_WORD_BYTES .. "]", "")
    for _, w in ipairs(words) do
        local lw = Util.lowerText(w)
        local ww = lw:gsub("[^%w" .. NON_WORD_BYTES .. "]", "")
        if #ww >= 3 then
            if packed:find(" " .. lw .. " ", 1, true) then return true end
            if #ww >= 4 and flat:find(ww, 1, true) then return true end
        end
    end
    return false
end

local function pickupExcluded(text)
    return matchPickupWords(text, PICKUP_EXCLUDE)
end

local function tagsMatch(inst, words)
    local ok, tags = pcall(function() return CollectionService:GetTags(inst) end)
    if ok and type(tags) == "table" then
        for _, t in ipairs(tags) do
            if matchPickupWords(t, words) then return true end
        end
    end
    return false
end

local function attrMatch(inst, words)
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if ok and type(attrs) == "table" then
        for key, val in pairs(attrs) do
            if type(val) == "string" or type(val) == "boolean" then
                if matchPickupWords(tostring(key), words) or matchPickupWords(tostring(val), words) then return true end
            elseif type(val) == "number" and matchPickupWords(tostring(key), words) and val > 0 then
                return true
            end
        end
    end
    return false
end

local function resourceAttrMatch(inst)
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return false end
    for key, val in pairs(attrs) do
        local k = Util.compact(key)
        if RES_ATTR_FLAGS[k] then
            if val == true then return true end
            if type(val) == "number" and val > 0 then return true end
            if type(val) == "string" and not RES_ATTR_COMMON[Util.lowerText(val)] then return true end
        elseif RES_ATTR_RARITY[k] then
            if type(val) == "string" and not RES_ATTR_COMMON[Util.lowerText(val)] then return true end
            if type(val) == "number" and val >= 2 then return true end
        elseif RES_ATTR_VALUES[k] then
            local num = nil
            if type(val) == "number" then num = val
            elseif type(val) == "string" then num = Util.parseNumber(val) or Util.parseMoneyText(val) end
            if num and num > 0 then return true end
        end
    end
    return false
end

local function findBasePart(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst end
    if inst:IsA("Model") or inst:IsA("Tool") or inst:IsA("Accoutrement") then
        local pp = inst.PrimaryPart
        if pp and pp:IsA("BasePart") then return pp end
        local ok, p = pcall(function() return inst:FindFirstChildWhichIsA("BasePart", true) end)
        if ok and p then return p end
    end
    local anc = inst.Parent
    for _ = 1, 3 do
        if not anc or anc == workspace then break end
        if anc:IsA("BasePart") then return anc end
        anc = anc.Parent
    end
    return nil
end

local function ownedByCharacter(inst, localChar)
    if not inst then return false end
    if localChar and (inst == localChar or inst:IsDescendantOf(localChar)) then return true end
    if Util.isPlayerObject(inst) then return true end
    local anc = inst.Parent
    for _ = 1, 4 do
        if not anc or anc == workspace then break end
        if anc:IsA("Model") and Players:GetPlayerFromCharacter(anc) then return true end
        if anc.Name == "Characters" or anc.Name == "Players" then return true end
        anc = anc.Parent
    end
    return false
end

local AMOUNT_NAME_SCORES = {
    cashamount = 1, moneyamount = 1, cashvalue = 1, moneyvalue = 1, cashworth = 1, moneyworth = 1,
    totalcash = 1, totalmoney = 1, dropamount = 1, pickupamount = 1, rewardamount = 1,
    cash = 2, money = 2, stackamount = 2, stackvalue = 2, stackcount = 2, stacksize = 2, stackworth = 2,
    billvalue = 3, billcount = 3, bills = 3, stack = 3, amount = 4, worth = 4, reward = 4, price = 4,
    value = 5, total = 5, count = 6, quantity = 6, qty = 6, sum = 6, score = 7,
}
local function amountNameScore(name)
    local k = Util.compact(name)
    if k == "" or #k > 48 then return nil end
    local score = AMOUNT_NAME_SCORES[k]
    if score then return score end
    if k:find("amount", 1, true) or k:find("worth", 1, true) or k:find("reward", 1, true) or k:find("price", 1, true) then return 10 end
    if k:find("cash", 1, true) or k:find("money", 1, true) or k:find("bill", 1, true)
        or k:find("stack", 1, true) or k:find("buck", 1, true) then return 12 end
    if k:find("value", 1, true) or k:find("total", 1, true) or k:find("count", 1, true)
        or k:find("quantity", 1, true) then return 14 end
    return nil
end

local function parseAmountValue(val)
    if type(val) == "number" then
        if val > 0 and val == val and val ~= math.huge then return val end
        return nil
    end
    if type(val) == "string" then
        local s = val:gsub("<[^>]*>", " "):gsub("^%s+", ""):gsub("%s+$", "")
        if s == "" or #s > 96 then return nil end
        local num = Util.parseMoneyText(s)
        if num then return num end
        local xCount = s:match("^%s*[xX]%s*([%d][%d,%.]*%s*[KkMmBb]?)")
        if xCount then return Util.parseNumber(xCount) end
        local num2 = s:match("^%s*([%d][%d,%.]*%s*[KkMmBb]?)%s*[xX]?%s*$")
        if num2 then return Util.parseNumber(num2) end
        local low = Util.lowerText(s)
        if low:find("cash", 1, true) or low:find("money", 1, true) or low:find("amount", 1, true)
            or low:find("worth", 1, true) or low:find("reward", 1, true) or low:find("value", 1, true)
            or low:find("coin", 1, true) or low:find("dollar", 1, true) or low:find("buck", 1, true)
            or low:find("bill", 1, true) or low:find("price", 1, true)
            or low:find("налич", 1, true) or low:find("деньг", 1, true) or low:find("монет", 1, true) then
            local amt = s:match("([%d][%d,%.]*%s*[KkMmBb]?)")
            if amt then return Util.parseNumber(amt) end
        end
    end
    return nil
end

-- Returns parsed value and a priority score: lower scores win.
local function textAmountInfo(text)
    if type(text) ~= "string" then return nil, nil end
    local s = text:gsub("<[^>]*>", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if s == "" or #s > 96 then return nil, nil end
    if s:find("$", 1, true) then
        local n = Util.parseMoneyText(s)
        if n then return n, 2 end
    end
    local low = Util.lowerText(s)
    local cashWord = low:find("cash", 1, true) or low:find("money", 1, true) or low:find("bill", 1, true)
        or low:find("stack", 1, true) or low:find("buck", 1, true) or low:find("dollar", 1, true)
        or low:find("coin", 1, true) or low:find("cent", 1, true)
        or low:find("налич", 1, true) or low:find("деньг", 1, true) or low:find("денег", 1, true)
        or low:find("монет", 1, true) or low:find("рубл", 1, true) or low:find("купюр", 1, true)
    if cashWord then
        local n = Util.parseMoneyText(s) or parseAmountValue(s)
        if n then return n, 4 end
    end
    local bare = s:match("^%s*[xX×]?%s*([%d][%d,%.]*%s*[KkMmBb]?)%s*[xX×]?%s*$")
    if bare then
        local n = Util.parseNumber(bare)
        if n then return n, 12 end
    end
    -- Currency symbols / emoji around a plain number ("💵 2.5K", "1 250 ₽").
    local spaced = s
    for _ = 1, 3 do
        local collapsed = spaced:gsub("(%d)\194\160(%d%d%d)", "%1%2"):gsub("(%d) (%d%d%d)", "%1%2")
        if collapsed == spaced then break end
        spaced = collapsed
    end
    local _, tok, trail = spaced:match("^([^%w]-)([xX×]?[%d][%d,%.]*%s*[KkMmBb]?[xX×]?)([^%w]*)$")
    if tok and not (trail and trail:find("%", 1, true)) then
        local n = Util.parseMoneyText((tok:gsub("^%s+", ""):gsub("%s+$", "")))
        if n then return n, 13 end
    end
    return nil, nil
end

local function detectAmount(inst)
    local best, bestScore = nil, 1000
    local function consider(val, score)
        if val == nil or not score or score >= bestScore then return end
        local n = parseAmountValue(val)
        if n and n > 0 then best, bestScore = n, score end
    end
    local function inspectAttrs(obj, bonus)
        if not obj then return end
        local ok, attrs = pcall(function() return obj:GetAttributes() end)
        if not ok or type(attrs) ~= "table" then return end
        for k, v in pairs(attrs) do
            local score = amountNameScore(k)
            if score then consider(v, score + (bonus or 0)) end
        end
    end
    local function inspectText(obj, bonus)
        if not obj then return end
        local cls = obj.ClassName
        if cls == "ProximityPrompt" then
            for _, prop in ipairs({ "ActionText", "ObjectText" }) do
                local okT, txt = pcall(function() return obj[prop] end)
                if okT and type(txt) == "string" then
                    local n, sc = textAmountInfo(txt)
                    if n then consider(n, sc + (bonus or 0)) end
                end
            end
            return
        end
        if cls == "TextLabel" or cls == "TextButton" or cls == "TextBox" then
            local okV, txt = pcall(function() return obj.Text end)
            if okV and type(txt) == "string" then
                local n, sc = textAmountInfo(txt)
                if n then consider(n, sc + (bonus or 0)) end
            end
        end
    end
    local function inspectOne(obj, bonus, fallback)
        if not obj then return end
        inspectAttrs(obj, bonus)
        local cls = obj.ClassName
        if type(cls) == "string" and cls:sub(-5) == "Value" then
            local score = amountNameScore(obj.Name)
            local okVal, val = pcall(function() return obj.Value end)
            if okVal then
                if score then
                    consider(val, score + (bonus or 0))
                elseif fallback then
                    local n = parseAmountValue(val)
                    if n and n >= 1 then consider(n, 25) end
                end
            end
        end
        inspectText(obj, bonus)
        if fallback and type(obj.Name) == "string" then
            local n, sc = textAmountInfo(obj.Name)
            if n then consider(n, sc + (bonus or 0) + 14) end
        end
    end
    inspectOne(inst, 0, true)
    local okD, desc = pcall(function() return inst:GetDescendants() end)
    if okD and type(desc) == "table" then
        for i = 1, math.min(#desc, 140) do
            inspectOne(desc[i], 1, false)
        end
    end
    if not best then
        local anc = inst.Parent
        for _ = 1, 3 do
            if not anc or anc == workspace then break end
            inspectAttrs(anc, 2)
            local n, sc = textAmountInfo(anc.Name)
            if n then consider(n, sc + 2) end
            anc = anc.Parent
        end
        if not best then
            local n, sc = textAmountInfo(inst.Name)
            if n then consider(n, sc) end
        end
    end
    return best
end

local function bestLabelText(inst)
    if not inst then return nil end
    local hasLabel = inst:FindFirstChildWhichIsA("BillboardGui", true)
        or inst:FindFirstChildWhichIsA("SurfaceGui", true)
        or inst:FindFirstChildWhichIsA("TextLabel", true)
    if not hasLabel then return nil end
    local found, count = nil, 0
    for _, d in ipairs(inst:GetDescendants()) do
        count += 1
        if count > 140 then break end
        if d:IsA("TextLabel") and d.Text and #d.Text > 0 and #d.Text < 40 then
            local txt = d.Text:gsub("^%s+", ""):gsub("%s+$", "")
            if #txt >= 2 and not txt:match("^%d+$") then
                if matchPickupWords(txt, RESOURCE_WORDS) or txt:find("$", 1, true) then
                    found = txt
                    break
                end
                if not found then found = txt end
            end
        end
    end
    return found
end

function Markers.classify(inst, name)
    local label = name or inst.Name
    local excludedName = pickupExcluded(label)
    local cashHit = matchPickupWords(label, CASH_WORDS) or tagsMatch(inst, CASH_TAGS) or attrMatch(inst, CASH_TAGS)
    local resHit = matchPickupWords(label, RESOURCE_WORDS) or tagsMatch(inst, RESOURCE_TAGS) or attrMatch(inst, RESOURCE_TAGS) or resourceAttrMatch(inst)
    local extra = nil
    if not cashHit and not resHit then
        extra = bestLabelText(inst)
        if extra then
            cashHit = matchPickupWords(extra, CASH_WORDS)
            resHit = matchPickupWords(extra, RESOURCE_WORDS)
        end
    end
    local combined = extra and (label .. " " .. extra) or label
    local excluded = excludedName
    if not excluded then
        local anc = inst.Parent
        if anc and anc ~= workspace and pickupExcluded(anc.Name) then excluded = true end
    end
    if not cashHit and not resHit then
        local ok, attrs = pcall(function() return inst:GetAttributes() end)
        if ok and type(attrs) == "table" then
            for _, val in pairs(attrs) do
                if type(val) == "string" then
                    if not excluded and matchPickupWords(val, CASH_WORDS) then cashHit = true end
                    if matchPickupWords(val, RESOURCE_WORDS) then resHit = true end
                end
            end
        end
    end
    if not cashHit and not resHit then return nil end
    if excluded then return nil end
    if cashHit and (not resHit or matchPickupWords(combined, CASH_PRIORITY_WORDS)) then
        return "Cash"
    end
    if resHit then return "Resources" end
    return "Cash"
end

-- Resource markers are slim horizontal pills.
local MARKER_RES_H = 32

local function textCharLen(s)
    local _, count = string.gsub(s or "", "[^\128-\191]", "")
    return count
end
local function truncateText(s, maxChars)
    if textCharLen(s) <= maxChars then return s end
    local out, chars, i = {}, 0, 1
    local n = #s
    while i <= n and chars < maxChars - 1 do
        local b = string.byte(s, i)
        local step = 1
        if b >= 240 then step = 4 elseif b >= 224 then step = 3 elseif b >= 192 then step = 2 end
        out[#out + 1] = string.sub(s, i, math.min(n, i + step - 1))
        i += step
        chars += 1
    end
    out[#out + 1] = "…"
    return table.concat(out)
end
local function cleanMarkerLabel(value, maxChars)
    local s = tostring(value or "")
    s = s:gsub("<[^>]*>", " "):gsub("(%l)(%u)", "%1 %2"):gsub("[_%-]+", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if maxChars then s = truncateText(s, maxChars) end
    return s
end

-- Returns the display title and the separate amount chip text ("" hides the chip).
local function markerText(inst, amount)
    local label = bestLabelText(inst)
    local src = label or inst.Name
    local title = cleanMarkerLabel(src):gsub("%s*[xX×]%s*%d[%d,%.]*%s*$", "")
    if title == "" then title = "Resource" end
    title = truncateText(title, 20)
    local amountLabel = ""
    if amount and amount > 0 and amount < 1e9 then
        amountLabel = "×" .. Util.formatNumber(amount)
    end
    return title, amountLabel
end

local function setMarkerText(entry, inst, amount)
    entry.Text, entry.AmountLabel = markerText(inst, amount)
end

local function markerApplyStyle(entry, baseColor)
    if not entry or not baseColor then return end
    if entry.PillStroke then entry.PillStroke.Color = Util.lighten(baseColor, 0.1) end
    if entry.PillStrokeGradient then
        entry.PillStrokeGradient.Color = ColorSequence.new(Util.lighten(baseColor, 0.62), Util.darken(baseColor, 0.28))
        entry.PillStrokeGradient.Rotation = 0
    end
    if entry.PillGradient then
        entry.PillGradient.Color = ColorSequence.new(
            Color3.fromRGB(24, 29, 40):Lerp(baseColor, 0.14),
            Color3.fromRGB(8, 10, 15):Lerp(baseColor, 0.035)
        )
        entry.PillGradient.Rotation = 90
    end
    if entry.IconStroke then entry.IconStroke.Color = Util.darken(baseColor, 0.58) end
    if entry.IconGradient then
        entry.IconGradient.Color = ColorSequence.new(Util.lighten(baseColor, 0.58), Util.darken(baseColor, 0.12))
        entry.IconGradient.Rotation = 45
    end
    if entry.GemStroke then entry.GemStroke.Color = Util.lighten(baseColor, 0.72) end
    if entry.InnerStroke then entry.InnerStroke.Color = Util.lighten(baseColor, 0.86) end
    if entry.Label then entry.Label.TextColor3 = Util.lighten(baseColor, 0.88) end
    if entry.AmountChip then entry.AmountChip.BackgroundColor3 = baseColor:Lerp(Color3.fromRGB(10, 14, 22), 0.78) end
    if entry.AmountGradient then
        entry.AmountGradient.Color = ColorSequence.new(
            baseColor:Lerp(Color3.fromRGB(16, 20, 30), 0.62),
            baseColor:Lerp(Color3.fromRGB(8, 10, 16), 0.84)
        )
        entry.AmountGradient.Rotation = 90
    end
    if entry.AmountStroke then entry.AmountStroke.Color = Util.lighten(baseColor, 0.48) end
    if entry.AmountText then entry.AmountText.TextColor3 = Util.lighten(baseColor, 0.9) end
    if entry.Pointer then entry.Pointer.BackgroundColor3 = Util.darken(baseColor, 0.3) end
    if entry.PointerStroke then entry.PointerStroke.Color = Util.darken(baseColor, 0.52) end
    entry.LastBase = baseColor
end

local function markerApplyText(entry)
    if not entry then return end
    local text = entry.Text or ""
    local amount = entry.AmountLabel or ""
    if entry.Label and entry.Label.Text ~= text then entry.Label.Text = text end
    if entry.AmountText and entry.AmountText.Text ~= amount then entry.AmountText.Text = amount end
    if entry.Pill then
        local iconSlot = 26
        local iconX = 5
        local labelX = iconX + iconSlot + 7
        local textW = math.clamp(textCharLen(text) * 7.3 + 8, 20, 132)
        local hasAmount = #amount > 0
        local chipW = 0
        if hasAmount then chipW = math.clamp(textCharLen(amount) * 7.2 + 16, 30, 108) end
        local gap = hasAmount and 5 or 0
        local pillW = math.ceil(labelX + textW + gap + chipW + 9)
        local pillH = MARKER_RES_H
        entry.Pill.Size = UDim2.fromOffset(pillW, pillH)
        if entry.Shadow then entry.Shadow.Size = UDim2.fromOffset(pillW, pillH) end
        if entry.Label then
            entry.Label.Position = UDim2.new(0, labelX, 0.5, 0)
            entry.Label.Size = UDim2.fromOffset(textW, 22)
        end
        if entry.AmountChip then
            entry.AmountChip.Visible = hasAmount
            entry.AmountChip.Position = UDim2.new(0, labelX + textW + gap, 0.5, 0)
            entry.AmountChip.Size = UDim2.fromOffset(chipW, 19)
        end
        if entry.Highlight then
            local inset = math.min(16, math.floor(pillW * 0.3))
            entry.Highlight.Position = UDim2.new(0, inset, 0, 1)
            entry.Highlight.Size = UDim2.new(1, -inset * 2, 0, 1)
        end
        if entry.Pointer then entry.Pointer.Position = UDim2.new(0.5, 0, 0.5, (pillH // 2) - 2) end
    end
end

local function createMarkerGui(kind, entry)
    local layer = State.Layers and State.Layers.Markers
    if not layer then return end
    -- ---- Resource pill ------------------------------------------------------
    local h = MARKER_RES_H
    local holder = new("Frame", {
        Name = kind .. "Marker", BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(220, 36), Visible = false, ZIndex = 4, Parent = layer,
    })
    local shadow = new("Frame", {
        Name = "Shadow", BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.46, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 3), Size = UDim2.fromOffset(120, h),
        ZIndex = 4, Parent = holder,
    }, { corner(h // 2) })
    local pointer = new("Frame", {
        Name = "Pointer", BackgroundColor3 = Color3.fromRGB(120, 95, 40), BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, (h // 2) - 2), Size = UDim2.fromOffset(8, 8),
        Rotation = 45, ZIndex = 4, Parent = holder,
    }, { corner(1.5) })
    local pointerStroke = new("UIStroke", { Thickness = 1, Transparency = 0.2, Parent = pointer })
    local pill = new("Frame", {
        Name = "Pill", BackgroundColor3 = Color3.fromRGB(14, 17, 24), BackgroundTransparency = 0, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(120, h),
        ZIndex = 5, Parent = holder,
    }, { corner(h // 2) })
    local pillGradient = new("UIGradient", { Rotation = 90, Parent = pill })
    local pillStroke = new("UIStroke", { Color = Color3.fromRGB(255, 200, 70), Thickness = 1.2, Transparency = 0.04, Parent = pill })
    local pillStrokeGradient = new("UIGradient", { Rotation = 0, Parent = pillStroke })
    local highlight = new("Frame", {
        Name = "Highlight", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9, BorderSizePixel = 0,
        Position = UDim2.new(0, 14, 0, 1), Size = UDim2.new(1, -28, 0, 1), ZIndex = 6, Parent = pill,
    }, { corner(1) })
    entry.Shadow, entry.Pill, entry.PillGradient, entry.PillStroke, entry.PillStrokeGradient, entry.Pointer, entry.PointerStroke, entry.Highlight =
        shadow, pill, pillGradient, pillStroke, pillStrokeGradient, pointer, pointerStroke, highlight
    local iconWrap = new("Frame", {
        Name = "Icon", BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 5, 0.5, 0), Size = UDim2.fromOffset(26, 24), ZIndex = 6, Parent = pill,
    })
    local gem = new("Frame", {
        Name = "Gem", BackgroundColor3 = Color3.fromRGB(255, 200, 70), BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -1, 0.5, 0), Size = UDim2.fromOffset(15, 15),
        Rotation = 45, ZIndex = 7, Parent = iconWrap,
    }, { corner(2.5) })
    local gemGradient = new("UIGradient", { Rotation = 45, Parent = gem })
    local gemStroke = new("UIStroke", { Thickness = 1.2, Transparency = 0.16, Parent = gem })
    new("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.32, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.34, 0.34), Size = UDim2.fromOffset(4, 4),
        Rotation = 45, ZIndex = 8, Parent = gem,
    }, { corner(1) })
    entry.Icon = gem
    entry.IconGradient = gemGradient
    entry.GemStroke = gemStroke
    local label = new("TextLabel", {
        Name = "Label", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 38, 0.5, 0),
        Size = UDim2.fromOffset(60, 22), Font = Enum.Font.GothamBold, TextSize = 12.5,
        TextColor3 = Color3.fromRGB(235, 255, 244), TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, Text = "", ZIndex = 8, Parent = pill,
    })
    local chip = new("Frame", {
        Name = "AmountChip", BackgroundColor3 = Color3.fromRGB(40, 32, 18), BackgroundTransparency = 0, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(40, 19),
        Visible = false, ZIndex = 8, Parent = pill,
    }, { corner(9) })
    local chipGradient = new("UIGradient", { Rotation = 90, Parent = chip })
    local chipStroke = new("UIStroke", { Color = Color3.fromRGB(255, 220, 130), Thickness = 1, Transparency = 0.2, Parent = chip })
    local amountText = new("TextLabel", {
        Name = "Amount", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 0, 1, 0), Font = Enum.Font.GothamBlack, TextSize = 11.5,
        TextColor3 = Color3.fromRGB(255, 235, 180), TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "", ZIndex = 9, Parent = chip,
    })
    entry.Gui = holder
    entry.Label = label
    entry.AmountChip = chip
    entry.AmountGradient = chipGradient
    entry.AmountStroke = chipStroke
    entry.AmountText = amountText
    entry.Kind = kind
    markerApplyStyle(entry, Config.ESP.ResourceColor)
    markerApplyText(entry)
end

local function registerMarker(kind, inst, part, amount)
    local bucket = Markers[kind]
    if bucket[inst] then
        local e = bucket[inst]
        e.Part, e.Amount = part, amount
        setMarkerText(e, inst, amount)
        return e
    end
    local entry = {
        Kind = kind, Inst = inst, Part = part, Amount = amount,
        Text = "", AmountLabel = "", NextAmount = os.clock() + 1.2,
    }
    setMarkerText(entry, inst, amount)
    createMarkerGui(kind, entry)
    if not entry.Gui then return nil end
    bucket[inst] = entry
    return entry
end

local function removeMarker(kind, inst, entry)
    if entry and entry.Gui then pcall(function() entry.Gui:Destroy() end) end
    Markers[kind][inst] = nil
end

local function cleanupMarkers()
    for _, kind in ipairs(MARKER_KINDS) do
        local bucket = Markers[kind]
        for inst, entry in pairs(bucket) do
            local dead = not inst or not inst.Parent
                or not entry.Gui or not entry.Gui.Parent
                or not entry.Part or not entry.Part.Parent or not entry.Part:IsDescendantOf(workspace)
            if dead then removeMarker(kind, inst, entry) end
        end
    end
end

function Markers.cachedClassify(inst, now)
    local cached = MarkerClassCache[inst]
    if cached and now - cached.At < MARKER_CACHE_TTL then
        return cached.Kind or nil
    end
    local kind = Markers.classify(inst)
    MarkerClassCache[inst] = { At = now, Kind = kind or false }
    return kind
end

function Markers.consider(inst, localChar, now)
    if not inst or inst == workspace then return end
    local esp = Config.ESP
    if not (esp.Enabled and esp.Resources) then return end
    if ownedByCharacter(inst, localChar) then return end
    local kind = Markers.cachedClassify(inst, now)
    if kind ~= "Resources" then return end
    local anc = inst.Parent
    while anc and anc ~= workspace do
        if Markers.Resources[anc] then return end
        anc = anc.Parent
    end
    local part = findBasePart(inst)
    if not part then return end
    if inst:IsA("Model") then
        local bucket = Markers.Resources
        for otherInst, otherEntry in pairs(bucket) do
            if otherInst ~= inst and otherInst:IsDescendantOf(inst) then
                removeMarker("Resources", otherInst, otherEntry)
            end
        end
    end
    local amount = detectAmount(inst)
    registerMarker("Resources", inst, part, amount)
end

function Markers.startScan(now)
    local scan = State.MarkerScan
    scan.Stack = { workspace }
    scan.List = nil
    scan.Index = 0
    scan.Total = 0
    scan.Active = true
    State.MarkerNextFull = 0
end

function Markers.ensureDescConnection()
    if State.MarkerDescStarted then return end
    State.MarkerDescStarted = true
    Util.connect(workspace.DescendantAdded, function(inst)
        if not State.Alive then return end
        local esp = Config.ESP
        if not (esp.Enabled and esp.Resources) then return end
        if not State.MarkerWasActive then return end
        if inst:IsA("Model") or inst:IsA("BasePart") or inst:IsA("Tool") or inst:IsA("Accoutrement") then
            if not State.MarkerAdded[inst] then
                State.MarkerAdded[inst] = true
                table.insert(State.MarkerAddedList, inst)
            end
        end
    end)
end

function Markers.processBatch(now)
    local esp = Config.ESP
    if not (esp.Enabled and esp.Resources) then return end
    local localChar = Util.getLocalCharacter()
    local startT = os.clock()
    local added = State.MarkerAddedList
    local head = State.MarkerAddedHead or 1
    if head <= #added then
        local last = math.min(#added, head + 39)
        for i = head, last do
            local inst = added[i]
            if inst then
                State.MarkerAdded[inst] = nil
                Markers.consider(inst, localChar, now)
            end
            if (i - head) >= 8 and (os.clock() - startT) >= 0.0012 then
                last = i
                break
            end
        end
        if last >= #added then
            table.clear(added)
            State.MarkerAddedHead = 1
        else
            State.MarkerAddedHead = last + 1
        end
    elseif #added > 0 then
        table.clear(added)
        State.MarkerAddedHead = 1
    end
    local scan = State.MarkerScan
    if not scan.Active and now >= (State.MarkerNextFull or 0) then
        Markers.startScan(now)
    end
    if scan.Active and scan.Stack then
        local stack = scan.Stack
        local budget = 120
        local processed = 0
        local scanT = os.clock()
        while processed < budget and #stack > 0 and (processed < 8 or (os.clock() - scanT) < 0.0012) do
            local node = table.remove(stack)
            processed += 1
            if node ~= workspace then
                if node:IsA("Model") or node:IsA("BasePart") or node:IsA("Tool") or node:IsA("Accoutrement") then
                    Markers.consider(node, localChar, now)
                end
            end
            local children = node:GetChildren()
            for i = 1, #children do stack[#stack + 1] = children[i] end
        end
        if #stack == 0 then
            scan.Active, scan.Stack, scan.List, scan.Index, scan.Total = false, nil, nil, 0, 0
            State.MarkerNextFull = now + 25
        end
    end
end

function Markers.update()
    local esp = Config.ESP
    local active = esp.Enabled and esp.Resources
    if not active then
        if State.MarkerWasActive then
            State.MarkerWasActive = false
            State.MarkerMask = nil
            local scan = State.MarkerScan
            scan.Active, scan.Stack, scan.List, scan.Index, scan.Total = false, nil, nil, 0, 0
            State.MarkerNextFull = 0
            State.MarkerAdded, State.MarkerAddedList, State.MarkerAddedHead = {}, {}, 1
            for _, kind in ipairs(MARKER_KINDS) do
                local bucket = Markers[kind]
                for inst, entry in pairs(bucket) do removeMarker(kind, inst, entry) end
            end
        end
        return
    end
    local now = os.clock()
    if not State.MarkerWasActive then
        State.MarkerWasActive = true
        State.MarkerMask = nil
        State.MarkerNextFull = 0
        Markers.ensureDescConnection()
    end
    local mask = "r"
    if State.MarkerMask ~= mask then
        State.MarkerMask = mask
        local scan = State.MarkerScan
        scan.Active, scan.Stack, scan.List, scan.Index, scan.Total = false, nil, nil, 0, 0
        State.MarkerNextFull = 0
        State.MarkerAdded, State.MarkerAddedList, State.MarkerAddedHead = {}, {}, 1
    end
    Markers.processBatch(now)
    if now >= (State.MarkerNextCleanup or 0) then
        State.MarkerNextCleanup = now + 1.0
        cleanupMarkers()
    end
    if not State.Layers then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local localPos = Vector3.zero
    local root = Util.getLocalRoot()
    if root then localPos = root.Position end
    local baseColor = esp.ResourceColor
    local bucket = Markers.Resources
    for inst, entry in pairs(bucket) do
        local gui = entry.Gui
        if gui and gui.Parent and entry.Part and entry.Part.Parent then
            if now >= (entry.NextAmount or 0) then
                entry.NextAmount = now + 2.0
                local amount = detectAmount(inst)
                entry.Amount = amount
                setMarkerText(entry, inst, amount)
            end
            local pass = entry.Part:IsDescendantOf(workspace)
            if pass and entry.Inst and entry.Inst:IsDescendantOf(workspace) then
                local size = entry.Part.Size
                local world = entry.Part.Position + Vector3.new(0, math.max(size.Y * 0.5, 0.4) + 0.8, 0)
                local sp, on = cam:WorldToViewportPoint(world)
                local dist = (entry.Part.Position - localPos).Magnitude
                if on and sp.Z > 0 and dist <= esp.MaxDistance then
                    if not gui.Visible then gui.Visible = true end
                    gui.Position = UDim2.fromOffset(sp.X, sp.Y)
                    local amountLabel = entry.AmountLabel or ""
                    if entry.Label.Text ~= (entry.Text or "")
                        or (entry.AmountText and entry.AmountText.Text ~= amountLabel)
                        or (entry.AmountChip and entry.AmountChip.Visible ~= (#amountLabel > 0)) then
                        markerApplyText(entry)
                    end
                    if entry.LastBase ~= baseColor then markerApplyStyle(entry, baseColor) end
                    local fade = math.clamp(1 - dist / math.max(esp.MaxDistance, 1), 0.25, 1)
                    local tr = (1 - fade) * 0.35
                    if math.abs((entry.LastTrans or -1) - tr) > 0.01 then
                        entry.LastTrans = tr
                        if entry.Label then entry.Label.TextTransparency = tr end
                        if entry.AmountText then entry.AmountText.TextTransparency = tr end
                        if entry.AmountChip then entry.AmountChip.BackgroundTransparency = tr end
                        if entry.AmountStroke then entry.AmountStroke.Transparency = 0.2 + tr * 0.6 end
                    end
                elseif gui.Visible then
                    gui.Visible = false
                end
            elseif gui.Visible then
                gui.Visible = false
            end
        end
    end
end


return Markers, MARKER_KINDS, ownedByCharacter
end)();

-- ============================================================================
-- MODULE: features/08_cash_esp.lua
-- Level-3 Bank Cash ESP: маркер, сумма наличных и таймер респавна + RGB-контур хитбокса.
-- ============================================================================
local CashESP = (function()
local Workspace = workspace

local MONEY_IMAGE = "rbxassetid://116116759526223"

local GREEN_GRADIENT = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 170)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(220, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 100))
})

local RED_GRADIENT = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 80)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 220, 220)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 0, 50))
})

local RGB_SPEED = 0.35

local CashESP = {
    Active = false,
    Folder = nil,
    NextRgbUpdate = 0,
}
State.CashESP = CashESP

local tracked = {}
local generation = 0
local interactConnRecord = nil
local loadedNoticeShown = false

local function getAttributeRecursive(obj, attribute)
    local value = obj:GetAttribute(attribute)
    if value ~= nil then return value end

    for _, child in ipairs(obj:GetDescendants()) do
        value = child:GetAttribute(attribute)
        if value ~= nil then return value end
    end

    return nil
end

local function findInteract()
    local lootyMap = Workspace:FindFirstChild("LootyMap")
    if not lootyMap then return nil end
    return lootyMap:FindFirstChild("RRInteract")
end

local function findHitbox(obj)
    local hitbox = obj:FindFirstChild("Hitbox")
    if not hitbox then hitbox = obj:FindFirstChild("Hitbox", true) end
    if hitbox and (hitbox:IsA("BasePart") or hitbox:IsA("Model")) then
        return hitbox
    end
    return obj
end

local function rgbColor(now, offset)
    local hue = (now * RGB_SPEED + (offset or 0)) % 1
    return Color3.fromHSV(hue, 1, 1)
end

local function addESP(obj, espFolder, gen)
    if not CashESP.Active or gen ~= generation or not State.Alive then return end
    if not obj or not obj.Parent then return end
    if not obj:IsA("Model") then return end
    if obj.Name ~= "LootNode_BankCash" then return end
    if tracked[obj] then return end

    if tonumber(getAttributeRecursive(obj, "RRLevel")) ~= 3 then
        return
    end

    if not espFolder or not espFolder.Parent then return end

    local hitbox = findHitbox(obj)
    local baseColor = rgbColor(os.clock(), 0)

    -- RGB hitbox contour only: the green money chams/fill are intentionally
    -- removed (FillTransparency = 1), while the outline cycles through RGB.
    local highlight = Instance.new("Highlight")
    highlight.Name = "CashHitboxOutline"
    highlight.Adornee = hitbox
    highlight.FillColor = Color3.fromRGB(0, 0, 0)
    highlight.FillTransparency = 1
    highlight.OutlineColor = baseColor
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = espFolder

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "CashTimer"
    billboard.Adornee = obj:FindFirstChild("Hitbox") or obj
    billboard.Size = UDim2.fromOffset(150, 54)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = espFolder

    local label = Instance.new("TextLabel")
    label.Name = "CashText"
    label.Size = UDim2.new(1, 0, 0, 28)
    label.Position = UDim2.fromOffset(0, 0)
    label.BackgroundTransparency = 1
    label.Text = "$10K - $100K"
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextSize = 14
    label.TextScaled = false
    label.TextStrokeTransparency = 0.35
    label.Font = Enum.Font.GothamBold
    label.Parent = billboard

    local moneyIcon = Instance.new("ImageLabel")
    moneyIcon.Name = "MoneyIcon"
    moneyIcon.Size = UDim2.fromOffset(50, 35)
    moneyIcon.Position = UDim2.new(0.5, 0, 1, -2)
    moneyIcon.AnchorPoint = Vector2.new(0.5, 1)
    moneyIcon.BackgroundTransparency = 1
    moneyIcon.Image = MONEY_IMAGE
    moneyIcon.ImageRectOffset = Vector2.new(442, 910)
    moneyIcon.ImageRectSize = Vector2.new(118, 80)
    moneyIcon.ScaleType = Enum.ScaleType.Fit
    moneyIcon.Parent = billboard

    local gradient = Instance.new("UIGradient")
    gradient.Color = GREEN_GRADIENT
    gradient.Offset = Vector2.new(1, 0)
    gradient.Parent = label

    local tween = TweenService:Create(
        gradient,
        TweenInfo.new(
            2,
            Enum.EasingStyle.Linear,
            Enum.EasingDirection.InOut,
            -1
        ),
        {Offset = Vector2.new(-1, 0)}
    )
    tween:Play()

    local record = {
        Highlight = highlight,
        Billboard = billboard,
        Label = label,
        Gradient = gradient,
        Tween = tween,
    }
    tracked[obj] = record

    task.spawn(function()
        while CashESP.Active and gen == generation and obj.Parent do
            local emptyUntil = tonumber(
                getAttributeRecursive(obj, "RREmptyUntil")
            )

            local now = Workspace:GetServerTimeNow()

            if emptyUntil and emptyUntil > now then
                label.Text = "RESPAWN: " ..
                    math.ceil(emptyUntil - now) .. "s"
                gradient.Color = RED_GRADIENT
            else
                label.Text = "$10K - $100K"
                gradient.Color = GREEN_GRADIENT
            end

            task.wait(0.5)
        end

        pcall(function() tween:Cancel() end)
        if gen == generation and tracked[obj] == record then
            tracked[obj] = nil
        end
        if not obj.Parent then
            pcall(function() highlight:Destroy() end)
            pcall(function() billboard:Destroy() end)
        end
    end)
end

local function scan(interact, espFolder, gen)
    if not espFolder or not espFolder.Parent then return end
    for _, obj in ipairs(interact:GetDescendants()) do
        addESP(obj, espFolder, gen)
    end
end

local function connectInteract(interact, gen)
    if interactConnRecord then
        local old = interactConnRecord
        interactConnRecord = nil
        pcall(function() old.Conn:Disconnect() end)
    end
    if not interact or not CashESP.Active or gen ~= generation or not State.Alive then return end
    local conn = interact.DescendantAdded:Connect(function(obj)
        task.wait(0.3)

        if not CashESP.Active or gen ~= generation or not State.Alive then return end
        if not obj or not obj.Parent then return end
        if obj.Name == "LootNode_BankCash" then
            addESP(obj, CashESP.Folder, gen)
        elseif obj.Parent and obj.Parent.Name == "LootNode_BankCash" then
            addESP(obj.Parent, CashESP.Folder, gen)
        end
    end)
    interactConnRecord = { Conn = conn, Gen = gen }
end

function CashESP.stop()
    CashESP.Active = false
    generation += 1
    if interactConnRecord then
        local rec = interactConnRecord
        interactConnRecord = nil
        pcall(function() rec.Conn:Disconnect() end)
    end
    for obj, record in pairs(tracked) do
        if type(record) == "table" then
            if record.Tween then pcall(function() record.Tween:Cancel() end) end
        elseif typeof(record) == "Instance" then
            pcall(function() record:Cancel() end)
        end
        tracked[obj] = nil
    end
    tracked = {}
    local folder = CashESP.Folder
    CashESP.Folder = nil
    if folder then pcall(function() folder:Destroy() end) end
    local leftover = Workspace:FindFirstChild("Level3CashESP")
    if leftover then pcall(function() leftover:Destroy() end) end
end

function CashESP.start()
    if CashESP.Active then return end
    generation += 1
    local gen = generation
    CashESP.Active = true

    local old = Workspace:FindFirstChild("Level3CashESP")
    if old then pcall(function() old:Destroy() end) end

    local espFolder = Instance.new("Folder")
    espFolder.Name = "Level3CashESP"
    espFolder.Parent = Workspace
    CashESP.Folder = espFolder
    tracked = {}

    task.spawn(function()
        local interact = nil
        while CashESP.Active and gen == generation and State.Alive do
            local rr = findInteract()
            if rr ~= interact then
                interact = rr
                connectInteract(rr, gen)
                if rr then scan(rr, espFolder, gen) end
            elseif rr then
                scan(rr, espFolder, gen)
            end
            task.wait(rr and 2 or 0.25)
        end
        if interactConnRecord and interactConnRecord.Gen == gen then
            local rec = interactConnRecord
            interactConnRecord = nil
            pcall(function() rec.Conn:Disconnect() end)
        end
    end)

    if not loadedNoticeShown then
        loadedNoticeShown = true
        print("Cash ESP + Money Icon Loaded")
    end
end

function CashESP.update()
    local enabled = State.Alive and Config.ESP and Config.ESP.Cash and true or false
    if enabled then
        if not CashESP.Active then CashESP.start() end
    elseif CashESP.Active then
        CashESP.stop()
    end
    if not CashESP.Active then return end
    local now = os.clock()
    if now < (CashESP.NextRgbUpdate or 0) then return end
    -- Smooth RGB cycle at ~30 updates/sec on the hitbox Highlight outline.
    CashESP.NextRgbUpdate = now + 0.03
    local color = rgbColor(now, 0)
    for _, record in pairs(tracked) do
        if type(record) == "table" then
            local hl = record.Highlight
            if hl and hl.Parent then pcall(function() hl.OutlineColor = color end) end
        end
    end
end

return CashESP
end)();

-- ============================================================================
-- MODULE: features/09_aim.lua
-- Наведение: выбор цели, aimlock/silent aim, предсказание, FOV-круг, прицел и HUD.
-- ============================================================================
local Aim, getPlayerMouse, localVehicleModel = (function()
-- ============================================================================
-- TARGETING / AIMLOCK / SILENT AIM / HUD
-- ============================================================================
local Aim = {}
State.Hud = {}

local function getMouseLocation()
    local ok, pos = pcall(function() return UserInputService:GetMouseLocation() end)
    if ok and typeof(pos) == "Vector2" then return pos end
    return Vector2.zero
end

local function getPlayerMouse()
    if State.Mouse then return State.Mouse end
    local ok, m = pcall(function() return LocalPlayer:GetMouse() end)
    if ok and m then State.Mouse = m end
    return State.Mouse
end

local function hudLayerAlive()
    local layers = State.Layers
    local hud = State.Hud
    local hudLayer = layers and layers.HUD
    return hud and hud.Built and hudLayer and hudLayer.Parent ~= nil
        and hud.FovRing ~= nil and hud.FovRing.Parent == hudLayer
        and hud.FovStroke ~= nil and hud.FovStroke.Parent == hud.FovRing
        and hud.Crosshair ~= nil and hud.Crosshair.Parent == hudLayer
        and hud.Info ~= nil and hud.Info.Parent == hudLayer
end

function Aim.initHud()
    local overlay = Util.ensureOverlay()
    if hudLayerAlive() then return end
    -- The previous overlay may have been recreated/destroyed (e.g. PlayerGui
    -- cleanup on respawn). Destroy stale HUD frames from the old layer and
    -- rebuild on the current State.Layers so the FOV ring never stays attached
    -- to a dead ScreenGui.
    local oldHud = State.Hud
    if oldHud then
        for _, key in ipairs({ "FovRing", "Crosshair", "Info" }) do
            local inst = oldHud[key]
            if inst and inst.Parent then pcall(function() inst:Destroy() end) end
        end
    end
    local layers = State.Layers
    if not layers or not layers.HUD then return end
    local fov = new("Frame", {
        Name = "FovRing", BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 360), Visible = false, ZIndex = 2, Parent = layers.HUD,
    }, { corner(UDim.new(1, 0)) })
    local fovStroke = new("UIStroke", {
        Color = Config.Aim.TargetColor, Thickness = 1.6, Transparency = 0.45,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = fov,
    })
    local holder = new("Frame", {
        Name = "Crosshair", BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(100, 100), ZIndex = 10, Parent = layers.HUD,
    })
    local function makeLine(name)
        local f = new("Frame", {
            Name = name, BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0,
            BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 11, Parent = holder,
        })
        new("UIStroke", {
            Color = Color3.fromRGB(0, 0, 0), Thickness = 1, Transparency = 0.35,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f,
        })
        return f
    end
    local pieces = {
        Up = makeLine("Up"), Down = makeLine("Down"), Left = makeLine("Left"), Right = makeLine("Right"),
        Diag1 = makeLine("Diag1"), Diag2 = makeLine("Diag2"),
    }
    local dot = new("Frame", {
        Name = "Dot", BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4),
        ZIndex = 12, Parent = holder,
    }, { corner(3) })
    local ring = new("Frame", {
        Name = "Ring", BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(26, 26), ZIndex = 11, Parent = holder,
    }, { corner(UDim.new(1, 0)) })
    local ringStroke = new("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255), Thickness = 2, Transparency = 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring,
    })
    local info = new("TextLabel", {
        Name = "TargetInfo", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 42), Size = UDim2.fromOffset(420, 22), Font = Enum.Font.GothamBold,
        TextSize = 13.5, TextColor3 = Color3.fromRGB(255, 255, 255), TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextStrokeTransparency = 0.35, Text = "", Visible = false, ZIndex = 11, Parent = layers.HUD,
    })
    State.Hud = {
        Built = true, FovRing = fov, FovStroke = fovStroke, Crosshair = holder, Pieces = pieces,
        Dot = dot, Ring = ring, RingStroke = ringStroke, Info = info, LastStyle = nil,
    }
end

local function setPiece(piece, ox, oy, width, height, rotation)
    piece.Visible = true
    piece.AnchorPoint = Vector2.new(0.5, 0.5)
    piece.Position = UDim2.new(0.5, ox, 0.5, oy)
    piece.Size = UDim2.fromOffset(width, height)
    piece.Rotation = rotation or 0
end

local function layoutCrosshair(style)
    local hud = State.Hud
    if not hud or not hud.Crosshair then return end
    local p = hud.Pieces
    for _, piece in pairs(p) do piece.Visible = false end
    hud.Dot.Visible = false
    hud.Ring.Visible = false
    local function classic(gap, len, thick)
        setPiece(p.Up, 0, -(gap + len * 0.5), len, thick, 90)
        setPiece(p.Down, 0, gap + len * 0.5, len, thick, 90)
        setPiece(p.Left, -(gap + len * 0.5), 0, len, thick, 0)
        setPiece(p.Right, gap + len * 0.5, 0, len, thick, 0)
    end
    if style == "Dot" then
        hud.Dot.Visible = true
        hud.Dot.Size = UDim2.fromOffset(5, 5)
    elseif style == "Ring" then
        hud.Ring.Visible = true
        hud.Ring.Size = UDim2.fromOffset(28, 28)
        hud.Dot.Visible = true
        hud.Dot.Size = UDim2.fromOffset(3, 3)
    elseif style == "Hybrid" then
        classic(6, 8, 2)
        hud.Dot.Visible = true
        hud.Dot.Size = UDim2.fromOffset(3, 3)
    elseif style == "Sniper" then
        classic(18, 14, 1.5)
        hud.Dot.Visible = true
        hud.Dot.Size = UDim2.fromOffset(2, 2)
    elseif style == "X" then
        setPiece(p.Diag1, 0, 0, 12, 2, 45)
        setPiece(p.Diag2, 0, 0, 12, 2, -45)
        hud.Dot.Visible = true
        hud.Dot.Size = UDim2.fromOffset(2, 2)
    else
        classic(8, 9, 2)
    end
    hud.LastStyle = style
end

function Aim.getVehicleInfo(entry)
    local now = os.clock()
    if entry.NextSeatCheck and now < entry.NextSeatCheck then
        return entry.Seated, entry.SeatPart, entry.Vehicle
    end
    entry.NextSeatCheck = now + 0.2
    local seated, seat = false, nil
    local hum, root = entry.Humanoid, entry.Root
    if hum then
        local okS, s = pcall(function() return hum.Sit end)
        if okS and s then seated = true end
        local okP, sp = pcall(function() return hum.SeatPart end)
        if okP and sp and sp:IsA("BasePart") then
            seated = true
            seat = sp
        end
    end
    local char = entry.Model
    if char then
        local attrSeat = Util.attrValue(char, { "seated", "invehicle", "isinvehicle", "invehicle", "driving", "isriding", "vehicle" })
        if attrSeat and attrSeat ~= false and tostring(attrSeat) ~= "" and tostring(attrSeat) ~= "false" then
            -- Only treat as seated if an actual seat/vehicle part can be confirmed or Sit is true.
            if not seat and root then
                local okC, parts = pcall(function() return root:GetConnectedParts(true) end)
                if okC and type(parts) == "table" then
                    for _, p in ipairs(parts) do
                        if p ~= root and (p:IsA("Seat") or p:IsA("VehicleSeat")) then seat = p; seated = true; break end
                    end
                end
            end
        end
    end
    if not seat and root and (seated or (char and char:FindFirstChild("SeatWeld"))) then
        local okC, parts = pcall(function() return root:GetConnectedParts(true) end)
        if okC and type(parts) == "table" then
            for _, p in ipairs(parts) do
                if p ~= root and (p:IsA("Seat") or p:IsA("VehicleSeat")) then seat = p; seated = true; break end
            end
        end
    end
    local vehicle = nil
    if seat then
        local anc = seat.Parent
        while anc and anc ~= workspace do
            if anc:IsA("Model") then vehicle = anc; break end
            anc = anc.Parent
        end
        if not vehicle then vehicle = seat end
    end
    entry.Seated, entry.SeatPart, entry.Vehicle = seated, seat, vehicle
    return seated, seat, vehicle
end

-- Rob Rush characters expose real hitboxes (Hitbox_Chest / Hitbox_Belly /
-- Hitbox_Legs / RRHitHead) in addition to classic R6/R15 limb names. Prefer
-- the game hitboxes so Silent Aim targets an occupant part that CarHit.cast
-- actually tests (it skips HumanoidRootPart and targets the occupant's other
-- BaseParts).
local AIM_HEAD = { "RRHitHead", "Head", "Hitbox_Chest" }
local AIM_BODY = { "Hitbox_Chest", "UpperTorso", "Torso", "Hitbox_Belly", "LowerTorso", "RootPart", "HumanoidRootPart", "Head", "RRHitHead" }
local AIM_LEGS = { "Hitbox_Legs", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot", "Left Leg", "Right Leg", "Hitbox_Belly", "Hitbox_Chest" }
local AIM_CLOSEST = { "Hitbox_Chest", "RRHitHead", "Head", "Hitbox_Belly", "Hitbox_Legs", "RootPart", "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot" }

local function characterPart(model, name)
    if not model then return nil end
    local p = model:FindFirstChild(name)
    if p and p:IsA("BasePart") then return p end
    return nil
end

-- Best fallback occupant part (never the seat and never HumanoidRootPart,
-- because CarHit's occupant raycast explicitly omits HumanoidRootPart).
local function occupantHitboxPart(model)
    if not model then return nil end
    for _, name in ipairs({ "Hitbox_Chest", "Hitbox_Belly", "RRHitHead", "Hitbox_Legs", "RootPart", "Head", "UpperTorso", "Torso", "LowerTorso" }) do
        local p = characterPart(model, name)
        if p then return p end
    end
    for _, child in ipairs(model:GetChildren()) do
        if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then return child end
    end
    return nil
end

function Aim.resolvePart(entry, cam, center)
    local model = entry.Model
    if not model or not model.Parent then return nil end
    local seats = Aim.getVehicleInfo(entry)
    local seat = entry.SeatPart
    local chosenPart, chosenPos = nil, nil
    local list
    local mode = Config.Aim.Part
    if mode == "Body" then list = AIM_BODY
    elseif mode == "Legs" then list = AIM_LEGS
    elseif mode == "Closest" then list = AIM_CLOSEST
    else list = AIM_HEAD end
    if mode == "Closest" then
        local best = math.huge
        for _, name in ipairs(list) do
            local p = characterPart(model, name)
            if p then
                local pos = p.Position
                local sp, on = cam:WorldToViewportPoint(pos)
                if on and sp.Z > 0 then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < best then
                        best = d; chosenPart = p; chosenPos = pos
                    end
                elseif not chosenPart then
                    chosenPart, chosenPos = p, pos
                end
            end
        end
    else
        for _, name in ipairs(list) do
            local p = characterPart(model, name)
            if p then chosenPart, chosenPos = p, p.Position; break end
        end
    end
    if not chosenPart then
        -- Seated / streamed-out characters can temporarily lack limb parts;
        -- fall back to an occupant hitbox (NOT the seat itself, which would
        -- make shots hit the car hull and miss the seated player).
        local hitbox = occupantHitboxPart(model)
        if hitbox then
            chosenPart, chosenPos = hitbox, hitbox.Position
        elseif entry.Root and entry.Root.Parent then
            chosenPart = entry.Root
            chosenPos = entry.Root.Position + Vector3.new(0, 1.4, 0)
        elseif seat and seat.Parent then
            chosenPart = seat
            chosenPos = seat.Position + Vector3.new(0, 2.6, 0)
        else
            return nil
        end
    end
    -- Prediction (works for seated / in-vehicle targets by reading vehicle assembly velocity).
    if Config.Aim.Prediction then
        local t = math.clamp((tonumber(Config.Aim.PredictionTime) or 0) / 1000, 0, 0.5)
        if t > 0 then
            local vel = Vector3.zero
            if chosenPart and chosenPart.Parent then
                local okV, v = pcall(function() return chosenPart.AssemblyLinearVelocity end)
                if okV and typeof(v) == "Vector3" then vel = v end
            end
            if entry.Root and entry.Root.Parent then
                local okV, v = pcall(function() return entry.Root.AssemblyLinearVelocity end)
                if okV and typeof(v) == "Vector3" and v.Magnitude > vel.Magnitude then vel = v end
            end
            if seat and seat.Parent then
                local okV, v = pcall(function() return seat.AssemblyLinearVelocity end)
                if okV and typeof(v) == "Vector3" and v.Magnitude > vel.Magnitude then vel = v end
            end
            chosenPos += vel * t
        end
    end
    return chosenPart, chosenPos, seats, seat, entry.Vehicle
end

local function targetVisible(entry, aimPos, vehicle, localChar, localVehicle)
    if not Config.Aim.VisibleCheck then return true end
    -- Silent aim is a wallbang by design: requiring line of sight made it drop
    -- every target behind a wall or a parked car. Aimlock keeps the check.
    if Config.Aim.Silent then return true end
    if entry.Seated then return true end -- never reject in-vehicle targets because of vehicle geometry
    -- Mid-jump the camera/character offsets shift every frame and strict
    -- line-of-sight can drop the target for a frame; silent aim must keep working.
    if State.Airborne and Config.Aim.Silent then return true end
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local origin = cam.CFrame.Position
    local filter = {}
    if localChar then table.insert(filter, localChar) end
    if localVehicle and localVehicle ~= localChar then table.insert(filter, localVehicle) end
    -- Ignore anything parented to the camera (viewmodels, first-person arms).
    pcall(function()
        for _, child in ipairs(cam:GetChildren()) do
            if child:IsA("Instance") and not table.find(filter, child) then table.insert(filter, child) end
        end
    end)
    -- Silent aim shoots through vehicles, so cars must not block line of sight.
    if Config.Aim.Silent or Config.Rage.AutoFire or Config.Rage.Trigger then
        local vehParts = State.VehicleExcludes
        if vehParts then
            for i = 1, #vehParts do table.insert(filter, vehParts[i]) end
        end
    end
    -- The target itself is intentionally NOT filtered out: the ray must be
    -- allowed to hit the target's model, and only world geometry in front of
    -- it should count as blocking.
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = filter
    params.IgnoreWater = true
    pcall(function() params.RespectCanCollide = true end)
    local prev = State.SilentRayBypass
    State.SilentRayBypass = true
    local ok, result = pcall(function() return workspace:Raycast(origin, aimPos - origin, params) end)
    State.SilentRayBypass = prev
    if not ok or not result then return true end
    local hit = result.Instance
    if not hit then return true end
    if hit == entry.Model or hit:IsDescendantOf(entry.Model) then return true end
    -- Cars never block a silent shot: ignore every vehicle part, including a
    -- car that was just spawned and is not in the registry yet.
    if (Config.Aim.Silent or Config.Rage.AutoFire or Config.Rage.Trigger) and State.isVehiclePart and State.isVehiclePart(hit) then
        return true
    end
    -- Never treat the local player's own character/vehicle as a blocker.
    if localChar and (hit == localChar or hit:IsDescendantOf(localChar)) then return true end
    if localVehicle and (hit == localVehicle or hit:IsDescendantOf(localVehicle)) then return true end
    return false
end

-- Pick the aim part for an entry and verify line of sight. If the configured
-- part is hidden behind cover, fall back to the other body parts (like the
-- original script did) so a target peeking out with only a limb/torso stays
-- targetable instead of being dropped completely.
local function resolveAimTarget(entry, cam, center, localChar, lVehicle)
    local part, aimPos, seated, seat, vehicle = Aim.resolvePart(entry, cam, center)
    if not part or not aimPos then return nil end
    if targetVisible(entry, aimPos, vehicle, localChar, lVehicle) then
        return part, aimPos, seated, seat, vehicle
    end
    local model = entry.Model
    local tried = { [part] = true }
    for _, name in ipairs(AIM_CLOSEST) do
        local p = characterPart(model, name)
        if p and not tried[p] then
            tried[p] = true
            local pos = p.Position
            if Config.Aim.Prediction then
                local t = math.clamp((tonumber(Config.Aim.PredictionTime) or 0) / 1000, 0, 0.5)
                if t > 0 then
                    local okV, v = pcall(function() return p.AssemblyLinearVelocity end)
                    if okV and typeof(v) == "Vector3" then pos += v * t end
                end
            end
            if targetVisible(entry, pos, vehicle, localChar, lVehicle) then
                return p, pos, seated, seat, vehicle
            end
        end
    end
    return nil
end

local function localVehicleModel(localChar)
    if not localChar then return nil end
    local hum = localChar:FindFirstChildOfClass("Humanoid")
    if not hum then return nil end
    local okS, sit = pcall(function() return hum.Sit end)
    if not okS or not sit then return nil end
    local okP, seat = pcall(function() return hum.SeatPart end)
    if not okP or not seat then return nil end
    local anc = seat.Parent
    while anc and anc ~= workspace do
        if anc:IsA("Model") then return anc end
        anc = anc.Parent
    end
    return seat
end

local function collectTargetVehicleExcludes(list, vehicle, aimPart, targetModel)
    if not vehicle or vehicle == workspace then return end
    local function add(inst)
        if inst and inst ~= workspace and not table.find(list, inst) then table.insert(list, inst) end
    end
    local okA, isPart = pcall(function() return vehicle:IsA("BasePart") end)
    if okA and isPart then
        if vehicle ~= aimPart then add(vehicle) end
        return
    end
    local aimInside = false
    if aimPart then pcall(function() aimInside = aimPart == vehicle or aimPart:IsDescendantOf(vehicle) end) end
    local modelInside = false
    if targetModel and targetModel ~= vehicle then
        pcall(function() modelInside = targetModel:IsDescendantOf(vehicle) end)
    end
    if aimInside or modelInside then
        -- The target is parented inside the vehicle model: exclude the other
        -- parts only, never the target's own limbs.
        local okD, desc = pcall(function() return vehicle:GetDescendants() end)
        if okD and type(desc) == "table" then
            for _, d in ipairs(desc) do
                local okP, isPartD = pcall(function() return d:IsA("BasePart") end)
                if okP and isPartD then
                    local skip = d == aimPart
                    if not skip and targetModel then
                        local okT, inTarget = pcall(function() return d:IsDescendantOf(targetModel) end)
                        if okT and inTarget then skip = true end
                    end
                    if not skip then add(d) end
                end
            end
        end
    else
        add(vehicle)
    end
end

-- Vehicle registry: collects vehicle roots (whole models when possible, loose
-- parts for plain seats) so silent aim can shoot through cars. Excluding one
-- model instance is much cheaper and safer than excluding thousands of parts.
State.VehicleSeats = {}
State.VehicleExcludes = {}
State.VehicleSet = {}
State.VehicleRefreshAt = 0
State.VehicleScanStack = nil
State.VehicleRegistryStarted = false
local VEHICLE_NAME_WORDS = { "car", "vehicle", "truck", "van", "bus", "bike", "moto", "boat", "ship", "heli", "plane", "jet", "tank", "kart", "atv", "suv", "pickup", "sedan", "taxi", "coupe", "racer" }
local function vehiclePartAnchored(p)
    local ok, a = pcall(function() return p.Anchored end)
    return ok and a == true
end
local function isCharacterPart(p)
    if not p then return false end
    local anc = p
    for _ = 1, 6 do
        anc = anc.Parent
        if not anc or anc == workspace then break end
        if anc:IsA("Model") then
            local okH, h = pcall(function() return anc:FindFirstChildOfClass("Humanoid") end)
            if okH and h then return true end
            local okP, plr = pcall(function() return Players:GetPlayerFromCharacter(anc) end)
            if okP and plr then return true end
        end
    end
    return false
end
local function vehicleNameLike(model)
    if not model then return false end
    local name = string.lower(model.Name or "")
    for _, word in ipairs(VEHICLE_NAME_WORDS) do
        if string.find(name, word, 1, true) then return true end
    end
    return false
end
local function modelHasPlayerCharacter(model)
    if not model then return false end
    local okH, hum = pcall(function() return model:FindFirstChildWhichIsA("Humanoid", true) end)
    if not okH or not hum then return false end
    local cur = hum.Parent
    while cur and cur ~= workspace do
        if cur:IsA("Model") then
            local okP, plr = pcall(function() return Players:GetPlayerFromCharacter(cur) end)
            if okP and plr then return true end
        end
        if cur == model then break end
        cur = cur.Parent
    end
    return false
end
local function addVehicleRoot(inst, out, seen)
    if not inst or not inst.Parent or seen[inst] then return end
    local okP, isPart = pcall(function() return inst:IsA("BasePart") end)
    local okM, isModel = pcall(function() return inst:IsA("Model") end)
    if not (okP and isPart) and not (okM and isModel) then return end
    if isCharacterPart(inst) then return end
    if isModel and modelHasPlayerCharacter(inst) then return end
    seen[inst] = true
    out[#out + 1] = inst
end
local function addSeatVehicleParts(seat, out, seen)
    if not seat or not seat.Parent then return end
    local okVS, isVehicleSeat = pcall(function() return seat:IsA("VehicleSeat") end)
    isVehicleSeat = okVS and isVehicleSeat == true
    local model = nil
    local anc = seat.Parent
    while anc and anc ~= workspace do
        if anc:IsA("Model") then model = anc; break end
        anc = anc.Parent
    end
    if model and model ~= workspace and not isCharacterPart(model) then
        local okD, descCount = pcall(function() return #model:GetDescendants() end)
        local smallEnough = okD and descCount <= 900
        local looksVehicle = isVehicleSeat or vehicleNameLike(model)
        if not looksVehicle and smallEnough then
            local okV, vs = pcall(function() return model:FindFirstChildWhichIsA("VehicleSeat", true) end)
            looksVehicle = okV and vs ~= nil
        end
        if smallEnough and looksVehicle and not modelHasPlayerCharacter(model) then
            addVehicleRoot(model, out, seen)
            return
        end
    end
    -- Plain Seat or oversized / character-containing model: only the seat and
    -- its welded assembly parts.
    addVehicleRoot(seat, out, seen)
    local okC, conn = pcall(function() return seat:GetConnectedParts(true) end)
    if okC and type(conn) == "table" then
        for i = 1, math.min(#conn, 160) do
            local p = conn[i]
            if p ~= seat then
                local anchored = vehiclePartAnchored(p)
                if isVehicleSeat or not anchored then addVehicleRoot(p, out, seen) end
            end
        end
    end
end
local function isVehiclePart(part)
    if not part then return false end
    local set = State.VehicleSet
    if set and set[part] then return true end
    if isCharacterPart(part) then return false end
    local anc = part.Parent
    for _ = 1, 6 do
        if not anc or anc == workspace then break end
        if set and set[anc] then return true end
        anc = anc.Parent
    end
    -- Dynamic fallback for freshly spawned cars: same assembly as a VehicleSeat.
    local okC, conn = pcall(function() return part:GetConnectedParts(true) end)
    if okC and type(conn) == "table" then
        for i = 1, math.min(#conn, 120) do
            local c = conn[i]
            local okV, vs = pcall(function() return c:IsA("VehicleSeat") end)
            if okV and vs then return true end
        end
    end
    -- Compact ancestor model that directly owns a VehicleSeat. Direct-child
    -- lookup only: this runs inside line-of-sight checks, so it must stay cheap
    -- even when the ray hits a large map model.
    local model = part.Parent
    while model and model ~= workspace and not model:IsA("Model") do model = model.Parent end
    if model and model ~= workspace then
        if vehicleNameLike(model) then return true end
        local okVS, vs = pcall(function() return model:FindFirstChildWhichIsA("VehicleSeat", false) end)
        if okVS and vs then return true end
    end
    return false
end
State.isVehiclePart = isVehiclePart
local function ensureVehicleRegistry()
    if State.VehicleRegistryStarted then return end
    State.VehicleRegistryStarted = true
    State.VehicleScanStack = { workspace }
    Util.connect(workspace.DescendantAdded, function(inst)
        if not State.Alive then return end
        local cls = inst.ClassName
        if cls == "VehicleSeat" or cls == "Seat" then State.VehicleSeats[inst] = true end
    end)
end
function Aim.stepVehicleRegistry(now)
    ensureVehicleRegistry()
    local stack = State.VehicleScanStack
    if stack then
        local processed = 0
        while #stack > 0 and processed < 220 do
            local node = table.remove(stack)
            processed += 1
            if node ~= workspace then
                local cls = node.ClassName
                if cls == "VehicleSeat" or cls == "Seat" then State.VehicleSeats[node] = true end
            end
            local okC, children = pcall(function() return node:GetChildren() end)
            if okC and type(children) == "table" then
                for i = 1, #children do stack[#stack + 1] = children[i] end
            end
        end
        if #stack == 0 then State.VehicleScanStack = nil end
    end
    if now < (State.VehicleRefreshAt or 0) then return end
    State.VehicleRefreshAt = now + 0.5
    local out, seen = {}, {}
    local MAX_VEHICLE_ROOTS = 160
    local function addSeatOrVehicle(seatOrModel)
        if not seatOrModel or not seatOrModel.Parent or #out >= MAX_VEHICLE_ROOTS then return end
        local okP, isPart = pcall(function() return seatOrModel:IsA("BasePart") end)
        if okP and isPart then
            pcall(addSeatVehicleParts, seatOrModel, out, seen)
        else
            pcall(addVehicleRoot, seatOrModel, out, seen)
        end
    end
    -- Occupied vehicles first so moving cars always make the exclude list.
    for _, entry in ipairs(State.PlayerList) do
        if #out >= MAX_VEHICLE_ROOTS then break end
        local sp = entry.SeatPart
        if sp and sp.Parent and not seen[sp] then
            pcall(addSeatVehicleParts, sp, out, seen)
        elseif entry.Vehicle and entry.Vehicle.Parent then
            addSeatOrVehicle(entry.Vehicle)
        end
    end
    local localChar = Util.getLocalCharacter()
    local localVeh = localVehicleModel(localChar)
    if localVeh and localVeh.Parent and #out < MAX_VEHICLE_ROOTS then addSeatOrVehicle(localVeh) end
    local seats = State.VehicleSeats
    for seat in pairs(seats) do
        if not seat.Parent then
            seats[seat] = nil
        elseif #out < MAX_VEHICLE_ROOTS and not seen[seat] then
            pcall(addSeatVehicleParts, seat, out, seen)
        end
    end
    State.VehicleExcludes = out
    local set = State.VehicleSet
    if not set then set = {}; State.VehicleSet = set end
    table.clear(set)
    for i = 1, #out do set[out[i]] = true end
end

function Aim.isTargetEntry(entry)
    return entry and entry.Model and entry.Model:IsDescendantOf(workspace) and entry.Humanoid and entry.Humanoid.Health > 0 and entry.Root and entry.Root.Parent
end

function Aim.roleAllowed(role)
    if role == "Police" then return Config.Aim.Police end
    if role == "Criminal" then return Config.Aim.Criminals end
    return Config.Aim.Peaceful
end

local function targetKnocked(hum)
    if not Config.Aim.NoKnockout then return false end
    if hum.PlatformStand then return true end
    local ok, st = pcall(function() return hum:GetState() end)
    return ok and st == Enum.HumanoidStateType.Physics
end

local TARGET_CACHE_TTL = 0.08
function Aim.findBestTarget(cam, center, radius)
    if radius <= 0 then return nil end
    local now = os.clock()
    local localRoot = Util.getLocalRoot()
    local localHum = Util.getLocalHumanoid()
    if not localRoot or not localHum then return nil end
    local localPos = localRoot.Position
    local localChar = Util.getLocalCharacter()
    local lVehicle = localVehicleModel(localChar)
    local maxDist = Config.Aim.MaxDistance

    -- Sticky target: keep the current target until the cache expires or it
    -- becomes invalid, but refresh its position every frame so aimlock stays
    -- smooth and silent aim tracks moving / in-vehicle targets accurately.
    local cached = State.Target
    if cached and now < (State.TargetValidAt or 0) and Aim.isTargetEntry(cached) then
        local hum = cached.Humanoid
        if Aim.roleAllowed(cached.Role or "Peaceful") and hum.Health > 0 and not targetKnocked(hum) then
            local dist = (cached.Root.Position - localPos).Magnitude
            if dist <= maxDist then
                local part, aimPos, seated, seat, vehicle = resolveAimTarget(cached, cam, center, localChar, lVehicle)
                if part and aimPos then
                    local sp, on = cam:WorldToViewportPoint(aimPos)
                    if on and sp.Z > 0 then
                        local screen = Vector2.new(sp.X, sp.Y)
                        local screenDist = (screen - center).Magnitude
                        if screenDist <= radius then
                            State.TargetVehicle = vehicle
                            State.TargetScreen, State.TargetDist = screen, dist
                            return cached, part, aimPos, screenDist, seated, screen, dist
                        end
                    end
                end
            end
        end
        State.TargetValidAt = 0
    end

    State.TargetValidAt = now + TARGET_CACHE_TTL
    local bestEntry, bestPart, bestPos, bestScreen, bestDist, bestScreenDist, bestSeated, bestVehicle = nil, nil, nil, nil, nil, nil, nil, nil
    local bestScore = math.huge
    local priority = Config.Aim.Priority
    for _, entry in ipairs(State.PlayerList) do
        local skip = not Aim.isTargetEntry(entry)
        local role = entry.Role or "Peaceful"
        if not skip and not Aim.roleAllowed(role) then skip = true end
        local dist, hum
        if not skip then
            hum = entry.Humanoid
            if hum.Health <= 0 or targetKnocked(hum) then skip = true end
        end
        if not skip then
            dist = (entry.Root.Position - localPos).Magnitude
            if dist > maxDist then skip = true end
        end
        if not skip then
            local part, aimPos, seated, seat, vehicle = resolveAimTarget(entry, cam, center, localChar, lVehicle)
            if part and aimPos then
                local sp, on = cam:WorldToViewportPoint(aimPos)
                if on and sp.Z > 0 then
                    local screen = Vector2.new(sp.X, sp.Y)
                    local screenDist = (screen - center).Magnitude
                    if screenDist <= radius then
                        local score
                        if priority == "Distance" then score = dist
                        elseif priority == "Low HP" then score = hum.Health
                        else score = screenDist end
                        if score < bestScore then
                            bestScore = score
                            bestEntry, bestPart, bestPos, bestScreen, bestDist, bestScreenDist, bestSeated, bestVehicle = entry, part, aimPos, screen, dist, screenDist, seated, vehicle
                        end
                    end
                end
            end
        end
    end
    State.TargetVehicle = bestVehicle
    State.TargetScreen, State.TargetDist = bestScreen, bestDist
    return bestEntry, bestPart, bestPos, bestScreenDist, bestSeated, bestScreen, bestDist
end

State.SilentRestoreCam = nil
State.SilentRestoreCF = nil
State.SilentFlashToken = 0
function State.SilentRestore()
    -- Silent aim no longer moves the camera: moving it made the camera drift
    -- and vehicles whose steering reads the camera could flip. Shots are
    -- redirected by the mouse / raycast hooks instead.
    State.SilentRestoreCam, State.SilentRestoreCF = nil, nil
    State.SilentFlashToken = (State.SilentFlashToken or 0) + 1
    State.NoRecoilLastCF = nil
end
-- Opens the redirect window for a shot. The camera is deliberately left
-- untouched so the view stays stable and sitting in a car can never spin it.
function State.SilentFlash(keepCamera)
    if not State.Alive then return false end
    local part, pos = State.SilentPart, State.SilentPos
    if not part or not part.Parent or not pos then return false end
    local now = os.clock()
    State.RedirectUntil = math.max(State.RedirectUntil or 0, now + 0.18)
    return true
end

local function updateHighlight(entry)
    local aim = Config.Aim
    local hasTarget = entry and entry.Model and entry.Model.Parent and aim.HighlightTarget
    local hl = State.Highlight
    if hl and not hl.Parent then
        State.Highlight, hl = nil, nil
    end
    if not hl and hasTarget then
        local ok, inst = pcall(function() return Instance.new("Highlight") end)
        if ok and inst then
            hl = inst
            hl.Name = "RWEESNE_TargetHighlight"
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.FillTransparency = 0.72
            hl.OutlineTransparency = 0
            pcall(function() hl.Parent = workspace end)
            State.Highlight = hl
        end
    end
    if not hl then return end
    if hasTarget then
        local ok = pcall(function()
            hl.Adornee = entry.Model
            hl.FillColor = aim.TargetColor
            hl.OutlineColor = Util.lighten(aim.TargetColor, 0.35)
            hl.Enabled = true
        end)
        if not ok then pcall(function() hl.Enabled = false; hl.Adornee = nil end) end
    else
        pcall(function()
            hl.Enabled = false
            hl.Adornee = nil
        end)
    end
end

local function updateCrosshairHud(cam, center, hasTarget)
    local hud = State.Hud
    if not hud or not hud.Built or not hud.FovRing or not hud.FovRing.Parent then
        Aim.initHud()
        hud = State.Hud
        if not hud or not hud.Built or not hud.FovRing or not hud.FovRing.Parent then return end
    end
    local aim = Config.Aim
    local rage = Config.Rage
    local hide = State.MenuOpen or Util.isTyping()
    local any = (aim.Enabled or aim.Silent or rage.Trigger or rage.AutoFire)
    local fovOn = aim.ShowFov and (aim.Enabled or aim.Silent or rage.AutoFire) and not hide
    -- Always assign visibility instead of relying on a cached flag: another
    -- overlay rebuild or hidden frame must never leave the ring stuck invisible.
    if hud.LastFovOn ~= fovOn then
        hud.LastFovOn = fovOn
    end
    if hud.FovRing.Visible ~= fovOn then
        hud.FovRing.Visible = fovOn
    end
    if fovOn then
        local r = math.clamp(tonumber(aim.Fov) or 180, 20, 2000)
        local cx, cy = center.X, center.Y
        if hud.LastFovR ~= r then
            hud.LastFovR = r
            hud.FovRing.Size = UDim2.fromOffset(r * 2, r * 2)
        end
        if hud.LastFovX ~= cx or hud.LastFovY ~= cy then
            hud.LastFovX, hud.LastFovY = cx, cy
            hud.FovRing.Position = UDim2.fromOffset(cx, cy)
        end
        local tc = aim.TargetColor
        if hud.LastFovColor ~= tc then
            hud.LastFovColor = tc
            hud.FovStroke.Color = tc
            if hud.FovStroke.Transparency ~= 0.5 then hud.FovStroke.Transparency = 0.5 end
            if hud.FovStroke.Thickness ~= 1.5 then hud.FovStroke.Thickness = 1.5 end
        end
    end
    local crossOn = aim.Crosshair and not hide
    if hud.LastCrossOn ~= crossOn then
        hud.LastCrossOn = crossOn
    end
    if hud.Crosshair.Visible ~= crossOn then
        hud.Crosshair.Visible = crossOn
    end
    if crossOn then
        if hud.LastCrossX ~= center.X or hud.LastCrossY ~= center.Y then
            hud.LastCrossX, hud.LastCrossY = center.X, center.Y
            hud.Crosshair.Position = UDim2.fromOffset(center.X, center.Y)
        end
        if hud.LastStyle ~= aim.CrosshairStyle then layoutCrosshair(aim.CrosshairStyle) end
        local color = aim.CrosshairColor
        if hud.LastCrossColor ~= color then
            hud.LastCrossColor = color
            for _, piece in pairs(hud.Pieces) do
                piece.BackgroundColor3 = color
            end
            hud.Dot.BackgroundColor3 = color
            hud.RingStroke.Color = color
        end
    end
    local infoOn = aim.ShowMeters and hasTarget and State.Target and not hide and any
    if hud.LastInfoOn ~= infoOn then
        hud.LastInfoOn = infoOn
        hud.Info.Visible = infoOn
    end
    if infoOn then
        local e = State.Target
        local role = e.Role or "Peaceful"
        local txt = string.format("%s: %s  •  %dm  •  %s", Locale.t("hud.target"), tostring(e.Name), math.floor((State.TargetDist or 0) + 0.5), Entities.roleLocale(role))
        if e.Seated then txt = txt .. "  •  " .. Locale.t("hud.vehicle") end
        if hud.LastInfoText ~= txt then
            hud.LastInfoText = txt
            hud.Info.Text = txt
        end
        local iy = center.Y + 42
        if hud.LastInfoX ~= center.X or hud.LastInfoY ~= iy then
            hud.LastInfoX, hud.LastInfoY = center.X, iy
            hud.Info.Position = UDim2.fromOffset(center.X, iy)
        end
        local ic = Util.lighten(aim.TargetColor, 0.55)
        if hud.LastInfoColor ~= ic then
            hud.LastInfoColor = ic
            hud.Info.TextColor3 = ic
        end
    end
end

-- Silent aim target memory: keeps the last valid aim point for a short window so
-- a single lost frame (jump, camera bob, target briefly leaving the FOV circle)
-- cannot break shot redirection mid-air.
function Aim.setSilentTarget(part, pos)
    State.SilentPart, State.SilentPos, State.SilentPartValid = part, pos, true
    State.SilentHoldPart, State.SilentHoldPos = part, pos
    State.SilentHoldUntil = os.clock() + 0.35
end
function Aim.clearSilentTarget()
    State.SilentPart, State.SilentPos, State.SilentPartValid = nil, nil, false
    State.SilentHoldPart, State.SilentHoldPos, State.SilentHoldUntil = nil, nil, 0
end
function Aim.holdSilentTarget()
    local part, pos = State.SilentHoldPart, State.SilentHoldPos
    if part and pos and part.Parent and os.clock() < (State.SilentHoldUntil or 0) then
        State.SilentPart, State.SilentPos, State.SilentPartValid = part, pos, true
        return true
    end
    State.SilentPart, State.SilentPos, State.SilentPartValid = nil, nil, false
    State.SilentHoldPart, State.SilentHoldPos, State.SilentHoldUntil = nil, nil, 0
    return false
end

function Aim.update(dt)
    Aim.initHud()
    local cam = workspace.CurrentCamera
    local hud = State.Hud
    local viewport = cam and cam.ViewportSize
    if not viewport or viewport.X <= 0 or viewport.Y <= 0 then
        viewport = Vector2.new(1920, 1080)
    end
    local center = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
    -- Airborne flag: used by the visibility raycast to stay permissive while the
    -- local character is jumping (camera/character offsets change every frame).
    local localHum = Util.getLocalHumanoid()
    if localHum then
        local okState, hState = pcall(function() return localHum:GetState() end)
        State.Airborne = okState and (hState == Enum.HumanoidStateType.Jumping or hState == Enum.HumanoidStateType.Freefall) or false
    else
        State.Airborne = false
    end
    if not cam then
        State.Target = nil
        State.TargetVehicle = nil
        Aim.clearSilentTarget()
        State.HookCamCF = nil
        updateCrosshairHud(cam, center, false)
        return
    end
    local camCF = cam.CFrame
    State.HookCamCF = camCF
    State.TypingCached = Util.isTyping()
    if Aim.stepVehicleRegistry then pcall(Aim.stepVehicleRegistry, os.clock()) end
    local hookExcludes = State.HookExcludes
    if not hookExcludes then hookExcludes = {}; State.HookExcludes = hookExcludes end
    table.clear(hookExcludes)
    if State.Hooks and State.Hooks.Installed then
        local hookLocalChar = Util.getLocalCharacter()
        if hookLocalChar then hookExcludes[#hookExcludes + 1] = hookLocalChar end
        local hookLocalVeh = localVehicleModel(hookLocalChar)
        if hookLocalVeh and hookLocalVeh ~= hookLocalChar then hookExcludes[#hookExcludes + 1] = hookLocalVeh end
        -- Do NOT exclude target vehicles from redirected shot rays. RobRush's
        -- CombatClient detects car hits via CarHit.carOf(instance) and runs
        -- CarHit.cast to validate/penetrate the vehicle (occupant check or
        -- through-car recast). Excluding every car made our redirected ray skip
        -- the car and report a direct body hit with no CarHit metadata, which
        -- the server rejected for players sitting in vehicles.
    end
    if State.MenuOpen or State.TypingCached then
        State.Target, State.TargetPart, State.TargetPos, State.TargetDist, State.TargetScreenDist, State.TargetSeated = nil, nil, nil, nil, nil, nil
        State.TargetVehicle, State.TargetValidAt = nil, 0
        Aim.clearSilentTarget()
        State.HookTargetVeh, State.HookTargetModel, State.HookTargetPart, State.HookTargetExcludes = nil, nil, nil, nil
        updateHighlight(nil)
        updateCrosshairHud(cam, center, false)
        return
    end
    local aim, rage = Config.Aim, Config.Rage
    local any = (aim.Enabled or aim.Silent or rage.AutoFire or rage.Trigger)
    if not any then
        State.Target, State.TargetPart, State.TargetPos, State.TargetDist, State.TargetScreenDist, State.TargetSeated = nil, nil, nil, nil, nil, nil
        State.TargetVehicle = nil
        Aim.clearSilentTarget()
        State.HookTargetVeh, State.HookTargetModel, State.HookTargetPart, State.HookTargetExcludes = nil, nil, nil, nil
        State.TargetValidAt = 0
        updateHighlight(nil)
        updateCrosshairHud(cam, center, false)
        return
    end
    local radius = 0
    if aim.Enabled or aim.Silent or rage.AutoFire then
        radius = math.max(radius, tonumber(aim.Fov) or 180)
    end
    if rage.Trigger then
        radius = math.max(radius, tonumber(rage.TriggerRadius) or 28)
    end
    local entry, part, pos, screenDist, seated, screen, dist = Aim.findBestTarget(cam, center, radius)
    if entry and part and pos and part.Parent then
        -- Refresh target data; part/pos are already current for this frame.
        State.Target, State.TargetPart, State.TargetPos = entry, part, pos
        State.TargetScreenDist, State.TargetDist, State.TargetSeated = screenDist or 0, dist or 0, seated and true or false
        if not screen or not dist then
            local sp = cam:WorldToViewportPoint(pos)
            State.TargetScreenDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
            State.TargetDist = (entry.Root.Position - (Util.getLocalRoot() and Util.getLocalRoot().Position or Vector3.zero)).Magnitude
        end
        Aim.setSilentTarget(part, pos)
        if State.HitFeedback then pcall(State.HitFeedback.noteTarget, entry) end
        -- Target vehicles are intentionally not excluded: the game's own
        -- CarHit module must see the car body hit so it can resolve occupants
        -- and through-car shots (see comment above hookExcludes).
        if State.HookTargetExcludes then
            State.HookTargetVeh, State.HookTargetModel, State.HookTargetPart, State.HookTargetExcludes = nil, nil, nil, nil
        end
        updateHighlight(entry)
        updateCrosshairHud(cam, center, true)
    else
        State.Target, State.TargetPart, State.TargetPos, State.TargetDist, State.TargetScreenDist, State.TargetSeated = nil, nil, nil, nil, nil, nil
        State.TargetVehicle = nil
        Aim.holdSilentTarget()
        State.HookTargetVeh, State.HookTargetModel, State.HookTargetPart, State.HookTargetExcludes = nil, nil, nil, nil
        updateHighlight(nil)
        updateCrosshairHud(cam, center, false)
    end
end


return Aim, getPlayerMouse, localVehicleModel
end)();

-- ============================================================================
-- MODULE: features/10_combat.lua
-- Хуки silent aim, боевые циклы (auto fire, rapid fire, trigger, no recoil, spin, aimlock), движение и камера.
-- ============================================================================
local Hooks, Combat = (function()
-- ============================================================================
-- SILENT AIM HOOKS + COMBAT LOOPS + MOVEMENT / CAMERA
-- ============================================================================
local Hooks = { Installed = false }
State.SilentRayBypass = false
State.SilentPartValid = false
State.TypingCached = false
State.HookCamCF = nil
State.HookExcludes = {}
State.RedirectUntil = 0
State.LastFireStamp = 0
State.MouseDown = false

local Combat = {}
State.Combat = Combat

local function hasActiveWeapon()
    if not State.Alive then return false end
    local char = Util.getLocalCharacter()
    if not char then return false end
    if char:FindFirstChildOfClass("Tool") then return true end
    -- ROB RUN may render the equipped first-person weapon as a camera child
    -- without a classic Tool; treat that viewmodel as an equipped weapon too.
    local cam = workspace.CurrentCamera
    if cam and cam:FindFirstChild("RRWeaponVisuals") then return true end
    local named = workspace:FindFirstChild("Camera")
    return named ~= nil and named:FindFirstChild("RRWeaponVisuals") ~= nil
end

-- The workspace __namecall hook must stay 100% pure Lua until oldNamecall is
-- invoked: ANY Instance method call (FindFirstChild, IsA, UIS:IsMouseButtonPressed,
-- etc.) inside it overwrites getnamecallmethod() and makes oldNamecall execute
-- the wrong method, erroring the game's camera/weapon scripts. Cache everything
-- the hook needs once per frame outside of it.
State.HookCache = {
    Weapon = false,
    MouseHeld = false,
    HandlePos = nil,
    SeatPos = nil,
    SelfPositions = {},
}
local function refreshHookCache()
    local cache = State.HookCache
    if not cache then return end
    cache.Weapon = hasActiveWeapon()
    local held = false
    pcall(function()
        held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) == true
    end)
    cache.MouseHeld = held
    cache.HandlePos, cache.SeatPos = nil, nil
    local positions = cache.SelfPositions
    if not positions then positions = {}; cache.SelfPositions = positions end
    table.clear(positions)
    local char = Util.getLocalCharacter()
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    local handle = tool and tool:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then cache.HandlePos = handle.Position end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            local s = hum.SeatPart
            if s and s:IsA("BasePart") then cache.SeatPos = s.Position end
        end)
    end
    for _, name in ipairs({ "HumanoidRootPart", "Head", "UpperTorso", "Torso" }) do
        local body = char:FindFirstChild(name)
        if body and body:IsA("BasePart") then
            positions[#positions + 1] = body.Position
        end
    end
end

function Combat.firingNow()
    if not State.Alive then return false end
    if not hasActiveWeapon() then return false end
    local now = os.clock()
    if State.MouseDown and not State.MenuOpen then return true end
    return (now - (State.LastFireStamp or 0)) <= 0.2
end

function Hooks.needed()
    local aim, rage = Config.Aim, Config.Rage
    return aim.Silent == true or rage.NoSpread == true or rage.AutoFire == true or rage.Trigger == true or rage.RapidFire == true
end

function Hooks.install()
    if Hooks.Installed then return true end
    refreshHookCache()
    -- The mouse object can be missing in some executors; the workspace
    -- namecall hook (raycasts / camera rays) is still installed without it.
    local mouse = getPlayerMouse()
    local oldNamecall
    local hookCache = State.HookCache
    local function hookFiringNow()
        if not State.Alive or State.MenuOpen or State.TypingCached then return false end
        if not hookCache.Weapon then return false end
        if State.MouseDown or hookCache.MouseHeld then return true end
        local now = os.clock()
        if now <= (State.RedirectUntil or 0) then return true end
        if (now - (State.LastFireStamp or 0)) <= 0.15 then return true end
        if (now - (State.LastToolActivate or 0)) <= 0.2 then return true end
        return false
    end
    local function hookSilentReady()
        if not State.Alive or State.MenuOpen or not State.SilentPartValid or State.TypingCached then return false end
        if not hookCache.Weapon then return false end
        local part, pos = State.SilentPart, State.SilentPos
        if not part or not pos or not part.Parent then return false end
        if Config.Aim.Silent == true then
            -- Only redirect while the player is actually firing: always-on
            -- redirection hijacked camera-collision rays, vehicle probes and
            -- interaction raycasts, which is what broke movement and cars.
            return hookFiringNow()
        end
        -- AutoFire / Trigger / RapidFire with Silent off only gets the short
        -- window Combat.click opens for its own shots.
        local now = os.clock()
        return now <= (State.RedirectUntil or 0)
    end
    local function hookNoSpreadReady()
        if not State.Alive or State.MenuOpen or State.TypingCached or not Config.Rage.NoSpread then return false end
        if not hookCache.Weapon then return false end
        if State.MouseDown or hookCache.MouseHeld then return true end
        return (os.clock() - (State.LastFireStamp or 0)) <= 0.2
    end
    local function liveCamCF()
        local cam = workspace.CurrentCamera
        local cf = cam and cam.CFrame
        if cf then return cf end
        return State.HookCamCF
    end
    -- Pure Lua / RaycastParams helpers: no namecalls at all here (not even
    -- Vector3:Dot, which is a namecall too!), because the outer
    -- workspace:Method() call relies on the active namecall method staying
    -- untouched until oldNamecall is invoked. Using Vector3:Dot before
    -- oldNamecall made every redirected shot raycast fail with
    -- "Dot is not a valid member of Workspace", which aborted fire() before
    -- Combat:FireServer("shoot", ...) and made the weapon stop shooting.
    local function dot3(a, b)
        return a.X * b.X + a.Y * b.Y + a.Z * b.Z
    end
    local function hookFilterList(current)
        local list = {}
        if type(current) == "table" then
            for i = 1, #current do
                local inst = current[i]
                if inst then list[#list + 1] = inst end
            end
        end
        local extra = State.HookExcludes
        if type(extra) == "table" then
            -- No table.find dedupe here: the vehicle list can hold hundreds of
            -- parts and this runs on every redirected shot raycast.
            for i = 1, #extra do
                local inst = extra[i]
                if inst then list[#list + 1] = inst end
            end
        end
        return list
    end
    local function hookRedirectParams(params)
        if params == nil then
            local created = RaycastParams.new()
            created.FilterType = Enum.RaycastFilterType.Exclude
            created.IgnoreWater = true
            created.FilterDescendantsInstances = hookFilterList(nil)
            return created
        end
        if typeof(params) ~= "RaycastParams" then return params end
        local okMode, mode = pcall(function() return params.FilterType end)
        if not okMode or mode ~= Enum.RaycastFilterType.Exclude then return params end
        local okGet, current = pcall(function() return params.FilterDescendantsInstances end)
        local copy = RaycastParams.new()
        copy.FilterType = Enum.RaycastFilterType.Exclude
        local okWater, water = pcall(function() return params.IgnoreWater end)
        if okWater then copy.IgnoreWater = water end
        local okGroup, group = pcall(function() return params.CollisionGroup end)
        if okGroup and group then copy.CollisionGroup = group end
        local okResp, resp = pcall(function() return params.RespectCanCollide end)
        if okResp then pcall(function() copy.RespectCanCollide = resp end) end
        copy.FilterDescendantsInstances = hookFilterList((okGet and type(current) == "table") and current or nil)
        return copy
    end
    local function hookExtendIgnore(ignore)
        if type(ignore) ~= "table" then return ignore end
        return hookFilterList(ignore)
    end
    -- RobRush's CarHit.cast runs an Include-filter raycast against the
    -- occupant's non-root parts after the primary ray hits a vehicle. That ray
    -- is short (ends at the car hull, often < 64 studs) and starts at the car
    -- entry point, so the normal shot-origin checks reject it. While silent aim
    -- is firing, redirect any Include raycast whose filter list contains our
    -- silent target part straight to SilentPos so seated targets are resolved as
    -- "person" hits through the game's own vehicle penetration logic.
    local function hookOccupantRay(params)
        if not State.SilentPartValid or not State.SilentPos then return false end
        local part = State.SilentPart
        if not part or not part.Parent then return false end
        if typeof(params) ~= "RaycastParams" then return false end
        local okMode, mode = pcall(function() return params.FilterType end)
        if not okMode or mode ~= Enum.RaycastFilterType.Include then return false end
        local okGet, list = pcall(function() return params.FilterDescendantsInstances end)
        if not okGet or type(list) ~= "table" then return false end
        for i = 1, #list do
            if list[i] == part then return true end
        end
        return false
    end
    -- Only redirect rays that genuinely look like weapon shots. Camera-collision
    -- probes, movement rays, vehicle probes and interaction casts must never be
    -- hijacked: feeding them a shot direction makes the game camera drift/fly.
    local function hookShotOrigin(origin, direction, silentOn)
        if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then return false end
        local mag = direction.Magnitude
        -- Weapon hitscan rays always cast far. Short casts are camera collision,
        -- interaction, footstep/ground and vehicle suspension probes; redirecting
        -- those is what made the camera jump/drift while shooting.
        if mag < 64 then return false end
        local camCF = liveCamCF()
        if not camCF then return false end
        local dirUnit = direction / mag
        local camPos = camCF.Position
        local camLook = camCF.LookVector
        local atTarget = false
        if silentOn and State.SilentPartValid and State.SilentPos then
            local toTarget = State.SilentPos - origin
            local targetDist = toTarget.Magnitude
            if targetDist > 0.05 and dot3(dirUnit, toTarget / targetDist) > 0.85 then atTarget = true end
        end
        local cache = State.HookCache
        local selfPositions = cache and cache.SelfPositions
        local nearBody = false
        if selfPositions then
            -- Never redirect casts aimed straight at the local character: those
            -- are camera occlusion/third-person probes, not shots. At the same
            -- time remember whether the cast starts at the weapon/character.
            for i = 1, #selfPositions do
                local toSelf = selfPositions[i] - origin
                local d = toSelf.Magnitude
                if d <= 8 then nearBody = true end
                if d > 0.1 and d < 55 and dot3(dirUnit, toSelf / d) > 0.9 then return false end
            end
        end
        local handlePos = cache and cache.HandlePos
        local seatPos = cache and cache.SeatPos
        -- Same for casts aimed at the vehicle the player is sitting in; in-car
        -- camera collision probes are frequent and must stay untouched.
        if seatPos then
            local toSeat = seatPos - origin
            local d = toSeat.Magnitude
            if d > 0.1 and d < 55 and dot3(dirUnit, toSeat / d) > 0.9 then return false end
        end
        local nearHandle = handlePos ~= nil and (origin - handlePos).Magnitude <= 8 or false
        local nearSeat = seatPos ~= nil and (origin - seatPos).Magnitude <= 20 or false
        local camDist = (origin - camPos).Magnitude
        local nearCam = camDist <= 10
        -- Never redirect raycasts that do not originate at a real weapon, body
        -- or camera position. Otherwise NPC/camera/world probes aimed near the
        -- target while LMB is held were hijacked and made the view drift.
        -- Hip-fire (without aiming down sights) uses the normal third-person
        -- camera up to 18+ studs behind the character, while the shot raycast
        -- starts at the shoulder/weapon near the body; accepting only nearCam
        -- made No Spread and Silent Aim work only while zoomed/ADS.
        if not (nearCam or nearBody or nearHandle or nearSeat) then return false end
        -- A silent-aim shot ray whose original trajectory already points toward
        -- the target is accepted from any plausible weapon origin.
        if atTarget then return true end
        local lookDot = dot3(dirUnit, camLook)
        -- No-spread only affects rays that already travel along the camera aim
        -- (spread). Anything further off-axis is a game/camera probe; without
        -- this, redirecting a probe to camera look made the camera swing.
        local minDot = silentOn and 0.85 or 0.985
        if lookDot < minDot then return false end
        -- Steep downward rays are footstep/ground probes, never weapon shots.
        if dirUnit.Y < -0.85 then return false end
        return true
    end
    local function newNamecall(self, ...)
        -- Fast path: almost every namecall in the game targets other instances.
        -- Return immediately without reading getnamecallmethod() or touching any
        -- other Instance method so the outer namecall context stays intact.
        if self ~= workspace then
            return oldNamecall(self, ...)
        end
        if State.SilentRayBypass then
            return oldNamecall(self, ...)
        end
        local method = getnamecallmethod()
        -- Camera:ViewportPointToRay / ScreenPointToRay are never hooked, and
        -- Mouse.Hit/Target/UnitRay are left completely untouched: game camera
        -- and viewmodel controllers read them every frame, so overriding them
        -- made the camera fly away during shooting. ROB RUN computes bullets
        -- from the cursor camera ray + workspace raycast, which is redirected
        -- below only when it is clearly a long-range weapon shot.
        if method ~= "Raycast" and method ~= "FindPartOnRay" and method ~= "FindPartOnRayWithIgnoreList"
            and method ~= "FindPartOnRayWithWhitelist" and method ~= "Spherecast" and method ~= "Blockcast" then
            return oldNamecall(self, ...)
        end
        local silent = hookSilentReady()
        local spread = (not silent) and hookNoSpreadReady()
        if not silent and not spread then return oldNamecall(self, ...) end
        local camCF = liveCamCF()
        if not camCF then return oldNamecall(self, ...) end
        local args = table.pack(...)
        local ok, computed = pcall(function()
            local first = args[1]
            if method == "Raycast" or method == "Spherecast" then
                if typeof(first) ~= "Vector3" then return nil end
                if method == "Raycast" then
                    local direction, params = args[2], args[3]
                    if typeof(direction) ~= "Vector3" then return nil end
                    if silent and hookOccupantRay(params) then
                        return table.pack(first, State.SilentPos - first, params)
                    end
                    if not hookShotOrigin(first, direction, silent) then return nil end
                    if silent then
                        return table.pack(first, State.SilentPos - first, hookRedirectParams(params))
                    end
                    return table.pack(first, camCF.LookVector * direction.Magnitude, params)
                end
                local radius, direction, params = args[2], args[3], args[4]
                if typeof(radius) ~= "number" or typeof(direction) ~= "Vector3" or not hookShotOrigin(first, direction, silent) then return nil end
                if silent then
                    return table.pack(first, radius, State.SilentPos - first, hookRedirectParams(params))
                end
                return table.pack(first, radius, camCF.LookVector * direction.Magnitude, params)
            elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
                if typeof(first) ~= "Ray" or not hookShotOrigin(first.Origin, first.Direction, silent) then return nil end
                local newRay
                if silent then
                    newRay = Ray.new(first.Origin, State.SilentPos - first.Origin)
                else
                    newRay = Ray.new(first.Origin, camCF.LookVector * first.Direction.Magnitude)
                end
                local out = { newRay }
                for i = 2, args.n do out[#out + 1] = args[i] end
                if silent and method == "FindPartOnRayWithIgnoreList" and type(out[2]) == "table" then
                    out[2] = hookExtendIgnore(out[2])
                end
                return table.pack(table.unpack(out, 1, #out))
            elseif method == "Blockcast" then
                if typeof(first) ~= "CFrame" then return nil end
                local size, direction, params = args[2], args[3], args[4]
                if typeof(size) ~= "Vector3" or typeof(direction) ~= "Vector3" then return nil end
                local origin = first.Position
                if not hookShotOrigin(origin, direction, silent) then return nil end
                if silent then
                    return table.pack(first, size, State.SilentPos - origin, hookRedirectParams(params))
                end
                return table.pack(first, size, camCF.LookVector * direction.Magnitude, params)
            end
            return nil
        end)
        if ok and type(computed) == "table" and computed.n and computed.n > 0 then
            return oldNamecall(self, table.unpack(computed, 1, computed.n))
        end
        return oldNamecall(self, ...)
    end

    local patched = {}
    local function rawMeta(obj)
        if type(getrawmetatable) ~= "function" then return nil end
        local ok, mt = pcall(getrawmetatable, obj)
        if ok and type(mt) == "table" then return mt end
        return nil
    end
    local function rawAssign(mt, key, fn, old)
        if type(setreadonly) == "function" then pcall(setreadonly, mt, false) end
        local okSet = pcall(function() mt[key] = fn end)
        local okV, now = pcall(rawget, mt, key)
        if type(setreadonly) == "function" then pcall(setreadonly, mt, true) end
        if okSet and ((not okV) or now == fn) then
            table.insert(patched, { Mt = mt, Key = key, Old = old })
            return true
        end
        return false
    end
    local namecallOk = false

    -- __namecall only (workspace:Raycast / legacy ray methods). Mouse
    -- properties are intentionally NOT hooked: changing Mouse.Hit/Target/
    -- UnitRay while firing made custom camera/viewmodel code fly away.
    local mouseMt = mouse and rawMeta(mouse) or nil
    if type(getnamecallmethod) == "function" then
        local function tryNamecallOn(mt)
            if not mt then return false end
            local okOld, old = pcall(rawget, mt, "__namecall")
            if okOld and type(old) == "function" and old ~= newNamecall then
                oldNamecall = old
                if rawAssign(mt, "__namecall", newNamecall, old) then return true end
            end
            return false
        end
        if mouseMt then namecallOk = tryNamecallOn(mouseMt) end
        if not namecallOk then
            local wsMt = rawMeta(workspace)
            if wsMt and wsMt ~= mouseMt then namecallOk = tryNamecallOn(wsMt) end
        end
        if not namecallOk and type(hookmetamethod) == "function" then
            local okH, orig = pcall(hookmetamethod, workspace, "__namecall", newNamecall)
            if okH and type(orig) == "function" and orig ~= newNamecall then
                oldNamecall = orig
                namecallOk = true
                Hooks.HookMMNamecall = true
            end
        end
    end

    if not namecallOk then
        Hooks.Patched = nil
        return false
    end
    Hooks.Installed, Hooks.IndexHooked, Hooks.NamecallHooked = true, false, true
    Hooks.Patched = patched
    Hooks.OldIndex = nil
    Hooks.OldNamecall = oldNamecall
    Hooks.Mode = Hooks.HookMMNamecall and "hookmetamethod" or "rawmetatable"
    return true
end

function Hooks.uninstall()
    if not Hooks.Installed then return end
    local patched = Hooks.Patched or {}
    if #patched > 0 then
        if type(setreadonly) == "function" then
            for _, e in ipairs(patched) do pcall(setreadonly, e.Mt, false) end
        end
        for _, e in ipairs(patched) do
            pcall(function() e.Mt[e.Key] = e.Old end)
        end
        if type(setreadonly) == "function" then
            for _, e in ipairs(patched) do pcall(setreadonly, e.Mt, true) end
        end
    end
    Hooks.Installed, Hooks.Patched, Hooks.OldIndex, Hooks.OldNamecall = false, nil, nil, nil
    Hooks.IndexHooked, Hooks.NamecallHooked = false, false
    Hooks.HookMMIndex, Hooks.HookMMNamecall = nil, nil
end

function Hooks.sync()
    if Hooks.Installed then return end
    if not Hooks.needed() then return end
    local now = os.clock()
    if not State.NextHookRetry or now >= State.NextHookRetry then
        State.NextHookRetry = now + 2
        pcall(Hooks.install)
    end
end
State.Hooks = Hooks

function Combat.getLocalTool()
    local char = Util.getLocalCharacter()
    if not char then
        if State.TrackedToolConn then pcall(function() State.TrackedToolConn:Disconnect() end) end
        State.TrackedTool, State.TrackedToolConn = nil, nil
        return nil, nil
    end
    local tool = char:FindFirstChildOfClass("Tool")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if tool ~= State.TrackedTool then
        if State.TrackedToolConn then pcall(function() State.TrackedToolConn:Disconnect() end) end
        State.TrackedTool, State.TrackedToolConn = tool, nil
        if tool then
            local okConn, conn = pcall(function()
                return tool.Activated:Connect(function()
                    State.LastToolActivate = os.clock()
                    State.ToolActivateCount = (State.ToolActivateCount or 0) + 1
                end)
            end)
            if okConn then State.TrackedToolConn = conn end
        end
    end
    return tool, char, hum
end

local function findRRWeaponVisuals()
    local cameras = {}
    local current = workspace.CurrentCamera
    local named = workspace:FindFirstChild("Camera")
    if current then cameras[#cameras + 1] = current end
    if named and named ~= current then cameras[#cameras + 1] = named end
    for _, cam in ipairs(cameras) do
        local visuals = cam:FindFirstChild("RRWeaponVisuals")
        if visuals then return visuals end
    end
    return nil
end

local function findRRMuzzleObject()
    local visuals = findRRWeaponVisuals()
    if not visuals then return nil end
    for _, descendant in ipairs(visuals:GetDescendants()) do
        if descendant.Name == "RRMuzzle"
            and (descendant:IsA("Attachment") or descendant:IsA("BasePart")) then
            return descendant
        end
    end
    return nil
end

local function getMuzzleWorldPosition(obj)
    if not obj then return nil end
    local ok, position = pcall(function()
        if obj:IsA("Attachment") then return obj.WorldPosition end
        if obj:IsA("BasePart") then return obj.Position end
        return nil
    end)
    if ok and typeof(position) == "Vector3" then return position end
    return nil
end

local function findMuzzlePoint(char)
    -- ROB RUN's first-person weapon is rendered under CurrentCamera.RRWeaponVisuals.
    -- Prefer its real RRMuzzle attachment/part over the third-person Tool/arm.
    local viewMuzzle = getMuzzleWorldPosition(findRRMuzzleObject())
    if viewMuzzle then return viewMuzzle end

    if not char then return nil end
    local tool = char:FindFirstChildOfClass("Tool")
    local names = { "Muzzle", "Barrel", "GunBarrel", "FirePoint", "ShotOrigin", "MuzzlePart", "GunTip", "Tip", "Handle" }
    if tool then
        for _, name in ipairs(names) do
            local ok, p = pcall(function() return tool:FindFirstChild(name, true) end)
            if ok and p and p:IsA("BasePart") then return p.Position end
            if ok and p and p:IsA("Attachment") then return p.WorldPosition end
        end
    end
    for _, name in ipairs({ "RightHand", "Right Arm", "RightLowerArm", "LeftHand", "Left Arm" }) do
        local p = char:FindFirstChild(name)
        if p and p:IsA("BasePart") then return p.Position end
    end
    return nil
end

State.LastBulletTrace = 0
State.NextHeldTrace = 0
State.BulletTraceHandledStamp = nil
State.BulletTraceTracker = { Visuals = nil, Connection = nil, NextScan = 0, LastEmitterAt = 0 }

-- Cursor-based shot ray. The endpoint is the actual world hit under the mouse,
-- matching the diagnostic snippet supplied for ROB RUN.
local function getBulletTraceEndpoint(cam, char)
    local mousePosition = UserInputService:GetMouseLocation()
    local ray = cam:ViewportPointToRay(mousePosition.X, mousePosition.Y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filter = { cam }
    if char then filter[#filter + 1] = char end
    params.FilterDescendantsInstances = filter
    params.IgnoreWater = false

    local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
    if result then
        return result.Position, result.Instance, true
    end
    return ray.Origin + ray.Direction * 1000, nil, false
end

-- World-space tracer: the streak starts at the real first-person RRMuzzle and
-- flies toward the cursor raycast impact (or the Silent Aim destination).
function Combat.bulletTrace()
    if not State.Alive or not Config.ESP.BulletTrace then return end
    local now = os.clock()
    if now - (State.LastBulletTrace or 0) < 0.035 then return end
    State.LastBulletTrace = now

    local cam = workspace.CurrentCamera
    if not cam then return end
    local char = Util.getLocalCharacter()
    local camCF = cam.CFrame
    local startPos = findMuzzlePoint(char)
    if not startPos then
        local head = char and char:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            startPos = head.Position + camCF.RightVector * 1.1 - camCF.UpVector * 0.55 + camCF.LookVector * 1.4
        else
            startPos = camCF.Position + camCF.RightVector * 1.1 - camCF.UpVector * 0.55 + camCF.LookVector * 1.6
        end
    end

    local endPos, hitInstance, hitSomething = nil, nil, false
    if State.SilentPos and State.SilentPart and State.SilentPart.Parent
        and (Config.Aim.Silent or now <= (State.RedirectUntil or 0)) then
        endPos = State.SilentPos
        hitInstance = State.SilentPart
        hitSomething = true
    else
        endPos, hitInstance, hitSomething = getBulletTraceEndpoint(cam, char)
    end

    if typeof(endPos) ~= "Vector3" then return end
    local delta = endPos - startPos
    local length = delta.Magnitude
    if length < 1.5 then return end
    if length > 1000 then
        delta = delta.Unit * 1000
        endPos = startPos + delta
        length = 1000
    end

    local dir = delta / length
    local color = hitSomething and Config.Aim.TargetColor or Color3.fromRGB(255, 214, 120)
    local coreColor = Util.lighten(color, 0.84)
    local streakLen = math.min(math.clamp(length * 0.16, 4, 15), math.max(length * 0.9, 1))
    local dur = math.clamp(length / 560, 0.045, 0.19)
    local startCenter = startPos + dir * (streakLen * 0.5)
    local endCenter = endPos - dir * (streakLen * 0.5)
    local startCF = CFrame.lookAt(startCenter, startCenter + dir)
    local endCF = CFrame.lookAt(endCenter, endCenter + dir)

    local function makePart(name, col, thickness, partLength, cf, ballSize)
        local ok, part = pcall(function()
            local p = Instance.new("Part")
            p.Name = name
            p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
            p.Material = Enum.Material.Neon
            p.Color = col
            if ballSize then
                p.Shape = Enum.PartType.Ball
                p.Size = Vector3.new(ballSize, ballSize, ballSize)
                p.Transparency = 0.05
            else
                p.Size = Vector3.new(thickness, thickness, partLength)
                p.CFrame = cf
            end
            p.Parent = workspace
            return p
        end)
        return ok and part or nil
    end

    local glow = makePart("RWEESNE_TracerGlow", color, 0.2, streakLen, startCF)
    local core = makePart("RWEESNE_TracerCore", coreColor, 0.06, streakLen, startCF)
    local muzzleFlash = makePart("RWEESNE_TracerMuzzle", coreColor, 0, 0, nil, 0.36)
    if muzzleFlash then pcall(function() muzzleFlash.CFrame = CFrame.new(startPos) end) end

    local impact = nil
    if hitSomething then
        impact = makePart("RWEESNE_TracerImpact", coreColor, 0, 0, nil, 0.34)
        if impact then pcall(function() impact.CFrame = CFrame.new(endPos) end) end
    end

    local travel = TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
    pcall(function()
        if glow then tween(glow, travel, { CFrame = endCF }) end
        if core then tween(core, travel, { CFrame = endCF }) end
        if muzzleFlash then
            tween(muzzleFlash, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = Vector3.new(0.05, 0.05, 0.05), Transparency = 1,
            })
        end
        if impact then
            tween(impact, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = Vector3.new(1.2, 1.2, 1.2), Transparency = 1,
            })
        end
    end)

    task.delay(math.max(dur - 0.03, 0.01), function()
        pcall(function()
            if glow and glow.Parent then tween(glow, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }) end
            if core and core.Parent then tween(core, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }) end
        end)
    end)

    local parts = { glow, core, muzzleFlash, impact }
    task.delay(math.max(dur, 0.16) + 0.1, function()
        for _, part in ipairs(parts) do
            if part then pcall(function() if part.Parent then part:Destroy() end end) end
        end
    end)
end

function Combat.triggerBulletTraceForShot(shotStamp)
    if not State.Alive or not Config.ESP.BulletTrace then return end
    shotStamp = tonumber(shotStamp) or State.LastFireStamp
    if not shotStamp or shotStamp <= 0 or State.BulletTraceHandledStamp == shotStamp then return end
    State.BulletTraceHandledStamp = shotStamp
    Combat.bulletTrace()
end

function Combat.scheduleBulletTraceFallback(shotStamp)
    if not shotStamp then return end
    task.delay(0.06, function()
        if not State.Alive or not Config.ESP.BulletTrace then return end
        -- A cloned ParticleEmitter normally recognizes the shot first. This
        -- fallback still draws the line if a game build reuses an existing emitter.
        if State.LastFireStamp == shotStamp and State.BulletTraceHandledStamp ~= shotStamp then
            Combat.triggerBulletTraceForShot(shotStamp)
        end
    end)
end

function Combat.updateBulletTraceTracker()
    local tracker = State.BulletTraceTracker
    if not tracker then return end
    if not State.Alive or not (Config and Config.ESP and Config.ESP.BulletTrace == true) then
        if tracker.Connection then pcall(function() tracker.Connection:Disconnect() end) end
        tracker.Connection, tracker.Visuals = nil, nil
        tracker.NextScan = 0
        return
    end

    local now = os.clock()
    if now < (tracker.NextScan or 0) then return end
    tracker.NextScan = now + 0.15

    local visuals = findRRWeaponVisuals()
    if visuals == tracker.Visuals then return end
    if tracker.Connection then pcall(function() tracker.Connection:Disconnect() end) end
    tracker.Connection, tracker.Visuals = nil, visuals

    if visuals then
        tracker.Connection = visuals.DescendantAdded:Connect(function(inst)
            if not State.Alive or not Config.ESP.BulletTrace then return end
            if not inst:IsA("ParticleEmitter") then return end

            local ancestor = inst.Parent
            local underMuzzle = false
            while ancestor and ancestor ~= visuals do
                if ancestor.Name == "RRMuzzle" then
                    underMuzzle = true
                    break
                end
                ancestor = ancestor.Parent
            end
            if not underMuzzle then return end

            local emitterAt = os.clock()
            if emitterAt - (State.LastFireStamp or 0) > 0.45 then return end
            if emitterAt - (tracker.LastEmitterAt or 0) < 0.02 then return end
            tracker.LastEmitterAt = emitterAt
            Combat.triggerBulletTraceForShot(State.LastFireStamp)
        end)
    end
end

function Combat.clearBulletTraceTracker()
    local tracker = State.BulletTraceTracker
    if not tracker then return end
    if tracker.Connection then pcall(function() tracker.Connection:Disconnect() end) end
    tracker.Connection, tracker.Visuals = nil, nil
    tracker.NextScan = 0
end

function Combat.click(keepFlash)
    if not State.Alive then return false end
    local now = os.clock()
    State.LastFireStamp = now
    if State.Target and State.Target.Model and State.HitFeedback then
        pcall(State.HitFeedback.noteTarget, State.Target)
    end
    local hasTarget = State.SilentPart and State.SilentPos and State.SilentPartValid and State.SilentPart.Parent ~= nil
    local redirectShot = hasTarget and (Config.Aim.Silent or keepFlash)
    if redirectShot then
        State.RedirectUntil = math.max(State.RedirectUntil or 0, now + 0.15)
    end
    -- The camera is never moved for the shot; the input/raycast hooks redirect
    -- mouse.Hit and workspace raycasts during the window opened above.
    local fired = false
    if type(mouse1click) == "function" then
        if pcall(mouse1click) then fired = true end
    end
    if not fired and type(mouse1press) == "function" and type(mouse1release) == "function" then
        if pcall(mouse1press) then
            fired = true
            task.delay(0.045, function() if State.Alive then pcall(mouse1release) end end)
        end
    end
    if not fired then
        local okVim, vim = pcall(function() return game:GetService("VirtualInputManager") end)
        if okVim and vim then
            fired = pcall(function()
                vim:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                vim:SendMouseButtonEvent(0, 0, 0, false, game, 1)
            end)
        end
    end
    if not fired then
        local tool = Combat.getLocalTool()
        if tool and tool.Parent then
            fired = pcall(function() tool:Activate() end)
        end
    end
    if keepFlash then State.RedirectUntil = math.max(State.RedirectUntil or 0, os.clock() + 0.24) end
    if fired and Config.ESP.BulletTrace then
        pcall(Combat.scheduleBulletTraceFallback, now)
    end
    return fired
end

local nextAutoFire, nextTrigger, nextRapid = 0, 0, 0
function Combat.heartbeat()
    if not State.Alive then return end
    refreshHookCache()
    local now = os.clock()
    if Hooks.sync then pcall(Hooks.sync) end
    local rage, aim = Config.Rage, Config.Aim
    if State.MenuOpen or Util.isTyping() then return end
    local tool, char, hum = Combat.getLocalTool()
    if not hum or hum.Health <= 0 then return end
    local target, tpart, tpos = State.Target, State.SilentPart, State.SilentPos
    local targetOk = target and Aim.isTargetEntry(target) and tpart and tpos and tpart.Parent
    -- Rapid fire (while left mouse is held, fire repeatedly with the equipped tool).
    if rage.RapidFire and State.MouseDown and tool and now >= nextRapid then
        nextRapid = now + math.clamp((tonumber(rage.RapidFireDelay) or 35) / 1000, 0.02, 0.5)
        if now - (State.LastClickAt or 0) >= 0.018 then
            State.LastClickAt = now
            if Config.Aim.Silent and State.SilentPart and State.SilentPos and State.SilentPart.Parent then
                State.RedirectUntil = math.max(State.RedirectUntil or 0, now + 0.24)
            end
            Combat.click()
        end
    end
    if not targetOk then
        nextAutoFire, nextTrigger = 0, 0
        return
    end
    local screenDist = State.TargetScreenDist or math.huge
    local autoDue = rage.AutoFire and tool and screenDist <= (tonumber(aim.Fov) or 180) and now >= (nextAutoFire == 0 and 0 or nextAutoFire)
    local triggerDue = rage.Trigger and tool and screenDist <= (tonumber(rage.TriggerRadius) or 28) and now >= (nextTrigger == 0 and 0 or nextTrigger)
    if not autoDue and not triggerDue then return end
    if now - (State.LastClickAt or 0) < 0.025 then return end
    if rage.AutoFire and autoDue then
        nextAutoFire = now + math.clamp((tonumber(rage.AutoFireDelay) or 100) / 1000, 0.045, 0.5)
    end
    if rage.Trigger and triggerDue then
        nextTrigger = now + math.clamp((tonumber(rage.TriggerDelay) or 60) / 1000, 0.03, 0.5)
    end
    State.LastClickAt = now
    State.RedirectUntil = now + 0.24
    Combat.click(true)
end

State.NoRecoilLastCF = nil
State.NoRecoilYawSens = nil
State.NoRecoilPitchSens = nil
State.RecoilHook = nil
State.NoRecoilHookRetry = 0

-- RobRush computes camera recoil in GunFeel.recoilStep(delta, dt); its RRCombat
-- render step rotates the camera by the returned Vector2 (yaw/pitch). Instead
-- of trying to guess and undo that rotation on the camera CFrame (which failed
-- while aiming/moving because recoil also changes yaw), neutralise recoil at
-- the source. The original function still runs so its internal recoil state
-- stays in sync for when the toggle is turned off.
local function noRecoilActive()
    if not State.Alive or not Config.Rage.NoRecoil then return false end
    if State.MenuOpen or State.TypingCached then return false end
    if State.Freecam and State.Freecam.Active then return false end
    return true
end

local function recoilHookInstalled(hook)
    return hook and hook.module
        and hook.module.recoilStep == hook.wrapper
        and (hook.kickWrapper == nil or hook.module.kickStep == hook.kickWrapper)
end

local function restoreNoRecoilHook()
    local hook = State.RecoilHook
    if not hook then return end
    State.RecoilHook = nil
    pcall(function()
        if hook.module and hook.module.recoilStep == hook.wrapper then
            hook.module.recoilStep = hook.original
        end
        if hook.module and hook.kickWrapper and hook.module.kickStep == hook.kickWrapper then
            hook.module.kickStep = hook.originalKick
        end
    end)
end

function Combat.ensureNoRecoilHook()
    local hook = State.RecoilHook
    if recoilHookInstalled(hook) then return true end
    if hook then restoreNoRecoilHook() end
    local ok = pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        local rw = rs:FindFirstChild("RobRushWeapons")
        local gf = rw and rw:FindFirstChild("GunFeel")
        if not gf then return end
        local mod = require(gf)
        if type(mod) ~= "table" or type(mod.recoilStep) ~= "function" then return end
        local newHook = { module = mod }
        local original = mod.recoilStep
        local wrapper = function(a, b)
            local result = original(a, b)
            if noRecoilActive() then
                return Vector2.zero
            end
            return result
        end
        mod.recoilStep = wrapper
        if mod.recoilStep ~= wrapper then return end
        newHook.original, newHook.wrapper = original, wrapper
        -- kickStep returns (fovKick, rollKick); the game applies rollKick as a
        -- camera roll "punch" on every shot. Keep the FOV punch untouched but
        -- remove the roll so the sight stays completely steady.
        if type(mod.kickStep) == "function" then
            local originalKick = mod.kickStep
            local kickWrapper = function(dt)
                local fov, roll = originalKick(dt)
                if noRecoilActive() then return fov, 0 end
                return fov, roll
            end
            mod.kickStep = kickWrapper
            if mod.kickStep == kickWrapper then
                newHook.originalKick, newHook.kickWrapper = originalKick, kickWrapper
            end
        end
        State.RecoilHook = newHook
    end)
    if not ok then State.RecoilHook = nil end
    return State.RecoilHook ~= nil
end

Combat.restoreNoRecoilHook = restoreNoRecoilHook

function Combat.stepNoRecoil()
    if not State.Alive then return end
    if recoilHookInstalled(State.RecoilHook) then return end
    local now = os.clock()
    if now < (State.NoRecoilHookRetry or 0) then return end
    State.NoRecoilHookRetry = now + 1
    Combat.ensureNoRecoilHook()
end

State.SpinAngle = 0
State.SpinHum = nil
State.SpinOldAuto = nil
State.SpinJoint = nil
State.SpinJointBase = nil
State.SpinJointChar = nil
State.AntiAimApplied = false
local function findRootJoint(char, root)
    if root then
        local direct = root:FindFirstChild("RootJoint")
        if direct and direct:IsA("Motor6D") then return direct end
    end
    if not char then return nil end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("Motor6D") and d.Name == "RootJoint" then return d end
    end
    if root then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("Motor6D") and d.Part0 == root and d.Part1 then return d end
        end
    end
    return nil
end
local function restoreSpin()
    local hum = State.SpinHum
    if State.SpinOldAuto ~= nil and hum then
        pcall(function() if hum.Parent then hum.AutoRotate = State.SpinOldAuto end end)
    end
    local joint, base = State.SpinJoint, State.SpinJointBase
    if joint and base then
        pcall(function() if joint.Parent then joint.C0 = base end end)
    end
    if State.AntiAimApplied and not joint then
        local char = State.SpinJointChar or (hum and hum.Parent)
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root and root:IsA("BasePart") then
            local lv = root.CFrame.LookVector
            local yaw = math.atan2(-lv.X, -lv.Z)
            pcall(function()
                root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
                root.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end
    State.AntiAimApplied = false
    State.SpinHum, State.SpinOldAuto = nil, nil
    State.SpinJoint, State.SpinJointBase, State.SpinJointChar = nil, nil, nil
end
function Combat.stepSpin(dt)
    if not State.Alive then restoreSpin(); return end
    local rage = Config.Rage
    local wantSpin = rage.Spin == true
    local wantAnti = rage.AntiAim == true
    if not wantSpin and not wantAnti and not State.SpinHum then return end
    local char = Util.getLocalCharacter()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not ((wantSpin or wantAnti) and char and hum and hum.Health > 0 and root and root:IsA("BasePart") and not hum.Sit) then
        restoreSpin()
        return
    end
    if State.SpinHum ~= hum or State.SpinJointChar ~= char then
        restoreSpin()
        State.SpinHum = hum
        State.SpinJointChar = char
        local joint = findRootJoint(char, root)
        if joint then
            State.SpinJoint = joint
            State.SpinJointBase = joint.C0
        end
    end
    local joint = State.SpinJoint
    if joint and (not joint.Parent or not State.SpinJointBase) then
        joint = findRootJoint(char, root)
        State.SpinJoint = joint
        State.SpinJointBase = joint and joint.C0 or nil
    end
    local yaw = 0
    if wantSpin then
        State.SpinAngle = (State.SpinAngle + math.rad(tonumber(rage.SpinSpeed) or 720) * math.clamp(dt or (1 / 60), 1 / 240, 0.1)) % (math.pi * 2)
        yaw = State.SpinAngle
    end
    local rotation
    if wantAnti then
        local spin = wantSpin and CFrame.Angles(0, yaw, 0) or CFrame.new()
        rotation = spin * CFrame.Angles(0, 0, math.pi)
    elseif wantSpin then
        rotation = CFrame.Angles(0, yaw, 0)
    else
        rotation = CFrame.new()
    end
    if joint and State.SpinJointBase then
        -- Rotate only the visual body through RootJoint. The HumanoidRootPart
        -- stays upright with normal AutoRotate/collision physics, so anti-aim
        -- no longer makes the character snag on walls and blocks.
        State.AntiAimApplied = false
        pcall(function() joint.C0 = State.SpinJointBase * rotation end)
        return
    end
    -- Fallback for custom rigs without RootJoint.
    if State.SpinOldAuto == nil then State.SpinOldAuto = hum.AutoRotate end
    hum.AutoRotate = false
    local cf = CFrame.new(root.Position) * rotation
    State.AntiAimApplied = wantAnti
    root.CFrame = cf
    pcall(function() root.AssemblyAngularVelocity = Vector3.zero end)
end

function Combat.stepAimlock(dt)
    if not State.Alive then return end
    if State.Freecam and State.Freecam.Active then return end
    local aim = Config.Aim
    -- Aimlock follows the selected target whenever Aim.Enabled is on, even if
    -- Silent is also enabled (Silent redirects the shots; the camera lock is
    -- independent). Previously the aim.Silent early-return made Aimlock look
    -- completely broken whenever Silent stayed enabled.
    if not aim.Enabled or not State.Target then return end
    local target = State.Target
    local targetPart = State.TargetPart
    if not target.Model or not target.Model.Parent or not target.Model:IsDescendantOf(workspace) then return end
    local partValid = targetPart and targetPart.Parent
        and (targetPart:IsDescendantOf(target.Model) or targetPart == target.Root or targetPart == target.SeatPart)
    if not partValid then return end
    local hum = target.Humanoid or target.Model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return end
    local cam = workspace.CurrentCamera
    local pos = State.TargetPos
    if not cam or not pos then return end
    local camCF = cam.CFrame
    local delta = pos - camCF.Position
    if delta.Magnitude < 0.05 then return end
    -- Never whip the view through the back of the camera on a stale target.
    if delta.Unit:Dot(camCF.LookVector) < -0.25 then return end
    local smooth = math.clamp((tonumber(aim.Smoothness) or 70) / 100, 0, 0.98)
    local factor = 1 - smooth ^ (math.clamp(dt or (1 / 60), 1 / 240, 0.1) * 60)
    factor = math.clamp(factor, 0.02, 1)
    local okLook, lookCF = pcall(function() return CFrame.lookAt(camCF.Position, pos) end)
    if not okLook or not lookCF then return end
    local ok = pcall(function() cam.CFrame = camCF:Lerp(lookCF, factor) end)
    if not ok then pcall(function() cam.CFrame = lookCF end) end
    State.HookCamCF = cam.CFrame
end

State.SpeedHum = nil
State.SpeedOld = nil
local function restoreSpeed()
    local hum, old = State.SpeedHum, State.SpeedOld
    if hum then pcall(function() if hum.Parent then hum.WalkSpeed = old end end) end
    State.SpeedHum, State.SpeedOld = nil, nil
end
function Combat.stepSpeed()
    if not State.Alive then restoreSpeed(); return end
    local hum = Util.getLocalHumanoid()
    if Config.Rage.Speed and hum then
        if State.SpeedHum ~= hum then
            restoreSpeed()
            State.SpeedHum = hum
            State.SpeedOld = hum.WalkSpeed
        end
        local val = math.clamp(tonumber(Config.Rage.SpeedValue) or 50, 16, 300)
        if hum.WalkSpeed ~= val then hum.WalkSpeed = val end
    else
        restoreSpeed()
    end
end


return Hooks, Combat
end)();

-- ============================================================================
-- MODULE: features/11_freecam.lua
-- Свободная камера (WASD, мышь, Space/Ctrl).
-- ============================================================================
(function()
-- ============================================================================
-- FREECAM  (detached camera: mouse look, WASD, Space up, LeftCtrl down)
-- ============================================================================
State.Freecam = {
    Active = false, CF = nil, Yaw = 0, Pitch = 0, LastType = nil, Look = Vector2.zero,
}
function State.Freecam.stop()
    local fc = State.Freecam
    if not fc.Active then return end
    fc.Active, fc.CF = false, nil
    fc.Look = Vector2.zero
    local cam = workspace.CurrentCamera
    if cam then
        local t = fc.LastType
        if t == nil or t == Enum.CameraType.Scriptable then t = Enum.CameraType.Custom end
        pcall(function() cam.CameraType = t end)
    end
    fc.LastType = nil
end
function State.Freecam.step(dt)
    local fc = State.Freecam
    if not State.Alive then State.Freecam.stop(); return end
    local enabled = Config.Camera and Config.Camera.Freecam == true
    local hum = Util.getLocalHumanoid()
    if not enabled or not hum or hum.Health <= 0 then
        State.Freecam.stop()
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then State.Freecam.stop(); return end
    if not fc.Active then
        local camCF = cam.CFrame
        local rx, ry = camCF:ToOrientation()
        fc.Pitch, fc.Yaw = rx, ry
        fc.CF = camCF
        fc.LastType = cam.CameraType
        fc.Active = true
        fc.Look = Vector2.zero
        pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
    end
    local blocked = State.MenuOpen or Util.isTyping()
    local look = fc.Look
    fc.Look = Vector2.zero
    if not blocked then
        local sens = 0.0026
        fc.Yaw -= look.X * sens
        fc.Pitch = math.clamp(fc.Pitch - look.Y * sens, -math.rad(88), math.rad(88))
    end
    local basePos = (fc.CF and fc.CF.Position) or cam.CFrame.Position
    local cf = CFrame.new(basePos) * CFrame.fromOrientation(fc.Pitch, fc.Yaw, 0)
    if not blocked then
        local speed = math.clamp(tonumber(Config.Camera.FreecamSpeed) or 60, 5, 500)
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
        if move.Magnitude > 0.001 then
            local stepDt = math.clamp(dt or (1 / 60), 1 / 240, 0.1)
            local pos = cf.Position + move.Unit * speed * stepDt
            cf = CFrame.new(pos) * (cf - cf.Position)
        end
    end
    fc.CF = cf
    if cam.CameraType ~= Enum.CameraType.Scriptable then
        pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
    end
    pcall(function() cam.CFrame = cf end)
end


end)();

-- ============================================================================
-- MODULE: features/12_aspect43.lua
-- Режим соотношения сторон 4:3.
-- ============================================================================
(function()
-- ============================================================================
-- 4:3 ASPECT RATIO  (fullscreen 4:3 framing: FOV matched to a 4:3 viewport)
-- ============================================================================
State.Aspect43 = { Active = false, BaseFov = nil, AppliedFov = nil }
function State.Aspect43.clear()
    local a = State.Aspect43
    if a.Active and a.BaseFov then
        local cam = workspace.CurrentCamera
        if cam then pcall(function() cam.FieldOfView = a.BaseFov end) end
    end
    a.Active, a.BaseFov, a.AppliedFov = false, nil, nil
end
function State.Aspect43.update()
    local a = State.Aspect43
    -- Manual FOV override owns cam.FieldOfView while enabled; stand down so
    -- the two modifiers never fight over the camera.
    if Config.Camera and Config.Camera.FovEnabled == true then
        if a.Active then State.Aspect43.clear() end
        return
    end
    if not (Config.Camera and Config.Camera.Aspect43 == true) then
        if a.Active then State.Aspect43.clear() end
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local cur = tonumber(cam.FieldOfView) or 70
    -- If the game changed FOV (zoom/ADS), treat the new value as the base.
    if not (a.Active and a.AppliedFov and math.abs(cur - a.AppliedFov) <= 0.05) then
        a.BaseFov = cur
    end
    local base = math.clamp(tonumber(a.BaseFov) or cur, 1, 120)
    local vp = cam.ViewportSize
    local aspect = (vp and vp.Y > 0) and (vp.X / vp.Y) or (16 / 9)
    if aspect <= 0 then aspect = 16 / 9 end
    -- Horizontal FOV of a 4:3 viewport at the same base vertical FOV, applied to
    -- the real screen aspect: tan(v'/2) * aspect = tan(base/2) * (4/3).
    local factor = math.clamp((4 / 3) / aspect, 0.25, 1.5)
    local target = math.deg(2 * math.atan(math.tan(math.rad(base) * 0.5) * factor))
    target = math.clamp(target, 1, 120)
    a.Active = true
    a.AppliedFov = target
    if math.abs(cur - target) > 0.01 then
        pcall(function() cam.FieldOfView = target end)
    end
end


end)();

-- ============================================================================
-- MODULE: features/12_camera_fov.lua
-- Изменение FOV камеры (Camera.FovEnabled / Camera.FovValue).
-- ============================================================================
(function()
-- ============================================================================
-- CAMERA FOV OVERRIDE (slider 30..120, restored when toggled off/unload)
-- ============================================================================
State.CameraFov = { Active = false, BaseFov = nil, AppliedFov = nil }

function State.CameraFov.clear()
    local f = State.CameraFov
    if f.Active then
        local cam = workspace.CurrentCamera
        local restore = f.BaseFov
        if cam and restore then pcall(function() cam.FieldOfView = restore end) end
    end
    f.Active, f.BaseFov, f.AppliedFov = false, nil, nil
end

function State.CameraFov.update()
    local f = State.CameraFov
    if not (Config.Camera and Config.Camera.FovEnabled == true) then
        if f.Active then State.CameraFov.clear() end
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local target = math.clamp(tonumber(Config.Camera.FovValue) or 70, 30, 120)
    local cur = tonumber(cam.FieldOfView) or 70
    if not f.Active then
        f.Active = true
        f.BaseFov = cur
    end
    f.AppliedFov = target
    if math.abs(cur - target) > 0.01 then
        pcall(function() cam.FieldOfView = target end)
    end
end
end)();

-- ============================================================================
-- MODULE: features/13_hit_feedback.lua
-- Звук и визуальный эффект попадания.
-- ============================================================================
(function()
-- ============================================================================
-- HIT FEEDBACK  (hit sound + hit effect drawn on the hit player)
-- ============================================================================
State.HitFeedback = { Seen = {}, Recent = {}, RecentPos = {}, Voices = {}, VoiceIndex = 0, LastSoundAt = 0, RecentAt = 0, Effects = {} }
local HIT_SOUND_ID = "rbxasset://sounds/electronicpingshort.wav"
local HIT_VOICE_COUNT = 6
function State.HitFeedback.noteTarget(entry)
    local hf = State.HitFeedback
    if entry and entry.Model then
        local now = os.clock()
        local model = entry.Model
        hf.Recent[model] = now
        hf.RecentAt = now
        local head = model:FindFirstChild("Head") or entry.Root
        if head and head:IsA("BasePart") then hf.RecentPos[model] = head.Position end
    end
end
function State.HitFeedback.getVoice()
    local hf = State.HitFeedback
    local voices = hf.Voices
    if not voices then voices = {}; hf.Voices = voices end
    for i = 1, HIT_VOICE_COUNT do
        local v = voices[i]
        if v and not v.Parent then voices[i] = nil; v = nil end
        if not v then
            local ok, created = pcall(function()
                return new("Sound", {
                    Name = "RWEESNE_HitSound" .. i, SoundId = HIT_SOUND_ID,
                    Volume = 0.5, Parent = PlayerGui,
                })
            end)
            if ok and created then voices[i] = created; return created end
        else
            local playing = true
            pcall(function() playing = v.IsPlaying end)
            if not playing then return v end
        end
    end
    local idx = ((hf.VoiceIndex or 0) % HIT_VOICE_COUNT) + 1
    hf.VoiceIndex = idx
    return voices[idx]
end
function State.HitFeedback.playVoice(speed, volume)
    local voice = State.HitFeedback.getVoice()
    if not voice then return end
    pcall(function()
        voice.PlaybackSpeed = speed
        voice.Volume = volume
        voice.TimePosition = 0
        voice:Play()
    end)
end
function State.HitFeedback.playSound(killed)
    -- Short built-in ping with slight random pitch so repeated hits never
    -- sound mechanical; a kill adds a lower second note as a confirm.
    local jitter = 0.97 + math.random() * 0.06
    if killed then
        State.HitFeedback.playVoice(0.84 * jitter, 0.62)
        task.delay(0.055, function()
            if State.Alive and Config.Hit.Sound then
                State.HitFeedback.playVoice(1.12 * jitter, 0.46)
            end
        end)
    else
        State.HitFeedback.playVoice(1.62 * jitter, 0.38)
    end
end
function State.HitFeedback.spawnEffect(model, part, pos, killed)
    local hf = State.HitFeedback
    if not pos then
        local src = part
        if not src or not src.Parent or not src:IsDescendantOf(workspace) then
            src = model and (model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart"))
        end
        if src and src:IsA("BasePart") then pos = src.Position end
    end
    if not pos then return end
    -- Local, invisible, anchored marker at the exact impact point: the marker
    -- stays where the shot landed instead of being parented into characters.
    local okA, anchor = pcall(function()
        local p = Instance.new("Part")
        p.Name = "RWEESNE_HitAnchor"
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
        p.Transparency, p.Size = 1, Vector3.new(0.2, 0.2, 0.2)
        p.Position = pos
        p.Parent = workspace
        return p
    end)
    if not okA or not anchor then return end
    local accent = Color3.fromRGB(255, 255, 255)
    if killed then
        accent = Color3.fromRGB(255, 74, 88)
    elseif type(UIRefs.theme) == "function" then
        local okT, th = pcall(UIRefs.theme)
        if okT and th and th.Accent then
            accent = th.Accent:Lerp(Color3.new(1, 1, 1), 0.55)
        end
    end
    local dark = Color3.fromRGB(6, 8, 12)
    local size = killed and 68 or 54
    local gui = new("BillboardGui", {
        Name = "RWEESNE_HitFX", Adornee = anchor, Parent = anchor,
        Size = UDim2.fromOffset(size, size), AlwaysOnTop = true, LightInfluence = 0,
        MaxDistance = 700, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    local center = UDim2.fromScale(0.5, 0.5)
    -- Clean 4-tick hitmarker X: punches outward from the center and fades.
    local gap = killed and 5.5 or 4.5
    local tickLen = killed and 15 or 12
    local thick = killed and 3.4 or 2.8
    local dirs = { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }
    local ticks = {}
    for i, d in ipairs(dirs) do
        local nx, ny = d[1] * 0.70710678, d[2] * 0.70710678
        local tick = new("Frame", {
            Name = "Tick" .. i, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, nx * (gap * 0.55), 0.5, ny * (gap * 0.55)),
            Size = UDim2.fromOffset(tickLen * 0.45, thick),
            BackgroundColor3 = accent, BackgroundTransparency = 0.05, BorderSizePixel = 0,
            Rotation = math.deg(math.atan2(ny, nx)), Parent = gui,
        }, { corner(1.6), new("UIStroke", { Color = dark, Thickness = 1.7, Transparency = 0.2, Parent = tick }) })
        ticks[i] = { Frame = tick, Nx = nx, Ny = ny }
    end
    local diamond, diamondStroke = nil, nil
    if killed then
        diamond = new("Frame", {
            Name = "Diamond", AnchorPoint = Vector2.new(0.5, 0.5), Position = center,
            Size = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, BorderSizePixel = 0,
            Rotation = 45, Parent = gui,
        }, { corner(1.5), new("UIStroke", { Color = accent, Thickness = 1.8, Transparency = 0.1, Parent = diamond }) })
        diamondStroke = diamond:FindFirstChildOfClass("UIStroke")
    end
    local expand = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local fade = TweenInfo.new(0.17, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    pcall(function()
        for _, t in ipairs(ticks) do
            local f = t.Frame
            local off = gap + tickLen * 0.5
            tween(f, expand, {
                Position = UDim2.new(0.5, t.Nx * off, 0.5, t.Ny * off),
                Size = UDim2.fromOffset(tickLen, thick),
                BackgroundTransparency = 0,
            })
            local st = f:FindFirstChildOfClass("UIStroke")
            task.delay(0.12, function()
                if f.Parent then
                    tween(f, fade, { BackgroundTransparency = 1, Size = UDim2.fromOffset(tickLen * 0.9, thick * 0.7) })
                    if st and st.Parent then tween(st, fade, { Transparency = 1 }) end
                end
            end)
        end
        if diamond then
            tween(diamond, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(40, 40), Rotation = 135 })
            if diamondStroke then tween(diamondStroke, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1, Thickness = 0.5 }) end
        end
    end)
    hf.Effects[#hf.Effects + 1] = gui
    task.delay(0.36, function()
        if gui then pcall(function() if gui.Parent then gui:Destroy() end end) end
        if anchor then pcall(function() if anchor.Parent then anchor:Destroy() end end) end
        local list = hf.Effects
        for i = #list, 1, -1 do
            if list[i] == gui then table.remove(list, i) end
        end
    end)
end
function State.HitFeedback.trigger(model, part, pos, killed)
    local hf = State.HitFeedback
    local now = os.clock()
    if Config.Hit.Sound and (now - (hf.LastSoundAt or 0)) >= 0.035 then
        hf.LastSoundAt = now
        State.HitFeedback.playSound(killed)
    end
    if Config.Hit.Effect then
        State.HitFeedback.spawnEffect(model, part, pos, killed)
    end
end
function State.HitFeedback.step()
    local hf = State.HitFeedback
    if not State.Alive then return end
    local now = os.clock()
    local fired = (now - (State.LastFireStamp or 0)) <= 0.85
    local recent = hf.Recent
    local recentPos = hf.RecentPos
    local hasFresh = (now - (hf.RecentAt or 0)) <= 1.0
    local seen = hf.Seen
    local alive = {}
    -- Iterate all players directly (not State.PlayerList): a killed target is
    -- removed from PlayerList the same frame its health reaches 0, but the hit
    -- feedback still has to fire for that killing shot.
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local model = plr.Character
            local hum = model and model:FindFirstChildOfClass("Humanoid")
            if model and hum then
                alive[model] = true
                local hp = tonumber(hum.Health) or 0
                local prev = seen[model]
                if prev == nil then
                    seen[model] = hp
                else
                    if hp < prev - 0.25 and prev > 0 then
                        local stamp = recent[model]
                        local ours = fired and ((stamp and (now - stamp) <= 1.2) or not hasFresh)
                        local part, pos = nil, recentPos[model]
                        if State.SilentPart and State.SilentPart.Parent then
                            local okOwn, own = pcall(function() return State.SilentPart:IsDescendantOf(model) end)
                            if okOwn and own then
                                part, pos = State.SilentPart, State.SilentPos
                                if fired then ours = true end
                            end
                        end
                        if not part then
                            local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
                            if head and head:IsA("BasePart") then
                                part = head
                                pos = head.Position
                            end
                        end
                        if ours and (part or pos) then
                            State.HitFeedback.trigger(model, part, pos, hp <= 0)
                        end
                    end
                    seen[model] = hp
                end
            end
        end
    end
    for m in pairs(seen) do
        if not alive[m] then seen[m] = nil end
    end
    for m, stamp in pairs(recent) do
        if now - stamp > 2.5 or not alive[m] then recent[m] = nil end
    end
    for m in pairs(recentPos) do
        if not alive[m] then recentPos[m] = nil end
    end
end
function State.HitFeedback.clear()
    local hf = State.HitFeedback
    for _, obj in ipairs(hf.Effects) do
        pcall(function() if obj and obj.Parent then obj:Destroy() end end)
    end
    table.clear(hf.Effects)
    if hf.Voices then
        for _, v in ipairs(hf.Voices) do
            pcall(function() if v and v.Parent then v:Destroy() end end)
        end
    end
    table.clear(hf.Voices)
    if hf.Sound then pcall(function() if hf.Sound.Parent then hf.Sound:Destroy() end end) end
    hf.Sound = nil
    hf.VoiceIndex = 0
    table.clear(hf.Seen)
    table.clear(hf.Recent)
    table.clear(hf.RecentPos)
    hf.RecentAt, hf.LastSoundAt = 0, 0
end


end)();

-- ============================================================================
-- MODULE: features/14_skin.lua
-- Локальный скин персонажа Tung Tung Tung Sahur и процедурная анимация конечностей.
-- ============================================================================
(function()
-- ============================================================================
-- LOCAL CHARACTER SKIN  (Tung Tung Tung Sahur - integrated asset version)
-- The main Visuals > Character Skin toggle owns this feature.
-- ============================================================================
do
    State.Skin = { Model = nil, Character = nil, NextTry = 0 }

    local function skinIsEnabled()
        return State.Alive and Config.ESP ~= nil and Config.ESP.TungSkin == true
    end

local ASSET_ID = 137189209569355
-- Adjust these only if the downloaded model faces the wrong direction or
-- sits too high/low on your avatar.
local YAW_OFFSET_DEGREES = 0
local HEIGHT_OFFSET = 0
local HEIGHT_MULTIPLIER = 1.05

local SkinState = {
    Template = nil,
    Model = nil,
    Character = nil,
    Hidden = {},
    HideConnection = nil,
    Loading = false,
    BoxOffset = nil,
    BoxSize = nil,
    FloorRootOffset = nil,
    FloorRayParams = nil,
    MobilitySnapshot = nil,
    LimbAnimation = nil,
    AnimationWarned = false,
    Attack = {StartedAt = -10, LastTriggered = -10, Side = 1},
    AttackConnections = {},
    BoundTools = setmetatable({}, {__mode = "k"}),
}

local function safeDestroy(instance)
    if instance then
        pcall(function()
            instance:Destroy()
        end)
    end
end

local function loadAssetObjects()
    -- Preferred path for executor environments.
    local ok, objectsOrError = pcall(function()
        return game:GetObjects("rbxassetid://" .. tostring(ASSET_ID))
    end)

    if ok and type(objectsOrError) == "table" and #objectsOrError > 0 then
        return objectsOrError
    end

    -- Fallback: this may work only when the experience has permission to
    -- insert this asset. In a normal LocalScript it is commonly restricted.
    local insertOk, insertedOrError = pcall(function()
        local InsertService = game:GetService("InsertService")
        return InsertService:LoadAsset(ASSET_ID)
    end)

    if insertOk and insertedOrError then
        return { insertedOrError }
    end

    local firstError = tostring(objectsOrError)
    local secondError = tostring(insertedOrError)
    error("Could not load asset " .. ASSET_ID .. ". GetObjects: " .. firstError .. " | InsertService: " .. secondError)
end

local function isExecutable(instance)
    return instance:IsA("Script")
        or instance:IsA("LocalScript")
        or instance:IsA("ModuleScript")
        or instance:IsA("Tool")
        or instance:IsA("RemoteEvent")
        or instance:IsA("RemoteFunction")
        or instance:IsA("BindableEvent")
        or instance:IsA("BindableFunction")
        or instance:IsA("ProximityPrompt")
        or instance:IsA("ClickDetector")
end

local function collectBaseParts(model)
    local parts = {}
    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("BasePart") then
            table.insert(parts, descendant)
        end
    end
    return parts
end

local function findModelRoot(model, parts)
    local preferredNames = {
        "HumanoidRootPart",
        "RootPart",
        "Root",
        "LowerTorso",
        "Torso",
        "Body",
        "Main",
    }

    for _, wantedName in ipairs(preferredNames) do
        local candidate = model:FindFirstChild(wantedName, true)
        if candidate and candidate:IsA("BasePart") then
            return candidate
        end
    end

    if model.PrimaryPart and model.PrimaryPart:IsA("BasePart") then
        return model.PrimaryPart
    end

    if #parts == 0 then
        return nil
    end

    -- For models without a named root, use the part nearest the visual center.
    local ok, boxCFrame = pcall(function()
        local cf = model:GetBoundingBox()
        return cf
    end)
    local center = ok and boxCFrame.Position or parts[1].Position
    local bestPart = parts[1]
    local bestDistance = (bestPart.Position - center).Magnitude

    for index = 2, #parts do
        local part = parts[index]
        local distance = (part.Position - center).Magnitude
        if distance < bestDistance then
            bestDistance = distance
            bestPart = part
        end
    end

    return bestPart
end

-- Keep every articulated assembly visually stable without anchoring every
-- limb. Anchoring all MeshParts freezes Motor6D motion; removing the joints
-- and rotating whole MeshParts creates visible gaps in their textures.
local function configureVisualRig(model, preferredRoot)
    local parts = collectBaseParts(model)
    local parent = {}
    for _, part in ipairs(parts) do
        parent[part] = part
    end

    local function findSet(part)
        local root = parent[part]
        if not root then return nil end
        while parent[root] ~= root do
            parent[root] = parent[parent[root]]
            root = parent[root]
        end
        return root
    end

    local function unionParts(a, b)
        if not a or not b or not parent[a] or not parent[b] then return end
        local rootA, rootB = findSet(a), findSet(b)
        if rootA and rootB and rootA ~= rootB then
            parent[rootB] = rootA
        end
    end

    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("Motor6D") or descendant:IsA("Weld") or descendant:IsA("WeldConstraint") then
            unionParts(descendant.Part0, descendant.Part1)
        end
    end

    local components = {}
    for _, part in ipairs(parts) do
        local root = findSet(part)
        if root then
            components[root] = components[root] or {}
            table.insert(components[root], part)
        end
        pcall(function()
            part.Massless = true
            part.CanCollide = false
            part.CanTouch = false
            part.CanQuery = false
            part.LocalTransparencyModifier = 0
        end)
    end

    local anchoredCount = 0
    for _, component in pairs(components) do
        local anchorPart = nil
        for _, part in ipairs(component) do
            if part == preferredRoot then
                anchorPart = part
                break
            end
        end
        if not anchorPart then
            -- Choose the largest piece as the stable root of a detached
            -- decorative assembly (for example a separate bat or armor set).
            local bestVolume = -1
            for _, part in ipairs(component) do
                local size = part.Size
                local volume = size.X * size.Y * size.Z
                if volume > bestVolume then
                    bestVolume = volume
                    anchorPart = part
                end
            end
        end

        for _, part in ipairs(component) do
            pcall(function()
                part.Anchored = (part == anchorPart)
            end)
        end
        anchoredCount += 1
    end

    return #parts, anchoredCount
end

local function prepareTemplate()
    if SkinState.Template and SkinState.Template.Parent == nil then
        return SkinState.Template
    end

    local objects = loadAssetObjects()
    local wrapper = Instance.new("Model")
    wrapper.Name = "TungTungSahur_VisualTemplate"

    for _, object in ipairs(objects) do
        if object and object.Parent ~= wrapper then
            object.Parent = wrapper
        end
    end

    -- Never execute code shipped inside a public/free model. Also remove the
    -- NPC's own Humanoid/controllers: only the player's original Humanoid must
    -- control jumping, crouching, falling and step movement.
    for _, descendant in ipairs(wrapper:GetDescendants()) do
        local isNpcController = descendant:IsA("Humanoid")
            or descendant:IsA("Animator")
            or descendant:IsA("AnimationController")
        if isExecutable(descendant) or isNpcController then
            safeDestroy(descendant)
        elseif descendant:IsA("Motor6D") or descendant:IsA("Weld") or descendant:IsA("WeldConstraint") then
            -- Keep the asset's original rig. Motor6D joints are the correct
            -- pivots for elbows/knees/shoulders; Welds keep armor and details
            -- attached to the limb they belong to.
        elseif descendant:IsA("JointInstance") or descendant:IsA("Constraint") then
            -- Remove non-rig physics constraints from the NPC, but never
            -- destroy Motor6D/Weld links that define the visual character.
            safeDestroy(descendant)
        elseif descendant.Parent then
            pcall(function()
                descendant.Archivable = true
            end)
        end
    end

    pcall(function()
        wrapper.Archivable = true
    end)

    local parts = collectBaseParts(wrapper)
    if #parts == 0 then
        safeDestroy(wrapper)
        error("The asset loaded, but no BasePart/MeshPart geometry was found.")
    end

    local modelRoot = findModelRoot(wrapper, parts)
    if not modelRoot then
        safeDestroy(wrapper)
        error("Could not find a root part in the loaded model.")
    end

    wrapper.PrimaryPart = modelRoot

    -- This is a VISUAL skin, not a second physical rig. Anchor every part
    -- and move the whole model with PivotTo on the render step. That avoids
    -- welding a second NPC assembly to the player's HumanoidRootPart, so the
    -- real character keeps its normal jump and stair/step collision behaviour.
    for _, part in ipairs(parts) do
        part.Anchored = true
        part.Massless = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
    end

    SkinState.Template = wrapper
    return wrapper
end

local function disconnectHideConnection()
    local connection = SkinState.HideConnection
    SkinState.HideConnection = nil
    if connection then
        pcall(function() connection:Disconnect() end)
    end
end

local HIDE_RENDER_BIND_NAME = "TungSahurHideAvatar_" .. tostring(LocalPlayer.UserId)

local function restoreOriginalCharacter()
    disconnectHideConnection()
    pcall(function()
        RunService:UnbindFromRenderStep(HIDE_RENDER_BIND_NAME)
    end)

    for instance, saved in pairs(SkinState.Hidden) do
        if instance then
            pcall(function()
                if saved.kind == "BasePart" then
                    if instance.Parent then
                        instance.Transparency = saved.transparency
                        instance.LocalTransparencyModifier = saved.localTransparencyModifier
                    end
                elseif saved.kind == "Transparency" then
                    if instance.Parent then
                        instance.Transparency = saved.value
                    end
                elseif saved.kind == "Enabled" then
                    if instance.Parent then
                        instance.Enabled = saved.value
                    end
                elseif saved.kind == "HumanoidDisplay" then
                    if instance.Parent then
                        instance.DisplayDistanceType = saved.distanceType
                        instance.HealthDisplayType = saved.healthType
                    end
                end
            end)
        end
    end

    table.clear(SkinState.Hidden)
end

local function isSkinDescendant(instance)
    local skin = SkinState.Model
    return skin ~= nil and (instance == skin or instance:IsDescendantOf(skin))
end

local function hideOriginalDescendant(instance)
    if not instance or isSkinDescendant(instance) then
        return
    end

    if instance:IsA("BasePart") then
        if SkinState.Hidden[instance] == nil then
            SkinState.Hidden[instance] = {
                kind = "BasePart",
                transparency = instance.Transparency,
                localTransparencyModifier = instance.LocalTransparencyModifier,
            }
        end
        -- Use BOTH properties. LocalTransparencyModifier alone can be reset
        -- by some avatar/game scripts, while Transparency=1 guarantees the
        -- original body, mesh parts and accessory handles are not rendered.
        instance.Transparency = 1
        instance.LocalTransparencyModifier = 1

    elseif instance:IsA("Decal") or instance:IsA("Texture") then
        if SkinState.Hidden[instance] == nil then
            SkinState.Hidden[instance] = {
                kind = "Transparency",
                value = instance.Transparency,
            }
        end
        instance.Transparency = 1

    elseif instance:IsA("ParticleEmitter")
        or instance:IsA("Trail")
        or instance:IsA("Beam")
        or instance:IsA("Fire")
        or instance:IsA("Smoke")
        or instance:IsA("Sparkles")
        or instance:IsA("BillboardGui")
        or instance:IsA("SurfaceGui")
        or instance:IsA("Highlight") then
        if SkinState.Hidden[instance] == nil then
            SkinState.Hidden[instance] = {
                kind = "Enabled",
                value = instance.Enabled,
            }
        end
        instance.Enabled = false

    elseif instance:IsA("Humanoid") then
        if SkinState.Hidden[instance] == nil then
            SkinState.Hidden[instance] = {
                kind = "HumanoidDisplay",
                distanceType = instance.DisplayDistanceType,
                healthType = instance.HealthDisplayType,
            }
        end
        instance.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        instance.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
    end
end

local function hideOriginalCharacter(character)
    restoreOriginalCharacter()

    -- Hide the full original avatar immediately: body parts, face, accessories,
    -- layered clothing handles and the default name/health display.
    for _, descendant in ipairs(character:GetDescendants()) do
        hideOriginalDescendant(descendant)
    end

    -- Also catch accessories/clothing added after spawn.
    SkinState.HideConnection = character.DescendantAdded:Connect(function(descendant)
        if not isSkinDescendant(descendant) then
            hideOriginalDescendant(descendant)
        end
    end)

    -- Some experiences re-apply character transparency every frame. Re-enforce
    -- invisibility from the saved list so the normal avatar cannot flash back in.
    pcall(function()
        RunService:UnbindFromRenderStep(HIDE_RENDER_BIND_NAME)
        RunService:BindToRenderStep(HIDE_RENDER_BIND_NAME, Enum.RenderPriority.Last.Value - 2, function()
            if not skinIsEnabled() or SkinState.Character ~= character then
                return
            end
            for instance, saved in pairs(SkinState.Hidden) do
                if instance and instance.Parent then
                    pcall(function()
                        if saved.kind == "BasePart" then
                            instance.Transparency = 1
                            instance.LocalTransparencyModifier = 1
                        elseif saved.kind == "Transparency" then
                            instance.Transparency = 1
                        elseif saved.kind == "Enabled" then
                            instance.Enabled = false
                        elseif saved.kind == "HumanoidDisplay" then
                            instance.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                            instance.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
                        end
                    end)
                end
            end
        end)
    end)
end

local FOLLOW_BIND_NAME = "TungSahurSkinFollow_" .. tostring(LocalPlayer.UserId)

local function stopFollowing()
    pcall(function()
        RunService:UnbindFromRenderStep(FOLLOW_BIND_NAME)
    end)
    SkinState.BoxOffset = nil
    SkinState.BoxSize = nil
    SkinState.FloorRootOffset = nil
    SkinState.FloorRayParams = nil
    SkinState.LimbAnimation = nil
end

local function isCharacterAirborne(root, humanoid)
    -- Do not rely on Humanoid state or FloorMaterial alone: some games keep
    -- reporting Running/Ground for a few frames while the character is already
    -- descending. In v5 that let the long floor ray snap the visual model down.
    -- Keep following the real root until vertical speed settles at landing.
    local state = humanoid:GetState()
    if state == Enum.HumanoidStateType.Jumping
        or state == Enum.HumanoidStateType.Freefall
        or state == Enum.HumanoidStateType.FallingDown then
        return true
    end

    if humanoid.FloorMaterial == Enum.Material.Air then
        return true
    end

    local velocityY = root.AssemblyLinearVelocity.Y
    -- Positive = rising, negative = falling. The lower threshold is deliberate:
    -- it catches descent even if the experience prematurely reports Ground.
    -- At touchdown vertical velocity settles near zero and floor alignment resumes.
    if velocityY > 2.5 or velocityY < -2.5 then
        return true
    end

    return false
end

local function getDefaultFloorRootOffset(root, humanoid)
    -- HumanoidRootPart normally stays a nearly constant distance above the
    -- support surface. Use that stable relationship instead of snapping the
    -- visual mesh to whatever distant floor happens to be below a ledge.
    local offset = humanoid.HipHeight + (root.Size.Y * 0.5)
    if humanoid.RigType == Enum.HumanoidRigType.R6 then
        offset = math.max(offset, 3)
    end
    return math.max(offset, 2.2)
end

local function getEstimatedFloorY(root, humanoid)
    local airborne = isCharacterAirborne(root, humanoid)
    local floorOffset = SkinState.FloorRootOffset or getDefaultFloorRootOffset(root, humanoid)
    SkinState.FloorRootOffset = floorOffset

    -- Critical edge fix: never cast a long ray to a lower floor. When the
    -- player walks off a ledge, a long ray can hit the ground far underneath
    -- and move the visual skin down in one frame. Probe only the small support
    -- zone directly below the root, and reject hits that imply a sudden change
    -- in the root-to-floor distance.
    local params = SkinState.FloorRayParams
    if not airborne and params then
        local origin = root.Position + Vector3.new(0, 0.25, 0)
        local probeLength = math.clamp(floorOffset + 0.65, 3.2, 5.25)
        local result = workspace:Raycast(origin, Vector3.new(0, -probeLength, 0), params)

        if result and result.Normal.Y > 0.55 then
            local candidateOffset = root.Position.Y - result.Position.Y
            local difference = candidateOffset - floorOffset

            -- Small changes are blended gradually (e.g. uneven ground). A
            -- lower platform beyond this tolerance is ignored, so it cannot
            -- pull the model down while the character is still at the ledge.
            if math.abs(difference) <= 0.45 then
                SkinState.FloorRootOffset = floorOffset + difference * 0.12
                floorOffset = SkinState.FloorRootOffset
            end
        end
    end

    -- On stairs, edges, jumps and falls, the model keeps the same calibrated
    -- offset from the real root. Its Y position therefore follows the player's
    -- full vertical motion continuously, without floor snapping.
    return root.Position.Y - floorOffset
end

-- ============================================================================
-- RIG-SAFE PROCEDURAL LIMB ANIMATION
-- ============================================================================
-- Animate the asset's actual joints (Motor6D) or skinned Bones. Never move a
-- whole textured MeshPart by its CFrame: doing so separates adjoining surfaces
-- and creates holes/seams. If the uploaded asset is a single unrigged mesh,
-- independent leg bending is not possible without adding a real rig in Studio.
local function compactName(value)
    return string.lower(tostring(value or "")):gsub("[^%w]", "")
end

local function includesName(value, terms)
    local compact = compactName(value)
    for _, term in ipairs(terms) do
        if string.find(compact, term, 1, true) then
            return true
        end
    end
    return false
end

local function classifyRigLimb(nameText, fallbackSide)
    local compact = compactName(nameText)
    local side = nil
    if string.find(compact, "left", 1, true) then
        side = -1
    elseif string.find(compact, "right", 1, true) then
        side = 1
    else
        side = fallbackSide
    end
    if not side then
        return nil, nil
    end

    local kind = nil
    -- Distal limb joints must be classified before generic arm/leg matches.
    if includesName(compact, {"knee", "lowerleg", "calf", "shin"}) then
        kind = "Knee"
    elseif includesName(compact, {"ankle", "foot", "toe"}) then
        kind = "Ankle"
    elseif includesName(compact, {"hip", "upperleg", "upleg", "thigh"}) then
        kind = "Hip"
    elseif includesName(compact, {"leg"}) then
        -- A generic LeftLeg/RightLeg joint is treated as the leg root (hip),
        -- never as a knee. Only explicit Knee/LowerLeg/Calf joints bend the knee.
        -- This avoids folding the entire leg at an incorrectly inferred pivot.
        kind = "Hip"
    elseif includesName(compact, {"elbow", "forearm", "lowerarm"}) then
        kind = "Elbow"
    elseif includesName(compact, {"wrist", "hand"}) then
        kind = "Wrist"
    elseif includesName(compact, {"shoulder", "upperarm", "arm"}) then
        kind = "Shoulder"
    end

    return kind, side
end

local function classifyMotor(motor, boxCFrame)
    local part0 = motor.Part0
    local part1 = motor.Part1
    local text = tostring(motor.Name or "") .. " "
        .. tostring(part1 and part1.Name or "")
    local fallbackSide = nil

    if part1 then
        local localPosition = boxCFrame:PointToObjectSpace(part1.Position)
        if math.abs(localPosition.X) > 0.02 then
            fallbackSide = localPosition.X < 0 and -1 or 1
        end
    end

    local kind, side = classifyRigLimb(text, fallbackSide)
    if not kind then
        -- Some creator rigs use a generic Motor6D name while storing the
        -- useful limb name on Part0 instead of Part1.
        kind, side = classifyRigLimb(tostring(motor.Name or "") .. " " .. tostring(part0 and part0.Name or ""), fallbackSide)
    end
    return kind, side
end

local function classifyBone(bone, boxCFrame)
    local names = {}
    local current = bone
    while current do
        table.insert(names, 1, tostring(current.Name or ""))
        current = current.Parent
        if current and current:IsA("Model") then break end
    end

    local localPosition = boxCFrame:PointToObjectSpace(bone.WorldPosition)
    local positionSide = math.abs(localPosition.X) > 0.02 and (localPosition.X < 0 and -1 or 1) or nil
    local ancestorText = table.concat(names, " ")
    local ownName = tostring(bone.Name or "")
    local ancestorCompact = compactName(ancestorText)
    local ancestorSide = nil
    if string.find(ancestorCompact, "left", 1, true) then
        ancestorSide = -1
    elseif string.find(ancestorCompact, "right", 1, true) then
        ancestorSide = 1
    end

    -- Prefer the bone's own name for the joint type. Using the full parent path
    -- alone can misread a lower-leg bone as another hip because its parent is
    -- named LeftUpLeg/RightUpLeg.
    local kind, side = classifyRigLimb(ownName, ancestorSide or positionSide)
    if kind then
        return kind, side
    end
    return classifyRigLimb(ancestorText, positionSide)
end

local function prepareLimbAnimation(model)
    local boxCFrame = model:GetBoundingBox()
    local motors = {}
    local bones = {}
    local counts = {Hip = 0, Knee = 0, Ankle = 0, Shoulder = 0, Elbow = 0, Wrist = 0}

    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("Motor6D") then
            local kind, side = classifyMotor(descendant, boxCFrame)
            if kind and side then
                counts[kind] = (counts[kind] or 0) + 1
                table.insert(motors, {
                    Instance = descendant,
                    Kind = kind,
                    Side = side,
                    Key = "Motor" .. tostring(#motors + 1),
                    BaseTransform = descendant.Transform,
                })
            end
        elseif descendant:IsA("Bone") then
            local kind, side = classifyBone(descendant, boxCFrame)
            if kind and side then
                counts[kind] = (counts[kind] or 0) + 1
                table.insert(bones, {
                    Instance = descendant,
                    Kind = kind,
                    Side = side,
                    Key = "Bone" .. tostring(#bones + 1),
                    BaseTransform = descendant.Transform,
                })
            end
        end
    end

    SkinState.LimbAnimation = {
        Motors = motors,
        Bones = bones,
        Angles = {},
        StartedAt = os.clock(),
    }

    if #motors == 0 and #bones == 0 then
        if not SkinState.AnimationWarned then
            SkinState.AnimationWarned = true
            warn("[TungSahurSkin] No named Motor6D joints or skinned Bones were found. Texture-safe limb bending requires an actual rig; the mesh will stay intact rather than being split apart.")
        end
    else
        print(string.format(
            "[TungSahurSkin] Rig-safe animation ready: %d Motor6D, %d Bones | hips %d, knees %d, ankles %d, shoulders %d, elbows %d, wrists %d.",
            #motors, #bones, counts.Hip, counts.Knee, counts.Ankle,
            counts.Shoulder, counts.Elbow, counts.Wrist
        ))
        if counts.Knee == 0 then
            warn("[TungSahurSkin] No separate knee joints/Bones were found. The asset can swing its legs from the hips, but true knee bending requires lower-leg joints in the model rig.")
        end
    end
end

local function getLegJointSwing(kind, side, phase, moveAmount, airborne, velocityY)
    local sidePhase = side < 0 and 0 or math.pi
    local stride = math.sin(phase + sidePhase)
    local amplitude = math.clamp(moveAmount, 0, 1)

    -- Keep gait subtle. The knees flex only slightly during the forward swing;
    -- large angles were causing the legs to look detached or mechanically folded.
    if airborne then
        if kind == "Hip" then
            return math.rad(5) * (side < 0 and 1 or -1)
        elseif kind == "Knee" then
            return math.rad(7)
        elseif kind == "Ankle" then
            return math.rad(-2)
        end
        return 0
    end

    if amplitude > 0.04 then
        if kind == "Hip" then
            return stride * math.rad(16) * amplitude
        elseif kind == "Knee" then
            return math.max(0, stride) * math.rad(10) * amplitude
        elseif kind == "Ankle" then
            return -stride * math.rad(4) * amplitude
        end
    end

    return 0
end

local function triggerAttack(side)
    if not skinIsEnabled() or not SkinState.Model or not SkinState.Model.Parent then
        return
    end

    local now = os.clock()
    -- Tool.Activated and MouseButton1 can fire for the same swing. Debounce them
    -- together, but still allow a new swing at a natural attack cadence.
    if now - (SkinState.Attack.LastTriggered or -10) < 0.14 then
        return
    end

    SkinState.Attack.LastTriggered = now
    SkinState.Attack.StartedAt = now
    SkinState.Attack.Side = (side == -1) and -1 or 1
end

local function getAttackEnvelope(elapsed)
    if elapsed < 0 or elapsed >= 0.42 then
        return 0
    elseif elapsed < 0.07 then
        return (elapsed / 0.07) * 0.28
    elseif elapsed < 0.14 then
        local alpha = (elapsed - 0.07) / 0.07
        return 0.28 + alpha * 0.72
    end

    local alpha = math.clamp((elapsed - 0.14) / 0.28, 0, 1)
    -- Smooth recovery, with no abrupt snap back to the idle pose.
    local smooth = alpha * alpha * (3 - 2 * alpha)
    return 1 - smooth
end

local function getAttackJointSwing(kind, side, attackSide, attackWeight)
    if side ~= attackSide or attackWeight <= 0 then
        return 0
    end

    if kind == "Shoulder" then
        return math.rad(-52) * attackWeight
    elseif kind == "Elbow" then
        return math.rad(34) * attackWeight
    elseif kind == "Wrist" then
        return math.rad(-7) * attackWeight
    end
    return 0
end

local function applyLimbAnimation(skin, skinPivot, root, humanoid, deltaTime)
    local animation = SkinState.LimbAnimation
    if not animation then return end

    local elapsed = os.clock() - animation.StartedAt
    local velocity = root.AssemblyLinearVelocity
    local horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
    local referenceSpeed = math.max(tonumber(humanoid.WalkSpeed) or 16, 8)
    local moveAmount = math.clamp(horizontalSpeed / referenceSpeed, 0, 1)
    if humanoid.MoveDirection.Magnitude > 0.05 then
        moveAmount = math.max(moveAmount, 0.22)
    end

    local airborne = isCharacterAirborne(root, humanoid)
    local frequency = 5.2 + math.clamp(horizontalSpeed, 0, 18) * 0.16
    local phase = elapsed * frequency
    local blend = 1 - math.exp(-math.clamp(deltaTime or (1 / 60), 1 / 240, 0.1) * 18)
    local attackElapsed = os.clock() - (SkinState.Attack.StartedAt or -10)
    local attackWeight = getAttackEnvelope(attackElapsed)
    local attackSide = SkinState.Attack.Side or 1

    local function targetFor(kind, side)
        if kind == "Hip" or kind == "Knee" or kind == "Ankle" then
            return getLegJointSwing(kind, side, phase, moveAmount, airborne, velocity.Y)
        elseif kind == "Shoulder" or kind == "Elbow" or kind == "Wrist" then
            -- Arms are deliberately still during idle, walking, jumping and falling.
            -- They move only while an attack input/animation is detected.
            return getAttackJointSwing(kind, side, attackSide, attackWeight)
        end
        return 0
    end

    for _, jointData in ipairs(animation.Motors) do
        local joint = jointData.Instance
        if joint and joint.Parent then
            local targetAngle = targetFor(jointData.Kind, jointData.Side)
            local previousAngle = animation.Angles[jointData.Key] or 0
            local angle = previousAngle + (targetAngle - previousAngle) * blend
            animation.Angles[jointData.Key] = angle
            pcall(function()
                joint.Transform = jointData.BaseTransform * CFrame.Angles(angle, 0, 0)
            end)
        end
    end

    for _, boneData in ipairs(animation.Bones) do
        local bone = boneData.Instance
        if bone and bone.Parent then
            local targetAngle = targetFor(boneData.Kind, boneData.Side)
            local previousAngle = animation.Angles[boneData.Key] or 0
            local angle = previousAngle + (targetAngle - previousAngle) * blend
            animation.Angles[boneData.Key] = angle
            pcall(function()
                bone.Transform = boneData.BaseTransform * CFrame.Angles(angle, 0, 0)
            end)
        end
    end
end

local function disconnectAttackWatch()
    for _, connection in ipairs(SkinState.AttackConnections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(SkinState.AttackConnections)
    SkinState.BoundTools = setmetatable({}, {__mode = "k"})
end

local function watchAttackInputs(character)
    disconnectAttackWatch()

    local function addConnection(signal, callback)
        local ok, connection = pcall(function()
            return signal:Connect(callback)
        end)
        if ok and connection then
            table.insert(SkinState.AttackConnections, connection)
        end
    end

    local function bindTool(tool)
        if not tool or not tool:IsA("Tool") or SkinState.BoundTools[tool] then
            return
        end
        SkinState.BoundTools[tool] = true
        local lowerName = string.lower(tool.Name or "")
        local attackSide = string.find(lowerName, "left", 1, true) and -1 or 1
        addConnection(tool.Activated, function()
            triggerAttack(attackSide)
        end)
    end

    if character then
        for _, child in ipairs(character:GetChildren()) do
            bindTool(child)
        end
        addConnection(character.ChildAdded, bindTool)
    end

    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, child in ipairs(backpack:GetChildren()) do
            bindTool(child)
        end
        addConnection(backpack.ChildAdded, bindTool)
    end

    -- Some games play a named attack animation without a Tool. Watch the real
    -- avatar's Animator as a secondary signal, while ignoring locomotion tracks.
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if animator then
        addConnection(animator.AnimationPlayed, function(track)
            local trackName = string.lower(tostring(track and track.Name or ""))
            local animationName = ""
            pcall(function()
                animationName = string.lower(tostring(track.Animation and track.Animation.Name or ""))
            end)
            local combined = trackName .. " " .. animationName
            if string.find(combined, "attack", 1, true)
                or string.find(combined, "punch", 1, true)
                or string.find(combined, "swing", 1, true)
                or string.find(combined, "melee", 1, true)
                or string.find(combined, "hit", 1, true) then
                triggerAttack(1)
            end
        end)
    end
    -- The main menu owns the skin toggle. Mouse1 remains an attack signal so
    -- the replacement arms animate when the player attacks.
    addConnection(UserInputService.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            triggerAttack(1)
        end
    end)
end

local function updateSkinPosition(deltaTime)
    local skin = SkinState.Model
    local character = SkinState.Character
    local boxOffset = SkinState.BoxOffset
    local boxSize = SkinState.BoxSize
    if not skinIsEnabled() or not skin or not skin.Parent or not character or not boxOffset or not boxSize then
        return
    end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not root:IsA("BasePart") or not humanoid then
        return
    end

    local floorY = getEstimatedFloorY(root, humanoid)
    -- Align the visual model's bounding-box bottom with the detected floor.
    -- The +0.06 prevents the toes from z-fighting or clipping into the ground.
    local boxCenter = Vector3.new(
        root.Position.X,
        floorY + (boxSize.Y * 0.5) + HEIGHT_OFFSET + 0.06,
        root.Position.Z
    )
    local targetBox = CFrame.new(boxCenter)
        * root.CFrame.Rotation
        * CFrame.Angles(0, math.rad(YAW_OFFSET_DEGREES), 0)

    local targetPivot = targetBox * boxOffset:Inverse()
    local moved = pcall(function()
        skin:PivotTo(targetPivot)
    end)
    if moved then
        applyLimbAnimation(skin, skin:GetPivot(), root, humanoid, deltaTime)
    end
end

local function startFollowing()
    pcall(function()
        RunService:UnbindFromRenderStep(FOLLOW_BIND_NAME)
    end)

    local character = SkinState.Character
    local skin = SkinState.Model
    if not character or not skin then
        return
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { character, skin }
    params.IgnoreWater = true
    params.RespectCanCollide = true
    SkinState.FloorRayParams = params

    -- Cache the model's bounding-box transform relative to its pivot. It stays
    -- constant, so every frame we can align the feet precisely without physics.
    local pivot = skin:GetPivot()
    local boxCFrame, boxSize = skin:GetBoundingBox()
    SkinState.BoxOffset = pivot:ToObjectSpace(boxCFrame)
    SkinState.BoxSize = boxSize
    prepareLimbAnimation(skin)

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if root and humanoid then
        -- Prime a stable HRP-to-floor offset. The probe is deliberately short:
        -- it must not discover a lower floor through a ledge or platform edge.
        SkinState.FloorRootOffset = getDefaultFloorRootOffset(root, humanoid)
        if not isCharacterAirborne(root, humanoid) then
            local origin = root.Position + Vector3.new(0, 0.25, 0)
            local probeLength = math.clamp(SkinState.FloorRootOffset + 0.65, 3.2, 5.25)
            local result = workspace:Raycast(origin, Vector3.new(0, -probeLength, 0), params)
            if result and result.Normal.Y > 0.55 then
                local candidateOffset = root.Position.Y - result.Position.Y
                if math.abs(candidateOffset - SkinState.FloorRootOffset) <= 0.45 then
                    SkinState.FloorRootOffset = candidateOffset
                end
            end
        end
    end

    updateSkinPosition()
    RunService:BindToRenderStep(FOLLOW_BIND_NAME, Enum.RenderPriority.Last.Value, updateSkinPosition)
end

-- Remove visual models left behind by the earlier weld-based versions.
-- Those old models contained an NPC rig attached to the player's physics root.
local LEGACY_SKIN_NAMES = {
    TungTungSahur_LocalSkin = true,
    RWEESNE_TungSahurSkin = true,
}

local function clearLegacySkin(character)
    if not character then
        return
    end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Model") and LEGACY_SKIN_NAMES[child.Name] then
            safeDestroy(child)
        end
    end
end

local MOBILITY_STATES = {
    Enum.HumanoidStateType.Jumping,
    Enum.HumanoidStateType.Climbing,
}

local function restoreCharacterMobility()
    local snapshot = SkinState.MobilitySnapshot
    SkinState.MobilitySnapshot = nil
    if not snapshot then
        return
    end

    local humanoid = snapshot.Humanoid
    if not humanoid or not humanoid.Parent then
        return
    end

    pcall(function()
        humanoid.UseJumpPower = snapshot.UseJumpPower
        humanoid.JumpPower = snapshot.JumpPower
        humanoid.JumpHeight = snapshot.JumpHeight
        humanoid.MaxSlopeAngle = snapshot.MaxSlopeAngle
        for state, wasEnabled in pairs(snapshot.States) do
            humanoid:SetStateEnabled(state, wasEnabled)
        end
    end)
end

local function ensureCharacterMobility(humanoid)
    if not humanoid or not humanoid.Parent then
        return
    end
    if SkinState.MobilitySnapshot and SkinState.MobilitySnapshot.Humanoid == humanoid then
        return
    end

    restoreCharacterMobility()

    local stateValues = {}
    for _, state in ipairs(MOBILITY_STATES) do
        local ok, value = pcall(function()
            return humanoid:GetStateEnabled(state)
        end)
        if ok then
            stateValues[state] = value
        end
    end

    SkinState.MobilitySnapshot = {
        Humanoid = humanoid,
        UseJumpPower = humanoid.UseJumpPower,
        JumpPower = humanoid.JumpPower,
        JumpHeight = humanoid.JumpHeight,
        MaxSlopeAngle = humanoid.MaxSlopeAngle,
        States = stateValues,
    }

    -- Do not change walk speed or crouch settings. Only restore jump/climb
    -- states if the previous NPC attachment left them disabled, and avoid a
    -- zero jump setting while this visual-only skin is active.
    pcall(function()
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, true)
        if humanoid.UseJumpPower then
            if humanoid.JumpPower <= 0 then
                humanoid.JumpPower = 50
            end
        elseif humanoid.JumpHeight <= 0 then
            humanoid.JumpHeight = 7.2
        end
        if humanoid.MaxSlopeAngle < 45 then
            humanoid.MaxSlopeAngle = 45
        end
    end)
end

local function detachSkin()
    stopFollowing()
    disconnectAttackWatch()
    SkinState.Attack.StartedAt = -10

    local oldModel = SkinState.Model
    SkinState.Model = nil
    SkinState.Character = nil
    State.Skin.Model = nil
    State.Skin.Character = nil

    safeDestroy(oldModel)
    restoreOriginalCharacter()
    restoreCharacterMobility()
end

local function attachSkin(character)
    if not skinIsEnabled() then
        return false
    end

    if not character or not character.Parent then
        return false
    end

    detachSkin()
    clearLegacySkin(character)

    local playerRoot = character:FindFirstChild("HumanoidRootPart")
        or character:WaitForChild("HumanoidRootPart", 10)
    local playerHumanoid = character:FindFirstChildOfClass("Humanoid")

    if not playerRoot or not playerRoot:IsA("BasePart") then
        warn("[TungSahurSkin] Character HumanoidRootPart was not found.")
        return false
    end
    if not playerHumanoid or playerHumanoid.Health <= 0 then
        warn("[TungSahurSkin] Character is not alive yet.")
        return false
    end
    if not skinIsEnabled() then
        return false
    end

    local ok, templateOrError = pcall(prepareTemplate)
    if not ok then
        warn("[TungSahurSkin] " .. tostring(templateOrError))
        return false
    end
    if not skinIsEnabled() then
        return false
    end

    local skin = templateOrError:Clone()
    skin.Name = "TungTungSahur_LocalSkin"

    local skinParts = collectBaseParts(skin)
    local skinRoot = findModelRoot(skin, skinParts)
    if not skinRoot then
        safeDestroy(skin)
        warn("[TungSahurSkin] Cloned model has no root part.")
        return false
    end
    skin.PrimaryPart = skinRoot

    -- Preserve the original Motor6D/Weld structure. Anchor one root per
    -- connected assembly only; all connected limbs remain free to articulate.
    -- This prevents both frozen knees and texture gaps caused by whole-part CFrame moves.
    local rigOk, rigParts, rigAnchors = pcall(configureVisualRig, skin, skinRoot)
    if not rigOk then
        for _, part in ipairs(skinParts) do
            pcall(function()
                part.LocalTransparencyModifier = 0
                part.Anchored = true
                part.Massless = true
                part.CanCollide = false
                part.CanTouch = false
                part.CanQuery = false
            end)
        end
        warn("[TungSahurSkin] Rig setup failed; using safe static visual mode: " .. tostring(rigParts))
    end

    -- Parent to Workspace, not inside the character. It is still client-local,
    -- but a second Humanoid or anchored NPC body can no longer confuse controls.
    skin.Parent = workspace

    -- Match the source model height to the avatar while preserving its shape.
    local sizeOk, modelSize = pcall(function()
        local _, size = skin:GetBoundingBox()
        return size
    end)
    if sizeOk and modelSize.Y > 0.05 then
        local characterHeight = character:GetExtentsSize().Y
        local targetHeight = math.max(characterHeight * HEIGHT_MULTIPLIER, 4)
        local factor = math.clamp(targetHeight / modelSize.Y, 0.2, 4)
        pcall(function()
            skin:ScaleTo(skin:GetScale() * factor)
        end)
    end

    -- A temporary pivot placement is enough here. startFollowing() will align
    -- the model's bounding-box bottom to the actual floor before it is shown.
    local alignOk, alignError = pcall(function()
        skin:PivotTo(CFrame.new(playerRoot.Position) * playerRoot.CFrame.Rotation)
    end)

    if not alignOk then
        safeDestroy(skin)
        warn("[TungSahurSkin] Could not position the model: " .. tostring(alignError))
        return false
    end

    SkinState.Model = skin
    SkinState.Character = character
    State.Skin.Model = skin
    State.Skin.Character = character

    -- Preserve the game's normal movement controller. These safeguards only
    -- re-enable Jumping/Climbing if disabled and repair a zero jump setting.
    ensureCharacterMobility(playerHumanoid)
    hideOriginalCharacter(character)
    startFollowing()
    watchAttackInputs(character)

    print("[TungSahurSkin] Skin enabled. Arms are still while moving and animate on Mouse1/Tool.Activated or named attack tracks. Knees use a subtle bend only on explicit knee joints. Toggle it from Visuals > Character Skin.")
    return true
end


    -- Main-client API: called from the existing Heartbeat loop and Unload().
    function State.Skin.clear()
        detachSkin()
        SkinState.Loading = false
        if SkinState.Template then
            safeDestroy(SkinState.Template)
            SkinState.Template = nil
        end
        State.Skin.Model = nil
        State.Skin.Character = nil
    end

    function State.Skin.update()
        if not State.Alive or not (Config.ESP and Config.ESP.TungSkin == true) then
            if SkinState.Model or SkinState.Character or next(SkinState.Hidden) ~= nil or SkinState.MobilitySnapshot then
                detachSkin()
            end
            return
        end

        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not character or not character.Parent or not humanoid or humanoid.Health <= 0 then
            if SkinState.Model or SkinState.Character then
                detachSkin()
            end
            return
        end

        if SkinState.Character ~= character or not SkinState.Model or not SkinState.Model.Parent then
            if SkinState.Loading then return end
            local now = os.clock()
            if now < (State.Skin.NextTry or 0) then return end

            State.Skin.NextTry = now + 1.25
            SkinState.Loading = true
            detachSkin()
            task.spawn(function()
                local ok, result = pcall(attachSkin, character)
                SkinState.Loading = false
                if not ok then
                    warn("[TungSahurSkin] " .. tostring(result))
                    detachSkin()
                elseif result ~= true then
                    detachSkin()
                end
            end)
        end
    end
end


end)();

-- ============================================================================
-- MODULE: features/15_weapon_chams.lua
-- Wireframe/цветные чамсы оружия и RGB-подсветка.
-- ============================================================================
(function()
-- ============================================================================
-- WEAPON WIREFRAME CHAMS
-- Tracks equipped Tools (all characters + viewmodels), loose Tools and
-- weapon-named Models found by a bounded workspace scan. Each weapon part gets:
--   * a bright neon SelectionBox wireframe + translucent cyan surface,
--   * a solid X-ray BoxHandleAdornment box (visible through walls),
-- plus one AlwaysOnTop Highlight silhouette per target (global budget).
-- ============================================================================
local CHAMS_DEFAULT_FILL = Color3.fromRGB(74, 204, 255)
local function getChamsColors()
    local esp = Config and Config.ESP
    local fill = esp and esp.WeaponChamsColor
    if esp and esp.WeaponChamsRGB == true then
        local speed = math.clamp(tonumber(esp.WeaponChamsRGBSpeed) or 0.45, 0.1, 3)
        fill = Color3.fromHSV((os.clock() * speed) % 1, 1, 1)
    elseif typeof(fill) ~= "Color3" then
        fill = CHAMS_DEFAULT_FILL
    end
    return fill, Util.lighten(fill, 0.52)
end
local CHAMS_MAX_TARGETS = 16
local CHAMS_MAX_PARTS = 14
local CHAMS_HIGHLIGHT_BUDGET = 20

State.WeaponChams = { Entries = {}, NextScan = 0, NextColorUpdate = 0, Active = false, LooseTools = {}, LooseModels = {}, ScanStack = nil, Watcher = nil, LastColor = nil, LastRGB = nil }

local function chamsDestroyEntry(entry)
    if not entry then return end
    for _, key in ipairs({ "Highlights", "Boxes", "Adornments" }) do
        local list = entry[key]
        entry[key] = nil
        for _, obj in ipairs(list or {}) do
            pcall(function() obj.Adornee = nil; obj:Destroy() end)
        end
    end
    entry.Parts = nil
end

function State.WeaponChams.clear()
    local wc = State.WeaponChams
    if not wc then return end
    wc.Active = false
    wc.NextScan = 0
    wc.LastColor = nil
    wc.LastRGB = nil
    wc.NextColorUpdate = 0
    wc.InitialScanDone = false
    wc.ScanStack = nil
    if wc.Watcher then pcall(function() wc.Watcher:Disconnect() end) end
    wc.Watcher = nil
    if wc.LooseTools then table.clear(wc.LooseTools) end
    if wc.LooseModels then table.clear(wc.LooseModels) end
    for key, entry in pairs(wc.Entries) do
        chamsDestroyEntry(entry)
        wc.Entries[key] = nil
    end
end

local function chamsWeaponName(text)
    local k = Util.compact(text or "")
    if k == "" then return false end
    if k:find("viewmodel", 1, true) or k:find("view", 1, true) and k:find("model", 1, true) then return true end
    for _, w in ipairs({
        "weapon", "gun", "pistol", "rifle", "shotgun", "smg", "sniper", "revolver", "launcher",
        "taser", "baton", "knife", "blade", "sword", "melee", "firearm", "handgun", "carbine",
        "muzzle", "barrel", "fps", "arms", "hands", "glock", "deagle", "magnum", "ak47", "ak74",
        "akm", "m4a1", "m16", "mp5", "mp7", "uzi", "p90", "awp", "scar", "famas", "galil",
        "vector", "tommy", "rpg", "bazooka", "minigun", "crossbow", "оруж", "пушк", "пистолет",
        "автомат", "винтовк", "ружь", "дробовик", "снайпер", "калаш", "гранатом",
    }) do
        if k:find(w, 1, true) then return true end
    end
    return false
end

local function chamsGatherToolParts(tool, budget)
    local parts, seenParts = {}, {}
    local function addPart(p)
        if #parts >= budget or seenParts[p] then return end
        local okP, isPart = pcall(function() return p:IsA("BasePart") end)
        if okP and isPart then
            seenParts[p] = true
            parts[#parts + 1] = p
        end
    end
    local okH, handle = pcall(function() return tool:FindFirstChild("Handle") end)
    if okH and handle then addPart(handle) end
    local okD, desc = pcall(function() return tool:GetDescendants() end)
    if okD and type(desc) == "table" then
        for _, d in ipairs(desc) do
            if #parts >= budget then break end
            if d ~= handle and (d:IsA("BasePart") or d:IsA("Model")) then
                if d:IsA("BasePart") then
                    addPart(d)
                elseif chamsWeaponName(d.Name) then
                    local okM, mdesc = pcall(function() return d:GetDescendants() end)
                    if okM and type(mdesc) == "table" then
                        for _, md in ipairs(mdesc) do
                            if #parts >= budget then break end
                            if md:IsA("BasePart") then addPart(md) end
                        end
                    end
                end
            end
        end
    end
    return parts
end

local function chamsGatherModelParts(root, budget)
    local parts, seenParts = {}, {}
    local function addPart(p)
        if #parts >= budget or seenParts[p] then return end
        local okP, isPart = pcall(function() return p:IsA("BasePart") end)
        if okP and isPart then
            seenParts[p] = true
            parts[#parts + 1] = p
        end
    end
    local okP, pp = pcall(function() return root.PrimaryPart end)
    if okP and pp then addPart(pp) end
    local okD, desc = pcall(function() return root:GetDescendants() end)
    if okD and type(desc) == "table" then
        for _, d in ipairs(desc) do
            if #parts >= budget then break end
            if d:IsA("BasePart") then addPart(d) end
        end
    elseif root:IsA("BasePart") then
        addPart(root)
    end
    return parts
end

local function chamsAddTarget(out, seen, key, parts)
    if #out >= CHAMS_MAX_TARGETS or not key or not key.Parent or seen[key] then return end
    -- Never track a weapon nested inside an already-tracked container (e.g. an
    -- inner "Gun" model inside a Tool): that would double every box/adornment.
    local anc = key.Parent
    while anc and anc ~= workspace do
        if seen[anc] then return end
        anc = anc.Parent
    end
    local okW, inWs = pcall(function() return key:IsDescendantOf(workspace) end)
    if not okW or not inWs or not parts or #parts == 0 then return end
    seen[key] = true
    out[#out + 1] = { Key = key, Parts = parts }
end

local function chamsUnderWeaponContainer(inst)
    local anc = inst and inst.Parent
    for _ = 1, 8 do
        if not anc or anc == workspace then return false end
        local okC, cls = pcall(function() return anc.ClassName end)
        if okC and cls == "Camera" then return false end
        local okT, isTool = pcall(function() return anc:IsA("Tool") end)
        if okT and isTool then return true end
        local okM, isModel = pcall(function() return anc:IsA("Model") end)
        if okM and isModel and chamsWeaponName(anc.Name) then return true end
        anc = anc.Parent
    end
    return false
end

local function chamsAddTool(out, seen, tool, budget)
    if #out >= CHAMS_MAX_TARGETS or not tool or seen[tool] then return end
    local okT, isTool = pcall(function() return tool:IsA("Tool") end)
    if not okT or not isTool then return end
    local parts = chamsGatherToolParts(tool, budget)
    chamsAddTarget(out, seen, tool, parts)
end

local function chamsAddWeaponContainers(out, seen, root, scanParts, budget, maxNodes)
    if not root then return end
    local okD, desc = pcall(function() return root:GetDescendants() end)
    if not okD or type(desc) ~= "table" then return end
    local n = math.min(#desc, maxNodes or 220)
    for i = 1, n do
        if #out >= CHAMS_MAX_TARGETS then break end
        local d = desc[i]
        if d:IsA("Tool") then
            chamsAddTool(out, seen, d, budget)
        elseif scanParts and d:IsA("Model") and chamsWeaponName(d.Name) then
            if not chamsUnderWeaponContainer(d) then
                chamsAddTarget(out, seen, d, chamsGatherModelParts(d, budget))
            end
        elseif scanParts and (d:IsA("BasePart") or d:IsA("MeshPart")) and chamsWeaponName(d.Name) then
            if not chamsUnderWeaponContainer(d) then
                chamsAddTarget(out, seen, d, { d })
            end
        end
    end
end

local function collectChamsTargets(out)
    local seen = {}
    local wc = State.WeaponChams
    local budget = CHAMS_MAX_PARTS
    -- 1) Local character first: equipped Tool(s) and custom weapon containers.
    local localChar = Util.getLocalCharacter()
    if localChar then chamsAddWeaponContainers(out, seen, localChar, true, budget, 260) end
    -- 2) ROB RUN's first-person weapon visuals use a player-named container
    -- under Camera.RRWeaponVisuals, not necessarily a Tool or weapon-named Model.
    local cam = workspace:FindFirstChild("Camera") or workspace.CurrentCamera
    if cam then
        local visuals = cam:FindFirstChild("RRWeaponVisuals")
        local localVisual = visuals and visuals:FindFirstChild(LocalPlayer.Name)
        if localVisual then
            chamsAddTarget(out, seen, localVisual, chamsGatherModelParts(localVisual, budget))
        end
        chamsAddWeaponContainers(out, seen, cam, true, budget, 240)
        -- Some versions parent the visuals folder directly below CurrentCamera.
        local currentCam = workspace.CurrentCamera
        if currentCam and currentCam ~= cam then
            local currentVisuals = currentCam:FindFirstChild("RRWeaponVisuals")
            local currentLocalVisual = currentVisuals and currentVisuals:FindFirstChild(LocalPlayer.Name)
            if currentLocalVisual then
                chamsAddTarget(out, seen, currentLocalVisual, chamsGatherModelParts(currentLocalVisual, budget))
            end
            chamsAddWeaponContainers(out, seen, currentCam, true, budget, 180)
        end
    end
    -- 3) Other players' equipped Tools / weapon containers.
    for _, plr in ipairs(Players:GetPlayers()) do
        if #out >= CHAMS_MAX_TARGETS then break end
        if plr ~= LocalPlayer then
            local okC, char = pcall(function() return plr.Character end)
            if okC and char then chamsAddWeaponContainers(out, seen, char, true, budget, 180) end
        end
    end
    -- 4) Loose / dropped Tools discovered by the bounded workspace scan.
    if wc and wc.LooseTools then
        for tool in pairs(wc.LooseTools) do
            if #out >= CHAMS_MAX_TARGETS then break end
            if not tool.Parent then
                wc.LooseTools[tool] = nil
            else
                chamsAddTool(out, seen, tool, budget)
            end
        end
    end
    -- 5) Free-standing weapon Models (viewmodels outside Camera, gun racks, drops).
    if wc and wc.LooseModels then
        for model in pairs(wc.LooseModels) do
            if #out >= CHAMS_MAX_TARGETS then break end
            if not model.Parent then
                wc.LooseModels[model] = nil
            elseif model:IsDescendantOf(workspace) and model:IsA("Model") and not chamsUnderWeaponContainer(model) then
                chamsAddTarget(out, seen, model, chamsGatherModelParts(model, budget))
            end
        end
    end
end

local function buildChamsEntry(target, allowHighlight)
    local parts = target.Parts
    if not parts or #parts == 0 then return nil end
    local fillColor, lineColor = getChamsColors()
    local entry = { Key = target.Key, Parts = parts, Boxes = {}, Adornments = {}, Highlights = {} }
    for _, p in ipairs(parts) do
        -- 1) Crisp neon wireframe with a translucent cyan surface.
        local okB, box = pcall(function()
            local b = Instance.new("SelectionBox")
            b.Name = "RWEESNE_WireChams"
            b.Adornee = p
            b.Color3 = lineColor
            b.Transparency = 0
            b.SurfaceColor3 = fillColor
            b.SurfaceTransparency = 0.78
            b.Visible = true
            pcall(function() b.LineThickness = 0.12 end)
            b.Parent = workspace
            return b
        end)
        if okB and box and box.Parent then entry.Boxes[#entry.Boxes + 1] = box elseif okB and box then pcall(function() box:Destroy() end) end
        -- 2) Solid X-ray glow box rendered on top of all geometry so weapons
        -- stay visible through walls and in first person.
        local okA, adorn = pcall(function()
            local a = Instance.new("BoxHandleAdornment")
            a.Name = "RWEESNE_WireChamsGlowBox"
            local sz = p.Size
            a.Size = Vector3.new(sz.X + 0.12, sz.Y + 0.12, sz.Z + 0.12)
            a.Color3 = fillColor
            a.Transparency = 0.62
            a.Adornee = p
            -- Optional properties are set individually so a client/executor
            -- without one of them still gets the remaining X-ray treatment.
            pcall(function() a.Shading = Enum.AdornShading.AlwaysOnTop end)
            pcall(function() a.AdornCullingMode = Enum.AdornCullingMode.Never end)
            pcall(function() a.AlwaysOnTop = true end)
            pcall(function() a.ZIndex = 2 end)
            a.Parent = workspace
            return a
        end)
        if okA and adorn and adorn.Parent then entry.Adornments[#entry.Adornments + 1] = adorn elseif okA and adorn then pcall(function() adorn:Destroy() end) end
    end
    -- 3) One AlwaysOnTop silhouette highlight per weapon target. Callers pass
    -- allowHighlight based on a global budget so we never exceed Roblox's
    -- 31 simultaneous Highlights per client.
    if allowHighlight and target.Key then
        local okH, hl = pcall(function()
            local h = Instance.new("Highlight")
            h.Name = "RWEESNE_WireChamsHL"
            h.Adornee = target.Key:IsA("Model") and target.Key or parts[1]
            h.FillColor = fillColor
            h.FillTransparency = 0.6
            h.OutlineColor = lineColor
            h.OutlineTransparency = 0
            h.Enabled = true
            pcall(function() h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end)
            h.Parent = workspace
            return h
        end)
        if okH and hl and hl.Parent then entry.Highlights[#entry.Highlights + 1] = hl elseif okH and hl then pcall(function() hl:Destroy() end) end
    end
    if #entry.Boxes == 0 and #entry.Adornments == 0 then
        chamsDestroyEntry(entry)
        return nil
    end
    return entry
end

local function chamsApplyEntryColors(entry, fillColor, lineColor)
    if not entry then return end
    for _, box in ipairs(entry.Boxes or {}) do
        if box and box.Parent then
            pcall(function()
                box.Color3 = lineColor
                box.SurfaceColor3 = fillColor
            end)
        end
    end
    for _, adorn in ipairs(entry.Adornments or {}) do
        if adorn and adorn.Parent then
            pcall(function() adorn.Color3 = fillColor end)
        end
    end
    for _, highlight in ipairs(entry.Highlights or {}) do
        if highlight and highlight.Parent then
            pcall(function()
                highlight.FillColor = fillColor
                highlight.OutlineColor = lineColor
            end)
        end
    end
end

local function chamsEntryValid(entry, target)
    if not entry or entry.Key ~= target.Key or not target.Key.Parent then return false end
    local parts = entry.Parts
    if not parts or #parts ~= #target.Parts or #parts == 0 then return false end
    for i, p in ipairs(parts) do
        if p ~= target.Parts[i] or not p.Parent then return false end
    end
    if #entry.Boxes + #entry.Adornments == 0 then return false end
    for _, listKey in ipairs({ "Boxes", "Adornments", "Highlights" }) do
        for _, obj in ipairs(entry[listKey] or {}) do
            if not obj.Parent or obj.Adornee == nil then return false end
        end
    end
    return true
end

local function advanceChamsScan(wc)
    local stack = wc.ScanStack
    if not stack then return end
    local processed = 0
    local started = os.clock()
    while #stack > 0 and processed < 360 and (processed < 24 or (os.clock() - started) < 0.0016) do
        local node = table.remove(stack)
        processed += 1
        if node ~= workspace then
            local okT, isTool = pcall(function() return node:IsA("Tool") end)
            if okT and isTool and node:IsDescendantOf(workspace) then
                wc.LooseTools[node] = true
            elseif wc.LooseModels then
                local okM, isModel = pcall(function() return node:IsA("Model") end)
                if okM and isModel and chamsWeaponName(node.Name) and not wc.LooseModels[node] and not chamsUnderWeaponContainer(node) then
                    local count = 0
                    for _ in pairs(wc.LooseModels) do
                        count += 1
                        if count >= 40 then break end
                    end
                    if count < 40 then wc.LooseModels[node] = true end
                end
            end
        end
        local ok, children = pcall(function() return node:GetChildren() end)
        if ok and type(children) == "table" then
            for i = 1, #children do stack[#stack + 1] = children[i] end
        end
    end
    if #stack == 0 then
        wc.ScanStack = nil
        wc.InitialScanDone = true
    end
end

function State.WeaponChams.update()
    local wc = State.WeaponChams
    if not wc then return end
    if not State.Alive then
        if wc.Active or next(wc.Entries) ~= nil or wc.Watcher then State.WeaponChams.clear() end
        return
    end
    local esp = Config and Config.ESP
    if not (esp and esp.WireframeChams == true) then
        if wc.Active or next(wc.Entries) ~= nil or wc.Watcher then State.WeaponChams.clear() end
        return
    end
    wc.Active = true
    local rgbEnabled = esp.WeaponChamsRGB == true
    local selectedChamsColor = esp.WeaponChamsColor
    if typeof(selectedChamsColor) ~= "Color3" then selectedChamsColor = CHAMS_DEFAULT_FILL end
    local styleChanged = (wc.LastRGB ~= rgbEnabled) or (not rgbEnabled and wc.LastColor ~= selectedChamsColor)
    if styleChanged then
        wc.LastRGB = rgbEnabled
        wc.LastColor = selectedChamsColor
        local fillColor, lineColor = getChamsColors()
        for _, entry in pairs(wc.Entries) do
            chamsApplyEntryColors(entry, fillColor, lineColor)
        end
    end
    local now = os.clock()
    if rgbEnabled and now >= (wc.NextColorUpdate or 0) then
        local fillColor, lineColor = getChamsColors()
        for _, entry in pairs(wc.Entries) do
            chamsApplyEntryColors(entry, fillColor, lineColor)
        end
        wc.NextColorUpdate = now + (1 / 30)
    end
    if not wc.LooseTools then wc.LooseTools = {} end
    if not wc.LooseModels then wc.LooseModels = {} end
    if not wc.Watcher then
        local okConn, conn = pcall(function()
            return workspace.DescendantAdded:Connect(function(inst)
                if not State.Alive or not wc.LooseTools then return end
                local okT, isTool = pcall(function() return inst:IsA("Tool") end)
                if okT and isTool then
                    wc.LooseTools[inst] = true
                elseif wc.LooseModels then
                    local okM, isModel = pcall(function() return inst:IsA("Model") end)
                    if okM and isModel and chamsWeaponName(inst.Name) and not chamsUnderWeaponContainer(inst) then
                        local count = 0
                        for _ in pairs(wc.LooseModels) do
                            count += 1
                            if count >= 40 then break end
                        end
                        if count < 40 then wc.LooseModels[inst] = true end
                    end
                end
            end)
        end)
        if okConn then wc.Watcher = conn end
        if not wc.InitialScanDone and not wc.ScanStack then wc.ScanStack = { workspace } end
    end
    if wc.ScanStack then advanceChamsScan(wc) end
    now = os.clock()
    if now < (wc.NextScan or 0) then return end
    wc.NextScan = now + 0.12
    local targets = {}
    collectChamsTargets(targets)
    local keep = {}
    local usedHighlights = 0
    for _, entry in pairs(wc.Entries) do
        if entry.Highlights then usedHighlights += #entry.Highlights end
    end
    for _, target in ipairs(targets) do
        local key = target.Key
        local entry = wc.Entries[key]
        if entry and not chamsEntryValid(entry, target) then
            chamsDestroyEntry(entry)
            wc.Entries[key] = nil
            entry = nil
        end
        if not entry then
            local ok, built = pcall(buildChamsEntry, target, usedHighlights < CHAMS_HIGHLIGHT_BUDGET)
            if ok and built then
                wc.Entries[key] = built
                entry = built
                if built.Highlights then usedHighlights += #built.Highlights end
            end
        end
        if entry then keep[key] = true end
    end
    for key, entry in pairs(wc.Entries) do
        if not keep[key] then
            chamsDestroyEntry(entry)
            wc.Entries[key] = nil
        end
    end
end


end)();

-- ============================================================================
-- MODULE: features/16_car_fly.lua
-- Полёт на транспорте (Car Fly).
-- ============================================================================
local CarFly = (function()
-- ============================================================================
-- CAR FLY
-- ============================================================================
local CarFly = { Part = nil, Attachment = nil, Constraint = nil, Align = nil, NoCollide = nil, Velocity = Vector3.zero, NextCollide = 0, SeatConn = nil }

function CarFly.cleanup()
    local constraint, attachment, align = CarFly.Constraint, CarFly.Attachment, CarFly.Align
    local conn, saved = CarFly.SeatConn, CarFly.NoCollide
    CarFly.Constraint, CarFly.Attachment, CarFly.Part, CarFly.Align = nil, nil, nil, nil
    CarFly.SeatConn, CarFly.Velocity, CarFly.NextCollide = nil, Vector3.zero, 0
    CarFly.YawOffset = 0
    if conn then pcall(function() conn:Disconnect() end) end
    if constraint then pcall(function() constraint:Destroy() end) end
    if align then pcall(function() align:Destroy() end) end
    if attachment then pcall(function() attachment:Destroy() end) end
    CarFly.NoCollide = nil
    if saved then
        for part, canCollide in pairs(saved) do
            pcall(function()
                if part and part.Parent then part.CanCollide = canCollide end
            end)
        end
    end
end
State.CarFlyCleanup = CarFly.cleanup

local function carFlySavePart(saved, part)
    if not part or not part:IsA("BasePart") then return end
    if saved[part] == nil then
        local ok, cc = pcall(function() return part.CanCollide end)
        saved[part] = (ok and cc) or false
    end
end

local function carFlyRefreshNoCollide(root, char)
    local saved = CarFly.NoCollide
    if not saved then saved = {}; CarFly.NoCollide = saved end
    pcall(function()
        for _, part in ipairs(root:GetConnectedParts(true)) do carFlySavePart(saved, part) end
    end)
    local model, anc = nil, root.Parent
    while anc and anc ~= workspace and anc ~= char do
        if anc:IsA("Model") then model = anc; break end
        anc = anc.Parent
    end
    if model then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then carFlySavePart(saved, d) end
        end
    end
    if char then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then carFlySavePart(saved, d) end
        end
    end
end

local function carFlyApplyVelocity(constraint, velocity, root)
    pcall(function() constraint.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector end)
    local applied = pcall(function() constraint.VectorVelocity = velocity end)
    if not applied then applied = pcall(function() constraint.Velocity = velocity end) end
    if not applied and root then pcall(function() root.AssemblyLinearVelocity = velocity end) end
end

function CarFly.step(dt)
    if not State.Alive or not Config.Rage.CarFly then
        if CarFly.Part or CarFly.Constraint or CarFly.Attachment or CarFly.Align or CarFly.NoCollide or CarFly.SeatConn then
            CarFly.cleanup()
        end
        return
    end
    local char = Util.getLocalCharacter()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = nil
    if hum and hum.Health > 0 then
        local ok, sp = pcall(function() return hum.SeatPart end)
        if ok and sp and sp:IsA("BasePart") and sp:IsDescendantOf(workspace) then seat = sp end
    end
    if not seat then
        CarFly.cleanup()
        return
    end
    if not CarFly.SeatConn and hum then
        CarFly.SeatConn = Util.connect(hum:GetPropertyChangedSignal("SeatPart"), function()
            local still = false
            pcall(function() still = hum.SeatPart ~= nil and hum.Health > 0 end)
            if not still then CarFly.cleanup() end
        end)
    end
    local root = seat
    local okR, ar = pcall(function() return seat.AssemblyRootPart end)
    if okR and ar and ar:IsA("BasePart") then root = ar end
    if root.Anchored then CarFly.cleanup(); return end
    if CarFly.Part ~= root or not CarFly.Constraint or not CarFly.Constraint.Parent or not CarFly.Attachment or not CarFly.Attachment.Parent or not CarFly.Align or not CarFly.Align.Parent then
        CarFly.cleanup()
        local attachment = new("Attachment", { Name = "RWEESNE_CarFlyAttachment", Parent = root })
        local constraint = new("LinearVelocity", { Name = "RWEESNE_CarFlyVelocity", Attachment0 = attachment, Parent = root })
        pcall(function() constraint.RelativeTo = Enum.ActuatorRelativeTo.World end)
        pcall(function() constraint.ForceLimitsEnabled = false end)
        pcall(function() constraint.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector end)
        local okF = pcall(function() constraint.MaxForce = math.huge end)
        if not okF then pcall(function() constraint.MaxForce = Vector3.new(1e6, 1e6, 1e6) end) end
        local align = new("AlignOrientation", { Name = "RWEESNE_CarFlyOrientation", Attachment0 = attachment, Parent = root })
        pcall(function() align.Mode = Enum.OrientationAlignmentMode.OneAttachment end)
        pcall(function() align.AlignType = Enum.AlignType.AllAxes end)
        pcall(function() align.PrimaryAxisOnly = false end)
        pcall(function() align.RigidityEnabled = false end)
        pcall(function() align.MaxTorque = math.huge end)
        pcall(function() align.MaxAngularVelocity = math.rad(720) end)
        pcall(function() align.Responsiveness = 35 end)
        pcall(function() align.CFrame = root.CFrame end)
        CarFly.Part, CarFly.Attachment, CarFly.Constraint, CarFly.Align = root, attachment, constraint, align
        -- Yaw between the chassis root's LookVector and the seat's facing, so
        -- turning the car works even when the root part is not aligned with
        -- the nose of the vehicle.
        local yawOffset = 0
        pcall(function()
            local rootCF, seatCF = root.CFrame, seat.CFrame
            local rl = Vector3.new(rootCF.LookVector.X, 0, rootCF.LookVector.Z)
            local sl = Vector3.new(seatCF.LookVector.X, 0, seatCF.LookVector.Z)
            if rl.Magnitude > 0.05 and sl.Magnitude > 0.05 then
                rl, sl = rl.Unit, sl.Unit
                yawOffset = math.atan2(rl:Cross(sl).Y, rl:Dot(sl))
            end
        end)
        CarFly.YawOffset = yawOffset
    end
    local now = os.clock()
    if now >= (CarFly.NextCollide or 0) then
        CarFly.NextCollide = now + 0.25
        carFlyRefreshNoCollide(root, char)
    end
    if CarFly.NoCollide then
        for part in pairs(CarFly.NoCollide) do
            local ok = pcall(function()
                if part.Parent and part.CanCollide then part.CanCollide = false end
            end)
            if not ok then CarFly.NoCollide[part] = nil end
        end
    end
    local cam = workspace.CurrentCamera
    local camCF = cam and cam.CFrame
    local camLook = camCF and camCF.LookVector or Vector3.new(0, 0, -1)
    -- Horizontal-only camera basis so W/S never sink or lift the car; vertical
    -- movement is controlled by Space/Ctrl (E/Q/C also work).
    local forward = Vector3.new(camLook.X, 0, camLook.Z)
    if forward.Magnitude < 0.05 then forward = Vector3.new(0, 0, -1) end
    forward = forward.Unit
    local right = forward:Cross(Vector3.new(0, 1, 0))
    if right.Magnitude < 0.05 then right = Vector3.new(1, 0, 0) end
    right = right.Unit
    local move = Vector3.zero
    if not Util.isTyping() then
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += forward end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= forward end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += right end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= right end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then move -= Vector3.new(0, 1, 0) end
    end
    if move.Magnitude > 1 then move = move.Unit end
    -- Turn the vehicle so its nose points along the direction of the WASD keys.
    local rootCF = root.CFrame
    local flatMove = Vector3.new(move.X, 0, move.Z)
    local desiredLook
    if flatMove.Magnitude > 0.05 then
        local faceDir = flatMove.Unit
        local yawOffset = tonumber(CarFly.YawOffset) or 0
        if math.abs(yawOffset) > 0.001 then
            faceDir = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), -yawOffset):VectorToWorldSpace(faceDir)
        end
        desiredLook = faceDir
    else
        local curLook = Vector3.new(rootCF.LookVector.X, 0, rootCF.LookVector.Z)
        if curLook.Magnitude < 0.05 then curLook = Vector3.new(rootCF.UpVector.X, 0, rootCF.UpVector.Z) end
        if curLook.Magnitude < 0.05 then curLook = Vector3.new(0, 0, -1) end
        desiredLook = curLook.Unit
    end
    local align = CarFly.Align
    if align and align.Parent then
        local targetCF = CFrame.lookAt(rootCF.Position, rootCF.Position + desiredLook, Vector3.new(0, 1, 0))
        pcall(function()
            align.RigidityEnabled = false
            align.Responsiveness = 35
            align.CFrame = targetCF
        end)
    end
    local speed = math.clamp(tonumber(Config.Rage.CarFlySpeed) or 120, 10, 1000)
    local targetVel = move * speed
    local stepDt = math.clamp(tonumber(dt) or (1 / 60), 1 / 240, 0.1)
    local blend = 1 - math.exp(-stepDt * 14)
    local curVel = (CarFly.Velocity or Vector3.zero):Lerp(targetVel, blend)
    if curVel.Magnitude < 0.05 and targetVel.Magnitude < 0.05 then curVel = Vector3.zero end
    CarFly.Velocity = curVel
    carFlyApplyVelocity(CarFly.Constraint, curVel, root)
end


return CarFly
end)();

-- ============================================================================
-- MODULE: features/17_interactions.lua
-- Auto Arrest / Auto Loot: реестр промптов, детекторов и взаимодействий.
-- ============================================================================
local Interactions = (function()
-- ============================================================================
-- AUTO ARREST / AUTO LOOT INTERACTION REGISTRY
-- ============================================================================
local Interactions = { Prompts = {}, Detectors = {}, NextScan = 0, ScanActive = false, ScanMask = nil, NextArrest = 0, NextLoot = 0, NextTool = 0, TouchCooldown = setmetatable({}, { __mode = "k" }), PromptCooldown = setmetatable({}, { __mode = "k" }), DetectorCooldown = setmetatable({}, { __mode = "k" }) }

local ARREST_WORDS = { "arrest", "arest", "apprehend", "handcuff", "handcuffs", "cuff", "cuffs", "detain", "restrain", "ziptie", "zip tie", "taser", "stungun", "stun gun", "арест", "задерж", "наручник", "наручники" }
local ARREST_EXCLUDE = { "uncuff", "unarrest", "release", "bail", "remove handcuff", "remove handcuffs", "remove cuff", "remove cuffs", "take off handcuff", "take off handcuffs", "let go", "снять наручники", "освободить" }
local LOOT_ACTIONS = { "loot", "pick up", "pickup", "take", "collect", "grab", "steal", "search", "harvest", "mine", "chop", "dig", "unbox", "withdraw", "redeem", "extract", "claim", "open", "взять", "собрать", "обыскать", "украсть", "открыть", "лутать" }
local LOOT_OBJECTS = { "loot", "pickup", "drop", "cash", "money", "dollar", "bill", "banknote", "gold", "diamond", "gem", "jewel", "jewelry", "crystal", "ore", "resource", "coin", "token", "treasure", "artifact", "relic", "crate", "chest", "safe", "locker", "bag", "stash", "register", "supply", "airdrop", "package", "corpse", "reward", "valuable", "briefcase", "duffel", "container", "box", "necklace", "painting", "vault", "stolen", "деньг", "налич", "монет", "золот", "алмаз", "сундук", "мешок", "лут", "ресурс", "награб" }
local LOOT_TEXT_EXCLUDE = { "shop", "store", "quest", "mission", "job", "tutorial", "training", "door", "gate", "elevator", "vehicle", "wardrobe", "outfit", "settings", "menu", "teleport", "checkpoint", "dialogue", "dialog", "talk", "ride", "seat", "sell", "buy", "purchase", "equip", "unequip", "damage", "kill", "hurt", "lava", "trap", "hazard", "spike", "billboard", "billiard", "cashier", "cashregister", "cashmachine", "armor", "weapon", "магазин", "квест", "дверь", "машин", "лифт", "телепорт", "лобби", "купить", "продать" }
local LOOT_ACTION_EXCLUDE = { "drop", "discard", "buy", "sell", "purchase", "talk", "speak", "enter", "exit", "drive", "sit", "ride", "equip", "unequip", "close", "cancel", "leave", "reset", "delete", "use", "выброс", "купить", "продать", "говорить", "сесть", "войти", "выйти", "использовать" }
local ARREST_TOOL_WORDS = { "handcuff", "handcuffs", "cuff", "cuffs", "arrest", "ziptie", "restrain", "detain", "taser", "stungun", "stun gun", "наручник", "наручники", "арест" }

local function wordsContain(text, list)
    local raw = tostring(text or "")
    raw = raw:gsub("(%l)(%u)", "%1 %2")
    -- Keep non-ASCII bytes (Cyrillic) and only split on whitespace / ASCII punctuation.
    local flat = Util.lowerText(raw):gsub("[%s%p]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if flat == "" then return false end
    local padded = " " .. flat .. " "
    for _, word in ipairs(list) do
        local w = Util.lowerText(word)
        if padded:find(" " .. w .. " ", 1, true) then return true end
        local cw = w:gsub("[%s%p]+", "")
        if cw ~= "" and not w:find(" ", 1, true) and (#cw >= 4 or cw:find("[^%z\1-\127]")) then
            local start = 1
            while true do
                local s, e = flat:find(cw, start, true)
                if not s then break end
                local prev = s > 1 and flat:sub(s - 1, s - 1) or " "
                local nxt = flat:sub(e + 1, e + 1)
                -- Prefix match at a word start (covers arresting/arrested etc.).
                if prev == " " and (nxt == "" or nxt:match("[%a\128-\255]")) then return true end
                start = e + 1
            end
        end
    end
    return false
end

local function classifyInteractionText(text, action)
    local low = tostring(text or ""):lower()
    if wordsContain(low, ARREST_WORDS) and not wordsContain(low, ARREST_EXCLUDE) then
        return true, false
    end
    if action and action ~= "" and wordsContain(action:lower(), LOOT_ACTION_EXCLUDE) then
        return false, false
    end
    if wordsContain(low, LOOT_TEXT_EXCLUDE) then return false, false end
    local loot = wordsContain(low, LOOT_ACTIONS) or wordsContain(low, LOOT_OBJECTS)
    return false, loot
end

local function ancestorPart(inst, depth)
    local cur = inst
    for _ = 1, depth or 4 do
        if not cur or cur == workspace then break end
        if cur:IsA("BasePart") then return cur end
        cur = cur.Parent
    end
    return nil
end

local function instanceText(inst)
    local parts = { tostring(inst.Name) }
    local p = inst.Parent
    for _ = 1, 3 do
        if not p or p == workspace then break end
        table.insert(parts, tostring(p.Name))
        p = p.Parent
    end
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if ok and type(attrs) == "table" then
        for k, v in pairs(attrs) do
            if type(v) == "string" or type(v) == "boolean" then
                table.insert(parts, tostring(k))
                table.insert(parts, tostring(v))
            end
        end
    end
    return table.concat(parts, " ")
end

local function promptText(prompt)
    local ok1, a = pcall(function() return prompt.ActionText end)
    local ok2, o = pcall(function() return prompt.ObjectText end)
    return table.concat({ (ok1 and a) or "", (ok2 and o) or "", instanceText(prompt) }, " ")
end

function Interactions.considerNode(inst, localChar)
    local cls = inst.ClassName
    if cls ~= "ProximityPrompt" and cls ~= "ClickDetector" then return end
    local isPrompt = cls == "ProximityPrompt"
    local seen = isPrompt and Interactions.ScanSeenP or Interactions.ScanSeenD
    if seen then seen[inst] = true end
    local text = isPrompt and promptText(inst) or instanceText(inst)
    local action = ""
    if isPrompt then
        local okA, a = pcall(function() return inst.ActionText end)
        if okA and type(a) == "string" then action = a end
    end
    local arrest, loot = classifyInteractionText(text, action)
    if Config.Rage.AutoArrest and not Config.Rage.AutoLoot then loot = false end
    if Config.Rage.AutoLoot and not Config.Rage.AutoArrest then arrest = false end
    local part = isPrompt and ancestorPart(inst.Parent, 4) or ancestorPart(inst.Parent, 3)
    local bucket = isPrompt and Interactions.Prompts or Interactions.Detectors
    if part and (arrest or loot) and not ownedByCharacter(inst, localChar) then
        local meta = bucket[inst]
        if not meta then meta = {}; bucket[inst] = meta end
        meta.Arrest, meta.Loot, meta.Part = arrest, loot, part
    else
        bucket[inst] = nil
    end
end

function Interactions.processScan(now)
    if not Interactions.ScanActive then
        if now < (Interactions.NextScan or 0) then return end
        Interactions.ScanActive = true
        Interactions.ScanStack = { workspace }
        Interactions.ScanSeenP = {}
        Interactions.ScanSeenD = {}
        Interactions.NextScan = now + 1.2
    end
    local stack = Interactions.ScanStack
    if not stack then Interactions.ScanActive = false; return end
    local localChar = Util.getLocalCharacter()
    local budget = 400
    local processed = 0
    local startT = os.clock()
    while processed < budget and #stack > 0 and (processed < 25 or (os.clock() - startT) < 0.0015) do
        local node = table.remove(stack)
        processed += 1
        if node ~= workspace then
            local cls = node.ClassName
            if cls == "ProximityPrompt" or cls == "ClickDetector" then
                Interactions.considerNode(node, localChar)
            end
        end
        local children = node:GetChildren()
        for i = 1, #children do stack[#stack + 1] = children[i] end
    end
    if #stack == 0 then
        local seenP, seenD = Interactions.ScanSeenP, Interactions.ScanSeenD
        for inst in pairs(Interactions.Prompts) do
            if not seenP[inst] or not inst.Parent or not inst:IsDescendantOf(workspace) then Interactions.Prompts[inst] = nil end
        end
        for inst in pairs(Interactions.Detectors) do
            if not seenD[inst] or not inst.Parent or not inst:IsDescendantOf(workspace) then Interactions.Detectors[inst] = nil end
        end
        Interactions.ScanActive = false
        Interactions.ScanStack, Interactions.ScanSeenP, Interactions.ScanSeenD = nil, nil, nil
        Interactions.NextScan = now + 1.2
    end
end

local function firePrompt(prompt)
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then return true end
    end
    return pcall(function() prompt:FirePrompt() end)
end

local function fireClickDetector(det, part)
    if type(fireclickdetector) == "function" then
        local ok = pcall(fireclickdetector, det, 0)
        if ok then return true end
    end
    if part and type(firetouchinterest) == "function" then
        local root = Util.getLocalRoot()
        if root then
            pcall(firetouchinterest, part, root, 0)
            task.delay(0.04, function() pcall(firetouchinterest, part, root, 1) end)
            return true
        end
    end
    return false
end

local function findArrestTool()
    local char = Util.getLocalCharacter()
    if not char then return nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local function scan(container)
        if not container then return nil end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") then
                if wordsContain(item.Name, ARREST_TOOL_WORDS) then return item end
                local ok, attrs = pcall(function() return item:GetAttributes() end)
                if ok and type(attrs) == "table" then
                    for k, v in pairs(attrs) do
                        if (type(v) == "string" or type(v) == "boolean") and (wordsContain(k, ARREST_TOOL_WORDS) or (type(v) == "string" and wordsContain(v, ARREST_TOOL_WORDS)) or (type(v) == "boolean" and v and wordsContain(k, ARREST_TOOL_WORDS))) then
                            return item
                        end
                    end
                end
            end
        end
        return nil
    end
    local tool = scan(char)
    if tool then return tool, char end
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    tool = scan(backpack)
    if tool then
        if hum then pcall(function() hum:EquipTool(tool) end) end
        return tool, char
    end
    return nil, char
end

local function findNearestCriminal(origin, radius)
    local best, bestDist = nil, radius
    for _, entry in ipairs(State.PlayerList) do
        if entry.Player ~= LocalPlayer and Aim.isTargetEntry(entry) and entry.Role == "Criminal" then
            local root = entry.Root
            local dist = (root.Position - origin).Magnitude
            if dist <= bestDist then best, bestDist = entry, dist end
        end
    end
    return best, bestDist
end

local function isCuffedEntry(entry)
    if not entry or not entry.Model then return false end
    local flag = Util.attrValue(entry.Model, { "cuffed", "iscuffed", "handcuffed", "ishandcuffed", "arrested", "isarrested", "detained", "isdetained", "restrained", "isrestrained" })
    return Util.hasFlag(flag)
end

local function nearestPrompt(origin, radius, field, cooldownMap, now)
    local best, bestDist = nil, radius
    for prompt, meta in pairs(Interactions.Prompts) do
        if meta[field] and prompt.Parent and meta.Part and meta.Part.Parent and prompt.Enabled ~= false then
            local cool = cooldownMap[prompt] or 0
            if now >= cool then
                local dist = (meta.Part.Position - origin).Magnitude
                if dist <= bestDist then best, bestDist = prompt, dist end
            end
        end
    end
    return best, bestDist
end

local function nearestDetector(origin, radius, field, cooldownMap, now)
    local best, bestDist = nil, radius
    for det, meta in pairs(Interactions.Detectors) do
        if meta[field] and det.Parent and meta.Part and meta.Part.Parent then
            local cool = cooldownMap[det] or 0
            if now >= cool then
                local dist = (meta.Part.Position - origin).Magnitude
                if dist <= bestDist then best, bestDist = det, dist end
            end
        end
    end
    return best, bestDist
end

local function tryAutoLootTouch(origin, radius, root, now)
    if type(firetouchinterest) ~= "function" or not root then return false end
    local ok, parts = pcall(function()
        local params = OverlapParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local filter = {}
        local lc = Util.getLocalCharacter()
        if lc then table.insert(filter, lc) end
        params.FilterDescendantsInstances = filter
        params.MaxParts = 100
        return workspace:GetPartBoundsInRadius(origin, radius, params)
    end)
    if not ok or type(parts) ~= "table" then return false end
    local best, bestDist = nil, radius
    local localChar = Util.getLocalCharacter()
    for _, part in ipairs(parts) do
        if part:IsA("BasePart") and not ownedByCharacter(part, localChar) then
            local kind = Markers.cachedClassify(part, now)
            if not kind and part.Parent and part.Parent:IsA("Model") then kind = Markers.cachedClassify(part.Parent, now) end
            if kind and now >= (Interactions.TouchCooldown[part] or 0) then
                local dist = (part.Position - origin).Magnitude
                if dist <= bestDist then best, bestDist = part, dist end
            end
        end
    end
    if best then
        Interactions.TouchCooldown[best] = now + 0.4
        pcall(firetouchinterest, best, root, 0)
        task.delay(0.045, function() if best and best.Parent and State.Alive then pcall(firetouchinterest, best, root, 1) end end)
        return true
    end
    return false
end

function Interactions.step()
    if not State.Alive or Util.isTyping() then return end
    local rage = Config.Rage
    local needArrest, needLoot = rage.AutoArrest, rage.AutoLoot
    if not needArrest and not needLoot then
        if Interactions.ScanActive then
            Interactions.ScanActive = false
            Interactions.ScanStack, Interactions.ScanSeenP, Interactions.ScanSeenD = nil, nil, nil
        end
        return
    end
    local now = os.clock()
    local mask = (needArrest and "a" or "") .. (needLoot and "l" or "")
    if Interactions.ScanMask ~= mask then
        Interactions.ScanMask = mask
        Interactions.ScanActive = false
        Interactions.ScanStack, Interactions.ScanSeenP, Interactions.ScanSeenD = nil, nil, nil
        Interactions.NextScan = 0
    end
    if Interactions.ScanActive or now >= (Interactions.NextScan or 0) then
        pcall(Interactions.processScan, now)
    end
    local root = Util.getLocalRoot()
    local char = Util.getLocalCharacter()
    if not root or not char then return end
    local origin = root.Position
    if needArrest and now >= (Interactions.NextArrest or 0) then
        local radius = math.clamp(tonumber(rage.AutoArrestRadius) or 24, 4, 100)
        local prompt = nearestPrompt(origin, radius, "Arrest", Interactions.PromptCooldown, now)
        if prompt then
            Interactions.PromptCooldown[prompt] = now + 0.45
            Interactions.NextArrest = now + 0.14
            firePrompt(prompt)
        else
            local target = findNearestCriminal(origin, radius)
            if target and not isCuffedEntry(target) then
                local tool = findArrestTool()
                if tool then
                    if tool.Parent == char then
                        Interactions.NextTool = now + 0.32
                        Interactions.NextArrest = now + 0.14
                        pcall(function() tool:Activate() end)
                    else
                        Interactions.NextArrest = now + 0.25
                    end
                else
                    Interactions.NextArrest = now + 0.3
                end
            else
                Interactions.NextArrest = now + 0.18
            end
        end
    end
    if needLoot and now >= (Interactions.NextLoot or 0) then
        local radius = math.clamp(tonumber(rage.AutoLootRadius) or 24, 4, 100)
        local prompt = nearestPrompt(origin, radius, "Loot", Interactions.PromptCooldown, now)
        if prompt then
            Interactions.PromptCooldown[prompt] = now + 0.38
            Interactions.NextLoot = now + 0.12
            firePrompt(prompt)
        else
            local det = nearestDetector(origin, radius, "Loot", Interactions.DetectorCooldown, now)
            if det then
                Interactions.DetectorCooldown[det] = now + 0.42
                Interactions.NextLoot = now + 0.14
                fireClickDetector(det, Interactions.Detectors[det] and Interactions.Detectors[det].Part)
            elseif tryAutoLootTouch(origin, radius, root, now) then
                Interactions.NextLoot = now + 0.16
            else
                Interactions.NextLoot = now + 0.22
            end
        end
    end
end
State.Interactions = Interactions


return Interactions
end)();

-- ============================================================================
-- MODULE: features/18_alerts.lua
-- Оповещения о полиции и преступниках рядом.
-- ============================================================================
(function()
-- ============================================================================
-- ALERTS
-- ============================================================================
State.AlertCooldown = {}
State.NextAlertCheck = 0
function Util.stepAlerts()
    if not State.Alive then return end
    local alerts = Config.Alerts
    if not alerts.Police and not alerts.Criminals then return end
    local now = os.clock()
    if now < (State.NextAlertCheck or 0) then return end
    State.NextAlertCheck = now + 0.45
    local root = Util.getLocalRoot()
    if not root then return end
    local origin = root.Position
    local radius = tonumber(alerts.Distance) or 150
    for _, entry in ipairs(State.PlayerList) do
        if Aim.isTargetEntry(entry) and entry.Player ~= LocalPlayer then
            local role = entry.Role
            local on = (role == "Police" and alerts.Police) or (role == "Criminal" and alerts.Criminals)
            if on then
                local dist = (entry.Root.Position - origin).Magnitude
                if dist <= radius then
                    local key = tostring(entry.Player.UserId) .. role
                    if now >= (State.AlertCooldown[key] or 0) then
                        State.AlertCooldown[key] = now + 7
                        local title = role == "Police" and Locale.t("toast.alert.police") or Locale.t("toast.alert.criminal")
                        local body = string.format("%s • %dm", tostring(entry.Name), math.floor(dist + 0.5))
                        if State.Notify then pcall(State.Notify, title, body, role == "Police" and "police" or "criminal", 3.5) end
                        if State.PlaySound then pcall(State.PlaySound, role == "Police" and "alert" or "alert") end
                    end
                end
            end
        end
    end
end


end)();

-- ============================================================================
-- MODULE: ui/19_framework.lua
-- Базовый UI-фреймворк: слушатели, темы, локализация, Util.commitConfig.
-- ============================================================================
(function()
-- ============================================================================
-- UI FRAMEWORK  (dark glass, sidebar, RU/EN, themes, toasts, indicator)
-- ============================================================================
UIRefs.Listeners = UIRefs.Listeners or {}
UIRefs.ThemeBindings = UIRefs.ThemeBindings or {}
UIRefs.LocaleCallbacks = UIRefs.LocaleCallbacks or {}
UIRefs.ThemeCallbacks = UIRefs.ThemeCallbacks or {}
UIRefs.ActiveTab = "visuals"
UIRefs.Tabs = {}
UIRefs.Pages = {}
UIRefs.SearchRows = {}
UIRefs.Palette = nil
State.MenuOpen = false
State.AutoSaveAt = 0

for _, field in ipairs(CONFIG_SCHEMA) do
    if field.path ~= "Theme" and field.path ~= "Language" then
        local listeners = UIRefs.Listeners[field.path]
        if not listeners then
            listeners = {}
            UIRefs.Listeners[field.path] = listeners
        end
        UIRefs.UIApply[field.path] = function(val)
            local list = UIRefs.Listeners[field.path] or {}
            local i = 1
            while i <= #list do
                local entry = list[i]
                if entry.Owner and not entry.Owner.Parent then
                    table.remove(list, i)
                else
                    pcall(entry.Fn, val)
                    i += 1
                end
            end
        end
    end
end

local function runCallbacks(list)
    local i = 1
    while i <= #list do
        local entry = list[i]
        if entry.Owner and not entry.Owner.Parent then
            table.remove(list, i)
        else
            pcall(entry.Fn)
            i += 1
        end
    end
end
UIRefs.runCallbacks = runCallbacks

function UIRefs.addListener(path, fn, owner)
    local list = UIRefs.Listeners[path]
    if not list then list = {}; UIRefs.Listeners[path] = list end
    table.insert(list, { Fn = fn, Owner = owner })
    return fn
end

function UIRefs.addLocaleCallback(fn, owner)
    table.insert(UIRefs.LocaleCallbacks, { Fn = fn, Owner = owner })
    pcall(fn)
    return fn
end

function UIRefs.addThemeCallback(fn, owner)
    table.insert(UIRefs.ThemeCallbacks, { Fn = fn, Owner = owner })
    pcall(fn)
    return fn
end

function UIRefs.theme()
    return Themes[Config.Theme] or Themes.Violet
end

function UIRefs.themeBind(inst, prop, colorKey, alphaKey)
    table.insert(UIRefs.ThemeBindings, { Inst = inst, Prop = prop, ColorKey = colorKey, AlphaKey = alphaKey })
    local th = UIRefs.theme()
    if colorKey and th[colorKey] ~= nil then inst[prop] = th[colorKey]
    elseif alphaKey and th[alphaKey] ~= nil then inst[prop] = th[alphaKey] end
    return inst
end

function UIRefs.localize(inst, prop, key)
    UIRefs.addLocaleCallback(function()
        if inst and inst.Parent ~= nil or inst == State.MenuGui then
            pcall(function() inst[prop] = Locale.t(key) end)
        end
    end)
    return inst
end

function UIRefs.applyTheme(themeName, animate)
    local th = Themes[themeName] or Themes.Violet
    local i = 1
    while i <= #UIRefs.ThemeBindings do
        local b = UIRefs.ThemeBindings[i]
        if b.Inst.Parent == nil then
            table.remove(UIRefs.ThemeBindings, i)
        else
            local val
            if b.ColorKey then val = th[b.ColorKey] elseif b.AlphaKey then val = th[b.AlphaKey] end
            if val ~= nil then pcall(function() b.Inst[b.Prop] = val end) end
            i += 1
        end
    end
    if State.MenuRoot then
        pcall(function() State.MenuRoot.BackgroundTransparency = th.BgAlpha end)
    end
    if State.MenuBlur and State.MenuOpen and not State.MenuIsland then
        if animate then
            pcall(function()
                tween(State.MenuBlur, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = th.Blur })
            end)
        else
            pcall(function() State.MenuBlur.Size = th.Blur end)
        end
    end
    runCallbacks(UIRefs.ThemeCallbacks)
    if UIRefs.SearchActive and UIRefs.refreshSearch then pcall(UIRefs.refreshSearch) end
    UIRefs.refreshChrome()
end

function UIRefs.applyLanguage(lang)
    local code = tostring(lang or Config.Language or "RU")
    Locale.current = (STRINGS[code] and code) or "RU"
    runCallbacks(UIRefs.LocaleCallbacks)
    runCallbacks(UIRefs.ThemeCallbacks)
    if UIRefs.SearchActive and UIRefs.refreshSearch then pcall(UIRefs.refreshSearch) end
    UIRefs.refreshChrome()
end

function Util.commitConfig(path, value)
    if not State.Alive then return end
    Util.setPath(path, value)
    local apply = UIRefs.UIApply[path]
    if apply then pcall(apply, value) end
    if path == "Theme" then
        pcall(UIRefs.applyTheme, value, true)
    elseif path == "Language" then
        pcall(UIRefs.applyLanguage, value, true)
    end
    if State.Hooks and State.Hooks.sync then pcall(State.Hooks.sync) end
    State.AutoSaveAt = os.clock() + 0.8
    if UIRefs.refreshChrome then pcall(UIRefs.refreshChrome) end
end


end)();

-- ============================================================================
-- MODULE: world/20_custom_sky.lua
-- Клиентское кастомное небо (обратимо).
-- ============================================================================
(function()
-- ============================================================================
-- CUSTOM SKY (client-side, reversible)
-- ============================================================================
State.CustomSky = {
    Instance = nil,
    Active = false,
    OriginalSkies = {},
    OriginalSet = setmetatable({}, { __mode = "k" }),
    DescendantAddedConnection = nil,
    RequestToken = 0,
    LoadingId = nil,
    AssetCache = {},
}

local SKY_FACE_PROPERTIES = {
    "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp",
}

local function customSkyTextureId()
    local selected = tostring(Config.Sky and Config.Sky.Selected or CUSTOM_SKY_OPTIONS[1].Id)
    for _, option in ipairs(CUSTOM_SKY_OPTIONS) do
        if option.Id == selected then
            return option.Id
        end
    end
    return CUSTOM_SKY_OPTIONS[1].Id
end

local function customSkyStashOriginal(sky)
    local manager = State.CustomSky
    if not sky or not sky:IsA("Sky") or sky == manager.Instance or manager.OriginalSet[sky] then
        return
    end
    manager.OriginalSet[sky] = true
    table.insert(manager.OriginalSkies, { Object = sky, Parent = sky.Parent or Lighting })
    pcall(function() sky.Parent = nil end)
end

local function customSkyReadAsset(assetId)
    local manager = State.CustomSky
    local cached = manager.AssetCache[assetId]
    if cached then return cached end

    local loadedObjects
    local loadOk, result = pcall(function()
        return game:GetObjects("rbxassetid://" .. tostring(assetId))
    end)
    if loadOk and type(result) == "table" and #result > 0 then
        loadedObjects = result
    else
        -- Some sky assets are insertable models rather than directly retrievable objects.
        local insertOk, inserted = pcall(function()
            return game:GetService("InsertService"):LoadAsset(tonumber(assetId))
        end)
        if insertOk and inserted then
            loadedObjects = { inserted }
        end
    end

    local descriptor = nil
    local fallbackTexture = nil
    if loadedObjects then
        local candidates = {}
        for _, root in ipairs(loadedObjects) do
            if root then
                table.insert(candidates, root)
                for _, descendant in ipairs(root:GetDescendants()) do
                    table.insert(candidates, descendant)
                end
            end
        end

        -- Prefer a real Sky instance: it carries six independent cube faces.
        for _, object in ipairs(candidates) do
            if object:IsA("Sky") then
                local data = {}
                local hasFace = false
                for _, property in ipairs(SKY_FACE_PROPERTIES) do
                    local ok, value = pcall(function() return object[property] end)
                    data[property] = ok and tostring(value or "") or ""
                    if data[property] ~= "" then hasFace = true end
                end
                if hasFace then
                    for _, property in ipairs({ "SunTextureId", "MoonTextureId", "CelestialBodiesShown", "StarCount", "SunAngularSize", "MoonAngularSize", "SkyboxOrientation" }) do
                        pcall(function() data[property] = object[property] end)
                    end
                    descriptor = data
                    break
                end
            end
        end

        -- An image/decal asset may be a single sky image instead of a Sky object.
        if not descriptor then
            for _, object in ipairs(candidates) do
                if object:IsA("Decal") or object:IsA("Texture") then
                    local ok, value = pcall(function() return object.Texture end)
                    if ok and type(value) == "string" and value ~= "" then
                        fallbackTexture = value
                        break
                    end
                elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then
                    local ok, value = pcall(function() return object.Image end)
                    if ok and type(value) == "string" and value ~= "" then
                        fallbackTexture = value
                        break
                    end
                end
            end
        end

        for _, object in ipairs(loadedObjects) do
            pcall(function() object:Destroy() end)
        end
    end

    if not descriptor then
        local texture = fallbackTexture or ("rbxassetid://" .. tostring(assetId))
        descriptor = {}
        for _, property in ipairs(SKY_FACE_PROPERTIES) do
            descriptor[property] = texture
        end
    end

    manager.AssetCache[assetId] = descriptor
    return descriptor
end

function State.CustomSky.clear()
    local manager = State.CustomSky
    if not manager then return end
    manager.RequestToken = (manager.RequestToken or 0) + 1
    manager.LoadingId = nil
    manager.Active = false

    if manager.DescendantAddedConnection then
        pcall(function() manager.DescendantAddedConnection:Disconnect() end)
        manager.DescendantAddedConnection = nil
    end

    if manager.Instance then
        pcall(function()
            manager.Instance.Parent = nil
            manager.Instance:Destroy()
        end)
        manager.Instance = nil
    end

    for _, record in ipairs(manager.OriginalSkies or {}) do
        local sky = record.Object
        local parent = record.Parent
        if sky and parent then
            pcall(function()
                if sky.Parent == nil then sky.Parent = parent end
            end)
        end
    end
    table.clear(manager.OriginalSkies)
    manager.OriginalSet = setmetatable({}, { __mode = "k" })
    if manager.OnStatusChanged then pcall(manager.OnStatusChanged) end
end

function State.CustomSky.apply()
    local manager = State.CustomSky
    if not State.Alive or not (Config.Sky and Config.Sky.Enabled == true) then
        State.CustomSky.clear()
        return
    end

    if not manager.Active then
        -- Disable every existing Sky under Lighting, including skies nested in folders.
        for _, child in ipairs(Lighting:GetDescendants()) do
            if child:IsA("Sky") then customSkyStashOriginal(child) end
        end
        for _, child in ipairs(Lighting:GetChildren()) do
            if child:IsA("Sky") then customSkyStashOriginal(child) end
        end
        manager.Active = true
        manager.DescendantAddedConnection = Lighting.DescendantAdded:Connect(function(child)
            if manager.Active and child:IsA("Sky") and child ~= manager.Instance then
                customSkyStashOriginal(child)
            end
        end)
    end

    manager.RequestToken = (manager.RequestToken or 0) + 1
    local requestToken = manager.RequestToken
    local selectedId = customSkyTextureId()
    manager.LoadingId = selectedId
    if manager.OnStatusChanged then pcall(manager.OnStatusChanged) end

    -- Asset resolution is asynchronous so changing a preset never freezes the menu.
    task.spawn(function()
        local ok, descriptorOrError = pcall(customSkyReadAsset, selectedId)
        if requestToken ~= manager.RequestToken or not manager.Active or not State.Alive then
            return
        end
        manager.LoadingId = nil
        if not ok or type(descriptorOrError) ~= "table" then
            manager.LastError = tostring(descriptorOrError)
            if manager.OnStatusChanged then pcall(manager.OnStatusChanged) end
            warn("[RWEESNE CustomSky] Could not resolve sky asset " .. tostring(selectedId) .. ": " .. tostring(descriptorOrError))
            return
        end
        manager.LastError = nil

        if not manager.Instance then
            manager.Instance = Instance.new("Sky")
            manager.Instance.Name = "RWEESNE_CustomSky"
        end

        local sky = manager.Instance
        for _, property in ipairs(SKY_FACE_PROPERTIES) do
            local value = descriptorOrError[property]
            if type(value) == "string" and value ~= "" then
                pcall(function() sky[property] = value end)
            end
        end
        for _, property in ipairs({ "SunTextureId", "MoonTextureId", "CelestialBodiesShown", "StarCount", "SunAngularSize", "MoonAngularSize", "SkyboxOrientation" }) do
            local value = descriptorOrError[property]
            if value ~= nil then
                pcall(function() sky[property] = value end)
            end
        end
        sky.Parent = Lighting
        if manager.OnStatusChanged then pcall(manager.OnStatusChanged) end
        print("[RWEESNE CustomSky] Applied preset " .. tostring(selectedId))
    end)
end

-- Preserve the UI framework's generated UIApply dispatchers. Overwriting them
-- breaks row listeners and makes the Custom Sky switch look out of sync.
UIRefs.addListener("Sky.Enabled", function()
    State.CustomSky.apply()
end)
UIRefs.addListener("Sky.Selected", function()
    State.CustomSky.apply()
end)


end)();

-- ============================================================================
-- MODULE: world/21_custom_fog.lua
-- Клиентский кастомный туман через Atmosphere (обратимо).
-- ============================================================================
(function()
-- ============================================================================
-- CUSTOM FOG (Atmosphere-based, reversible; local to this client)
-- ============================================================================
local CUSTOM_FOG_ASSETS = { "192296030", "14672879682" }
State.CustomFog = {
    Active = false,
    Atmosphere = nil,
    CreatedAtmosphere = false,
    OriginalAtmosphere = nil,
    OriginalLighting = nil,
    RequestToken = 0,
    AssetCache = {},
}

local FOG_ATMOSPHERE_PROPERTIES = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" }

local function customFogReadProfile(assetId)
    local manager = State.CustomFog
    if manager.AssetCache[assetId] ~= nil then return manager.AssetCache[assetId] or nil end

    local loadedObjects
    local ok, result = pcall(function()
        return game:GetObjects("rbxassetid://" .. tostring(assetId))
    end)
    if ok and type(result) == "table" and #result > 0 then
        loadedObjects = result
    else
        local insertOk, inserted = pcall(function()
            return game:GetService("InsertService"):LoadAsset(tonumber(assetId))
        end)
        if insertOk and inserted then loadedObjects = { inserted } end
    end

    local profile
    if loadedObjects then
        for _, root in ipairs(loadedObjects) do
            local candidates = { root }
            for _, descendant in ipairs(root:GetDescendants()) do
                table.insert(candidates, descendant)
            end
            for _, obj in ipairs(candidates) do
                if obj:IsA("Atmosphere") then
                    profile = {}
                    for _, property in ipairs(FOG_ATMOSPHERE_PROPERTIES) do
                        pcall(function() profile[property] = obj[property] end)
                    end
                    break
                end
            end
            if profile then break end
        end
        for _, root in ipairs(loadedObjects) do
            pcall(function() root:Destroy() end)
        end
    end

    manager.AssetCache[assetId] = profile or false
    return profile
end

local function customFogSnapshot()
    local manager = State.CustomFog
    if manager.OriginalLighting then return end
    manager.OriginalLighting = {
        FogColor = Lighting.FogColor,
        FogStart = Lighting.FogStart,
        FogEnd = Lighting.FogEnd,
    }

    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
    if atmosphere then
        manager.Atmosphere = atmosphere
        manager.CreatedAtmosphere = false
        manager.OriginalAtmosphere = {}
        for _, property in ipairs(FOG_ATMOSPHERE_PROPERTIES) do
            pcall(function() manager.OriginalAtmosphere[property] = atmosphere[property] end)
        end
    else
        atmosphere = Instance.new("Atmosphere")
        atmosphere.Name = "RWEESNE_CustomFog"
        atmosphere.Parent = Lighting
        manager.Atmosphere = atmosphere
        manager.CreatedAtmosphere = true
    end
end

function State.CustomFog.clear()
    local manager = State.CustomFog
    if not manager then return end
    manager.RequestToken = (manager.RequestToken or 0) + 1
    manager.Active = false

    if manager.CreatedAtmosphere and manager.Atmosphere then
        pcall(function() manager.Atmosphere:Destroy() end)
    elseif manager.Atmosphere and manager.Atmosphere.Parent and manager.OriginalAtmosphere then
        for property, value in pairs(manager.OriginalAtmosphere) do
            pcall(function() manager.Atmosphere[property] = value end)
        end
    end
    if manager.OriginalLighting then
        local saved = manager.OriginalLighting
        pcall(function()
            Lighting.FogColor = saved.FogColor
            Lighting.FogStart = saved.FogStart
            Lighting.FogEnd = saved.FogEnd
        end)
    end
    manager.Atmosphere = nil
    manager.CreatedAtmosphere = false
    manager.OriginalAtmosphere = nil
    manager.OriginalLighting = nil
end

function State.CustomFog.apply()
    local manager = State.CustomFog
    local config = Config and Config.Fog
    if not State.Alive or not (config and config.Enabled == true) then
        State.CustomFog.clear()
        return
    end

    customFogSnapshot()
    manager.Active = true
    manager.RequestToken += 1
    local token = manager.RequestToken
    local selectedId = tostring(config.Preset or CUSTOM_FOG_ASSETS[1])
    local color = typeof(config.Color) == "Color3" and config.Color or Color3.fromRGB(178, 205, 235)
    local density = math.clamp(tonumber(config.Density) or 0.28, 0.05, 0.8)
    -- Two supplied asset IDs are also usable as distinct local fog profiles
    -- when they are not insertable Atmosphere assets.
    local fallbackOffset = selectedId == "14672879682" and 0.22 or 0.05
    local fallbackHaze = selectedId == "14672879682" and 2.35 or 1.4
    local fallbackGlare = selectedId == "14672879682" and 0.0 or 0.08

    local function applyProperties(profile)
        if token ~= manager.RequestToken or not manager.Active or not manager.Atmosphere or not manager.Atmosphere.Parent then return end
        local atmosphere = manager.Atmosphere
        pcall(function()
            atmosphere.Color = color
            atmosphere.Decay = color:Lerp(Color3.fromRGB(25, 30, 45), 0.48)
            atmosphere.Density = density
            atmosphere.Offset = profile and tonumber(profile.Offset) or fallbackOffset
            atmosphere.Haze = profile and tonumber(profile.Haze) or fallbackHaze
            atmosphere.Glare = profile and tonumber(profile.Glare) or fallbackGlare
        end)
        pcall(function()
            Lighting.FogColor = color
            Lighting.FogStart = 0
            Lighting.FogEnd = math.floor(260 - density * 180)
        end)
    end

    applyProperties(nil)
    if table.find(CUSTOM_FOG_ASSETS, selectedId) then
        task.spawn(function()
            local ok, profile = pcall(customFogReadProfile, selectedId)
            if ok and profile then
                applyProperties(profile)
            end
        end)
    end
end

UIRefs.addListener("Fog.Enabled", function()
    State.CustomFog.apply()
end)
UIRefs.addListener("Fog.Preset", function()
    State.CustomFog.apply()
end)
UIRefs.addListener("Fog.Color", function()
    State.CustomFog.apply()
end)
UIRefs.addListener("Fog.Density", function()
    State.CustomFog.apply()
end)


end)();

-- ============================================================================
-- MODULE: world/22_fullbright.lua
-- Fullbright: локальное обратимое осветление Lighting.
-- ============================================================================
(function()
-- ============================================================================
-- FULLBRIGHT (reversible lighting override, local to this client)
-- ============================================================================
local FULLBRIGHT_PROPERTIES = {
    "Brightness",
    "Ambient",
    "OutdoorAmbient",
    "GlobalShadows",
}

State.FullBright = {
    Active = false,
    Original = nil,
}

local function fullBrightSnapshot()
    local manager = State.FullBright
    if manager.Original then return end
    local saved = {}
    for _, property in ipairs(FULLBRIGHT_PROPERTIES) do
        pcall(function() saved[property] = Lighting[property] end)
    end
    manager.Original = saved
end

function State.FullBright.clear()
    local manager = State.FullBright
    if not manager then return end
    manager.Active = false
    local saved = manager.Original
    manager.Original = nil
    if saved then
        for property, value in pairs(saved) do
            pcall(function() Lighting[property] = value end)
        end
    end
end

function State.FullBright.apply()
    local manager = State.FullBright
    local enabled = State.Alive and Config and Config.FullBright and Config.FullBright.Enabled == true
    if not enabled then
        State.FullBright.clear()
        return
    end

    fullBrightSnapshot()
    manager.Active = true
    pcall(function()
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.GlobalShadows = false
    end)
end

UIRefs.addListener("FullBright.Enabled", function()
    State.FullBright.apply()
end)


end)();

-- ============================================================================
-- MODULE: ui/22_sounds_notifications.lua
-- Звуки, Toast-уведомления и всплывающие карточки.
-- ============================================================================
(function()
-- ---------------------------------------------------------------------------
-- Sounds + notifications
-- ---------------------------------------------------------------------------
State.SoundCache = {}
function State.PlaySound(kind)
    if not Config.Sounds then return end
    local id = kind == "alert" and "rbxassetid://6895079853" or (kind == "config" and "rbxassetid://6895079853" or "rbxassetid://6895079853")
    local sound = State.SoundCache[kind]
    if not sound or not sound.Parent then
        local ok, s = pcall(function()
            return new("Sound", {
                Name = "RWEESNE_Sound_" .. tostring(kind), SoundId = id, Volume = 0.35,
                PlaybackSpeed = kind == "alert" and 1.35 or (kind == "config" and 0.9 or 1),
                Parent = State.MenuGui or PlayerGui,
            })
        end)
        if not ok or not s then return end
        State.SoundCache[kind] = s
        sound = s
    end
    pcall(function()
        sound.TimePosition = 0
        sound:Play()
    end)
end

function UIRefs.ensureToastGui()
    if State.ToastGui and State.ToastGui.Parent then return State.ToastGui end
    local gui = new("ScreenGui", {
        Name = "RWEESNE_Notifications_v2", IgnoreGuiInset = true, ResetOnSpawn = false,
        DisplayOrder = 130, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = PlayerGui,
    })
    local list = new("Frame", {
        Name = "ToastList", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14),
        Size = UDim2.fromOffset(310, 10), AutomaticSize = Enum.AutomaticSize.Y, Parent = gui,
    })
    local layout = new("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right, Parent = list,
    })
    State.ToastGui, State.ToastList = gui, list
    return gui
end

State.ToastOrder = 0
function State.Notify(title, body, kind, duration)
    if not Config.Notifications then return end
    local ok = pcall(function()
        local gui = UIRefs.ensureToastGui()
        local th = UIRefs.theme()
        local accent = th.Accent
        if kind == "police" then accent = Config.ESP.PoliceColor
        elseif kind == "criminal" then accent = Config.ESP.CriminalColor
        elseif kind == "success" then accent = th.Success
        elseif kind == "danger" then accent = th.Danger end
        State.ToastOrder += 1
        local card = new("Frame", {
            Name = "Toast", BackgroundColor3 = th.Sidebar, BackgroundTransparency = 0.08, BorderSizePixel = 0,
            Size = UDim2.fromOffset(304, body and 58 or 42), LayoutOrder = -State.ToastOrder, ClipsDescendants = true, Parent = State.ToastList,
        }, { corner(10) })
        new("UIStroke", { Color = accent, Thickness = 1.1, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
        new("Frame", {
            Name = "Accent", BackgroundColor3 = accent, BackgroundTransparency = 0, BorderSizePixel = 0,
            Size = UDim2.new(0, 3, 1, -12), Position = UDim2.new(0, 7, 0, 6), Parent = card,
        }, { corner(2) })
        local titleLabel = new("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(18, body and 8 or 10), Size = UDim2.new(1, -28, 0, 20),
            Font = Enum.Font.GothamBold, TextSize = 13.5, TextColor3 = th.Text, Text = tostring(title or ""),
            TextXAlignment = Enum.TextXAlignment.Left, Parent = card,
        })
        local bodyLabel
        if body and body ~= "" then
            bodyLabel = new("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 28), Size = UDim2.new(1, -28, 0, 20),
                Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = th.SubText, Text = tostring(body),
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
            })
        end
        card.Position = UDim2.fromOffset(320, 0)
        tween(card, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0) })
        task.delay(duration or 3, function()
            if card and card.Parent then
                tween(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
                if bodyLabel then tween(bodyLabel, TweenInfo.new(0.18), { TextTransparency = 1 }) end
                tween(titleLabel, TweenInfo.new(0.18), { TextTransparency = 1 })
                task.delay(0.24, function() if card and card.Parent then pcall(function() card:Destroy() end) end end)
            end
        end)
    end)
    return ok
end


end)();

-- ============================================================================
-- MODULE: ui/23_menu_shell.lua
-- Каркас меню: геометрия окна, refreshChrome, переключение вкладок.
-- ============================================================================
local windowW, windowH, sidebarW, collapsedW, collapsedH, islandW, islandH, islandTop, TABS = (function()
-- ---------------------------------------------------------------------------
-- Menu shell (classic 720x360 glass window, sliding glow, island)
-- ---------------------------------------------------------------------------
local windowW, windowH, sidebarW = 720, 360, 168
local collapsedW, collapsedH, islandW, islandH, islandTop = 170, 44, 290, 38, 12
State.MenuW, State.MenuH, State.SidebarW = windowW, windowH, sidebarW
State.MenuOpen = false
State.MenuIsland = false
State.MenuCollapsed = false
State.MenuAnimToken = 0
State.MenuBusyUntil = 0
State.CollapseBusyUntil = 0

UIRefs.ColorClosers = UIRefs.ColorClosers or {}
function UIRefs.closePalette()
    local list = UIRefs.ColorClosers
    local i = 1
    while i <= #list do
        local entry = list[i]
        if not entry.Owner or not entry.Owner.Parent then
            table.remove(list, i)
        else
            pcall(entry.Fn)
            i += 1
        end
    end
end

function UIRefs.refreshChrome()
    if not State.MenuRoot then return end
    local count = 0
    if Config.ESP.Enabled then count += 1 end
    if Config.ESP.TungSkin then count += 1 end
    if Config.ESP.WireframeChams then count += 1 end
    if Config.FullBright and Config.FullBright.Enabled then count += 1 end
    if Config.Aim.Enabled then count += 1 end
    if Config.Aim.Silent then count += 1 end
    if Config.Rage.AutoFire then count += 1 end
    if Config.Rage.Trigger then count += 1 end
    if Config.Rage.Spin then count += 1 end
    if Config.Rage.AntiAim then count += 1 end
    if Config.Rage.NoSpread then count += 1 end
    if Config.Rage.NoRecoil then count += 1 end
    if Config.Rage.RapidFire then count += 1 end
    if Config.Rage.Speed then count += 1 end
    if Config.Rage.AutoArrest then count += 1 end
    if Config.Rage.AutoLoot then count += 1 end
    if Config.Rage.CarFly then count += 1 end
    if Config.Camera.Freecam then count += 1 end
    if Config.Camera.Aspect43 then count += 1 end
    if Config.Hit.Sound then count += 1 end
    if Config.Hit.Effect then count += 1 end
    if UIRefs.ActiveCountLabel then UIRefs.ActiveCountLabel.Text = Locale.t("menu.active", count) end
    if UIRefs.FootHint then UIRefs.FootHint.Text = Util.keyName(Config.ToggleKey) .. "  •  ROB RUSH" end
    if UIRefs.Indicator then
        local active = {}
        local function add(k) table.insert(active, Locale.t(k)) end
        if Config.ESP.Enabled then add("ind.ESP") end
        if Config.ESP.TungSkin then add("ind.SKIN") end
        if Config.ESP.WireframeChams then add("ind.CHAMS") end
        if Config.FullBright and Config.FullBright.Enabled then add("ind.FULLBRIGHT") end
        if Config.Aim.Enabled then add("ind.AIMLOCK") end
        if Config.Aim.Silent then add("ind.SILENT") end
        if Config.Rage.AutoFire then add("ind.AUTO FIRE") end
        if Config.Rage.Trigger then add("ind.TRIGGER") end
        if Config.Rage.AutoArrest then add("ind.ARREST") end
        if Config.Rage.AutoLoot then add("ind.LOOT") end
        if Config.Rage.CarFly then add("ind.CAR FLY") end
        if Config.Camera.Freecam then add("ind.FREECAM") end
        if Config.Camera.Aspect43 then add("ind.4:3") end
        if Config.Hit.Sound then add("ind.HIT SOUND") end
        if Config.Hit.Effect then add("ind.HIT FX") end
        if Config.Rage.Speed then add("ind.SPEED") end
        if Config.Rage.Spin then add("ind.SPIN") end
        if Config.Rage.AntiAim then add("ind.ANTI AIM") end
        if Config.Rage.NoSpread then add("ind.NO SPREAD") end
        if Config.Rage.NoRecoil then add("ind.NO RECOIL") end
        if Config.Indicator and #active > 0 and not State.MenuOpen then
            UIRefs.Indicator.Visible = true
            UIRefs.IndicatorLabel.Text = table.concat(active, "  •  ")
            local th = UIRefs.theme()
            UIRefs.IndicatorDot.BackgroundColor3 = th.Success
            UIRefs.IndicatorLabel.TextColor3 = th.Text
            UIRefs.Indicator.BackgroundColor3 = th.Background
            UIRefs.Indicator.BackgroundTransparency = 0.22
        else
            UIRefs.Indicator.Visible = false
        end
    end
    local th = UIRefs.theme()
    for id, tab in pairs(UIRefs.Tabs) do
        local on = (id == UIRefs.ActiveTab) and not UIRefs.SearchActive
        tab.Button.BackgroundColor3 = th.Element
        tab.Button.BackgroundTransparency = on and th.ElementAlpha or 1
        tab.Label.TextColor3 = on and th.Text or th.SubText
    end
    if UIRefs.TabIndicator then
        UIRefs.TabIndicator.Visible = (not UIRefs.SearchActive) and (UIRefs.Tabs[UIRefs.ActiveTab] ~= nil)
    end
end

function UIRefs.selectTab(id, instant, silent)
    if not UIRefs.Pages or not UIRefs.Pages[id] then id = "visuals" end
    local activeHolderExisting = UIRefs.PageHolders and UIRefs.PageHolders[id]
    if id == UIRefs.ActiveTab and not UIRefs.SearchActive then
        if activeHolderExisting and not activeHolderExisting.Visible then
            activeHolderExisting.Visible = true
            activeHolderExisting.Position = UDim2.fromOffset(0, 0)
            activeHolderExisting.GroupTransparency = 0
            local tab = UIRefs.Tabs and UIRefs.Tabs[id]
            local ind = UIRefs.TabIndicator
            if tab and ind then
                ind.Position = UDim2.fromOffset(0, 78 + ((tab.Order or 1) - 1) * 40 + 8)
                ind.Visible = true
                UIRefs.TabIndicatorReady = true
            end
            local page = UIRefs.Pages and UIRefs.Pages[id]
            if page then page.CanvasPosition = Vector2.zero end
            if UIRefs.refreshChrome then UIRefs.refreshChrome() end
        end
        return
    end
    if UIRefs.closePalette then pcall(UIRefs.closePalette) end
    local cameFromSearch = UIRefs.SearchActive and true or false
    local changed = (UIRefs.ActiveTab ~= id) or cameFromSearch
    if not silent and not instant and State.PlaySound then pcall(State.PlaySound, "click") end
    UIRefs.ActiveTab = id
    UIRefs.SearchActive = false
    if UIRefs.clearSearchResults then pcall(UIRefs.clearSearchResults) end
    if UIRefs.SearchBox and UIRefs.SearchBox.Text ~= "" then
        UIRefs.SuppressSearchRebuild = true
        UIRefs.SearchBox.Text = ""
        UIRefs.SuppressSearchRebuild = false
    end
    if UIRefs.SearchHolder then
        UIRefs.SearchHolder.Visible = false
        UIRefs.SearchHolder.GroupTransparency = 1
        UIRefs.SearchHolder.Position = UDim2.fromOffset(0, 14)
    end
    if UIRefs.SearchTitle then UIRefs.SearchTitle.Text = Locale.t("search.title") end
    UIRefs.SelectToken = (UIRefs.SelectToken or 0) + 1
    local token = UIRefs.SelectToken
    local activeHolder = UIRefs.PageHolders and UIRefs.PageHolders[id]
    local tOut = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tIn = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local hadVisible = false
    for pageId, holder in pairs(UIRefs.PageHolders or {}) do
        if pageId ~= id and holder.Visible and holder.GroupTransparency < 1 then
            hadVisible = true
        end
    end
    if cameFromSearch then hadVisible = false end
    for pageId, holder in pairs(UIRefs.PageHolders or {}) do
        if pageId ~= id and holder.Visible then
            if instant or not changed then
                holder.Visible = false
                holder.GroupTransparency = 1
                holder.Position = UDim2.fromOffset(0, 14)
            else
                tween(holder, tOut, { GroupTransparency = 1, Position = UDim2.fromOffset(0, -10) })
                task.delay(tOut.Time, function()
                    if UIRefs.SelectToken == token then
                        holder.Visible = false
                        holder.GroupTransparency = 1
                        holder.Position = UDim2.fromOffset(0, 14)
                    end
                end)
            end
        end
    end
    if activeHolder then
        if instant or not changed or not hadVisible then
            activeHolder.Visible = true
            activeHolder.Position = UDim2.fromOffset(0, 0)
            activeHolder.GroupTransparency = 0
            local page = UIRefs.Pages and UIRefs.Pages[id]
            if page then page.CanvasPosition = Vector2.zero end
        else
            activeHolder.Visible = false
            activeHolder.GroupTransparency = 1
            activeHolder.Position = UDim2.fromOffset(0, 14)
            task.delay(0.12, function()
                if UIRefs.SelectToken ~= token or not State.Alive then return end
                activeHolder.Position = UDim2.fromOffset(0, 14)
                activeHolder.GroupTransparency = 1
                activeHolder.Visible = true
                local page = UIRefs.Pages and UIRefs.Pages[id]
                if page then page.CanvasPosition = Vector2.zero end
                tween(activeHolder, tIn, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) })
            end)
        end
    end
    local tab = UIRefs.Tabs and UIRefs.Tabs[id]
    local ind = UIRefs.TabIndicator
    if tab and ind then
        local y = 78 + ((tab.Order or 1) - 1) * 40 + 8
        local target = UDim2.fromOffset(0, y)
        if instant or not UIRefs.TabIndicatorReady or not changed then
            ind.Position = target
        else
            tween(ind, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = target })
        end
        ind.Visible = true
        UIRefs.TabIndicatorReady = true
    end
    UIRefs.refreshChrome()
end

local TABS = {
    { id = "visuals", key = "tab.visuals" },
    { id = "aim", key = "tab.aim" },
    { id = "rage", key = "tab.rage" },
    { id = "settings", key = "tab.settings" },
}


return windowW, windowH, sidebarW, collapsedW, collapsedH, islandW, islandH, islandTop, TABS
end)();

-- ============================================================================
-- MODULE: ui/24_menu_build.lua
-- Построение главного окна меню и таблицы подписей полей.
-- ============================================================================
local FIELD_LABELS = (function()
function UIRefs.buildMenu()
    -- Remove stale GUI/effect instances left by an earlier injection before
    -- constructing a new menu. Duplicate ScreenGuis are a common source of
    -- overlapping hitboxes and apparently unresponsive controls.
    local staleGuiNames = {
        RobRunMenu = true,
        RWEESNE_Overlay_v2 = true,
        RWEESNE_Notifications_v2 = true,
    }
    for _, child in ipairs(PlayerGui:GetChildren()) do
        if staleGuiNames[child.Name] then
            pcall(function() child:Destroy() end)
        end
    end
    for _, effect in ipairs(Lighting:GetChildren()) do
        if effect.Name == "rweesneBlur" and effect:IsA("BlurEffect") then
            pcall(function() effect:Destroy() end)
        end
    end

    local gui = new("ScreenGui", {
        Name = "RobRunMenu", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100, Parent = PlayerGui,
    })
    State.MenuGui = gui
    local th = UIRefs.theme()

    -- Rotating gradient border stroke (old window border)
    local borderStroke = new("UIStroke", {
        Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    local borderGradient = new("UIGradient", {
        Rotation = 0,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, th.Stroke), ColorSequenceKeypoint.new(0.3, th.Stroke),
            ColorSequenceKeypoint.new(0.5, th.Accent), ColorSequenceKeypoint.new(0.7, th.Stroke),
            ColorSequenceKeypoint.new(1, th.Stroke),
        }),
        Parent = borderStroke,
    })

    local root = new("CanvasGroup", {
        Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(windowW, windowH), BackgroundColor3 = th.Background,
        BackgroundTransparency = th.BgAlpha, BorderSizePixel = 0, GroupTransparency = 1,
        Visible = false, ClipsDescendants = true, Parent = gui,
    }, { corner(12), borderStroke, new("UIScale", { Scale = 0.9 }) })
    State.MenuRoot = root
    local menuCorner = root:FindFirstChildOfClass("UICorner")
    local scale = root:FindFirstChildOfClass("UIScale")
    UIRefs.MenuCorner, UIRefs.scale = menuCorner, scale
    UIRefs.themeBind(root, "BackgroundColor3", "Background")
    UIRefs.themeBind(root, "BackgroundTransparency", nil, "BgAlpha")

    -- Blur behind the open menu
    local okBlur, blur = pcall(function()
        return new("BlurEffect", { Name = "rweesneBlur", Size = 0, Parent = Lighting })
    end)
    if okBlur and blur then State.MenuBlur = blur end

    -- Body (everything that is hidden when collapsed to the island)
    local body = new("CanvasGroup", {
        Name = "Body", Size = UDim2.fromOffset(windowW, windowH), BackgroundTransparency = 1,
        ZIndex = 2, Parent = root,
    })
    UIRefs.MenuBody = body

    -- Animated background grid
    local grid = new("CanvasGroup", { Name = "Grid", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = body })
    for gx = 0, math.ceil(windowW / 24) do
        local line = new("Frame", {
            Position = UDim2.fromOffset(gx * 24, 0), Size = UDim2.new(0, 1, 1, 0),
            BackgroundColor3 = th.Accent, BackgroundTransparency = 0.82, BorderSizePixel = 0, Parent = grid,
        })
        UIRefs.themeBind(line, "BackgroundColor3", "Accent")
    end
    for gy = 0, math.ceil(windowH / 24) do
        local line = new("Frame", {
            Position = UDim2.fromOffset(0, gy * 24), Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = th.Accent, BackgroundTransparency = 0.82, BorderSizePixel = 0, Parent = grid,
        })
        UIRefs.themeBind(line, "BackgroundColor3", "Accent")
    end
    local gridGradient = new("UIGradient", {
        Rotation = 20,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 0.9),
        }),
        Parent = grid,
    })

    local function updateBorderGradient()
        local t = UIRefs.theme()
        borderGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, t.Stroke), ColorSequenceKeypoint.new(0.3, t.Stroke),
            ColorSequenceKeypoint.new(0.5, t.Accent), ColorSequenceKeypoint.new(0.7, t.Stroke),
            ColorSequenceKeypoint.new(1, t.Stroke),
        })
    end
    UIRefs.addThemeCallback(updateBorderGradient, root)

    -- Sidebar
    local sidebar = new("Frame", {
        Name = "Sidebar", Size = UDim2.new(0, sidebarW, 1, 0), BackgroundColor3 = th.Sidebar,
        BackgroundTransparency = th.SidebarAlpha, BorderSizePixel = 0, ZIndex = 3, Parent = body,
    })
    UIRefs.MenuSidebar = sidebar
    UIRefs.themeBind(sidebar, "BackgroundColor3", "Sidebar")
    UIRefs.themeBind(sidebar, "BackgroundTransparency", nil, "SidebarAlpha")

    local avatarImages = {}
    local profile = new("Frame", { Name = "Profile", Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(42, 42), BackgroundTransparency = 1, Parent = sidebar })
    local profileAvatar = new("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = th.Element, BorderSizePixel = 0, Image = "",
        ScaleType = Enum.ScaleType.Crop, Parent = profile,
    }, { corner(UDim.new(1, 0)), new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.3 }) })
    UIRefs.themeBind(profileAvatar, "BackgroundColor3", "Element")
    UIRefs.themeBind(profileAvatar:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
    table.insert(avatarImages, profileAvatar)
    local onlineDot = new("Frame", {
        Name = "Online", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 2, 1, 2),
        Size = UDim2.fromOffset(13, 13), BackgroundColor3 = Color3.fromRGB(95, 230, 140),
        BorderSizePixel = 0, ZIndex = 3, Parent = profile,
    }, { corner(UDim.new(1, 0)) })
    local onlineStroke = new("UIStroke", { Color = th.Sidebar, Thickness = 2.5, Parent = onlineDot })
    UIRefs.themeBind(onlineStroke, "Color", "Sidebar")
    local welcome = new("TextLabel", {
        Size = UDim2.new(1, -78, 0, 14), Position = UDim2.fromOffset(68, 19), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 11, Text = Locale.t("menu.welcome"), TextColor3 = th.SubText,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = sidebar,
    })
    UIRefs.themeBind(welcome, "TextColor3", "SubText")
    UIRefs.addLocaleCallback(function()
        if welcome.Parent then welcome.Text = Locale.t("menu.welcome") end
    end, welcome)
    local displayName = new("TextLabel", {
        Size = UDim2.new(1, -78, 0, 18), Position = UDim2.fromOffset(68, 33), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 14, Text = LocalPlayer.DisplayName, TextColor3 = th.Text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = sidebar,
    })
    UIRefs.themeBind(displayName, "TextColor3", "Text")

    -- Sidebar tabs
    local tabList = new("Frame", {
        Name = "Tabs", Position = UDim2.fromOffset(10, 78), Size = UDim2.new(1, -20, 1, -100),
        BackgroundTransparency = 1, Parent = sidebar,
    }, { new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
    for i, def in ipairs(TABS) do
        local defId, defKey = def.id, def.key
        local button = new("TextButton", {
            Name = "Tab_" .. defId, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = th.Element,
            BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Text = "",
            LayoutOrder = i, Parent = tabList,
        }, { corner(8) })
        local label = new("TextLabel", {
            Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium, TextSize = 14, Text = Locale.t(defKey), TextColor3 = th.SubText,
            TextXAlignment = Enum.TextXAlignment.Left, Parent = button,
        })
        UIRefs.addLocaleCallback(function()
            if label.Parent then label.Text = Locale.t(defKey) end
        end, button)
        button.MouseEnter:Connect(function()
            if State.Alive and UIRefs.ActiveTab ~= defId then
                tween(button, TweenInfo.new(0.12), { BackgroundColor3 = UIRefs.theme().Element, BackgroundTransparency = 0.55 })
            end
        end)
        button.MouseLeave:Connect(function()
            if State.Alive and UIRefs.ActiveTab ~= defId then
                tween(button, TweenInfo.new(0.12), { BackgroundTransparency = 1 })
            end
        end)
        button.MouseButton1Click:Connect(function()
            if not State.Alive then return end
            UIRefs.selectTab(defId)
        end)
        UIRefs.Tabs[defId] = { Button = button, Label = label, Order = i }
    end
    local tabIndicator = new("Frame", {
        Name = "TabIndicator", Size = UDim2.fromOffset(3, 18), Position = UDim2.fromOffset(0, 86),
        BackgroundColor3 = th.Accent, BorderSizePixel = 0, Visible = false, ZIndex = 5, Parent = sidebar,
    }, { corner(2) })
    UIRefs.themeBind(tabIndicator, "BackgroundColor3", "Accent")
    for _, alpha in ipairs({ 0.82, 0.9, 0.95 }) do
        local glow = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(3 + 8 * alpha, 18 + 10 * alpha), BackgroundColor3 = th.Accent,
            BackgroundTransparency = alpha, BorderSizePixel = 0, Parent = tabIndicator,
        }, { corner(UDim.new(1, 0)) })
        UIRefs.themeBind(glow, "BackgroundColor3", "Accent")
    end
    UIRefs.TabIndicator = tabIndicator

    -- Sidebar footer: active count + key hint
    local footLine = new("Frame", {
        BackgroundColor3 = th.Stroke, BackgroundTransparency = 0.6, BorderSizePixel = 0,
        Position = UDim2.new(0, 16, 1, -62), Size = UDim2.new(1, -32, 0, 1), Parent = sidebar,
    })
    UIRefs.themeBind(footLine, "BackgroundColor3", "Stroke")
    local activeLabel = new("TextLabel", {
        Position = UDim2.new(0, 16, 1, -52), Size = UDim2.new(1, -32, 0, 16), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = th.Accent, TextXAlignment = Enum.TextXAlignment.Left,
        Text = Locale.t("menu.active", 0), Parent = sidebar,
    })
    UIRefs.themeBind(activeLabel, "TextColor3", "Accent")
    UIRefs.ActiveCountLabel = activeLabel
    local hint = new("TextLabel", {
        Position = UDim2.new(0, 16, 1, -34), Size = UDim2.new(1, -32, 0, 16), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 10.5, TextColor3 = th.SubText, TextXAlignment = Enum.TextXAlignment.Left,
        Text = Util.keyName(Config.ToggleKey) .. "  •  ROB RUSH", Parent = sidebar,
    })
    UIRefs.themeBind(hint, "TextColor3", "SubText")
    UIRefs.FootHint = hint

    -- Content area + animated pages
    local content = new("Frame", {
        Name = "Content", Position = UDim2.fromOffset(sidebarW, 0), Size = UDim2.new(1, -sidebarW, 1, 0),
        BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 4, Parent = body,
    })
    UIRefs.PagesHolder = content
    UIRefs.PageHolders = {}
    for _, def in ipairs(TABS) do
        local defId, defKey = def.id, def.key
        local holder = new("CanvasGroup", {
            Name = "Page_" .. defId, Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 14),
            BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, ZIndex = 5, Parent = content,
        })
        local title = new("TextLabel", {
            Name = "Title", Size = UDim2.new(1, -210, 0, 24), Position = UDim2.fromOffset(20, 16),
            BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16, Text = Locale.t(defKey),
            TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = holder,
        })
        UIRefs.themeBind(title, "TextColor3", "Text")
        UIRefs.addLocaleCallback(function()
            if title.Parent then title.Text = Locale.t(defKey) end
        end, holder)
        local page = new("ScrollingFrame", {
            Name = "Scroll", Size = UDim2.new(1, -40, 1, -64), Position = UDim2.fromOffset(20, 48),
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = th.Stroke,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = holder,
        }, {
            new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
            new("UIPadding", { PaddingRight = UDim.new(0, 6) }),
        })
        UIRefs.themeBind(page, "ScrollBarImageColor3", "Stroke")
        UIRefs.PageHolders[defId] = holder
        UIRefs.Pages[defId] = page
    end

    -- Search page holder
    local searchHolder = new("CanvasGroup", {
        Name = "Page_search", Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 14),
        BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, ZIndex = 5, Parent = content,
    })
    local searchTitle = new("TextLabel", {
        Name = "Title", Size = UDim2.new(1, -210, 0, 24), Position = UDim2.fromOffset(20, 16),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16, Text = Locale.t("search.title"),
        TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = searchHolder,
    })
    UIRefs.themeBind(searchTitle, "TextColor3", "Text")
    UIRefs.addLocaleCallback(function()
        if searchTitle.Parent then searchTitle.Text = Locale.t("search.title") end
    end, searchHolder)
    local searchPage = new("ScrollingFrame", {
        Name = "Scroll", Size = UDim2.new(1, -40, 1, -64), Position = UDim2.fromOffset(20, 48),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = th.Stroke,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = true, Parent = searchHolder,
    }, {
        new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingRight = UDim.new(0, 6) }),
    })
    UIRefs.themeBind(searchPage, "ScrollBarImageColor3", "Stroke")
    UIRefs.SearchHolder = searchHolder
    UIRefs.SearchPage = searchPage
    UIRefs.SearchTitle = searchTitle
    UIRefs.SearchActive = false

    -- Header search box (right side of the header)
    local searchBox = new("TextBox", {
        Name = "Search", BackgroundColor3 = th.Background, BackgroundTransparency = 0, BorderSizePixel = 0,
        Position = UDim2.new(1, -166, 0, 13), Size = UDim2.fromOffset(126, 26), ZIndex = 12,
        Font = Enum.Font.GothamMedium, TextSize = 11.5, TextColor3 = th.Text, PlaceholderColor3 = th.SubText,
        PlaceholderText = Locale.t("search.ph"), Text = "", ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = content,
    }, {
        corner(6), new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.5 }),
        new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 6) }),
    })
    UIRefs.themeBind(searchBox, "BackgroundColor3", "Background")
    UIRefs.themeBind(searchBox, "TextColor3", "Text")
    UIRefs.themeBind(searchBox, "PlaceholderColor3", "SubText")
    UIRefs.themeBind(searchBox:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
    UIRefs.addLocaleCallback(function()
        if searchBox.Parent then searchBox.PlaceholderText = Locale.t("search.ph") end
    end, searchBox)
    UIRefs.SearchBox = searchBox
    local function bindFocus(el)
        el.Focused:Connect(function()
            if not State.Alive then return end
            State.FocusCount = (State.FocusCount or 0) + 1
        end)
        el.FocusLost:Connect(function()
            State.FocusCount = math.max((State.FocusCount or 0) - 1, 0)
        end)
    end
    bindFocus(searchBox)

    local closeBtn = new("TextButton", {
        Name = "Close", BackgroundColor3 = th.Background, BackgroundTransparency = 0, BorderSizePixel = 0,
        Position = UDim2.new(1, -32, 0, 13), Size = UDim2.fromOffset(26, 26), AutoButtonColor = false,
        Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = th.SubText, Text = "×", ZIndex = 12, Parent = content,
    }, { corner(6), new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.5 }) })
    UIRefs.themeBind(closeBtn, "BackgroundColor3", "Background")
    UIRefs.themeBind(closeBtn, "TextColor3", "SubText")
    UIRefs.themeBind(closeBtn:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
    closeBtn.MouseEnter:Connect(function()
        if closeBtn.Parent then closeBtn.TextColor3 = UIRefs.theme().Danger end
    end)
    closeBtn.MouseLeave:Connect(function()
        if closeBtn.Parent then closeBtn.TextColor3 = UIRefs.theme().SubText end
    end)
    closeBtn.MouseButton1Click:Connect(function()
        if not State.Alive then return end
        UIRefs.toggleMenu(false)
    end)

    -- Classic collapsing mini view (170x44)
    local collapsedView = new("CanvasGroup", {
        Name = "Collapsed", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1,
        Visible = false, ZIndex = 5, Parent = root,
    })
    UIRefs.CollapsedView = collapsedView
    local cBg = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = collapsedView })
    local cProfile = new("Frame", { Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Parent = collapsedView })
    local cAvatar = new("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = th.Element, BorderSizePixel = 0, Image = "",
        ScaleType = Enum.ScaleType.Crop, Parent = cProfile,
    }, { corner(UDim.new(1, 0)), new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.3 }) })
    UIRefs.themeBind(cAvatar, "BackgroundColor3", "Element")
    UIRefs.themeBind(cAvatar:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
    table.insert(avatarImages, cAvatar)
    local cDot = new("Frame", {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 2, 1, 2), Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = Color3.fromRGB(95, 230, 140), BorderSizePixel = 0, ZIndex = 3, Parent = cProfile,
    }, { corner(UDim.new(1, 0)) })
    local cDotStroke = new("UIStroke", { Color = th.Background, Thickness = 2, Parent = cDot })
    UIRefs.themeBind(cDotStroke, "Color", "Background")
    local cName = new("TextLabel", {
        Position = UDim2.fromOffset(50, 0), Size = UDim2.new(1, -62, 1, 0), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 15, Text = LocalPlayer.DisplayName, TextColor3 = th.Text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = collapsedView,
    })
    UIRefs.themeBind(cName, "TextColor3", "Text")

    -- Top island (290x38): avatar + uppercase name + FPS/ping
    local island = new("CanvasGroup", {
        Name = "Island", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1,
        Visible = false, ZIndex = 6, Parent = root,
    })
    UIRefs.Island = island
    local iBg = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = island })
    local iAvatar = new("ImageLabel", {
        Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = th.Element,
        BorderSizePixel = 0, Image = "", ScaleType = Enum.ScaleType.Crop, Parent = island,
    }, { corner(UDim.new(1, 0)) })
    UIRefs.themeBind(iAvatar, "BackgroundColor3", "Element")
    table.insert(avatarImages, iAvatar)
    local iName = new("TextLabel", {
        Position = UDim2.fromOffset(40, 0), Size = UDim2.fromOffset(100, islandH), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 13, Text = string.upper(LocalPlayer.DisplayName), TextColor3 = th.Text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = island,
    })
    UIRefs.themeBind(iName, "TextColor3", "Text")
    local iPing = new("TextLabel", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 0), Size = UDim2.fromOffset(130, islandH),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12, RichText = true, Text = "",
        TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Right, Parent = island,
    })
    UIRefs.themeBind(iPing, "TextColor3", "Text")
    UIRefs.IslandPing = iPing

    -- Drag helper: the input tracks the pointer, while a spring follows it with
    -- a small elastic overshoot. This gives the whole glass window a jelly-like feel.
    local function bindRootDrag(hit, onClick)
        hit.InputBegan:Connect(function(input)
            if not State.Alive then return end
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
            local center = root.AbsolutePosition + (root.AbsoluteSize / 2)
            local offX, offY = center.X - vp.X / 2, center.Y - vp.Y / 2
            local pointer = input.Position
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                local okPointer, mousePosition = pcall(function() return UserInputService:GetMouseLocation() end)
                if okPointer then pointer = mousePosition end
            end
            local spring = {
                PosX = offX, PosY = offY, TargetX = offX, TargetY = offY,
                VelX = 0, VelY = 0,
            }
            State.WindowSpring = spring
            State.WindowDrag = {
                InputType = input.UserInputType,
                InputObject = input,
                StartX = pointer.X, StartY = pointer.Y,
                OffX = offX, OffY = offY,
                Moved = false, Click = onClick, Spring = spring,
            }
        end)
    end

    -- Top strip: drag window, click to collapse to the 170x44 mini view
    local dragStrip = new("TextButton", {
        Name = "DragGrip", BackgroundTransparency = 1, AutoButtonColor = false, Text = "",
        Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -180, 0, 36), ZIndex = 10, Parent = body,
    })
    UIRefs.dragGrip = dragStrip
    bindRootDrag(dragStrip, function() UIRefs.setCollapsed(true) end)

    local cHit = new("TextButton", {
        Name = "Hit", BackgroundTransparency = 1, AutoButtonColor = false, Text = "",
        Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = collapsedView,
    })
    bindRootDrag(cHit, function() UIRefs.setCollapsed(false) end)
    cHit.MouseEnter:Connect(function()
        if State.Alive then tween(cBg, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.94 }) end
    end)
    cHit.MouseLeave:Connect(function()
        if State.Alive then tween(cBg, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }) end
    end)

    local iHit = new("TextButton", {
        Name = "Hit", BackgroundTransparency = 1, AutoButtonColor = false, Text = "",
        Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = island,
    })
    bindRootDrag(iHit, function()
        if State.Alive and State.MenuIsland then UIRefs.toggleMenu(true) end
    end)
    iHit.MouseEnter:Connect(function()
        if State.Alive then tween(iBg, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.94 }) end
    end)
    iHit.MouseLeave:Connect(function()
        if State.Alive then tween(iBg, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }) end
    end)

    -- Avatar thumbnail (shared by profile, collapsed view and island)
    task.spawn(function()
        for _ = 1, 5 do
            if not State.Alive then return end
            local ok, content2, ready = pcall(function()
                return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and type(content2) == "string" and content2 ~= "" then
                for _, img in ipairs(avatarImages) do
                    if img and img.Parent then pcall(function() img.Image = content2 end) end
                end
                if ready then return end
            end
            task.wait(1)
        end
    end)

    -- FPS/ping + border/grid animation (animations throttled to ~30 Hz)
    local stats = nil
    pcall(function() stats = game:GetService("Stats") end)
    local frameCount, frameTime, animTime = 0, 0, 0
    connect(RunService.Heartbeat, function(dt)
        if root.Visible and body.Visible then
            animTime += dt
            if animTime >= (1 / 30) then
                borderGradient.Rotation = (borderGradient.Rotation + animTime * 40) % 360
                gridGradient.Offset = Vector2.new(((os.clock() * 0.12) % 2) - 1, 0)
                animTime = 0
            end
        elseif animTime ~= 0 then
            animTime = 0
        end
        frameCount += 1
        frameTime += dt
        if frameTime >= 0.5 then
            local fps = math.floor((frameCount / frameTime) + 0.5)
            frameCount, frameTime = 0, 0
            if island.Visible then
                local t = UIRefs.theme()
                local ping = nil
                if stats then
                    pcall(function()
                        local v = stats.Network.ServerStatsItem["Data Ping"]:GetValue()
                        if type(v) == "number" then ping = v end
                    end)
                end
                if not ping then
                    pcall(function()
                        local v = LocalPlayer:GetNetworkPing()
                        if type(v) == "number" then ping = v * 1000 end
                    end)
                end
                local textHex = t.Text:ToHex()
                local subHex = t.SubText:ToHex()
                local pingText
                if ping then
                    local pColor = ping < 80 and Color3.fromRGB(95, 230, 140)
                        or (ping < 150 and Color3.fromRGB(255, 205, 90) or Color3.fromRGB(255, 95, 105))
                    pingText = string.format('<font color="#%s">%d</font> <font color="#%s">ms</font>', pColor:ToHex(), math.floor(ping + 0.5), subHex)
                else
                    pingText = string.format('<font color="#%s">-- ms</font>', subHex)
                end
                local pingStr = string.format('<font color="#%s">%d</font> <font color="#%s">fps</font>   %s', textHex, fps, subHex, pingText)
                if UIRefs.LastPingText ~= pingStr then
                    UIRefs.LastPingText = pingStr
                    iPing.Text = pingStr
                end
            end
        end
    end)

    -- Open / collapse / island animations
    local tFast = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local tFade = TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local tLong = TweenInfo.new(0.46, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local tBlurClose = TweenInfo.new(0.62, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local tBack = TweenInfo.new(0.58, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local function cancelDrags()
        State.MouseDown = false
        State.WindowDrag, State.WindowSpring, State.SliderDrag, State.ColorDrag = nil, nil, nil, nil
        if root and root.Parent then root.Rotation = 0 end
    end
    local function applyBlur(size, instant)
        local b = State.MenuBlur
        if not b then return end
        if instant then
            b.Size = size
        else
            tween(b, size <= 0 and tBlurClose or tLong, { Size = size })
        end
    end
    local function islandPosition()
        return UDim2.new(0.5, 0, 0, islandTop + islandH / 2)
    end

    local function expandFromIsland(instant)
        root.Visible = true
        root.GroupTransparency = 0
        borderStroke.Transparency = 0
        scale.Scale = 1
        local saved = State.MenuSaved or {}
        local targetSize = saved.Size or UDim2.fromOffset(windowW, windowH)
        local targetPos = saved.Position or UDim2.fromScale(0.5, 0.5)
        local token = State.MenuAnimToken
        if instant then
            island.Visible = false
            island.GroupTransparency = 1
            root.Size = targetSize
            root.Position = targetPos
            menuCorner.CornerRadius = UDim.new(0, 12)
            applyBlur(UIRefs.theme().Blur, true)
            local view, other = body, collapsedView
            if State.MenuCollapsed then view, other = collapsedView, body end
            other.Visible = false
            other.GroupTransparency = 1
            view.Visible = true
            view.GroupTransparency = 0
            return
        end
        applyBlur(UIRefs.theme().Blur, false)
        tween(island, tFade, { GroupTransparency = 1 })
        task.delay(0.12, function()
            if State.MenuAnimToken ~= token or not State.Alive then return end
            island.Visible = false
            tween(root, tLong, { Size = targetSize, Position = targetPos })
            tween(menuCorner, tLong, { CornerRadius = UDim.new(0, 12) })
            task.delay(0.15, function()
                if State.MenuAnimToken ~= token or not State.Alive then return end
                local view, other = body, collapsedView
                if State.MenuCollapsed then view, other = collapsedView, body end
                other.Visible = false
                other.GroupTransparency = 1
                view.Visible = true
                view.GroupTransparency = 1
                tween(view, tLong, { GroupTransparency = 0 })
            end)
        end)
    end

    local function expandMenu(instant)
        local wasIsland = State.MenuIsland and true or false
        State.MenuOpen = true
        State.MenuIsland = false
        State.MenuAnimToken = (State.MenuAnimToken or 0) + 1
        cancelDrags()
        if wasIsland and root.Visible then
            expandFromIsland(instant)
            return
        end
        island.Visible = false
        island.GroupTransparency = 1
        root.Visible = true
        local view, other = body, collapsedView
        if State.MenuCollapsed then view, other = collapsedView, body end
        other.Visible = false
        other.GroupTransparency = 1
        view.Visible = true
        if instant then
            root.GroupTransparency = 0
            view.GroupTransparency = 0
            borderStroke.Transparency = 0
            scale.Scale = 1
            applyBlur(UIRefs.theme().Blur, true)
        else
            view.GroupTransparency = 0
            root.GroupTransparency = 1
            borderStroke.Transparency = 1
            scale.Scale = 0.9
            tween(root, tLong, { GroupTransparency = 0 })
            tween(borderStroke, tLong, { Transparency = 0 })
            tween(scale, tBack, { Scale = 1 })
            applyBlur(UIRefs.theme().Blur, false)
        end
    end

    local function collapseToIsland(instant)
        State.MenuSaved = { Position = root.Position, Size = root.Size }
        State.MenuOpen = false
        State.MenuIsland = true
        State.MenuAnimToken = (State.MenuAnimToken or 0) + 1
        cancelDrags()
        if UIRefs.cancelKeyCapture then pcall(UIRefs.cancelKeyCapture) end
        if UIRefs.closePalette then pcall(UIRefs.closePalette) end
        local token = State.MenuAnimToken
        if instant then
            applyBlur(0, true)
            body.Visible = false
            body.GroupTransparency = 1
            collapsedView.Visible = false
            collapsedView.GroupTransparency = 1
            island.Visible = true
            island.GroupTransparency = 0
            root.Visible = true
            root.GroupTransparency = 0
            root.Size = UDim2.fromOffset(islandW, islandH)
            root.Position = islandPosition()
            menuCorner.CornerRadius = UDim.new(0, islandH / 2)
            borderStroke.Transparency = 0
            scale.Scale = 1
            return
        end
        applyBlur(0, false)
        tween(body, tFade, { GroupTransparency = 1 })
        tween(collapsedView, tFade, { GroupTransparency = 1 })
        task.delay(0.12, function()
            if State.MenuAnimToken ~= token or not State.Alive then return end
            body.Visible = false
            body.GroupTransparency = 1
            collapsedView.Visible = false
            collapsedView.GroupTransparency = 1
            island.Visible = true
            island.GroupTransparency = 1
            tween(island, tLong, { GroupTransparency = 0 })
            tween(root, tLong, { Size = UDim2.fromOffset(islandW, islandH), Position = islandPosition() })
            tween(menuCorner, tLong, { CornerRadius = UDim.new(0, islandH / 2) })
        end)
    end

    local function fullCloseMenu(instant)
        State.MenuOpen = false
        State.MenuIsland = false
        State.MenuAnimToken = (State.MenuAnimToken or 0) + 1
        cancelDrags()
        if UIRefs.cancelKeyCapture then pcall(UIRefs.cancelKeyCapture) end
        local function hideAll()
            body.Visible = false
            collapsedView.Visible = false
            island.Visible = false
            root.Visible = false
            root.GroupTransparency = 1
            scale.Scale = 0.92
            borderStroke.Transparency = 1
            applyBlur(0, true)
        end
        if instant then
            hideAll()
            return
        end
        applyBlur(0, false)
        tween(root, tFade, { GroupTransparency = 1 })
        tween(borderStroke, tFade, { Transparency = 1 })
        tween(scale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.92 })
        task.delay(tFade.Time, function()
            if State.MenuOpen or not State.Alive then return end
            hideAll()
        end)
    end

    local function setCollapsed(collapsed, instant)
        if not State.MenuOpen or State.MenuIsland or not root.Visible then return end
        collapsed = collapsed and true or false
        if State.MenuCollapsed == collapsed then return end
        if not instant then
            if os.clock() < (State.CollapseBusyUntil or 0) then return end
            State.CollapseBusyUntil = os.clock() + 0.18
        end
        State.MenuCollapsed = collapsed
        cancelDrags()
        local dx, dy = (collapsedW - windowW) / 2, (collapsedH - windowH) / 2
        if collapsed then
            local pos = root.Position
            if instant then
                body.Visible = false
                body.GroupTransparency = 1
                collapsedView.Visible = true
                collapsedView.GroupTransparency = 0
                root.Size = UDim2.fromOffset(collapsedW, collapsedH)
                root.Position = UDim2.new(pos.X.Scale, pos.X.Offset + dx, pos.Y.Scale, pos.Y.Offset + dy)
            else
                tween(body, tFast, { GroupTransparency = 1 })
                task.delay(tFast.Time, function()
                    if State.MenuCollapsed ~= true or not State.Alive then return end
                    body.Visible = false
                    body.GroupTransparency = 1
                    collapsedView.Visible = true
                    collapsedView.GroupTransparency = 1
                    tween(collapsedView, tLong, { GroupTransparency = 0 })
                    tween(root, tLong, {
                        Size = UDim2.fromOffset(collapsedW, collapsedH),
                        Position = UDim2.new(pos.X.Scale, pos.X.Offset + dx, pos.Y.Scale, pos.Y.Offset + dy),
                    })
                end)
            end
        else
            local pos = root.Position
            if instant then
                collapsedView.Visible = false
                collapsedView.GroupTransparency = 1
                root.Size = UDim2.fromOffset(windowW, windowH)
                root.Position = UDim2.new(pos.X.Scale, pos.X.Offset - dx, pos.Y.Scale, pos.Y.Offset - dy)
                body.Visible = true
                body.GroupTransparency = 0
            else
                tween(collapsedView, tFast, { GroupTransparency = 1 })
                task.delay(tFast.Time, function()
                    if State.MenuCollapsed ~= false or not State.Alive then return end
                    collapsedView.Visible = false
                    collapsedView.GroupTransparency = 1
                    tween(root, tLong, {
                        Size = UDim2.fromOffset(windowW, windowH),
                        Position = UDim2.new(pos.X.Scale, pos.X.Offset - dx, pos.Y.Scale, pos.Y.Offset - dy),
                    })
                    task.delay(0.15, function()
                        if State.MenuCollapsed ~= false or not State.Alive then return end
                        body.Visible = true
                        body.GroupTransparency = 1
                        tween(body, tLong, { GroupTransparency = 0 })
                    end)
                end)
            end
        end
    end

    UIRefs.expandMenu = expandMenu
    UIRefs.collapseToIsland = collapseToIsland
    UIRefs.fullCloseMenu = fullCloseMenu
    UIRefs.setCollapsed = setCollapsed

    function UIRefs.toggleMenu(force, instant, fullClose, quiet)
        if not State.Alive then return end
        if fullClose then
            fullCloseMenu(instant)
            return
        end
        local target = force
        if target == nil then
            target = not (State.MenuOpen and not State.MenuIsland)
        end
        if target then
            if State.MenuOpen and not State.MenuIsland then return end
        else
            if State.MenuIsland and not State.MenuOpen then return end
            if not root.Visible then return end
        end
        if not instant then
            if os.clock() < (State.MenuBusyUntil or 0) then return end
            State.MenuBusyUntil = os.clock() + 0.18
        end
        if target then
            expandMenu(instant)
        else
            collapseToIsland(instant)
        end
        if UIRefs.Indicator then pcall(UIRefs.refreshChrome) end
        if not quiet then pcall(State.PlaySound, "click") end
    end

    -- Indicator (HUD layer, separate from menu)
    local overlay = Util.ensureOverlay()
    local indicator = new("Frame", {
        Name = "Indicator", BackgroundColor3 = th.Background, BackgroundTransparency = 0.22,
        BorderSizePixel = 0, Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(10, 26),
        AutomaticSize = Enum.AutomaticSize.X, Visible = false, ZIndex = 30, Parent = overlay,
    }, { corner(8) })
    local indStroke = new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.45, Parent = indicator })
    UIRefs.themeBind(indStroke, "Color", "Stroke")
    local indDot = new("Frame", {
        BackgroundColor3 = th.Success, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 10),
        Size = UDim2.fromOffset(6, 6), ZIndex = 31, Parent = indicator,
    }, { corner(3) })
    local indLabel = new("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(22, 0), Size = UDim2.fromOffset(10, 26),
        AutomaticSize = Enum.AutomaticSize.X, Font = Enum.Font.GothamBold, TextSize = 11.5,
        TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = "", ZIndex = 31, Parent = indicator,
    })
    UIRefs.Indicator, UIRefs.IndicatorDot, UIRefs.IndicatorLabel = indicator, indDot, indLabel

    State.MenuShellReady = true
    UIRefs.refreshChrome()
end


-- ---------------------------------------------------------------------------
-- Schema controls (classic flat cards, toggle glow, inline HSV picker)
-- ---------------------------------------------------------------------------
local FIELD_LABELS = {
    ["Language"] = "label.language", ["Theme"] = "label.theme", ["ToggleKey"] = "label.menukey",
    ["Notifications"] = "label.notifications", ["Sounds"] = "label.sounds", ["Indicator"] = "label.indicator",
    ["Sky.Enabled"] = "label.customsky", ["Sky.Selected"] = "label.customskychoice",
    ["Fog.Enabled"] = "label.fogenabled", ["Fog.Preset"] = "label.fogpreset",
    ["Fog.Color"] = "label.fogcolor", ["Fog.Density"] = "label.fogdensity",
    ["FullBright.Enabled"] = "label.fullbright",
    ["ESP.Enabled"] = "label.esp", ["ESP.MaxDistance"] = "label.maxesp", ["ESP.Police"] = "label.policeesp",
    ["ESP.Criminals"] = "label.criminals", ["ESP.Peaceful"] = "label.peaceful", ["ESP.Box"] = "label.box",
    ["ESP.Fill"] = "label.fill", ["ESP.Health"] = "label.health", ["ESP.Names"] = "label.names",
    ["ESP.Distance"] = "label.distance", ["ESP.Role"] = "label.role", ["ESP.Glow"] = "label.glow",
    ["ESP.Tracer"] = "label.tracer", ["ESP.BulletTrace"] = "label.bullettrace", ["ESP.Cash"] = "label.cash",
    ["ESP.Resources"] = "label.resources",
    ["ESP.ResourceColor"] = "label.resourcecolor", ["ESP.TungSkin"] = "label.tungskin", ["ESP.WireframeChams"] = "label.wirechams",
    ["ESP.WeaponChamsColor"] = "label.weaponchamscolor", ["ESP.WeaponChamsRGB"] = "label.weaponchamsrgb",
    ["ESP.WeaponChamsRGBSpeed"] = "label.weaponchamsrgbspeed", ["ESP.Color"] = "label.color", ["ESP.PoliceColor"] = "label.policecolor",
    ["ESP.CriminalColor"] = "label.criminalcolor",
    ["Aim.Enabled"] = "label.aimlock", ["Aim.Silent"] = "label.silent", ["Aim.VisibleCheck"] = "label.visible",
    ["Aim.Part"] = "label.aimpart", ["Aim.Priority"] = "label.priority", ["Aim.Prediction"] = "label.prediction",
    ["Aim.PredictionTime"] = "label.predtime", ["Aim.ShowFov"] = "label.showfov", ["Aim.ShowMeters"] = "label.meters",
    ["Aim.Police"] = "label.targetpolice", ["Aim.Criminals"] = "label.targetcriminals", ["Aim.Peaceful"] = "label.targetpeaceful",
    ["Aim.NoKnockout"] = "label.noknock", ["Aim.HighlightTarget"] = "label.aimhighlight", ["Aim.Fov"] = "label.fov",
    ["Aim.Smoothness"] = "label.smooth", ["Aim.MaxDistance"] = "label.aimdist", ["Aim.TargetColor"] = "label.targetcolor",
    ["Aim.Crosshair"] = "label.crosshair", ["Aim.CrosshairStyle"] = "label.crossstyle", ["Aim.CrosshairColor"] = "label.crosscolor",
    ["Rage.Spin"] = "label.spin", ["Rage.SpinSpeed"] = "label.spinspeed", ["Rage.AntiAim"] = "label.antiaim", ["Rage.NoSpread"] = "label.nospread",
    ["Rage.NoRecoil"] = "label.norecoil", ["Rage.AutoFire"] = "label.autofire", ["Rage.AutoFireKey"] = "label.autofirekey",
    ["Rage.AutoFireDelay"] = "label.autofiredelay", ["Rage.RapidFire"] = "label.rapidfire", ["Rage.RapidFireDelay"] = "label.rapiddelay",
    ["Rage.Trigger"] = "label.trigger", ["Rage.TriggerDelay"] = "label.triggerdelay", ["Rage.TriggerRadius"] = "label.triggerradius",
    ["Rage.Speed"] = "label.speed", ["Rage.SpeedValue"] = "label.speedvalue", ["Rage.AutoArrest"] = "label.arrest",
    ["Rage.AutoArrestRadius"] = "label.arrestradius", ["Rage.AutoLoot"] = "label.loot", ["Rage.AutoLootRadius"] = "label.lootradius",
    ["Rage.CarFly"] = "label.carfly", ["Rage.CarFlySpeed"] = "label.carflyspeed", ["Rage.CarFlyKey"] = "label.carflykey",
    ["Camera.Freecam"] = "label.freecam", ["Camera.FreecamSpeed"] = "label.freecamspeed", ["Camera.FreecamKey"] = "label.freecamkey", ["Camera.Aspect43"] = "label.aspect43",
    ["Camera.FovEnabled"] = "label.fovenabled", ["Camera.FovValue"] = "label.fovvalue",
    ["Hit.Sound"] = "label.hitsound", ["Hit.Effect"] = "label.hiteffect",
    ["Alerts.Police"] = "label.alertpolice", ["Alerts.Criminals"] = "label.alertcriminals", ["Alerts.Distance"] = "label.alertdist",
}
UIRefs.FIELD_LABELS = FIELD_LABELS
UIRefs.FieldLabels = FIELD_LABELS
UIRefs.FieldPage = {}


return FIELD_LABELS
end)();

-- ============================================================================
-- MODULE: ui/24_menu_snow.lua
-- Снег в меню: густой снегопад по всему экрану (только при открытом меню),
-- шапка снега СВЕРХУ на кромке окна и её физическое осыпание курсором.
-- ============================================================================
(function()
local W = State.MenuW or 720
local H = State.MenuH or 360
local COLUMNS = 58
local COL_W = W / COLUMNS
local CAP_FRONT_W = COL_W * 1.9
local CAP_BACK_W = COL_W * 2.08
local CAP_OVERLAP = 3.4
local BRUSH_RADIUS = 30
local BRUSH_TOP = 26
local BRUSH_TOP_ABOVE = 28
local MAX_FLAKES = 230
local MAX_DEBRIS = 96
local GRAVITY = 720
local REGROW_BASE = 2.4

local DEBRIS_COLORS = {
    Color3.fromRGB(250, 252, 255),
    Color3.fromRGB(255, 255, 255),
    Color3.fromRGB(222, 236, 252),
}

local function spawnDebris(S, x, y, vx, vy, size, life, rot, spin, color, transparency)
    local pool = S.Debris
    if #pool == 0 then return end
    S.DebrisNext = (S.DebrisNext % #pool) + 1
    local d = pool[S.DebrisNext]
    d.Active = true
    d.X, d.Y = x, y
    d.VX, d.VY = vx, vy
    d.Life, d.MaxLife = life, life
    d.Rot, d.Spin = rot, spin
    d.BaseTransparency = transparency
    local f = d.Frame
    f.BackgroundColor3 = color
    f.BackgroundTransparency = transparency
    f.Size = UDim2.fromOffset(size, size)
    f.Position = UDim2.fromOffset(x, y)
    f.Rotation = rot
    f.Visible = true
end

local function buildSnowLayer(S, gui)
    if S.Layer then pcall(function() S.Layer:Destroy() end) end
    if S.FlakeLayer then pcall(function() S.FlakeLayer:Destroy() end) end

    -- Snow cap + brush debris sit ON TOP of the menu window (outer top edge),
    -- as a sibling above the menu root so the cap can extend above its bounds.
    local capLayer = new("Frame", {
        Name = "MenuSnowCap", BackgroundTransparency = 1, BorderSizePixel = 0,
        ClipsDescendants = false, ZIndex = 56, Parent = gui,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(W, H),
    })
    S.Layer = capLayer
    S.Columns = {}
    S.Debris = {}
    S.DebrisNext = 0
    S.Budget = 0
    S.LastMouse = nil
    S.LastSX, S.LastSY = nil, nil

    -- Bumpy snow blanket resting on the top edge of the menu.
    local seed = math.random() * 6.283
    for i = 1, COLUMNS do
        local cx = (i - 0.5) * COL_W
        local t = (i / COLUMNS) * math.pi * 2
        local lump = 0.5 + 0.24 * math.sin(t * 3.0 + seed) + 0.15 * math.sin(t * 7.0 + seed * 2.3) + 0.08 * math.sin(t * 13.0 + seed * 4.1)
        local maxH = 7.0 + math.clamp(lump, 0, 1) * 9.0
        local back = new("Frame", {
            Name = "SnowBack" .. i, BackgroundColor3 = Color3.fromRGB(180, 204, 234),
            BackgroundTransparency = 0.3, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.fromOffset(cx, CAP_OVERLAP), Size = UDim2.fromOffset(CAP_BACK_W, 0),
            Visible = false, ZIndex = 1, Parent = capLayer,
        }, { corner(UDim.new(1, 0)) })
        local front = new("Frame", {
            Name = "SnowFront" .. i, BackgroundColor3 = Color3.fromRGB(248, 251, 255),
            BackgroundTransparency = 0.04, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.fromOffset(cx, CAP_OVERLAP), Size = UDim2.fromOffset(CAP_FRONT_W, 0),
            Visible = false, ZIndex = 2, Parent = capLayer,
        }, { corner(UDim.new(1, 0)) })
        S.Columns[i] = {
            X = cx, Max = maxH, H = maxH * (S.Build or 0.28), Hold = 0,
            Back = back, Front = front, LastH = -1,
        }
    end

    -- Pool of loose snow pieces used for brush-off physics.
    S.Debris = {}
    for i = 1, MAX_DEBRIS do
        local fr = new("Frame", {
            Name = "Debris" .. i, BackgroundColor3 = DEBRIS_COLORS[1],
            BackgroundTransparency = 0.1, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
            Position = UDim2.fromOffset(-20, -20), Visible = false, ZIndex = 4, Parent = capLayer,
        }, { corner(UDim.new(1, 0)) })
        S.Debris[i] = {
            Frame = fr, Active = false, X = 0, Y = 0, VX = 0, VY = 0,
            Life = 0, MaxLife = 1, Rot = 0, Spin = 0, BaseTransparency = 0.1,
        }
    end

    -- Full-screen dense snowfall layer (visible only while the menu is open).
    local flakeLayer = new("Frame", {
        Name = "MenuSnowfall", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 50, Parent = gui,
    })
    S.FlakeLayer = flakeLayer
    local fw, fh = 1920, 1080
    local cam = workspace.CurrentCamera
    if cam and cam.ViewportSize.X > 1 and cam.ViewportSize.Y > 1 then
        fw, fh = cam.ViewportSize.X, cam.ViewportSize.Y
    end
    S.FlakeW, S.FlakeH = fw, fh
    S.FlakeScale = nil
    S.Flakes = {}
    for i = 1, MAX_FLAKES do
        local size = 2.0 + math.random() * 2.8
        local fr = new("Frame", {
            Name = "Flake" .. i, BackgroundColor3 = DEBRIS_COLORS[math.random(#DEBRIS_COLORS)],
            BackgroundTransparency = 0.12 + math.random() * 0.46, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size),
            Position = UDim2.fromOffset(math.random(6, fw - 6), math.random(0, fh)),
            ZIndex = 1, Parent = flakeLayer,
        }, { corner(UDim.new(1, 0)) })
        S.Flakes[i] = {
            Frame = fr,
            BaseSize = size,
            X = math.random(6, fw - 6),
            Y = math.random(0, fh),
            Speed = 22 + math.random() * 58,
            Drift = (math.random() - 0.5) * 18,
            Sway = 4 + math.random() * 14,
            SwaySpeed = 1.1 + math.random() * 2.4,
            Phase = math.random() * 6.283,
        }
    end
end

local function ensureSnow()
    local body = UIRefs.MenuBody
    local root = State.MenuRoot
    local gui = State.MenuGui
    if not body or not root or not body.Parent or not gui or not gui.Parent then return nil end
    local S = State.MenuSnow
    if not S then
        S = { Build = 0.28, MouseVX = 0, MouseVY = 0, Root = root }
        State.MenuSnow = S
    end
    if S.Layer and S.Layer.Parent == gui and S.FlakeLayer and S.FlakeLayer.Parent == gui
        and S.Root == root and #(S.Columns or {}) == COLUMNS then
        return S
    end
    S.Root = root
    buildSnowLayer(S, gui)
    return S
end

local function syncCapLayer(S, root)
    local absPos, absSize = root.AbsolutePosition, root.AbsoluteSize
    local flakeLayer = S.FlakeLayer
    if not flakeLayer or not flakeLayer.Parent or not absSize or absSize.X <= 0 or absSize.Y <= 0 then
        return nil, nil, nil
    end
    -- AbsolutePosition is in screen space while the ScreenGui ignores the top
    -- inset: convert through the full-screen flake layer, which shares the
    -- gui coordinate space at (0,0).
    local origin = flakeLayer.AbsolutePosition
    local gx = absPos.X - origin.X
    local gy = absPos.Y - origin.Y
    local layer = S.Layer
    -- Mirror the menu root transform: both rotate around their own center.
    layer.Position = UDim2.fromOffset(gx + absSize.X * 0.5, gy + absSize.Y * 0.5)
    layer.Size = UDim2.fromOffset(absSize.X, absSize.Y)
    layer.Rotation = root.Rotation or 0
    local sx = absSize.X / W
    local sy = absSize.Y / H
    return sx, sy, gx, gy, absSize.X, absSize.Y
end

local function updateCapVisual(col, sx, sy)
    local h = col.H
    if h <= 0.08 then
        if col.Front.Visible then col.Front.Visible = false end
        if col.Back.Visible then col.Back.Visible = false end
        col.LastH = 0
        return
    end
    col.LastH = h
    if not col.Front.Visible then col.Front.Visible = true end
    if not col.Back.Visible then col.Back.Visible = true end
    col.Front.Position = UDim2.fromOffset(col.X * sx, CAP_OVERLAP * sy)
    col.Front.Size = UDim2.fromOffset(CAP_FRONT_W * sx, math.max(1, h * sy))
    col.Back.Position = UDim2.fromOffset(col.X * sx, (CAP_OVERLAP + 1.8) * sy)
    col.Back.Size = UDim2.fromOffset(CAP_BACK_W * sx, math.max(1, (h + 1.2) * sy))
end

local function stepSnowflakes(S, dt, gx, gy, gw, gh)
    local layer = S.FlakeLayer
    if not layer or not layer.Parent then return end
    local sw, sh = 0, 0
    local cam = workspace.CurrentCamera
    if cam then
        local vp = cam.ViewportSize
        if vp.X > 1 and vp.Y > 1 then sw, sh = vp.X, vp.Y end
    end
    if sw <= 1 or sh <= 1 then
        local abs = layer.AbsoluteSize
        sw, sh = abs.X, abs.Y
    end
    if sw <= 1 or sh <= 1 then return end
    if S.FlakeW ~= sw or S.FlakeH ~= sh then
        local rx = (S.FlakeW and S.FlakeW > 0) and (sw / S.FlakeW) or 1
        local ry = (S.FlakeH and S.FlakeH > 0) and (sh / S.FlakeH) or 1
        for i = 1, #S.Flakes do
            local f = S.Flakes[i]
            f.X *= rx
            f.Y *= ry
        end
        S.FlakeW, S.FlakeH = sw, sh
    end
    local sizeScale = math.clamp(sh / 1080, 0.8, 1.8)
    if S.FlakeScale ~= sizeScale then
        S.FlakeScale = sizeScale
        for i = 1, #S.Flakes do
            local f = S.Flakes[i]
            local sz = f.BaseSize * sizeScale
            f.Frame.Size = UDim2.fromOffset(sz, sz)
        end
    end
    local speedScale = math.clamp(sh / 900, 0.75, 2.0)
    -- Snow falls across the whole screen (including above the menu), but must
    -- never render inside the menu window itself: flakes are hidden while
    -- their position is inside the menu rectangle.
    gx, gy = tonumber(gx) or 0, tonumber(gy) or 0
    gw, gh = tonumber(gw) or 0, tonumber(gh) or 0
    local menuRight, menuBottom = gx + gw, gy + gh
    for i = 1, #S.Flakes do
        local f = S.Flakes[i]
        f.Phase += dt * f.SwaySpeed
        f.X += f.Drift * dt
        f.Y += f.Speed * speedScale * dt
        if f.Y > sh + 8 then
            f.Y = -8 - math.random() * 30
            f.X = math.random(4, math.max(5, math.floor(sw - 4)))
            f.Speed = 22 + math.random() * 58
            f.Drift = (math.random() - 0.5) * 18
        end
        if f.X < -10 then
            f.X = sw + 10
        elseif f.X > sw + 10 then
            f.X = -10
        end
        local px = f.X + math.sin(f.Phase) * f.Sway
        local insideMenu = px >= gx + 1 and px <= menuRight - 1 and f.Y >= gy + 1 and f.Y <= menuBottom - 1
        local fr = f.Frame
        local wantVisible = not insideMenu
        if fr.Visible ~= wantVisible then fr.Visible = wantVisible end
        if wantVisible then
            fr.Position = UDim2.fromOffset(px, f.Y)
        end
    end
end

local function stepSnow(dt)
    if not State.Alive then return end
    local S = ensureSnow()
    if not S then return end
    local root = State.MenuRoot
    local body = UIRefs.MenuBody
    local menuOpen = root ~= nil and root.Visible and body ~= nil and body.Visible
        and State.MenuOpen and not State.MenuIsland and not State.MenuCollapsed

    if S.Layer and S.Layer.Parent then
        if S.Layer.Visible ~= menuOpen then S.Layer.Visible = menuOpen end
    end
    if S.FlakeLayer and S.FlakeLayer.Parent then
        if S.FlakeLayer.Visible ~= menuOpen then S.FlakeLayer.Visible = menuOpen end
    end
    if not menuOpen then
        S.LastMouse = nil
        return
    end

    dt = math.clamp(tonumber(dt) or (1 / 60), 1 / 240, 0.1)
    local now = os.clock()

    local sx, sy, gx, gy, gw, gh = syncCapLayer(S, root)
    if not sx or not sy then
        S.LastMouse = nil
        return
    end

    -- Dense snowfall across the whole screen; flakes inside the menu rectangle
    -- are hidden while the snow above/around the window keeps falling.
    stepSnowflakes(S, dt, gx, gy, gw, gh)

    -- Snow slowly builds up a full cap after opening the menu.
    if S.Build < 1 then
        S.Build = math.min(1, S.Build + dt / 11)
    end

    -- Brush detection: pointer over the snow cap on the top edge shakes snow off.
    local brushing = false
    local localX = -999
    local brushSpeed = 0
    local okMouse, mouse = pcall(function() return UserInputService:GetMouseLocation() end)
    local absPos, absSize = root.AbsolutePosition, root.AbsoluteSize
    if okMouse and typeof(mouse) == "Vector2" and absSize.X > 0 and absSize.Y > 0 then
        local scaleX = W / absSize.X
        local scaleY = H / absSize.Y
        localX = (mouse.X - absPos.X) * scaleX
        local localY = (mouse.Y - absPos.Y) * scaleY
        local prev = S.LastMouse
        S.LastMouse = mouse
        local vx, vy = 0, 0
        if prev then
            vx = (mouse.X - prev.X) * scaleX / dt
            vy = (mouse.Y - prev.Y) * scaleY / dt
        end
        local blend = math.clamp(dt * 14, 0, 1)
        S.MouseVX += (vx - S.MouseVX) * blend
        S.MouseVY += (vy - S.MouseVY) * blend
        brushSpeed = math.sqrt(S.MouseVX * S.MouseVX + S.MouseVY * S.MouseVY)
        if localX >= -10 and localX <= W + 10 and localY >= -BRUSH_TOP_ABOVE and localY <= BRUSH_TOP then
            brushing = true
        end
    else
        S.LastMouse = nil
    end

    if brushing then
        local rate = 36 + math.min(brushSpeed, 900) * 0.25
        local radiusLocal = BRUSH_RADIUS
        for i = 1, #S.Columns do
            local col = S.Columns[i]
            if col.H > 0.02 then
                local dist = math.abs(col.X - localX)
                if dist <= radiusLocal then
                    local falloff = 1 - dist / radiusLocal
                    falloff = falloff * falloff * (3 - 2 * falloff)
                    local take = math.min(col.H, rate * falloff * dt)
                    if take > 0 then
                        col.H -= take
                        col.Hold = now + 0.4
                        S.Budget += take * falloff * 1.4
                    end
                end
            end
        end
        local spawned = 0
        while S.Budget >= 1 and spawned < 12 do
            S.Budget -= 1
            spawned += 1
            local sxLocal = localX + (math.random() - 0.5) * radiusLocal * 1.7
            local px = math.clamp(sxLocal * sx, 4 * sx, (W - 4) * sx)
            local py = (CAP_OVERLAP - math.random(1, 9)) * sy
            local vx = (math.clamp(S.MouseVX * 0.4, -430, 430) + (math.random() - 0.5) * 130) * sx
            local vy = (-math.random(18, 115) + math.clamp(S.MouseVY * 0.16, -80, 80)) * sy
            local size = (2.0 + math.random() * 3.6) * sx
            local color = DEBRIS_COLORS[math.random(#DEBRIS_COLORS)]
            spawnDebris(S, px, py, vx, vy, size, 0.7 + math.random() * 0.8,
                math.random() * 360, (math.random() - 0.5) * 520, color, 0.04 + math.random() * 0.2)
        end
        S.Budget = math.min(S.Budget, 8)
    end

    -- Regrow carved snow and animate the snow cap.
    local scaleChanged = S.LastSX ~= sx or S.LastSY ~= sy
    if scaleChanged then
        S.LastSX, S.LastSY = sx, sy
    end
    for i = 1, #S.Columns do
        local col = S.Columns[i]
        local target = col.Max * S.Build
        if col.H < target and now >= col.Hold then
            col.H = math.min(target, col.H + (REGROW_BASE + col.Max * 0.28) * dt)
        elseif col.H > target then
            col.H = target
        end
        local wantVisible = col.H > 0.08
        if scaleChanged or math.abs(col.H - col.LastH) > 0.16 or wantVisible ~= col.Front.Visible then
            updateCapVisual(col, sx, sy)
        end
    end

    -- Loose snow physics (gravity, drag, spin, fade) above the menu.
    local maxY = (H + 20) * sy
    local maxX = (W + 20) * sx
    for i = 1, #S.Debris do
        local d = S.Debris[i]
        if d.Active then
            d.Life -= dt
            if d.Life <= 0 or d.Y > maxY or d.X < -20 * sx or d.X > maxX then
                d.Active = false
                d.Frame.Visible = false
            else
                d.VY += GRAVITY * sy * dt
                d.VX *= math.max(0, 1 - 0.35 * dt)
                d.X += d.VX * dt
                d.Y += d.VY * dt
                d.Rot += d.Spin * dt
                -- Loose snow must not fall into the menu window either; the
                -- cap layer is aligned with the menu rect, so local y >= 0 is
                -- already inside the menu face.
                if d.Y >= -0.5 and d.X >= 0 and d.X <= (W + 0.5) * sx then
                    d.Active = false
                    d.Frame.Visible = false
                else
                    local progress = 1 - d.Life / d.MaxLife
                    local fade = math.clamp((progress - 0.35) / 0.65, 0, 1)
                    d.Frame.Position = UDim2.fromOffset(d.X, d.Y)
                    d.Frame.Rotation = d.Rot
                    d.Frame.BackgroundTransparency = d.BaseTransparency + (1 - d.BaseTransparency) * fade
                end
            end
        end
    end
end

connect(RunService.Heartbeat, stepSnow)
end)();

-- ============================================================================
-- MODULE: ui/25_controls.lua
-- Фабрики элементов управления: тумблеры, слайдеры, выбор, цвет, клавиши, кастомное небо.
-- ============================================================================
local PAGE_DEFS = (function()
local function fieldLabelKey(field)
    return FIELD_LABELS[field.path] or "label.esp"
end

local function labelPrefixText(labelKey, prefixKey)
    local text = Locale.t(labelKey)
    if prefixKey then text = text .. "   ·   " .. Locale.t(prefixKey) end
    return text
end

local function formatSliderValue(field, v)
    if field.step and field.step < 1 then return string.format("%.2f", v) end
    return string.format("%d", math.floor((tonumber(v) or 0) + 0.5))
end

function UIRefs.buildCustomSkyControl(parent, order)
    local th = UIRefs.theme()
    local headerHeight = 42
    local optionHeight = 29
    local optionGap = 4
    local menuTop = 47
    local menuHeight = 8 + #CUSTOM_SKY_OPTIONS * (optionHeight + optionGap) - optionGap
    local expanded = false
    local expandToken = 0

    local row = new("Frame", {
        Name = "Row_CustomSky", BackgroundColor3 = th.Element,
        BackgroundTransparency = th.ElementAlpha, BorderSizePixel = 0,
        ClipsDescendants = true, LayoutOrder = order or 0,
        Size = UDim2.new(1, 0, 0, headerHeight), Parent = parent,
    }, { corner(8) })
    local rowStroke = new("UIStroke", {
        Color = th.Stroke, Thickness = 1, Transparency = 0.5,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = row,
    })
    UIRefs.themeBind(row, "BackgroundColor3", "Element")
    UIRefs.themeBind(row, "BackgroundTransparency", nil, "ElementAlpha")
    UIRefs.themeBind(rowStroke, "Color", "Stroke")

    -- One header button handles left-click toggle and right-click preset list.
    -- There is intentionally no textual ON/OFF label; the small status dot is enough.
    local header = new("TextButton", {
        Name = "CustomSkyHeader", Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, headerHeight), BackgroundTransparency = 1,
        AutoButtonColor = false, Text = "", ZIndex = 3, Parent = row,
    })
    local title = new("TextLabel", {
        Name = "Title", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 2), Size = UDim2.new(1, -92, 0, 19),
        Font = Enum.Font.GothamMedium, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = th.Text,
        Text = Locale.t("label.customsky"), ZIndex = 4, Parent = header,
    })
    local subtitle = new("TextLabel", {
        Name = "SelectedSky", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 21), Size = UDim2.new(1, -92, 0, 16),
        Font = Enum.Font.Gotham, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = th.SubText,
        Text = "15983996673", ZIndex = 4, Parent = header,
    })
    local statusDot = new("TextLabel", {
        Name = "StatusDot", BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0),
        Size = UDim2.fromOffset(12, 18), Font = Enum.Font.GothamBlack,
        TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center,
        TextColor3 = th.Off, Text = "●", ZIndex = 4, Parent = header,
    })
    local arrow = new("TextLabel", {
        Name = "Arrow", BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -15, 0.5, 0),
        Size = UDim2.fromOffset(14, 20), Font = Enum.Font.GothamBold,
        TextSize = 13, TextColor3 = th.SubText, Text = "▾", ZIndex = 4, Parent = header,
    })

    local menu = new("Frame", {
        Name = "SkyChoices", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, menuTop), Size = UDim2.new(1, -16, 0, menuHeight),
        Visible = false, ZIndex = 5, Parent = row,
    })
    local optionButtons = {}

    local function refresh()
        if not row.Parent then return end
        local theme = UIRefs.theme()
        local enabled = Config.Sky and Config.Sky.Enabled == true
        local selected = tostring(Config.Sky and Config.Sky.Selected or CUSTOM_SKY_OPTIONS[1].Id)
        local selectedName = CUSTOM_SKY_OPTIONS[1].Name
        for _, option in ipairs(CUSTOM_SKY_OPTIONS) do
            if option.Id == selected then selectedName = option.Name; break end
        end
        title.Text = Locale.t("label.customsky")
        subtitle.Text = selectedName .. "  •  " .. selected
        statusDot.TextColor3 = (State.CustomSky and State.CustomSky.LastError)
            and theme.Danger or (State.CustomSky and State.CustomSky.LoadingId and theme.Accent or (enabled and theme.Success or theme.Off))
        arrow.Text = "▾"
        for index, option in ipairs(CUSTOM_SKY_OPTIONS) do
            local button = optionButtons[index]
            local chosen = option.Id == selected
            if button and button.Parent then
                button.Text = (chosen and "✓  " or "   ") .. option.Name .. "   •   " .. option.Id
                button.BackgroundColor3 = chosen and theme.Accent or theme.Input
                button.TextColor3 = chosen and theme.AccentText or theme.SubText
            end
        end
    end

    for index, option in ipairs(CUSTOM_SKY_OPTIONS) do
        local button = new("TextButton", {
            Name = "SkyOption" .. index,
            Position = UDim2.fromOffset(0, 8 + (index - 1) * (optionHeight + optionGap)),
            Size = UDim2.new(1, 0, 0, optionHeight),
            BackgroundColor3 = th.Input, BackgroundTransparency = 1,
            BorderSizePixel = 0, AutoButtonColor = false,
            Font = Enum.Font.GothamMedium, TextSize = 11,
            TextColor3 = th.SubText, TextTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = option.Name .. "   •   " .. option.Id,
            ZIndex = 6, Parent = menu,
        }, { corner(6), new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 1 }) })
        button.MouseButton1Click:Connect(function()
            if not State.Alive then return end
            Util.commitConfig("Sky.Selected", option.Id)
            if not Config.Sky.Enabled then Util.commitConfig("Sky.Enabled", true) end
            if State.PlaySound then pcall(State.PlaySound, "toggle") end
            local token = expandToken + 1
            expandToken = token
            expanded = false
            tween(row, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, headerHeight),
            })
            tween(arrow, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = 0 })
            for _, optionButton in ipairs(optionButtons) do
                tween(optionButton, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    BackgroundTransparency = 1, TextTransparency = 1,
                })
            end
            task.delay(0.25, function()
                if expandToken == token and menu.Parent then menu.Visible = false end
            end)
        end)
        optionButtons[index] = button
    end

    local function setExpanded(value)
        value = value and true or false
        if expanded == value then return end
        expanded = value
        expandToken += 1
        local token = expandToken
        if expanded then
            menu.Visible = true
            row.Size = UDim2.new(1, 0, 0, headerHeight)
            for index, button in ipairs(optionButtons) do
                local baseY = 4 + (index - 1) * (optionHeight + optionGap)
                button.Position = UDim2.fromOffset(0, baseY + 7)
                button.BackgroundTransparency = 1
                button.TextTransparency = 1
                tween(button, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, (index - 1) * 0.025), {
                    Position = UDim2.fromOffset(0, baseY),
                    BackgroundTransparency = 0.08,
                    TextTransparency = 0,
                })
            end
            tween(row, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, menuTop + menuHeight + 5),
            })
            tween(arrow, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = 180 })
        else
            tween(row, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, headerHeight),
            })
            tween(arrow, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = 0 })
            for _, button in ipairs(optionButtons) do
                tween(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    BackgroundTransparency = 1, TextTransparency = 1,
                })
            end
            task.delay(0.29, function()
                if expandToken == token and not expanded and menu.Parent then menu.Visible = false end
            end)
        end
        if State.PlaySound then pcall(State.PlaySound, "click") end
    end

    header.MouseButton1Click:Connect(function()
        if not State.Alive then return end
        Util.commitConfig("Sky.Enabled", not (Config.Sky and Config.Sky.Enabled == true))
        if State.PlaySound then pcall(State.PlaySound, "toggle") end
    end)
    header.MouseButton2Click:Connect(function()
        setExpanded(not expanded)
    end)

    State.CustomSky.OnStatusChanged = refresh
    UIRefs.addListener("Sky.Enabled", refresh, row)
    UIRefs.addListener("Sky.Selected", refresh, row)
    UIRefs.addThemeCallback(refresh, row)
    UIRefs.addLocaleCallback(refresh, row)
    row.MouseEnter:Connect(function()
        if row.Parent then
            tween(row, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundColor3 = UIRefs.theme().Element:Lerp(Color3.new(1, 1, 1), 0.045),
            })
        end
    end)
    row.MouseLeave:Connect(function()
        if row.Parent then
            tween(row, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundColor3 = UIRefs.theme().Element,
            })
        end
    end)

    UIRefs.CustomSkyRow = row
    refresh()
    return row
end

function UIRefs.buildControl(parent, field, order, prefixKey, fullWidth)
    local path = field.path
    if path == "Sky.Enabled" then
        return UIRefs.buildCustomSkyControl(parent, order)
    end
    local labelKey = fieldLabelKey(field)
    local th = UIRefs.theme()
    local panelTween = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local row = new("Frame", {
        Name = "Row_" .. path:gsub("%.", "_"), BackgroundColor3 = th.Element, BackgroundTransparency = th.ElementAlpha,
        BorderSizePixel = 0, LayoutOrder = order or 0, Size = UDim2.new(1, 0, 0, 40), Parent = parent,
    }, { corner(8) })
    local rowStroke = new("UIStroke", {
        Color = th.Stroke, Thickness = 1, Transparency = 0.5,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = row,
    })
    UIRefs.themeBind(row, "BackgroundColor3", "Element")
    UIRefs.themeBind(row, "BackgroundTransparency", nil, "ElementAlpha")
    UIRefs.themeBind(rowStroke, "Color", "Stroke")

    row.MouseEnter:Connect(function()
        if row.Parent then row.BackgroundColor3 = UIRefs.theme().Element:Lerp(Color3.new(1, 1, 1), 0.05) end
    end)
    row.MouseLeave:Connect(function()
        if row.Parent then row.BackgroundColor3 = UIRefs.theme().Element end
    end)

    local function makeLabel(props)
        local base = {
            BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = th.Text,
            TextXAlignment = Enum.TextXAlignment.Left, Text = labelPrefixText(labelKey, prefixKey), Parent = row,
        }
        if prefixKey then base.TextTruncate = Enum.TextTruncate.AtEnd end
        for k, v in pairs(props or {}) do base[k] = v end
        local label = new("TextLabel", base)
        UIRefs.themeBind(label, "TextColor3", "Text")
        UIRefs.addLocaleCallback(function()
            if label.Parent then label.Text = labelPrefixText(labelKey, prefixKey) end
        end, row)
        return label
    end

    if field.color then
        -- Classic inline HSV color card (40px collapsed, 170px expanded)
        local headerH, expandedH = 40, 170
        local value = Util.getPath(path)
        local hue, sat, val = 0, 1, 1
        if typeof(value) == "Color3" then
            local h0, s0, v0 = value:ToHSV()
            hue = math.min(h0, 0.999)
            sat, val = s0, v0
        end
        local expanded = false
        row.Size = UDim2.new(1, 0, 0, headerH)
        row.ClipsDescendants = true
        local label = makeLabel({ Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -150, 0, headerH) })
        local openHit = new("TextButton", {
            Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -140, 0, headerH),
            BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 2, Parent = row,
        })
        local swatch = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 9), Size = UDim2.fromOffset(22, 22),
            BackgroundColor3 = Color3.fromHSV(hue, sat, val), BorderSizePixel = 0, Text = "",
            AutoButtonColor = false, ZIndex = 3, Parent = row,
        }, { corner(6), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.75 }) })
        local hexBox = new("TextBox", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -44, 0, 8), Size = UDim2.fromOffset(78, 24),
            BackgroundColor3 = th.Background, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12,
            TextColor3 = th.SubText, PlaceholderText = "#RRGGBB", ClearTextOnFocus = false, Text = "#RRGGBB",
            ZIndex = 3, Parent = row,
        }, { corner(6) })
        UIRefs.themeBind(hexBox, "BackgroundColor3", "Background")
        UIRefs.themeBind(hexBox, "TextColor3", "SubText")

        local svFrame = new("Frame", {
            Position = UDim2.fromOffset(14, 52), Size = UDim2.new(1, -62, 0, 104),
            BackgroundColor3 = Color3.fromHSV(hue, 1, 1), BorderSizePixel = 0, Parent = row,
        }, { corner(6) })
        new("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = svFrame,
        }, {
            corner(6),
            new("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1),
                }),
            }),
        })
        new("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = svFrame,
        }, {
            corner(6),
            new("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0),
                }),
            }),
        })
        local svMarker = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1,
            ZIndex = 5, Parent = svFrame,
        }, { corner(6), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })
        local svHit = new("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false,
            Text = "", ZIndex = 4, Parent = svFrame,
        })
        local hueKeys = {}
        for i = 0, 6 do
            table.insert(hueKeys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i == 6 and 0 or i / 6, 1, 1)))
        end
        local hueFrame = new("Frame", {
            Position = UDim2.new(1, -38, 0, 52), Size = UDim2.fromOffset(18, 104),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = row,
        }, { corner(6), new("UIGradient", { Rotation = 90, Color = ColorSequence.new(hueKeys) }) })
        local hueMarker = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 6, 0, 6), BackgroundTransparency = 1,
            ZIndex = 5, Parent = hueFrame,
        }, { corner(3), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })
        local hueHit = new("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false,
            Text = "", ZIndex = 4, Parent = hueFrame,
        })

        local function redraw()
            local c = Color3.fromHSV(hue, sat, val)
            svFrame.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
            svMarker.Position = UDim2.fromScale(sat, 1 - val)
            hueMarker.Position = UDim2.fromScale(0.5, hue)
            swatch.BackgroundColor3 = c
            hexBox.Text = "#" .. c:ToHex():upper()
        end
        local function commitColor()
            Util.commitConfig(path, Color3.fromHSV(hue, sat, val))
        end
        local function syncFromConfig()
            local v = Util.getPath(path)
            if typeof(v) == "Color3" then
                local h0, s0, v0 = v:ToHSV()
                hue = math.min(h0, 0.999)
                sat, val = s0, v0
            end
            redraw()
        end
        local function togglePanel()
            expanded = not expanded
            tween(row, panelTween, { Size = UDim2.new(1, 0, 0, expanded and expandedH or headerH) })
        end
        local function bindColorDrag(frame, updateFn)
            frame.InputBegan:Connect(function(input)
                if not State.Alive or not row.Parent then return end
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
                State.ColorDrag = { Fn = function(pos)
                    if row.Parent then updateFn(pos) end
                end }
                updateFn(input.Position)
            end)
        end
        bindColorDrag(svHit, function(pos)
            local sx = math.max(svFrame.AbsoluteSize.X, 1)
            local sy = math.max(svFrame.AbsoluteSize.Y, 1)
            sat = math.clamp((pos.X - svFrame.AbsolutePosition.X) / sx, 0, 1)
            val = 1 - math.clamp((pos.Y - svFrame.AbsolutePosition.Y) / sy, 0, 1)
            redraw()
            commitColor()
        end)
        bindColorDrag(hueHit, function(pos)
            local sy = math.max(hueFrame.AbsoluteSize.Y, 1)
            hue = math.clamp((pos.Y - hueFrame.AbsolutePosition.Y) / sy, 0, 0.999)
            redraw()
            commitColor()
        end)

        openHit.MouseButton1Click:Connect(function()
            if State.Alive then togglePanel() end
        end)
        swatch.MouseButton1Click:Connect(function()
            if State.Alive then togglePanel() end
        end)
        hexBox.Focused:Connect(function()
            if State.Alive then State.FocusCount = (State.FocusCount or 0) + 1 end
        end)
        hexBox.FocusLost:Connect(function()
            State.FocusCount = math.max((State.FocusCount or 0) - 1, 0)
            local c = Util.parseHex(hexBox.Text)
            if c then
                local h0, s0, v0 = c:ToHSV()
                hue = math.min(h0, 0.999)
                sat, val = s0, v0
                redraw()
                commitColor()
            else
                redraw()
            end
        end)

        table.insert(UIRefs.ColorClosers, { Owner = row, Fn = function()
            if not row.Parent then return end
            if expanded then
                expanded = false
                tween(row, panelTween, { Size = UDim2.new(1, 0, 0, headerH) })
            end
        end })
        UIRefs.addListener(path, syncFromConfig, row)
        UIRefs.addThemeCallback(function()
            if row.Parent then redraw() end
        end, row)
        syncFromConfig()
    elseif field.key then
        row.Size = UDim2.new(1, 0, 0, 40)
        local label = makeLabel({ Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -150, 1, 0) })
        local keyBtn = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(112, 24),
            BackgroundColor3 = th.Background, BorderSizePixel = 0, AutoButtonColor = false,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = th.SubText,
            Text = Util.keyName(Util.getPath(path)), Parent = row,
        }, { corner(6) })
        local keyStroke = new("UIStroke", { Color = th.Stroke, Thickness = 1, Parent = keyBtn })
        UIRefs.themeBind(keyBtn, "BackgroundColor3", "Background")
        local function refresh()
            if not row.Parent then return end
            local t = UIRefs.theme()
            local capturing = State.CaptureKey and State.CaptureKey.Path == path
            keyBtn.Text = capturing and Locale.t("key.press") or Util.keyName(Util.getPath(path))
            keyBtn.TextColor3 = capturing and t.Accent or t.SubText
            keyStroke.Color = capturing and t.Accent or t.Stroke
            keyBtn.BackgroundColor3 = t.Background
        end
        UIRefs.addLocaleCallback(refresh, row)
        UIRefs.addThemeCallback(refresh, row)
        UIRefs.addListener(path, refresh, row)
        keyBtn.MouseEnter:Connect(function()
            if keyBtn.Parent and not (State.CaptureKey and State.CaptureKey.Path == path) then
                keyStroke.Color = UIRefs.theme().SubText
            end
        end)
        keyBtn.MouseLeave:Connect(refresh)
        keyBtn.MouseButton1Click:Connect(function()
            if not State.Alive then return end
            if UIRefs.beginKeyCapture then UIRefs.beginKeyCapture(path, keyBtn) end
        end)
        refresh()
    elseif field.values then
        -- Classic dropdown card
        local values = field.values
        local headerH, optH, optGap = 40, 30, 4
        local expandedH = headerH + 4 + (#values * (optH + optGap)) + 4
        local expanded = false
        local refresh, togglePanel
        local function optLabel(v)
            return Locale.t("opt." .. tostring(v))
        end
        row.Size = UDim2.new(1, 0, 0, headerH)
        row.ClipsDescendants = true
        local label = makeLabel({ Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -150, 0, headerH) })
        local openHit = new("TextButton", {
            Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, headerH),
            BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 2, Parent = row,
        })
        local valueBtn = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 8), Size = UDim2.fromOffset(110, 24),
            BackgroundColor3 = th.Background, BorderSizePixel = 0, AutoButtonColor = false,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = th.Text, Text = "", ZIndex = 3, Parent = row,
        }, { corner(6) })
        local valueStroke = new("UIStroke", { Color = th.Stroke, Thickness = 1, Parent = valueBtn })
        UIRefs.themeBind(valueBtn, "BackgroundColor3", "Background")
        UIRefs.themeBind(valueBtn, "TextColor3", "Text")
        UIRefs.themeBind(valueStroke, "Color", "Stroke")
        local optionButtons = {}
        for i, opt in ipairs(values) do
            local ob = new("TextButton", {
                Position = UDim2.new(0, 10, 0, headerH + 4 + (i - 1) * (optH + optGap)),
                Size = UDim2.new(1, -20, 0, optH), BackgroundColor3 = th.Background, BorderSizePixel = 0,
                AutoButtonColor = false, Font = Enum.Font.GothamMedium, TextSize = 13, Text = optLabel(opt),
                TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
            }, { corner(6), new("UIPadding", { PaddingLeft = UDim.new(0, 12) }) })
            UIRefs.themeBind(ob, "BackgroundColor3", "Background")
            optionButtons[i] = { Button = ob, Value = opt }
            ob.MouseEnter:Connect(function()
                if ob.Parent then ob.BackgroundColor3 = UIRefs.theme().Background:Lerp(Color3.new(1, 1, 1), 0.06) end
            end)
            ob.MouseLeave:Connect(function()
                if ob.Parent then ob.BackgroundColor3 = UIRefs.theme().Background end
            end)
            ob.MouseButton1Click:Connect(function()
                if not State.Alive or not row.Parent then return end
                local curVal = Util.getPath(path)
                expanded = false
                tween(row, panelTween, { Size = UDim2.new(1, 0, 0, headerH) })
                if curVal ~= opt then
                    Util.commitConfig(path, opt)
                    pcall(State.PlaySound, "click")
                end
                refresh()
            end)
        end
        togglePanel = function()
            expanded = not expanded
            tween(row, panelTween, { Size = UDim2.new(1, 0, 0, expanded and expandedH or headerH) })
        end
        refresh = function()
            if not row.Parent then return end
            local t = UIRefs.theme()
            local curVal = Util.getPath(path)
            valueBtn.Text = optLabel(curVal)
            valueBtn.BackgroundColor3 = t.Background
            valueBtn.TextColor3 = t.Text
            valueStroke.Color = t.Stroke
            for _, entry in ipairs(optionButtons) do
                entry.Button.Text = optLabel(entry.Value)
                entry.Button.BackgroundColor3 = t.Background
                entry.Button.TextColor3 = (entry.Value == curVal) and t.Accent or t.Text
            end
        end
        openHit.MouseButton1Click:Connect(function()
            if State.Alive then togglePanel() end
        end)
        valueBtn.MouseButton1Click:Connect(function()
            if State.Alive then togglePanel() end
        end)
        UIRefs.addLocaleCallback(refresh, row)
        UIRefs.addThemeCallback(refresh, row)
        if path ~= "Theme" and path ~= "Language" then UIRefs.addListener(path, refresh, row) end
        refresh()
    elseif type(Util.getPath(path)) == "number" then
        -- Classic slider row (54px)
        local minV = field.min or 0
        local maxV = field.max or 100
        local step = field.step or 1
        local decimals = (step < 1) and 2 or 0
        row.Size = UDim2.new(1, 0, 0, 54)
        local label = makeLabel({ Position = UDim2.fromOffset(14, 2), Size = UDim2.new(1, -90, 0, 28) })
        local valueBox = new("TextBox", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 2), Size = UDim2.fromOffset(78, 28),
            BackgroundTransparency = 1, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 13,
            Text = "", ClearTextOnFocus = false, TextEditable = true, TextColor3 = th.SubText,
            TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3, Parent = row,
        })
        local track = new("Frame", {
            Position = UDim2.fromOffset(14, 38), Size = UDim2.new(1, -28, 0, 6),
            BackgroundColor3 = th.Off, BorderSizePixel = 0, Parent = row,
        }, { corner(3) })
        local fill = new("Frame", {
            Size = UDim2.fromScale(0, 1), BackgroundColor3 = th.Accent, BorderSizePixel = 0, Parent = track,
        }, { corner(3) })
        local knob = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(14, 14),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2, Parent = track,
        }, { corner(7) })
        local hit = new("TextButton", {
            Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 28),
            BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 4, Parent = row,
        })
        UIRefs.themeBind(track, "BackgroundColor3", "Off")
        UIRefs.themeBind(fill, "BackgroundColor3", "Accent")

        local function setVisual(v)
            v = tonumber(v) or minV
            local alpha = math.clamp((v - minV) / math.max(maxV - minV, 0.0001), 0, 1)
            fill.Size = UDim2.fromScale(alpha, 1)
            knob.Position = UDim2.fromScale(alpha, 0.5)
            if not valueBox:IsFocused() then
                valueBox.Text = string.format("%." .. decimals .. "f", v)
            end
        end
        local function refresh()
            if not row.Parent then return end
            local t = UIRefs.theme()
            track.BackgroundColor3 = t.Off
            fill.BackgroundColor3 = t.Accent
            if not valueBox:IsFocused() then valueBox.TextColor3 = t.SubText end
            setVisual(Util.getPath(path))
        end
        UIRefs.addLocaleCallback(refresh, row)
        UIRefs.addThemeCallback(refresh, row)
        UIRefs.addListener(path, refresh, row)
        refresh()

        local function quantize(v)
            v = math.clamp(v, minV, maxV)
            v = math.clamp(math.floor(((v - minV) / step) + 0.5000001) * step + minV, minV, maxV)
            if decimals == 0 then v = math.floor(v + 0.5) end
            return math.floor(v * 1000 + 0.5) / 1000
        end
        local function setFromX(x)
            local abs = track.AbsolutePosition.X
            local sx = track.AbsoluteSize.X
            if sx <= 0 then return end
            local alpha = math.clamp((x - abs) / sx, 0, 1)
            local val = quantize(minV + alpha * (maxV - minV))
            if val ~= Util.getPath(path) then Util.commitConfig(path, val) end
        end
        hit.InputBegan:Connect(function(input)
            if not State.Alive or not row.Parent then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                State.SliderDrag = { Update = setFromX, Track = track, Path = path }
                setFromX(input.Position.X)
            end
        end)
        valueBox.Focused:Connect(function()
            if not State.Alive then return end
            State.FocusCount = (State.FocusCount or 0) + 1
            local v = tonumber(Util.getPath(path)) or minV
            valueBox.Text = string.format("%." .. decimals .. "f", v)
            valueBox.TextColor3 = UIRefs.theme().Text
            task.defer(function()
                if valueBox.Parent and valueBox:IsFocused() then
                    pcall(function()
                        valueBox.SelectionStart = 1
                        valueBox.CursorPosition = #valueBox.Text + 1
                    end)
                end
            end)
        end)
        valueBox.FocusLost:Connect(function()
            State.FocusCount = math.max((State.FocusCount or 0) - 1, 0)
            valueBox.TextColor3 = UIRefs.theme().SubText
            local raw = string.gsub(tostring(valueBox.Text or ""), "[^%d%.,%-]", "")
            raw = string.gsub(raw, ",", ".")
            local typed = tonumber(raw)
            if typed then
                local v = quantize(typed)
                if v ~= Util.getPath(path) then
                    Util.commitConfig(path, v)
                    return
                end
            end
            refresh()
        end)
    else
        -- Classic toggle row (40px) with triple glow rings
        local headerH = 40
        local glowAlphas = { 0.8, 0.9, 0.96 }
        row.Size = UDim2.new(1, 0, 0, headerH)
        local label = makeLabel({ Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -70, 1, 0) })
        local glows = {}
        for i = 1, 3 do
            glows[i] = new("Frame", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14 + 3 * i, 0.5, 0),
                Size = UDim2.fromOffset(38 + 6 * i, 20 + 6 * i), BackgroundColor3 = th.Accent,
                BackgroundTransparency = 1, BorderSizePixel = 0, Parent = row,
            }, { corner(UDim.new(1, 0)) })
            UIRefs.themeBind(glows[i], "BackgroundColor3", "Accent")
        end
        local pill = new("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(38, 20),
            BackgroundColor3 = th.Off, BorderSizePixel = 0, Parent = row,
        }, { corner(10) })
        UIRefs.themeBind(pill, "BackgroundColor3", "Off")
        local knob = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(16, 16),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2, Parent = pill,
        }, { corner(8) })
        local overlay = new("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false,
            Text = "", ZIndex = 3, Parent = row,
        })
        local function setVisual()
            if not row.Parent then return end
            local t = UIRefs.theme()
            local v = Util.getPath(path) == true
            pill.BackgroundColor3 = v and t.Accent or t.Off
            knob.Position = v and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
            for i, g in ipairs(glows) do
                g.BackgroundTransparency = v and glowAlphas[i] or 1
            end
        end
        UIRefs.addThemeCallback(setVisual, row)
        UIRefs.addListener(path, setVisual, row)
        overlay.MouseButton1Click:Connect(function()
            if not State.Alive then return end
            local newVal = not (Util.getPath(path) == true)
            Util.commitConfig(path, newVal)
            if State.PlaySound then pcall(State.PlaySound, "toggle") end
            if State.Notify then
                pcall(State.Notify, Locale.t(labelKey), Locale.t(newVal and "status.on" or "status.off"), newVal and "success" or "danger", 1.4)
            end
            setVisual()
        end)
        setVisual()
    end
    return row
end


-- ---------------------------------------------------------------------------
-- Pages, settings extras, search
-- ---------------------------------------------------------------------------
local PAGE_DEFS = {
    {
        id = "visuals",
        sections = {
            { key = "sec.esp", paths = { "ESP.Enabled", "ESP.MaxDistance", "ESP.Police", "ESP.Criminals", "ESP.Peaceful", "ESP.Box", "ESP.Fill", "ESP.Health", "ESP.Names", "ESP.Distance", "ESP.Role", "ESP.Glow", "ESP.Tracer", "ESP.BulletTrace" } },
            { key = "sec.cash", paths = { "ESP.Cash", "ESP.Resources", "ESP.ResourceColor" } },
            { key = "sec.colors", paths = { "ESP.Color", "ESP.PoliceColor", "ESP.CriminalColor" } },
            { key = "sec.skin", paths = { "ESP.TungSkin" } },
            { key = "sec.sky", paths = { "Sky.Enabled" } },
            { key = "sec.lighting", paths = { "FullBright.Enabled" } },
            { key = "sec.fog", paths = { "Fog.Enabled", "Fog.Preset", "Fog.Color", "Fog.Density" } },
            { key = "sec.chams", paths = { "ESP.WireframeChams", "ESP.WeaponChamsRGB", "ESP.WeaponChamsRGBSpeed", "ESP.WeaponChamsColor" } },
        },
    },
    {
        id = "aim",
        sections = {
            { key = "sec.aim", paths = { "Aim.Enabled", "Aim.Silent", "Aim.VisibleCheck", "Aim.Part", "Aim.Priority", "Aim.Prediction", "Aim.PredictionTime", "Aim.NoKnockout", "Aim.HighlightTarget", "Aim.Fov", "Aim.Smoothness", "Aim.MaxDistance", "Aim.TargetColor" } },
            { key = "sec.targets", paths = { "Aim.Police", "Aim.Criminals", "Aim.Peaceful" } },
            { key = "sec.hud", paths = { "Aim.ShowFov", "Aim.ShowMeters", "Aim.Crosshair", "Aim.CrosshairStyle", "Aim.CrosshairColor" } },
            { key = "sec.camera", paths = { "Camera.FovEnabled", "Camera.FovValue", "Camera.Freecam", "Camera.FreecamKey", "Camera.FreecamSpeed", "Camera.Aspect43" } },
            { key = "sec.hit", paths = { "Hit.Sound", "Hit.Effect" } },
        },
    },
    {
        id = "rage",
        sections = {
            { key = "sec.combat", paths = { "Rage.Spin", "Rage.SpinSpeed", "Rage.AntiAim", "Rage.NoSpread", "Rage.NoRecoil" } },
            { key = "sec.firing", paths = { "Rage.AutoFire", "Rage.AutoFireKey", "Rage.AutoFireDelay", "Rage.RapidFire", "Rage.RapidFireDelay", "Rage.Trigger", "Rage.TriggerDelay", "Rage.TriggerRadius" } },
            { key = "sec.utility", paths = { "Rage.AutoArrest", "Rage.AutoArrestRadius", "Rage.AutoLoot", "Rage.AutoLootRadius" } },
            { key = "sec.move", paths = { "Rage.Speed", "Rage.SpeedValue", "Rage.CarFly", "Rage.CarFlySpeed", "Rage.CarFlyKey" } },
        },
    },
    {
        id = "settings",
        sections = {
            { key = "sec.interface", paths = { "Language", "Theme", "ToggleKey", "Indicator", "Notifications", "Sounds" } },
            { key = "sec.alerts", paths = { "Alerts.Police", "Alerts.Criminals", "Alerts.Distance" } },
        },
    },
}
UIRefs.PageDefs = PAGE_DEFS

-- ---------------------------------------------------------------------------
-- Settings extras (classic flat rows: configs + session unload)
-- ---------------------------------------------------------------------------

return PAGE_DEFS
end)();

-- ============================================================================
-- MODULE: ui/26_pages.lua
-- Страницы вкладок, настройки конфигов и выгрузки, поиск по функциям.
-- ============================================================================
(function()
function UIRefs.buildSettingsExtras(scroller, baseOrder)
    local th = UIRefs.theme()
    local order = baseOrder
    local function nextOrder()
        order += 1
        return order
    end

    local function flatRow(name, height)
        local row = new("Frame", {
            Name = name, BackgroundColor3 = th.Element, BackgroundTransparency = th.ElementAlpha,
            BorderSizePixel = 0, LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, height), Parent = scroller,
        }, {
            corner(8),
            new("UIStroke", {
                Color = th.Stroke, Thickness = 1, Transparency = 0.5,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }),
        })
        UIRefs.themeBind(row, "BackgroundColor3", "Element")
        UIRefs.themeBind(row, "BackgroundTransparency", nil, "ElementAlpha")
        UIRefs.themeBind(row:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
        return row
    end

    local function flatButton(parent, key, props, colorKey)
        local bth = UIRefs.theme()
        local base = {
            BackgroundColor3 = bth.Element, BorderSizePixel = 0, AutoButtonColor = false,
            Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = bth[colorKey or "Text"] or bth.Text,
            Text = Locale.t(key), Parent = parent,
        }
        for k, v in pairs(props or {}) do base[k] = v end
        local btn = new("TextButton", base, {
            corner(8),
            new("UIStroke", {
                Color = bth.Stroke, Thickness = 1, Transparency = 0.5,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }),
        })
        local stroke = btn:FindFirstChildOfClass("UIStroke")
        local function refresh()
            if not btn.Parent then return end
            local t = UIRefs.theme()
            btn.BackgroundColor3 = t.Element
            btn.TextColor3 = t[colorKey or "Text"] or t.Text
            if stroke then stroke.Color = t.Stroke end
        end
        UIRefs.addLocaleCallback(function()
            if btn.Parent then btn.Text = Locale.t(key) end
        end, btn)
        UIRefs.addThemeCallback(refresh, btn)
        btn.MouseEnter:Connect(function()
            if btn.Parent then btn.BackgroundColor3 = UIRefs.theme().Element:Lerp(Color3.new(1, 1, 1), 0.06) end
        end)
        btn.MouseLeave:Connect(function()
            if btn.Parent then btn.BackgroundColor3 = UIRefs.theme().Element end
        end)
        refresh()
        return btn
    end

    -- Config name row (40px, classic label + textbox)
    local nameRow = flatRow("ConfigNameRow", 40)
    local nameLabel = new("TextLabel", {
        Name = "Label", BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(1, -180, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 14,
        TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Left,
        Text = Locale.t("label.configname"), Parent = nameRow,
    })
    UIRefs.themeBind(nameLabel, "TextColor3", "Text")
    UIRefs.addLocaleCallback(function()
        if nameLabel.Parent then nameLabel.Text = Locale.t("label.configname") end
    end, nameRow)

    local nameBox = new("TextBox", {
        Name = "ConfigName", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(160, 26), BackgroundColor3 = th.Background, BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = th.Text, PlaceholderColor3 = th.SubText,
        PlaceholderText = Locale.t("label.configname"), Text = "", ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = nameRow,
    }, {
        corner(6),
        new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.5 }),
        new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
    })
    UIRefs.themeBind(nameBox, "BackgroundColor3", "Background")
    UIRefs.themeBind(nameBox, "TextColor3", "Text")
    UIRefs.themeBind(nameBox, "PlaceholderColor3", "SubText")
    UIRefs.themeBind(nameBox:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
    UIRefs.addLocaleCallback(function()
        if nameBox.Parent then nameBox.PlaceholderText = Locale.t("label.configname") end
    end, nameBox)
    nameBox.Focused:Connect(function() State.FocusCount = (State.FocusCount or 0) + 1 end)
    nameBox.FocusLost:Connect(function() State.FocusCount = math.max((State.FocusCount or 0) - 1, 0) end)
    UIRefs.ConfigNameBox = nameBox

    -- Config action buttons row
    local btnRow = new("Frame", {
        Name = "ConfigButtons", BackgroundTransparency = 1, BorderSizePixel = 0,
        LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 40), Parent = scroller,
    }, {
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder, Parent = nil,
        }),
    })
    local btnCreate = flatButton(btnRow, "btn.create", {
        LayoutOrder = 1, Size = UDim2.new(0.25, -6, 1, 0),
    }, "Text")
    local btnSave = flatButton(btnRow, "btn.save", {
        LayoutOrder = 2, Size = UDim2.new(0.25, -6, 1, 0),
    }, "Text")
    local btnLoad = flatButton(btnRow, "btn.load", {
        LayoutOrder = 3, Size = UDim2.new(0.25, -6, 1, 0),
    }, "Text")
    local btnDelete = flatButton(btnRow, "btn.delete", {
        LayoutOrder = 4, Size = UDim2.new(0.25, -6, 1, 0),
    }, "Danger")

    -- Feedback + autosave notes (compact transparent block)
    local infoRow = new("Frame", {
        Name = "ConfigInfo", BackgroundTransparency = 1, BorderSizePixel = 0,
        LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 34), Parent = scroller,
    })
    local feedback = new("TextLabel", {
        Name = "Feedback", BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 0),
        Size = UDim2.new(1, -8, 0, 16), Font = Enum.Font.GothamMedium, TextSize = 11.5,
        TextColor3 = th.SubText, TextXAlignment = Enum.TextXAlignment.Left, Text = "", Parent = infoRow,
    })
    local autosave = new("TextLabel", {
        Name = "AutoSave", BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 18),
        Size = UDim2.new(1, -8, 0, 14), Font = Enum.Font.GothamMedium, TextSize = 10.5,
        TextColor3 = th.SubText, TextXAlignment = Enum.TextXAlignment.Left,
        Text = Locale.t("config.autosave"), Parent = infoRow,
    })
    UIRefs.themeBind(autosave, "TextColor3", "SubText")
    UIRefs.addLocaleCallback(function()
        if autosave.Parent then autosave.Text = Locale.t("config.autosave") end
    end, autosave)

    local feedbackIsError = false
    local function setFeedback(msgKey, name, isError)
        feedbackIsError = isError and true or false
        feedback.Text = Locale.t(msgKey) .. (name and ("  •  " .. tostring(name)) or "")
        feedback.TextColor3 = feedbackIsError and UIRefs.theme().Danger or UIRefs.theme().Success
    end
    local function currentName()
        return (tostring(nameBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
    end
    local function notify(kind, msgKey, name, isError)
        setFeedback(msgKey, name, isError)
        if State.PlaySound then State.PlaySound("config") end
        if State.Notify then
            State.Notify(Locale.t("toast.config"), Locale.t(msgKey) .. (name and ("  •  " .. name) or ""), isError and "danger" or "success", 2.2)
        end
    end
    btnCreate.MouseButton1Click:Connect(function()
        local name = currentName()
        if name == "" then notify("danger", "config.failed", nil, true); return end
        if not Util.storageReady() then notify("danger", "config.nofs", nil, true); return end
        if Util.configFileExists(Util.configPathFor(name)) then notify("danger", "config.exists", name, true); return end
        local ok, err = Util.configWriteNamed(name)
        if ok then notify("success", "config.created", name, false) else notify("danger", (err or "failed") == "nofs" and "config.nofs" or "config.failed", name, true) end
    end)
    btnSave.MouseButton1Click:Connect(function()
        local name = currentName()
        if name == "" then notify("danger", "config.failed", nil, true); return end
        local ok, err = Util.configWriteNamed(name)
        if ok then notify("success", "config.saved", name, false) else notify("danger", (err or "failed") == "nofs" and "config.nofs" or "config.failed", name, true) end
    end)
    btnLoad.MouseButton1Click:Connect(function()
        local name = currentName()
        if name == "" then notify("danger", "config.failed", nil, true); return end
        local res, err = Util.configReadNamed(name)
        if res then
            if State.Hooks and State.Hooks.sync then pcall(State.Hooks.sync) end
            notify("success", "config.loaded", name, false)
        else
            local key = err == "nofs" and "config.nofs" or err == "invalid" and "config.invalid" or err == "missing" and "config.missing" or "config.failed"
            notify("danger", key, name, true)
        end
    end)
    btnDelete.MouseButton1Click:Connect(function()
        local name = currentName()
        if name == "" then notify("danger", "config.failed", nil, true); return end
        local ok, err = Util.configDeleteNamed(name)
        if ok then notify("success", "config.deleted", name, false)
        else notify("danger", err == "nofs" and "config.nofs" or err == "missing" and "config.missing" or "config.failed", name, true) end
    end)
    UIRefs.addThemeCallback(function()
        if not feedback.Parent then return end
        feedback.TextColor3 = feedbackIsError and UIRefs.theme().Danger or UIRefs.theme().Success
    end, feedback)

    -- Session unload row (two-step confirm)
    local armed = false
    local unloadBtn = new("TextButton", {
        Name = "Unload", BackgroundColor3 = th.Element, BackgroundTransparency = th.ElementAlpha,
        BorderSizePixel = 0, AutoButtonColor = false, LayoutOrder = nextOrder(),
        Size = UDim2.new(1, 0, 0, 40), Font = Enum.Font.GothamBold, TextSize = 13,
        TextColor3 = th.Danger, Text = Locale.t("btn.unload"), Parent = scroller,
    }, {
        corner(8),
        new("UIStroke", {
            Color = th.Stroke, Thickness = 1, Transparency = 0.5,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }),
    })
    local unloadStroke = unloadBtn:FindFirstChildOfClass("UIStroke")
    UIRefs.themeBind(unloadBtn, "BackgroundColor3", "Element")
    UIRefs.themeBind(unloadBtn, "BackgroundTransparency", nil, "ElementAlpha")
    UIRefs.themeBind(unloadStroke, "Color", "Stroke")
    local function refreshUnload()
        if not unloadBtn.Parent then return end
        local t = UIRefs.theme()
        unloadBtn.BackgroundColor3 = armed and t.Danger or t.Element
        unloadBtn.BackgroundTransparency = armed and 0 or t.ElementAlpha
        unloadBtn.TextColor3 = armed and Color3.fromRGB(255, 255, 255) or t.Danger
        unloadBtn.Text = armed and Locale.t("btn.confirm") or Locale.t("btn.unload")
    end
    UIRefs.addLocaleCallback(refreshUnload, unloadBtn)
    UIRefs.addThemeCallback(refreshUnload, unloadBtn)
    unloadBtn.MouseEnter:Connect(function()
        if not armed and unloadBtn.Parent then
            unloadBtn.BackgroundColor3 = UIRefs.theme().Element:Lerp(Color3.new(1, 1, 1), 0.06)
        end
    end)
    unloadBtn.MouseLeave:Connect(function()
        if not armed and unloadBtn.Parent then
            unloadBtn.BackgroundColor3 = UIRefs.theme().Element
        end
    end)
    unloadBtn.MouseButton1Click:Connect(function()
        if armed then
            armed = false
            if State.Unload then State.Unload() end
            return
        end
        armed = true
        refreshUnload()
        if State.PlaySound then State.PlaySound("click") end
        task.delay(2.6, function()
            if armed then
                armed = false
                refreshUnload()
            end
        end)
    end)
end

function UIRefs.buildPages()
    for _, def in ipairs(PAGE_DEFS) do
        local scroller = UIRefs.Pages[def.id]
        if scroller then
            local order = 0
            for _, sec in ipairs(def.sections) do
                for _, path in ipairs(sec.paths) do
                    local field = SCHEMA_BY_PATH[path]
                    if field then
                        order += 1
                        UIRefs.FieldPage[path] = def.id
                        UIRefs.buildControl(scroller, field, order, nil, true)
                    end
                end
            end
            if def.id == "settings" then
                UIRefs.buildSettingsExtras(scroller, order)
            end
        end
    end
end

function UIRefs.buildSearchUI()
    local searchPage = UIRefs.SearchPage
    local searchBox = UIRefs.SearchBox
    local searchHolder = UIRefs.SearchHolder
    if not searchPage or not searchBox or not searchHolder then return end

    local function clearSearch()
        for _, child in ipairs(searchPage:GetChildren()) do
            if not child:IsA("UIPadding") and not child:IsA("UIListLayout") then
                child:Destroy()
            end
        end
        UIRefs.SearchRows = {}
    end
    UIRefs.clearSearchResults = clearSearch

    local function restoreActivePage()
        UIRefs.SearchActive = false
        searchHolder.Visible = false
        searchHolder.GroupTransparency = 1
        searchHolder.Position = UDim2.fromOffset(0, 14)
        clearSearch()
        if UIRefs.SearchTitle then UIRefs.SearchTitle.Text = Locale.t("search.title") end
        UIRefs.SelectToken = (UIRefs.SelectToken or 0) + 1
        local holder = UIRefs.PageHolders and UIRefs.PageHolders[UIRefs.ActiveTab]
        if holder then
            holder.Visible = true
            holder.Position = UDim2.fromOffset(0, 0)
            holder.GroupTransparency = 0
        end
        local page = UIRefs.Pages and UIRefs.Pages[UIRefs.ActiveTab]
        if page then page.CanvasPosition = Vector2.zero end
        UIRefs.refreshChrome()
    end

    local function rebuild(query)
        if UIRefs.SuppressSearchRebuild then return end
        local q = Util.lowerText(tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", ""))
        if q == "" then
            if UIRefs.SearchActive then restoreActivePage() end
            return
        end
        UIRefs.SelectToken = (UIRefs.SelectToken or 0) + 1
        UIRefs.SearchActive = true
        for _, holder in pairs(UIRefs.PageHolders or {}) do
            holder.Visible = false
            holder.GroupTransparency = 1
            holder.Position = UDim2.fromOffset(0, 14)
        end
        if UIRefs.closePalette then pcall(UIRefs.closePalette) end
        clearSearch()
        searchHolder.Visible = true
        searchHolder.Position = UDim2.fromOffset(0, 0)
        searchHolder.GroupTransparency = 0
        searchPage.CanvasPosition = Vector2.zero
        local idx = 0
        for _, field in ipairs(CONFIG_SCHEMA) do
            if not field.hidden then
                local labelKey = FIELD_LABELS[field.path] or ""
                local pageId = UIRefs.FieldPage[field.path] or "settings"
                local tabKey = "tab." .. pageId
                local hay = Util.lowerText(table.concat({ field.path, labelKey, Locale.t(labelKey), tabKey, Locale.t(tabKey) }, " "))
                if hay:find(q, 1, true) then
                idx += 1
                    table.insert(UIRefs.SearchRows, field.path)
                    UIRefs.buildControl(searchPage, field, idx, tabKey, true)
                end
            end
        end
        if UIRefs.SearchTitle then
            UIRefs.SearchTitle.Text = Locale.t("search.title") .. (idx > 0 and ("  ·  " .. idx) or "")
        end
        if idx == 0 then
            local empty = new("TextLabel", {
                Name = "NoResults", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 64), LayoutOrder = 1,
                Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = UIRefs.theme().SubText,
                Text = Locale.t("search.none"), Parent = searchPage,
            })
            UIRefs.themeBind(empty, "TextColor3", "SubText")
            UIRefs.addLocaleCallback(function()
                if empty.Parent then empty.Text = Locale.t("search.none") end
            end, empty)
        end
        UIRefs.refreshChrome()
    end

    UIRefs.refreshSearch = function()
        if UIRefs.SearchActive then rebuild(searchBox.Text) end
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        rebuild(searchBox.Text)
    end)
end


end)();

-- ============================================================================
-- MODULE: app/27_input.lua
-- Глобальный ввод: захват клавиш, перетаскивание окна, слайдеры, пружина окна.
-- ============================================================================
local stepWindowSpring, onGlobalInputBegan, onGlobalInputChanged, onGlobalInputEnded = (function()
-- ============================================================================
-- KEYBINDS / DRAG / SLIDER INPUT / BOOTSTRAP / CLEANUP
-- ============================================================================
function UIRefs.cancelKeyCapture()
    local cap = State.CaptureKey
    State.CaptureKey = nil
    if cap and cap.Path then
        local apply = UIRefs.UIApply[cap.Path]
        if apply then pcall(apply) end
    end
end

function UIRefs.beginKeyCapture(path, button)
    if not State.Alive then return end
    State.CaptureKey = { Path = path, Button = button }
    local apply = UIRefs.UIApply[path]
    if apply then pcall(apply) end
    if State.PlaySound then pcall(State.PlaySound, "click") end
end

local function featureToggleFromKey(path, titleKey)
    if not State.Alive or Util.isTyping() then return end
    local newVal = not (Util.getPath(path) == true)
    Util.commitConfig(path, newVal)
    if path == "Rage.CarFly" and not newVal and State.CarFlyCleanup then pcall(State.CarFlyCleanup) end
    if path == "Camera.Freecam" and not newVal and State.Freecam and State.Freecam.stop then pcall(State.Freecam.stop) end
    if State.PlaySound then pcall(State.PlaySound, "toggle") end
    if State.Notify then pcall(State.Notify, Locale.t(titleKey), Locale.t(newVal and "status.on" or "status.off"), newVal and "success" or "info", 1.6) end
end

local function stepWindowSpring(deltaTime)
    local spring = State.WindowSpring
    local root = State.MenuRoot
    if not spring or not root or not root.Parent then return end

    local dt = math.clamp(tonumber(deltaTime) or (1 / 60), 1 / 240, 1 / 30)
    local stiffness = 205
    local damping = 20.5

    spring.VelX += (spring.TargetX - spring.PosX) * stiffness * dt
    spring.VelY += (spring.TargetY - spring.PosY) * stiffness * dt
    local dragDamping = math.exp(-damping * dt)
    spring.VelX *= dragDamping
    spring.VelY *= dragDamping
    spring.PosX += spring.VelX * dt
    spring.PosY += spring.VelY * dt

    root.Position = UDim2.new(0.5, spring.PosX, 0.5, spring.PosY)
    root.Rotation = math.clamp(-spring.VelX * 0.005 - spring.VelY * 0.0015, -3.5, 3.5)

    local errorX = math.abs(spring.TargetX - spring.PosX)
    local errorY = math.abs(spring.TargetY - spring.PosY)
    if errorX < 0.35 and errorY < 0.35
        and math.abs(spring.VelX) < 2.5 and math.abs(spring.VelY) < 2.5
        and State.WindowDrag == nil then
        root.Position = UDim2.new(0.5, spring.TargetX, 0.5, spring.TargetY)
        root.Rotation = 0
        State.WindowSpring = nil
    end
end

local function onGlobalInputBegan(input, processed)
    if not State.Alive then return end
    -- Key capture mode for keybind buttons.
    if State.CaptureKey then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Unknown then
                UIRefs.cancelKeyCapture()
            else
                local path = State.CaptureKey.Path
                State.CaptureKey = nil
                Util.commitConfig(path, input.KeyCode)
                local apply = UIRefs.UIApply[path]
                if apply then pcall(apply) end
                if State.PlaySound then pcall(State.PlaySound, "toggle") end
                if UIRefs.refreshChrome then pcall(UIRefs.refreshChrome) end
            end
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            -- Clicking away while waiting for a key must cancel capture mode,
            -- otherwise State.CaptureKey stays set and Util.isTyping() blocks
            -- the FOV ring / aim logic forever.
            UIRefs.cancelKeyCapture()
        end
        return
    end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if Util.isTyping() then return end
        if input.KeyCode == Config.ToggleKey then
            UIRefs.toggleMenu()
        elseif input.KeyCode == Config.Rage.CarFlyKey then
            featureToggleFromKey("Rage.CarFly", "label.carfly")
        elseif input.KeyCode == Config.Rage.AutoFireKey then
            featureToggleFromKey("Rage.AutoFire", "label.autofire")
        elseif Config.Camera and input.KeyCode == Config.Camera.FreecamKey then
            featureToggleFromKey("Camera.Freecam", "label.freecam")
        end
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if not State.MenuOpen and State.WindowDrag == nil and (input.UserInputType == Enum.UserInputType.Touch or not processed) then
            local now = os.clock()
            State.MouseDown = true
            State.LastFireStamp = now
            if Config.Aim.Silent and State.SilentPartValid then
                State.RedirectUntil = math.max(State.RedirectUntil or 0, now + 0.15)
            end
            if Config.ESP.BulletTrace then pcall(Combat.scheduleBulletTraceFallback, now) end
        end
    end
end

local function onGlobalInputChanged(input)
    if not State.Alive then return end
    if State.Freecam and State.Freecam.Active and not State.MenuOpen and not Util.isTyping()
        and input.UserInputType == Enum.UserInputType.MouseMovement then
        local d = input.Delta
        local look = State.Freecam.Look
        State.Freecam.Look = Vector2.new(look.X + d.X, look.Y + d.Y)
    end
    local drag = State.WindowDrag
    if drag then
        local pointer = nil
        if drag.InputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement then
            local okPointer, mousePosition = pcall(function() return UserInputService:GetMouseLocation() end)
            pointer = (okPointer and mousePosition) or input.Position
        elseif drag.InputType == Enum.UserInputType.Touch
            and input.UserInputType == Enum.UserInputType.Touch
            and input == drag.InputObject then
            pointer = input.Position
        end
        if pointer then
            local dx = pointer.X - drag.StartX
            local dy = pointer.Y - drag.StartY
            if not drag.Moved and (math.abs(dx) > 4 or math.abs(dy) > 4) then
                drag.Moved = true
            end
            if drag.Moved and drag.Spring then
                local root = State.MenuRoot
                if root then
                    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                    local halfW, halfH = root.AbsoluteSize.X * 0.5, root.AbsoluteSize.Y * 0.5
                    local wantedX, wantedY = drag.OffX + dx, drag.OffY + dy
                    local minX, maxX = halfW + 10 - vp.X * 0.5, vp.X - halfW - 10 - vp.X * 0.5
                    local minY, maxY = halfH + 10 - vp.Y * 0.5, vp.Y - halfH - 10 - vp.Y * 0.5
                    if minX <= maxX then wantedX = math.clamp(wantedX, minX, maxX) end
                    if minY <= maxY then wantedY = math.clamp(wantedY, minY, maxY) end
                    drag.Spring.TargetX = wantedX
                    drag.Spring.TargetY = wantedY
                end
            end
        end
        return
    end
    if State.ColorDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        pcall(State.ColorDrag.Fn, input.Position)
        return
    end
    local slider = State.SliderDrag
    if slider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        if slider.Track and slider.Track.Parent then
            slider.Update(input.Position.X)
            return
        end
        State.SliderDrag = nil
    end
end

local function onGlobalInputEnded(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        State.MouseDown = false
        local drag = State.WindowDrag
        local matchingDragEnd = drag and (
            (drag.InputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)
            or (drag.InputType == Enum.UserInputType.Touch and input == drag.InputObject)
        )
        if matchingDragEnd then
            State.WindowDrag = nil
            if not drag.Moved then
                State.WindowSpring = nil
                if drag.Click and State.Alive then pcall(drag.Click) end
            end
        end
        if State.SliderDrag then
            State.SliderDrag = nil
            if State.PlaySound then pcall(State.PlaySound, "click") end
        end
        State.ColorDrag = nil
    end
end


return stepWindowSpring, onGlobalInputBegan, onGlobalInputChanged, onGlobalInputEnded
end)();

-- ============================================================================
-- MODULE: app/28_unload.lua
-- Полная выгрузка скрипта (State.Unload).
-- ============================================================================
(function()
function State.Unload()
    if not State.Alive then return end
    State.Alive = false
    State.MenuOpen = false
    State.MenuIsland = false
    State.MenuCollapsed = false
    State.MenuAnimToken = (State.MenuAnimToken or 0) + 1
    State.CaptureKey, State.SliderDrag, State.WindowDrag, State.WindowSpring, State.ColorDrag = nil, nil, nil, nil, nil
    if UIRefs.closePalette then pcall(UIRefs.closePalette) end
    for _, name in ipairs(State.RenderSteps) do
        pcall(function() RunService:UnbindFromRenderStep(name) end)
    end
    table.clear(State.RenderSteps)
    for _, conn in ipairs(State.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(State.Connections)
    if State.Hooks then pcall(State.Hooks.uninstall) end
    if Combat.restoreNoRecoilHook then pcall(Combat.restoreNoRecoilHook) end
    if State.SilentRestore then pcall(State.SilentRestore) end
    -- Restore movement state before destroying visuals.
    pcall(function() Combat.stepSpeed() end)
    pcall(function() Combat.stepSpin(0) end)
    if State.Freecam then pcall(State.Freecam.stop) end
    if State.CameraFov then pcall(State.CameraFov.clear) end
    if State.Aspect43 then pcall(State.Aspect43.clear) end
    if State.Skin then pcall(State.Skin.clear) end
    if State.CustomSky then pcall(State.CustomSky.clear) end
    if State.CustomFog then pcall(State.CustomFog.clear) end
    if State.FullBright then pcall(State.FullBright.clear) end
    if State.WeaponChams then pcall(State.WeaponChams.clear) end
    if Combat.clearBulletTraceTracker then pcall(Combat.clearBulletTraceTracker) end
    if State.HitFeedback then pcall(State.HitFeedback.clear) end
    if State.CashESP then pcall(State.CashESP.stop) end
    pcall(State.CarFlyCleanup)
    if State.Highlight then
        pcall(function()
            State.Highlight.Adornee = nil
            State.Highlight:Destroy()
        end)
        State.Highlight = nil
    end
    for player, e in pairs(State.Players) do
        pcall(function() if e.Gui then e.Gui:Destroy() end end)
        pcall(function() if e.Glow then e.Glow:Destroy() end end)
        pcall(function() if e.Tracer then e.Tracer:Destroy() end end)
        State.Players[player] = nil
    end
    table.clear(State.PlayerList)
    State.Target, State.TargetPart, State.TargetPos, State.TargetDist, State.TargetScreenDist, State.TargetSeated = nil, nil, nil, nil, nil, nil
    State.TargetVehicle, State.TargetScreen, State.TargetValidAt = nil, nil, 0
    State.SilentPart, State.SilentPos, State.SilentPartValid = nil, nil, false
    State.SilentHoldPart, State.SilentHoldPos, State.SilentHoldUntil = nil, nil, 0
    State.RedirectUntil, State.LastFireStamp, State.MouseDown = 0, 0, false
    State.AutoFireRedirect = false
    if State.VehicleSeats then table.clear(State.VehicleSeats) end
    if State.VehicleExcludes then table.clear(State.VehicleExcludes) end
    if State.VehicleSet then table.clear(State.VehicleSet) end
    State.VehicleScanStack = nil
    if State.TrackedToolConn then pcall(function() State.TrackedToolConn:Disconnect() end) end
    State.TrackedTool, State.TrackedToolConn = nil, nil
    State.NoRecoilLastCF, State.NoRecoilYawSens, State.NoRecoilPitchSens = nil, nil, nil
    for _, kind in ipairs(MARKER_KINDS) do
        local bucket = (State.Markers and State.Markers[kind]) or Markers[kind]
        for inst, entry in pairs(bucket) do
            pcall(function() if entry.Gui then entry.Gui:Destroy() end end)
            bucket[inst] = nil
        end
    end
    if State.MarkerScan then State.MarkerScan.Active = false; State.MarkerScan.List = nil; State.MarkerScan.Stack = nil end
    table.clear(State.MarkerAdded or {})
    table.clear(State.MarkerAddedList or {})
    for kind, sound in pairs(State.SoundCache or {}) do
        pcall(function() if sound then sound:Destroy() end end)
        State.SoundCache[kind] = nil
    end
    if State.MenuBlur then
        pcall(function() State.MenuBlur:Destroy() end)
        State.MenuBlur = nil
    end
    if State.Overlay then pcall(function() State.Overlay:Destroy() end); State.Overlay = nil end
    if State.MenuGui then pcall(function() State.MenuGui:Destroy() end); State.MenuGui = nil end
    State.MenuRoot, State.MenuSidebar, State.MenuBody = nil, nil, nil
    UIRefs.MenuBody, UIRefs.MenuSidebar, UIRefs.MenuRoot = nil, nil, nil
    UIRefs.Island, UIRefs.CollapsedView, UIRefs.Indicator = nil, nil, nil
    if State.ToastGui then pcall(function() State.ToastGui:Destroy() end); State.ToastGui = nil end
end


end)();

-- ============================================================================
-- MODULE: app/29_runtime.lua
-- Привязка RenderStep/Heartbeat циклов и анимация нажатия кнопок.
-- ============================================================================
local bindAllRuntime, bindMenuClickFeedback = (function()
local function bindAllRuntime()
    bindRender("RWEESNE_Freecam", Enum.RenderPriority.Camera.Value + 1, function(dt)
        if State.Alive then pcall(State.Freecam.step, dt) end
    end)
    bindRender("RWEESNE_Visuals", Enum.RenderPriority.Camera.Value + 2, function()
        if not State.Alive then return end
        pcall(State.Aspect43.update)
        pcall(State.CameraFov.update)
        pcall(Entities.updatePlayers)
        local cam = workspace.CurrentCamera
        if cam then
            local root = Util.getLocalRoot()
            pcall(Entities.renderEsp, cam, root and root.Position or Vector3.zero)
            pcall(Markers.update)
        end
    end)
    bindRender("RWEESNE_Aim", Enum.RenderPriority.Camera.Value + 3, function(dt)
        if State.Alive then pcall(Aim.update, dt) end
    end)
    bindRender("RWEESNE_Aimlock", Enum.RenderPriority.Last.Value - 2, function(dt)
        if State.Alive then pcall(Combat.stepAimlock, dt) end
    end)
    bindRender("RWEESNE_CarFly", Enum.RenderPriority.Camera.Value - 1, function(dt)
        if State.Alive then pcall(CarFly.step, dt) end
    end)
    bindRender("RWEESNE_Spin", Enum.RenderPriority.Last.Value - 1, function(dt)
        if State.Alive then pcall(Combat.stepSpin, dt) end
    end)
    bindRender("RWEESNE_NoRecoil", Enum.RenderPriority.Last.Value, function()
        if State.Alive then pcall(Combat.stepNoRecoil) end
    end)
    connect(RunService.Heartbeat, function()
        if not State.Alive then return end
        pcall(Combat.heartbeat)
        pcall(Combat.updateBulletTraceTracker)
        pcall(CashESP.update)
        pcall(Interactions.step)
        pcall(Util.stepAlerts)
        pcall(Combat.stepSpeed)
        pcall(State.Skin.update)
        pcall(State.WeaponChams.update)
        pcall(State.HitFeedback.step)
        local now = os.clock()
        if State.AutoSaveAt > 0 and now >= State.AutoSaveAt then
            State.AutoSaveAt = 0
            pcall(Util.configAutoSave)
        end
    end)
    connect(UserInputService.InputBegan, onGlobalInputBegan)
    connect(UserInputService.InputChanged, onGlobalInputChanged)
    connect(UserInputService.InputEnded, onGlobalInputEnded)
    connect(UserInputService.WindowFocusReleased, function()
        State.MouseDown = false
        State.WindowDrag, State.WindowSpring, State.SliderDrag, State.ColorDrag = nil, nil, nil, nil
        local root = State.MenuRoot
        if root and root.Parent then root.Rotation = 0 end
    end)
    connect(RunService.RenderStepped, stepWindowSpring)
end

local function bindMenuClickFeedback(root)
    if not root then return end
    State.ClickFeedbackBound = State.ClickFeedbackBound or setmetatable({}, { __mode = "k" })

    local function bindButton(button)
        if not button or not (button:IsA("TextButton") or button:IsA("ImageButton")) then return end
        if State.ClickFeedbackBound[button] then return end
        State.ClickFeedbackBound[button] = true

        local scale = Instance.new("UIScale")
        scale.Name = "RWEESNE_ClickScale"
        scale.Scale = 1
        scale.Parent = button

        local pressed = false
        local hover = false
        local function animate(target, duration, style, direction)
            if not scale.Parent then return end
            tween(scale, TweenInfo.new(duration, style or Enum.EasingStyle.Back, direction or Enum.EasingDirection.Out), {
                Scale = target,
            })
        end

        connect(button.MouseButton1Down, function()
            pressed = true
            animate(0.94, 0.075, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        end)
        connect(button.MouseButton1Up, function()
            pressed = false
            animate(hover and 1.025 or 1.0, 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end)
        connect(button.MouseEnter, function()
            hover = true
            if not pressed then animate(1.015, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end
        end)
        connect(button.MouseLeave, function()
            hover = false
            if pressed then pressed = false end
            animate(1.0, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end)
    end

    for _, descendant in ipairs(root:GetDescendants()) do bindButton(descendant) end
    connect(root.DescendantAdded, function(descendant)
        task.defer(function()
            if State.Alive and descendant.Parent then bindButton(descendant) end
        end)
    end)
end


return bindAllRuntime, bindMenuClickFeedback
end)();

-- ============================================================================
-- MODULE: app/30_bootstrap.lua
-- Инициализация интерфейса и запуск скрипта.
-- ============================================================================
(function()
print("RWEESNE_AGENT_STARTED")
local function initScript()
    UIRefs.buildMenu()
    UIRefs.buildPages()
    UIRefs.buildSearchUI()
    bindMenuClickFeedback(State.MenuRoot)
    UIRefs.applyTheme(Config.Theme, false)
    UIRefs.applyLanguage(Config.Language)
    UIRefs.selectTab("visuals", true, true)
    -- Load auto-saved settings (after the interface exists so controls refresh).
    local loaded = 0
    if Util.storageReady() then
        local ok, count = pcall(Util.configAutoLoad)
        if ok and type(count) == "number" then loaded = count end
    end
    UIRefs.applyTheme(Config.Theme, false)
    UIRefs.applyLanguage(Config.Language)
    UIRefs.selectTab("visuals", true, true)
    UIRefs.refreshChrome()
    pcall(Hooks.sync)
    pcall(State.CustomSky.apply)
    pcall(State.CustomFog.apply)
    pcall(State.FullBright.apply)
    pcall(Entities.startSafeZones)
    bindAllRuntime()
    -- Old behaviour: the menu opens automatically on injection.
    task.defer(function()
        if not State.Alive then return end
        UIRefs.toggleMenu(true, true, nil, true)
    end)
    task.delay(0.4, function()
        if State.Alive and Config.Notifications then
            State.Notify(Locale.t("menu.brand"), Locale.t("label.menukey") .. ": " .. Util.keyName(Config.ToggleKey), "info", 3.5)
        end
    end)
    if loaded > 0 then
        -- Config loaded silently; indicator/menu already reflect the values.
    end
end

local initOk, initErr = pcall(initScript)
if not initOk then
    warn("[RWEESNE v2] init failed: " .. tostring(initErr))
end

end)();

