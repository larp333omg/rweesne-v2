-- ============================================================================
-- MODULE: features/10_combat.lua
-- Хуки silent aim, боевые циклы (auto fire, rapid fire, trigger, no recoil, spin, aimlock), движение и камера.
-- ============================================================================
local Hooks, Combat = (function()
-- ============================================================================
-- SILENT AIM HOOKS + COMBAT LOOPS + MOVEMENT / CAMERA
-- ============================================================================
local Hooks = { Installed = false }
State.SilentRayBypass = false
State.SilentPartValid = false
State.TypingCached = false
State.HookCamCF = nil
State.HookExcludes = {}
State.RedirectUntil = 0
State.LastFireStamp = 0
State.MouseDown = false

local Combat = {}
State.Combat = Combat

local function hasActiveWeapon()
    if not State.Alive then return false end
    local char = Util.getLocalCharacter()
    if not char then return false end
    if char:FindFirstChildOfClass("Tool") then return true end
    -- ROB RUN may render the equipped first-person weapon as a camera child
    -- without a classic Tool; treat that viewmodel as an equipped weapon too.
    local cam = workspace.CurrentCamera
    if cam and cam:FindFirstChild("RRWeaponVisuals") then return true end
    local named = workspace:FindFirstChild("Camera")
    return named ~= nil and named:FindFirstChild("RRWeaponVisuals") ~= nil
end

-- The workspace __namecall hook must stay 100% pure Lua until oldNamecall is
-- invoked: ANY Instance method call (FindFirstChild, IsA, UIS:IsMouseButtonPressed,
-- etc.) inside it overwrites getnamecallmethod() and makes oldNamecall execute
-- the wrong method, erroring the game's camera/weapon scripts. Cache everything
-- the hook needs once per frame outside of it.
State.HookCache = {
    Weapon = false,
    MouseHeld = false,
    HandlePos = nil,
    SeatPos = nil,
    SelfPositions = {},
}
local function refreshHookCache()
    local cache = State.HookCache
    if not cache then return end
    cache.Weapon = hasActiveWeapon()
    local held = false
    pcall(function()
        held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) == true
    end)
    cache.MouseHeld = held
    cache.HandlePos, cache.SeatPos = nil, nil
    local positions = cache.SelfPositions
    if not positions then positions = {}; cache.SelfPositions = positions end
    table.clear(positions)
    local char = Util.getLocalCharacter()
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    local handle = tool and tool:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then cache.HandlePos = handle.Position end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            local s = hum.SeatPart
            if s and s:IsA("BasePart") then cache.SeatPos = s.Position end
        end)
    end
    for _, name in ipairs({ "HumanoidRootPart", "Head", "UpperTorso", "Torso" }) do
        local body = char:FindFirstChild(name)
        if body and body:IsA("BasePart") then
            positions[#positions + 1] = body.Position
        end
    end
end

function Combat.firingNow()
    if not State.Alive then return false end
    if not hasActiveWeapon() then return false end
    local now = os.clock()
    if State.MouseDown and not State.MenuOpen then return true end
    return (now - (State.LastFireStamp or 0)) <= 0.2
end

function Hooks.needed()
    local aim, rage = Config.Aim, Config.Rage
    return aim.Silent == true or rage.NoSpread == true or rage.AutoFire == true or rage.Trigger == true or rage.RapidFire == true
end

function Hooks.install()
    if Hooks.Installed then return true end
    refreshHookCache()
    -- The mouse object can be missing in some executors; the workspace
    -- namecall hook (raycasts / camera rays) is still installed without it.
    local mouse = getPlayerMouse()
    local oldNamecall
    local hookCache = State.HookCache
    local function hookFiringNow()
        if not State.Alive or State.MenuOpen or State.TypingCached then return false end
        if not hookCache.Weapon then return false end
        if State.MouseDown or hookCache.MouseHeld then return true end
        local now = os.clock()
        if now <= (State.RedirectUntil or 0) then return true end
        if (now - (State.LastFireStamp or 0)) <= 0.15 then return true end
        if (now - (State.LastToolActivate or 0)) <= 0.2 then return true end
        return false
    end
    local function hookSilentReady()
        if not State.Alive or State.MenuOpen or not State.SilentPartValid or State.TypingCached then return false end
        if not hookCache.Weapon then return false end
        local part, pos = State.SilentPart, State.SilentPos
        if not part or not pos or not part.Parent then return false end
        if Config.Aim.Silent == true then
            -- Only redirect while the player is actually firing: always-on
            -- redirection hijacked camera-collision rays, vehicle probes and
            -- interaction raycasts, which is what broke movement and cars.
            return hookFiringNow()
        end
        -- AutoFire / Trigger / RapidFire with Silent off only gets the short
        -- window Combat.click opens for its own shots.
        local now = os.clock()
        return now <= (State.RedirectUntil or 0)
    end
    local function hookNoSpreadReady()
        if not State.Alive or State.MenuOpen or State.TypingCached or not Config.Rage.NoSpread then return false end
        if not hookCache.Weapon then return false end
        if State.MouseDown or hookCache.MouseHeld then return true end
        return (os.clock() - (State.LastFireStamp or 0)) <= 0.2
    end
    local function liveCamCF()
        local cam = workspace.CurrentCamera
        local cf = cam and cam.CFrame
        if cf then return cf end
        return State.HookCamCF
    end
    -- Pure Lua / RaycastParams helpers: no namecalls at all here (not even
    -- Vector3:Dot, which is a namecall too!), because the outer
    -- workspace:Method() call relies on the active namecall method staying
    -- untouched until oldNamecall is invoked. Using Vector3:Dot before
    -- oldNamecall made every redirected shot raycast fail with
    -- "Dot is not a valid member of Workspace", which aborted fire() before
    -- Combat:FireServer("shoot", ...) and made the weapon stop shooting.
    local function dot3(a, b)
        return a.X * b.X + a.Y * b.Y + a.Z * b.Z
    end
    local function hookFilterList(current)
        local list = {}
        if type(current) == "table" then
            for i = 1, #current do
                local inst = current[i]
                if inst then list[#list + 1] = inst end
            end
        end
        local extra = State.HookExcludes
        if type(extra) == "table" then
            -- No table.find dedupe here: the vehicle list can hold hundreds of
            -- parts and this runs on every redirected shot raycast.
            for i = 1, #extra do
                local inst = extra[i]
                if inst then list[#list + 1] = inst end
            end
        end
        return list
    end
    local function hookRedirectParams(params)
        if params == nil then
            local created = RaycastParams.new()
            created.FilterType = Enum.RaycastFilterType.Exclude
            created.IgnoreWater = true
            created.FilterDescendantsInstances = hookFilterList(nil)
            return created
        end
        if typeof(params) ~= "RaycastParams" then return params end
        local okMode, mode = pcall(function() return params.FilterType end)
        if not okMode or mode ~= Enum.RaycastFilterType.Exclude then return params end
        local okGet, current = pcall(function() return params.FilterDescendantsInstances end)
        local copy = RaycastParams.new()
        copy.FilterType = Enum.RaycastFilterType.Exclude
        local okWater, water = pcall(function() return params.IgnoreWater end)
        if okWater then copy.IgnoreWater = water end
        local okGroup, group = pcall(function() return params.CollisionGroup end)
        if okGroup and group then copy.CollisionGroup = group end
        local okResp, resp = pcall(function() return params.RespectCanCollide end)
        if okResp then pcall(function() copy.RespectCanCollide = resp end) end
        copy.FilterDescendantsInstances = hookFilterList((okGet and type(current) == "table") and current or nil)
        return copy
    end
    local function hookExtendIgnore(ignore)
        if type(ignore) ~= "table" then return ignore end
        return hookFilterList(ignore)
    end
    -- RobRush's CarHit.cast runs an Include-filter raycast against the
    -- occupant's non-root parts after the primary ray hits a vehicle. That ray
    -- is short (ends at the car hull, often < 64 studs) and starts at the car
    -- entry point, so the normal shot-origin checks reject it. While silent aim
    -- is firing, redirect any Include raycast whose filter list contains our
    -- silent target part straight to SilentPos so seated targets are resolved as
    -- "person" hits through the game's own vehicle penetration logic.
    local function hookOccupantRay(params)
        if not State.SilentPartValid or not State.SilentPos then return false end
        local part = State.SilentPart
        if not part or not part.Parent then return false end
        if typeof(params) ~= "RaycastParams" then return false end
        local okMode, mode = pcall(function() return params.FilterType end)
        if not okMode or mode ~= Enum.RaycastFilterType.Include then return false end
        local okGet, list = pcall(function() return params.FilterDescendantsInstances end)
        if not okGet or type(list) ~= "table" then return false end
        for i = 1, #list do
            if list[i] == part then return true end
        end
        return false
    end
    -- Only redirect rays that genuinely look like weapon shots. Camera-collision
    -- probes, movement rays, vehicle probes and interaction casts must never be
    -- hijacked: feeding them a shot direction makes the game camera drift/fly.
    local function hookShotOrigin(origin, direction, silentOn)
        if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then return false end
        local mag = direction.Magnitude
        -- Weapon hitscan rays always cast far. Short casts are camera collision,
        -- interaction, footstep/ground and vehicle suspension probes; redirecting
        -- those is what made the camera jump/drift while shooting.
        if mag < 64 then return false end
        local camCF = liveCamCF()
        if not camCF then return false end
        local dirUnit = direction / mag
        local camPos = camCF.Position
        local camLook = camCF.LookVector
        local atTarget = false
        if silentOn and State.SilentPartValid and State.SilentPos then
            local toTarget = State.SilentPos - origin
            local targetDist = toTarget.Magnitude
            if targetDist > 0.05 and dot3(dirUnit, toTarget / targetDist) > 0.85 then atTarget = true end
        end
        local cache = State.HookCache
        local selfPositions = cache and cache.SelfPositions
        local nearBody = false
        if selfPositions then
            -- Never redirect casts aimed straight at the local character: those
            -- are camera occlusion/third-person probes, not shots. At the same
            -- time remember whether the cast starts at the weapon/character.
            for i = 1, #selfPositions do
                local toSelf = selfPositions[i] - origin
                local d = toSelf.Magnitude
                if d <= 8 then nearBody = true end
                if d > 0.1 and d < 55 and dot3(dirUnit, toSelf / d) > 0.9 then return false end
            end
        end
        local handlePos = cache and cache.HandlePos
        local seatPos = cache and cache.SeatPos
        -- Same for casts aimed at the vehicle the player is sitting in; in-car
        -- camera collision probes are frequent and must stay untouched.
        if seatPos then
            local toSeat = seatPos - origin
            local d = toSeat.Magnitude
            if d > 0.1 and d < 55 and dot3(dirUnit, toSeat / d) > 0.9 then return false end
        end
        local nearHandle = handlePos ~= nil and (origin - handlePos).Magnitude <= 8 or false
        local nearSeat = seatPos ~= nil and (origin - seatPos).Magnitude <= 20 or false
        local camDist = (origin - camPos).Magnitude
        local nearCam = camDist <= 10
        -- Never redirect raycasts that do not originate at a real weapon, body
        -- or camera position. Otherwise NPC/camera/world probes aimed near the
        -- target while LMB is held were hijacked and made the view drift.
        -- Hip-fire (without aiming down sights) uses the normal third-person
        -- camera up to 18+ studs behind the character, while the shot raycast
        -- starts at the shoulder/weapon near the body; accepting only nearCam
        -- made No Spread and Silent Aim work only while zoomed/ADS.
        if not (nearCam or nearBody or nearHandle or nearSeat) then return false end
        -- A silent-aim shot ray whose original trajectory already points toward
        -- the target is accepted from any plausible weapon origin.
        if atTarget then return true end
        local lookDot = dot3(dirUnit, camLook)
        -- No-spread only affects rays that already travel along the camera aim
        -- (spread). Anything further off-axis is a game/camera probe; without
        -- this, redirecting a probe to camera look made the camera swing.
        local minDot = silentOn and 0.85 or 0.985
        if lookDot < minDot then return false end
        -- Steep downward rays are footstep/ground probes, never weapon shots.
        if dirUnit.Y < -0.85 then return false end
        return true
    end
    local function newNamecall(self, ...)
        -- Fast path: almost every namecall in the game targets other instances.
        -- Return immediately without reading getnamecallmethod() or touching any
        -- other Instance method so the outer namecall context stays intact.
        if self ~= workspace then
            return oldNamecall(self, ...)
        end
        if State.SilentRayBypass then
            return oldNamecall(self, ...)
        end
        local method = getnamecallmethod()
        -- Camera:ViewportPointToRay / ScreenPointToRay are never hooked, and
        -- Mouse.Hit/Target/UnitRay are left completely untouched: game camera
        -- and viewmodel controllers read them every frame, so overriding them
        -- made the camera fly away during shooting. ROB RUN computes bullets
        -- from the cursor camera ray + workspace raycast, which is redirected
        -- below only when it is clearly a long-range weapon shot.
        if method ~= "Raycast" and method ~= "FindPartOnRay" and method ~= "FindPartOnRayWithIgnoreList"
            and method ~= "FindPartOnRayWithWhitelist" and method ~= "Spherecast" and method ~= "Blockcast" then
            return oldNamecall(self, ...)
        end
        local silent = hookSilentReady()
        local spread = (not silent) and hookNoSpreadReady()
        if not silent and not spread then return oldNamecall(self, ...) end
        local camCF = liveCamCF()
        if not camCF then return oldNamecall(self, ...) end
        local args = table.pack(...)
        local ok, computed = pcall(function()
            local first = args[1]
            if method == "Raycast" or method == "Spherecast" then
                if typeof(first) ~= "Vector3" then return nil end
                if method == "Raycast" then
                    local direction, params = args[2], args[3]
                    if typeof(direction) ~= "Vector3" then return nil end
                    if silent and hookOccupantRay(params) then
                        return table.pack(first, State.SilentPos - first, params)
                    end
                    if not hookShotOrigin(first, direction, silent) then return nil end
                    if silent then
                        return table.pack(first, State.SilentPos - first, hookRedirectParams(params))
                    end
                    return table.pack(first, camCF.LookVector * direction.Magnitude, params)
                end
                local radius, direction, params = args[2], args[3], args[4]
                if typeof(radius) ~= "number" or typeof(direction) ~= "Vector3" or not hookShotOrigin(first, direction, silent) then return nil end
                if silent then
                    return table.pack(first, radius, State.SilentPos - first, hookRedirectParams(params))
                end
                return table.pack(first, radius, camCF.LookVector * direction.Magnitude, params)
            elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
                if typeof(first) ~= "Ray" or not hookShotOrigin(first.Origin, first.Direction, silent) then return nil end
                local newRay
                if silent then
                    newRay = Ray.new(first.Origin, State.SilentPos - first.Origin)
                else
                    newRay = Ray.new(first.Origin, camCF.LookVector * first.Direction.Magnitude)
                end
                local out = { newRay }
                for i = 2, args.n do out[#out + 1] = args[i] end
                if silent and method == "FindPartOnRayWithIgnoreList" and type(out[2]) == "table" then
                    out[2] = hookExtendIgnore(out[2])
                end
                return table.pack(table.unpack(out, 1, #out))
            elseif method == "Blockcast" then
                if typeof(first) ~= "CFrame" then return nil end
                local size, direction, params = args[2], args[3], args[4]
                if typeof(size) ~= "Vector3" or typeof(direction) ~= "Vector3" then return nil end
                local origin = first.Position
                if not hookShotOrigin(origin, direction, silent) then return nil end
                if silent then
                    return table.pack(first, size, State.SilentPos - origin, hookRedirectParams(params))
                end
                return table.pack(first, size, camCF.LookVector * direction.Magnitude, params)
            end
            return nil
        end)
        if ok and type(computed) == "table" and computed.n and computed.n > 0 then
            return oldNamecall(self, table.unpack(computed, 1, computed.n))
        end
        return oldNamecall(self, ...)
    end

    local patched = {}
    local function rawMeta(obj)
        if type(getrawmetatable) ~= "function" then return nil end
        local ok, mt = pcall(getrawmetatable, obj)
        if ok and type(mt) == "table" then return mt end
        return nil
    end
    local function rawAssign(mt, key, fn, old)
        if type(setreadonly) == "function" then pcall(setreadonly, mt, false) end
        local okSet = pcall(function() mt[key] = fn end)
        local okV, now = pcall(rawget, mt, key)
        if type(setreadonly) == "function" then pcall(setreadonly, mt, true) end
        if okSet and ((not okV) or now == fn) then
            table.insert(patched, { Mt = mt, Key = key, Old = old })
            return true
        end
        return false
    end
    local namecallOk = false

    -- __namecall only (workspace:Raycast / legacy ray methods). Mouse
    -- properties are intentionally NOT hooked: changing Mouse.Hit/Target/
    -- UnitRay while firing made custom camera/viewmodel code fly away.
    local mouseMt = mouse and rawMeta(mouse) or nil
    if type(getnamecallmethod) == "function" then
        local function tryNamecallOn(mt)
            if not mt then return false end
            local okOld, old = pcall(rawget, mt, "__namecall")
            if okOld and type(old) == "function" and old ~= newNamecall then
                oldNamecall = old
                if rawAssign(mt, "__namecall", newNamecall, old) then return true end
            end
            return false
        end
        if mouseMt then namecallOk = tryNamecallOn(mouseMt) end
        if not namecallOk then
            local wsMt = rawMeta(workspace)
            if wsMt and wsMt ~= mouseMt then namecallOk = tryNamecallOn(wsMt) end
        end
        if not namecallOk and type(hookmetamethod) == "function" then
            local okH, orig = pcall(hookmetamethod, workspace, "__namecall", newNamecall)
            if okH and type(orig) == "function" and orig ~= newNamecall then
                oldNamecall = orig
                namecallOk = true
                Hooks.HookMMNamecall = true
            end
        end
    end

    if not namecallOk then
        Hooks.Patched = nil
        return false
    end
    Hooks.Installed, Hooks.IndexHooked, Hooks.NamecallHooked = true, false, true
    Hooks.Patched = patched
    Hooks.OldIndex = nil
    Hooks.OldNamecall = oldNamecall
    Hooks.Mode = Hooks.HookMMNamecall and "hookmetamethod" or "rawmetatable"
    return true
end

function Hooks.uninstall()
    if not Hooks.Installed then return end
    local patched = Hooks.Patched or {}
    if #patched > 0 then
        if type(setreadonly) == "function" then
            for _, e in ipairs(patched) do pcall(setreadonly, e.Mt, false) end
        end
        for _, e in ipairs(patched) do
            pcall(function() e.Mt[e.Key] = e.Old end)
        end
        if type(setreadonly) == "function" then
            for _, e in ipairs(patched) do pcall(setreadonly, e.Mt, true) end
        end
    end
    Hooks.Installed, Hooks.Patched, Hooks.OldIndex, Hooks.OldNamecall = false, nil, nil, nil
    Hooks.IndexHooked, Hooks.NamecallHooked = false, false
    Hooks.HookMMIndex, Hooks.HookMMNamecall = nil, nil
end

function Hooks.sync()
    if Hooks.Installed then return end
    if not Hooks.needed() then return end
    local now = os.clock()
    if not State.NextHookRetry or now >= State.NextHookRetry then
        State.NextHookRetry = now + 2
        pcall(Hooks.install)
    end
end
State.Hooks = Hooks

function Combat.getLocalTool()
    local char = Util.getLocalCharacter()
    if not char then
        if State.TrackedToolConn then pcall(function() State.TrackedToolConn:Disconnect() end) end
        State.TrackedTool, State.TrackedToolConn = nil, nil
        return nil, nil
    end
    local tool = char:FindFirstChildOfClass("Tool")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if tool ~= State.TrackedTool then
        if State.TrackedToolConn then pcall(function() State.TrackedToolConn:Disconnect() end) end
        State.TrackedTool, State.TrackedToolConn = tool, nil
        if tool then
            local okConn, conn = pcall(function()
                return tool.Activated:Connect(function()
                    State.LastToolActivate = os.clock()
                    State.ToolActivateCount = (State.ToolActivateCount or 0) + 1
                end)
            end)
            if okConn then State.TrackedToolConn = conn end
        end
    end
    return tool, char, hum
end

local function findRRWeaponVisuals()
    local cameras = {}
    local current = workspace.CurrentCamera
    local named = workspace:FindFirstChild("Camera")
    if current then cameras[#cameras + 1] = current end
    if named and named ~= current then cameras[#cameras + 1] = named end
    for _, cam in ipairs(cameras) do
        local visuals = cam:FindFirstChild("RRWeaponVisuals")
        if visuals then return visuals end
    end
    return nil
end

local function findRRMuzzleObject()
    local visuals = findRRWeaponVisuals()
    if not visuals then return nil end
    for _, descendant in ipairs(visuals:GetDescendants()) do
        if descendant.Name == "RRMuzzle"
            and (descendant:IsA("Attachment") or descendant:IsA("BasePart")) then
            return descendant
        end
    end
    return nil
end

local function getMuzzleWorldPosition(obj)
    if not obj then return nil end
    local ok, position = pcall(function()
        if obj:IsA("Attachment") then return obj.WorldPosition end
        if obj:IsA("BasePart") then return obj.Position end
        return nil
    end)
    if ok and typeof(position) == "Vector3" then return position end
    return nil
end

local function findMuzzlePoint(char)
    -- ROB RUN's first-person weapon is rendered under CurrentCamera.RRWeaponVisuals.
    -- Prefer its real RRMuzzle attachment/part over the third-person Tool/arm.
    local viewMuzzle = getMuzzleWorldPosition(findRRMuzzleObject())
    if viewMuzzle then return viewMuzzle end

    if not char then return nil end
    local tool = char:FindFirstChildOfClass("Tool")
    local names = { "Muzzle", "Barrel", "GunBarrel", "FirePoint", "ShotOrigin", "MuzzlePart", "GunTip", "Tip", "Handle" }
    if tool then
        for _, name in ipairs(names) do
            local ok, p = pcall(function() return tool:FindFirstChild(name, true) end)
            if ok and p and p:IsA("BasePart") then return p.Position end
            if ok and p and p:IsA("Attachment") then return p.WorldPosition end
        end
    end
    for _, name in ipairs({ "RightHand", "Right Arm", "RightLowerArm", "LeftHand", "Left Arm" }) do
        local p = char:FindFirstChild(name)
        if p and p:IsA("BasePart") then return p.Position end
    end
    return nil
end

State.LastBulletTrace = 0
State.NextHeldTrace = 0
State.BulletTraceHandledStamp = nil
State.BulletTraceTracker = { Visuals = nil, Connection = nil, NextScan = 0, LastEmitterAt = 0 }

-- Cursor-based shot ray. The endpoint is the actual world hit under the mouse,
-- matching the diagnostic snippet supplied for ROB RUN.
local function getBulletTraceEndpoint(cam, char)
    local mousePosition = UserInputService:GetMouseLocation()
    local ray = cam:ViewportPointToRay(mousePosition.X, mousePosition.Y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filter = { cam }
    if char then filter[#filter + 1] = char end
    params.FilterDescendantsInstances = filter
    params.IgnoreWater = false

    local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
    if result then
        return result.Position, result.Instance, true
    end
    return ray.Origin + ray.Direction * 1000, nil, false
end

-- World-space tracer: the streak starts at the real first-person RRMuzzle and
-- flies toward the cursor raycast impact (or the Silent Aim destination).
function Combat.bulletTrace()
    if not State.Alive or not Config.ESP.BulletTrace then return end
    local now = os.clock()
    if now - (State.LastBulletTrace or 0) < 0.035 then return end
    State.LastBulletTrace = now

    local cam = workspace.CurrentCamera
    if not cam then return end
    local char = Util.getLocalCharacter()
    local camCF = cam.CFrame
    local startPos = findMuzzlePoint(char)
    if not startPos then
        local head = char and char:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            startPos = head.Position + camCF.RightVector * 1.1 - camCF.UpVector * 0.55 + camCF.LookVector * 1.4
        else
            startPos = camCF.Position + camCF.RightVector * 1.1 - camCF.UpVector * 0.55 + camCF.LookVector * 1.6
        end
    end

    local endPos, hitInstance, hitSomething = nil, nil, false
    if State.SilentPos and State.SilentPart and State.SilentPart.Parent
        and (Config.Aim.Silent or now <= (State.RedirectUntil or 0)) then
        endPos = State.SilentPos
        hitInstance = State.SilentPart
        hitSomething = true
    else
        endPos, hitInstance, hitSomething = getBulletTraceEndpoint(cam, char)
    end

    if typeof(endPos) ~= "Vector3" then return end
    local delta = endPos - startPos
    local length = delta.Magnitude
    if length < 1.5 then return end
    if length > 1000 then
        delta = delta.Unit * 1000
        endPos = startPos + delta
        length = 1000
    end

    local dir = delta / length
    local color = hitSomething and Config.Aim.TargetColor or Color3.fromRGB(255, 214, 120)
    local coreColor = Util.lighten(color, 0.84)
    local streakLen = math.min(math.clamp(length * 0.16, 4, 15), math.max(length * 0.9, 1))
    local dur = math.clamp(length / 560, 0.045, 0.19)
    local startCenter = startPos + dir * (streakLen * 0.5)
    local endCenter = endPos - dir * (streakLen * 0.5)
    local startCF = CFrame.lookAt(startCenter, startCenter + dir)
    local endCF = CFrame.lookAt(endCenter, endCenter + dir)

    local function makePart(name, col, thickness, partLength, cf, ballSize)
        local ok, part = pcall(function()
            local p = Instance.new("Part")
            p.Name = name
            p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
            p.Material = Enum.Material.Neon
            p.Color = col
            if ballSize then
                p.Shape = Enum.PartType.Ball
                p.Size = Vector3.new(ballSize, ballSize, ballSize)
                p.Transparency = 0.05
            else
                p.Size = Vector3.new(thickness, thickness, partLength)
                p.CFrame = cf
            end
            p.Parent = workspace
            return p
        end)
        return ok and part or nil
    end

    local glow = makePart("RWEESNE_TracerGlow", color, 0.2, streakLen, startCF)
    local core = makePart("RWEESNE_TracerCore", coreColor, 0.06, streakLen, startCF)
    local muzzleFlash = makePart("RWEESNE_TracerMuzzle", coreColor, 0, 0, nil, 0.36)
    if muzzleFlash then pcall(function() muzzleFlash.CFrame = CFrame.new(startPos) end) end

    local impact = nil
    if hitSomething then
        impact = makePart("RWEESNE_TracerImpact", coreColor, 0, 0, nil, 0.34)
        if impact then pcall(function() impact.CFrame = CFrame.new(endPos) end) end
    end

    local travel = TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
    pcall(function()
        if glow then tween(glow, travel, { CFrame = endCF }) end
        if core then tween(core, travel, { CFrame = endCF }) end
        if muzzleFlash then
            tween(muzzleFlash, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = Vector3.new(0.05, 0.05, 0.05), Transparency = 1,
            })
        end
        if impact then
            tween(impact, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = Vector3.new(1.2, 1.2, 1.2), Transparency = 1,
            })
        end
    end)

    task.delay(math.max(dur - 0.03, 0.01), function()
        pcall(function()
            if glow and glow.Parent then tween(glow, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }) end
            if core and core.Parent then tween(core, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }) end
        end)
    end)

    local parts = { glow, core, muzzleFlash, impact }
    task.delay(math.max(dur, 0.16) + 0.1, function()
        for _, part in ipairs(parts) do
            if part then pcall(function() if part.Parent then part:Destroy() end end) end
        end
    end)
end

function Combat.triggerBulletTraceForShot(shotStamp)
    if not State.Alive or not Config.ESP.BulletTrace then return end
    shotStamp = tonumber(shotStamp) or State.LastFireStamp
    if not shotStamp or shotStamp <= 0 or State.BulletTraceHandledStamp == shotStamp then return end
    State.BulletTraceHandledStamp = shotStamp
    Combat.bulletTrace()
end

function Combat.scheduleBulletTraceFallback(shotStamp)
    if not shotStamp then return end
    task.delay(0.06, function()
        if not State.Alive or not Config.ESP.BulletTrace then return end
        -- A cloned ParticleEmitter normally recognizes the shot first. This
        -- fallback still draws the line if a game build reuses an existing emitter.
        if State.LastFireStamp == shotStamp and State.BulletTraceHandledStamp ~= shotStamp then
            Combat.triggerBulletTraceForShot(shotStamp)
        end
    end)
end

function Combat.updateBulletTraceTracker()
    local tracker = State.BulletTraceTracker
    if not tracker then return end
    if not State.Alive or not (Config and Config.ESP and Config.ESP.BulletTrace == true) then
        if tracker.Connection then pcall(function() tracker.Connection:Disconnect() end) end
        tracker.Connection, tracker.Visuals = nil, nil
        tracker.NextScan = 0
        return
    end

    local now = os.clock()
    if now < (tracker.NextScan or 0) then return end
    tracker.NextScan = now + 0.15

    local visuals = findRRWeaponVisuals()
    if visuals == tracker.Visuals then return end
    if tracker.Connection then pcall(function() tracker.Connection:Disconnect() end) end
    tracker.Connection, tracker.Visuals = nil, visuals

    if visuals then
        tracker.Connection = visuals.DescendantAdded:Connect(function(inst)
            if not State.Alive or not Config.ESP.BulletTrace then return end
            if not inst:IsA("ParticleEmitter") then return end

            local ancestor = inst.Parent
            local underMuzzle = false
            while ancestor and ancestor ~= visuals do
                if ancestor.Name == "RRMuzzle" then
                    underMuzzle = true
                    break
                end
                ancestor = ancestor.Parent
            end
            if not underMuzzle then return end

            local emitterAt = os.clock()
            if emitterAt - (State.LastFireStamp or 0) > 0.45 then return end
            if emitterAt - (tracker.LastEmitterAt or 0) < 0.02 then return end
            tracker.LastEmitterAt = emitterAt
            Combat.triggerBulletTraceForShot(State.LastFireStamp)
        end)
    end
end

function Combat.clearBulletTraceTracker()
    local tracker = State.BulletTraceTracker
    if not tracker then return end
    if tracker.Connection then pcall(function() tracker.Connection:Disconnect() end) end
    tracker.Connection, tracker.Visuals = nil, nil
    tracker.NextScan = 0
end

function Combat.click(keepFlash)
    if not State.Alive then return false end
    local now = os.clock()
    State.LastFireStamp = now
    if State.Target and State.Target.Model and State.HitFeedback then
        pcall(State.HitFeedback.noteTarget, State.Target)
    end
    local hasTarget = State.SilentPart and State.SilentPos and State.SilentPartValid and State.SilentPart.Parent ~= nil
    local redirectShot = hasTarget and (Config.Aim.Silent or keepFlash)
    if redirectShot then
        State.RedirectUntil = math.max(State.RedirectUntil or 0, now + 0.15)
    end
    -- The camera is never moved for the shot; the input/raycast hooks redirect
    -- mouse.Hit and workspace raycasts during the window opened above.
    local fired = false
    if type(mouse1click) == "function" then
        if pcall(mouse1click) then fired = true end
    end
    if not fired and type(mouse1press) == "function" and type(mouse1release) == "function" then
        if pcall(mouse1press) then
            fired = true
            task.delay(0.045, function() if State.Alive then pcall(mouse1release) end end)
        end
    end
    if not fired then
        local okVim, vim = pcall(function() return game:GetService("VirtualInputManager") end)
        if okVim and vim then
            fired = pcall(function()
                vim:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                vim:SendMouseButtonEvent(0, 0, 0, false, game, 1)
            end)
        end
    end
    if not fired then
        local tool = Combat.getLocalTool()
        if tool and tool.Parent then
            fired = pcall(function() tool:Activate() end)
        end
    end
    if keepFlash then State.RedirectUntil = math.max(State.RedirectUntil or 0, os.clock() + 0.24) end
    if fired and Config.ESP.BulletTrace then
        pcall(Combat.scheduleBulletTraceFallback, now)
    end
    return fired
end

local nextAutoFire, nextTrigger, nextRapid = 0, 0, 0
function Combat.heartbeat()
    if not State.Alive then return end
    refreshHookCache()
    local now = os.clock()
    if Hooks.sync then pcall(Hooks.sync) end
    local rage, aim = Config.Rage, Config.Aim
    if State.MenuOpen or Util.isTyping() then return end
    local tool, char, hum = Combat.getLocalTool()
    if not hum or hum.Health <= 0 then return end
    local target, tpart, tpos = State.Target, State.SilentPart, State.SilentPos
    local targetOk = target and Aim.isTargetEntry(target) and tpart and tpos and tpart.Parent
    -- Rapid fire (while left mouse is held, fire repeatedly with the equipped tool).
    if rage.RapidFire and State.MouseDown and tool and now >= nextRapid then
        nextRapid = now + math.clamp((tonumber(rage.RapidFireDelay) or 35) / 1000, 0.02, 0.5)
        if now - (State.LastClickAt or 0) >= 0.018 then
            State.LastClickAt = now
            if Config.Aim.Silent and State.SilentPart and State.SilentPos and State.SilentPart.Parent then
                State.RedirectUntil = math.max(State.RedirectUntil or 0, now + 0.24)
            end
            Combat.click()
        end
    end
    if not targetOk then
        nextAutoFire, nextTrigger = 0, 0
        return
    end
    local screenDist = State.TargetScreenDist or math.huge
    local autoDue = rage.AutoFire and tool and screenDist <= (tonumber(aim.Fov) or 180) and now >= (nextAutoFire == 0 and 0 or nextAutoFire)
    local triggerDue = rage.Trigger and tool and screenDist <= (tonumber(rage.TriggerRadius) or 28) and now >= (nextTrigger == 0 and 0 or nextTrigger)
    if not autoDue and not triggerDue then return end
    if now - (State.LastClickAt or 0) < 0.025 then return end
    if rage.AutoFire and autoDue then
        nextAutoFire = now + math.clamp((tonumber(rage.AutoFireDelay) or 100) / 1000, 0.045, 0.5)
    end
    if rage.Trigger and triggerDue then
        nextTrigger = now + math.clamp((tonumber(rage.TriggerDelay) or 60) / 1000, 0.03, 0.5)
    end
    State.LastClickAt = now
    State.RedirectUntil = now + 0.24
    Combat.click(true)
end

State.NoRecoilLastCF = nil
State.NoRecoilYawSens = nil
State.NoRecoilPitchSens = nil
State.RecoilHook = nil
State.NoRecoilHookRetry = 0

-- RobRush computes camera recoil in GunFeel.recoilStep(delta, dt); its RRCombat
-- render step rotates the camera by the returned Vector2 (yaw/pitch). Instead
-- of trying to guess and undo that rotation on the camera CFrame (which failed
-- while aiming/moving because recoil also changes yaw), neutralise recoil at
-- the source. The original function still runs so its internal recoil state
-- stays in sync for when the toggle is turned off.
local function noRecoilActive()
    if not State.Alive or not Config.Rage.NoRecoil then return false end
    if State.MenuOpen or State.TypingCached then return false end
    if State.Freecam and State.Freecam.Active then return false end
    return true
end

local function recoilHookInstalled(hook)
    return hook and hook.module
        and hook.module.recoilStep == hook.wrapper
        and (hook.kickWrapper == nil or hook.module.kickStep == hook.kickWrapper)
end

local function restoreNoRecoilHook()
    local hook = State.RecoilHook
    if not hook then return end
    State.RecoilHook = nil
    pcall(function()
        if hook.module and hook.module.recoilStep == hook.wrapper then
            hook.module.recoilStep = hook.original
        end
        if hook.module and hook.kickWrapper and hook.module.kickStep == hook.kickWrapper then
            hook.module.kickStep = hook.originalKick
        end
    end)
end

function Combat.ensureNoRecoilHook()
    local hook = State.RecoilHook
    if recoilHookInstalled(hook) then return true end
    if hook then restoreNoRecoilHook() end
    local ok = pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        local rw = rs:FindFirstChild("RobRushWeapons")
        local gf = rw and rw:FindFirstChild("GunFeel")
        if not gf then return end
        local mod = require(gf)
        if type(mod) ~= "table" or type(mod.recoilStep) ~= "function" then return end
        local newHook = { module = mod }
        local original = mod.recoilStep
        local wrapper = function(a, b)
            local result = original(a, b)
            if noRecoilActive() then
                return Vector2.zero
            end
            return result
        end
        mod.recoilStep = wrapper
        if mod.recoilStep ~= wrapper then return end
        newHook.original, newHook.wrapper = original, wrapper
        -- kickStep returns (fovKick, rollKick); the game applies rollKick as a
        -- camera roll "punch" on every shot. Keep the FOV punch untouched but
        -- remove the roll so the sight stays completely steady.
        if type(mod.kickStep) == "function" then
            local originalKick = mod.kickStep
            local kickWrapper = function(dt)
                local fov, roll = originalKick(dt)
                if noRecoilActive() then return fov, 0 end
                return fov, roll
            end
            mod.kickStep = kickWrapper
            if mod.kickStep == kickWrapper then
                newHook.originalKick, newHook.kickWrapper = originalKick, kickWrapper
            end
        end
        State.RecoilHook = newHook
    end)
    if not ok then State.RecoilHook = nil end
    return State.RecoilHook ~= nil
end

Combat.restoreNoRecoilHook = restoreNoRecoilHook

function Combat.stepNoRecoil()
    if not State.Alive then return end
    if recoilHookInstalled(State.RecoilHook) then return end
    local now = os.clock()
    if now < (State.NoRecoilHookRetry or 0) then return end
    State.NoRecoilHookRetry = now + 1
    Combat.ensureNoRecoilHook()
end

State.SpinAngle = 0
State.SpinHum = nil
State.SpinOldAuto = nil
State.SpinJoint = nil
State.SpinJointBase = nil
State.SpinJointChar = nil
State.AntiAimApplied = false
local function findRootJoint(char, root)
    if root then
        local direct = root:FindFirstChild("RootJoint")
        if direct and direct:IsA("Motor6D") then return direct end
    end
    if not char then return nil end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("Motor6D") and d.Name == "RootJoint" then return d end
    end
    if root then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("Motor6D") and d.Part0 == root and d.Part1 then return d end
        end
    end
    return nil
end
local function restoreSpin()
    local hum = State.SpinHum
    if State.SpinOldAuto ~= nil and hum then
        pcall(function() if hum.Parent then hum.AutoRotate = State.SpinOldAuto end end)
    end
    local joint, base = State.SpinJoint, State.SpinJointBase
    if joint and base then
        pcall(function() if joint.Parent then joint.C0 = base end end)
    end
    if State.AntiAimApplied and not joint then
        local char = State.SpinJointChar or (hum and hum.Parent)
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root and root:IsA("BasePart") then
            local lv = root.CFrame.LookVector
            local yaw = math.atan2(-lv.X, -lv.Z)
            pcall(function()
                root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
                root.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end
    State.AntiAimApplied = false
    State.SpinHum, State.SpinOldAuto = nil, nil
    State.SpinJoint, State.SpinJointBase, State.SpinJointChar = nil, nil, nil
end
function Combat.stepSpin(dt)
    if not State.Alive then restoreSpin(); return end
    local rage = Config.Rage
    local wantSpin = rage.Spin == true
    local wantAnti = rage.AntiAim == true
    if not wantSpin and not wantAnti and not State.SpinHum then return end
    local char = Util.getLocalCharacter()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not ((wantSpin or wantAnti) and char and hum and hum.Health > 0 and root and root:IsA("BasePart") and not hum.Sit) then
        restoreSpin()
        return
    end
    if State.SpinHum ~= hum or State.SpinJointChar ~= char then
        restoreSpin()
        State.SpinHum = hum
        State.SpinJointChar = char
        local joint = findRootJoint(char, root)
        if joint then
            State.SpinJoint = joint
            State.SpinJointBase = joint.C0
        end
    end
    local joint = State.SpinJoint
    if joint and (not joint.Parent or not State.SpinJointBase) then
        joint = findRootJoint(char, root)
        State.SpinJoint = joint
        State.SpinJointBase = joint and joint.C0 or nil
    end
    local yaw = 0
    if wantSpin then
        State.SpinAngle = (State.SpinAngle + math.rad(tonumber(rage.SpinSpeed) or 720) * math.clamp(dt or (1 / 60), 1 / 240, 0.1)) % (math.pi * 2)
        yaw = State.SpinAngle
    end
    local rotation
    if wantAnti then
        local spin = wantSpin and CFrame.Angles(0, yaw, 0) or CFrame.new()
        rotation = spin * CFrame.Angles(0, 0, math.pi)
    elseif wantSpin then
        rotation = CFrame.Angles(0, yaw, 0)
    else
        rotation = CFrame.new()
    end
    if joint and State.SpinJointBase then
        -- Rotate only the visual body through RootJoint. The HumanoidRootPart
        -- stays upright with normal AutoRotate/collision physics, so anti-aim
        -- no longer makes the character snag on walls and blocks.
        State.AntiAimApplied = false
        pcall(function() joint.C0 = State.SpinJointBase * rotation end)
        return
    end
    -- Fallback for custom rigs without RootJoint.
    if State.SpinOldAuto == nil then State.SpinOldAuto = hum.AutoRotate end
    hum.AutoRotate = false
    local cf = CFrame.new(root.Position) * rotation
    State.AntiAimApplied = wantAnti
    root.CFrame = cf
    pcall(function() root.AssemblyAngularVelocity = Vector3.zero end)
end

function Combat.stepAimlock(dt)
    if not State.Alive then return end
    if State.Freecam and State.Freecam.Active then return end
    local aim = Config.Aim
    -- Aimlock follows the selected target whenever Aim.Enabled is on, even if
    -- Silent is also enabled (Silent redirects the shots; the camera lock is
    -- independent). Previously the aim.Silent early-return made Aimlock look
    -- completely broken whenever Silent stayed enabled.
    if not aim.Enabled or not State.Target then return end
    local target = State.Target
    local targetPart = State.TargetPart
    if not target.Model or not target.Model.Parent or not target.Model:IsDescendantOf(workspace) then return end
    local partValid = targetPart and targetPart.Parent
        and (targetPart:IsDescendantOf(target.Model) or targetPart == target.Root or targetPart == target.SeatPart)
    if not partValid then return end
    local hum = target.Humanoid or target.Model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return end
    local cam = workspace.CurrentCamera
    local pos = State.TargetPos
    if not cam or not pos then return end
    local camCF = cam.CFrame
    local delta = pos - camCF.Position
    if delta.Magnitude < 0.05 then return end
    -- Never whip the view through the back of the camera on a stale target.
    if delta.Unit:Dot(camCF.LookVector) < -0.25 then return end
    local smooth = math.clamp((tonumber(aim.Smoothness) or 70) / 100, 0, 0.98)
    local factor = 1 - smooth ^ (math.clamp(dt or (1 / 60), 1 / 240, 0.1) * 60)
    factor = math.clamp(factor, 0.02, 1)
    local okLook, lookCF = pcall(function() return CFrame.lookAt(camCF.Position, pos) end)
    if not okLook or not lookCF then return end
    local ok = pcall(function() cam.CFrame = camCF:Lerp(lookCF, factor) end)
    if not ok then pcall(function() cam.CFrame = lookCF end) end
    State.HookCamCF = cam.CFrame
end

State.SpeedHum = nil
State.SpeedOld = nil
local function restoreSpeed()
    local hum, old = State.SpeedHum, State.SpeedOld
    if hum then pcall(function() if hum.Parent then hum.WalkSpeed = old end end) end
    State.SpeedHum, State.SpeedOld = nil, nil
end
function Combat.stepSpeed()
    if not State.Alive then restoreSpeed(); return end
    local hum = Util.getLocalHumanoid()
    if Config.Rage.Speed and hum then
        if State.SpeedHum ~= hum then
            restoreSpeed()
            State.SpeedHum = hum
            State.SpeedOld = hum.WalkSpeed
        end
        local val = math.clamp(tonumber(Config.Rage.SpeedValue) or 50, 16, 300)
        if hum.WalkSpeed ~= val then hum.WalkSpeed = val end
    else
        restoreSpeed()
    end
end


return Hooks, Combat
end)();
