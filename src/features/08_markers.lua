-- ============================================================================
-- MODULE: features/08_markers.lua
-- Cash & Resource ESP: поиск банкнот и ресурсов, маркеры, таймер респавна банка.
-- ============================================================================
local Markers, MARKER_KINDS, ownedByCharacter = (function()
-- ============================================================================
-- CASH & RESOURCE ESP  (cropped banknote sprite, scanning + markers)
-- ============================================================================
local Markers = { Cash = {}, Resources = {} }
local MarkerClassCache = setmetatable({}, { __mode = "k" })
local MARKER_CACHE_TTL = 45
local MARKER_KINDS = { "Cash", "Resources" }
State.Markers = Markers
State.MarkerScanAt = 0
State.MarkerScan = { Active = false, Stack = nil, List = nil, Index = 0, Total = 0 }
State.MarkerAdded = {}
State.MarkerAddedList = {}
State.MarkerAddedHead = 1
State.MarkerNextFull = 0
State.MarkerNextRender = 0
State.MarkerNextCleanup = 0
State.MarkerMask = nil
State.MarkerWasActive = false
State.MarkerDescStarted = false

local CASH_WORDS = { "cash", "money", "banknote", "dollarbill", "dollar", "moneystack", "cashstack", "moneypile", "cashpile", "loosecash", "loosemoney", "droppedcash", "droppedmoney", "moneybag", "cashbag", "lootbag", "duffelbag", "duffel", "bill", "bills", "buck", "bucks", "coin", "coins", "payday", "paycheck", "stack", "налич", "деньг", "денег", "денеж", "доллар", "монет", "банкнот", "купюр", "мешокденег", "рубл" }
local RESOURCE_WORDS = { "jewel", "jewelry", "jewellery", "diamond", "diamonds", "gold", "goldbar", "necklace", "ring", "rings", "watch", "watches", "ruby", "rubies", "emerald", "sapphire", "gem", "gems", "crystal", "crystals", "artifact", "artifacts", "painting", "relic", "treasure", "valuable", "valuables", "silver", "platinum", "ingot", "ingots", "ore", "loot", "crate", "lockbox", "vault", "briefcase", "register", "stash", "package", "parcel", "reward", "supply", "airdrop", "amethyst", "topaz", "opal", "pearl", "quartz", "uranium", "plutonium", "titanium", "copper", "cobalt", "obsidian", "bullion", "nugget", "mineral", "resource", "token", "алмаз", "бриллиант", "золот", "слит", "ожерель", "кольц", "часы", "часов", "рубин", "изумруд", "сапфир", "кристалл", "артефакт", "картин", "реликви", "сокровищ", "ценност", "серебр", "платин", "руда", "лут", "сундук", "сейф", "чемодан", "посылк", "наград", "припас", "аметист", "топаз", "опал", "жемчуг", "кварц", "уран", "титан", "медь", "кобальт", "обсидиан", "минерал", "самородок", "самоцвет" }
local PICKUP_EXCLUDE = { "cashier", "cashregister", "cashmachine", "cashback", "moneytree", "billboard", "billiard", "machine", "store", "shop", "button", "frame", "icon", "sound", "particle", "effect", "spawn", "safezone", "hitbox", "objective", "teleport", "door", "prompt", "detector", "ui", "gui", "hud", "display", "sign", "label", "кассир", "касса", "банкомат", "магазин", "вывеска", "витрина", "терминал", "кнопка", "табличк" }
local AMOUNT_KEYS = { "amount", "value", "count", "price", "reward", "cash", "money", "worth", "stack", "total", "quantity", "qty", "val", "sum", "score" }
local CASH_TAGS = { "cash", "money", "cashdrop", "moneydrop", "droppedcash", "droppedmoney", "lootbag", "moneybag" }
local CASH_PRIORITY_WORDS = { "cash", "money", "banknote", "dollarbill", "dollar", "moneystack", "cashstack", "payday", "paycheck", "loosecash", "loosemoney", "droppedcash", "droppedmoney", "coin", "buck", "lootbag", "duffelbag", "duffel", "cashbag", "moneybag", "bag", "sack", "bill" }
local RESOURCE_TAGS = { "resource", "loot", "valuable", "jewel", "jewelry", "gem", "gold", "diamond", "artifact", "treasure", "collectible", "rare", "legendary", "mythic" }
local RES_ATTR_FLAGS = { resource = true, isresource = true, resourcetype = true, valuable = true, isvaluable = true, valuableitem = true, isvaluableitem = true, collectible = true, iscollectible = true, isgem = true, isgold = true, isdiamond = true, isore = true, ore = true, gem = true, gemtype = true }
local RES_ATTR_RARITY = { rarity = true, tier = true, quality = true }
local RES_ATTR_VALUES = { lootvalue = true, sellvalue = true, resourcevalue = true, resourceamount = true, valuables = true }
local RES_ATTR_COMMON = { [""] = true, ["false"] = true, none = true, ["0"] = true, ["1"] = true, common = true, basic = true, normal = true, standard = true, poor = true }

local function matchPickupWords(text, words)
    local low = Util.lowerText(text)
    if low == "" then return false end
    local packed = " " .. low:gsub("[^%w" .. NON_WORD_BYTES .. "]+", " ") .. " "
    local flat = low:gsub("[^%w" .. NON_WORD_BYTES .. "]", "")
    for _, w in ipairs(words) do
        local lw = Util.lowerText(w)
        local ww = lw:gsub("[^%w" .. NON_WORD_BYTES .. "]", "")
        if #ww >= 3 then
            if packed:find(" " .. lw .. " ", 1, true) then return true end
            if #ww >= 4 and flat:find(ww, 1, true) then return true end
        end
    end
    return false
end

local function pickupExcluded(text)
    return matchPickupWords(text, PICKUP_EXCLUDE)
end

local function tagsMatch(inst, words)
    local ok, tags = pcall(function() return CollectionService:GetTags(inst) end)
    if ok and type(tags) == "table" then
        for _, t in ipairs(tags) do
            if matchPickupWords(t, words) then return true end
        end
    end
    return false
end

local function attrMatch(inst, words)
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if ok and type(attrs) == "table" then
        for key, val in pairs(attrs) do
            if type(val) == "string" or type(val) == "boolean" then
                if matchPickupWords(tostring(key), words) or matchPickupWords(tostring(val), words) then return true end
            elseif type(val) == "number" and matchPickupWords(tostring(key), words) and val > 0 then
                return true
            end
        end
    end
    return false
end

local function resourceAttrMatch(inst)
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return false end
    for key, val in pairs(attrs) do
        local k = Util.compact(key)
        if RES_ATTR_FLAGS[k] then
            if val == true then return true end
            if type(val) == "number" and val > 0 then return true end
            if type(val) == "string" and not RES_ATTR_COMMON[Util.lowerText(val)] then return true end
        elseif RES_ATTR_RARITY[k] then
            if type(val) == "string" and not RES_ATTR_COMMON[Util.lowerText(val)] then return true end
            if type(val) == "number" and val >= 2 then return true end
        elseif RES_ATTR_VALUES[k] then
            local num = nil
            if type(val) == "number" then num = val
            elseif type(val) == "string" then num = Util.parseNumber(val) or Util.parseMoneyText(val) end
            if num and num > 0 then return true end
        end
    end
    return false
end

local function findBasePart(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst end
    if inst:IsA("Model") or inst:IsA("Tool") or inst:IsA("Accoutrement") then
        local pp = inst.PrimaryPart
        if pp and pp:IsA("BasePart") then return pp end
        local ok, p = pcall(function() return inst:FindFirstChildWhichIsA("BasePart", true) end)
        if ok and p then return p end
    end
    local anc = inst.Parent
    for _ = 1, 3 do
        if not anc or anc == workspace then break end
        if anc:IsA("BasePart") then return anc end
        anc = anc.Parent
    end
    return nil
end

local function ownedByCharacter(inst, localChar)
    if not inst then return false end
    if localChar and (inst == localChar or inst:IsDescendantOf(localChar)) then return true end
    if Util.isPlayerObject(inst) then return true end
    local anc = inst.Parent
    for _ = 1, 4 do
        if not anc or anc == workspace then break end
        if anc:IsA("Model") and Players:GetPlayerFromCharacter(anc) then return true end
        if anc.Name == "Characters" or anc.Name == "Players" then return true end
        anc = anc.Parent
    end
    return false
end

local AMOUNT_NAME_SCORES = {
    cashamount = 1, moneyamount = 1, cashvalue = 1, moneyvalue = 1, cashworth = 1, moneyworth = 1,
    totalcash = 1, totalmoney = 1, dropamount = 1, pickupamount = 1, rewardamount = 1,
    cash = 2, money = 2, stackamount = 2, stackvalue = 2, stackcount = 2, stacksize = 2, stackworth = 2,
    billvalue = 3, billcount = 3, bills = 3, stack = 3, amount = 4, worth = 4, reward = 4, price = 4,
    value = 5, total = 5, count = 6, quantity = 6, qty = 6, sum = 6, score = 7,
}
local function amountNameScore(name)
    local k = Util.compact(name)
    if k == "" or #k > 48 then return nil end
    local score = AMOUNT_NAME_SCORES[k]
    if score then return score end
    if k:find("amount", 1, true) or k:find("worth", 1, true) or k:find("reward", 1, true) or k:find("price", 1, true) then return 10 end
    if k:find("cash", 1, true) or k:find("money", 1, true) or k:find("bill", 1, true)
        or k:find("stack", 1, true) or k:find("buck", 1, true) then return 12 end
    if k:find("value", 1, true) or k:find("total", 1, true) or k:find("count", 1, true)
        or k:find("quantity", 1, true) then return 14 end
    return nil
end

local function parseAmountValue(val)
    if type(val) == "number" then
        if val > 0 and val == val and val ~= math.huge then return val end
        return nil
    end
    if type(val) == "string" then
        local s = val:gsub("<[^>]*>", " "):gsub("^%s+", ""):gsub("%s+$", "")
        if s == "" or #s > 96 then return nil end
        local num = Util.parseMoneyText(s)
        if num then return num end
        local xCount = s:match("^%s*[xX]%s*([%d][%d,%.]*%s*[KkMmBb]?)")
        if xCount then return Util.parseNumber(xCount) end
        local num2 = s:match("^%s*([%d][%d,%.]*%s*[KkMmBb]?)%s*[xX]?%s*$")
        if num2 then return Util.parseNumber(num2) end
        -- Attribute values like "Cash: 1250" or "Amount 250".
        local low = Util.lowerText(s)
        if low:find("cash", 1, true) or low:find("money", 1, true) or low:find("amount", 1, true)
            or low:find("worth", 1, true) or low:find("reward", 1, true) or low:find("value", 1, true)
            or low:find("coin", 1, true) or low:find("dollar", 1, true) or low:find("buck", 1, true)
            or low:find("bill", 1, true) or low:find("price", 1, true)
            or low:find("налич", 1, true) or low:find("деньг", 1, true) or low:find("монет", 1, true) then
            local amt = s:match("([%d][%d,%.]*%s*[KkMmBb]?)")
            if amt then return Util.parseNumber(amt) end
        end
    end
    return nil
end

-- Returns parsed value and a priority score: lower scores win.
local function textAmountInfo(text)
    if type(text) ~= "string" then return nil, nil end
    local s = text:gsub("<[^>]*>", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if s == "" or #s > 96 then return nil, nil end
    if s:find("$", 1, true) then
        local n = Util.parseMoneyText(s)
        if n then return n, 2 end
    end
    local low = Util.lowerText(s)
    local cashWord = low:find("cash", 1, true) or low:find("money", 1, true) or low:find("bill", 1, true)
        or low:find("stack", 1, true) or low:find("buck", 1, true) or low:find("dollar", 1, true)
        or low:find("coin", 1, true) or low:find("cent", 1, true)
        or low:find("налич", 1, true) or low:find("деньг", 1, true) or low:find("денег", 1, true)
        or low:find("монет", 1, true) or low:find("рубл", 1, true) or low:find("купюр", 1, true)
    if cashWord then
        local n = Util.parseMoneyText(s) or parseAmountValue(s)
        if n then return n, 4 end
    end
    local bare = s:match("^%s*[xX×]?%s*([%d][%d,%.]*%s*[KkMmBb]?)%s*[xX×]?%s*$")
    if bare then
        local n = Util.parseNumber(bare)
        if n then return n, 12 end
    end
    -- Currency symbols / emoji around a plain number ("💵 2.5K", "1 250 ₽")
    -- still count as a bare amount, but only when the whole text is just an
    -- optional symbol + number (never arbitrary sentences like "You have 5").
    local spaced = s
    for _ = 1, 3 do
        local collapsed = spaced:gsub("(%d)\194\160(%d%d%d)", "%1%2"):gsub("(%d) (%d%d%d)", "%1%2")
        if collapsed == spaced then break end
        spaced = collapsed
    end
    local _, tok, trail = spaced:match("^([^%w]-)([xX×]?[%d][%d,%.]*%s*[KkMmBb]?[xX×]?)([^%w]*)$")
    if tok and not (trail and trail:find("%", 1, true)) then
        local n = Util.parseMoneyText((tok:gsub("^%s+", ""):gsub("%s+$", "")))
        if n then return n, 13 end
    end
    return nil, nil
end

local function detectAmount(inst, forCash)
    local best, bestScore = nil, 1000
    local function consider(val, score)
        if val == nil or not score or score >= bestScore then return end
        local n = parseAmountValue(val)
        if n and n > 0 then best, bestScore = n, score end
    end
    local function inspectAttrs(obj, bonus)
        if not obj then return end
        local ok, attrs = pcall(function() return obj:GetAttributes() end)
        if not ok or type(attrs) ~= "table" then return end
        for k, v in pairs(attrs) do
            local score = amountNameScore(k)
            if score then consider(v, score + (bonus or 0)) end
        end
    end
    local function inspectText(obj, bonus)
        if not obj then return end
        local cls = obj.ClassName
        if cls == "ProximityPrompt" then
            for _, prop in ipairs({ "ActionText", "ObjectText" }) do
                local okT, txt = pcall(function() return obj[prop] end)
                if okT and type(txt) == "string" then
                    local n, sc = textAmountInfo(txt)
                    if n then consider(n, sc + (bonus or 0)) end
                end
            end
            return
        end
        if cls == "TextLabel" or cls == "TextButton" or cls == "TextBox" then
            local okV, txt = pcall(function() return obj.Text end)
            if okV and type(txt) == "string" then
                local n, sc = textAmountInfo(txt)
                if n then consider(n, sc + (bonus or 0)) end
            end
        end
    end
    local function inspectOne(obj, bonus, fallback)
        if not obj then return end
        inspectAttrs(obj, bonus)
        local cls = obj.ClassName
        -- All ValueBase classes end with "Value"; ClassName is a cheap safe read.
        if type(cls) == "string" and cls:sub(-5) == "Value" then
            local score = amountNameScore(obj.Name)
            local okVal, val = pcall(function() return obj.Value end)
            if okVal then
                if score then
                    consider(val, score + (bonus or 0))
                elseif fallback then
                    local n = parseAmountValue(val)
                    if n and n >= 1 then consider(n, 25) end
                end
            end
        end
        inspectText(obj, bonus)
        -- Last-resort hint: an object name such as "CashStack_250" / "Money (75)".
        if fallback and type(obj.Name) == "string" then
            local n, sc = textAmountInfo(obj.Name)
            if n then consider(n, sc + (bonus or 0) + 14) end
        end
    end
    inspectOne(inst, 0, true)
    local okD, desc = pcall(function() return inst:GetDescendants() end)
    if okD and type(desc) == "table" then
        for i = 1, math.min(#desc, 140) do
            inspectOne(desc[i], 1, forCash)
        end
    end
    -- Amounts sometimes live on the parent model / folder instead of the part.
    if not best then
        local anc = inst.Parent
        for _ = 1, 3 do
            if not anc or anc == workspace then break end
            inspectAttrs(anc, 2)
            local n, sc = textAmountInfo(anc.Name)
            if n then consider(n, sc + 2) end
            if forCash then
                local okC, kids = pcall(function() return anc:GetChildren() end)
                if okC and type(kids) == "table" then
                    for i = 1, math.min(#kids, 24) do
                        local kid = kids[i]
                        if kid ~= inst then
                            inspectAttrs(kid, 2)
                            local kcls = kid.ClassName
                            if type(kcls) == "string" and kcls:sub(-5) == "Value" then
                                local kscore = amountNameScore(kid.Name)
                                if kscore then
                                    local okV, val = pcall(function() return kid.Value end)
                                    if okV then consider(val, kscore + 2) end
                                end
                            end
                        end
                    end
                end
            end
            anc = anc.Parent
        end
        if not best then
            local n, sc = textAmountInfo(inst.Name)
            if n then consider(n, sc) end
        end
    end
    return best
end

local function bestLabelText(inst)
    if not inst then return nil end
    -- Cheap early out: only objects that actually contain a GUI/label can carry a text hint.
    local hasLabel = inst:FindFirstChildWhichIsA("BillboardGui", true)
        or inst:FindFirstChildWhichIsA("SurfaceGui", true)
        or inst:FindFirstChildWhichIsA("TextLabel", true)
    if not hasLabel then return nil end
    local found, count = nil, 0
    for _, d in ipairs(inst:GetDescendants()) do
        count += 1
        if count > 140 then break end
        if d:IsA("TextLabel") and d.Text and #d.Text > 0 and #d.Text < 40 then
            local txt = d.Text:gsub("^%s+", ""):gsub("%s+$", "")
            if #txt >= 2 and not txt:match("^%d+$") then
                if matchPickupWords(txt, RESOURCE_WORDS) or txt:find("$", 1, true) then
                    found = txt
                    break
                end
                if not found then found = txt end
            end
        end
    end
    return found
end

function Markers.classify(inst, name)
    local label = name or inst.Name
    local excludedName = pickupExcluded(label)
    local cashHit = matchPickupWords(label, CASH_WORDS) or tagsMatch(inst, CASH_TAGS) or attrMatch(inst, CASH_TAGS)
    local resHit = matchPickupWords(label, RESOURCE_WORDS) or tagsMatch(inst, RESOURCE_TAGS) or attrMatch(inst, RESOURCE_TAGS) or resourceAttrMatch(inst)
    local extra = nil
    if not cashHit and not resHit then
        extra = bestLabelText(inst)
        if extra then
            cashHit = matchPickupWords(extra, CASH_WORDS)
            resHit = matchPickupWords(extra, RESOURCE_WORDS)
        end
    end
    local combined = extra and (label .. " " .. extra) or label
    local excluded = excludedName
    if not excluded then
        local anc = inst.Parent
        if anc and anc ~= workspace and pickupExcluded(anc.Name) then excluded = true end
    end
    if not cashHit and not resHit then
        -- Check attributes that name the object itself (e.g. Type = "Cash" / Kind = "Diamond").
        local ok, attrs = pcall(function() return inst:GetAttributes() end)
        if ok and type(attrs) == "table" then
            for _, val in pairs(attrs) do
                if type(val) == "string" then
                    if not excluded and matchPickupWords(val, CASH_WORDS) then cashHit = true end
                    if matchPickupWords(val, RESOURCE_WORDS) then resHit = true end
                end
            end
        end
    end
    if not cashHit and not resHit then return nil end
    if excluded then return nil end
    -- Something like "LootBag" is cash; "DiamondRing" is a resource.
    if cashHit and (not resHit or matchPickupWords(combined, CASH_PRIORITY_WORDS)) then
        return "Cash"
    end
    if resHit then return "Resources" end
    return "Cash"
end

-- Marker geometry. Cash markers use the cropped banknote sprite with the
-- amount underneath; level-3 bank cash adds its ready/respawn status.
-- Resource markers remain a slim horizontal pill.
local MARKER_BASE_W = 78
local MARKER_MAX_W = 164
local MARKER_FULL_H = 76
local MARKER_COMPACT_H = 50
local MARKER_RES_H = 32

-- Cropped banknote from the ROB RUN inventory sprite sheet.
local CASH_ICON_ASSET = "rbxassetid://116116759526223"
local CASH_ICON_RECT_OFFSET = Vector2.new(442, 910)
local CASH_ICON_RECT_SIZE = Vector2.new(118, 80)
local BANK_CASH_NAME = "LootNode_BankCash"
local BANK_CASH_READY_TEXT = "$10K - $100K"
local BANK_CASH_RESPAWN_COLOR = Color3.fromRGB(255, 55, 80)

local function getAttributeRecursive(instance, attributeName)
    if not instance then return nil end
    local ok, value = pcall(function() return instance:GetAttribute(attributeName) end)
    if ok and value ~= nil then return value end
    local descendants = instance:GetDescendants()
    for _, child in ipairs(descendants) do
        local childOk, childValue = pcall(function() return child:GetAttribute(attributeName) end)
        if childOk and childValue ~= nil then return childValue end
    end
    return nil
end

local function isLevel3BankCash(instance)
    if not instance or not instance:IsA("Model") or instance.Name ~= BANK_CASH_NAME then return false end
    return tonumber(getAttributeRecursive(instance, "RRLevel")) == 3
end

local function getServerTimeNow()
    local ok, value = pcall(function() return workspace:GetServerTimeNow() end)
    if ok and type(value) == "number" then return value end
    return os.time()
end
local function textCharLen(s)
    local _, count = string.gsub(s or "", "[^\128-\191]", "")
    return count
end
local function truncateText(s, maxChars)
    if textCharLen(s) <= maxChars then return s end
    local out, chars, i = {}, 0, 1
    local n = #s
    while i <= n and chars < maxChars - 1 do
        local b = string.byte(s, i)
        local step = 1
        if b >= 240 then step = 4 elseif b >= 224 then step = 3 elseif b >= 192 then step = 2 end
        out[#out + 1] = string.sub(s, i, math.min(n, i + step - 1))
        i += step
        chars += 1
    end
    out[#out + 1] = "…"
    return table.concat(out)
end
local function cleanMarkerLabel(value, maxChars)
    local s = tostring(value or "")
    s = s:gsub("<[^>]*>", " "):gsub("(%l)(%u)", "%1 %2"):gsub("[_%-]+", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if maxChars then s = truncateText(s, maxChars) end
    return s
end

-- Returns the display title and the separate amount chip text ("" hides the chip).
local function markerText(kind, inst, amount)
    local label = bestLabelText(inst)
    if kind == "Cash" then
        local amountLabel = ""
        if amount and amount > 0 and amount < 1e15 then
            amountLabel = "$" .. Util.formatNumber(amount)
        end
        local title = nil
        if label then
            local low = Util.lowerText(label)
            local cashWord = low:find("cash", 1, true) or low:find("money", 1, true)
                or low:find("налич", 1, true) or low:find("деньг", 1, true) or low:find("монет", 1, true)
            local isMoney = low:find("$", 1, true) ~= nil or Util.parseMoneyText(label) ~= nil
            -- Labels that already are an amount ("$50", "Cash: $50") would
            -- duplicate the amount chip, so only clean names become the title.
            if not isMoney and textCharLen(label) <= 24 then
                local cleaned = cleanMarkerLabel(label)
                if cleaned ~= "" then title = truncateText(cleaned, 18) end
            elseif cashWord and textCharLen(label) <= 24 and not low:find("%d") then
                local cleaned = cleanMarkerLabel(label)
                if cleaned ~= "" then title = truncateText(cleaned, 18) end
            end
        end
        return title or "Cash", amountLabel
    end
    local src = label or inst.Name
    local title = cleanMarkerLabel(src):gsub("%s*[xX×]%s*%d[%d,%.]*%s*$", "")
    if title == "" then title = "Resource" end
    title = truncateText(title, 20)
    local amountLabel = ""
    if amount and amount > 0 and amount < 1e9 then
        amountLabel = "×" .. Util.formatNumber(amount)
    end
    return title, amountLabel
end

local function setMarkerText(entry, kind, inst, amount)
    entry.IsLevel3BankCash = (kind == "Cash") and isLevel3BankCash(inst)
    if entry.IsLevel3BankCash then
        entry.Text = BANK_CASH_READY_TEXT
        entry.AmountLabel = ""
    else
        entry.Text, entry.AmountLabel = markerText(kind, inst, amount)
    end
end

local function markerApplyStyle(entry, baseColor)
    if not entry or not baseColor then return end
    if entry.Kind == "Cash" then
        -- Cash card palette: deep tinted glass, luminous border, vivid
        -- banknote art and a bright amount chip that matches the outline.
        local cardTop = Color3.fromRGB(25, 30, 36):Lerp(baseColor, 0.13)
        local cardBottom = Color3.fromRGB(8, 10, 14):Lerp(baseColor, 0.045)
        if entry.CardGradient then
            entry.CardGradient.Color = ColorSequence.new(cardTop, cardBottom)
            entry.CardGradient.Rotation = 90
        end
        if entry.Card then entry.Card.BackgroundColor3 = cardTop end
        if entry.CardStroke then entry.CardStroke.Color = Util.lighten(baseColor, 0.32) end
        if entry.CardStrokeGradient then
            entry.CardStrokeGradient.Color = ColorSequence.new(
                Util.lighten(baseColor, 0.74), Util.darken(baseColor, 0.02), Util.lighten(baseColor, 0.52)
            )
            entry.CardStrokeGradient.Rotation = 25
        end
        if entry.Sheen then entry.Sheen.BackgroundColor3 = Util.lighten(baseColor, 0.88) end
        if entry.TopAccent then entry.TopAccent.BackgroundColor3 = baseColor end
        if entry.TopAccentGradient then
            entry.TopAccentGradient.Color = ColorSequence.new(Util.lighten(baseColor, 0.55), baseColor)
            entry.TopAccentGradient.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.3, 0.04),
                NumberSequenceKeypoint.new(0.7, 0.04),
                NumberSequenceKeypoint.new(1, 1),
            })
        end
        if entry.Pointer then entry.Pointer.BackgroundColor3 = Color3.fromRGB(8, 11, 14):Lerp(baseColor, 0.08) end
        if entry.PointerStroke then
            entry.PointerStroke.Color = Util.lighten(baseColor, 0.24)
            entry.PointerStroke.Transparency = 0.22
        end
        if entry.IconBadge then entry.IconBadge.BackgroundColor3 = Util.lighten(baseColor, 0.24) end
        if entry.IconBadgeGradient then
            entry.IconBadgeGradient.Color = ColorSequence.new(Util.lighten(baseColor, 0.3), Util.darken(baseColor, 0.46))
            entry.IconBadgeGradient.Rotation = 40
        end
        if entry.IconBadgeStroke then entry.IconBadgeStroke.Color = Util.lighten(baseColor, 0.76) end
        if entry.BackGradient then
            entry.BackGradient.Color = ColorSequence.new(Util.lighten(baseColor, 0.08), Util.darken(baseColor, 0.4))
            entry.BackGradient.Rotation = 35
        end
        if entry.BackStroke then entry.BackStroke.Color = Util.lighten(baseColor, 0.52) end
        if entry.IconGradient then
            entry.IconGradient.Color = ColorSequence.new(Util.lighten(baseColor, 0.46), Util.darken(baseColor, 0.08))
            entry.IconGradient.Rotation = 35
        end
        if entry.IconStroke then entry.IconStroke.Color = Util.lighten(baseColor, 0.74) end
        if entry.InnerStroke then entry.InnerStroke.Color = Util.lighten(baseColor, 0.96) end
        if entry.CoinGradient then
            entry.CoinGradient.Color = ColorSequence.new(Color3.fromRGB(255, 255, 250), Util.lighten(baseColor, 0.52))
        end
        if entry.CoinStroke then entry.CoinStroke.Color = Util.darken(baseColor, 0.62) end
        if entry.CoinText then entry.CoinText.TextColor3 = Util.darken(baseColor, 0.8) end
        if entry.AmountChip then entry.AmountChip.BackgroundColor3 = Color3.fromRGB(8, 11, 15):Lerp(baseColor, 0.1) end
        if entry.AmountGradient then
            entry.AmountGradient.Color = ColorSequence.new(Util.darken(baseColor, 0.34), Util.darken(baseColor, 0.14))
            entry.AmountGradient.Rotation = 90
        end
        if entry.AmountStroke then
            entry.AmountStroke.Color = Util.lighten(baseColor, 0.5)
            entry.AmountStroke.Transparency = 0.13
        end
        if entry.AmountText then entry.AmountText.TextColor3 = Color3.fromRGB(248, 255, 251):Lerp(baseColor, 0.18) end
        if entry.AmountOutline then entry.AmountOutline.Color = Util.darken(baseColor, 0.74) end
        if entry.Label then entry.Label.TextColor3 = Util.lighten(baseColor, 0.62) end
        entry.LastBase = baseColor
        return
    end
    if entry.PillStroke then entry.PillStroke.Color = Util.lighten(baseColor, 0.1) end
    if entry.PillStrokeGradient then
        entry.PillStrokeGradient.Color = ColorSequence.new(Util.lighten(baseColor, 0.62), Util.darken(baseColor, 0.28))
        entry.PillStrokeGradient.Rotation = 0
    end
    if entry.PillGradient then
        entry.PillGradient.Color = ColorSequence.new(
            Color3.fromRGB(24, 29, 40):Lerp(baseColor, 0.14),
            Color3.fromRGB(8, 10, 15):Lerp(baseColor, 0.035)
        )
        entry.PillGradient.Rotation = 90
    end
    if entry.IconStroke then entry.IconStroke.Color = Util.darken(baseColor, 0.58) end
    if entry.IconGradient then
        entry.IconGradient.Color = ColorSequence.new(Util.lighten(baseColor, 0.58), Util.darken(baseColor, 0.12))
        entry.IconGradient.Rotation = 45
    end
    if entry.GemStroke then entry.GemStroke.Color = Util.lighten(baseColor, 0.72) end
    if entry.InnerStroke then entry.InnerStroke.Color = Util.lighten(baseColor, 0.86) end
    if entry.Label then entry.Label.TextColor3 = Util.lighten(baseColor, 0.88) end
    if entry.AmountChip then entry.AmountChip.BackgroundColor3 = baseColor:Lerp(Color3.fromRGB(10, 14, 22), 0.78) end
    if entry.AmountGradient then
        entry.AmountGradient.Color = ColorSequence.new(
            baseColor:Lerp(Color3.fromRGB(16, 20, 30), 0.62),
            baseColor:Lerp(Color3.fromRGB(8, 10, 16), 0.84)
        )
        entry.AmountGradient.Rotation = 90
    end
    if entry.AmountStroke then entry.AmountStroke.Color = Util.lighten(baseColor, 0.48) end
    if entry.AmountText then entry.AmountText.TextColor3 = Util.lighten(baseColor, 0.9) end
    if entry.Pointer then entry.Pointer.BackgroundColor3 = Util.darken(baseColor, 0.3) end
    if entry.PointerStroke then entry.PointerStroke.Color = Util.darken(baseColor, 0.52) end
    entry.LastBase = baseColor
end

local function markerApplyText(entry)
    if not entry then return end
    local text = entry.Text or ""
    local amount = entry.AmountLabel or ""
    if entry.Label and entry.Label.Text ~= text then entry.Label.Text = text end
    if entry.AmountText and entry.AmountText.Text ~= amount then entry.AmountText.Text = amount end
    if entry.Kind == "Cash" then
        if entry.IsLevel3BankCash then
            local cardW, cardH = 150, 76
            if entry.Card then entry.Card.Size = UDim2.fromOffset(cardW, cardH) end
            if entry.Shadow then entry.Shadow.Size = UDim2.fromOffset(cardW, cardH) end
            if entry.TopAccent then
                entry.TopAccent.Position = UDim2.new(0, 18, 0, 1)
                entry.TopAccent.Size = UDim2.new(1, -36, 0, 2)
            end
            if entry.Label then
                entry.Label.Position = UDim2.new(0, 5, 0, 5)
                entry.Label.Size = UDim2.new(1, -10, 0, 16)
                entry.Label.TextSize = 11.5
            end
            if entry.MoneySprite then
                entry.MoneySprite.Visible = true
                entry.MoneySprite.Position = UDim2.new(0.5, 0, 0, 24)
                entry.MoneySprite.Size = UDim2.fromOffset(62, 42)
            end
            if entry.AmountChip then entry.AmountChip.Visible = false end
            if entry.Pointer then entry.Pointer.Position = UDim2.new(0.5, 0, 0.5, math.floor(cardH / 2) - 1) end
            return
        end
        local hasAmount = #amount > 0
        local chipW = 0
        if hasAmount then chipW = math.clamp(textCharLen(amount) * 8.6 + 24, 46, 132) end
        local labelW = math.clamp(textCharLen(text) * 6.4 + 20, 38, 128)
        local cardW = math.clamp(math.max(MARKER_BASE_W, chipW + 16, labelW + 16), MARKER_BASE_W, MARKER_MAX_W)
        local cardH = hasAmount and MARKER_FULL_H or MARKER_COMPACT_H
        if entry.Card then entry.Card.Size = UDim2.fromOffset(cardW, cardH) end
        if entry.Shadow then entry.Shadow.Size = UDim2.fromOffset(cardW, cardH) end
        if entry.TopAccent then
            entry.TopAccent.Position = UDim2.new(0, 18, 0, 1)
            entry.TopAccent.Size = UDim2.new(1, -36, 0, 2)
        end
        if entry.Sheen then
            entry.Sheen.Position = UDim2.new(0, 4, 0, 3)
            entry.Sheen.Size = UDim2.new(1, -8, 0, math.max(10, math.floor(cardH * 0.34)))
        end
        if entry.IconBadge then
            entry.IconBadge.Visible = false
            entry.IconBadge.Position = UDim2.new(0.5, 0, 0, hasAmount and 7 or 5)
            entry.IconBadge.Size = UDim2.fromOffset(38, hasAmount and 26 or 25)
        end
        if entry.MoneySprite then
            entry.MoneySprite.Visible = true
            entry.MoneySprite.Position = UDim2.new(0.5, 0, 0, hasAmount and 4 or 3)
            entry.MoneySprite.Size = UDim2.fromOffset(44, hasAmount and 30 or 28)
        end
        if entry.AmountChip then
            entry.AmountChip.Visible = hasAmount
            entry.AmountChip.Position = UDim2.new(0.5, 0, 0, 36)
            entry.AmountChip.Size = UDim2.fromOffset(chipW, 21)
        end
        if entry.Label then
            local labelY = hasAmount and 58 or 31
            entry.Label.Position = UDim2.new(0, 4, 0, labelY)
            entry.Label.Size = UDim2.new(1, -8, 0, 14)
        end
        if entry.Pointer then
            entry.Pointer.Position = UDim2.new(0.5, 0, 0.5, math.floor(cardH / 2) - 1)
        end
        return
    end
    if entry.Pill then
        local iconSlot = 26
        local iconX = 5
        local labelX = iconX + iconSlot + 7
        local textW = math.clamp(textCharLen(text) * 7.3 + 8, 20, 132)
        local hasAmount = #amount > 0
        local chipW = 0
        if hasAmount then chipW = math.clamp(textCharLen(amount) * 7.2 + 16, 30, 108) end
        local gap = hasAmount and 5 or 0
        local pillW = math.ceil(labelX + textW + gap + chipW + 9)
        local pillH = MARKER_RES_H
        entry.Pill.Size = UDim2.fromOffset(pillW, pillH)
        if entry.Shadow then entry.Shadow.Size = UDim2.fromOffset(pillW, pillH) end
        if entry.Label then
            entry.Label.Position = UDim2.new(0, labelX, 0.5, 0)
            entry.Label.Size = UDim2.fromOffset(textW, 22)
        end
        if entry.AmountChip then
            entry.AmountChip.Visible = hasAmount
            entry.AmountChip.Position = UDim2.new(0, labelX + textW + gap, 0.5, 0)
            entry.AmountChip.Size = UDim2.fromOffset(chipW, 19)
        end
        if entry.Highlight then
            local inset = math.min(16, math.floor(pillW * 0.3))
            entry.Highlight.Position = UDim2.new(0, inset, 0, 1)
            entry.Highlight.Size = UDim2.new(1, -inset * 2, 0, 1)
        end
        if entry.Pointer then entry.Pointer.Position = UDim2.new(0.5, 0, 0.5, (pillH // 2) - 2) end
    end
end

local function createMarkerGui(kind, entry)
    local layer = State.Layers and State.Layers.Markers
    if not layer then return end
    if kind == "Cash" then
        -- ---- Premium vertical cash card -------------------------------------
        --  [ banknote badge ]
        --  [   $1,250 chip  ]   <- amount sits directly under the icon
        --  [      Cash      ]
        local holder = new("Frame", {
            Name = "CashMarker", BackgroundTransparency = 1, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(180, 90),
            Visible = false, ZIndex = 4, Parent = layer,
        })
        local shadow = new("Frame", {
            Name = "Shadow", BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5,
            BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 4),
            Size = UDim2.fromOffset(MARKER_BASE_W, MARKER_COMPACT_H), ZIndex = 4, Parent = holder,
        }, { corner(14) })
        local pointer = new("Frame", {
            Name = "Pointer", BackgroundColor3 = Color3.fromRGB(12, 26, 20), BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, MARKER_FULL_H // 2 - 1),
            Size = UDim2.fromOffset(10, 10), Rotation = 45, ZIndex = 4, Parent = holder,
        }, { corner(2) })
        local pointerStroke = new("UIStroke", { Thickness = 1.2, Transparency = 0.25, Parent = pointer })
        local card = new("Frame", {
            Name = "Card", BackgroundColor3 = Color3.fromRGB(16, 24, 20), BackgroundTransparency = 0,
            BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(MARKER_BASE_W, MARKER_COMPACT_H), ZIndex = 5, Parent = holder,
        }, { corner(14) })
        local cardGradient = new("UIGradient", { Rotation = 90, Parent = card })
        local cardStroke = new("UIStroke", { Thickness = 1.3, Transparency = 0.05, Parent = card })
        local cardStrokeGradient = new("UIGradient", { Rotation = 25, Parent = cardStroke })
        local sheen = new("Frame", {
            Name = "Sheen", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88,
            BorderSizePixel = 0, Position = UDim2.new(0, 4, 0, 3), Size = UDim2.new(1, -8, 0, 24),
            ZIndex = 5, Parent = card,
        }, { corner(10) })
        local topAccent = new("Frame", {
            Name = "TopAccent", BackgroundColor3 = Color3.fromRGB(90, 235, 145), BackgroundTransparency = 0,
            BorderSizePixel = 0, Position = UDim2.new(0, 18, 0, 1), Size = UDim2.new(1, -36, 0, 2),
            ZIndex = 7, Parent = card,
        }, { corner(1) })
        local topAccentGradient = new("UIGradient", { Parent = topAccent })

        -- Banknote badge (top of the card).
        local badge = new("Frame", {
            Name = "IconBadge", BackgroundColor3 = Color3.fromRGB(64, 205, 125), BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 7),
            Size = UDim2.fromOffset(38, 26), ZIndex = 6, Parent = card,
        }, { corner(8) })
        local badgeGradient = new("UIGradient", { Rotation = 40, Parent = badge })
        local badgeStroke = new("UIStroke", { Thickness = 1, Transparency = 0.16, Parent = badge })
        local back = new("Frame", {
            Name = "BillBack", BackgroundColor3 = Color3.fromRGB(48, 165, 98), BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46),
            Size = UDim2.new(0.62, 0, 0.5, 0), Rotation = -9, ZIndex = 6, Parent = badge,
        }, { corner(2) })
        local backGradient = new("UIGradient", { Rotation = 35, Parent = back })
        local backStroke = new("UIStroke", { Thickness = 1, Transparency = 0.2, Parent = back })
        local bill = new("Frame", {
            Name = "Bill", BackgroundColor3 = Color3.fromRGB(112, 246, 162), BorderSizePixel = 0,
            ClipsDescendants = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.56),
            Size = UDim2.new(0.68, 0, 0.52, 0), Rotation = 4, ZIndex = 7, Parent = badge,
        }, { corner(3) })
        local billGradient = new("UIGradient", { Rotation = 35, Parent = bill })
        local billStroke = new("UIStroke", { Thickness = 1.1, Transparency = 0.04, Parent = bill })
        new("Frame", {
            Name = "Shine", BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.6,
            BorderSizePixel = 0, Position = UDim2.new(0.08, 0, -0.4, 0), Size = UDim2.new(0.16, 0, 1.8, 0),
            Rotation = 18, ZIndex = 8, Parent = bill,
        })
        local print = new("Frame", {
            Name = "Print", BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -5, 1, -5), ZIndex = 8, Parent = bill,
        }, { corner(2) })
        local innerStroke = new("UIStroke", { Thickness = 1, Transparency = 0.4, Parent = print })
        local coin = new("Frame", {
            Name = "Coin", BackgroundColor3 = Color3.fromRGB(244, 255, 248), BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(0.38, 0, 0.78, 0), ZIndex = 9, Parent = bill,
        }, { corner(99) })
        local coinGradient = new("UIGradient", { Rotation = 90, Parent = coin })
        local coinStroke = new("UIStroke", { Thickness = 1, Transparency = 0.28, Parent = coin })
        local coinText = new("TextLabel", {
            BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBlack, TextSize = 9, TextScaled = true,
            TextColor3 = Color3.fromRGB(18, 74, 42), Text = "$", ZIndex = 10, Parent = coin,
        })

        -- Amount tag directly under the banknote badge.
        local chip = new("Frame", {
            Name = "AmountChip", BackgroundColor3 = Color3.fromRGB(12, 26, 20), BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 36),
            Size = UDim2.fromOffset(60, 21), Visible = false, ZIndex = 8, Parent = card,
        }, { corner(9) })
        local chipGradient = new("UIGradient", { Rotation = 90, Parent = chip })
        local chipStroke = new("UIStroke", { Color = Color3.fromRGB(160, 255, 195), Thickness = 1.1, Transparency = 0.12, Parent = chip })
        local amountText = new("TextLabel", {
            Name = "Amount", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -4, 1, 0),
            Font = Enum.Font.GothamBlack, TextSize = 14.5, TextColor3 = Color3.fromRGB(240, 255, 246),
            TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd, Text = "", ZIndex = 9, Parent = chip,
        })
        local amountOutline = new("UIStroke", { Thickness = 1, Color = Color3.fromRGB(6, 24, 14), Transparency = 0.35, Parent = amountText })
        local label = new("TextLabel", {
            Name = "Label", BackgroundTransparency = 1, Position = UDim2.new(0, 4, 0, 31),
            Size = UDim2.new(1, -8, 0, 14), Font = Enum.Font.GothamBold, TextSize = 9.5,
            TextColor3 = Color3.fromRGB(170, 255, 205), TextTransparency = 0.08,
            TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd, Text = "Cash", ZIndex = 8, Parent = card,
        })

        entry.Shadow, entry.Pointer, entry.PointerStroke = shadow, pointer, pointerStroke
        entry.Card, entry.CardGradient, entry.CardStroke, entry.CardStrokeGradient = card, cardGradient, cardStroke, cardStrokeGradient
        entry.Sheen, entry.TopAccent, entry.TopAccentGradient = sheen, topAccent, topAccentGradient
        entry.IconBadge, entry.IconBadgeGradient, entry.IconBadgeStroke = badge, badgeGradient, badgeStroke
        -- Use the real cropped banknote sprite instead of the former drawn dollar badge.
        badge.Visible = false
        local moneySprite = new("ImageLabel", {
            Name = "MoneySprite", BackgroundTransparency = 1, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 5),
            Size = UDim2.fromOffset(44, 30), Image = CASH_ICON_ASSET,
            ImageRectOffset = CASH_ICON_RECT_OFFSET, ImageRectSize = CASH_ICON_RECT_SIZE,
            ScaleType = Enum.ScaleType.Fit, ZIndex = 9, Parent = card,
        })
        entry.MoneySprite = moneySprite
        entry.BillBack, entry.BackGradient, entry.BackStroke = back, backGradient, backStroke
        entry.Icon, entry.IconGradient, entry.IconStroke, entry.InnerStroke = bill, billGradient, billStroke, innerStroke
        entry.Coin, entry.CoinGradient, entry.CoinStroke, entry.CoinText = coin, coinGradient, coinStroke, coinText
        entry.AmountChip, entry.AmountGradient, entry.AmountStroke = chip, chipGradient, chipStroke
        entry.AmountText, entry.AmountOutline = amountText, amountOutline
        entry.Gui, entry.Label, entry.Kind = holder, label, kind
        markerApplyStyle(entry, Config.ESP.CashColor)
        markerApplyText(entry)
        return
    end
    -- ---- Resource pill ------------------------------------------------------
    local h = MARKER_RES_H
    local holder = new("Frame", {
        Name = kind .. "Marker", BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(220, 36), Visible = false, ZIndex = 4, Parent = layer,
    })
    local shadow = new("Frame", {
        Name = "Shadow", BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.46, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 3), Size = UDim2.fromOffset(120, h),
        ZIndex = 4, Parent = holder,
    }, { corner(h // 2) })
    local pointer = new("Frame", {
        Name = "Pointer", BackgroundColor3 = Color3.fromRGB(120, 95, 40), BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, (h // 2) - 2), Size = UDim2.fromOffset(8, 8),
        Rotation = 45, ZIndex = 4, Parent = holder,
    }, { corner(1.5) })
    local pointerStroke = new("UIStroke", { Thickness = 1, Transparency = 0.2, Parent = pointer })
    local pill = new("Frame", {
        Name = "Pill", BackgroundColor3 = Color3.fromRGB(14, 17, 24), BackgroundTransparency = 0, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(120, h),
        ZIndex = 5, Parent = holder,
    }, { corner(h // 2) })
    local pillGradient = new("UIGradient", { Rotation = 90, Parent = pill })
    local pillStroke = new("UIStroke", { Color = Color3.fromRGB(255, 200, 70), Thickness = 1.2, Transparency = 0.04, Parent = pill })
    local pillStrokeGradient = new("UIGradient", { Rotation = 0, Parent = pillStroke })
    local highlight = new("Frame", {
        Name = "Highlight", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9, BorderSizePixel = 0,
        Position = UDim2.new(0, 14, 0, 1), Size = UDim2.new(1, -28, 0, 1), ZIndex = 6, Parent = pill,
    }, { corner(1) })
    entry.Shadow, entry.Pill, entry.PillGradient, entry.PillStroke, entry.PillStrokeGradient, entry.Pointer, entry.PointerStroke, entry.Highlight =
        shadow, pill, pillGradient, pillStroke, pillStrokeGradient, pointer, pointerStroke, highlight
    local iconWrap = new("Frame", {
        Name = "Icon", BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 5, 0.5, 0), Size = UDim2.fromOffset(26, 24), ZIndex = 6, Parent = pill,
    })
    local gem = new("Frame", {
        Name = "Gem", BackgroundColor3 = Color3.fromRGB(255, 200, 70), BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -1, 0.5, 0), Size = UDim2.fromOffset(15, 15),
        Rotation = 45, ZIndex = 7, Parent = iconWrap,
    }, { corner(2.5) })
    local gemGradient = new("UIGradient", { Rotation = 45, Parent = gem })
    local gemStroke = new("UIStroke", { Thickness = 1.2, Transparency = 0.16, Parent = gem })
    new("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.32, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.34, 0.34), Size = UDim2.fromOffset(4, 4),
        Rotation = 45, ZIndex = 8, Parent = gem,
    }, { corner(1) })
    entry.Icon = gem
    entry.IconGradient = gemGradient
    entry.GemStroke = gemStroke
    local label = new("TextLabel", {
        Name = "Label", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 38, 0.5, 0),
        Size = UDim2.fromOffset(60, 22), Font = Enum.Font.GothamBold, TextSize = 12.5,
        TextColor3 = Color3.fromRGB(235, 255, 244), TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, Text = "", ZIndex = 8, Parent = pill,
    })
    local chip = new("Frame", {
        Name = "AmountChip", BackgroundColor3 = Color3.fromRGB(40, 32, 18), BackgroundTransparency = 0, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(40, 19),
        Visible = false, ZIndex = 8, Parent = pill,
    }, { corner(9) })
    local chipGradient = new("UIGradient", { Rotation = 90, Parent = chip })
    local chipStroke = new("UIStroke", { Color = Color3.fromRGB(255, 220, 130), Thickness = 1, Transparency = 0.2, Parent = chip })
    local amountText = new("TextLabel", {
        Name = "Amount", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 0, 1, 0), Font = Enum.Font.GothamBlack, TextSize = 11.5,
        TextColor3 = Color3.fromRGB(255, 235, 180), TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "", ZIndex = 9, Parent = chip,
    })
    entry.Gui = holder
    entry.Label = label
    entry.AmountChip = chip
    entry.AmountGradient = chipGradient
    entry.AmountStroke = chipStroke
    entry.AmountText = amountText
    entry.Kind = kind
    markerApplyStyle(entry, Config.ESP.ResourceColor)
    markerApplyText(entry)
end

local function registerMarker(kind, inst, part, amount)
    local bucket = Markers[kind]
    if bucket[inst] then
        local e = bucket[inst]
        e.Part, e.Amount = part, amount
        -- Do not overwrite the live respawn countdown during periodic re-scans.
        if not (kind == "Cash" and e.IsLevel3BankCash) then
            setMarkerText(e, kind, inst, amount)
        end
        return e
    end
    local entry = {
        Kind = kind, Inst = inst, Part = part, Amount = amount,
        Text = "", AmountLabel = "", NextAmount = os.clock() + 1.2,
        NextBankTimer = 0, BankCashRespawn = false,
    }
    setMarkerText(entry, kind, inst, amount)
    createMarkerGui(kind, entry)
    if not entry.Gui then return nil end
    bucket[inst] = entry
    return entry
end

local function removeMarker(kind, inst, entry)
    if entry and entry.Gui then pcall(function() entry.Gui:Destroy() end) end
    Markers[kind][inst] = nil
end

local function cleanupMarkers()
    for _, kind in ipairs(MARKER_KINDS) do
        local bucket = Markers[kind]
        for inst, entry in pairs(bucket) do
            local dead = not inst or not inst.Parent
                or not entry.Gui or not entry.Gui.Parent
                or not entry.Part or not entry.Part.Parent or not entry.Part:IsDescendantOf(workspace)
            if dead then removeMarker(kind, inst, entry) end
        end
    end
end

function Markers.cachedClassify(inst, now)
    local cached = MarkerClassCache[inst]
    if cached and now - cached.At < MARKER_CACHE_TTL then
        return cached.Kind or nil
    end
    local kind = Markers.classify(inst)
    MarkerClassCache[inst] = { At = now, Kind = kind or false }
    return kind
end

function Markers.consider(inst, localChar, now)
    if not inst or inst == workspace then return end
    local esp = Config.ESP
    if not (esp.Cash or (esp.Enabled and esp.Resources)) then return end
    if ownedByCharacter(inst, localChar) then return end
    local kind = (inst:IsA("Model") and inst.Name == BANK_CASH_NAME) and "Cash" or Markers.cachedClassify(inst, now)
    if not kind then return end
    if kind == "Cash" and not esp.Cash then return end
    if kind == "Resources" and not (esp.Enabled and esp.Resources) then return end
    -- Do not register a child when a parent object is already tracked.
    local anc = inst.Parent
    while anc and anc ~= workspace do
        if Markers.Cash[anc] or Markers.Resources[anc] then return end
        anc = anc.Parent
    end
    local part = findBasePart(inst)
    if not part then return end
    -- If this model owns previously tracked children, drop those children.
    if inst:IsA("Model") then
        for _, otherKind in ipairs(MARKER_KINDS) do
            local bucket = Markers[otherKind]
            for otherInst, otherEntry in pairs(bucket) do
                if otherInst ~= inst and otherInst:IsDescendantOf(inst) then
                    removeMarker(otherKind, otherInst, otherEntry)
                end
            end
        end
    end
    local amount = detectAmount(inst, kind == "Cash")
    registerMarker(kind, inst, part, amount)
end

function Markers.startScan(now)
    local scan = State.MarkerScan
    scan.Stack = { workspace }
    scan.List = nil
    scan.Index = 0
    scan.Total = 0
    scan.Active = true
    State.MarkerNextFull = 0
end

function Markers.ensureDescConnection()
    if State.MarkerDescStarted then return end
    State.MarkerDescStarted = true
    Util.connect(workspace.DescendantAdded, function(inst)
        if not State.Alive then return end
        local esp = Config.ESP
        if not (esp.Cash or (esp.Enabled and esp.Resources)) then return end
        if not State.MarkerWasActive then return end
        if inst:IsA("Model") or inst:IsA("BasePart") or inst:IsA("Tool") or inst:IsA("Accoutrement") then
            if not State.MarkerAdded[inst] then
                State.MarkerAdded[inst] = true
                table.insert(State.MarkerAddedList, inst)
            end
        end
    end)
end

function Markers.processBatch(now)
    local esp = Config.ESP
    if not (esp.Cash or (esp.Enabled and esp.Resources)) then return end
    local localChar = Util.getLocalCharacter()
    local startT = os.clock()
    -- Newly streamed / spawned candidates (bounded per frame).
    local added = State.MarkerAddedList
    local head = State.MarkerAddedHead or 1
    if head <= #added then
        local last = math.min(#added, head + 39)
        for i = head, last do
            local inst = added[i]
            if inst then
                State.MarkerAdded[inst] = nil
                Markers.consider(inst, localChar, now)
            end
            if (i - head) >= 8 and (os.clock() - startT) >= 0.0012 then
                last = i
                break
            end
        end
        if last >= #added then
            table.clear(added)
            State.MarkerAddedHead = 1
        else
            State.MarkerAddedHead = last + 1
        end
    elseif #added > 0 then
        table.clear(added)
        State.MarkerAddedHead = 1
    end
    -- Priority pass for ROB RUN's bank-cash nodes. The general workspace scan
    -- remains incremental, while this small known folder makes the level-3
    -- banknote + RREmptyUntil countdown appear immediately after streaming.
    if esp.Cash and now >= (State.BankCashPriorityAt or 0) then
        State.BankCashPriorityAt = now + 0.9
        local lootMap = workspace:FindFirstChild("LootyMap")
        local interact = lootMap and lootMap:FindFirstChild("RRInteract")
        if interact then
            local okDesc, descendants = pcall(function() return interact:GetDescendants() end)
            if okDesc and type(descendants) == "table" then
                local checked = 0
                for _, candidate in ipairs(descendants) do
                    if candidate:IsA("Model") and candidate.Name == BANK_CASH_NAME then
                        Markers.consider(candidate, localChar, now)
                        checked += 1
                        if checked >= 80 then break end
                    end
                end
            end
        end
    end

    -- Incremental full workspace scan with a work stack: bounded both by node
    -- count and time so there is never a single-frame hitch.
    local scan = State.MarkerScan
    if not scan.Active and now >= (State.MarkerNextFull or 0) then
        Markers.startScan(now)
    end
    if scan.Active and scan.Stack then
        local stack = scan.Stack
        local budget = 120
        local processed = 0
        local scanT = os.clock()
        while processed < budget and #stack > 0 and (processed < 8 or (os.clock() - scanT) < 0.0012) do
            local node = table.remove(stack)
            processed += 1
            if node ~= workspace then
                if node:IsA("Model") or node:IsA("BasePart") or node:IsA("Tool") or node:IsA("Accoutrement") then
                    Markers.consider(node, localChar, now)
                end
            end
            local children = node:GetChildren()
            for i = 1, #children do stack[#stack + 1] = children[i] end
        end
        if #stack == 0 then
            scan.Active, scan.Stack, scan.List, scan.Index, scan.Total = false, nil, nil, 0, 0
            State.MarkerNextFull = now + 25
        end
    end
end

function Markers.update()
    local esp = Config.ESP
    local active = (esp.Cash or (esp.Enabled and esp.Resources))
    if not active then
        if State.MarkerWasActive then
            State.MarkerWasActive = false
            State.MarkerMask = nil
            local scan = State.MarkerScan
            scan.Active, scan.Stack, scan.List, scan.Index, scan.Total = false, nil, nil, 0, 0
            State.MarkerNextFull = 0
            State.MarkerAdded, State.MarkerAddedList, State.MarkerAddedHead = {}, {}, 1
            for _, kind in ipairs(MARKER_KINDS) do
                local bucket = Markers[kind]
                for inst, entry in pairs(bucket) do removeMarker(kind, inst, entry) end
            end
        end
        return
    end
    local now = os.clock()
    if not State.MarkerWasActive then
        State.MarkerWasActive = true
        State.MarkerMask = nil
        State.MarkerNextFull = 0
        Markers.ensureDescConnection()
    end
    local mask = (esp.Cash and "c" or "") .. (esp.Resources and "r" or "")
    if State.MarkerMask ~= mask then
        State.MarkerMask = mask
        local scan = State.MarkerScan
        scan.Active, scan.Stack, scan.List, scan.Index, scan.Total = false, nil, nil, 0, 0
        State.MarkerNextFull = 0
        State.MarkerAdded, State.MarkerAddedList, State.MarkerAddedHead = {}, {}, 1
    end
    Markers.processBatch(now)
    -- Positions/labels are updated every frame; only amounts/cleanup stay throttled.
    if now >= (State.MarkerNextCleanup or 0) then
        State.MarkerNextCleanup = now + 1.0
        cleanupMarkers()
    end
    if not State.Layers then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local localPos = Vector3.zero
    local root = Util.getLocalRoot()
    if root then localPos = root.Position end
    for _, kind in ipairs(MARKER_KINDS) do
        local bucket = Markers[kind]
        local enabled = (kind == "Cash" and esp.Cash) or (kind == "Resources" and esp.Enabled and esp.Resources)
        local minCash = kind == "Cash" and (tonumber(esp.CashMin) or 0) or 0
        local baseColor = kind == "Cash" and esp.CashColor or esp.ResourceColor
        for inst, entry in pairs(bucket) do
            local gui = entry.Gui
            if gui and gui.Parent and entry.Part and entry.Part.Parent then
                if kind == "Cash" and inst:IsA("Model") and inst.Name == BANK_CASH_NAME
                    and now >= (entry.NextBankDetect or 0) then
                    entry.NextBankDetect = now + 0.5
                    local wasLevel3 = entry.IsLevel3BankCash == true
                    local isLevel3 = isLevel3BankCash(inst)
                    entry.IsLevel3BankCash = isLevel3
                    if isLevel3 and not wasLevel3 then
                        -- RRLevel can arrive a moment after the model itself streams in.
                        entry.BankCashRespawn = false
                        entry.Text = BANK_CASH_READY_TEXT
                        entry.AmountLabel = ""
                        markerApplyText(entry)
                        entry.LastBase = nil
                    elseif wasLevel3 and not isLevel3 then
                        -- If the model's level changes, restore the normal generic cash marker.
                        entry.BankCashRespawn = false
                        entry.Amount = detectAmount(inst, true)
                        setMarkerText(entry, kind, inst, entry.Amount)
                        markerApplyText(entry)
                        entry.LastBase = nil
                    end
                end
                if entry.IsLevel3BankCash then
                    if now >= (entry.NextBankTimer or 0) then
                        entry.NextBankTimer = now + 0.2
                        local emptyUntil = tonumber(getAttributeRecursive(inst, "RREmptyUntil"))
                        local remaining = emptyUntil and (emptyUntil - getServerTimeNow()) or 0
                        local respawning = remaining > 0
                        local timerText = respawning and ("RESPAWN: " .. tostring(math.ceil(remaining)) .. "s") or BANK_CASH_READY_TEXT
                        if entry.Text ~= timerText or entry.BankCashRespawn ~= respawning then
                            entry.Text = timerText
                            entry.BankCashRespawn = respawning
                            markerApplyText(entry)
                            entry.LastBase = nil
                        end
                    end
                elseif now >= (entry.NextAmount or 0) then
                    entry.NextAmount = now + 2.0
                    local amount = detectAmount(inst, kind == "Cash")
                    entry.Amount = amount
                    setMarkerText(entry, kind, inst, amount)
                end
                local pass = enabled and entry.Part:IsDescendantOf(workspace)
                if pass and kind == "Cash" and minCash > 0 and entry.Amount and entry.Amount < minCash then pass = false end
                if pass and entry.Inst and entry.Inst:IsDescendantOf(workspace) then
                    local size = entry.Part.Size
                    local world = entry.Part.Position + Vector3.new(0, math.max(size.Y * 0.5, 0.4) + 0.8, 0)
                    local sp, on = cam:WorldToViewportPoint(world)
                    local dist = (entry.Part.Position - localPos).Magnitude
                    if on and sp.Z > 0 and dist <= esp.MaxDistance then
                        if not gui.Visible then gui.Visible = true end
                        gui.Position = UDim2.fromOffset(sp.X, sp.Y)
                        local amountLabel = entry.AmountLabel or ""
                        if entry.Label.Text ~= (entry.Text or "")
                            or (entry.AmountText and entry.AmountText.Text ~= amountLabel)
                            or (entry.AmountChip and entry.AmountChip.Visible ~= (#amountLabel > 0)) then
                            markerApplyText(entry)
                        end
                        local entryColor = (kind == "Cash" and entry.IsLevel3BankCash and entry.BankCashRespawn)
                            and BANK_CASH_RESPAWN_COLOR or baseColor
                        if entry.LastBase ~= entryColor then markerApplyStyle(entry, entryColor) end
                        local fade = math.clamp(1 - dist / math.max(esp.MaxDistance, 1), 0.25, 1)
                        local tr = (1 - fade) * 0.35
                        if math.abs((entry.LastTrans or -1) - tr) > 0.01 then
                            entry.LastTrans = tr
                            if kind == "Cash" then
                                if entry.Label then entry.Label.TextTransparency = 0.06 + tr end
                                if entry.AmountText then entry.AmountText.TextTransparency = tr end
                                if entry.AmountChip then entry.AmountChip.BackgroundTransparency = tr * 0.7 end
                                if entry.AmountStroke then entry.AmountStroke.Transparency = 0.12 + tr * 0.6 end
                                if entry.Card then entry.Card.BackgroundTransparency = tr * 0.2 end
                            else
                                if entry.Label then entry.Label.TextTransparency = tr end
                                if entry.AmountText then entry.AmountText.TextTransparency = tr end
                                if entry.AmountChip then entry.AmountChip.BackgroundTransparency = tr end
                                if entry.AmountStroke then entry.AmountStroke.Transparency = 0.2 + tr * 0.6 end
                            end
                        end
                    elseif gui.Visible then
                        gui.Visible = false
                    end
                elseif gui.Visible then
                    gui.Visible = false
                end
            end
        end
    end
end


return Markers, MARKER_KINDS, ownedByCharacter
end)();
