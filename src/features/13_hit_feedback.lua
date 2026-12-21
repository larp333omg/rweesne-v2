-- ============================================================================
-- MODULE: features/13_hit_feedback.lua
-- Звук и визуальный эффект попадания.
-- ============================================================================
(function()
-- ============================================================================
-- HIT FEEDBACK  (hit sound + hit effect drawn on the hit player)
-- ============================================================================
State.HitFeedback = { Seen = {}, Recent = {}, RecentPos = {}, Voices = {}, VoiceIndex = 0, LastSoundAt = 0, RecentAt = 0, Effects = {} }
local HIT_SOUND_ID = "rbxasset://sounds/electronicpingshort.wav"
local HIT_VOICE_COUNT = 6
function State.HitFeedback.noteTarget(entry)
    local hf = State.HitFeedback
    if entry and entry.Model then
        local now = os.clock()
        local model = entry.Model
        hf.Recent[model] = now
        hf.RecentAt = now
        local head = model:FindFirstChild("Head") or entry.Root
        if head and head:IsA("BasePart") then hf.RecentPos[model] = head.Position end
    end
end
function State.HitFeedback.getVoice()
    local hf = State.HitFeedback
    local voices = hf.Voices
    if not voices then voices = {}; hf.Voices = voices end
    for i = 1, HIT_VOICE_COUNT do
        local v = voices[i]
        if v and not v.Parent then voices[i] = nil; v = nil end
        if not v then
            local ok, created = pcall(function()
                return new("Sound", {
                    Name = "RWEESNE_HitSound" .. i, SoundId = HIT_SOUND_ID,
                    Volume = 0.5, Parent = PlayerGui,
                })
            end)
            if ok and created then voices[i] = created; return created end
        else
            local playing = true
            pcall(function() playing = v.IsPlaying end)
            if not playing then return v end
        end
    end
    local idx = ((hf.VoiceIndex or 0) % HIT_VOICE_COUNT) + 1
    hf.VoiceIndex = idx
    return voices[idx]
end
function State.HitFeedback.playVoice(speed, volume)
    local voice = State.HitFeedback.getVoice()
    if not voice then return end
    pcall(function()
        voice.PlaybackSpeed = speed
        voice.Volume = volume
        voice.TimePosition = 0
        voice:Play()
    end)
end
function State.HitFeedback.playSound(killed)
    -- Short built-in ping with slight random pitch so repeated hits never
    -- sound mechanical; a kill adds a lower second note as a confirm.
    local jitter = 0.97 + math.random() * 0.06
    if killed then
        State.HitFeedback.playVoice(0.84 * jitter, 0.62)
        task.delay(0.055, function()
            if State.Alive and Config.Hit.Sound then
                State.HitFeedback.playVoice(1.12 * jitter, 0.46)
            end
        end)
    else
        State.HitFeedback.playVoice(1.62 * jitter, 0.38)
    end
end
function State.HitFeedback.spawnEffect(model, part, pos, killed)
    local hf = State.HitFeedback
    if not pos then
        local src = part
        if not src or not src.Parent or not src:IsDescendantOf(workspace) then
            src = model and (model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart"))
        end
        if src and src:IsA("BasePart") then pos = src.Position end
    end
    if not pos then return end
    -- Local, invisible, anchored marker at the exact impact point: the marker
    -- stays where the shot landed instead of being parented into characters.
    local okA, anchor = pcall(function()
        local p = Instance.new("Part")
        p.Name = "RWEESNE_HitAnchor"
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
        p.Transparency, p.Size = 1, Vector3.new(0.2, 0.2, 0.2)
        p.Position = pos
        p.Parent = workspace
        return p
    end)
    if not okA or not anchor then return end
    local accent = Color3.fromRGB(255, 255, 255)
    if killed then
        accent = Color3.fromRGB(255, 74, 88)
    elseif type(UIRefs.theme) == "function" then
        local okT, th = pcall(UIRefs.theme)
        if okT and th and th.Accent then
            accent = th.Accent:Lerp(Color3.new(1, 1, 1), 0.55)
        end
    end
    local dark = Color3.fromRGB(6, 8, 12)
    local size = killed and 68 or 54
    local gui = new("BillboardGui", {
        Name = "RWEESNE_HitFX", Adornee = anchor, Parent = anchor,
        Size = UDim2.fromOffset(size, size), AlwaysOnTop = true, LightInfluence = 0,
        MaxDistance = 700, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    local center = UDim2.fromScale(0.5, 0.5)
    -- Clean 4-tick hitmarker X: punches outward from the center and fades.
    local gap = killed and 5.5 or 4.5
    local tickLen = killed and 15 or 12
    local thick = killed and 3.4 or 2.8
    local dirs = { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }
    local ticks = {}
    for i, d in ipairs(dirs) do
        local nx, ny = d[1] * 0.70710678, d[2] * 0.70710678
        local tick = new("Frame", {
            Name = "Tick" .. i, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, nx * (gap * 0.55), 0.5, ny * (gap * 0.55)),
            Size = UDim2.fromOffset(tickLen * 0.45, thick),
            BackgroundColor3 = accent, BackgroundTransparency = 0.05, BorderSizePixel = 0,
            Rotation = math.deg(math.atan2(ny, nx)), Parent = gui,
        }, { corner(1.6), new("UIStroke", { Color = dark, Thickness = 1.7, Transparency = 0.2, Parent = tick }) })
        ticks[i] = { Frame = tick, Nx = nx, Ny = ny }
    end
    local diamond, diamondStroke = nil, nil
    if killed then
        diamond = new("Frame", {
            Name = "Diamond", AnchorPoint = Vector2.new(0.5, 0.5), Position = center,
            Size = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, BorderSizePixel = 0,
            Rotation = 45, Parent = gui,
        }, { corner(1.5), new("UIStroke", { Color = accent, Thickness = 1.8, Transparency = 0.1, Parent = diamond }) })
        diamondStroke = diamond:FindFirstChildOfClass("UIStroke")
    end
    local expand = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local fade = TweenInfo.new(0.17, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    pcall(function()
        for _, t in ipairs(ticks) do
            local f = t.Frame
            local off = gap + tickLen * 0.5
            tween(f, expand, {
                Position = UDim2.new(0.5, t.Nx * off, 0.5, t.Ny * off),
                Size = UDim2.fromOffset(tickLen, thick),
                BackgroundTransparency = 0,
            })
            local st = f:FindFirstChildOfClass("UIStroke")
            task.delay(0.12, function()
                if f.Parent then
                    tween(f, fade, { BackgroundTransparency = 1, Size = UDim2.fromOffset(tickLen * 0.9, thick * 0.7) })
                    if st and st.Parent then tween(st, fade, { Transparency = 1 }) end
                end
            end)
        end
        if diamond then
            tween(diamond, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(40, 40), Rotation = 135 })
            if diamondStroke then tween(diamondStroke, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1, Thickness = 0.5 }) end
        end
    end)
    hf.Effects[#hf.Effects + 1] = gui
    task.delay(0.36, function()
        if gui then pcall(function() if gui.Parent then gui:Destroy() end end) end
        if anchor then pcall(function() if anchor.Parent then anchor:Destroy() end end) end
        local list = hf.Effects
        for i = #list, 1, -1 do
            if list[i] == gui then table.remove(list, i) end
        end
    end)
end
function State.HitFeedback.trigger(model, part, pos, killed)
    local hf = State.HitFeedback
    local now = os.clock()
    if Config.Hit.Sound and (now - (hf.LastSoundAt or 0)) >= 0.035 then
        hf.LastSoundAt = now
        State.HitFeedback.playSound(killed)
    end
    if Config.Hit.Effect then
        State.HitFeedback.spawnEffect(model, part, pos, killed)
    end
end
function State.HitFeedback.step()
    local hf = State.HitFeedback
    if not State.Alive then return end
    local now = os.clock()
    local fired = (now - (State.LastFireStamp or 0)) <= 0.85
    local recent = hf.Recent
    local recentPos = hf.RecentPos
    local hasFresh = (now - (hf.RecentAt or 0)) <= 1.0
    local seen = hf.Seen
    local alive = {}
    -- Iterate all players directly (not State.PlayerList): a killed target is
    -- removed from PlayerList the same frame its health reaches 0, but the hit
    -- feedback still has to fire for that killing shot.
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local model = plr.Character
            local hum = model and model:FindFirstChildOfClass("Humanoid")
            if model and hum then
                alive[model] = true
                local hp = tonumber(hum.Health) or 0
                local prev = seen[model]
                if prev == nil then
                    seen[model] = hp
                else
                    if hp < prev - 0.25 and prev > 0 then
                        local stamp = recent[model]
                        local ours = fired and ((stamp and (now - stamp) <= 1.2) or not hasFresh)
                        local part, pos = nil, recentPos[model]
                        if State.SilentPart and State.SilentPart.Parent then
                            local okOwn, own = pcall(function() return State.SilentPart:IsDescendantOf(model) end)
                            if okOwn and own then
                                part, pos = State.SilentPart, State.SilentPos
                                if fired then ours = true end
                            end
                        end
                        if not part then
                            local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
                            if head and head:IsA("BasePart") then
                                part = head
                                pos = head.Position
                            end
                        end
                        if ours and (part or pos) then
                            State.HitFeedback.trigger(model, part, pos, hp <= 0)
                        end
                    end
                    seen[model] = hp
                end
            end
        end
    end
    for m in pairs(seen) do
        if not alive[m] then seen[m] = nil end
    end
    for m, stamp in pairs(recent) do
        if now - stamp > 2.5 or not alive[m] then recent[m] = nil end
    end
    for m in pairs(recentPos) do
        if not alive[m] then recentPos[m] = nil end
    end
end
function State.HitFeedback.clear()
    local hf = State.HitFeedback
    for _, obj in ipairs(hf.Effects) do
        pcall(function() if obj and obj.Parent then obj:Destroy() end end)
    end
    table.clear(hf.Effects)
    if hf.Voices then
        for _, v in ipairs(hf.Voices) do
            pcall(function() if v and v.Parent then v:Destroy() end end)
        end
    end
    table.clear(hf.Voices)
    if hf.Sound then pcall(function() if hf.Sound.Parent then hf.Sound:Destroy() end end) end
    hf.Sound = nil
    hf.VoiceIndex = 0
    table.clear(hf.Seen)
    table.clear(hf.Recent)
    table.clear(hf.RecentPos)
    hf.RecentAt, hf.LastSoundAt = 0, 0
end


end)();
