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
