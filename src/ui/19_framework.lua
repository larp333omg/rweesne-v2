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
