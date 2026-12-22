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
