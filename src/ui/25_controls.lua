-- ============================================================================
-- MODULE: ui/25_controls.lua
-- Фабрики элементов управления: тумблеры, слайдеры, выбор, цвет, клавиши, кастомное небо.
-- ============================================================================
local PAGE_DEFS = (function()
local function fieldLabelKey(field)
    return FIELD_LABELS[field.path] or "label.esp"
end

local function labelPrefixText(labelKey, prefixKey)
    local text = Locale.t(labelKey)
    if prefixKey then text = text .. "   ·   " .. Locale.t(prefixKey) end
    return text
end

local function formatSliderValue(field, v)
    if field.step and field.step < 1 then return string.format("%.2f", v) end
    return string.format("%d", math.floor((tonumber(v) or 0) + 0.5))
end

function UIRefs.buildCustomSkyControl(parent, order)
    local th = UIRefs.theme()
    local headerHeight = 42
    local optionHeight = 29
    local optionGap = 4
    local menuTop = 47
    local menuHeight = 8 + #CUSTOM_SKY_OPTIONS * (optionHeight + optionGap) - optionGap
    local expanded = false
    local expandToken = 0

    local row = new("Frame", {
        Name = "Row_CustomSky", BackgroundColor3 = th.Element,
        BackgroundTransparency = th.ElementAlpha, BorderSizePixel = 0,
        ClipsDescendants = true, LayoutOrder = order or 0,
        Size = UDim2.new(1, 0, 0, headerHeight), Parent = parent,
    }, { corner(8) })
    local rowStroke = new("UIStroke", {
        Color = th.Stroke, Thickness = 1, Transparency = 0.5,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = row,
    })
    UIRefs.themeBind(row, "BackgroundColor3", "Element")
    UIRefs.themeBind(row, "BackgroundTransparency", nil, "ElementAlpha")
    UIRefs.themeBind(rowStroke, "Color", "Stroke")

    -- One header button handles left-click toggle and right-click preset list.
    -- There is intentionally no textual ON/OFF label; the small status dot is enough.
    local header = new("TextButton", {
        Name = "CustomSkyHeader", Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, headerHeight), BackgroundTransparency = 1,
        AutoButtonColor = false, Text = "", ZIndex = 3, Parent = row,
    })
    local title = new("TextLabel", {
        Name = "Title", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 2), Size = UDim2.new(1, -92, 0, 19),
        Font = Enum.Font.GothamMedium, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = th.Text,
        Text = Locale.t("label.customsky"), ZIndex = 4, Parent = header,
    })
    local subtitle = new("TextLabel", {
        Name = "SelectedSky", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 21), Size = UDim2.new(1, -92, 0, 16),
        Font = Enum.Font.Gotham, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = th.SubText,
        Text = "15983996673", ZIndex = 4, Parent = header,
    })
    local statusDot = new("TextLabel", {
        Name = "StatusDot", BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0),
        Size = UDim2.fromOffset(12, 18), Font = Enum.Font.GothamBlack,
        TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center,
        TextColor3 = th.Off, Text = "●", ZIndex = 4, Parent = header,
    })
    local arrow = new("TextLabel", {
        Name = "Arrow", BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -15, 0.5, 0),
        Size = UDim2.fromOffset(14, 20), Font = Enum.Font.GothamBold,
        TextSize = 13, TextColor3 = th.SubText, Text = "▾", ZIndex = 4, Parent = header,
    })

    local menu = new("Frame", {
        Name = "SkyChoices", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, menuTop), Size = UDim2.new(1, -16, 0, menuHeight),
        Visible = false, ZIndex = 5, Parent = row,
    })
    local optionButtons = {}

    local function refresh()
        if not row.Parent then return end
        local theme = UIRefs.theme()
        local enabled = Config.Sky and Config.Sky.Enabled == true
        local selected = tostring(Config.Sky and Config.Sky.Selected or CUSTOM_SKY_OPTIONS[1].Id)
        local selectedName = CUSTOM_SKY_OPTIONS[1].Name
        for _, option in ipairs(CUSTOM_SKY_OPTIONS) do
            if option.Id == selected then selectedName = option.Name; break end
        end
        title.Text = Locale.t("label.customsky")
        subtitle.Text = selectedName .. "  •  " .. selected
        statusDot.TextColor3 = (State.CustomSky and State.CustomSky.LastError)
            and theme.Danger or (State.CustomSky and State.CustomSky.LoadingId and theme.Accent or (enabled and theme.Success or theme.Off))
        arrow.Text = "▾"
        for index, option in ipairs(CUSTOM_SKY_OPTIONS) do
            local button = optionButtons[index]
            local chosen = option.Id == selected
            if button and button.Parent then
                button.Text = (chosen and "✓  " or "   ") .. option.Name .. "   •   " .. option.Id
                button.BackgroundColor3 = chosen and theme.Accent or theme.Input
                button.TextColor3 = chosen and theme.AccentText or theme.SubText
            end
        end
    end

    for index, option in ipairs(CUSTOM_SKY_OPTIONS) do
        local button = new("TextButton", {
            Name = "SkyOption" .. index,
            Position = UDim2.fromOffset(0, 8 + (index - 1) * (optionHeight + optionGap)),
            Size = UDim2.new(1, 0, 0, optionHeight),
            BackgroundColor3 = th.Input, BackgroundTransparency = 1,
            BorderSizePixel = 0, AutoButtonColor = false,
            Font = Enum.Font.GothamMedium, TextSize = 11,
            TextColor3 = th.SubText, TextTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = option.Name .. "   •   " .. option.Id,
            ZIndex = 6, Parent = menu,
        }, { corner(6), new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 1 }) })
        button.MouseButton1Click:Connect(function()
            if not State.Alive then return end
            Util.commitConfig("Sky.Selected", option.Id)
            if not Config.Sky.Enabled then Util.commitConfig("Sky.Enabled", true) end
            if State.PlaySound then pcall(State.PlaySound, "toggle") end
            local token = expandToken + 1
            expandToken = token
            expanded = false
            tween(row, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, headerHeight),
            })
            tween(arrow, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = 0 })
            for _, optionButton in ipairs(optionButtons) do
                tween(optionButton, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    BackgroundTransparency = 1, TextTransparency = 1,
                })
            end
            task.delay(0.25, function()
                if expandToken == token and menu.Parent then menu.Visible = false end
            end)
        end)
        optionButtons[index] = button
    end

    local function setExpanded(value)
        value = value and true or false
        if expanded == value then return end
        expanded = value
        expandToken += 1
        local token = expandToken
        if expanded then
            menu.Visible = true
            row.Size = UDim2.new(1, 0, 0, headerHeight)
            for index, button in ipairs(optionButtons) do
                local baseY = 4 + (index - 1) * (optionHeight + optionGap)
                button.Position = UDim2.fromOffset(0, baseY + 7)
                button.BackgroundTransparency = 1
                button.TextTransparency = 1
                tween(button, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, (index - 1) * 0.025), {
                    Position = UDim2.fromOffset(0, baseY),
                    BackgroundTransparency = 0.08,
                    TextTransparency = 0,
                })
            end
            tween(row, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, menuTop + menuHeight + 5),
            })
            tween(arrow, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = 180 })
        else
            tween(row, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, headerHeight),
            })
            tween(arrow, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = 0 })
            for _, button in ipairs(optionButtons) do
                tween(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    BackgroundTransparency = 1, TextTransparency = 1,
                })
            end
            task.delay(0.29, function()
                if expandToken == token and not expanded and menu.Parent then menu.Visible = false end
            end)
        end
        if State.PlaySound then pcall(State.PlaySound, "click") end
    end

    header.MouseButton1Click:Connect(function()
        if not State.Alive then return end
        Util.commitConfig("Sky.Enabled", not (Config.Sky and Config.Sky.Enabled == true))
        if State.PlaySound then pcall(State.PlaySound, "toggle") end
    end)
    header.MouseButton2Click:Connect(function()
        setExpanded(not expanded)
    end)

    State.CustomSky.OnStatusChanged = refresh
    UIRefs.addListener("Sky.Enabled", refresh, row)
    UIRefs.addListener("Sky.Selected", refresh, row)
    UIRefs.addThemeCallback(refresh, row)
    UIRefs.addLocaleCallback(refresh, row)
    row.MouseEnter:Connect(function()
        if row.Parent then
            tween(row, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundColor3 = UIRefs.theme().Element:Lerp(Color3.new(1, 1, 1), 0.045),
            })
        end
    end)
    row.MouseLeave:Connect(function()
        if row.Parent then
            tween(row, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundColor3 = UIRefs.theme().Element,
            })
        end
    end)

    UIRefs.CustomSkyRow = row
    refresh()
    return row
end

function UIRefs.buildControl(parent, field, order, prefixKey, fullWidth)
    local path = field.path
    if path == "Sky.Enabled" then
        return UIRefs.buildCustomSkyControl(parent, order)
    end
    local labelKey = fieldLabelKey(field)
    local th = UIRefs.theme()
    local panelTween = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local row = new("Frame", {
        Name = "Row_" .. path:gsub("%.", "_"), BackgroundColor3 = th.Element, BackgroundTransparency = th.ElementAlpha,
        BorderSizePixel = 0, LayoutOrder = order or 0, Size = UDim2.new(1, 0, 0, 40), Parent = parent,
    }, { corner(8) })
    local rowStroke = new("UIStroke", {
        Color = th.Stroke, Thickness = 1, Transparency = 0.5,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = row,
    })
    UIRefs.themeBind(row, "BackgroundColor3", "Element")
    UIRefs.themeBind(row, "BackgroundTransparency", nil, "ElementAlpha")
    UIRefs.themeBind(rowStroke, "Color", "Stroke")

    row.MouseEnter:Connect(function()
        if row.Parent then row.BackgroundColor3 = UIRefs.theme().Element:Lerp(Color3.new(1, 1, 1), 0.05) end
    end)
    row.MouseLeave:Connect(function()
        if row.Parent then row.BackgroundColor3 = UIRefs.theme().Element end
    end)

    local function makeLabel(props)
        local base = {
            BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = th.Text,
            TextXAlignment = Enum.TextXAlignment.Left, Text = labelPrefixText(labelKey, prefixKey), Parent = row,
        }
        if prefixKey then base.TextTruncate = Enum.TextTruncate.AtEnd end
        for k, v in pairs(props or {}) do base[k] = v end
        local label = new("TextLabel", base)
        UIRefs.themeBind(label, "TextColor3", "Text")
        UIRefs.addLocaleCallback(function()
            if label.Parent then label.Text = labelPrefixText(labelKey, prefixKey) end
        end, row)
        return label
    end

    if field.color then
        -- Classic inline HSV color card (40px collapsed, 170px expanded)
        local headerH, expandedH = 40, 170
        local value = Util.getPath(path)
        local hue, sat, val = 0, 1, 1
        if typeof(value) == "Color3" then
            local h0, s0, v0 = value:ToHSV()
            hue = math.min(h0, 0.999)
            sat, val = s0, v0
        end
        local expanded = false
        row.Size = UDim2.new(1, 0, 0, headerH)
        row.ClipsDescendants = true
        local label = makeLabel({ Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -150, 0, headerH) })
        local openHit = new("TextButton", {
            Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -140, 0, headerH),
            BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 2, Parent = row,
        })
        local swatch = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 9), Size = UDim2.fromOffset(22, 22),
            BackgroundColor3 = Color3.fromHSV(hue, sat, val), BorderSizePixel = 0, Text = "",
            AutoButtonColor = false, ZIndex = 3, Parent = row,
        }, { corner(6), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.75 }) })
        local hexBox = new("TextBox", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -44, 0, 8), Size = UDim2.fromOffset(78, 24),
            BackgroundColor3 = th.Background, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12,
            TextColor3 = th.SubText, PlaceholderText = "#RRGGBB", ClearTextOnFocus = false, Text = "#RRGGBB",
            ZIndex = 3, Parent = row,
        }, { corner(6) })
        UIRefs.themeBind(hexBox, "BackgroundColor3", "Background")
        UIRefs.themeBind(hexBox, "TextColor3", "SubText")

        local svFrame = new("Frame", {
            Position = UDim2.fromOffset(14, 52), Size = UDim2.new(1, -62, 0, 104),
            BackgroundColor3 = Color3.fromHSV(hue, 1, 1), BorderSizePixel = 0, Parent = row,
        }, { corner(6) })
        new("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = svFrame,
        }, {
            corner(6),
            new("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1),
                }),
            }),
        })
        new("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = svFrame,
        }, {
            corner(6),
            new("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0),
                }),
            }),
        })
        local svMarker = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1,
            ZIndex = 5, Parent = svFrame,
        }, { corner(6), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })
        local svHit = new("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false,
            Text = "", ZIndex = 4, Parent = svFrame,
        })
        local hueKeys = {}
        for i = 0, 6 do
            table.insert(hueKeys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i == 6 and 0 or i / 6, 1, 1)))
        end
        local hueFrame = new("Frame", {
            Position = UDim2.new(1, -38, 0, 52), Size = UDim2.fromOffset(18, 104),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = row,
        }, { corner(6), new("UIGradient", { Rotation = 90, Color = ColorSequence.new(hueKeys) }) })
        local hueMarker = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 6, 0, 6), BackgroundTransparency = 1,
            ZIndex = 5, Parent = hueFrame,
        }, { corner(3), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })
        local hueHit = new("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false,
            Text = "", ZIndex = 4, Parent = hueFrame,
        })

        local function redraw()
            local c = Color3.fromHSV(hue, sat, val)
            svFrame.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
            svMarker.Position = UDim2.fromScale(sat, 1 - val)
            hueMarker.Position = UDim2.fromScale(0.5, hue)
            swatch.BackgroundColor3 = c
            hexBox.Text = "#" .. c:ToHex():upper()
        end
        local function commitColor()
            Util.commitConfig(path, Color3.fromHSV(hue, sat, val))
        end
        local function syncFromConfig()
            local v = Util.getPath(path)
            if typeof(v) == "Color3" then
                local h0, s0, v0 = v:ToHSV()
                hue = math.min(h0, 0.999)
                sat, val = s0, v0
            end
            redraw()
        end
        local function togglePanel()
            expanded = not expanded
            tween(row, panelTween, { Size = UDim2.new(1, 0, 0, expanded and expandedH or headerH) })
        end
        local function bindColorDrag(frame, updateFn)
            frame.InputBegan:Connect(function(input)
                if not State.Alive or not row.Parent then return end
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
                State.ColorDrag = { Fn = function(pos)
                    if row.Parent then updateFn(pos) end
                end }
                updateFn(input.Position)
            end)
        end
        bindColorDrag(svHit, function(pos)
            local sx = math.max(svFrame.AbsoluteSize.X, 1)
            local sy = math.max(svFrame.AbsoluteSize.Y, 1)
            sat = math.clamp((pos.X - svFrame.AbsolutePosition.X) / sx, 0, 1)
            val = 1 - math.clamp((pos.Y - svFrame.AbsolutePosition.Y) / sy, 0, 1)
            redraw()
            commitColor()
        end)
        bindColorDrag(hueHit, function(pos)
            local sy = math.max(hueFrame.AbsoluteSize.Y, 1)
            hue = math.clamp((pos.Y - hueFrame.AbsolutePosition.Y) / sy, 0, 0.999)
            redraw()
            commitColor()
        end)

        openHit.MouseButton1Click:Connect(function()
            if State.Alive then togglePanel() end
        end)
        swatch.MouseButton1Click:Connect(function()
            if State.Alive then togglePanel() end
        end)
        hexBox.Focused:Connect(function()
            if State.Alive then State.FocusCount = (State.FocusCount or 0) + 1 end
        end)
        hexBox.FocusLost:Connect(function()
            State.FocusCount = math.max((State.FocusCount or 0) - 1, 0)
            local c = Util.parseHex(hexBox.Text)
            if c then
                local h0, s0, v0 = c:ToHSV()
                hue = math.min(h0, 0.999)
                sat, val = s0, v0
                redraw()
                commitColor()
            else
                redraw()
            end
        end)

        table.insert(UIRefs.ColorClosers, { Owner = row, Fn = function()
            if not row.Parent then return end
            if expanded then
                expanded = false
                tween(row, panelTween, { Size = UDim2.new(1, 0, 0, headerH) })
            end
        end })
        UIRefs.addListener(path, syncFromConfig, row)
        UIRefs.addThemeCallback(function()
            if row.Parent then redraw() end
        end, row)
        syncFromConfig()
    elseif field.key then
        row.Size = UDim2.new(1, 0, 0, 40)
        local label = makeLabel({ Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -150, 1, 0) })
        local keyBtn = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(112, 24),
            BackgroundColor3 = th.Background, BorderSizePixel = 0, AutoButtonColor = false,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = th.SubText,
            Text = Util.keyName(Util.getPath(path)), Parent = row,
        }, { corner(6) })
        local keyStroke = new("UIStroke", { Color = th.Stroke, Thickness = 1, Parent = keyBtn })
        UIRefs.themeBind(keyBtn, "BackgroundColor3", "Background")
        local function refresh()
            if not row.Parent then return end
            local t = UIRefs.theme()
            local capturing = State.CaptureKey and State.CaptureKey.Path == path
            keyBtn.Text = capturing and Locale.t("key.press") or Util.keyName(Util.getPath(path))
            keyBtn.TextColor3 = capturing and t.Accent or t.SubText
            keyStroke.Color = capturing and t.Accent or t.Stroke
            keyBtn.BackgroundColor3 = t.Background
        end
        UIRefs.addLocaleCallback(refresh, row)
        UIRefs.addThemeCallback(refresh, row)
        UIRefs.addListener(path, refresh, row)
        keyBtn.MouseEnter:Connect(function()
            if keyBtn.Parent and not (State.CaptureKey and State.CaptureKey.Path == path) then
                keyStroke.Color = UIRefs.theme().SubText
            end
        end)
        keyBtn.MouseLeave:Connect(refresh)
        keyBtn.MouseButton1Click:Connect(function()
            if not State.Alive then return end
            if UIRefs.beginKeyCapture then UIRefs.beginKeyCapture(path, keyBtn) end
        end)
        refresh()
    elseif field.values then
        -- Classic dropdown card
        local values = field.values
        local headerH, optH, optGap = 40, 30, 4
        local expandedH = headerH + 4 + (#values * (optH + optGap)) + 4
        local expanded = false
        local refresh, togglePanel
        local function optLabel(v)
            return Locale.t("opt." .. tostring(v))
        end
        row.Size = UDim2.new(1, 0, 0, headerH)
        row.ClipsDescendants = true
        local label = makeLabel({ Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -150, 0, headerH) })
        local openHit = new("TextButton", {
            Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, headerH),
            BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 2, Parent = row,
        })
        local valueBtn = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 8), Size = UDim2.fromOffset(110, 24),
            BackgroundColor3 = th.Background, BorderSizePixel = 0, AutoButtonColor = false,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = th.Text, Text = "", ZIndex = 3, Parent = row,
        }, { corner(6) })
        local valueStroke = new("UIStroke", { Color = th.Stroke, Thickness = 1, Parent = valueBtn })
        UIRefs.themeBind(valueBtn, "BackgroundColor3", "Background")
        UIRefs.themeBind(valueBtn, "TextColor3", "Text")
        UIRefs.themeBind(valueStroke, "Color", "Stroke")
        local optionButtons = {}
        for i, opt in ipairs(values) do
            local ob = new("TextButton", {
                Position = UDim2.new(0, 10, 0, headerH + 4 + (i - 1) * (optH + optGap)),
                Size = UDim2.new(1, -20, 0, optH), BackgroundColor3 = th.Background, BorderSizePixel = 0,
                AutoButtonColor = false, Font = Enum.Font.GothamMedium, TextSize = 13, Text = optLabel(opt),
                TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
            }, { corner(6), new("UIPadding", { PaddingLeft = UDim.new(0, 12) }) })
            UIRefs.themeBind(ob, "BackgroundColor3", "Background")
            optionButtons[i] = { Button = ob, Value = opt }
            ob.MouseEnter:Connect(function()
                if ob.Parent then ob.BackgroundColor3 = UIRefs.theme().Background:Lerp(Color3.new(1, 1, 1), 0.06) end
            end)
            ob.MouseLeave:Connect(function()
                if ob.Parent then ob.BackgroundColor3 = UIRefs.theme().Background end
            end)
            ob.MouseButton1Click:Connect(function()
                if not State.Alive or not row.Parent then return end
                local curVal = Util.getPath(path)
                expanded = false
                tween(row, panelTween, { Size = UDim2.new(1, 0, 0, headerH) })
                if curVal ~= opt then
                    Util.commitConfig(path, opt)
                    pcall(State.PlaySound, "click")
                end
                refresh()
            end)
        end
        togglePanel = function()
            expanded = not expanded
            tween(row, panelTween, { Size = UDim2.new(1, 0, 0, expanded and expandedH or headerH) })
        end
        refresh = function()
            if not row.Parent then return end
            local t = UIRefs.theme()
            local curVal = Util.getPath(path)
            valueBtn.Text = optLabel(curVal)
            valueBtn.BackgroundColor3 = t.Background
            valueBtn.TextColor3 = t.Text
            valueStroke.Color = t.Stroke
            for _, entry in ipairs(optionButtons) do
                entry.Button.Text = optLabel(entry.Value)
                entry.Button.BackgroundColor3 = t.Background
                entry.Button.TextColor3 = (entry.Value == curVal) and t.Accent or t.Text
            end
        end
        openHit.MouseButton1Click:Connect(function()
            if State.Alive then togglePanel() end
        end)
        valueBtn.MouseButton1Click:Connect(function()
            if State.Alive then togglePanel() end
        end)
        UIRefs.addLocaleCallback(refresh, row)
        UIRefs.addThemeCallback(refresh, row)
        if path ~= "Theme" and path ~= "Language" then UIRefs.addListener(path, refresh, row) end
        refresh()
    elseif type(Util.getPath(path)) == "number" then
        -- Classic slider row (54px)
        local minV = field.min or 0
        local maxV = field.max or 100
        local step = field.step or 1
        local decimals = (step < 1) and 2 or 0
        row.Size = UDim2.new(1, 0, 0, 54)
        local label = makeLabel({ Position = UDim2.fromOffset(14, 2), Size = UDim2.new(1, -90, 0, 28) })
        local valueBox = new("TextBox", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 2), Size = UDim2.fromOffset(78, 28),
            BackgroundTransparency = 1, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 13,
            Text = "", ClearTextOnFocus = false, TextEditable = true, TextColor3 = th.SubText,
            TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3, Parent = row,
        })
        local track = new("Frame", {
            Position = UDim2.fromOffset(14, 38), Size = UDim2.new(1, -28, 0, 6),
            BackgroundColor3 = th.Off, BorderSizePixel = 0, Parent = row,
        }, { corner(3) })
        local fill = new("Frame", {
            Size = UDim2.fromScale(0, 1), BackgroundColor3 = th.Accent, BorderSizePixel = 0, Parent = track,
        }, { corner(3) })
        local knob = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(14, 14),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2, Parent = track,
        }, { corner(7) })
        local hit = new("TextButton", {
            Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 28),
            BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 4, Parent = row,
        })
        UIRefs.themeBind(track, "BackgroundColor3", "Off")
        UIRefs.themeBind(fill, "BackgroundColor3", "Accent")

        local function setVisual(v)
            v = tonumber(v) or minV
            local alpha = math.clamp((v - minV) / math.max(maxV - minV, 0.0001), 0, 1)
            fill.Size = UDim2.fromScale(alpha, 1)
            knob.Position = UDim2.fromScale(alpha, 0.5)
            if not valueBox:IsFocused() then
                valueBox.Text = string.format("%." .. decimals .. "f", v)
            end
        end
        local function refresh()
            if not row.Parent then return end
            local t = UIRefs.theme()
            track.BackgroundColor3 = t.Off
            fill.BackgroundColor3 = t.Accent
            if not valueBox:IsFocused() then valueBox.TextColor3 = t.SubText end
            setVisual(Util.getPath(path))
        end
        UIRefs.addLocaleCallback(refresh, row)
        UIRefs.addThemeCallback(refresh, row)
        UIRefs.addListener(path, refresh, row)
        refresh()

        local function quantize(v)
            v = math.clamp(v, minV, maxV)
            v = math.clamp(math.floor(((v - minV) / step) + 0.5000001) * step + minV, minV, maxV)
            if decimals == 0 then v = math.floor(v + 0.5) end
            return math.floor(v * 1000 + 0.5) / 1000
        end
        local function setFromX(x)
            local abs = track.AbsolutePosition.X
            local sx = track.AbsoluteSize.X
            if sx <= 0 then return end
            local alpha = math.clamp((x - abs) / sx, 0, 1)
            local val = quantize(minV + alpha * (maxV - minV))
            if val ~= Util.getPath(path) then Util.commitConfig(path, val) end
        end
        hit.InputBegan:Connect(function(input)
            if not State.Alive or not row.Parent then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                State.SliderDrag = { Update = setFromX, Track = track, Path = path }
                setFromX(input.Position.X)
            end
        end)
        valueBox.Focused:Connect(function()
            if not State.Alive then return end
            State.FocusCount = (State.FocusCount or 0) + 1
            local v = tonumber(Util.getPath(path)) or minV
            valueBox.Text = string.format("%." .. decimals .. "f", v)
            valueBox.TextColor3 = UIRefs.theme().Text
            task.defer(function()
                if valueBox.Parent and valueBox:IsFocused() then
                    pcall(function()
                        valueBox.SelectionStart = 1
                        valueBox.CursorPosition = #valueBox.Text + 1
                    end)
                end
            end)
        end)
        valueBox.FocusLost:Connect(function()
            State.FocusCount = math.max((State.FocusCount or 0) - 1, 0)
            valueBox.TextColor3 = UIRefs.theme().SubText
            local raw = string.gsub(tostring(valueBox.Text or ""), "[^%d%.,%-]", "")
            raw = string.gsub(raw, ",", ".")
            local typed = tonumber(raw)
            if typed then
                local v = quantize(typed)
                if v ~= Util.getPath(path) then
                    Util.commitConfig(path, v)
                    return
                end
            end
            refresh()
        end)
    else
        -- Classic toggle row (40px) with triple glow rings
        local headerH = 40
        local glowAlphas = { 0.8, 0.9, 0.96 }
        row.Size = UDim2.new(1, 0, 0, headerH)
        local label = makeLabel({ Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -70, 1, 0) })
        local glows = {}
        for i = 1, 3 do
            glows[i] = new("Frame", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14 + 3 * i, 0.5, 0),
                Size = UDim2.fromOffset(38 + 6 * i, 20 + 6 * i), BackgroundColor3 = th.Accent,
                BackgroundTransparency = 1, BorderSizePixel = 0, Parent = row,
            }, { corner(UDim.new(1, 0)) })
            UIRefs.themeBind(glows[i], "BackgroundColor3", "Accent")
        end
        local pill = new("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(38, 20),
            BackgroundColor3 = th.Off, BorderSizePixel = 0, Parent = row,
        }, { corner(10) })
        UIRefs.themeBind(pill, "BackgroundColor3", "Off")
        local knob = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(16, 16),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2, Parent = pill,
        }, { corner(8) })
        local overlay = new("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false,
            Text = "", ZIndex = 3, Parent = row,
        })
        local function setVisual()
            if not row.Parent then return end
            local t = UIRefs.theme()
            local v = Util.getPath(path) == true
            pill.BackgroundColor3 = v and t.Accent or t.Off
            knob.Position = v and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
            for i, g in ipairs(glows) do
                g.BackgroundTransparency = v and glowAlphas[i] or 1
            end
        end
        UIRefs.addThemeCallback(setVisual, row)
        UIRefs.addListener(path, setVisual, row)
        overlay.MouseButton1Click:Connect(function()
            if not State.Alive then return end
            local newVal = not (Util.getPath(path) == true)
            Util.commitConfig(path, newVal)
            if State.PlaySound then pcall(State.PlaySound, "toggle") end
            if State.Notify then
                pcall(State.Notify, Locale.t(labelKey), Locale.t(newVal and "status.on" or "status.off"), newVal and "success" or "danger", 1.4)
            end
            setVisual()
        end)
        setVisual()
    end
    return row
end


-- ---------------------------------------------------------------------------
-- Pages, settings extras, search
-- ---------------------------------------------------------------------------
local PAGE_DEFS = {
    {
        id = "visuals",
        sections = {
            { key = "sec.esp", paths = { "ESP.Enabled", "ESP.MaxDistance", "ESP.Police", "ESP.Criminals", "ESP.Peaceful", "ESP.Box", "ESP.Fill", "ESP.Health", "ESP.Names", "ESP.Distance", "ESP.Role", "ESP.Glow", "ESP.Tracer", "ESP.BulletTrace" } },
            { key = "sec.cash", paths = { "ESP.Cash", "ESP.Resources", "ESP.ResourceColor" } },
            { key = "sec.colors", paths = { "ESP.Color", "ESP.PoliceColor", "ESP.CriminalColor" } },
            { key = "sec.skin", paths = { "ESP.TungSkin" } },
            { key = "sec.sky", paths = { "Sky.Enabled" } },
            { key = "sec.lighting", paths = { "FullBright.Enabled" } },
            { key = "sec.fog", paths = { "Fog.Enabled", "Fog.Preset", "Fog.Color", "Fog.Density" } },
            { key = "sec.chams", paths = { "ESP.WireframeChams", "ESP.WeaponChamsRGB", "ESP.WeaponChamsRGBSpeed", "ESP.WeaponChamsColor" } },
        },
    },
    {
        id = "aim",
        sections = {
            { key = "sec.aim", paths = { "Aim.Enabled", "Aim.Silent", "Aim.VisibleCheck", "Aim.Part", "Aim.Priority", "Aim.Prediction", "Aim.PredictionTime", "Aim.NoKnockout", "Aim.HighlightTarget", "Aim.Fov", "Aim.Smoothness", "Aim.MaxDistance", "Aim.TargetColor" } },
            { key = "sec.targets", paths = { "Aim.Police", "Aim.Criminals", "Aim.Peaceful" } },
            { key = "sec.hud", paths = { "Aim.ShowFov", "Aim.ShowMeters", "Aim.Crosshair", "Aim.CrosshairStyle", "Aim.CrosshairColor" } },
            { key = "sec.camera", paths = { "Camera.FovEnabled", "Camera.FovValue", "Camera.Freecam", "Camera.FreecamKey", "Camera.FreecamSpeed", "Camera.Aspect43" } },
            { key = "sec.hit", paths = { "Hit.Sound", "Hit.Effect" } },
        },
    },
    {
        id = "rage",
        sections = {
            { key = "sec.combat", paths = { "Rage.Spin", "Rage.SpinSpeed", "Rage.AntiAim", "Rage.NoSpread", "Rage.NoRecoil" } },
            { key = "sec.firing", paths = { "Rage.AutoFire", "Rage.AutoFireKey", "Rage.AutoFireDelay", "Rage.RapidFire", "Rage.RapidFireDelay", "Rage.Trigger", "Rage.TriggerDelay", "Rage.TriggerRadius" } },
            { key = "sec.utility", paths = { "Rage.AutoArrest", "Rage.AutoArrestRadius", "Rage.AutoLoot", "Rage.AutoLootRadius" } },
            { key = "sec.move", paths = { "Rage.Speed", "Rage.SpeedValue", "Rage.CarFly", "Rage.CarFlySpeed", "Rage.CarFlyKey" } },
        },
    },
    {
        id = "settings",
        sections = {
            { key = "sec.interface", paths = { "Language", "Theme", "ToggleKey", "Indicator", "Notifications", "Sounds" } },
            { key = "sec.alerts", paths = { "Alerts.Police", "Alerts.Criminals", "Alerts.Distance" } },
        },
    },
}
UIRefs.PageDefs = PAGE_DEFS

-- ---------------------------------------------------------------------------
-- Settings extras (classic flat rows: configs + session unload)
-- ---------------------------------------------------------------------------

return PAGE_DEFS
end)();
