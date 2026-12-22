-- ============================================================================
-- MODULE: features/09_aim.lua
-- Наведение: выбор цели, aimlock/silent aim, предсказание, FOV-круг, прицел и HUD.
-- ============================================================================
local Aim, getPlayerMouse, localVehicleModel = (function()
-- ============================================================================
-- TARGETING / AIMLOCK / SILENT AIM / HUD
-- ============================================================================
local Aim = {}
State.Hud = {}

local function getMouseLocation()
    local ok, pos = pcall(function() return UserInputService:GetMouseLocation() end)
    if ok and typeof(pos) == "Vector2" then return pos end
    return Vector2.zero
end

local function getPlayerMouse()
    if State.Mouse then return State.Mouse end
    local ok, m = pcall(function() return LocalPlayer:GetMouse() end)
    if ok and m then State.Mouse = m end
    return State.Mouse
end

local function hudLayerAlive()
    local layers = State.Layers
    local hud = State.Hud
    local hudLayer = layers and layers.HUD
    return hud and hud.Built and hudLayer and hudLayer.Parent ~= nil
        and hud.FovRing ~= nil and hud.FovRing.Parent == hudLayer
        and hud.FovStroke ~= nil and hud.FovStroke.Parent == hud.FovRing
        and hud.Crosshair ~= nil and hud.Crosshair.Parent == hudLayer
        and hud.Info ~= nil and hud.Info.Parent == hudLayer
end

function Aim.initHud()
    local overlay = Util.ensureOverlay()
    if hudLayerAlive() then return end
    -- The previous overlay may have been recreated/destroyed (e.g. PlayerGui
    -- cleanup on respawn). Destroy stale HUD frames from the old layer and
    -- rebuild on the current State.Layers so the FOV ring never stays attached
    -- to a dead ScreenGui.
    local oldHud = State.Hud
    if oldHud then
        for _, key in ipairs({ "FovRing", "Crosshair", "Info" }) do
            local inst = oldHud[key]
            if inst and inst.Parent then pcall(function() inst:Destroy() end) end
        end
    end
    local layers = State.Layers
    if not layers or not layers.HUD then return end
    local fov = new("Frame", {
        Name = "FovRing", BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 360), Visible = false, ZIndex = 2, Parent = layers.HUD,
    }, { corner(UDim.new(1, 0)) })
    local fovStroke = new("UIStroke", {
        Color = Config.Aim.TargetColor, Thickness = 1.6, Transparency = 0.45,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = fov,
    })
    local holder = new("Frame", {
        Name = "Crosshair", BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(100, 100), ZIndex = 10, Parent = layers.HUD,
    })
    local function makeLine(name)
        local f = new("Frame", {
            Name = name, BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0,
            BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 11, Parent = holder,
        })
        new("UIStroke", {
            Color = Color3.fromRGB(0, 0, 0), Thickness = 1, Transparency = 0.35,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f,
        })
        return f
    end
    local pieces = {
        Up = makeLine("Up"), Down = makeLine("Down"), Left = makeLine("Left"), Right = makeLine("Right"),
        Diag1 = makeLine("Diag1"), Diag2 = makeLine("Diag2"),
    }
    local dot = new("Frame", {
        Name = "Dot", BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4),
        ZIndex = 12, Parent = holder,
    }, { corner(3) })
    local ring = new("Frame", {
        Name = "Ring", BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(26, 26), ZIndex = 11, Parent = holder,
    }, { corner(UDim.new(1, 0)) })
    local ringStroke = new("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255), Thickness = 2, Transparency = 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring,
    })
    local info = new("TextLabel", {
        Name = "TargetInfo", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 42), Size = UDim2.fromOffset(420, 22), Font = Enum.Font.GothamBold,
        TextSize = 13.5, TextColor3 = Color3.fromRGB(255, 255, 255), TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextStrokeTransparency = 0.35, Text = "", Visible = false, ZIndex = 11, Parent = layers.HUD,
    })
    State.Hud = {
        Built = true, FovRing = fov, FovStroke = fovStroke, Crosshair = holder, Pieces = pieces,
        Dot = dot, Ring = ring, RingStroke = ringStroke, Info = info, LastStyle = nil,
    }
end

local function setPiece(piece, ox, oy, width, height, rotation)
    piece.Visible = true
    piece.AnchorPoint = Vector2.new(0.5, 0.5)
    piece.Position = UDim2.new(0.5, ox, 0.5, oy)
    piece.Size = UDim2.fromOffset(width, height)
    piece.Rotation = rotation or 0
end

local function layoutCrosshair(style)
    local hud = State.Hud
    if not hud or not hud.Crosshair then return end
    local p = hud.Pieces
    for _, piece in pairs(p) do piece.Visible = false end
    hud.Dot.Visible = false
    hud.Ring.Visible = false
    local function classic(gap, len, thick)
        setPiece(p.Up, 0, -(gap + len * 0.5), len, thick, 90)
        setPiece(p.Down, 0, gap + len * 0.5, len, thick, 90)
        setPiece(p.Left, -(gap + len * 0.5), 0, len, thick, 0)
        setPiece(p.Right, gap + len * 0.5, 0, len, thick, 0)
    end
    if style == "Dot" then
        hud.Dot.Visible = true
        hud.Dot.Size = UDim2.fromOffset(5, 5)
    elseif style == "Ring" then
        hud.Ring.Visible = true
        hud.Ring.Size = UDim2.fromOffset(28, 28)
        hud.Dot.Visible = true
        hud.Dot.Size = UDim2.fromOffset(3, 3)
    elseif style == "Hybrid" then
        classic(6, 8, 2)
        hud.Dot.Visible = true
        hud.Dot.Size = UDim2.fromOffset(3, 3)
    elseif style == "Sniper" then
        classic(18, 14, 1.5)
        hud.Dot.Visible = true
        hud.Dot.Size = UDim2.fromOffset(2, 2)
    elseif style == "X" then
        setPiece(p.Diag1, 0, 0, 12, 2, 45)
        setPiece(p.Diag2, 0, 0, 12, 2, -45)
        hud.Dot.Visible = true
        hud.Dot.Size = UDim2.fromOffset(2, 2)
    else
        classic(8, 9, 2)
    end
    hud.LastStyle = style
end

function Aim.getVehicleInfo(entry)
    local now = os.clock()
    if entry.NextSeatCheck and now < entry.NextSeatCheck then
        return entry.Seated, entry.SeatPart, entry.Vehicle
    end
    entry.NextSeatCheck = now + 0.2
    local seated, seat = false, nil
    local hum, root = entry.Humanoid, entry.Root
    if hum then
        local okS, s = pcall(function() return hum.Sit end)
        if okS and s then seated = true end
        local okP, sp = pcall(function() return hum.SeatPart end)
        if okP and sp and sp:IsA("BasePart") then
            seated = true
            seat = sp
        end
    end
    local char = entry.Model
    if char then
        local attrSeat = Util.attrValue(char, { "seated", "invehicle", "isinvehicle", "invehicle", "driving", "isriding", "vehicle" })
        if attrSeat and attrSeat ~= false and tostring(attrSeat) ~= "" and tostring(attrSeat) ~= "false" then
            -- Only treat as seated if an actual seat/vehicle part can be confirmed or Sit is true.
            if not seat and root then
                local okC, parts = pcall(function() return root:GetConnectedParts(true) end)
                if okC and type(parts) == "table" then
                    for _, p in ipairs(parts) do
                        if p ~= root and (p:IsA("Seat") or p:IsA("VehicleSeat")) then seat = p; seated = true; break end
                    end
                end
            end
        end
    end
    if not seat and root and (seated or (char and char:FindFirstChild("SeatWeld"))) then
        local okC, parts = pcall(function() return root:GetConnectedParts(true) end)
        if okC and type(parts) == "table" then
            for _, p in ipairs(parts) do
                if p ~= root and (p:IsA("Seat") or p:IsA("VehicleSeat")) then seat = p; seated = true; break end
            end
        end
    end
    local vehicle = nil
    if seat then
        local anc = seat.Parent
        while anc and anc ~= workspace do
            if anc:IsA("Model") then vehicle = anc; break end
            anc = anc.Parent
        end
        if not vehicle then vehicle = seat end
    end
    entry.Seated, entry.SeatPart, entry.Vehicle = seated, seat, vehicle
    return seated, seat, vehicle
end

-- Rob Rush characters expose real hitboxes (Hitbox_Chest / Hitbox_Belly /
-- Hitbox_Legs / RRHitHead) in addition to classic R6/R15 limb names. Prefer
-- the game hitboxes so Silent Aim targets an occupant part that CarHit.cast
-- actually tests (it skips HumanoidRootPart and targets the occupant's other
-- BaseParts).
local AIM_HEAD = { "RRHitHead", "Head", "Hitbox_Chest" }
local AIM_BODY = { "Hitbox_Chest", "UpperTorso", "Torso", "Hitbox_Belly", "LowerTorso", "RootPart", "HumanoidRootPart", "Head", "RRHitHead" }
local AIM_LEGS = { "Hitbox_Legs", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot", "Left Leg", "Right Leg", "Hitbox_Belly", "Hitbox_Chest" }
local AIM_CLOSEST = { "Hitbox_Chest", "RRHitHead", "Head", "Hitbox_Belly", "Hitbox_Legs", "RootPart", "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot" }

local function characterPart(model, name)
    if not model then return nil end
    local p = model:FindFirstChild(name)
    if p and p:IsA("BasePart") then return p end
    return nil
end

-- Best fallback occupant part (never the seat and never HumanoidRootPart,
-- because CarHit's occupant raycast explicitly omits HumanoidRootPart).
local function occupantHitboxPart(model)
    if not model then return nil end
    for _, name in ipairs({ "Hitbox_Chest", "Hitbox_Belly", "RRHitHead", "Hitbox_Legs", "RootPart", "Head", "UpperTorso", "Torso", "LowerTorso" }) do
        local p = characterPart(model, name)
        if p then return p end
    end
    for _, child in ipairs(model:GetChildren()) do
        if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then return child end
    end
    return nil
end

function Aim.resolvePart(entry, cam, center)
    local model = entry.Model
    if not model or not model.Parent then return nil end
    local seats = Aim.getVehicleInfo(entry)
    local seat = entry.SeatPart
    local chosenPart, chosenPos = nil, nil
    local list
    local mode = Config.Aim.Part
    if mode == "Body" then list = AIM_BODY
    elseif mode == "Legs" then list = AIM_LEGS
    elseif mode == "Closest" then list = AIM_CLOSEST
    else list = AIM_HEAD end
    if mode == "Closest" then
        local best = math.huge
        for _, name in ipairs(list) do
            local p = characterPart(model, name)
            if p then
                local pos = p.Position
                local sp, on = cam:WorldToViewportPoint(pos)
                if on and sp.Z > 0 then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < best then
                        best = d; chosenPart = p; chosenPos = pos
                    end
                elseif not chosenPart then
                    chosenPart, chosenPos = p, pos
                end
            end
        end
    else
        for _, name in ipairs(list) do
            local p = characterPart(model, name)
            if p then chosenPart, chosenPos = p, p.Position; break end
        end
    end
    if not chosenPart then
        -- Seated / streamed-out characters can temporarily lack limb parts;
        -- fall back to an occupant hitbox (NOT the seat itself, which would
        -- make shots hit the car hull and miss the seated player).
        local hitbox = occupantHitboxPart(model)
        if hitbox then
            chosenPart, chosenPos = hitbox, hitbox.Position
        elseif entry.Root and entry.Root.Parent then
            chosenPart = entry.Root
            chosenPos = entry.Root.Position + Vector3.new(0, 1.4, 0)
        elseif seat and seat.Parent then
            chosenPart = seat
            chosenPos = seat.Position + Vector3.new(0, 2.6, 0)
        else
            return nil
        end
    end
    -- Prediction (works for seated / in-vehicle targets by reading vehicle assembly velocity).
    if Config.Aim.Prediction then
        local t = math.clamp((tonumber(Config.Aim.PredictionTime) or 0) / 1000, 0, 0.5)
        if t > 0 then
            local vel = Vector3.zero
            if chosenPart and chosenPart.Parent then
                local okV, v = pcall(function() return chosenPart.AssemblyLinearVelocity end)
                if okV and typeof(v) == "Vector3" then vel = v end
            end
            if entry.Root and entry.Root.Parent then
                local okV, v = pcall(function() return entry.Root.AssemblyLinearVelocity end)
                if okV and typeof(v) == "Vector3" and v.Magnitude > vel.Magnitude then vel = v end
            end
            if seat and seat.Parent then
                local okV, v = pcall(function() return seat.AssemblyLinearVelocity end)
                if okV and typeof(v) == "Vector3" and v.Magnitude > vel.Magnitude then vel = v end
            end
            chosenPos += vel * t
        end
    end
    return chosenPart, chosenPos, seats, seat, entry.Vehicle
end

local function targetVisible(entry, aimPos, vehicle, localChar, localVehicle)
    if not Config.Aim.VisibleCheck then return true end
    -- Silent aim is a wallbang by design: requiring line of sight made it drop
    -- every target behind a wall or a parked car. Aimlock keeps the check.
    if Config.Aim.Silent then return true end
    if entry.Seated then return true end -- never reject in-vehicle targets because of vehicle geometry
    -- Mid-jump the camera/character offsets shift every frame and strict
    -- line-of-sight can drop the target for a frame; silent aim must keep working.
    if State.Airborne and Config.Aim.Silent then return true end
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local origin = cam.CFrame.Position
    local filter = {}
    if localChar then table.insert(filter, localChar) end
    if localVehicle and localVehicle ~= localChar then table.insert(filter, localVehicle) end
    -- Ignore anything parented to the camera (viewmodels, first-person arms).
    pcall(function()
        for _, child in ipairs(cam:GetChildren()) do
            if child:IsA("Instance") and not table.find(filter, child) then table.insert(filter, child) end
        end
    end)
    -- Silent aim shoots through vehicles, so cars must not block line of sight.
    if Config.Aim.Silent or Config.Rage.AutoFire or Config.Rage.Trigger then
        local vehParts = State.VehicleExcludes
        if vehParts then
            for i = 1, #vehParts do table.insert(filter, vehParts[i]) end
        end
    end
    -- The target itself is intentionally NOT filtered out: the ray must be
    -- allowed to hit the target's model, and only world geometry in front of
    -- it should count as blocking.
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = filter
    params.IgnoreWater = true
    pcall(function() params.RespectCanCollide = true end)
    local prev = State.SilentRayBypass
    State.SilentRayBypass = true
    local ok, result = pcall(function() return workspace:Raycast(origin, aimPos - origin, params) end)
    State.SilentRayBypass = prev
    if not ok or not result then return true end
    local hit = result.Instance
    if not hit then return true end
    if hit == entry.Model or hit:IsDescendantOf(entry.Model) then return true end
    -- Cars never block a silent shot: ignore every vehicle part, including a
    -- car that was just spawned and is not in the registry yet.
    if (Config.Aim.Silent or Config.Rage.AutoFire or Config.Rage.Trigger) and State.isVehiclePart and State.isVehiclePart(hit) then
        return true
    end
    -- Never treat the local player's own character/vehicle as a blocker.
    if localChar and (hit == localChar or hit:IsDescendantOf(localChar)) then return true end
    if localVehicle and (hit == localVehicle or hit:IsDescendantOf(localVehicle)) then return true end
    return false
end

-- Pick the aim part for an entry and verify line of sight. If the configured
-- part is hidden behind cover, fall back to the other body parts (like the
-- original script did) so a target peeking out with only a limb/torso stays
-- targetable instead of being dropped completely.
local function resolveAimTarget(entry, cam, center, localChar, lVehicle)
    local part, aimPos, seated, seat, vehicle = Aim.resolvePart(entry, cam, center)
    if not part or not aimPos then return nil end
    if targetVisible(entry, aimPos, vehicle, localChar, lVehicle) then
        return part, aimPos, seated, seat, vehicle
    end
    local model = entry.Model
    local tried = { [part] = true }
    for _, name in ipairs(AIM_CLOSEST) do
        local p = characterPart(model, name)
        if p and not tried[p] then
            tried[p] = true
            local pos = p.Position
            if Config.Aim.Prediction then
                local t = math.clamp((tonumber(Config.Aim.PredictionTime) or 0) / 1000, 0, 0.5)
                if t > 0 then
                    local okV, v = pcall(function() return p.AssemblyLinearVelocity end)
                    if okV and typeof(v) == "Vector3" then pos += v * t end
                end
            end
            if targetVisible(entry, pos, vehicle, localChar, lVehicle) then
                return p, pos, seated, seat, vehicle
            end
        end
    end
    return nil
end

local function localVehicleModel(localChar)
    if not localChar then return nil end
    local hum = localChar:FindFirstChildOfClass("Humanoid")
    if not hum then return nil end
    local okS, sit = pcall(function() return hum.Sit end)
    if not okS or not sit then return nil end
    local okP, seat = pcall(function() return hum.SeatPart end)
    if not okP or not seat then return nil end
    local anc = seat.Parent
    while anc and anc ~= workspace do
        if anc:IsA("Model") then return anc end
        anc = anc.Parent
    end
    return seat
end

local function collectTargetVehicleExcludes(list, vehicle, aimPart, targetModel)
    if not vehicle or vehicle == workspace then return end
    local function add(inst)
        if inst and inst ~= workspace and not table.find(list, inst) then table.insert(list, inst) end
    end
    local okA, isPart = pcall(function() return vehicle:IsA("BasePart") end)
    if okA and isPart then
        if vehicle ~= aimPart then add(vehicle) end
        return
    end
    local aimInside = false
    if aimPart then pcall(function() aimInside = aimPart == vehicle or aimPart:IsDescendantOf(vehicle) end) end
    local modelInside = false
    if targetModel and targetModel ~= vehicle then
        pcall(function() modelInside = targetModel:IsDescendantOf(vehicle) end)
    end
    if aimInside or modelInside then
        -- The target is parented inside the vehicle model: exclude the other
        -- parts only, never the target's own limbs.
        local okD, desc = pcall(function() return vehicle:GetDescendants() end)
        if okD and type(desc) == "table" then
            for _, d in ipairs(desc) do
                local okP, isPartD = pcall(function() return d:IsA("BasePart") end)
                if okP and isPartD then
                    local skip = d == aimPart
                    if not skip and targetModel then
                        local okT, inTarget = pcall(function() return d:IsDescendantOf(targetModel) end)
                        if okT and inTarget then skip = true end
                    end
                    if not skip then add(d) end
                end
            end
        end
    else
        add(vehicle)
    end
end

-- Vehicle registry: collects vehicle roots (whole models when possible, loose
-- parts for plain seats) so silent aim can shoot through cars. Excluding one
-- model instance is much cheaper and safer than excluding thousands of parts.
State.VehicleSeats = {}
State.VehicleExcludes = {}
State.VehicleSet = {}
State.VehicleRefreshAt = 0
State.VehicleScanStack = nil
State.VehicleRegistryStarted = false
local VEHICLE_NAME_WORDS = { "car", "vehicle", "truck", "van", "bus", "bike", "moto", "boat", "ship", "heli", "plane", "jet", "tank", "kart", "atv", "suv", "pickup", "sedan", "taxi", "coupe", "racer" }
local function vehiclePartAnchored(p)
    local ok, a = pcall(function() return p.Anchored end)
    return ok and a == true
end
local function isCharacterPart(p)
    if not p then return false end
    local anc = p
    for _ = 1, 6 do
        anc = anc.Parent
        if not anc or anc == workspace then break end
        if anc:IsA("Model") then
            local okH, h = pcall(function() return anc:FindFirstChildOfClass("Humanoid") end)
            if okH and h then return true end
            local okP, plr = pcall(function() return Players:GetPlayerFromCharacter(anc) end)
            if okP and plr then return true end
        end
    end
    return false
end
local function vehicleNameLike(model)
    if not model then return false end
    local name = string.lower(model.Name or "")
    for _, word in ipairs(VEHICLE_NAME_WORDS) do
        if string.find(name, word, 1, true) then return true end
    end
    return false
end
local function modelHasPlayerCharacter(model)
    if not model then return false end
    local okH, hum = pcall(function() return model:FindFirstChildWhichIsA("Humanoid", true) end)
    if not okH or not hum then return false end
    local cur = hum.Parent
    while cur and cur ~= workspace do
        if cur:IsA("Model") then
            local okP, plr = pcall(function() return Players:GetPlayerFromCharacter(cur) end)
            if okP and plr then return true end
        end
        if cur == model then break end
        cur = cur.Parent
    end
    return false
end
local function addVehicleRoot(inst, out, seen)
    if not inst or not inst.Parent or seen[inst] then return end
    local okP, isPart = pcall(function() return inst:IsA("BasePart") end)
    local okM, isModel = pcall(function() return inst:IsA("Model") end)
    if not (okP and isPart) and not (okM and isModel) then return end
    if isCharacterPart(inst) then return end
    if isModel and modelHasPlayerCharacter(inst) then return end
    seen[inst] = true
    out[#out + 1] = inst
end
local function addSeatVehicleParts(seat, out, seen)
    if not seat or not seat.Parent then return end
    local okVS, isVehicleSeat = pcall(function() return seat:IsA("VehicleSeat") end)
    isVehicleSeat = okVS and isVehicleSeat == true
    local model = nil
    local anc = seat.Parent
    while anc and anc ~= workspace do
        if anc:IsA("Model") then model = anc; break end
        anc = anc.Parent
    end
    if model and model ~= workspace and not isCharacterPart(model) then
        local okD, descCount = pcall(function() return #model:GetDescendants() end)
        local smallEnough = okD and descCount <= 900
        local looksVehicle = isVehicleSeat or vehicleNameLike(model)
        if not looksVehicle and smallEnough then
            local okV, vs = pcall(function() return model:FindFirstChildWhichIsA("VehicleSeat", true) end)
            looksVehicle = okV and vs ~= nil
        end
        if smallEnough and looksVehicle and not modelHasPlayerCharacter(model) then
            addVehicleRoot(model, out, seen)
            return
        end
    end
    -- Plain Seat or oversized / character-containing model: only the seat and
    -- its welded assembly parts.
    addVehicleRoot(seat, out, seen)
    local okC, conn = pcall(function() return seat:GetConnectedParts(true) end)
    if okC and type(conn) == "table" then
        for i = 1, math.min(#conn, 160) do
            local p = conn[i]
            if p ~= seat then
                local anchored = vehiclePartAnchored(p)
                if isVehicleSeat or not anchored then addVehicleRoot(p, out, seen) end
            end
        end
    end
end
local function isVehiclePart(part)
    if not part then return false end
    local set = State.VehicleSet
    if set and set[part] then return true end
    if isCharacterPart(part) then return false end
    local anc = part.Parent
    for _ = 1, 6 do
        if not anc or anc == workspace then break end
        if set and set[anc] then return true end
        anc = anc.Parent
    end
    -- Dynamic fallback for freshly spawned cars: same assembly as a VehicleSeat.
    local okC, conn = pcall(function() return part:GetConnectedParts(true) end)
    if okC and type(conn) == "table" then
        for i = 1, math.min(#conn, 120) do
            local c = conn[i]
            local okV, vs = pcall(function() return c:IsA("VehicleSeat") end)
            if okV and vs then return true end
        end
    end
    -- Compact ancestor model that directly owns a VehicleSeat. Direct-child
    -- lookup only: this runs inside line-of-sight checks, so it must stay cheap
    -- even when the ray hits a large map model.
    local model = part.Parent
    while model and model ~= workspace and not model:IsA("Model") do model = model.Parent end
    if model and model ~= workspace then
        if vehicleNameLike(model) then return true end
        local okVS, vs = pcall(function() return model:FindFirstChildWhichIsA("VehicleSeat", false) end)
        if okVS and vs then return true end
    end
    return false
end
State.isVehiclePart = isVehiclePart
local function ensureVehicleRegistry()
    if State.VehicleRegistryStarted then return end
    State.VehicleRegistryStarted = true
    State.VehicleScanStack = { workspace }
    Util.connect(workspace.DescendantAdded, function(inst)
        if not State.Alive then return end
        local cls = inst.ClassName
        if cls == "VehicleSeat" or cls == "Seat" then State.VehicleSeats[inst] = true end
    end)
end
function Aim.stepVehicleRegistry(now)
    ensureVehicleRegistry()
    local stack = State.VehicleScanStack
    if stack then
        local processed = 0
        while #stack > 0 and processed < 220 do
            local node = table.remove(stack)
            processed += 1
            if node ~= workspace then
                local cls = node.ClassName
                if cls == "VehicleSeat" or cls == "Seat" then State.VehicleSeats[node] = true end
            end
            local okC, children = pcall(function() return node:GetChildren() end)
            if okC and type(children) == "table" then
                for i = 1, #children do stack[#stack + 1] = children[i] end
            end
        end
        if #stack == 0 then State.VehicleScanStack = nil end
    end
    if now < (State.VehicleRefreshAt or 0) then return end
    State.VehicleRefreshAt = now + 0.5
    local out, seen = {}, {}
    local MAX_VEHICLE_ROOTS = 160
    local function addSeatOrVehicle(seatOrModel)
        if not seatOrModel or not seatOrModel.Parent or #out >= MAX_VEHICLE_ROOTS then return end
        local okP, isPart = pcall(function() return seatOrModel:IsA("BasePart") end)
        if okP and isPart then
            pcall(addSeatVehicleParts, seatOrModel, out, seen)
        else
            pcall(addVehicleRoot, seatOrModel, out, seen)
        end
    end
    -- Occupied vehicles first so moving cars always make the exclude list.
    for _, entry in ipairs(State.PlayerList) do
        if #out >= MAX_VEHICLE_ROOTS then break end
        local sp = entry.SeatPart
        if sp and sp.Parent and not seen[sp] then
            pcall(addSeatVehicleParts, sp, out, seen)
        elseif entry.Vehicle and entry.Vehicle.Parent then
            addSeatOrVehicle(entry.Vehicle)
        end
    end
    local localChar = Util.getLocalCharacter()
    local localVeh = localVehicleModel(localChar)
    if localVeh and localVeh.Parent and #out < MAX_VEHICLE_ROOTS then addSeatOrVehicle(localVeh) end
    local seats = State.VehicleSeats
    for seat in pairs(seats) do
        if not seat.Parent then
            seats[seat] = nil
        elseif #out < MAX_VEHICLE_ROOTS and not seen[seat] then
            pcall(addSeatVehicleParts, seat, out, seen)
        end
    end
    State.VehicleExcludes = out
    local set = State.VehicleSet
    if not set then set = {}; State.VehicleSet = set end
    table.clear(set)
    for i = 1, #out do set[out[i]] = true end
end

function Aim.isTargetEntry(entry)
    return entry and entry.Model and entry.Model:IsDescendantOf(workspace) and entry.Humanoid and entry.Humanoid.Health > 0 and entry.Root and entry.Root.Parent
end

function Aim.roleAllowed(role)
    if role == "Police" then return Config.Aim.Police end
    if role == "Criminal" then return Config.Aim.Criminals end
    return Config.Aim.Peaceful
end

local function targetKnocked(hum)
    if not Config.Aim.NoKnockout then return false end
    if hum.PlatformStand then return true end
    local ok, st = pcall(function() return hum:GetState() end)
    return ok and st == Enum.HumanoidStateType.Physics
end

local TARGET_CACHE_TTL = 0.08
function Aim.findBestTarget(cam, center, radius)
    if radius <= 0 then return nil end
    local now = os.clock()
    local localRoot = Util.getLocalRoot()
    local localHum = Util.getLocalHumanoid()
    if not localRoot or not localHum then return nil end
    local localPos = localRoot.Position
    local localChar = Util.getLocalCharacter()
    local lVehicle = localVehicleModel(localChar)
    local maxDist = Config.Aim.MaxDistance

    -- Sticky target: keep the current target until the cache expires or it
    -- becomes invalid, but refresh its position every frame so aimlock stays
    -- smooth and silent aim tracks moving / in-vehicle targets accurately.
    local cached = State.Target
    if cached and now < (State.TargetValidAt or 0) and Aim.isTargetEntry(cached) then
        local hum = cached.Humanoid
        if Aim.roleAllowed(cached.Role or "Peaceful") and hum.Health > 0 and not targetKnocked(hum) then
            local dist = (cached.Root.Position - localPos).Magnitude
            if dist <= maxDist then
                local part, aimPos, seated, seat, vehicle = resolveAimTarget(cached, cam, center, localChar, lVehicle)
                if part and aimPos then
                    local sp, on = cam:WorldToViewportPoint(aimPos)
                    if on and sp.Z > 0 then
                        local screen = Vector2.new(sp.X, sp.Y)
                        local screenDist = (screen - center).Magnitude
                        if screenDist <= radius then
                            State.TargetVehicle = vehicle
                            State.TargetScreen, State.TargetDist = screen, dist
                            return cached, part, aimPos, screenDist, seated, screen, dist
                        end
                    end
                end
            end
        end
        State.TargetValidAt = 0
    end

    State.TargetValidAt = now + TARGET_CACHE_TTL
    local bestEntry, bestPart, bestPos, bestScreen, bestDist, bestScreenDist, bestSeated, bestVehicle = nil, nil, nil, nil, nil, nil, nil, nil
    local bestScore = math.huge
    local priority = Config.Aim.Priority
    for _, entry in ipairs(State.PlayerList) do
        local skip = not Aim.isTargetEntry(entry)
        local role = entry.Role or "Peaceful"
        if not skip and not Aim.roleAllowed(role) then skip = true end
        local dist, hum
        if not skip then
            hum = entry.Humanoid
            if hum.Health <= 0 or targetKnocked(hum) then skip = true end
        end
        if not skip then
            dist = (entry.Root.Position - localPos).Magnitude
            if dist > maxDist then skip = true end
        end
        if not skip then
            local part, aimPos, seated, seat, vehicle = resolveAimTarget(entry, cam, center, localChar, lVehicle)
            if part and aimPos then
                local sp, on = cam:WorldToViewportPoint(aimPos)
                if on and sp.Z > 0 then
                    local screen = Vector2.new(sp.X, sp.Y)
                    local screenDist = (screen - center).Magnitude
                    if screenDist <= radius then
                        local score
                        if priority == "Distance" then score = dist
                        elseif priority == "Low HP" then score = hum.Health
                        else score = screenDist end
                        if score < bestScore then
                            bestScore = score
                            bestEntry, bestPart, bestPos, bestScreen, bestDist, bestScreenDist, bestSeated, bestVehicle = entry, part, aimPos, screen, dist, screenDist, seated, vehicle
                        end
                    end
                end
            end
        end
    end
    State.TargetVehicle = bestVehicle
    State.TargetScreen, State.TargetDist = bestScreen, bestDist
    return bestEntry, bestPart, bestPos, bestScreenDist, bestSeated, bestScreen, bestDist
end

State.SilentRestoreCam = nil
State.SilentRestoreCF = nil
State.SilentFlashToken = 0
function State.SilentRestore()
    -- Silent aim no longer moves the camera: moving it made the camera drift
    -- and vehicles whose steering reads the camera could flip. Shots are
    -- redirected by the mouse / raycast hooks instead.
    State.SilentRestoreCam, State.SilentRestoreCF = nil, nil
    State.SilentFlashToken = (State.SilentFlashToken or 0) + 1
    State.NoRecoilLastCF = nil
end
-- Opens the redirect window for a shot. The camera is deliberately left
-- untouched so the view stays stable and sitting in a car can never spin it.
function State.SilentFlash(keepCamera)
    if not State.Alive then return false end
    local part, pos = State.SilentPart, State.SilentPos
    if not part or not part.Parent or not pos then return false end
    local now = os.clock()
    State.RedirectUntil = math.max(State.RedirectUntil or 0, now + 0.18)
    return true
end

local function updateHighlight(entry)
    local aim = Config.Aim
    local hasTarget = entry and entry.Model and entry.Model.Parent and aim.HighlightTarget
    local hl = State.Highlight
    if hl and not hl.Parent then
        State.Highlight, hl = nil, nil
    end
    if not hl and hasTarget then
        local ok, inst = pcall(function() return Instance.new("Highlight") end)
        if ok and inst then
            hl = inst
            hl.Name = "RWEESNE_TargetHighlight"
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.FillTransparency = 0.72
            hl.OutlineTransparency = 0
            pcall(function() hl.Parent = workspace end)
            State.Highlight = hl
        end
    end
    if not hl then return end
    if hasTarget then
        local ok = pcall(function()
            hl.Adornee = entry.Model
            hl.FillColor = aim.TargetColor
            hl.OutlineColor = Util.lighten(aim.TargetColor, 0.35)
            hl.Enabled = true
        end)
        if not ok then pcall(function() hl.Enabled = false; hl.Adornee = nil end) end
    else
        pcall(function()
            hl.Enabled = false
            hl.Adornee = nil
        end)
    end
end

local function updateCrosshairHud(cam, center, hasTarget)
    local hud = State.Hud
    if not hud or not hud.Built or not hud.FovRing or not hud.FovRing.Parent then
        Aim.initHud()
        hud = State.Hud
        if not hud or not hud.Built or not hud.FovRing or not hud.FovRing.Parent then return end
    end
    local aim = Config.Aim
    local rage = Config.Rage
    local hide = State.MenuOpen or Util.isTyping()
    local any = (aim.Enabled or aim.Silent or rage.Trigger or rage.AutoFire)
    local fovOn = aim.ShowFov and (aim.Enabled or aim.Silent or rage.AutoFire) and not hide
    -- Always assign visibility instead of relying on a cached flag: another
    -- overlay rebuild or hidden frame must never leave the ring stuck invisible.
    if hud.LastFovOn ~= fovOn then
        hud.LastFovOn = fovOn
    end
    if hud.FovRing.Visible ~= fovOn then
        hud.FovRing.Visible = fovOn
    end
    if fovOn then
        local r = math.clamp(tonumber(aim.Fov) or 180, 20, 2000)
        local cx, cy = center.X, center.Y
        if hud.LastFovR ~= r then
            hud.LastFovR = r
            hud.FovRing.Size = UDim2.fromOffset(r * 2, r * 2)
        end
        if hud.LastFovX ~= cx or hud.LastFovY ~= cy then
            hud.LastFovX, hud.LastFovY = cx, cy
            hud.FovRing.Position = UDim2.fromOffset(cx, cy)
        end
        local tc = aim.TargetColor
        if hud.LastFovColor ~= tc then
            hud.LastFovColor = tc
            hud.FovStroke.Color = tc
            if hud.FovStroke.Transparency ~= 0.5 then hud.FovStroke.Transparency = 0.5 end
            if hud.FovStroke.Thickness ~= 1.5 then hud.FovStroke.Thickness = 1.5 end
        end
    end
    local crossOn = aim.Crosshair and not hide
    if hud.LastCrossOn ~= crossOn then
        hud.LastCrossOn = crossOn
    end
    if hud.Crosshair.Visible ~= crossOn then
        hud.Crosshair.Visible = crossOn
    end
    if crossOn then
        if hud.LastCrossX ~= center.X or hud.LastCrossY ~= center.Y then
            hud.LastCrossX, hud.LastCrossY = center.X, center.Y
            hud.Crosshair.Position = UDim2.fromOffset(center.X, center.Y)
        end
        if hud.LastStyle ~= aim.CrosshairStyle then layoutCrosshair(aim.CrosshairStyle) end
        local color = aim.CrosshairColor
        if hud.LastCrossColor ~= color then
            hud.LastCrossColor = color
            for _, piece in pairs(hud.Pieces) do
                piece.BackgroundColor3 = color
            end
            hud.Dot.BackgroundColor3 = color
            hud.RingStroke.Color = color
        end
    end
    local infoOn = aim.ShowMeters and hasTarget and State.Target and not hide and any
    if hud.LastInfoOn ~= infoOn then
        hud.LastInfoOn = infoOn
        hud.Info.Visible = infoOn
    end
    if infoOn then
        local e = State.Target
        local role = e.Role or "Peaceful"
        local txt = string.format("%s: %s  •  %dm  •  %s", Locale.t("hud.target"), tostring(e.Name), math.floor((State.TargetDist or 0) + 0.5), Entities.roleLocale(role))
        if e.Seated then txt = txt .. "  •  " .. Locale.t("hud.vehicle") end
        if hud.LastInfoText ~= txt then
            hud.LastInfoText = txt
            hud.Info.Text = txt
        end
        local iy = center.Y + 42
        if hud.LastInfoX ~= center.X or hud.LastInfoY ~= iy then
            hud.LastInfoX, hud.LastInfoY = center.X, iy
            hud.Info.Position = UDim2.fromOffset(center.X, iy)
        end
        local ic = Util.lighten(aim.TargetColor, 0.55)
        if hud.LastInfoColor ~= ic then
            hud.LastInfoColor = ic
            hud.Info.TextColor3 = ic
        end
    end
end

-- Silent aim target memory: keeps the last valid aim point for a short window so
-- a single lost frame (jump, camera bob, target briefly leaving the FOV circle)
-- cannot break shot redirection mid-air.
function Aim.setSilentTarget(part, pos)
    State.SilentPart, State.SilentPos, State.SilentPartValid = part, pos, true
    State.SilentHoldPart, State.SilentHoldPos = part, pos
    State.SilentHoldUntil = os.clock() + 0.35
end
function Aim.clearSilentTarget()
    State.SilentPart, State.SilentPos, State.SilentPartValid = nil, nil, false
    State.SilentHoldPart, State.SilentHoldPos, State.SilentHoldUntil = nil, nil, 0
end
function Aim.holdSilentTarget()
    local part, pos = State.SilentHoldPart, State.SilentHoldPos
    if part and pos and part.Parent and os.clock() < (State.SilentHoldUntil or 0) then
        State.SilentPart, State.SilentPos, State.SilentPartValid = part, pos, true
        return true
    end
    State.SilentPart, State.SilentPos, State.SilentPartValid = nil, nil, false
    State.SilentHoldPart, State.SilentHoldPos, State.SilentHoldUntil = nil, nil, 0
    return false
end

function Aim.update(dt)
    Aim.initHud()
    local cam = workspace.CurrentCamera
    local hud = State.Hud
    local viewport = cam and cam.ViewportSize
    if not viewport or viewport.X <= 0 or viewport.Y <= 0 then
        viewport = Vector2.new(1920, 1080)
    end
    local center = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
    -- Airborne flag: used by the visibility raycast to stay permissive while the
    -- local character is jumping (camera/character offsets change every frame).
    local localHum = Util.getLocalHumanoid()
    if localHum then
        local okState, hState = pcall(function() return localHum:GetState() end)
        State.Airborne = okState and (hState == Enum.HumanoidStateType.Jumping or hState == Enum.HumanoidStateType.Freefall) or false
    else
        State.Airborne = false
    end
    if not cam then
        State.Target = nil
        State.TargetVehicle = nil
        Aim.clearSilentTarget()
        State.HookCamCF = nil
        updateCrosshairHud(cam, center, false)
        return
    end
    local camCF = cam.CFrame
    State.HookCamCF = camCF
    State.TypingCached = Util.isTyping()
    if Aim.stepVehicleRegistry then pcall(Aim.stepVehicleRegistry, os.clock()) end
    local hookExcludes = State.HookExcludes
    if not hookExcludes then hookExcludes = {}; State.HookExcludes = hookExcludes end
    table.clear(hookExcludes)
    if State.Hooks and State.Hooks.Installed then
        local hookLocalChar = Util.getLocalCharacter()
        if hookLocalChar then hookExcludes[#hookExcludes + 1] = hookLocalChar end
        local hookLocalVeh = localVehicleModel(hookLocalChar)
        if hookLocalVeh and hookLocalVeh ~= hookLocalChar then hookExcludes[#hookExcludes + 1] = hookLocalVeh end
        -- Do NOT exclude target vehicles from redirected shot rays. RobRush's
        -- CombatClient detects car hits via CarHit.carOf(instance) and runs
        -- CarHit.cast to validate/penetrate the vehicle (occupant check or
        -- through-car recast). Excluding every car made our redirected ray skip
        -- the car and report a direct body hit with no CarHit metadata, which
        -- the server rejected for players sitting in vehicles.
    end
    if State.MenuOpen or State.TypingCached then
        State.Target, State.TargetPart, State.TargetPos, State.TargetDist, State.TargetScreenDist, State.TargetSeated = nil, nil, nil, nil, nil, nil
        State.TargetVehicle, State.TargetValidAt = nil, 0
        Aim.clearSilentTarget()
        State.HookTargetVeh, State.HookTargetModel, State.HookTargetPart, State.HookTargetExcludes = nil, nil, nil, nil
        updateHighlight(nil)
        updateCrosshairHud(cam, center, false)
        return
    end
    local aim, rage = Config.Aim, Config.Rage
    local any = (aim.Enabled or aim.Silent or rage.AutoFire or rage.Trigger)
    if not any then
        State.Target, State.TargetPart, State.TargetPos, State.TargetDist, State.TargetScreenDist, State.TargetSeated = nil, nil, nil, nil, nil, nil
        State.TargetVehicle = nil
        Aim.clearSilentTarget()
        State.HookTargetVeh, State.HookTargetModel, State.HookTargetPart, State.HookTargetExcludes = nil, nil, nil, nil
        State.TargetValidAt = 0
        updateHighlight(nil)
        updateCrosshairHud(cam, center, false)
        return
    end
    local radius = 0
    if aim.Enabled or aim.Silent or rage.AutoFire then
        radius = math.max(radius, tonumber(aim.Fov) or 180)
    end
    if rage.Trigger then
        radius = math.max(radius, tonumber(rage.TriggerRadius) or 28)
    end
    local entry, part, pos, screenDist, seated, screen, dist = Aim.findBestTarget(cam, center, radius)
    if entry and part and pos and part.Parent then
        -- Refresh target data; part/pos are already current for this frame.
        State.Target, State.TargetPart, State.TargetPos = entry, part, pos
        State.TargetScreenDist, State.TargetDist, State.TargetSeated = screenDist or 0, dist or 0, seated and true or false
        if not screen or not dist then
            local sp = cam:WorldToViewportPoint(pos)
            State.TargetScreenDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
            State.TargetDist = (entry.Root.Position - (Util.getLocalRoot() and Util.getLocalRoot().Position or Vector3.zero)).Magnitude
        end
        Aim.setSilentTarget(part, pos)
        if State.HitFeedback then pcall(State.HitFeedback.noteTarget, entry) end
        -- Target vehicles are intentionally not excluded: the game's own
        -- CarHit module must see the car body hit so it can resolve occupants
        -- and through-car shots (see comment above hookExcludes).
        if State.HookTargetExcludes then
            State.HookTargetVeh, State.HookTargetModel, State.HookTargetPart, State.HookTargetExcludes = nil, nil, nil, nil
        end
        updateHighlight(entry)
        updateCrosshairHud(cam, center, true)
    else
        State.Target, State.TargetPart, State.TargetPos, State.TargetDist, State.TargetScreenDist, State.TargetSeated = nil, nil, nil, nil, nil, nil
        State.TargetVehicle = nil
        Aim.holdSilentTarget()
        State.HookTargetVeh, State.HookTargetModel, State.HookTargetPart, State.HookTargetExcludes = nil, nil, nil, nil
        updateHighlight(nil)
        updateCrosshairHud(cam, center, false)
    end
end


return Aim, getPlayerMouse, localVehicleModel
end)();
