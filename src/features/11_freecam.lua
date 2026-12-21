-- ============================================================================
-- MODULE: features/11_freecam.lua
-- Свободная камера (WASD, мышь, Space/Ctrl).
-- ============================================================================
(function()
-- ============================================================================
-- FREECAM  (detached camera: mouse look, WASD, Space up, LeftCtrl down)
-- ============================================================================
State.Freecam = {
    Active = false, CF = nil, Yaw = 0, Pitch = 0, LastType = nil, Look = Vector2.zero,
}
function State.Freecam.stop()
    local fc = State.Freecam
    if not fc.Active then return end
    fc.Active, fc.CF = false, nil
    fc.Look = Vector2.zero
    local cam = workspace.CurrentCamera
    if cam then
        local t = fc.LastType
        if t == nil or t == Enum.CameraType.Scriptable then t = Enum.CameraType.Custom end
        pcall(function() cam.CameraType = t end)
    end
    fc.LastType = nil
end
function State.Freecam.step(dt)
    local fc = State.Freecam
    if not State.Alive then State.Freecam.stop(); return end
    local enabled = Config.Camera and Config.Camera.Freecam == true
    local hum = Util.getLocalHumanoid()
    if not enabled or not hum or hum.Health <= 0 then
        State.Freecam.stop()
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then State.Freecam.stop(); return end
    if not fc.Active then
        local camCF = cam.CFrame
        local rx, ry = camCF:ToOrientation()
        fc.Pitch, fc.Yaw = rx, ry
        fc.CF = camCF
        fc.LastType = cam.CameraType
        fc.Active = true
        fc.Look = Vector2.zero
        pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
    end
    local blocked = State.MenuOpen or Util.isTyping()
    local look = fc.Look
    fc.Look = Vector2.zero
    if not blocked then
        local sens = 0.0026
        fc.Yaw -= look.X * sens
        fc.Pitch = math.clamp(fc.Pitch - look.Y * sens, -math.rad(88), math.rad(88))
    end
    local basePos = (fc.CF and fc.CF.Position) or cam.CFrame.Position
    local cf = CFrame.new(basePos) * CFrame.fromOrientation(fc.Pitch, fc.Yaw, 0)
    if not blocked then
        local speed = math.clamp(tonumber(Config.Camera.FreecamSpeed) or 60, 5, 500)
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
        if move.Magnitude > 0.001 then
            local stepDt = math.clamp(dt or (1 / 60), 1 / 240, 0.1)
            local pos = cf.Position + move.Unit * speed * stepDt
            cf = CFrame.new(pos) * (cf - cf.Position)
        end
    end
    fc.CF = cf
    if cam.CameraType ~= Enum.CameraType.Scriptable then
        pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
    end
    pcall(function() cam.CFrame = cf end)
end


end)();
