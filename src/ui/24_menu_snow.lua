-- ============================================================================
-- MODULE: ui/24_menu_snow.lua
-- Снег в меню: густой снегопад по всему экрану (только при открытом меню),
-- шапка снега СВЕРХУ на кромке окна и её физическое осыпание курсором.
-- ============================================================================
(function()
local W = State.MenuW or 720
local H = State.MenuH or 360
local COLUMNS = 58
local COL_W = W / COLUMNS
local CAP_FRONT_W = COL_W * 1.9
local CAP_BACK_W = COL_W * 2.08
local CAP_OVERLAP = 3.4
local BRUSH_RADIUS = 30
local BRUSH_TOP = 26
local BRUSH_TOP_ABOVE = 28
local MAX_FLAKES = 230
local MAX_DEBRIS = 96
local GRAVITY = 720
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

local function buildSnowLayer(S, gui)
    if S.Layer then pcall(function() S.Layer:Destroy() end) end
    if S.FlakeLayer then pcall(function() S.FlakeLayer:Destroy() end) end

    -- Snow cap + brush debris sit ON TOP of the menu window (outer top edge),
    -- as a sibling above the menu root so the cap can extend above its bounds.
    local capLayer = new("Frame", {
        Name = "MenuSnowCap", BackgroundTransparency = 1, BorderSizePixel = 0,
        ClipsDescendants = false, ZIndex = 56, Parent = gui,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(W, H),
    })
    S.Layer = capLayer
    S.Columns = {}
    S.Debris = {}
    S.DebrisNext = 0
    S.Budget = 0
    S.LastMouse = nil
    S.LastSX, S.LastSY = nil, nil

    -- Bumpy snow blanket resting on the top edge of the menu.
    local seed = math.random() * 6.283
    for i = 1, COLUMNS do
        local cx = (i - 0.5) * COL_W
        local t = (i / COLUMNS) * math.pi * 2
        local lump = 0.5 + 0.24 * math.sin(t * 3.0 + seed) + 0.15 * math.sin(t * 7.0 + seed * 2.3) + 0.08 * math.sin(t * 13.0 + seed * 4.1)
        local maxH = 7.0 + math.clamp(lump, 0, 1) * 9.0
        local back = new("Frame", {
            Name = "SnowBack" .. i, BackgroundColor3 = Color3.fromRGB(180, 204, 234),
            BackgroundTransparency = 0.3, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.fromOffset(cx, CAP_OVERLAP), Size = UDim2.fromOffset(CAP_BACK_W, 0),
            Visible = false, ZIndex = 1, Parent = capLayer,
        }, { corner(UDim.new(1, 0)) })
        local front = new("Frame", {
            Name = "SnowFront" .. i, BackgroundColor3 = Color3.fromRGB(248, 251, 255),
            BackgroundTransparency = 0.04, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.fromOffset(cx, CAP_OVERLAP), Size = UDim2.fromOffset(CAP_FRONT_W, 0),
            Visible = false, ZIndex = 2, Parent = capLayer,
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
            Position = UDim2.fromOffset(-20, -20), Visible = false, ZIndex = 4, Parent = capLayer,
        }, { corner(UDim.new(1, 0)) })
        S.Debris[i] = {
            Frame = fr, Active = false, X = 0, Y = 0, VX = 0, VY = 0,
            Life = 0, MaxLife = 1, Rot = 0, Spin = 0, BaseTransparency = 0.1,
        }
    end

    -- Full-screen dense snowfall layer (visible only while the menu is open).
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
        local size = 2.0 + math.random() * 2.8
        local fr = new("Frame", {
            Name = "Flake" .. i, BackgroundColor3 = DEBRIS_COLORS[math.random(#DEBRIS_COLORS)],
            BackgroundTransparency = 0.12 + math.random() * 0.46, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size),
            Position = UDim2.fromOffset(math.random(6, fw - 6), math.random(0, fh)),
            ZIndex = 1, Parent = flakeLayer,
        }, { corner(UDim.new(1, 0)) })
        S.Flakes[i] = {
            Frame = fr,
            BaseSize = size,
            X = math.random(6, fw - 6),
            Y = math.random(0, fh),
            Speed = 22 + math.random() * 58,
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
    if S.Layer and S.Layer.Parent == gui and S.FlakeLayer and S.FlakeLayer.Parent == gui
        and S.Root == root and #(S.Columns or {}) == COLUMNS then
        return S
    end
    S.Root = root
    buildSnowLayer(S, gui)
    return S
end

local function syncCapLayer(S, root)
    local absPos, absSize = root.AbsolutePosition, root.AbsoluteSize
    local flakeLayer = S.FlakeLayer
    if not flakeLayer or not flakeLayer.Parent or not absSize or absSize.X <= 0 or absSize.Y <= 0 then
        return nil, nil, nil
    end
    -- AbsolutePosition is in screen space while the ScreenGui ignores the top
    -- inset: convert through the full-screen flake layer, which shares the
    -- gui coordinate space at (0,0).
    local origin = flakeLayer.AbsolutePosition
    local gx = absPos.X - origin.X
    local gy = absPos.Y - origin.Y
    local layer = S.Layer
    -- Mirror the menu root transform: both rotate around their own center.
    layer.Position = UDim2.fromOffset(gx + absSize.X * 0.5, gy + absSize.Y * 0.5)
    layer.Size = UDim2.fromOffset(absSize.X, absSize.Y)
    layer.Rotation = root.Rotation or 0
    local sx = absSize.X / W
    local sy = absSize.Y / H
    return sx, sy, gx, gy, absSize.X, absSize.Y
end

local function updateCapVisual(col, sx, sy)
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
    col.Front.Position = UDim2.fromOffset(col.X * sx, CAP_OVERLAP * sy)
    col.Front.Size = UDim2.fromOffset(CAP_FRONT_W * sx, math.max(1, h * sy))
    col.Back.Position = UDim2.fromOffset(col.X * sx, (CAP_OVERLAP + 1.8) * sy)
    col.Back.Size = UDim2.fromOffset(CAP_BACK_W * sx, math.max(1, (h + 1.2) * sy))
end

local function stepSnowflakes(S, dt, gx, gy, gw, gh)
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
    -- Snow falls across the whole screen (including above the menu), but must
    -- never render inside the menu window itself: flakes are hidden while
    -- their position is inside the menu rectangle.
    gx, gy = tonumber(gx) or 0, tonumber(gy) or 0
    gw, gh = tonumber(gw) or 0, tonumber(gh) or 0
    local menuRight, menuBottom = gx + gw, gy + gh
    for i = 1, #S.Flakes do
        local f = S.Flakes[i]
        f.Phase += dt * f.SwaySpeed
        f.X += f.Drift * dt
        f.Y += f.Speed * speedScale * dt
        if f.Y > sh + 8 then
            f.Y = -8 - math.random() * 30
            f.X = math.random(4, math.max(5, math.floor(sw - 4)))
            f.Speed = 22 + math.random() * 58
            f.Drift = (math.random() - 0.5) * 18
        end
        if f.X < -10 then
            f.X = sw + 10
        elseif f.X > sw + 10 then
            f.X = -10
        end
        local px = f.X + math.sin(f.Phase) * f.Sway
        local insideMenu = px >= gx + 1 and px <= menuRight - 1 and f.Y >= gy + 1 and f.Y <= menuBottom - 1
        local fr = f.Frame
        local wantVisible = not insideMenu
        if fr.Visible ~= wantVisible then fr.Visible = wantVisible end
        if wantVisible then
            fr.Position = UDim2.fromOffset(px, f.Y)
        end
    end
end

local function stepSnow(dt)
    if not State.Alive then return end
    local S = ensureSnow()
    if not S then return end
    local root = State.MenuRoot
    local body = UIRefs.MenuBody
    local menuOpen = root ~= nil and root.Visible and body ~= nil and body.Visible
        and State.MenuOpen and not State.MenuIsland and not State.MenuCollapsed

    if S.Layer and S.Layer.Parent then
        if S.Layer.Visible ~= menuOpen then S.Layer.Visible = menuOpen end
    end
    if S.FlakeLayer and S.FlakeLayer.Parent then
        if S.FlakeLayer.Visible ~= menuOpen then S.FlakeLayer.Visible = menuOpen end
    end
    if not menuOpen then
        S.LastMouse = nil
        return
    end

    dt = math.clamp(tonumber(dt) or (1 / 60), 1 / 240, 0.1)
    local now = os.clock()

    local sx, sy, gx, gy, gw, gh = syncCapLayer(S, root)
    if not sx or not sy then
        S.LastMouse = nil
        return
    end

    -- Dense snowfall across the whole screen; flakes inside the menu rectangle
    -- are hidden while the snow above/around the window keeps falling.
    stepSnowflakes(S, dt, gx, gy, gw, gh)

    -- Snow slowly builds up a full cap after opening the menu.
    if S.Build < 1 then
        S.Build = math.min(1, S.Build + dt / 11)
    end

    -- Brush detection: pointer over the snow cap on the top edge shakes snow off.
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
        if localX >= -10 and localX <= W + 10 and localY >= -BRUSH_TOP_ABOVE and localY <= BRUSH_TOP then
            brushing = true
        end
    else
        S.LastMouse = nil
    end

    if brushing then
        local rate = 36 + math.min(brushSpeed, 900) * 0.25
        local radiusLocal = BRUSH_RADIUS
        for i = 1, #S.Columns do
            local col = S.Columns[i]
            if col.H > 0.02 then
                local dist = math.abs(col.X - localX)
                if dist <= radiusLocal then
                    local falloff = 1 - dist / radiusLocal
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
            local sxLocal = localX + (math.random() - 0.5) * radiusLocal * 1.7
            local px = math.clamp(sxLocal * sx, 4 * sx, (W - 4) * sx)
            local py = (CAP_OVERLAP - math.random(1, 9)) * sy
            local vx = (math.clamp(S.MouseVX * 0.4, -430, 430) + (math.random() - 0.5) * 130) * sx
            local vy = (-math.random(18, 115) + math.clamp(S.MouseVY * 0.16, -80, 80)) * sy
            local size = (2.0 + math.random() * 3.6) * sx
            local color = DEBRIS_COLORS[math.random(#DEBRIS_COLORS)]
            spawnDebris(S, px, py, vx, vy, size, 0.7 + math.random() * 0.8,
                math.random() * 360, (math.random() - 0.5) * 520, color, 0.04 + math.random() * 0.2)
        end
        S.Budget = math.min(S.Budget, 8)
    end

    -- Regrow carved snow and animate the snow cap.
    local scaleChanged = S.LastSX ~= sx or S.LastSY ~= sy
    if scaleChanged then
        S.LastSX, S.LastSY = sx, sy
    end
    for i = 1, #S.Columns do
        local col = S.Columns[i]
        local target = col.Max * S.Build
        if col.H < target and now >= col.Hold then
            col.H = math.min(target, col.H + (REGROW_BASE + col.Max * 0.28) * dt)
        elseif col.H > target then
            col.H = target
        end
        local wantVisible = col.H > 0.08
        if scaleChanged or math.abs(col.H - col.LastH) > 0.16 or wantVisible ~= col.Front.Visible then
            updateCapVisual(col, sx, sy)
        end
    end

    -- Loose snow physics (gravity, drag, spin, fade) above the menu.
    local maxY = (H + 20) * sy
    local maxX = (W + 20) * sx
    for i = 1, #S.Debris do
        local d = S.Debris[i]
        if d.Active then
            d.Life -= dt
            if d.Life <= 0 or d.Y > maxY or d.X < -20 * sx or d.X > maxX then
                d.Active = false
                d.Frame.Visible = false
            else
                d.VY += GRAVITY * sy * dt
                d.VX *= math.max(0, 1 - 0.35 * dt)
                d.X += d.VX * dt
                d.Y += d.VY * dt
                d.Rot += d.Spin * dt
                -- Loose snow must not fall into the menu window either; the
                -- cap layer is aligned with the menu rect, so local y >= 0 is
                -- already inside the menu face.
                if d.Y >= -0.5 and d.X >= 0 and d.X <= (W + 0.5) * sx then
                    d.Active = false
                    d.Frame.Visible = false
                else
                    local progress = 1 - d.Life / d.MaxLife
                    local fade = math.clamp((progress - 0.35) / 0.65, 0, 1)
                    d.Frame.Position = UDim2.fromOffset(d.X, d.Y)
                    d.Frame.Rotation = d.Rot
                    d.Frame.BackgroundTransparency = d.BaseTransparency + (1 - d.BaseTransparency) * fade
                end
            end
        end
    end
end

connect(RunService.Heartbeat, stepSnow)
end)();
