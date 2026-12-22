-- ============================================================================
-- MODULE: features/12_aspect43.lua
-- Режим соотношения сторон 4:3.
-- ============================================================================
(function()
-- ============================================================================
-- 4:3 ASPECT RATIO  (fullscreen 4:3 framing: FOV matched to a 4:3 viewport)
-- ============================================================================
State.Aspect43 = { Active = false, BaseFov = nil, AppliedFov = nil }
function State.Aspect43.clear()
    local a = State.Aspect43
    if a.Active and a.BaseFov then
        local cam = workspace.CurrentCamera
        if cam then pcall(function() cam.FieldOfView = a.BaseFov end) end
    end
    a.Active, a.BaseFov, a.AppliedFov = false, nil, nil
end
function State.Aspect43.update()
    local a = State.Aspect43
    -- Manual FOV override owns cam.FieldOfView while enabled; stand down so
    -- the two modifiers never fight over the camera.
    if Config.Camera and Config.Camera.FovEnabled == true then
        if a.Active then State.Aspect43.clear() end
        return
    end
    if not (Config.Camera and Config.Camera.Aspect43 == true) then
        if a.Active then State.Aspect43.clear() end
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local cur = tonumber(cam.FieldOfView) or 70
    -- If the game changed FOV (zoom/ADS), treat the new value as the base.
    if not (a.Active and a.AppliedFov and math.abs(cur - a.AppliedFov) <= 0.05) then
        a.BaseFov = cur
    end
    local base = math.clamp(tonumber(a.BaseFov) or cur, 1, 120)
    local vp = cam.ViewportSize
    local aspect = (vp and vp.Y > 0) and (vp.X / vp.Y) or (16 / 9)
    if aspect <= 0 then aspect = 16 / 9 end
    -- Horizontal FOV of a 4:3 viewport at the same base vertical FOV, applied to
    -- the real screen aspect: tan(v'/2) * aspect = tan(base/2) * (4/3).
    local factor = math.clamp((4 / 3) / aspect, 0.25, 1.5)
    local target = math.deg(2 * math.atan(math.tan(math.rad(base) * 0.5) * factor))
    target = math.clamp(target, 1, 120)
    a.Active = true
    a.AppliedFov = target
    if math.abs(cur - target) > 0.01 then
        pcall(function() cam.FieldOfView = target end)
    end
end


end)();
