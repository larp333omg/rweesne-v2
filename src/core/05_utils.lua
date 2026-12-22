-- ============================================================================
-- MODULE: core/05_utils.lua
-- Вспомогательные функции: UI-хелперы, работа с текстом и числами, ключи, списки.
-- ============================================================================
local new, corner, stroke, connect, bindRender, tween, NON_WORD_BYTES = (function()
-- ============================================================================
-- HELPERS
-- ============================================================================
function Util.new(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    for _, child in ipairs(children or {}) do
        child.Parent = inst
    end
    return inst
end
local new = Util.new

function Util.corner(radius)
    return new("UICorner", { CornerRadius = typeof(radius) == "UDim" and radius or UDim.new(0, radius or 8) })
end
function Util.stroke(color, thickness, transparency, mode)
    return new("UIStroke", {
        Color = color or Color3.fromRGB(255, 255, 255), Thickness = thickness or 1,
        Transparency = transparency or 0, ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border,
    })
end
local corner, stroke = Util.corner, Util.stroke

function Util.connect(signal, fn)
    local conn = signal:Connect(function(...)
        if State.Alive then
            return fn(...)
        end
    end)
    table.insert(State.Connections, conn)
    return conn
end
local connect = Util.connect

function Util.bindRender(name, priority, fn)
    RunService:BindToRenderStep(name, priority, fn)
    table.insert(State.RenderSteps, name)
end
local bindRender = Util.bindRender

function Util.tween(inst, info, props, noPlay)
    local t = TweenService:Create(inst, info, props)
    if not noPlay then t:Play() end
    return t
end
local tween = Util.tween

function Util.lighten(c, t)
    return c:Lerp(Color3.new(1, 1, 1), t or 0.25)
end
function Util.darken(c, t)
    return c:Lerp(Color3.new(0, 0, 0), t or 0.25)
end
function Util.hex(c)
    return "#" .. string.upper(c:ToHex())
end
function Util.parseHex(text)
    local s = tostring(text or ""):gsub("[^%x]", "")
    if #s == 3 then
        s = s:sub(1, 1):rep(2) .. s:sub(2, 2):rep(2) .. s:sub(3, 3):rep(2)
    end
    if #s ~= 6 then return nil end
    local r = tonumber(s:sub(1, 2), 16)
    local g = tonumber(s:sub(3, 4), 16)
    local b = tonumber(s:sub(5, 6), 16)
    if r and g and b then
        return Color3.fromRGB(r, g, b)
    end
    return nil
end

function Util.isTyping()
    if State.CaptureKey then return true end
    local ok, box = pcall(function() return UserInputService:GetFocusedTextBox() end)
    if ok then return box ~= nil end
    -- FocusCount is only a fallback: a leaked counter must not permanently
    -- suppress HUD/FOV and aim logic.
    return (State.FocusCount or 0) > 0
end

function Util.getLocalCharacter()
    local char = LocalPlayer.Character
    if char and char.Parent then return char end
    return nil
end
function Util.getLocalRoot()
    local char = Util.getLocalCharacter()
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root end
    return nil
end
function Util.getLocalHumanoid()
    local char = Util.getLocalCharacter()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then return hum end
    return nil
end
function Util.isPlayerObject(inst)
    local cur = inst
    for _ = 1, 5 do
        if not cur or cur == workspace then break end
        if cur:IsA("Model") then
            local plr = Players:GetPlayerFromCharacter(cur)
            if plr then return plr end
        end
        cur = cur.Parent
    end
    return nil
end
function Util.isLocalCharacter(inst)
    local char = LocalPlayer.Character
    if not char or not inst then return false end
    return inst == char or inst:IsDescendantOf(char)
end

-- text / attribute utils -----------------------------------------------------
local NON_WORD_BYTES = string.char(128) .. "-" .. string.char(255)

function Util.compact(text)
    return (Util.lowerText(text):gsub("[^%w" .. NON_WORD_BYTES .. "]", ""))
end
function Util.words(text)
    local s = tostring(text or "")
    s = s:gsub("(%l)(%u)", "%1 %2")
    s = s:gsub("(%a)(%d)", "%1 %2")
    s = Util.lowerText(s):gsub("[^%w" .. NON_WORD_BYTES .. "]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    local list, set = {}, {}
    for w in s:gmatch("%S+") do
        if not set[w] then
            set[w] = true
            table.insert(list, w)
        end
    end
    return list, set, (s:gsub("%s+", ""))
end
function Util.lowerText(text)
    local s = tostring(text or ""):lower()
    -- Luau's string.lower only folds ASCII; fold Cyrillic uppercase bytes too.
    s = s:gsub("\208([\144-\159])", function(b)
        return "\208" .. string.char(string.byte(b) + 32)
    end)
    s = s:gsub("\208([\160-\175])", function(b)
        return "\209" .. string.char(string.byte(b) - 32)
    end)
    s = s:gsub("\208\129", "\209\145")
    return s
end
function Util.lower(text)
    return Util.lowerText(text)
end
function Util.contains(text, word)
    return string.find(Util.lower(text), Util.lower(word), 1, true) ~= nil
end
function Util.containsAny(text, list)
    local s = Util.lower(text)
    for _, w in ipairs(list) do
        if s:find(w, 1, true) then return true end
    end
    return false
end
function Util.hasFlag(value)
    if value == true then return true end
    if type(value) == "number" then return value > 0 end
    if type(value) == "string" then
        local s = Util.lowerText(value)
        return s ~= "" and s ~= "false" and s ~= "0" and s ~= "none" and s ~= "no"
    end
    return false
end
function Util.attrNameMatches(names, key)
    if type(names) ~= "table" then return names == key end
    if names[key] then return true end
    for _, n in ipairs(names) do
        if n == key then return true end
    end
    return false
end
function Util.attrFlag(inst, names)
    if not inst then return false end
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return false end
    for k, v in pairs(attrs) do
        if Util.attrNameMatches(names, Util.compact(k)) and Util.hasFlag(v) then return true end
    end
    return false
end
function Util.attrValue(inst, names)
    if not inst then return nil end
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return nil end
    for k, v in pairs(attrs) do
        if Util.attrNameMatches(names, Util.compact(k)) then return v end
    end
    return nil
end

function Util.parseNumber(value)
    if type(value) == "number" then
        if value > 0 and value == value then return value end
        return nil
    end
    if type(value) ~= "string" then return nil end
    local s = value:gsub(",", ""):gsub("_", "")
    local numStr, suffix = s:match("(%d+%.?%d*)%s*([KkMmBb]?)")
    if not numStr then return nil end
    local num = tonumber(numStr)
    if not num or num <= 0 then return nil end
    if suffix == "K" or suffix == "k" then num = num * 1000
    elseif suffix == "M" or suffix == "m" then num = num * 1000000
    elseif suffix == "B" or suffix == "b" then num = num * 1000000000 end
    return num
end
function Util.formatNumber(num)
    if type(num) ~= "number" then return tostring(num or 0) end
    local rounded = math.floor(num + 0.5)
    if math.abs(num - rounded) > 0.004 then
        return string.format("%.2f", num)
    end
    local s = tostring(rounded)
    local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return (formatted:gsub("^,", ""))
end
function Util.parseMoneyText(text)
    if type(text) ~= "string" or text == "" then return nil end
    local clean = text:gsub("<[^>]*>", " ")
    -- Collapse space / NBSP grouped thousands ("1 250 000" -> "1250000").
    for _ = 1, 4 do
        local collapsed = clean:gsub("(%d)\194\160(%d%d%d)", "%1%2"):gsub("(%d) (%d%d%d)", "%1%2")
        if collapsed == clean then break end
        clean = collapsed
    end
    -- K/M/B only counts as a multiplier when it is not the first letter of a
    -- word: "50 bucks" is 50, not 50 billion.
    local function parseToken(tok)
        if not tok then return nil end
        local digits, suffix, after = tok:match("^([%d][%d,%.]*)%s*([KkMmBb]?)(%a?)$")
        if not digits then return nil end
        if suffix ~= "" and after ~= "" then return Util.parseNumber(digits) end
        return Util.parseNumber(digits .. suffix)
    end
    local function afterDollar(s)
        local i = s:find("$", 1, true)
        while i do
            local tok = s:sub(i + 1):match("^%s*([%d][%d,%.]*%s*[KkMmBb]?%a?)")
            if tok then
                local n = parseToken((tok:gsub("%s+$", "")))
                if n then return n end
            end
            i = s:find("$", i + 1, true)
        end
        return nil
    end
    local n = afterDollar(clean)
    if n then return n end
    local beforeDollar = clean:match("([%d][%d,%.]*%s*[KkMmBb]?%a?)%s*%$")
    if beforeDollar then
        n = parseToken((beforeDollar:gsub("%s+$", "")))
        if n then return n end
    end
    local low = Util.lowerText(clean)
    if low:find("cash", 1, true) or low:find("money", 1, true) or low:find("dollar", 1, true) or low:find("bill", 1, true) or low:find("buck", 1, true)
        or low:find("coin", 1, true) or low:find("cent", 1, true)
        or low:find("налич", 1, true) or low:find("денег", 1, true) or low:find("руб", 1, true) or low:find("монет", 1, true) then
        local from = 1
        while true do
            local a, b, tok = clean:find("([%d][%d,%.]*%s*[KkMmBb]?%a?)", from)
            if not a then break end
            local prev = a > 1 and clean:sub(a - 1, a - 1):lower() or ""
            if prev ~= "x" then
                local num = parseToken((tok:gsub("%s+$", "")))
                if num then return num end
            end
            from = b + 1
        end
    end
    local bare = clean:match("^%s*[xX]?%s*([%d][%d,%.]*%s*[KkMmBb]?%a?)%s*[xX]?%s*$")
    if bare then
        return parseToken((bare:gsub("%s+$", "")))
    end
    return nil
end

function Util.keyName(key)
    if key == nil then return "None" end
    if key == Enum.UserInputType.MouseButton2 then return "Right Mouse" end
    if key == Enum.UserInputType.MouseButton3 then return "Middle Mouse" end
    if typeof(key) == "EnumItem" then
        if key.Name == "MouseButton2" then return "Right Mouse" end
        if key.Name == "MouseButton3" then return "Middle Mouse" end
        return key.Name
    end
    return tostring(key)
end

function Util.makeList(parent, props, children)
    local list = new("UIListLayout", props or {})
    list.SortOrder = Enum.SortOrder.LayoutOrder
    if children then for _, c in ipairs(children) do c.Parent = list end end
    return list
end

function Util.isDescendant(inst, ancestor)
    if not inst or not ancestor then return false end
    return inst == ancestor or inst:IsDescendantOf(ancestor)
end

function Util.soundEnabled()
    return Config.Sounds == true
end


return new, corner, stroke, connect, bindRender, tween, NON_WORD_BYTES
end)();
