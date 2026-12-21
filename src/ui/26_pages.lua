-- ============================================================================
-- MODULE: ui/26_pages.lua
-- Страницы вкладок, настройки конфигов и выгрузки, поиск по функциям.
-- ============================================================================
(function()
function UIRefs.buildSettingsExtras(scroller, baseOrder)
    local th = UIRefs.theme()
    local order = baseOrder
    local function nextOrder()
        order += 1
        return order
    end

    local function flatRow(name, height)
        local row = new("Frame", {
            Name = name, BackgroundColor3 = th.Element, BackgroundTransparency = th.ElementAlpha,
            BorderSizePixel = 0, LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, height), Parent = scroller,
        }, {
            corner(8),
            new("UIStroke", {
                Color = th.Stroke, Thickness = 1, Transparency = 0.5,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }),
        })
        UIRefs.themeBind(row, "BackgroundColor3", "Element")
        UIRefs.themeBind(row, "BackgroundTransparency", nil, "ElementAlpha")
        UIRefs.themeBind(row:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
        return row
    end

    local function flatButton(parent, key, props, colorKey)
        local bth = UIRefs.theme()
        local base = {
            BackgroundColor3 = bth.Element, BorderSizePixel = 0, AutoButtonColor = false,
            Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = bth[colorKey or "Text"] or bth.Text,
            Text = Locale.t(key), Parent = parent,
        }
        for k, v in pairs(props or {}) do base[k] = v end
        local btn = new("TextButton", base, {
            corner(8),
            new("UIStroke", {
                Color = bth.Stroke, Thickness = 1, Transparency = 0.5,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }),
        })
        local stroke = btn:FindFirstChildOfClass("UIStroke")
        local function refresh()
            if not btn.Parent then return end
            local t = UIRefs.theme()
            btn.BackgroundColor3 = t.Element
            btn.TextColor3 = t[colorKey or "Text"] or t.Text
            if stroke then stroke.Color = t.Stroke end
        end
        UIRefs.addLocaleCallback(function()
            if btn.Parent then btn.Text = Locale.t(key) end
        end, btn)
        UIRefs.addThemeCallback(refresh, btn)
        btn.MouseEnter:Connect(function()
            if btn.Parent then btn.BackgroundColor3 = UIRefs.theme().Element:Lerp(Color3.new(1, 1, 1), 0.06) end
        end)
        btn.MouseLeave:Connect(function()
            if btn.Parent then btn.BackgroundColor3 = UIRefs.theme().Element end
        end)
        refresh()
        return btn
    end

    -- Config name row (40px, classic label + textbox)
    local nameRow = flatRow("ConfigNameRow", 40)
    local nameLabel = new("TextLabel", {
        Name = "Label", BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(1, -180, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 14,
        TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Left,
        Text = Locale.t("label.configname"), Parent = nameRow,
    })
    UIRefs.themeBind(nameLabel, "TextColor3", "Text")
    UIRefs.addLocaleCallback(function()
        if nameLabel.Parent then nameLabel.Text = Locale.t("label.configname") end
    end, nameRow)

    local nameBox = new("TextBox", {
        Name = "ConfigName", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(160, 26), BackgroundColor3 = th.Background, BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = th.Text, PlaceholderColor3 = th.SubText,
        PlaceholderText = Locale.t("label.configname"), Text = "", ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = nameRow,
    }, {
        corner(6),
        new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.5 }),
        new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
    })
    UIRefs.themeBind(nameBox, "BackgroundColor3", "Background")
    UIRefs.themeBind(nameBox, "TextColor3", "Text")
    UIRefs.themeBind(nameBox, "PlaceholderColor3", "SubText")
    UIRefs.themeBind(nameBox:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
    UIRefs.addLocaleCallback(function()
        if nameBox.Parent then nameBox.PlaceholderText = Locale.t("label.configname") end
    end, nameBox)
    nameBox.Focused:Connect(function() State.FocusCount = (State.FocusCount or 0) + 1 end)
    nameBox.FocusLost:Connect(function() State.FocusCount = math.max((State.FocusCount or 0) - 1, 0) end)
    UIRefs.ConfigNameBox = nameBox

    -- Config action buttons row
    local btnRow = new("Frame", {
        Name = "ConfigButtons", BackgroundTransparency = 1, BorderSizePixel = 0,
        LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 40), Parent = scroller,
    }, {
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder, Parent = nil,
        }),
    })
    local btnCreate = flatButton(btnRow, "btn.create", {
        LayoutOrder = 1, Size = UDim2.new(0.25, -6, 1, 0),
    }, "Text")
    local btnSave = flatButton(btnRow, "btn.save", {
        LayoutOrder = 2, Size = UDim2.new(0.25, -6, 1, 0),
    }, "Text")
    local btnLoad = flatButton(btnRow, "btn.load", {
        LayoutOrder = 3, Size = UDim2.new(0.25, -6, 1, 0),
    }, "Text")
    local btnDelete = flatButton(btnRow, "btn.delete", {
        LayoutOrder = 4, Size = UDim2.new(0.25, -6, 1, 0),
    }, "Danger")

    -- Feedback + autosave notes (compact transparent block)
    local infoRow = new("Frame", {
        Name = "ConfigInfo", BackgroundTransparency = 1, BorderSizePixel = 0,
        LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 34), Parent = scroller,
    })
    local feedback = new("TextLabel", {
        Name = "Feedback", BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 0),
        Size = UDim2.new(1, -8, 0, 16), Font = Enum.Font.GothamMedium, TextSize = 11.5,
        TextColor3 = th.SubText, TextXAlignment = Enum.TextXAlignment.Left, Text = "", Parent = infoRow,
    })
    local autosave = new("TextLabel", {
        Name = "AutoSave", BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 18),
        Size = UDim2.new(1, -8, 0, 14), Font = Enum.Font.GothamMedium, TextSize = 10.5,
        TextColor3 = th.SubText, TextXAlignment = Enum.TextXAlignment.Left,
        Text = Locale.t("config.autosave"), Parent = infoRow,
    })
    UIRefs.themeBind(autosave, "TextColor3", "SubText")
    UIRefs.addLocaleCallback(function()
        if autosave.Parent then autosave.Text = Locale.t("config.autosave") end
    end, autosave)

    local feedbackIsError = false
    local function setFeedback(msgKey, name, isError)
        feedbackIsError = isError and true or false
        feedback.Text = Locale.t(msgKey) .. (name and ("  •  " .. tostring(name)) or "")
        feedback.TextColor3 = feedbackIsError and UIRefs.theme().Danger or UIRefs.theme().Success
    end
    local function currentName()
        return (tostring(nameBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
    end
    local function notify(kind, msgKey, name, isError)
        setFeedback(msgKey, name, isError)
        if State.PlaySound then State.PlaySound("config") end
        if State.Notify then
            State.Notify(Locale.t("toast.config"), Locale.t(msgKey) .. (name and ("  •  " .. name) or ""), isError and "danger" or "success", 2.2)
        end
    end
    btnCreate.MouseButton1Click:Connect(function()
        local name = currentName()
        if name == "" then notify("danger", "config.failed", nil, true); return end
        if not Util.storageReady() then notify("danger", "config.nofs", nil, true); return end
        if Util.configFileExists(Util.configPathFor(name)) then notify("danger", "config.exists", name, true); return end
        local ok, err = Util.configWriteNamed(name)
        if ok then notify("success", "config.created", name, false) else notify("danger", (err or "failed") == "nofs" and "config.nofs" or "config.failed", name, true) end
    end)
    btnSave.MouseButton1Click:Connect(function()
        local name = currentName()
        if name == "" then notify("danger", "config.failed", nil, true); return end
        local ok, err = Util.configWriteNamed(name)
        if ok then notify("success", "config.saved", name, false) else notify("danger", (err or "failed") == "nofs" and "config.nofs" or "config.failed", name, true) end
    end)
    btnLoad.MouseButton1Click:Connect(function()
        local name = currentName()
        if name == "" then notify("danger", "config.failed", nil, true); return end
        local res, err = Util.configReadNamed(name)
        if res then
            if State.Hooks and State.Hooks.sync then pcall(State.Hooks.sync) end
            notify("success", "config.loaded", name, false)
        else
            local key = err == "nofs" and "config.nofs" or err == "invalid" and "config.invalid" or err == "missing" and "config.missing" or "config.failed"
            notify("danger", key, name, true)
        end
    end)
    btnDelete.MouseButton1Click:Connect(function()
        local name = currentName()
        if name == "" then notify("danger", "config.failed", nil, true); return end
        local ok, err = Util.configDeleteNamed(name)
        if ok then notify("success", "config.deleted", name, false)
        else notify("danger", err == "nofs" and "config.nofs" or err == "missing" and "config.missing" or "config.failed", name, true) end
    end)
    UIRefs.addThemeCallback(function()
        if not feedback.Parent then return end
        feedback.TextColor3 = feedbackIsError and UIRefs.theme().Danger or UIRefs.theme().Success
    end, feedback)

    -- Session unload row (two-step confirm)
    local armed = false
    local unloadBtn = new("TextButton", {
        Name = "Unload", BackgroundColor3 = th.Element, BackgroundTransparency = th.ElementAlpha,
        BorderSizePixel = 0, AutoButtonColor = false, LayoutOrder = nextOrder(),
        Size = UDim2.new(1, 0, 0, 40), Font = Enum.Font.GothamBold, TextSize = 13,
        TextColor3 = th.Danger, Text = Locale.t("btn.unload"), Parent = scroller,
    }, {
        corner(8),
        new("UIStroke", {
            Color = th.Stroke, Thickness = 1, Transparency = 0.5,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }),
    })
    local unloadStroke = unloadBtn:FindFirstChildOfClass("UIStroke")
    UIRefs.themeBind(unloadBtn, "BackgroundColor3", "Element")
    UIRefs.themeBind(unloadBtn, "BackgroundTransparency", nil, "ElementAlpha")
    UIRefs.themeBind(unloadStroke, "Color", "Stroke")
    local function refreshUnload()
        if not unloadBtn.Parent then return end
        local t = UIRefs.theme()
        unloadBtn.BackgroundColor3 = armed and t.Danger or t.Element
        unloadBtn.BackgroundTransparency = armed and 0 or t.ElementAlpha
        unloadBtn.TextColor3 = armed and Color3.fromRGB(255, 255, 255) or t.Danger
        unloadBtn.Text = armed and Locale.t("btn.confirm") or Locale.t("btn.unload")
    end
    UIRefs.addLocaleCallback(refreshUnload, unloadBtn)
    UIRefs.addThemeCallback(refreshUnload, unloadBtn)
    unloadBtn.MouseEnter:Connect(function()
        if not armed and unloadBtn.Parent then
            unloadBtn.BackgroundColor3 = UIRefs.theme().Element:Lerp(Color3.new(1, 1, 1), 0.06)
        end
    end)
    unloadBtn.MouseLeave:Connect(function()
        if not armed and unloadBtn.Parent then
            unloadBtn.BackgroundColor3 = UIRefs.theme().Element
        end
    end)
    unloadBtn.MouseButton1Click:Connect(function()
        if armed then
            armed = false
            if State.Unload then State.Unload() end
            return
        end
        armed = true
        refreshUnload()
        if State.PlaySound then State.PlaySound("click") end
        task.delay(2.6, function()
            if armed then
                armed = false
                refreshUnload()
            end
        end)
    end)
end

function UIRefs.buildPages()
    for _, def in ipairs(PAGE_DEFS) do
        local scroller = UIRefs.Pages[def.id]
        if scroller then
            local order = 0
            for _, sec in ipairs(def.sections) do
                for _, path in ipairs(sec.paths) do
                    local field = SCHEMA_BY_PATH[path]
                    if field then
                        order += 1
                        UIRefs.FieldPage[path] = def.id
                        UIRefs.buildControl(scroller, field, order, nil, true)
                    end
                end
            end
            if def.id == "settings" then
                UIRefs.buildSettingsExtras(scroller, order)
            end
        end
    end
end

function UIRefs.buildSearchUI()
    local searchPage = UIRefs.SearchPage
    local searchBox = UIRefs.SearchBox
    local searchHolder = UIRefs.SearchHolder
    if not searchPage or not searchBox or not searchHolder then return end

    local function clearSearch()
        for _, child in ipairs(searchPage:GetChildren()) do
            if not child:IsA("UIPadding") and not child:IsA("UIListLayout") then
                child:Destroy()
            end
        end
        UIRefs.SearchRows = {}
    end
    UIRefs.clearSearchResults = clearSearch

    local function restoreActivePage()
        UIRefs.SearchActive = false
        searchHolder.Visible = false
        searchHolder.GroupTransparency = 1
        searchHolder.Position = UDim2.fromOffset(0, 14)
        clearSearch()
        if UIRefs.SearchTitle then UIRefs.SearchTitle.Text = Locale.t("search.title") end
        UIRefs.SelectToken = (UIRefs.SelectToken or 0) + 1
        local holder = UIRefs.PageHolders and UIRefs.PageHolders[UIRefs.ActiveTab]
        if holder then
            holder.Visible = true
            holder.Position = UDim2.fromOffset(0, 0)
            holder.GroupTransparency = 0
        end
        local page = UIRefs.Pages and UIRefs.Pages[UIRefs.ActiveTab]
        if page then page.CanvasPosition = Vector2.zero end
        UIRefs.refreshChrome()
    end

    local function rebuild(query)
        if UIRefs.SuppressSearchRebuild then return end
        local q = Util.lowerText(tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", ""))
        if q == "" then
            if UIRefs.SearchActive then restoreActivePage() end
            return
        end
        UIRefs.SelectToken = (UIRefs.SelectToken or 0) + 1
        UIRefs.SearchActive = true
        for _, holder in pairs(UIRefs.PageHolders or {}) do
            holder.Visible = false
            holder.GroupTransparency = 1
            holder.Position = UDim2.fromOffset(0, 14)
        end
        if UIRefs.closePalette then pcall(UIRefs.closePalette) end
        clearSearch()
        searchHolder.Visible = true
        searchHolder.Position = UDim2.fromOffset(0, 0)
        searchHolder.GroupTransparency = 0
        searchPage.CanvasPosition = Vector2.zero
        local idx = 0
        for _, field in ipairs(CONFIG_SCHEMA) do
            if not field.hidden then
                local labelKey = FIELD_LABELS[field.path] or ""
                local pageId = UIRefs.FieldPage[field.path] or "settings"
                local tabKey = "tab." .. pageId
                local hay = Util.lowerText(table.concat({ field.path, labelKey, Locale.t(labelKey), tabKey, Locale.t(tabKey) }, " "))
                if hay:find(q, 1, true) then
                idx += 1
                    table.insert(UIRefs.SearchRows, field.path)
                    UIRefs.buildControl(searchPage, field, idx, tabKey, true)
                end
            end
        end
        if UIRefs.SearchTitle then
            UIRefs.SearchTitle.Text = Locale.t("search.title") .. (idx > 0 and ("  ·  " .. idx) or "")
        end
        if idx == 0 then
            local empty = new("TextLabel", {
                Name = "NoResults", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 64), LayoutOrder = 1,
                Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = UIRefs.theme().SubText,
                Text = Locale.t("search.none"), Parent = searchPage,
            })
            UIRefs.themeBind(empty, "TextColor3", "SubText")
            UIRefs.addLocaleCallback(function()
                if empty.Parent then empty.Text = Locale.t("search.none") end
            end, empty)
        end
        UIRefs.refreshChrome()
    end

    UIRefs.refreshSearch = function()
        if UIRefs.SearchActive then rebuild(searchBox.Text) end
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        rebuild(searchBox.Text)
    end)
end


end)();
