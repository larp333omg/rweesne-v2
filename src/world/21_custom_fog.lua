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
