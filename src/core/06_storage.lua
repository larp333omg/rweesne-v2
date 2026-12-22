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
