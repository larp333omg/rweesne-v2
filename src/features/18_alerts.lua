-- ============================================================================
-- MODULE: features/18_alerts.lua
-- Оповещения о полиции и преступниках рядом.
-- ============================================================================
(function()
-- ============================================================================
-- ALERTS
-- ============================================================================
State.AlertCooldown = {}
State.NextAlertCheck = 0
function Util.stepAlerts()
    if not State.Alive then return end
    local alerts = Config.Alerts
    if not alerts.Police and not alerts.Criminals then return end
    local now = os.clock()
    if now < (State.NextAlertCheck or 0) then return end
    State.NextAlertCheck = now + 0.45
    local root = Util.getLocalRoot()
    if not root then return end
    local origin = root.Position
    local radius = tonumber(alerts.Distance) or 150
    for _, entry in ipairs(State.PlayerList) do
        if Aim.isTargetEntry(entry) and entry.Player ~= LocalPlayer then
            local role = entry.Role
            local on = (role == "Police" and alerts.Police) or (role == "Criminal" and alerts.Criminals)
            if on then
                local dist = (entry.Root.Position - origin).Magnitude
                if dist <= radius then
                    local key = tostring(entry.Player.UserId) .. role
                    if now >= (State.AlertCooldown[key] or 0) then
                        State.AlertCooldown[key] = now + 7
                        local title = role == "Police" and Locale.t("toast.alert.police") or Locale.t("toast.alert.criminal")
                        local body = string.format("%s • %dm", tostring(entry.Name), math.floor(dist + 0.5))
                        if State.Notify then pcall(State.Notify, title, body, role == "Police" and "police" or "criminal", 3.5) end
                        if State.PlaySound then pcall(State.PlaySound, role == "Police" and "alert" or "alert") end
                    end
                end
            end
        end
    end
end


end)();
