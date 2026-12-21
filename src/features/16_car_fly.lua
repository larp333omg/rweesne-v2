-- ============================================================================
-- MODULE: features/16_car_fly.lua
-- Полёт на транспорте (Car Fly).
-- ============================================================================
local CarFly = (function()
-- ============================================================================
-- CAR FLY
-- ============================================================================
local CarFly = { Part = nil, Attachment = nil, Constraint = nil, Align = nil, NoCollide = nil, Velocity = Vector3.zero, NextCollide = 0, SeatConn = nil }

function CarFly.cleanup()
    local constraint, attachment, align = CarFly.Constraint, CarFly.Attachment, CarFly.Align
    local conn, saved = CarFly.SeatConn, CarFly.NoCollide
    CarFly.Constraint, CarFly.Attachment, CarFly.Part, CarFly.Align = nil, nil, nil, nil
    CarFly.SeatConn, CarFly.Velocity, CarFly.NextCollide = nil, Vector3.zero, 0
    CarFly.YawOffset = 0
    if conn then pcall(function() conn:Disconnect() end) end
    if constraint then pcall(function() constraint:Destroy() end) end
    if align then pcall(function() align:Destroy() end) end
    if attachment then pcall(function() attachment:Destroy() end) end
    CarFly.NoCollide = nil
    if saved then
        for part, canCollide in pairs(saved) do
            pcall(function()
                if part and part.Parent then part.CanCollide = canCollide end
            end)
        end
    end
end
State.CarFlyCleanup = CarFly.cleanup

local function carFlySavePart(saved, part)
    if not part or not part:IsA("BasePart") then return end
    if saved[part] == nil then
        local ok, cc = pcall(function() return part.CanCollide end)
        saved[part] = (ok and cc) or false
    end
end

local function carFlyRefreshNoCollide(root, char)
    local saved = CarFly.NoCollide
    if not saved then saved = {}; CarFly.NoCollide = saved end
    pcall(function()
        for _, part in ipairs(root:GetConnectedParts(true)) do carFlySavePart(saved, part) end
    end)
    local model, anc = nil, root.Parent
    while anc and anc ~= workspace and anc ~= char do
        if anc:IsA("Model") then model = anc; break end
        anc = anc.Parent
    end
    if model then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then carFlySavePart(saved, d) end
        end
    end
    if char then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then carFlySavePart(saved, d) end
        end
    end
end

local function carFlyApplyVelocity(constraint, velocity, root)
    pcall(function() constraint.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector end)
    local applied = pcall(function() constraint.VectorVelocity = velocity end)
    if not applied then applied = pcall(function() constraint.Velocity = velocity end) end
    if not applied and root then pcall(function() root.AssemblyLinearVelocity = velocity end) end
end

function CarFly.step(dt)
    if not State.Alive or not Config.Rage.CarFly then
        if CarFly.Part or CarFly.Constraint or CarFly.Attachment or CarFly.Align or CarFly.NoCollide or CarFly.SeatConn then
            CarFly.cleanup()
        end
        return
    end
    local char = Util.getLocalCharacter()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = nil
    if hum and hum.Health > 0 then
        local ok, sp = pcall(function() return hum.SeatPart end)
        if ok and sp and sp:IsA("BasePart") and sp:IsDescendantOf(workspace) then seat = sp end
    end
    if not seat then
        CarFly.cleanup()
        return
    end
    if not CarFly.SeatConn and hum then
        CarFly.SeatConn = Util.connect(hum:GetPropertyChangedSignal("SeatPart"), function()
            local still = false
            pcall(function() still = hum.SeatPart ~= nil and hum.Health > 0 end)
            if not still then CarFly.cleanup() end
        end)
    end
    local root = seat
    local okR, ar = pcall(function() return seat.AssemblyRootPart end)
    if okR and ar and ar:IsA("BasePart") then root = ar end
    if root.Anchored then CarFly.cleanup(); return end
    if CarFly.Part ~= root or not CarFly.Constraint or not CarFly.Constraint.Parent or not CarFly.Attachment or not CarFly.Attachment.Parent or not CarFly.Align or not CarFly.Align.Parent then
        CarFly.cleanup()
        local attachment = new("Attachment", { Name = "RWEESNE_CarFlyAttachment", Parent = root })
        local constraint = new("LinearVelocity", { Name = "RWEESNE_CarFlyVelocity", Attachment0 = attachment, Parent = root })
        pcall(function() constraint.RelativeTo = Enum.ActuatorRelativeTo.World end)
        pcall(function() constraint.ForceLimitsEnabled = false end)
        pcall(function() constraint.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector end)
        local okF = pcall(function() constraint.MaxForce = math.huge end)
        if not okF then pcall(function() constraint.MaxForce = Vector3.new(1e6, 1e6, 1e6) end) end
        local align = new("AlignOrientation", { Name = "RWEESNE_CarFlyOrientation", Attachment0 = attachment, Parent = root })
        pcall(function() align.Mode = Enum.OrientationAlignmentMode.OneAttachment end)
        pcall(function() align.AlignType = Enum.AlignType.AllAxes end)
        pcall(function() align.PrimaryAxisOnly = false end)
        pcall(function() align.RigidityEnabled = false end)
        pcall(function() align.MaxTorque = math.huge end)
        pcall(function() align.MaxAngularVelocity = math.rad(720) end)
        pcall(function() align.Responsiveness = 35 end)
        pcall(function() align.CFrame = root.CFrame end)
        CarFly.Part, CarFly.Attachment, CarFly.Constraint, CarFly.Align = root, attachment, constraint, align
        -- Yaw between the chassis root's LookVector and the seat's facing, so
        -- turning the car works even when the root part is not aligned with
        -- the nose of the vehicle.
        local yawOffset = 0
        pcall(function()
            local rootCF, seatCF = root.CFrame, seat.CFrame
            local rl = Vector3.new(rootCF.LookVector.X, 0, rootCF.LookVector.Z)
            local sl = Vector3.new(seatCF.LookVector.X, 0, seatCF.LookVector.Z)
            if rl.Magnitude > 0.05 and sl.Magnitude > 0.05 then
                rl, sl = rl.Unit, sl.Unit
                yawOffset = math.atan2(rl:Cross(sl).Y, rl:Dot(sl))
            end
        end)
        CarFly.YawOffset = yawOffset
    end
    local now = os.clock()
    if now >= (CarFly.NextCollide or 0) then
        CarFly.NextCollide = now + 0.25
        carFlyRefreshNoCollide(root, char)
    end
    if CarFly.NoCollide then
        for part in pairs(CarFly.NoCollide) do
            local ok = pcall(function()
                if part.Parent and part.CanCollide then part.CanCollide = false end
            end)
            if not ok then CarFly.NoCollide[part] = nil end
        end
    end
    local cam = workspace.CurrentCamera
    local camCF = cam and cam.CFrame
    local camLook = camCF and camCF.LookVector or Vector3.new(0, 0, -1)
    -- Horizontal-only camera basis so W/S never sink or lift the car; vertical
    -- movement is controlled by Space/Ctrl (E/Q/C also work).
    local forward = Vector3.new(camLook.X, 0, camLook.Z)
    if forward.Magnitude < 0.05 then forward = Vector3.new(0, 0, -1) end
    forward = forward.Unit
    local right = forward:Cross(Vector3.new(0, 1, 0))
    if right.Magnitude < 0.05 then right = Vector3.new(1, 0, 0) end
    right = right.Unit
    local move = Vector3.zero
    if not Util.isTyping() then
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += forward end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= forward end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += right end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= right end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then move -= Vector3.new(0, 1, 0) end
    end
    if move.Magnitude > 1 then move = move.Unit end
    -- Turn the vehicle so its nose points along the direction of the WASD keys.
    local rootCF = root.CFrame
    local flatMove = Vector3.new(move.X, 0, move.Z)
    local desiredLook
    if flatMove.Magnitude > 0.05 then
        local faceDir = flatMove.Unit
        local yawOffset = tonumber(CarFly.YawOffset) or 0
        if math.abs(yawOffset) > 0.001 then
            faceDir = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), -yawOffset):VectorToWorldSpace(faceDir)
        end
        desiredLook = faceDir
    else
        local curLook = Vector3.new(rootCF.LookVector.X, 0, rootCF.LookVector.Z)
        if curLook.Magnitude < 0.05 then curLook = Vector3.new(rootCF.UpVector.X, 0, rootCF.UpVector.Z) end
        if curLook.Magnitude < 0.05 then curLook = Vector3.new(0, 0, -1) end
        desiredLook = curLook.Unit
    end
    local align = CarFly.Align
    if align and align.Parent then
        local targetCF = CFrame.lookAt(rootCF.Position, rootCF.Position + desiredLook, Vector3.new(0, 1, 0))
        pcall(function()
            align.RigidityEnabled = false
            align.Responsiveness = 35
            align.CFrame = targetCF
        end)
    end
    local speed = math.clamp(tonumber(Config.Rage.CarFlySpeed) or 120, 10, 1000)
    local targetVel = move * speed
    local stepDt = math.clamp(tonumber(dt) or (1 / 60), 1 / 240, 0.1)
    local blend = 1 - math.exp(-stepDt * 14)
    local curVel = (CarFly.Velocity or Vector3.zero):Lerp(targetVel, blend)
    if curVel.Magnitude < 0.05 and targetVel.Magnitude < 0.05 then curVel = Vector3.zero end
    CarFly.Velocity = curVel
    carFlyApplyVelocity(CarFly.Constraint, curVel, root)
end


return CarFly
end)();
