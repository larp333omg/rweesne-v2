-- ============================================================================
-- MODULE: features/08_cash_esp.lua
-- Level-3 Bank Cash ESP: подсветка, иконка купюры и таймер респавна.
-- ============================================================================
local CashESP = (function()
local Workspace = workspace

local MONEY_IMAGE = "rbxassetid://116116759526223"

local GREEN_GRADIENT = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 170)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(220, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 100))
})

local RED_GRADIENT = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 80)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 220, 220)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 0, 50))
})

local CashESP = {
    Active = false,
    Folder = nil,
}
State.CashESP = CashESP

local tracked = {}
local generation = 0
local interactConnRecord = nil
local loadedNoticeShown = false

local function getAttributeRecursive(obj, attribute)
    local value = obj:GetAttribute(attribute)
    if value ~= nil then return value end

    for _, child in ipairs(obj:GetDescendants()) do
        value = child:GetAttribute(attribute)
        if value ~= nil then return value end
    end

    return nil
end

local function findInteract()
    local lootyMap = Workspace:FindFirstChild("LootyMap")
    if not lootyMap then return nil end
    return lootyMap:FindFirstChild("RRInteract")
end

local function addESP(obj, espFolder, gen)
    if not CashESP.Active or gen ~= generation or not State.Alive then return end
    if not obj or not obj.Parent then return end
    if not obj:IsA("Model") then return end
    if obj.Name ~= "LootNode_BankCash" then return end
    if tracked[obj] then return end

    if tonumber(getAttributeRecursive(obj, "RRLevel")) ~= 3 then
        return
    end

    if not espFolder or not espFolder.Parent then return end

    local highlight = Instance.new("Highlight")
    highlight.Adornee = obj
    highlight.FillColor = Color3.fromRGB(0, 255, 0)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.45
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = espFolder

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "CashTimer"
    billboard.Adornee = obj:FindFirstChild("Hitbox") or obj
    billboard.Size = UDim2.fromOffset(150, 54)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = espFolder

    -- Текст над купюрой
    local label = Instance.new("TextLabel")
    label.Name = "CashText"
    label.Size = UDim2.new(1, 0, 0, 28)
    label.Position = UDim2.fromOffset(0, 0)
    label.BackgroundTransparency = 1
    label.Text = "$10K - $100K"
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextSize = 14
    label.TextScaled = false
    label.TextStrokeTransparency = 0.35
    label.Font = Enum.Font.GothamBold
    label.Parent = billboard

    -- Купюра строго под текстом
    local moneyIcon = Instance.new("ImageLabel")
    moneyIcon.Name = "MoneyIcon"
    moneyIcon.Size = UDim2.fromOffset(50, 35)
    moneyIcon.Position = UDim2.new(0.5, 0, 1, -2)
    moneyIcon.AnchorPoint = Vector2.new(0.5, 1)
    moneyIcon.BackgroundTransparency = 1
    moneyIcon.Image = MONEY_IMAGE
    moneyIcon.ImageRectOffset = Vector2.new(442, 910)
    moneyIcon.ImageRectSize = Vector2.new(118, 80)
    moneyIcon.ScaleType = Enum.ScaleType.Fit
    moneyIcon.Parent = billboard

    local gradient = Instance.new("UIGradient")
    gradient.Color = GREEN_GRADIENT
    gradient.Offset = Vector2.new(1, 0)
    gradient.Parent = label

    local tween = TweenService:Create(
        gradient,
        TweenInfo.new(
            2,
            Enum.EasingStyle.Linear,
            Enum.EasingDirection.InOut,
            -1
        ),
        {Offset = Vector2.new(-1, 0)}
    )
    tween:Play()
    tracked[obj] = tween

    task.spawn(function()
        while CashESP.Active and gen == generation and obj.Parent do
            local emptyUntil = tonumber(
                getAttributeRecursive(obj, "RREmptyUntil")
            )

            local now = Workspace:GetServerTimeNow()

            if emptyUntil and emptyUntil > now then
                label.Text = "RESPAWN: " ..
                    math.ceil(emptyUntil - now) .. "s"
                gradient.Color = RED_GRADIENT
            else
                label.Text = "$10K - $100K"
                gradient.Color = GREEN_GRADIENT
            end

            task.wait(0.5)
        end

        pcall(function() tween:Cancel() end)
        if gen == generation and tracked[obj] == tween then
            tracked[obj] = nil
        end
        if not obj.Parent then
            pcall(function() highlight:Destroy() end)
            pcall(function() billboard:Destroy() end)
        end
    end)
end

local function scan(interact, espFolder, gen)
    if not espFolder or not espFolder.Parent then return end
    for _, obj in ipairs(interact:GetDescendants()) do
        addESP(obj, espFolder, gen)
    end
end

local function connectInteract(interact, gen)
    if interactConnRecord then
        local old = interactConnRecord
        interactConnRecord = nil
        pcall(function() old.Conn:Disconnect() end)
    end
    if not interact or not CashESP.Active or gen ~= generation or not State.Alive then return end
    local conn = interact.DescendantAdded:Connect(function(obj)
        task.wait(0.3)

        if not CashESP.Active or gen ~= generation or not State.Alive then return end
        if not obj or not obj.Parent then return end
        if obj.Name == "LootNode_BankCash" then
            addESP(obj, CashESP.Folder, gen)
        elseif obj.Parent and obj.Parent.Name == "LootNode_BankCash" then
            addESP(obj.Parent, CashESP.Folder, gen)
        end
    end)
    interactConnRecord = { Conn = conn, Gen = gen }
end

function CashESP.stop()
    CashESP.Active = false
    generation += 1
    if interactConnRecord then
        local rec = interactConnRecord
        interactConnRecord = nil
        pcall(function() rec.Conn:Disconnect() end)
    end
    for obj, tween in pairs(tracked) do
        if typeof(tween) == "Instance" then pcall(function() tween:Cancel() end) end
        tracked[obj] = nil
    end
    tracked = {}
    local folder = CashESP.Folder
    CashESP.Folder = nil
    if folder then pcall(function() folder:Destroy() end) end
    local leftover = Workspace:FindFirstChild("Level3CashESP")
    if leftover then pcall(function() leftover:Destroy() end) end
end

function CashESP.start()
    if CashESP.Active then return end
    generation += 1
    local gen = generation
    CashESP.Active = true

    local old = Workspace:FindFirstChild("Level3CashESP")
    if old then pcall(function() old:Destroy() end) end

    local espFolder = Instance.new("Folder")
    espFolder.Name = "Level3CashESP"
    espFolder.Parent = Workspace
    CashESP.Folder = espFolder
    tracked = {}

    task.spawn(function()
        local interact = nil
        while CashESP.Active and gen == generation and State.Alive do
            local rr = findInteract()
            if rr ~= interact then
                interact = rr
                connectInteract(rr, gen)
                if rr then scan(rr, espFolder, gen) end
            elseif rr then
                scan(rr, espFolder, gen)
            end
            task.wait(rr and 2 or 0.25)
        end
        if interactConnRecord and interactConnRecord.Gen == gen then
            local rec = interactConnRecord
            interactConnRecord = nil
            pcall(function() rec.Conn:Disconnect() end)
        end
    end)

    if not loadedNoticeShown then
        loadedNoticeShown = true
        print("Cash ESP + Money Icon Loaded")
    end
end

function CashESP.update()
    local enabled = State.Alive and Config.ESP and Config.ESP.Cash and true or false
    if enabled then
        if not CashESP.Active then CashESP.start() end
    elseif CashESP.Active then
        CashESP.stop()
    end
end

return CashESP
end)();
