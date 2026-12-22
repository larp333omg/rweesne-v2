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
