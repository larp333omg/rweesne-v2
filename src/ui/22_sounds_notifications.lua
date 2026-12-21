-- ============================================================================
-- MODULE: ui/22_sounds_notifications.lua
-- Звуки, Toast-уведомления и всплывающие карточки.
-- ============================================================================
(function()
-- ---------------------------------------------------------------------------
-- Sounds + notifications
-- ---------------------------------------------------------------------------
State.SoundCache = {}
function State.PlaySound(kind)
    if not Config.Sounds then return end
    local id = kind == "alert" and "rbxassetid://6895079853" or (kind == "config" and "rbxassetid://6895079853" or "rbxassetid://6895079853")
    local sound = State.SoundCache[kind]
    if not sound or not sound.Parent then
        local ok, s = pcall(function()
            return new("Sound", {
                Name = "RWEESNE_Sound_" .. tostring(kind), SoundId = id, Volume = 0.35,
                PlaybackSpeed = kind == "alert" and 1.35 or (kind == "config" and 0.9 or 1),
                Parent = State.MenuGui or PlayerGui,
            })
        end)
        if not ok or not s then return end
        State.SoundCache[kind] = s
        sound = s
    end
    pcall(function()
        sound.TimePosition = 0
        sound:Play()
    end)
end

function UIRefs.ensureToastGui()
    if State.ToastGui and State.ToastGui.Parent then return State.ToastGui end
    local gui = new("ScreenGui", {
        Name = "RWEESNE_Notifications_v2", IgnoreGuiInset = true, ResetOnSpawn = false,
        DisplayOrder = 130, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = PlayerGui,
    })
    local list = new("Frame", {
        Name = "ToastList", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14),
        Size = UDim2.fromOffset(310, 10), AutomaticSize = Enum.AutomaticSize.Y, Parent = gui,
    })
    local layout = new("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right, Parent = list,
    })
    State.ToastGui, State.ToastList = gui, list
    return gui
end

State.ToastOrder = 0
function State.Notify(title, body, kind, duration)
    if not Config.Notifications then return end
    local ok = pcall(function()
        local gui = UIRefs.ensureToastGui()
        local th = UIRefs.theme()
        local accent = th.Accent
        if kind == "police" then accent = Config.ESP.PoliceColor
        elseif kind == "criminal" then accent = Config.ESP.CriminalColor
        elseif kind == "success" then accent = th.Success
        elseif kind == "danger" then accent = th.Danger end
        State.ToastOrder += 1
        local card = new("Frame", {
            Name = "Toast", BackgroundColor3 = th.Sidebar, BackgroundTransparency = 0.08, BorderSizePixel = 0,
            Size = UDim2.fromOffset(304, body and 58 or 42), LayoutOrder = -State.ToastOrder, ClipsDescendants = true, Parent = State.ToastList,
        }, { corner(10) })
        new("UIStroke", { Color = accent, Thickness = 1.1, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
        new("Frame", {
            Name = "Accent", BackgroundColor3 = accent, BackgroundTransparency = 0, BorderSizePixel = 0,
            Size = UDim2.new(0, 3, 1, -12), Position = UDim2.new(0, 7, 0, 6), Parent = card,
        }, { corner(2) })
        local titleLabel = new("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(18, body and 8 or 10), Size = UDim2.new(1, -28, 0, 20),
            Font = Enum.Font.GothamBold, TextSize = 13.5, TextColor3 = th.Text, Text = tostring(title or ""),
            TextXAlignment = Enum.TextXAlignment.Left, Parent = card,
        })
        local bodyLabel
        if body and body ~= "" then
            bodyLabel = new("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 28), Size = UDim2.new(1, -28, 0, 20),
                Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = th.SubText, Text = tostring(body),
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
            })
        end
        card.Position = UDim2.fromOffset(320, 0)
        tween(card, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0) })
        task.delay(duration or 3, function()
            if card and card.Parent then
                tween(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
                if bodyLabel then tween(bodyLabel, TweenInfo.new(0.18), { TextTransparency = 1 }) end
                tween(titleLabel, TweenInfo.new(0.18), { TextTransparency = 1 })
                task.delay(0.24, function() if card and card.Parent then pcall(function() card:Destroy() end) end end)
            end
        end)
    end)
    return ok
end


end)();
