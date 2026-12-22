-- ============================================================================
-- MODULE: features/12_camera_fov.lua
-- Изменение FOV камеры (Camera.FovEnabled / Camera.FovValue).
-- ============================================================================
(function()
-- ============================================================================
-- CAMERA FOV OVERRIDE (slider 30..120, restored when toggled off/unload)
-- ============================================================================
State.CameraFov = { Active = false, BaseFov = nil, AppliedFov = nil }

function State.CameraFov.clear()
    local f = State.CameraFov
    if f.Active then
        local cam = workspace.CurrentCamera
        local restore = f.BaseFov
        if cam and restore then pcall(function() cam.FieldOfView = restore end) end
    end
    f.Active, f.BaseFov, f.AppliedFov = false, nil, nil
end

function State.CameraFov.update()
    local f = State.CameraFov
    if not (Config.Camera and Config.Camera.FovEnabled == true) then
        if f.Active then State.CameraFov.clear() end
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local target = math.clamp(tonumber(Config.Camera.FovValue) or 70, 30, 120)
    local cur = tonumber(cam.FieldOfView) or 70
    if not f.Active then
        f.Active = true
        f.BaseFov = cur
    end
    f.AppliedFov = target
    if math.abs(cur - target) > 0.01 then
        pcall(function() cam.FieldOfView = target end)
    end
end
end)();
