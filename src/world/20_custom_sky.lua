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
