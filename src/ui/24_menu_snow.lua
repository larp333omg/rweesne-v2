-- ============================================================================
-- MODULE: ui/24_menu_snow.lua
-- Снег в меню: снежинки по всему экрану (только при открытом меню), шапка
-- снега на верхней кромке окна и её физическое осыпание при движении курсора.
-- ============================================================================
(function()
local W = State.MenuW or 720
local H = State.MenuH or 360
local COLUMNS = 58
local COL_W = W / COLUMNS
local CAP_FRONT_W = COL_W * 1.9
local CAP_BACK_W = COL_W * 2.08
local BRUSH_RADIUS = 30
local BRUSH_TOP = 34
local MAX_FLAKES = 96
local MAX_DEBRIS = 96
local GRAVITY = 620
local REGROW_BASE = 2.4

local DEBRIS_COLORS = {
    Color3.fromRGB(250, 252, 255),
    Color3.fromRGB(255, 255, 255),
    Color3.fromRGB(222, 236, 252),
}

local function spawnDebris(S, x, y, vx, vy, size, life, rot, spin, color, transparency)
    local pool = S.Debris
    if #pool == 0 then return end
    S.DebrisNext = (S.DebrisNext % #pool) + 1
    local d = pool[S.DebrisNext]
    d.Active = true
    d.X, d.Y = x, y
    d.VX, d.VY = vx, vy
    d.Life, d.MaxLife = life, life
    d.Rot, d.Spin = rot, spin
    d.BaseTransparency = transparency
    local f = d.Frame
    f.BackgroundColor3 = color
    f.BackgroundTransparency = transparency
    f.Size = UDim2.fromOffset(size, size)
    f.Position = UDim2.fromOffset(x, y)
    f.Rotation = rot
    f.Visible = true
end

local function buildSnowLayer(S, body, gui)
    if S.Layer then pcall(function() S.Layer:Destroy() end) end
    if S.FlakeLayer then pcall(function() S.FlakeLayer:Destroy() end) end

    -- Snow cap + brush debris live on the menu itself (top edge of the window).
    local layer = new("Frame", {
        Name = "MenuSnow", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ClipsDescendants = false, ZIndex = 30, Parent = body,
    })
    S.Layer = layer
    S.Columns = {}
    S.Debris = {}
    S.DebrisNext = 0
    S.Budget = 0
    S.LastMouse = nil

    -- Bumpy snow blanket resting on the top edge of the menu.
    local seed = math.random() * 6.283
    for i = 1, COLUMNS do
        local cx = (i - 0.5) * COL_W
        local t = (i / COLUMNS) * math.pi * 2
        local lump = 0.5 + 0.24 * math.sin(t * 3.0 + seed) + 0.15 * math.sin(t * 7.0 + seed * 2.3) + 0.08 * math.sin(t * 13.0 + seed * 4.1)
        local maxH = 7.0 + math.clamp(lump, 0, 1) * 9.0
        local back = new("Frame", {
            Name = "SnowBack" .. i, BackgroundColor3 = Color3.fromRGB(180, 204, 234),
            BackgroundTransparency = 0.3, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.fromOffset(cx, 0), Size = UDim2.fromOffset(CAP_BACK_W, 0),
            Visible = false, ZIndex = 1, Parent = layer,
        }, { corner(UDim.new(1, 0)) })
        local front = new("Frame", {
            Name = "SnowFront" .. i, BackgroundColor3 = Color3.fromRGB(248, 251, 255),
            BackgroundTransparency = 0.04, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.fromOffset(cx, 0), Size = UDim2.fromOffset(CAP_FRONT_W, 0),
            Visible = false, ZIndex = 2, Parent = layer,
        }, { corner(UDim.new(1, 0)) })
        S.Columns[i] = {
            X = cx, Max = maxH, H = maxH * (S.Build or 0.28), Hold = 0,
            Back = back, Front = front, LastH = -1,
        }
    end

    -- Pool of loose snow pieces used for brush-off physics.
    S.Debris = {}
    for i = 1, MAX_DEBRIS do
        local fr = new("Frame", {
            Name = "Debris" .. i, BackgroundColor3 = DEBRIS_COLORS[1],
            BackgroundTransparency = 0.1, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
            Position = UDim2.fromOffset(-20, -20), Visible = false, ZIndex = 4, Parent = layer,
        }, { corner(UDim.new(1, 0)) })
        S.Debris[i] = {
            Frame = fr, Active = false, X = 0, Y = 0, VX = 0, VY = 0,
            Life = 0, MaxLife = 1, Rot = 0, Spin = 0, BaseTransparency = 0.1,
        }
    end

    -- Full-screen snowfall layer (visible only while the menu is open).
    local flakeLayer = new("Frame", {
        Name = "MenuSnowfall", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 50, Parent = gui,
    })
    S.FlakeLayer = flakeLayer
    local fw, fh = 1920, 1080
    local cam = workspace.CurrentCamera
    if cam and cam.ViewportSize.X > 1 and cam.ViewportSize.Y > 1 then
        fw, fh = cam.ViewportSize.X, cam.ViewportSize.Y
    end
    S.FlakeW, S.FlakeH = fw, fh
    S.FlakeScale = nil
    S.Flakes = {}
    for i = 1, MAX_FLAKES do
        local size = 1.8 + math.random() * 2.4
        local fr = new("Frame", {
            Name = "Flake" .. i, BackgroundColor3 = DEBRIS_COLORS[math.random(#DEBRIS_COLORS)],
            BackgroundTransparency = 0.16 + math.random() * 0.44, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size),
            Position = UDim2.fromOffset(math.random(6, fw - 6), math.random(0, fh)),
            ZIndex = 1, Parent = flakeLayer,
        }, { corner(UDim.new(1, 0)) })
        S.Flakes[i] = {
            Frame = fr,
            BaseSize = size,
            X = math.random(6, fw - 6),
            Y = math.random(0, fh),
            Speed = 22 + math.random() * 52,
            Drift = (math.random() - 0.5) * 18,
            Sway = 4 + math.random() * 14,
            SwaySpeed = 1.1 + math.random() * 2.4,
            Phase = math.random() * 6.283,
        }
    end
end

local function ensureSnow()
    local body = UIRefs.MenuBody
    local root = State.MenuRoot
    local gui = State.MenuGui
    if not body or not root or not body.Parent or not gui or not gui.Parent then return nil end
    local S = State.MenuSnow
    if not S then
        S = { Build = 0.28, MouseVX = 0, MouseVY = 0, Root = root }
        State.MenuSnow = S
    end
    if S.Layer and S.Layer.Parent == body and S.FlakeLayer and S.FlakeLayer.Parent == gui
        and S.Root == root and #(S.Columns or {}) == COLUMNS then
        return S
    end
    S.Root = root
    buildSnowLayer(S, body, gui)
    return S
end

local function updateCapVisual(col)
    local h = col.H
    if h <= 0.08 then
        if col.Front.Visible then col.Front.Visible = false end
        if col.Back.Visible then col.Back.Visible = false end
        col.LastH = 0
        return
    end
    col.LastH = h
    if not col.Front.Visible then col.Front.Visible = true end
    if not col.Back.Visible then col.Back.Visible = true end
    col.Front.Size = UDim2.fromOffset(CAP_FRONT_W, h)
    col.Back.Size = UDim2.fromOffset(CAP_BACK_W, h + 2.2)
end

local function stepSnowflakes(S, dt)
    local layer = S.FlakeLayer
    if not layer or not layer.Parent then return end
    local sw, sh = 0, 0
    local cam = workspace.CurrentCamera
    if cam then
        local vp = cam.ViewportSize
        if vp.X > 1 and vp.Y > 1 then sw, sh = vp.X, vp.Y end
    end
    if sw <= 1 or sh <= 1 then
        local abs = layer.AbsoluteSize
        sw, sh = abs.X, abs.Y
    end
    if sw <= 1 or sh <= 1 then return end
    if S.FlakeW ~= sw or S.FlakeH ~= sh then
        local rx = (S.FlakeW and S.FlakeW > 0) and (sw / S.FlakeW) or 1
        local ry = (S.FlakeH and S.FlakeH > 0) and (sh / S.FlakeH) or 1
        for i = 1, #S.Flakes do
            local f = S.Flakes[i]
            f.X *= rx
            f.Y *= ry
        end
        S.FlakeW, S.FlakeH = sw, sh
    end
    local sizeScale = math.clamp(sh / 1080, 0.8, 1.8)
    if S.FlakeScale ~= sizeScale then
        S.FlakeScale = sizeScale
        for i = 1, #S.Flakes do
            local f = S.Flakes[i]
            local sz = f.BaseSize * sizeScale
            f.Frame.Size = UDim2.fromOffset(sz, sz)
        end
    end
    local speedScale = math.clamp(sh / 900, 0.75, 2.0)
    for i = 1, #S.Flakes do
        local f = S.Flakes[i]
        f.Phase += dt * f.SwaySpeed
        f.X += f.Drift * dt
        f.Y += f.Speed * speedScale * dt
        if f.Y > sh + 8 then
            f.Y = -8
            f.X = math.random(4, math.max(5, math.floor(sw - 4)))
            f.Speed = 22 + math.random() * 52
            f.Drift = (math.random() - 0.5) * 18
        end
        if f.X < -10 then
            f.X = sw + 10
        elseif f.X > sw + 10 then
            f.X = -10
        end
        local px = f.X + math.sin(f.Phase) * f.Sway
        f.Frame.Position = UDim2.fromOffset(px, f.Y)
    end
end

local function stepSnow(dt)
    if not State.Alive then return end
    local S = ensureSnow()
    if not S then return end
    local root = State.MenuRoot
    local body = UIRefs.MenuBody
    local capOpen = root ~= nil and root.Visible and body ~= nil and body.Visible
    local menuOpen = capOpen and State.MenuOpen and not State.MenuIsland and not State.MenuCollapsed

    if S.Layer and S.Layer.Parent then
        if S.Layer.Visible ~= capOpen then S.Layer.Visible = capOpen end
    end
    if S.FlakeLayer and S.FlakeLayer.Parent then
        if S.FlakeLayer.Visible ~= menuOpen then S.FlakeLayer.Visible = menuOpen end
    end
    if not menuOpen and not capOpen then
        S.LastMouse = nil
        return
    end

    dt = math.clamp(tonumber(dt) or (1 / 60), 1 / 240, 0.1)
    local now = os.clock()

    -- Full-screen snowfall: only while the menu is open.
    if menuOpen then
        stepSnowflakes(S, dt)
    end
    if not capOpen then
        S.LastMouse = nil
        return
    end

    -- Snow slowly builds up a full cap after opening the menu.
    if S.Build < 1 then
        S.Build = math.min(1, S.Build + dt / 11)
    end

    -- Brush detection: pointer over the top edge of the menu shakes snow off.
    local brushing = false
    local localX = -999
    local brushSpeed = 0
    local okMouse, mouse = pcall(function() return UserInputService:GetMouseLocation() end)
    local absPos, absSize = root.AbsolutePosition, root.AbsoluteSize
    if okMouse and typeof(mouse) == "Vector2" and absSize.X > 0 and absSize.Y > 0 then
        local scaleX = W / absSize.X
        local scaleY = H / absSize.Y
        localX = (mouse.X - absPos.X) * scaleX
        local localY = (mouse.Y - absPos.Y) * scaleY
        local prev = S.LastMouse
        S.LastMouse = mouse
        local vx, vy = 0, 0
        if prev then
            vx = (mouse.X - prev.X) * scaleX / dt
            vy = (mouse.Y - prev.Y) * scaleY / dt
        end
        local blend = math.clamp(dt * 14, 0, 1)
        S.MouseVX += (vx - S.MouseVX) * blend
        S.MouseVY += (vy - S.MouseVY) * blend
        brushSpeed = math.sqrt(S.MouseVX * S.MouseVX + S.MouseVY * S.MouseVY)
        if localX >= -10 and localX <= W + 10 and localY >= -8 and localY <= BRUSH_TOP then
            brushing = true
        end
    else
        S.LastMouse = nil
    end

    if brushing then
        local rate = 36 + math.min(brushSpeed, 900) * 0.25
        for i = 1, #S.Columns do
            local col = S.Columns[i]
            if col.H > 0.02 then
                local dist = math.abs(col.X - localX)
                if dist <= BRUSH_RADIUS then
                    local falloff = 1 - dist / BRUSH_RADIUS
                    falloff = falloff * falloff * (3 - 2 * falloff)
                    local take = math.min(col.H, rate * falloff * dt)
                    if take > 0 then
                        col.H -= take
                        col.Hold = now + 0.4
                        S.Budget += take * falloff * 1.4
                    end
                end
            end
        end
        local spawned = 0
        while S.Budget >= 1 and spawned < 12 do
            S.Budget -= 1
            spawned += 1
            local sx = math.clamp(localX + (math.random() - 0.5) * BRUSH_RADIUS * 1.7, 4, W - 4)
            local sy = 1 + math.random() * 3
            local vx = math.clamp(S.MouseVX * 0.4, -430, 430) + (math.random() - 0.5) * 130
            local vy = -math.random(18, 115) + math.clamp(S.MouseVY * 0.16, -80, 80)
            local size = 2.0 + math.random() * 3.6
            local color = DEBRIS_COLORS[math.random(#DEBRIS_COLORS)]
            spawnDebris(S, sx, sy, vx, vy, size, 0.7 + math.random() * 0.8,
                math.random() * 360, (math.random() - 0.5) * 520, color, 0.04 + math.random() * 0.2)
        end
        S.Budget = math.min(S.Budget, 8)
    end

    -- Regrow carved snow and animate the snow cap.
    for i = 1, #S.Columns do
        local col = S.Columns[i]
        local target = col.Max * S.Build
        if col.H < target and now >= col.Hold then
            col.H = math.min(target, col.H + (REGROW_BASE + col.Max * 0.28) * dt)
        elseif col.H > target then
            col.H = target
        end
        local wantVisible = col.H > 0.08
        if math.abs(col.H - col.LastH) > 0.16 or wantVisible ~= col.Front.Visible then
            updateCapVisual(col)
        end
    end

    -- Loose snow physics (gravity, drag, spin, fade).
    for i = 1, #S.Debris do
        local d = S.Debris[i]
        if d.Active then
            d.Life -= dt
            if d.Life <= 0 or d.Y > H + 18 or d.X < -20 or d.X > W + 20 then
                d.Active = false
                d.Frame.Visible = false
            else
                d.VY += GRAVITY * dt
                d.VX *= math.max(0, 1 - 0.35 * dt)
                d.X += d.VX * dt
                d.Y += d.VY * dt
                d.Rot += d.Spin * dt
                local progress = 1 - d.Life / d.MaxLife
                local fade = math.clamp((progress - 0.35) / 0.65, 0, 1)
                d.Frame.Position = UDim2.fromOffset(d.X, d.Y)
                d.Frame.Rotation = d.Rot
                d.Frame.BackgroundTransparency = d.BaseTransparency + (1 - d.BaseTransparency) * fade
            end
        end
    end
end

connect(RunService.Heartbeat, stepSnow)
end)();
