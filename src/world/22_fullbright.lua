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
