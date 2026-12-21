-- ============================================================================
-- MODULE: ui/23_menu_shell.lua
-- Каркас меню: геометрия окна, refreshChrome, переключение вкладок.
-- ============================================================================
local windowW, windowH, sidebarW, collapsedW, collapsedH, islandW, islandH, islandTop, TABS = (function()
-- ---------------------------------------------------------------------------
-- Menu shell (classic 720x360 glass window, sliding glow, island)
-- ---------------------------------------------------------------------------
local windowW, windowH, sidebarW = 720, 360, 168
local collapsedW, collapsedH, islandW, islandH, islandTop = 170, 44, 290, 38, 12
State.MenuW, State.MenuH, State.SidebarW = windowW, windowH, sidebarW
State.MenuOpen = false
State.MenuIsland = false
State.MenuCollapsed = false
State.MenuAnimToken = 0
State.MenuBusyUntil = 0
State.CollapseBusyUntil = 0

UIRefs.ColorClosers = UIRefs.ColorClosers or {}
function UIRefs.closePalette()
    local list = UIRefs.ColorClosers
    local i = 1
    while i <= #list do
        local entry = list[i]
        if not entry.Owner or not entry.Owner.Parent then
            table.remove(list, i)
        else
            pcall(entry.Fn)
            i += 1
        end
    end
end

function UIRefs.refreshChrome()
    if not State.MenuRoot then return end
    local count = 0
    if Config.ESP.Enabled then count += 1 end
    if Config.ESP.TungSkin then count += 1 end
    if Config.ESP.WireframeChams then count += 1 end
    if Config.FullBright and Config.FullBright.Enabled then count += 1 end
    if Config.Aim.Enabled then count += 1 end
    if Config.Aim.Silent then count += 1 end
    if Config.Rage.AutoFire then count += 1 end
    if Config.Rage.Trigger then count += 1 end
    if Config.Rage.Spin then count += 1 end
    if Config.Rage.AntiAim then count += 1 end
    if Config.Rage.NoSpread then count += 1 end
    if Config.Rage.NoRecoil then count += 1 end
    if Config.Rage.RapidFire then count += 1 end
    if Config.Rage.Speed then count += 1 end
    if Config.Rage.AutoArrest then count += 1 end
    if Config.Rage.AutoLoot then count += 1 end
    if Config.Rage.CarFly then count += 1 end
    if Config.Camera.Freecam then count += 1 end
    if Config.Camera.Aspect43 then count += 1 end
    if Config.Hit.Sound then count += 1 end
    if Config.Hit.Effect then count += 1 end
    if UIRefs.ActiveCountLabel then UIRefs.ActiveCountLabel.Text = Locale.t("menu.active", count) end
    if UIRefs.FootHint then UIRefs.FootHint.Text = Util.keyName(Config.ToggleKey) .. "  •  ROB RUSH" end
    if UIRefs.Indicator then
        local active = {}
        local function add(k) table.insert(active, Locale.t(k)) end
        if Config.ESP.Enabled then add("ind.ESP") end
        if Config.ESP.TungSkin then add("ind.SKIN") end
        if Config.ESP.WireframeChams then add("ind.CHAMS") end
        if Config.FullBright and Config.FullBright.Enabled then add("ind.FULLBRIGHT") end
        if Config.Aim.Enabled then add("ind.AIMLOCK") end
        if Config.Aim.Silent then add("ind.SILENT") end
        if Config.Rage.AutoFire then add("ind.AUTO FIRE") end
        if Config.Rage.Trigger then add("ind.TRIGGER") end
        if Config.Rage.AutoArrest then add("ind.ARREST") end
        if Config.Rage.AutoLoot then add("ind.LOOT") end
        if Config.Rage.CarFly then add("ind.CAR FLY") end
        if Config.Camera.Freecam then add("ind.FREECAM") end
        if Config.Camera.Aspect43 then add("ind.4:3") end
        if Config.Hit.Sound then add("ind.HIT SOUND") end
        if Config.Hit.Effect then add("ind.HIT FX") end
        if Config.Rage.Speed then add("ind.SPEED") end
        if Config.Rage.Spin then add("ind.SPIN") end
        if Config.Rage.AntiAim then add("ind.ANTI AIM") end
        if Config.Rage.NoSpread then add("ind.NO SPREAD") end
        if Config.Rage.NoRecoil then add("ind.NO RECOIL") end
        if Config.Indicator and #active > 0 and not State.MenuOpen then
            UIRefs.Indicator.Visible = true
            UIRefs.IndicatorLabel.Text = table.concat(active, "  •  ")
            local th = UIRefs.theme()
            UIRefs.IndicatorDot.BackgroundColor3 = th.Success
            UIRefs.IndicatorLabel.TextColor3 = th.Text
            UIRefs.Indicator.BackgroundColor3 = th.Background
            UIRefs.Indicator.BackgroundTransparency = 0.22
        else
            UIRefs.Indicator.Visible = false
        end
    end
    local th = UIRefs.theme()
    for id, tab in pairs(UIRefs.Tabs) do
        local on = (id == UIRefs.ActiveTab) and not UIRefs.SearchActive
        tab.Button.BackgroundColor3 = th.Element
        tab.Button.BackgroundTransparency = on and th.ElementAlpha or 1
        tab.Label.TextColor3 = on and th.Text or th.SubText
    end
    if UIRefs.TabIndicator then
        UIRefs.TabIndicator.Visible = (not UIRefs.SearchActive) and (UIRefs.Tabs[UIRefs.ActiveTab] ~= nil)
    end
end

function UIRefs.selectTab(id, instant, silent)
    if not UIRefs.Pages or not UIRefs.Pages[id] then id = "visuals" end
    local activeHolderExisting = UIRefs.PageHolders and UIRefs.PageHolders[id]
    if id == UIRefs.ActiveTab and not UIRefs.SearchActive then
        if activeHolderExisting and not activeHolderExisting.Visible then
            activeHolderExisting.Visible = true
            activeHolderExisting.Position = UDim2.fromOffset(0, 0)
            activeHolderExisting.GroupTransparency = 0
            local tab = UIRefs.Tabs and UIRefs.Tabs[id]
            local ind = UIRefs.TabIndicator
            if tab and ind then
                ind.Position = UDim2.fromOffset(0, 78 + ((tab.Order or 1) - 1) * 40 + 8)
                ind.Visible = true
                UIRefs.TabIndicatorReady = true
            end
            local page = UIRefs.Pages and UIRefs.Pages[id]
            if page then page.CanvasPosition = Vector2.zero end
            if UIRefs.refreshChrome then UIRefs.refreshChrome() end
        end
        return
    end
    if UIRefs.closePalette then pcall(UIRefs.closePalette) end
    local cameFromSearch = UIRefs.SearchActive and true or false
    local changed = (UIRefs.ActiveTab ~= id) or cameFromSearch
    if not silent and not instant and State.PlaySound then pcall(State.PlaySound, "click") end
    UIRefs.ActiveTab = id
    UIRefs.SearchActive = false
    if UIRefs.clearSearchResults then pcall(UIRefs.clearSearchResults) end
    if UIRefs.SearchBox and UIRefs.SearchBox.Text ~= "" then
        UIRefs.SuppressSearchRebuild = true
        UIRefs.SearchBox.Text = ""
        UIRefs.SuppressSearchRebuild = false
    end
    if UIRefs.SearchHolder then
        UIRefs.SearchHolder.Visible = false
        UIRefs.SearchHolder.GroupTransparency = 1
        UIRefs.SearchHolder.Position = UDim2.fromOffset(0, 14)
    end
    if UIRefs.SearchTitle then UIRefs.SearchTitle.Text = Locale.t("search.title") end
    UIRefs.SelectToken = (UIRefs.SelectToken or 0) + 1
    local token = UIRefs.SelectToken
    local activeHolder = UIRefs.PageHolders and UIRefs.PageHolders[id]
    local tOut = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tIn = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local hadVisible = false
    for pageId, holder in pairs(UIRefs.PageHolders or {}) do
        if pageId ~= id and holder.Visible and holder.GroupTransparency < 1 then
            hadVisible = true
        end
    end
    if cameFromSearch then hadVisible = false end
    for pageId, holder in pairs(UIRefs.PageHolders or {}) do
        if pageId ~= id and holder.Visible then
            if instant or not changed then
                holder.Visible = false
                holder.GroupTransparency = 1
                holder.Position = UDim2.fromOffset(0, 14)
            else
                tween(holder, tOut, { GroupTransparency = 1, Position = UDim2.fromOffset(0, -10) })
                task.delay(tOut.Time, function()
                    if UIRefs.SelectToken == token then
                        holder.Visible = false
                        holder.GroupTransparency = 1
                        holder.Position = UDim2.fromOffset(0, 14)
                    end
                end)
            end
        end
    end
    if activeHolder then
        if instant or not changed or not hadVisible then
            activeHolder.Visible = true
            activeHolder.Position = UDim2.fromOffset(0, 0)
            activeHolder.GroupTransparency = 0
            local page = UIRefs.Pages and UIRefs.Pages[id]
            if page then page.CanvasPosition = Vector2.zero end
        else
            activeHolder.Visible = false
            activeHolder.GroupTransparency = 1
            activeHolder.Position = UDim2.fromOffset(0, 14)
            task.delay(0.12, function()
                if UIRefs.SelectToken ~= token or not State.Alive then return end
                activeHolder.Position = UDim2.fromOffset(0, 14)
                activeHolder.GroupTransparency = 1
                activeHolder.Visible = true
                local page = UIRefs.Pages and UIRefs.Pages[id]
                if page then page.CanvasPosition = Vector2.zero end
                tween(activeHolder, tIn, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) })
            end)
        end
    end
    local tab = UIRefs.Tabs and UIRefs.Tabs[id]
    local ind = UIRefs.TabIndicator
    if tab and ind then
        local y = 78 + ((tab.Order or 1) - 1) * 40 + 8
        local target = UDim2.fromOffset(0, y)
        if instant or not UIRefs.TabIndicatorReady or not changed then
            ind.Position = target
        else
            tween(ind, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = target })
        end
        ind.Visible = true
        UIRefs.TabIndicatorReady = true
    end
    UIRefs.refreshChrome()
end

local TABS = {
    { id = "visuals", key = "tab.visuals" },
    { id = "aim", key = "tab.aim" },
    { id = "rage", key = "tab.rage" },
    { id = "settings", key = "tab.settings" },
}


return windowW, windowH, sidebarW, collapsedW, collapsedH, islandW, islandH, islandTop, TABS
end)();
