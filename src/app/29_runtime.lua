-- ============================================================================
-- MODULE: app/29_runtime.lua
-- Привязка RenderStep/Heartbeat циклов и анимация нажатия кнопок.
-- ============================================================================
local bindAllRuntime, bindMenuClickFeedback = (function()
local function bindAllRuntime()
    bindRender("RWEESNE_Freecam", Enum.RenderPriority.Camera.Value + 1, function(dt)
        if State.Alive then pcall(State.Freecam.step, dt) end
    end)
    bindRender("RWEESNE_Visuals", Enum.RenderPriority.Camera.Value + 2, function()
        if not State.Alive then return end
        pcall(State.Aspect43.update)
        pcall(State.CameraFov.update)
        pcall(Entities.updatePlayers)
        local cam = workspace.CurrentCamera
        if cam then
            local root = Util.getLocalRoot()
            pcall(Entities.renderEsp, cam, root and root.Position or Vector3.zero)
            pcall(Markers.update)
        end
    end)
    bindRender("RWEESNE_Aim", Enum.RenderPriority.Camera.Value + 3, function(dt)
        if State.Alive then pcall(Aim.update, dt) end
    end)
    bindRender("RWEESNE_Aimlock", Enum.RenderPriority.Last.Value - 2, function(dt)
        if State.Alive then pcall(Combat.stepAimlock, dt) end
    end)
    bindRender("RWEESNE_CarFly", Enum.RenderPriority.Camera.Value - 1, function(dt)
        if State.Alive then pcall(CarFly.step, dt) end
    end)
    bindRender("RWEESNE_Spin", Enum.RenderPriority.Last.Value - 1, function(dt)
        if State.Alive then pcall(Combat.stepSpin, dt) end
    end)
    bindRender("RWEESNE_NoRecoil", Enum.RenderPriority.Last.Value, function()
        if State.Alive then pcall(Combat.stepNoRecoil) end
    end)
    connect(RunService.Heartbeat, function()
        if not State.Alive then return end
        pcall(Combat.heartbeat)
        pcall(Combat.updateBulletTraceTracker)
        pcall(CashESP.update)
        pcall(Interactions.step)
        pcall(Util.stepAlerts)
        pcall(Combat.stepSpeed)
        pcall(State.Skin.update)
        pcall(State.WeaponChams.update)
        pcall(State.HitFeedback.step)
        local now = os.clock()
        if State.AutoSaveAt > 0 and now >= State.AutoSaveAt then
            State.AutoSaveAt = 0
            pcall(Util.configAutoSave)
        end
    end)
    connect(UserInputService.InputBegan, onGlobalInputBegan)
    connect(UserInputService.InputChanged, onGlobalInputChanged)
    connect(UserInputService.InputEnded, onGlobalInputEnded)
    connect(UserInputService.WindowFocusReleased, function()
        State.MouseDown = false
        State.WindowDrag, State.WindowSpring, State.SliderDrag, State.ColorDrag = nil, nil, nil, nil
        local root = State.MenuRoot
        if root and root.Parent then root.Rotation = 0 end
    end)
    connect(RunService.RenderStepped, stepWindowSpring)
end

local function bindMenuClickFeedback(root)
    if not root then return end
    State.ClickFeedbackBound = State.ClickFeedbackBound or setmetatable({}, { __mode = "k" })

    local function bindButton(button)
        if not button or not (button:IsA("TextButton") or button:IsA("ImageButton")) then return end
        if State.ClickFeedbackBound[button] then return end
        State.ClickFeedbackBound[button] = true

        local scale = Instance.new("UIScale")
        scale.Name = "RWEESNE_ClickScale"
        scale.Scale = 1
        scale.Parent = button

        local pressed = false
        local hover = false
        local function animate(target, duration, style, direction)
            if not scale.Parent then return end
            tween(scale, TweenInfo.new(duration, style or Enum.EasingStyle.Back, direction or Enum.EasingDirection.Out), {
                Scale = target,
            })
        end

        connect(button.MouseButton1Down, function()
            pressed = true
            animate(0.94, 0.075, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        end)
        connect(button.MouseButton1Up, function()
            pressed = false
            animate(hover and 1.025 or 1.0, 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end)
        connect(button.MouseEnter, function()
            hover = true
            if not pressed then animate(1.015, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end
        end)
        connect(button.MouseLeave, function()
            hover = false
            if pressed then pressed = false end
            animate(1.0, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end)
    end

    for _, descendant in ipairs(root:GetDescendants()) do bindButton(descendant) end
    connect(root.DescendantAdded, function(descendant)
        task.defer(function()
            if State.Alive and descendant.Parent then bindButton(descendant) end
        end)
    end)
end


return bindAllRuntime, bindMenuClickFeedback
end)();
