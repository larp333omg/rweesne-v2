-- ============================================================================
-- MODULE: app/28_unload.lua
-- Полная выгрузка скрипта (State.Unload).
-- ============================================================================
(function()
function State.Unload()
    if not State.Alive then return end
    State.Alive = false
    State.MenuOpen = false
    State.MenuIsland = false
    State.MenuCollapsed = false
    State.MenuAnimToken = (State.MenuAnimToken or 0) + 1
    State.CaptureKey, State.SliderDrag, State.WindowDrag, State.WindowSpring, State.ColorDrag = nil, nil, nil, nil, nil
    if UIRefs.closePalette then pcall(UIRefs.closePalette) end
    for _, name in ipairs(State.RenderSteps) do
        pcall(function() RunService:UnbindFromRenderStep(name) end)
    end
    table.clear(State.RenderSteps)
    for _, conn in ipairs(State.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(State.Connections)
    if State.Hooks then pcall(State.Hooks.uninstall) end
    if Combat.restoreNoRecoilHook then pcall(Combat.restoreNoRecoilHook) end
    if State.SilentRestore then pcall(State.SilentRestore) end
    -- Restore movement state before destroying visuals.
    pcall(function() Combat.stepSpeed() end)
    pcall(function() Combat.stepSpin(0) end)
    if State.Freecam then pcall(State.Freecam.stop) end
    if State.CameraFov then pcall(State.CameraFov.clear) end
    if State.Aspect43 then pcall(State.Aspect43.clear) end
    if State.Skin then pcall(State.Skin.clear) end
    if State.CustomSky then pcall(State.CustomSky.clear) end
    if State.CustomFog then pcall(State.CustomFog.clear) end
    if State.FullBright then pcall(State.FullBright.clear) end
    if State.WeaponChams then pcall(State.WeaponChams.clear) end
    if Combat.clearBulletTraceTracker then pcall(Combat.clearBulletTraceTracker) end
    if State.HitFeedback then pcall(State.HitFeedback.clear) end
    if State.CashESP then pcall(State.CashESP.stop) end
    pcall(State.CarFlyCleanup)
    if State.Highlight then
        pcall(function()
            State.Highlight.Adornee = nil
            State.Highlight:Destroy()
        end)
        State.Highlight = nil
    end
    for player, e in pairs(State.Players) do
        pcall(function() if e.Gui then e.Gui:Destroy() end end)
        pcall(function() if e.Glow then e.Glow:Destroy() end end)
        pcall(function() if e.Tracer then e.Tracer:Destroy() end end)
        State.Players[player] = nil
    end
    table.clear(State.PlayerList)
    State.Target, State.TargetPart, State.TargetPos, State.TargetDist, State.TargetScreenDist, State.TargetSeated = nil, nil, nil, nil, nil, nil
    State.TargetVehicle, State.TargetScreen, State.TargetValidAt = nil, nil, 0
    State.SilentPart, State.SilentPos, State.SilentPartValid = nil, nil, false
    State.SilentHoldPart, State.SilentHoldPos, State.SilentHoldUntil = nil, nil, 0
    State.RedirectUntil, State.LastFireStamp, State.MouseDown = 0, 0, false
    State.AutoFireRedirect = false
    if State.VehicleSeats then table.clear(State.VehicleSeats) end
    if State.VehicleExcludes then table.clear(State.VehicleExcludes) end
    if State.VehicleSet then table.clear(State.VehicleSet) end
    State.VehicleScanStack = nil
    if State.TrackedToolConn then pcall(function() State.TrackedToolConn:Disconnect() end) end
    State.TrackedTool, State.TrackedToolConn = nil, nil
    State.NoRecoilLastCF, State.NoRecoilYawSens, State.NoRecoilPitchSens = nil, nil, nil
    for _, kind in ipairs(MARKER_KINDS) do
        local bucket = (State.Markers and State.Markers[kind]) or Markers[kind]
        for inst, entry in pairs(bucket) do
            pcall(function() if entry.Gui then entry.Gui:Destroy() end end)
            bucket[inst] = nil
        end
    end
    if State.MarkerScan then State.MarkerScan.Active = false; State.MarkerScan.List = nil; State.MarkerScan.Stack = nil end
    table.clear(State.MarkerAdded or {})
    table.clear(State.MarkerAddedList or {})
    for kind, sound in pairs(State.SoundCache or {}) do
        pcall(function() if sound then sound:Destroy() end end)
        State.SoundCache[kind] = nil
    end
    if State.MenuBlur then
        pcall(function() State.MenuBlur:Destroy() end)
        State.MenuBlur = nil
    end
    if State.Overlay then pcall(function() State.Overlay:Destroy() end); State.Overlay = nil end
    if State.MenuGui then pcall(function() State.MenuGui:Destroy() end); State.MenuGui = nil end
    State.MenuRoot, State.MenuSidebar, State.MenuBody = nil, nil, nil
    UIRefs.MenuBody, UIRefs.MenuSidebar, UIRefs.MenuRoot = nil, nil, nil
    UIRefs.Island, UIRefs.CollapsedView, UIRefs.Indicator = nil, nil, nil
    if State.ToastGui then pcall(function() State.ToastGui:Destroy() end); State.ToastGui = nil end
end


end)();
