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
