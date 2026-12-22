-- ============================================================================
-- MODULE: app/27_input.lua
-- Глобальный ввод: захват клавиш, перетаскивание окна, слайдеры, пружина окна.
-- ============================================================================
local stepWindowSpring, onGlobalInputBegan, onGlobalInputChanged, onGlobalInputEnded = (function()
-- ============================================================================
-- KEYBINDS / DRAG / SLIDER INPUT / BOOTSTRAP / CLEANUP
-- ============================================================================
function UIRefs.cancelKeyCapture()
    local cap = State.CaptureKey
    State.CaptureKey = nil
    if cap and cap.Path then
        local apply = UIRefs.UIApply[cap.Path]
        if apply then pcall(apply) end
    end
end

function UIRefs.beginKeyCapture(path, button)
    if not State.Alive then return end
    State.CaptureKey = { Path = path, Button = button }
    local apply = UIRefs.UIApply[path]
    if apply then pcall(apply) end
    if State.PlaySound then pcall(State.PlaySound, "click") end
end

local function featureToggleFromKey(path, titleKey)
    if not State.Alive or Util.isTyping() then return end
    local newVal = not (Util.getPath(path) == true)
    Util.commitConfig(path, newVal)
    if path == "Rage.CarFly" and not newVal and State.CarFlyCleanup then pcall(State.CarFlyCleanup) end
    if path == "Camera.Freecam" and not newVal and State.Freecam and State.Freecam.stop then pcall(State.Freecam.stop) end
    if State.PlaySound then pcall(State.PlaySound, "toggle") end
    if State.Notify then pcall(State.Notify, Locale.t(titleKey), Locale.t(newVal and "status.on" or "status.off"), newVal and "success" or "info", 1.6) end
end

local function stepWindowSpring(deltaTime)
    local spring = State.WindowSpring
    local root = State.MenuRoot
    if not spring or not root or not root.Parent then return end

    local dt = math.clamp(tonumber(deltaTime) or (1 / 60), 1 / 240, 1 / 30)
    local stiffness = 205
    local damping = 20.5

    spring.VelX += (spring.TargetX - spring.PosX) * stiffness * dt
    spring.VelY += (spring.TargetY - spring.PosY) * stiffness * dt
    local dragDamping = math.exp(-damping * dt)
    spring.VelX *= dragDamping
    spring.VelY *= dragDamping
    spring.PosX += spring.VelX * dt
    spring.PosY += spring.VelY * dt

    root.Position = UDim2.new(0.5, spring.PosX, 0.5, spring.PosY)
    root.Rotation = math.clamp(-spring.VelX * 0.005 - spring.VelY * 0.0015, -3.5, 3.5)

    local errorX = math.abs(spring.TargetX - spring.PosX)
    local errorY = math.abs(spring.TargetY - spring.PosY)
    if errorX < 0.35 and errorY < 0.35
        and math.abs(spring.VelX) < 2.5 and math.abs(spring.VelY) < 2.5
        and State.WindowDrag == nil then
        root.Position = UDim2.new(0.5, spring.TargetX, 0.5, spring.TargetY)
        root.Rotation = 0
        State.WindowSpring = nil
    end
end

local function onGlobalInputBegan(input, processed)
    if not State.Alive then return end
    -- Key capture mode for keybind buttons.
    if State.CaptureKey then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Unknown then
                UIRefs.cancelKeyCapture()
            else
                local path = State.CaptureKey.Path
                State.CaptureKey = nil
                Util.commitConfig(path, input.KeyCode)
                local apply = UIRefs.UIApply[path]
                if apply then pcall(apply) end
                if State.PlaySound then pcall(State.PlaySound, "toggle") end
                if UIRefs.refreshChrome then pcall(UIRefs.refreshChrome) end
            end
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            -- Clicking away while waiting for a key must cancel capture mode,
            -- otherwise State.CaptureKey stays set and Util.isTyping() blocks
            -- the FOV ring / aim logic forever.
            UIRefs.cancelKeyCapture()
        end
        return
    end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if Util.isTyping() then return end
        if input.KeyCode == Config.ToggleKey then
            UIRefs.toggleMenu()
        elseif input.KeyCode == Config.Rage.CarFlyKey then
            featureToggleFromKey("Rage.CarFly", "label.carfly")
        elseif input.KeyCode == Config.Rage.AutoFireKey then
            featureToggleFromKey("Rage.AutoFire", "label.autofire")
        elseif Config.Camera and input.KeyCode == Config.Camera.FreecamKey then
            featureToggleFromKey("Camera.Freecam", "label.freecam")
        end
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if not State.MenuOpen and State.WindowDrag == nil and (input.UserInputType == Enum.UserInputType.Touch or not processed) then
            local now = os.clock()
            State.MouseDown = true
            State.LastFireStamp = now
            if Config.Aim.Silent and State.SilentPartValid then
                State.RedirectUntil = math.max(State.RedirectUntil or 0, now + 0.15)
            end
            if Config.ESP.BulletTrace then pcall(Combat.scheduleBulletTraceFallback, now) end
        end
    end
end

local function onGlobalInputChanged(input)
    if not State.Alive then return end
    if State.Freecam and State.Freecam.Active and not State.MenuOpen and not Util.isTyping()
        and input.UserInputType == Enum.UserInputType.MouseMovement then
        local d = input.Delta
        local look = State.Freecam.Look
        State.Freecam.Look = Vector2.new(look.X + d.X, look.Y + d.Y)
    end
    local drag = State.WindowDrag
    if drag then
        local pointer = nil
        if drag.InputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement then
            local okPointer, mousePosition = pcall(function() return UserInputService:GetMouseLocation() end)
            pointer = (okPointer and mousePosition) or input.Position
        elseif drag.InputType == Enum.UserInputType.Touch
            and input.UserInputType == Enum.UserInputType.Touch
            and input == drag.InputObject then
            pointer = input.Position
        end
        if pointer then
            local dx = pointer.X - drag.StartX
            local dy = pointer.Y - drag.StartY
            if not drag.Moved and (math.abs(dx) > 4 or math.abs(dy) > 4) then
                drag.Moved = true
            end
            if drag.Moved and drag.Spring then
                local root = State.MenuRoot
                if root then
                    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                    local halfW, halfH = root.AbsoluteSize.X * 0.5, root.AbsoluteSize.Y * 0.5
                    local wantedX, wantedY = drag.OffX + dx, drag.OffY + dy
                    local minX, maxX = halfW + 10 - vp.X * 0.5, vp.X - halfW - 10 - vp.X * 0.5
                    local minY, maxY = halfH + 10 - vp.Y * 0.5, vp.Y - halfH - 10 - vp.Y * 0.5
                    if minX <= maxX then wantedX = math.clamp(wantedX, minX, maxX) end
                    if minY <= maxY then wantedY = math.clamp(wantedY, minY, maxY) end
                    drag.Spring.TargetX = wantedX
                    drag.Spring.TargetY = wantedY
                end
            end
        end
        return
    end
    if State.ColorDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        pcall(State.ColorDrag.Fn, input.Position)
        return
    end
    local slider = State.SliderDrag
    if slider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        if slider.Track and slider.Track.Parent then
            slider.Update(input.Position.X)
            return
        end
        State.SliderDrag = nil
    end
end

local function onGlobalInputEnded(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        State.MouseDown = false
        local drag = State.WindowDrag
        local matchingDragEnd = drag and (
            (drag.InputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)
            or (drag.InputType == Enum.UserInputType.Touch and input == drag.InputObject)
        )
        if matchingDragEnd then
            State.WindowDrag = nil
            if not drag.Moved then
                State.WindowSpring = nil
                if drag.Click and State.Alive then pcall(drag.Click) end
            end
        end
        if State.SliderDrag then
            State.SliderDrag = nil
            if State.PlaySound then pcall(State.PlaySound, "click") end
        end
        State.ColorDrag = nil
    end
end


return stepWindowSpring, onGlobalInputBegan, onGlobalInputChanged, onGlobalInputEnded
end)();
