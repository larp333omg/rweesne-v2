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
