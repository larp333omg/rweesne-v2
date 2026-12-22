-- ============================================================================
-- MODULE: ui/24_menu_build.lua
-- Построение главного окна меню и таблицы подписей полей.
-- ============================================================================
local FIELD_LABELS = (function()
function UIRefs.buildMenu()
    -- Remove stale GUI/effect instances left by an earlier injection before
    -- constructing a new menu. Duplicate ScreenGuis are a common source of
    -- overlapping hitboxes and apparently unresponsive controls.
    local staleGuiNames = {
        RobRunMenu = true,
        RWEESNE_Overlay_v2 = true,
        RWEESNE_Notifications_v2 = true,
    }
    for _, child in ipairs(PlayerGui:GetChildren()) do
        if staleGuiNames[child.Name] then
            pcall(function() child:Destroy() end)
        end
    end
    for _, effect in ipairs(Lighting:GetChildren()) do
        if effect.Name == "rweesneBlur" and effect:IsA("BlurEffect") then
            pcall(function() effect:Destroy() end)
        end
    end

    local gui = new("ScreenGui", {
        Name = "RobRunMenu", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100, Parent = PlayerGui,
    })
    State.MenuGui = gui
    local th = UIRefs.theme()

    -- Rotating gradient border stroke (old window border)
    local borderStroke = new("UIStroke", {
        Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    local borderGradient = new("UIGradient", {
        Rotation = 0,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, th.Stroke), ColorSequenceKeypoint.new(0.3, th.Stroke),
            ColorSequenceKeypoint.new(0.5, th.Accent), ColorSequenceKeypoint.new(0.7, th.Stroke),
            ColorSequenceKeypoint.new(1, th.Stroke),
        }),
        Parent = borderStroke,
    })

    local root = new("CanvasGroup", {
        Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(windowW, windowH), BackgroundColor3 = th.Background,
        BackgroundTransparency = th.BgAlpha, BorderSizePixel = 0, GroupTransparency = 1,
        Visible = false, ClipsDescendants = true, Parent = gui,
    }, { corner(12), borderStroke, new("UIScale", { Scale = 0.9 }) })
    State.MenuRoot = root
    local menuCorner = root:FindFirstChildOfClass("UICorner")
    local scale = root:FindFirstChildOfClass("UIScale")
    UIRefs.MenuCorner, UIRefs.scale = menuCorner, scale
    UIRefs.themeBind(root, "BackgroundColor3", "Background")
    UIRefs.themeBind(root, "BackgroundTransparency", nil, "BgAlpha")

    -- Blur behind the open menu
    local okBlur, blur = pcall(function()
        return new("BlurEffect", { Name = "rweesneBlur", Size = 0, Parent = Lighting })
    end)
    if okBlur and blur then State.MenuBlur = blur end

    -- Body (everything that is hidden when collapsed to the island)
    local body = new("CanvasGroup", {
        Name = "Body", Size = UDim2.fromOffset(windowW, windowH), BackgroundTransparency = 1,
        ZIndex = 2, Parent = root,
    })
    UIRefs.MenuBody = body

    -- Animated background grid
    local grid = new("CanvasGroup", { Name = "Grid", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = body })
    for gx = 0, math.ceil(windowW / 24) do
        local line = new("Frame", {
            Position = UDim2.fromOffset(gx * 24, 0), Size = UDim2.new(0, 1, 1, 0),
            BackgroundColor3 = th.Accent, BackgroundTransparency = 0.82, BorderSizePixel = 0, Parent = grid,
        })
        UIRefs.themeBind(line, "BackgroundColor3", "Accent")
    end
    for gy = 0, math.ceil(windowH / 24) do
        local line = new("Frame", {
            Position = UDim2.fromOffset(0, gy * 24), Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = th.Accent, BackgroundTransparency = 0.82, BorderSizePixel = 0, Parent = grid,
        })
        UIRefs.themeBind(line, "BackgroundColor3", "Accent")
    end
    local gridGradient = new("UIGradient", {
        Rotation = 20,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 0.9),
        }),
        Parent = grid,
    })

    local function updateBorderGradient()
        local t = UIRefs.theme()
        borderGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, t.Stroke), ColorSequenceKeypoint.new(0.3, t.Stroke),
            ColorSequenceKeypoint.new(0.5, t.Accent), ColorSequenceKeypoint.new(0.7, t.Stroke),
            ColorSequenceKeypoint.new(1, t.Stroke),
        })
    end
    UIRefs.addThemeCallback(updateBorderGradient, root)

    -- Sidebar
    local sidebar = new("Frame", {
        Name = "Sidebar", Size = UDim2.new(0, sidebarW, 1, 0), BackgroundColor3 = th.Sidebar,
        BackgroundTransparency = th.SidebarAlpha, BorderSizePixel = 0, ZIndex = 3, Parent = body,
    })
    UIRefs.MenuSidebar = sidebar
    UIRefs.themeBind(sidebar, "BackgroundColor3", "Sidebar")
    UIRefs.themeBind(sidebar, "BackgroundTransparency", nil, "SidebarAlpha")

    local avatarImages = {}
    local profile = new("Frame", { Name = "Profile", Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(42, 42), BackgroundTransparency = 1, Parent = sidebar })
    local profileAvatar = new("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = th.Element, BorderSizePixel = 0, Image = "",
        ScaleType = Enum.ScaleType.Crop, Parent = profile,
    }, { corner(UDim.new(1, 0)), new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.3 }) })
    UIRefs.themeBind(profileAvatar, "BackgroundColor3", "Element")
    UIRefs.themeBind(profileAvatar:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
    table.insert(avatarImages, profileAvatar)
    local onlineDot = new("Frame", {
        Name = "Online", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 2, 1, 2),
        Size = UDim2.fromOffset(13, 13), BackgroundColor3 = Color3.fromRGB(95, 230, 140),
        BorderSizePixel = 0, ZIndex = 3, Parent = profile,
    }, { corner(UDim.new(1, 0)) })
    local onlineStroke = new("UIStroke", { Color = th.Sidebar, Thickness = 2.5, Parent = onlineDot })
    UIRefs.themeBind(onlineStroke, "Color", "Sidebar")
    local welcome = new("TextLabel", {
        Size = UDim2.new(1, -78, 0, 14), Position = UDim2.fromOffset(68, 19), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 11, Text = Locale.t("menu.welcome"), TextColor3 = th.SubText,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = sidebar,
    })
    UIRefs.themeBind(welcome, "TextColor3", "SubText")
    UIRefs.addLocaleCallback(function()
        if welcome.Parent then welcome.Text = Locale.t("menu.welcome") end
    end, welcome)
    local displayName = new("TextLabel", {
        Size = UDim2.new(1, -78, 0, 18), Position = UDim2.fromOffset(68, 33), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 14, Text = LocalPlayer.DisplayName, TextColor3 = th.Text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = sidebar,
    })
    UIRefs.themeBind(displayName, "TextColor3", "Text")

    -- Sidebar tabs
    local tabList = new("Frame", {
        Name = "Tabs", Position = UDim2.fromOffset(10, 78), Size = UDim2.new(1, -20, 1, -100),
        BackgroundTransparency = 1, Parent = sidebar,
    }, { new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
    for i, def in ipairs(TABS) do
        local defId, defKey = def.id, def.key
        local button = new("TextButton", {
            Name = "Tab_" .. defId, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = th.Element,
            BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Text = "",
            LayoutOrder = i, Parent = tabList,
        }, { corner(8) })
        local label = new("TextLabel", {
            Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium, TextSize = 14, Text = Locale.t(defKey), TextColor3 = th.SubText,
            TextXAlignment = Enum.TextXAlignment.Left, Parent = button,
        })
        UIRefs.addLocaleCallback(function()
            if label.Parent then label.Text = Locale.t(defKey) end
        end, button)
        button.MouseEnter:Connect(function()
            if State.Alive and UIRefs.ActiveTab ~= defId then
                tween(button, TweenInfo.new(0.12), { BackgroundColor3 = UIRefs.theme().Element, BackgroundTransparency = 0.55 })
            end
        end)
        button.MouseLeave:Connect(function()
            if State.Alive and UIRefs.ActiveTab ~= defId then
                tween(button, TweenInfo.new(0.12), { BackgroundTransparency = 1 })
            end
        end)
        button.MouseButton1Click:Connect(function()
            if not State.Alive then return end
            UIRefs.selectTab(defId)
        end)
        UIRefs.Tabs[defId] = { Button = button, Label = label, Order = i }
    end
    local tabIndicator = new("Frame", {
        Name = "TabIndicator", Size = UDim2.fromOffset(3, 18), Position = UDim2.fromOffset(0, 86),
        BackgroundColor3 = th.Accent, BorderSizePixel = 0, Visible = false, ZIndex = 5, Parent = sidebar,
    }, { corner(2) })
    UIRefs.themeBind(tabIndicator, "BackgroundColor3", "Accent")
    for _, alpha in ipairs({ 0.82, 0.9, 0.95 }) do
        local glow = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(3 + 8 * alpha, 18 + 10 * alpha), BackgroundColor3 = th.Accent,
            BackgroundTransparency = alpha, BorderSizePixel = 0, Parent = tabIndicator,
        }, { corner(UDim.new(1, 0)) })
        UIRefs.themeBind(glow, "BackgroundColor3", "Accent")
    end
    UIRefs.TabIndicator = tabIndicator

    -- Sidebar footer: active count + key hint
    local footLine = new("Frame", {
        BackgroundColor3 = th.Stroke, BackgroundTransparency = 0.6, BorderSizePixel = 0,
        Position = UDim2.new(0, 16, 1, -62), Size = UDim2.new(1, -32, 0, 1), Parent = sidebar,
    })
    UIRefs.themeBind(footLine, "BackgroundColor3", "Stroke")
    local activeLabel = new("TextLabel", {
        Position = UDim2.new(0, 16, 1, -52), Size = UDim2.new(1, -32, 0, 16), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = th.Accent, TextXAlignment = Enum.TextXAlignment.Left,
        Text = Locale.t("menu.active", 0), Parent = sidebar,
    })
    UIRefs.themeBind(activeLabel, "TextColor3", "Accent")
    UIRefs.ActiveCountLabel = activeLabel
    local hint = new("TextLabel", {
        Position = UDim2.new(0, 16, 1, -34), Size = UDim2.new(1, -32, 0, 16), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 10.5, TextColor3 = th.SubText, TextXAlignment = Enum.TextXAlignment.Left,
        Text = Util.keyName(Config.ToggleKey) .. "  •  ROB RUSH", Parent = sidebar,
    })
    UIRefs.themeBind(hint, "TextColor3", "SubText")
    UIRefs.FootHint = hint

    -- Content area + animated pages
    local content = new("Frame", {
        Name = "Content", Position = UDim2.fromOffset(sidebarW, 0), Size = UDim2.new(1, -sidebarW, 1, 0),
        BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 4, Parent = body,
    })
    UIRefs.PagesHolder = content
    UIRefs.PageHolders = {}
    for _, def in ipairs(TABS) do
        local defId, defKey = def.id, def.key
        local holder = new("CanvasGroup", {
            Name = "Page_" .. defId, Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 14),
            BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, ZIndex = 5, Parent = content,
        })
        local title = new("TextLabel", {
            Name = "Title", Size = UDim2.new(1, -210, 0, 24), Position = UDim2.fromOffset(20, 16),
            BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16, Text = Locale.t(defKey),
            TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = holder,
        })
        UIRefs.themeBind(title, "TextColor3", "Text")
        UIRefs.addLocaleCallback(function()
            if title.Parent then title.Text = Locale.t(defKey) end
        end, holder)
        local page = new("ScrollingFrame", {
            Name = "Scroll", Size = UDim2.new(1, -40, 1, -64), Position = UDim2.fromOffset(20, 48),
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = th.Stroke,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = holder,
        }, {
            new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
            new("UIPadding", { PaddingRight = UDim.new(0, 6) }),
        })
        UIRefs.themeBind(page, "ScrollBarImageColor3", "Stroke")
        UIRefs.PageHolders[defId] = holder
        UIRefs.Pages[defId] = page
    end

    -- Search page holder
    local searchHolder = new("CanvasGroup", {
        Name = "Page_search", Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 14),
        BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, ZIndex = 5, Parent = content,
    })
    local searchTitle = new("TextLabel", {
        Name = "Title", Size = UDim2.new(1, -210, 0, 24), Position = UDim2.fromOffset(20, 16),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16, Text = Locale.t("search.title"),
        TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = searchHolder,
    })
    UIRefs.themeBind(searchTitle, "TextColor3", "Text")
    UIRefs.addLocaleCallback(function()
        if searchTitle.Parent then searchTitle.Text = Locale.t("search.title") end
    end, searchHolder)
    local searchPage = new("ScrollingFrame", {
        Name = "Scroll", Size = UDim2.new(1, -40, 1, -64), Position = UDim2.fromOffset(20, 48),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = th.Stroke,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = true, Parent = searchHolder,
    }, {
        new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingRight = UDim.new(0, 6) }),
    })
    UIRefs.themeBind(searchPage, "ScrollBarImageColor3", "Stroke")
    UIRefs.SearchHolder = searchHolder
    UIRefs.SearchPage = searchPage
    UIRefs.SearchTitle = searchTitle
    UIRefs.SearchActive = false

    -- Header search box (right side of the header)
    local searchBox = new("TextBox", {
        Name = "Search", BackgroundColor3 = th.Background, BackgroundTransparency = 0, BorderSizePixel = 0,
        Position = UDim2.new(1, -166, 0, 13), Size = UDim2.fromOffset(126, 26), ZIndex = 12,
        Font = Enum.Font.GothamMedium, TextSize = 11.5, TextColor3 = th.Text, PlaceholderColor3 = th.SubText,
        PlaceholderText = Locale.t("search.ph"), Text = "", ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = content,
    }, {
        corner(6), new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.5 }),
        new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 6) }),
    })
    UIRefs.themeBind(searchBox, "BackgroundColor3", "Background")
    UIRefs.themeBind(searchBox, "TextColor3", "Text")
    UIRefs.themeBind(searchBox, "PlaceholderColor3", "SubText")
    UIRefs.themeBind(searchBox:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
    UIRefs.addLocaleCallback(function()
        if searchBox.Parent then searchBox.PlaceholderText = Locale.t("search.ph") end
    end, searchBox)
    UIRefs.SearchBox = searchBox
    local function bindFocus(el)
        el.Focused:Connect(function()
            if not State.Alive then return end
            State.FocusCount = (State.FocusCount or 0) + 1
        end)
        el.FocusLost:Connect(function()
            State.FocusCount = math.max((State.FocusCount or 0) - 1, 0)
        end)
    end
    bindFocus(searchBox)

    local closeBtn = new("TextButton", {
        Name = "Close", BackgroundColor3 = th.Background, BackgroundTransparency = 0, BorderSizePixel = 0,
        Position = UDim2.new(1, -32, 0, 13), Size = UDim2.fromOffset(26, 26), AutoButtonColor = false,
        Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = th.SubText, Text = "×", ZIndex = 12, Parent = content,
    }, { corner(6), new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.5 }) })
    UIRefs.themeBind(closeBtn, "BackgroundColor3", "Background")
    UIRefs.themeBind(closeBtn, "TextColor3", "SubText")
    UIRefs.themeBind(closeBtn:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
    closeBtn.MouseEnter:Connect(function()
        if closeBtn.Parent then closeBtn.TextColor3 = UIRefs.theme().Danger end
    end)
    closeBtn.MouseLeave:Connect(function()
        if closeBtn.Parent then closeBtn.TextColor3 = UIRefs.theme().SubText end
    end)
    closeBtn.MouseButton1Click:Connect(function()
        if not State.Alive then return end
        UIRefs.toggleMenu(false)
    end)

    -- Classic collapsing mini view (170x44)
    local collapsedView = new("CanvasGroup", {
        Name = "Collapsed", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1,
        Visible = false, ZIndex = 5, Parent = root,
    })
    UIRefs.CollapsedView = collapsedView
    local cBg = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = collapsedView })
    local cProfile = new("Frame", { Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Parent = collapsedView })
    local cAvatar = new("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = th.Element, BorderSizePixel = 0, Image = "",
        ScaleType = Enum.ScaleType.Crop, Parent = cProfile,
    }, { corner(UDim.new(1, 0)), new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.3 }) })
    UIRefs.themeBind(cAvatar, "BackgroundColor3", "Element")
    UIRefs.themeBind(cAvatar:FindFirstChildOfClass("UIStroke"), "Color", "Stroke")
    table.insert(avatarImages, cAvatar)
    local cDot = new("Frame", {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 2, 1, 2), Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = Color3.fromRGB(95, 230, 140), BorderSizePixel = 0, ZIndex = 3, Parent = cProfile,
    }, { corner(UDim.new(1, 0)) })
    local cDotStroke = new("UIStroke", { Color = th.Background, Thickness = 2, Parent = cDot })
    UIRefs.themeBind(cDotStroke, "Color", "Background")
    local cName = new("TextLabel", {
        Position = UDim2.fromOffset(50, 0), Size = UDim2.new(1, -62, 1, 0), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 15, Text = LocalPlayer.DisplayName, TextColor3 = th.Text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = collapsedView,
    })
    UIRefs.themeBind(cName, "TextColor3", "Text")

    -- Top island (290x38): avatar + uppercase name + FPS/ping
    local island = new("CanvasGroup", {
        Name = "Island", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1,
        Visible = false, ZIndex = 6, Parent = root,
    })
    UIRefs.Island = island
    local iBg = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = island })
    local iAvatar = new("ImageLabel", {
        Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = th.Element,
        BorderSizePixel = 0, Image = "", ScaleType = Enum.ScaleType.Crop, Parent = island,
    }, { corner(UDim.new(1, 0)) })
    UIRefs.themeBind(iAvatar, "BackgroundColor3", "Element")
    table.insert(avatarImages, iAvatar)
    local iName = new("TextLabel", {
        Position = UDim2.fromOffset(40, 0), Size = UDim2.fromOffset(100, islandH), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 13, Text = string.upper(LocalPlayer.DisplayName), TextColor3 = th.Text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = island,
    })
    UIRefs.themeBind(iName, "TextColor3", "Text")
    local iPing = new("TextLabel", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 0), Size = UDim2.fromOffset(130, islandH),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12, RichText = true, Text = "",
        TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Right, Parent = island,
    })
    UIRefs.themeBind(iPing, "TextColor3", "Text")
    UIRefs.IslandPing = iPing

    -- Drag helper: the input tracks the pointer, while a spring follows it with
    -- a small elastic overshoot. This gives the whole glass window a jelly-like feel.
    local function bindRootDrag(hit, onClick)
        hit.InputBegan:Connect(function(input)
            if not State.Alive then return end
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
            local center = root.AbsolutePosition + (root.AbsoluteSize / 2)
            local offX, offY = center.X - vp.X / 2, center.Y - vp.Y / 2
            local pointer = input.Position
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                local okPointer, mousePosition = pcall(function() return UserInputService:GetMouseLocation() end)
                if okPointer then pointer = mousePosition end
            end
            local spring = {
                PosX = offX, PosY = offY, TargetX = offX, TargetY = offY,
                VelX = 0, VelY = 0,
            }
            State.WindowSpring = spring
            State.WindowDrag = {
                InputType = input.UserInputType,
                InputObject = input,
                StartX = pointer.X, StartY = pointer.Y,
                OffX = offX, OffY = offY,
                Moved = false, Click = onClick, Spring = spring,
            }
        end)
    end

    -- Top strip: drag window, click to collapse to the 170x44 mini view
    local dragStrip = new("TextButton", {
        Name = "DragGrip", BackgroundTransparency = 1, AutoButtonColor = false, Text = "",
        Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -180, 0, 36), ZIndex = 10, Parent = body,
    })
    UIRefs.dragGrip = dragStrip
    bindRootDrag(dragStrip, function() UIRefs.setCollapsed(true) end)

    local cHit = new("TextButton", {
        Name = "Hit", BackgroundTransparency = 1, AutoButtonColor = false, Text = "",
        Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = collapsedView,
    })
    bindRootDrag(cHit, function() UIRefs.setCollapsed(false) end)
    cHit.MouseEnter:Connect(function()
        if State.Alive then tween(cBg, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.94 }) end
    end)
    cHit.MouseLeave:Connect(function()
        if State.Alive then tween(cBg, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }) end
    end)

    local iHit = new("TextButton", {
        Name = "Hit", BackgroundTransparency = 1, AutoButtonColor = false, Text = "",
        Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = island,
    })
    bindRootDrag(iHit, function()
        if State.Alive and State.MenuIsland then UIRefs.toggleMenu(true) end
    end)
    iHit.MouseEnter:Connect(function()
        if State.Alive then tween(iBg, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.94 }) end
    end)
    iHit.MouseLeave:Connect(function()
        if State.Alive then tween(iBg, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }) end
    end)

    -- Avatar thumbnail (shared by profile, collapsed view and island)
    task.spawn(function()
        for _ = 1, 5 do
            if not State.Alive then return end
            local ok, content2, ready = pcall(function()
                return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and type(content2) == "string" and content2 ~= "" then
                for _, img in ipairs(avatarImages) do
                    if img and img.Parent then pcall(function() img.Image = content2 end) end
                end
                if ready then return end
            end
            task.wait(1)
        end
    end)

    -- FPS/ping + border/grid animation (animations throttled to ~30 Hz)
    local stats = nil
    pcall(function() stats = game:GetService("Stats") end)
    local frameCount, frameTime, animTime = 0, 0, 0
    connect(RunService.Heartbeat, function(dt)
        if root.Visible and body.Visible then
            animTime += dt
            if animTime >= (1 / 30) then
                borderGradient.Rotation = (borderGradient.Rotation + animTime * 40) % 360
                gridGradient.Offset = Vector2.new(((os.clock() * 0.12) % 2) - 1, 0)
                animTime = 0
            end
        elseif animTime ~= 0 then
            animTime = 0
        end
        frameCount += 1
        frameTime += dt
        if frameTime >= 0.5 then
            local fps = math.floor((frameCount / frameTime) + 0.5)
            frameCount, frameTime = 0, 0
            if island.Visible then
                local t = UIRefs.theme()
                local ping = nil
                if stats then
                    pcall(function()
                        local v = stats.Network.ServerStatsItem["Data Ping"]:GetValue()
                        if type(v) == "number" then ping = v end
                    end)
                end
                if not ping then
                    pcall(function()
                        local v = LocalPlayer:GetNetworkPing()
                        if type(v) == "number" then ping = v * 1000 end
                    end)
                end
                local textHex = t.Text:ToHex()
                local subHex = t.SubText:ToHex()
                local pingText
                if ping then
                    local pColor = ping < 80 and Color3.fromRGB(95, 230, 140)
                        or (ping < 150 and Color3.fromRGB(255, 205, 90) or Color3.fromRGB(255, 95, 105))
                    pingText = string.format('<font color="#%s">%d</font> <font color="#%s">ms</font>', pColor:ToHex(), math.floor(ping + 0.5), subHex)
                else
                    pingText = string.format('<font color="#%s">-- ms</font>', subHex)
                end
                local pingStr = string.format('<font color="#%s">%d</font> <font color="#%s">fps</font>   %s', textHex, fps, subHex, pingText)
                if UIRefs.LastPingText ~= pingStr then
                    UIRefs.LastPingText = pingStr
                    iPing.Text = pingStr
                end
            end
        end
    end)

    -- Open / collapse / island animations
    local tFast = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local tFade = TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local tLong = TweenInfo.new(0.46, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local tBlurClose = TweenInfo.new(0.62, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local tBack = TweenInfo.new(0.58, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local function cancelDrags()
        State.MouseDown = false
        State.WindowDrag, State.WindowSpring, State.SliderDrag, State.ColorDrag = nil, nil, nil, nil
        if root and root.Parent then root.Rotation = 0 end
    end
    local function applyBlur(size, instant)
        local b = State.MenuBlur
        if not b then return end
        if instant then
            b.Size = size
        else
            tween(b, size <= 0 and tBlurClose or tLong, { Size = size })
        end
    end
    local function islandPosition()
        return UDim2.new(0.5, 0, 0, islandTop + islandH / 2)
    end

    local function expandFromIsland(instant)
        root.Visible = true
        root.GroupTransparency = 0
        borderStroke.Transparency = 0
        scale.Scale = 1
        local saved = State.MenuSaved or {}
        local targetSize = saved.Size or UDim2.fromOffset(windowW, windowH)
        local targetPos = saved.Position or UDim2.fromScale(0.5, 0.5)
        local token = State.MenuAnimToken
        if instant then
            island.Visible = false
            island.GroupTransparency = 1
            root.Size = targetSize
            root.Position = targetPos
            menuCorner.CornerRadius = UDim.new(0, 12)
            applyBlur(UIRefs.theme().Blur, true)
            local view, other = body, collapsedView
            if State.MenuCollapsed then view, other = collapsedView, body end
            other.Visible = false
            other.GroupTransparency = 1
            view.Visible = true
            view.GroupTransparency = 0
            return
        end
        applyBlur(UIRefs.theme().Blur, false)
        tween(island, tFade, { GroupTransparency = 1 })
        task.delay(0.12, function()
            if State.MenuAnimToken ~= token or not State.Alive then return end
            island.Visible = false
            tween(root, tLong, { Size = targetSize, Position = targetPos })
            tween(menuCorner, tLong, { CornerRadius = UDim.new(0, 12) })
            task.delay(0.15, function()
                if State.MenuAnimToken ~= token or not State.Alive then return end
                local view, other = body, collapsedView
                if State.MenuCollapsed then view, other = collapsedView, body end
                other.Visible = false
                other.GroupTransparency = 1
                view.Visible = true
                view.GroupTransparency = 1
                tween(view, tLong, { GroupTransparency = 0 })
            end)
        end)
    end

    local function expandMenu(instant)
        local wasIsland = State.MenuIsland and true or false
        State.MenuOpen = true
        State.MenuIsland = false
        State.MenuAnimToken = (State.MenuAnimToken or 0) + 1
        cancelDrags()
        if wasIsland and root.Visible then
            expandFromIsland(instant)
            return
        end
        island.Visible = false
        island.GroupTransparency = 1
        root.Visible = true
        local view, other = body, collapsedView
        if State.MenuCollapsed then view, other = collapsedView, body end
        other.Visible = false
        other.GroupTransparency = 1
        view.Visible = true
        if instant then
            root.GroupTransparency = 0
            view.GroupTransparency = 0
            borderStroke.Transparency = 0
            scale.Scale = 1
            applyBlur(UIRefs.theme().Blur, true)
        else
            view.GroupTransparency = 0
            root.GroupTransparency = 1
            borderStroke.Transparency = 1
            scale.Scale = 0.9
            tween(root, tLong, { GroupTransparency = 0 })
            tween(borderStroke, tLong, { Transparency = 0 })
            tween(scale, tBack, { Scale = 1 })
            applyBlur(UIRefs.theme().Blur, false)
        end
    end

    local function collapseToIsland(instant)
        State.MenuSaved = { Position = root.Position, Size = root.Size }
        State.MenuOpen = false
        State.MenuIsland = true
        State.MenuAnimToken = (State.MenuAnimToken or 0) + 1
        cancelDrags()
        if UIRefs.cancelKeyCapture then pcall(UIRefs.cancelKeyCapture) end
        if UIRefs.closePalette then pcall(UIRefs.closePalette) end
        local token = State.MenuAnimToken
        if instant then
            applyBlur(0, true)
            body.Visible = false
            body.GroupTransparency = 1
            collapsedView.Visible = false
            collapsedView.GroupTransparency = 1
            island.Visible = true
            island.GroupTransparency = 0
            root.Visible = true
            root.GroupTransparency = 0
            root.Size = UDim2.fromOffset(islandW, islandH)
            root.Position = islandPosition()
            menuCorner.CornerRadius = UDim.new(0, islandH / 2)
            borderStroke.Transparency = 0
            scale.Scale = 1
            return
        end
        applyBlur(0, false)
        tween(body, tFade, { GroupTransparency = 1 })
        tween(collapsedView, tFade, { GroupTransparency = 1 })
        task.delay(0.12, function()
            if State.MenuAnimToken ~= token or not State.Alive then return end
            body.Visible = false
            body.GroupTransparency = 1
            collapsedView.Visible = false
            collapsedView.GroupTransparency = 1
            island.Visible = true
            island.GroupTransparency = 1
            tween(island, tLong, { GroupTransparency = 0 })
            tween(root, tLong, { Size = UDim2.fromOffset(islandW, islandH), Position = islandPosition() })
            tween(menuCorner, tLong, { CornerRadius = UDim.new(0, islandH / 2) })
        end)
    end

    local function fullCloseMenu(instant)
        State.MenuOpen = false
        State.MenuIsland = false
        State.MenuAnimToken = (State.MenuAnimToken or 0) + 1
        cancelDrags()
        if UIRefs.cancelKeyCapture then pcall(UIRefs.cancelKeyCapture) end
        local function hideAll()
            body.Visible = false
            collapsedView.Visible = false
            island.Visible = false
            root.Visible = false
            root.GroupTransparency = 1
            scale.Scale = 0.92
            borderStroke.Transparency = 1
            applyBlur(0, true)
        end
        if instant then
            hideAll()
            return
        end
        applyBlur(0, false)
        tween(root, tFade, { GroupTransparency = 1 })
        tween(borderStroke, tFade, { Transparency = 1 })
        tween(scale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.92 })
        task.delay(tFade.Time, function()
            if State.MenuOpen or not State.Alive then return end
            hideAll()
        end)
    end

    local function setCollapsed(collapsed, instant)
        if not State.MenuOpen or State.MenuIsland or not root.Visible then return end
        collapsed = collapsed and true or false
        if State.MenuCollapsed == collapsed then return end
        if not instant then
            if os.clock() < (State.CollapseBusyUntil or 0) then return end
            State.CollapseBusyUntil = os.clock() + 0.18
        end
        State.MenuCollapsed = collapsed
        cancelDrags()
        local dx, dy = (collapsedW - windowW) / 2, (collapsedH - windowH) / 2
        if collapsed then
            local pos = root.Position
            if instant then
                body.Visible = false
                body.GroupTransparency = 1
                collapsedView.Visible = true
                collapsedView.GroupTransparency = 0
                root.Size = UDim2.fromOffset(collapsedW, collapsedH)
                root.Position = UDim2.new(pos.X.Scale, pos.X.Offset + dx, pos.Y.Scale, pos.Y.Offset + dy)
            else
                tween(body, tFast, { GroupTransparency = 1 })
                task.delay(tFast.Time, function()
                    if State.MenuCollapsed ~= true or not State.Alive then return end
                    body.Visible = false
                    body.GroupTransparency = 1
                    collapsedView.Visible = true
                    collapsedView.GroupTransparency = 1
                    tween(collapsedView, tLong, { GroupTransparency = 0 })
                    tween(root, tLong, {
                        Size = UDim2.fromOffset(collapsedW, collapsedH),
                        Position = UDim2.new(pos.X.Scale, pos.X.Offset + dx, pos.Y.Scale, pos.Y.Offset + dy),
                    })
                end)
            end
        else
            local pos = root.Position
            if instant then
                collapsedView.Visible = false
                collapsedView.GroupTransparency = 1
                root.Size = UDim2.fromOffset(windowW, windowH)
                root.Position = UDim2.new(pos.X.Scale, pos.X.Offset - dx, pos.Y.Scale, pos.Y.Offset - dy)
                body.Visible = true
                body.GroupTransparency = 0
            else
                tween(collapsedView, tFast, { GroupTransparency = 1 })
                task.delay(tFast.Time, function()
                    if State.MenuCollapsed ~= false or not State.Alive then return end
                    collapsedView.Visible = false
                    collapsedView.GroupTransparency = 1
                    tween(root, tLong, {
                        Size = UDim2.fromOffset(windowW, windowH),
                        Position = UDim2.new(pos.X.Scale, pos.X.Offset - dx, pos.Y.Scale, pos.Y.Offset - dy),
                    })
                    task.delay(0.15, function()
                        if State.MenuCollapsed ~= false or not State.Alive then return end
                        body.Visible = true
                        body.GroupTransparency = 1
                        tween(body, tLong, { GroupTransparency = 0 })
                    end)
                end)
            end
        end
    end

    UIRefs.expandMenu = expandMenu
    UIRefs.collapseToIsland = collapseToIsland
    UIRefs.fullCloseMenu = fullCloseMenu
    UIRefs.setCollapsed = setCollapsed

    function UIRefs.toggleMenu(force, instant, fullClose, quiet)
        if not State.Alive then return end
        if fullClose then
            fullCloseMenu(instant)
            return
        end
        local target = force
        if target == nil then
            target = not (State.MenuOpen and not State.MenuIsland)
        end
        if target then
            if State.MenuOpen and not State.MenuIsland then return end
        else
            if State.MenuIsland and not State.MenuOpen then return end
            if not root.Visible then return end
        end
        if not instant then
            if os.clock() < (State.MenuBusyUntil or 0) then return end
            State.MenuBusyUntil = os.clock() + 0.18
        end
        if target then
            expandMenu(instant)
        else
            collapseToIsland(instant)
        end
        if UIRefs.Indicator then pcall(UIRefs.refreshChrome) end
        if not quiet then pcall(State.PlaySound, "click") end
    end

    -- Indicator (HUD layer, separate from menu)
    local overlay = Util.ensureOverlay()
    local indicator = new("Frame", {
        Name = "Indicator", BackgroundColor3 = th.Background, BackgroundTransparency = 0.22,
        BorderSizePixel = 0, Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(10, 26),
        AutomaticSize = Enum.AutomaticSize.X, Visible = false, ZIndex = 30, Parent = overlay,
    }, { corner(8) })
    local indStroke = new("UIStroke", { Color = th.Stroke, Thickness = 1, Transparency = 0.45, Parent = indicator })
    UIRefs.themeBind(indStroke, "Color", "Stroke")
    local indDot = new("Frame", {
        BackgroundColor3 = th.Success, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 10),
        Size = UDim2.fromOffset(6, 6), ZIndex = 31, Parent = indicator,
    }, { corner(3) })
    local indLabel = new("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(22, 0), Size = UDim2.fromOffset(10, 26),
        AutomaticSize = Enum.AutomaticSize.X, Font = Enum.Font.GothamBold, TextSize = 11.5,
        TextColor3 = th.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = "", ZIndex = 31, Parent = indicator,
    })
    UIRefs.Indicator, UIRefs.IndicatorDot, UIRefs.IndicatorLabel = indicator, indDot, indLabel

    State.MenuShellReady = true
    UIRefs.refreshChrome()
end


-- ---------------------------------------------------------------------------
-- Schema controls (classic flat cards, toggle glow, inline HSV picker)
-- ---------------------------------------------------------------------------
local FIELD_LABELS = {
    ["Language"] = "label.language", ["Theme"] = "label.theme", ["ToggleKey"] = "label.menukey",
    ["Notifications"] = "label.notifications", ["Sounds"] = "label.sounds", ["Indicator"] = "label.indicator",
    ["Sky.Enabled"] = "label.customsky", ["Sky.Selected"] = "label.customskychoice",
    ["Fog.Enabled"] = "label.fogenabled", ["Fog.Preset"] = "label.fogpreset",
    ["Fog.Color"] = "label.fogcolor", ["Fog.Density"] = "label.fogdensity",
    ["FullBright.Enabled"] = "label.fullbright",
    ["ESP.Enabled"] = "label.esp", ["ESP.MaxDistance"] = "label.maxesp", ["ESP.Police"] = "label.policeesp",
    ["ESP.Criminals"] = "label.criminals", ["ESP.Peaceful"] = "label.peaceful", ["ESP.Box"] = "label.box",
    ["ESP.Fill"] = "label.fill", ["ESP.Health"] = "label.health", ["ESP.Names"] = "label.names",
    ["ESP.Distance"] = "label.distance", ["ESP.Role"] = "label.role", ["ESP.Glow"] = "label.glow",
    ["ESP.Tracer"] = "label.tracer", ["ESP.BulletTrace"] = "label.bullettrace", ["ESP.Cash"] = "label.cash",
    ["ESP.Resources"] = "label.resources",
    ["ESP.ResourceColor"] = "label.resourcecolor", ["ESP.TungSkin"] = "label.tungskin", ["ESP.WireframeChams"] = "label.wirechams",
    ["ESP.WeaponChamsColor"] = "label.weaponchamscolor", ["ESP.WeaponChamsRGB"] = "label.weaponchamsrgb",
    ["ESP.WeaponChamsRGBSpeed"] = "label.weaponchamsrgbspeed", ["ESP.Color"] = "label.color", ["ESP.PoliceColor"] = "label.policecolor",
    ["ESP.CriminalColor"] = "label.criminalcolor",
    ["Aim.Enabled"] = "label.aimlock", ["Aim.Silent"] = "label.silent", ["Aim.VisibleCheck"] = "label.visible",
    ["Aim.Part"] = "label.aimpart", ["Aim.Priority"] = "label.priority", ["Aim.Prediction"] = "label.prediction",
    ["Aim.PredictionTime"] = "label.predtime", ["Aim.ShowFov"] = "label.showfov", ["Aim.ShowMeters"] = "label.meters",
    ["Aim.Police"] = "label.targetpolice", ["Aim.Criminals"] = "label.targetcriminals", ["Aim.Peaceful"] = "label.targetpeaceful",
    ["Aim.NoKnockout"] = "label.noknock", ["Aim.HighlightTarget"] = "label.aimhighlight", ["Aim.Fov"] = "label.fov",
    ["Aim.Smoothness"] = "label.smooth", ["Aim.MaxDistance"] = "label.aimdist", ["Aim.TargetColor"] = "label.targetcolor",
    ["Aim.Crosshair"] = "label.crosshair", ["Aim.CrosshairStyle"] = "label.crossstyle", ["Aim.CrosshairColor"] = "label.crosscolor",
    ["Rage.Spin"] = "label.spin", ["Rage.SpinSpeed"] = "label.spinspeed", ["Rage.AntiAim"] = "label.antiaim", ["Rage.NoSpread"] = "label.nospread",
    ["Rage.NoRecoil"] = "label.norecoil", ["Rage.AutoFire"] = "label.autofire", ["Rage.AutoFireKey"] = "label.autofirekey",
    ["Rage.AutoFireDelay"] = "label.autofiredelay", ["Rage.RapidFire"] = "label.rapidfire", ["Rage.RapidFireDelay"] = "label.rapiddelay",
    ["Rage.Trigger"] = "label.trigger", ["Rage.TriggerDelay"] = "label.triggerdelay", ["Rage.TriggerRadius"] = "label.triggerradius",
    ["Rage.Speed"] = "label.speed", ["Rage.SpeedValue"] = "label.speedvalue", ["Rage.AutoArrest"] = "label.arrest",
    ["Rage.AutoArrestRadius"] = "label.arrestradius", ["Rage.AutoLoot"] = "label.loot", ["Rage.AutoLootRadius"] = "label.lootradius",
    ["Rage.CarFly"] = "label.carfly", ["Rage.CarFlySpeed"] = "label.carflyspeed", ["Rage.CarFlyKey"] = "label.carflykey",
    ["Camera.Freecam"] = "label.freecam", ["Camera.FreecamSpeed"] = "label.freecamspeed", ["Camera.FreecamKey"] = "label.freecamkey", ["Camera.Aspect43"] = "label.aspect43",
    ["Camera.FovEnabled"] = "label.fovenabled", ["Camera.FovValue"] = "label.fovvalue",
    ["Hit.Sound"] = "label.hitsound", ["Hit.Effect"] = "label.hiteffect",
    ["Alerts.Police"] = "label.alertpolice", ["Alerts.Criminals"] = "label.alertcriminals", ["Alerts.Distance"] = "label.alertdist",
}
UIRefs.FIELD_LABELS = FIELD_LABELS
UIRefs.FieldLabels = FIELD_LABELS
UIRefs.FieldPage = {}


return FIELD_LABELS
end)();
