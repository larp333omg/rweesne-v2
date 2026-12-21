-- ============================================================================
-- MODULE: features/14_skin.lua
-- Локальный скин персонажа Tung Tung Tung Sahur и процедурная анимация конечностей.
-- ============================================================================
(function()
-- ============================================================================
-- LOCAL CHARACTER SKIN  (Tung Tung Tung Sahur - integrated asset version)
-- The main Visuals > Character Skin toggle owns this feature.
-- ============================================================================
do
    State.Skin = { Model = nil, Character = nil, NextTry = 0 }

    local function skinIsEnabled()
        return State.Alive and Config.ESP ~= nil and Config.ESP.TungSkin == true
    end

local ASSET_ID = 137189209569355
-- Adjust these only if the downloaded model faces the wrong direction or
-- sits too high/low on your avatar.
local YAW_OFFSET_DEGREES = 0
local HEIGHT_OFFSET = 0
local HEIGHT_MULTIPLIER = 1.05

local SkinState = {
    Template = nil,
    Model = nil,
    Character = nil,
    Hidden = {},
    HideConnection = nil,
    Loading = false,
    BoxOffset = nil,
    BoxSize = nil,
    FloorRootOffset = nil,
    FloorRayParams = nil,
    MobilitySnapshot = nil,
    LimbAnimation = nil,
    AnimationWarned = false,
    Attack = {StartedAt = -10, LastTriggered = -10, Side = 1},
    AttackConnections = {},
    BoundTools = setmetatable({}, {__mode = "k"}),
}

local function safeDestroy(instance)
    if instance then
        pcall(function()
            instance:Destroy()
        end)
    end
end

local function loadAssetObjects()
    -- Preferred path for executor environments.
    local ok, objectsOrError = pcall(function()
        return game:GetObjects("rbxassetid://" .. tostring(ASSET_ID))
    end)

    if ok and type(objectsOrError) == "table" and #objectsOrError > 0 then
        return objectsOrError
    end

    -- Fallback: this may work only when the experience has permission to
    -- insert this asset. In a normal LocalScript it is commonly restricted.
    local insertOk, insertedOrError = pcall(function()
        local InsertService = game:GetService("InsertService")
        return InsertService:LoadAsset(ASSET_ID)
    end)

    if insertOk and insertedOrError then
        return { insertedOrError }
    end

    local firstError = tostring(objectsOrError)
    local secondError = tostring(insertedOrError)
    error("Could not load asset " .. ASSET_ID .. ". GetObjects: " .. firstError .. " | InsertService: " .. secondError)
end

local function isExecutable(instance)
    return instance:IsA("Script")
        or instance:IsA("LocalScript")
        or instance:IsA("ModuleScript")
        or instance:IsA("Tool")
        or instance:IsA("RemoteEvent")
        or instance:IsA("RemoteFunction")
        or instance:IsA("BindableEvent")
        or instance:IsA("BindableFunction")
        or instance:IsA("ProximityPrompt")
        or instance:IsA("ClickDetector")
end

local function collectBaseParts(model)
    local parts = {}
    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("BasePart") then
            table.insert(parts, descendant)
        end
    end
    return parts
end

local function findModelRoot(model, parts)
    local preferredNames = {
        "HumanoidRootPart",
        "RootPart",
        "Root",
        "LowerTorso",
        "Torso",
        "Body",
        "Main",
    }

    for _, wantedName in ipairs(preferredNames) do
        local candidate = model:FindFirstChild(wantedName, true)
        if candidate and candidate:IsA("BasePart") then
            return candidate
        end
    end

    if model.PrimaryPart and model.PrimaryPart:IsA("BasePart") then
        return model.PrimaryPart
    end

    if #parts == 0 then
        return nil
    end

    -- For models without a named root, use the part nearest the visual center.
    local ok, boxCFrame = pcall(function()
        local cf = model:GetBoundingBox()
        return cf
    end)
    local center = ok and boxCFrame.Position or parts[1].Position
    local bestPart = parts[1]
    local bestDistance = (bestPart.Position - center).Magnitude

    for index = 2, #parts do
        local part = parts[index]
        local distance = (part.Position - center).Magnitude
        if distance < bestDistance then
            bestDistance = distance
            bestPart = part
        end
    end

    return bestPart
end

-- Keep every articulated assembly visually stable without anchoring every
-- limb. Anchoring all MeshParts freezes Motor6D motion; removing the joints
-- and rotating whole MeshParts creates visible gaps in their textures.
local function configureVisualRig(model, preferredRoot)
    local parts = collectBaseParts(model)
    local parent = {}
    for _, part in ipairs(parts) do
        parent[part] = part
    end

    local function findSet(part)
        local root = parent[part]
        if not root then return nil end
        while parent[root] ~= root do
            parent[root] = parent[parent[root]]
            root = parent[root]
        end
        return root
    end

    local function unionParts(a, b)
        if not a or not b or not parent[a] or not parent[b] then return end
        local rootA, rootB = findSet(a), findSet(b)
        if rootA and rootB and rootA ~= rootB then
            parent[rootB] = rootA
        end
    end

    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("Motor6D") or descendant:IsA("Weld") or descendant:IsA("WeldConstraint") then
            unionParts(descendant.Part0, descendant.Part1)
        end
    end

    local components = {}
    for _, part in ipairs(parts) do
        local root = findSet(part)
        if root then
            components[root] = components[root] or {}
            table.insert(components[root], part)
        end
        pcall(function()
            part.Massless = true
            part.CanCollide = false
            part.CanTouch = false
            part.CanQuery = false
            part.LocalTransparencyModifier = 0
        end)
    end

    local anchoredCount = 0
    for _, component in pairs(components) do
        local anchorPart = nil
        for _, part in ipairs(component) do
            if part == preferredRoot then
                anchorPart = part
                break
            end
        end
        if not anchorPart then
            -- Choose the largest piece as the stable root of a detached
            -- decorative assembly (for example a separate bat or armor set).
            local bestVolume = -1
            for _, part in ipairs(component) do
                local size = part.Size
                local volume = size.X * size.Y * size.Z
                if volume > bestVolume then
                    bestVolume = volume
                    anchorPart = part
                end
            end
        end

        for _, part in ipairs(component) do
            pcall(function()
                part.Anchored = (part == anchorPart)
            end)
        end
        anchoredCount += 1
    end

    return #parts, anchoredCount
end

local function prepareTemplate()
    if SkinState.Template and SkinState.Template.Parent == nil then
        return SkinState.Template
    end

    local objects = loadAssetObjects()
    local wrapper = Instance.new("Model")
    wrapper.Name = "TungTungSahur_VisualTemplate"

    for _, object in ipairs(objects) do
        if object and object.Parent ~= wrapper then
            object.Parent = wrapper
        end
    end

    -- Never execute code shipped inside a public/free model. Also remove the
    -- NPC's own Humanoid/controllers: only the player's original Humanoid must
    -- control jumping, crouching, falling and step movement.
    for _, descendant in ipairs(wrapper:GetDescendants()) do
        local isNpcController = descendant:IsA("Humanoid")
            or descendant:IsA("Animator")
            or descendant:IsA("AnimationController")
        if isExecutable(descendant) or isNpcController then
            safeDestroy(descendant)
        elseif descendant:IsA("Motor6D") or descendant:IsA("Weld") or descendant:IsA("WeldConstraint") then
            -- Keep the asset's original rig. Motor6D joints are the correct
            -- pivots for elbows/knees/shoulders; Welds keep armor and details
            -- attached to the limb they belong to.
        elseif descendant:IsA("JointInstance") or descendant:IsA("Constraint") then
            -- Remove non-rig physics constraints from the NPC, but never
            -- destroy Motor6D/Weld links that define the visual character.
            safeDestroy(descendant)
        elseif descendant.Parent then
            pcall(function()
                descendant.Archivable = true
            end)
        end
    end

    pcall(function()
        wrapper.Archivable = true
    end)

    local parts = collectBaseParts(wrapper)
    if #parts == 0 then
        safeDestroy(wrapper)
        error("The asset loaded, but no BasePart/MeshPart geometry was found.")
    end

    local modelRoot = findModelRoot(wrapper, parts)
    if not modelRoot then
        safeDestroy(wrapper)
        error("Could not find a root part in the loaded model.")
    end

    wrapper.PrimaryPart = modelRoot

    -- This is a VISUAL skin, not a second physical rig. Anchor every part
    -- and move the whole model with PivotTo on the render step. That avoids
    -- welding a second NPC assembly to the player's HumanoidRootPart, so the
    -- real character keeps its normal jump and stair/step collision behaviour.
    for _, part in ipairs(parts) do
        part.Anchored = true
        part.Massless = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
    end

    SkinState.Template = wrapper
    return wrapper
end

local function disconnectHideConnection()
    local connection = SkinState.HideConnection
    SkinState.HideConnection = nil
    if connection then
        pcall(function() connection:Disconnect() end)
    end
end

local HIDE_RENDER_BIND_NAME = "TungSahurHideAvatar_" .. tostring(LocalPlayer.UserId)

local function restoreOriginalCharacter()
    disconnectHideConnection()
    pcall(function()
        RunService:UnbindFromRenderStep(HIDE_RENDER_BIND_NAME)
    end)

    for instance, saved in pairs(SkinState.Hidden) do
        if instance then
            pcall(function()
                if saved.kind == "BasePart" then
                    if instance.Parent then
                        instance.Transparency = saved.transparency
                        instance.LocalTransparencyModifier = saved.localTransparencyModifier
                    end
                elseif saved.kind == "Transparency" then
                    if instance.Parent then
                        instance.Transparency = saved.value
                    end
                elseif saved.kind == "Enabled" then
                    if instance.Parent then
                        instance.Enabled = saved.value
                    end
                elseif saved.kind == "HumanoidDisplay" then
                    if instance.Parent then
                        instance.DisplayDistanceType = saved.distanceType
                        instance.HealthDisplayType = saved.healthType
                    end
                end
            end)
        end
    end

    table.clear(SkinState.Hidden)
end

local function isSkinDescendant(instance)
    local skin = SkinState.Model
    return skin ~= nil and (instance == skin or instance:IsDescendantOf(skin))
end

local function hideOriginalDescendant(instance)
    if not instance or isSkinDescendant(instance) then
        return
    end

    if instance:IsA("BasePart") then
        if SkinState.Hidden[instance] == nil then
            SkinState.Hidden[instance] = {
                kind = "BasePart",
                transparency = instance.Transparency,
                localTransparencyModifier = instance.LocalTransparencyModifier,
            }
        end
        -- Use BOTH properties. LocalTransparencyModifier alone can be reset
        -- by some avatar/game scripts, while Transparency=1 guarantees the
        -- original body, mesh parts and accessory handles are not rendered.
        instance.Transparency = 1
        instance.LocalTransparencyModifier = 1

    elseif instance:IsA("Decal") or instance:IsA("Texture") then
        if SkinState.Hidden[instance] == nil then
            SkinState.Hidden[instance] = {
                kind = "Transparency",
                value = instance.Transparency,
            }
        end
        instance.Transparency = 1

    elseif instance:IsA("ParticleEmitter")
        or instance:IsA("Trail")
        or instance:IsA("Beam")
        or instance:IsA("Fire")
        or instance:IsA("Smoke")
        or instance:IsA("Sparkles")
        or instance:IsA("BillboardGui")
        or instance:IsA("SurfaceGui")
        or instance:IsA("Highlight") then
        if SkinState.Hidden[instance] == nil then
            SkinState.Hidden[instance] = {
                kind = "Enabled",
                value = instance.Enabled,
            }
        end
        instance.Enabled = false

    elseif instance:IsA("Humanoid") then
        if SkinState.Hidden[instance] == nil then
            SkinState.Hidden[instance] = {
                kind = "HumanoidDisplay",
                distanceType = instance.DisplayDistanceType,
                healthType = instance.HealthDisplayType,
            }
        end
        instance.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        instance.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
    end
end

local function hideOriginalCharacter(character)
    restoreOriginalCharacter()

    -- Hide the full original avatar immediately: body parts, face, accessories,
    -- layered clothing handles and the default name/health display.
    for _, descendant in ipairs(character:GetDescendants()) do
        hideOriginalDescendant(descendant)
    end

    -- Also catch accessories/clothing added after spawn.
    SkinState.HideConnection = character.DescendantAdded:Connect(function(descendant)
        if not isSkinDescendant(descendant) then
            hideOriginalDescendant(descendant)
        end
    end)

    -- Some experiences re-apply character transparency every frame. Re-enforce
    -- invisibility from the saved list so the normal avatar cannot flash back in.
    pcall(function()
        RunService:UnbindFromRenderStep(HIDE_RENDER_BIND_NAME)
        RunService:BindToRenderStep(HIDE_RENDER_BIND_NAME, Enum.RenderPriority.Last.Value - 2, function()
            if not skinIsEnabled() or SkinState.Character ~= character then
                return
            end
            for instance, saved in pairs(SkinState.Hidden) do
                if instance and instance.Parent then
                    pcall(function()
                        if saved.kind == "BasePart" then
                            instance.Transparency = 1
                            instance.LocalTransparencyModifier = 1
                        elseif saved.kind == "Transparency" then
                            instance.Transparency = 1
                        elseif saved.kind == "Enabled" then
                            instance.Enabled = false
                        elseif saved.kind == "HumanoidDisplay" then
                            instance.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                            instance.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
                        end
                    end)
                end
            end
        end)
    end)
end

local FOLLOW_BIND_NAME = "TungSahurSkinFollow_" .. tostring(LocalPlayer.UserId)

local function stopFollowing()
    pcall(function()
        RunService:UnbindFromRenderStep(FOLLOW_BIND_NAME)
    end)
    SkinState.BoxOffset = nil
    SkinState.BoxSize = nil
    SkinState.FloorRootOffset = nil
    SkinState.FloorRayParams = nil
    SkinState.LimbAnimation = nil
end

local function isCharacterAirborne(root, humanoid)
    -- Do not rely on Humanoid state or FloorMaterial alone: some games keep
    -- reporting Running/Ground for a few frames while the character is already
    -- descending. In v5 that let the long floor ray snap the visual model down.
    -- Keep following the real root until vertical speed settles at landing.
    local state = humanoid:GetState()
    if state == Enum.HumanoidStateType.Jumping
        or state == Enum.HumanoidStateType.Freefall
        or state == Enum.HumanoidStateType.FallingDown then
        return true
    end

    if humanoid.FloorMaterial == Enum.Material.Air then
        return true
    end

    local velocityY = root.AssemblyLinearVelocity.Y
    -- Positive = rising, negative = falling. The lower threshold is deliberate:
    -- it catches descent even if the experience prematurely reports Ground.
    -- At touchdown vertical velocity settles near zero and floor alignment resumes.
    if velocityY > 2.5 or velocityY < -2.5 then
        return true
    end

    return false
end

local function getDefaultFloorRootOffset(root, humanoid)
    -- HumanoidRootPart normally stays a nearly constant distance above the
    -- support surface. Use that stable relationship instead of snapping the
    -- visual mesh to whatever distant floor happens to be below a ledge.
    local offset = humanoid.HipHeight + (root.Size.Y * 0.5)
    if humanoid.RigType == Enum.HumanoidRigType.R6 then
        offset = math.max(offset, 3)
    end
    return math.max(offset, 2.2)
end

local function getEstimatedFloorY(root, humanoid)
    local airborne = isCharacterAirborne(root, humanoid)
    local floorOffset = SkinState.FloorRootOffset or getDefaultFloorRootOffset(root, humanoid)
    SkinState.FloorRootOffset = floorOffset

    -- Critical edge fix: never cast a long ray to a lower floor. When the
    -- player walks off a ledge, a long ray can hit the ground far underneath
    -- and move the visual skin down in one frame. Probe only the small support
    -- zone directly below the root, and reject hits that imply a sudden change
    -- in the root-to-floor distance.
    local params = SkinState.FloorRayParams
    if not airborne and params then
        local origin = root.Position + Vector3.new(0, 0.25, 0)
        local probeLength = math.clamp(floorOffset + 0.65, 3.2, 5.25)
        local result = workspace:Raycast(origin, Vector3.new(0, -probeLength, 0), params)

        if result and result.Normal.Y > 0.55 then
            local candidateOffset = root.Position.Y - result.Position.Y
            local difference = candidateOffset - floorOffset

            -- Small changes are blended gradually (e.g. uneven ground). A
            -- lower platform beyond this tolerance is ignored, so it cannot
            -- pull the model down while the character is still at the ledge.
            if math.abs(difference) <= 0.45 then
                SkinState.FloorRootOffset = floorOffset + difference * 0.12
                floorOffset = SkinState.FloorRootOffset
            end
        end
    end

    -- On stairs, edges, jumps and falls, the model keeps the same calibrated
    -- offset from the real root. Its Y position therefore follows the player's
    -- full vertical motion continuously, without floor snapping.
    return root.Position.Y - floorOffset
end

-- ============================================================================
-- RIG-SAFE PROCEDURAL LIMB ANIMATION
-- ============================================================================
-- Animate the asset's actual joints (Motor6D) or skinned Bones. Never move a
-- whole textured MeshPart by its CFrame: doing so separates adjoining surfaces
-- and creates holes/seams. If the uploaded asset is a single unrigged mesh,
-- independent leg bending is not possible without adding a real rig in Studio.
local function compactName(value)
    return string.lower(tostring(value or "")):gsub("[^%w]", "")
end

local function includesName(value, terms)
    local compact = compactName(value)
    for _, term in ipairs(terms) do
        if string.find(compact, term, 1, true) then
            return true
        end
    end
    return false
end

local function classifyRigLimb(nameText, fallbackSide)
    local compact = compactName(nameText)
    local side = nil
    if string.find(compact, "left", 1, true) then
        side = -1
    elseif string.find(compact, "right", 1, true) then
        side = 1
    else
        side = fallbackSide
    end
    if not side then
        return nil, nil
    end

    local kind = nil
    -- Distal limb joints must be classified before generic arm/leg matches.
    if includesName(compact, {"knee", "lowerleg", "calf", "shin"}) then
        kind = "Knee"
    elseif includesName(compact, {"ankle", "foot", "toe"}) then
        kind = "Ankle"
    elseif includesName(compact, {"hip", "upperleg", "upleg", "thigh"}) then
        kind = "Hip"
    elseif includesName(compact, {"leg"}) then
        -- A generic LeftLeg/RightLeg joint is treated as the leg root (hip),
        -- never as a knee. Only explicit Knee/LowerLeg/Calf joints bend the knee.
        -- This avoids folding the entire leg at an incorrectly inferred pivot.
        kind = "Hip"
    elseif includesName(compact, {"elbow", "forearm", "lowerarm"}) then
        kind = "Elbow"
    elseif includesName(compact, {"wrist", "hand"}) then
        kind = "Wrist"
    elseif includesName(compact, {"shoulder", "upperarm", "arm"}) then
        kind = "Shoulder"
    end

    return kind, side
end

local function classifyMotor(motor, boxCFrame)
    local part0 = motor.Part0
    local part1 = motor.Part1
    local text = tostring(motor.Name or "") .. " "
        .. tostring(part1 and part1.Name or "")
    local fallbackSide = nil

    if part1 then
        local localPosition = boxCFrame:PointToObjectSpace(part1.Position)
        if math.abs(localPosition.X) > 0.02 then
            fallbackSide = localPosition.X < 0 and -1 or 1
        end
    end

    local kind, side = classifyRigLimb(text, fallbackSide)
    if not kind then
        -- Some creator rigs use a generic Motor6D name while storing the
        -- useful limb name on Part0 instead of Part1.
        kind, side = classifyRigLimb(tostring(motor.Name or "") .. " " .. tostring(part0 and part0.Name or ""), fallbackSide)
    end
    return kind, side
end

local function classifyBone(bone, boxCFrame)
    local names = {}
    local current = bone
    while current do
        table.insert(names, 1, tostring(current.Name or ""))
        current = current.Parent
        if current and current:IsA("Model") then break end
    end

    local localPosition = boxCFrame:PointToObjectSpace(bone.WorldPosition)
    local positionSide = math.abs(localPosition.X) > 0.02 and (localPosition.X < 0 and -1 or 1) or nil
    local ancestorText = table.concat(names, " ")
    local ownName = tostring(bone.Name or "")
    local ancestorCompact = compactName(ancestorText)
    local ancestorSide = nil
    if string.find(ancestorCompact, "left", 1, true) then
        ancestorSide = -1
    elseif string.find(ancestorCompact, "right", 1, true) then
        ancestorSide = 1
    end

    -- Prefer the bone's own name for the joint type. Using the full parent path
    -- alone can misread a lower-leg bone as another hip because its parent is
    -- named LeftUpLeg/RightUpLeg.
    local kind, side = classifyRigLimb(ownName, ancestorSide or positionSide)
    if kind then
        return kind, side
    end
    return classifyRigLimb(ancestorText, positionSide)
end

local function prepareLimbAnimation(model)
    local boxCFrame = model:GetBoundingBox()
    local motors = {}
    local bones = {}
    local counts = {Hip = 0, Knee = 0, Ankle = 0, Shoulder = 0, Elbow = 0, Wrist = 0}

    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("Motor6D") then
            local kind, side = classifyMotor(descendant, boxCFrame)
            if kind and side then
                counts[kind] = (counts[kind] or 0) + 1
                table.insert(motors, {
                    Instance = descendant,
                    Kind = kind,
                    Side = side,
                    Key = "Motor" .. tostring(#motors + 1),
                    BaseTransform = descendant.Transform,
                })
            end
        elseif descendant:IsA("Bone") then
            local kind, side = classifyBone(descendant, boxCFrame)
            if kind and side then
                counts[kind] = (counts[kind] or 0) + 1
                table.insert(bones, {
                    Instance = descendant,
                    Kind = kind,
                    Side = side,
                    Key = "Bone" .. tostring(#bones + 1),
                    BaseTransform = descendant.Transform,
                })
            end
        end
    end

    SkinState.LimbAnimation = {
        Motors = motors,
        Bones = bones,
        Angles = {},
        StartedAt = os.clock(),
    }

    if #motors == 0 and #bones == 0 then
        if not SkinState.AnimationWarned then
            SkinState.AnimationWarned = true
            warn("[TungSahurSkin] No named Motor6D joints or skinned Bones were found. Texture-safe limb bending requires an actual rig; the mesh will stay intact rather than being split apart.")
        end
    else
        print(string.format(
            "[TungSahurSkin] Rig-safe animation ready: %d Motor6D, %d Bones | hips %d, knees %d, ankles %d, shoulders %d, elbows %d, wrists %d.",
            #motors, #bones, counts.Hip, counts.Knee, counts.Ankle,
            counts.Shoulder, counts.Elbow, counts.Wrist
        ))
        if counts.Knee == 0 then
            warn("[TungSahurSkin] No separate knee joints/Bones were found. The asset can swing its legs from the hips, but true knee bending requires lower-leg joints in the model rig.")
        end
    end
end

local function getLegJointSwing(kind, side, phase, moveAmount, airborne, velocityY)
    local sidePhase = side < 0 and 0 or math.pi
    local stride = math.sin(phase + sidePhase)
    local amplitude = math.clamp(moveAmount, 0, 1)

    -- Keep gait subtle. The knees flex only slightly during the forward swing;
    -- large angles were causing the legs to look detached or mechanically folded.
    if airborne then
        if kind == "Hip" then
            return math.rad(5) * (side < 0 and 1 or -1)
        elseif kind == "Knee" then
            return math.rad(7)
        elseif kind == "Ankle" then
            return math.rad(-2)
        end
        return 0
    end

    if amplitude > 0.04 then
        if kind == "Hip" then
            return stride * math.rad(16) * amplitude
        elseif kind == "Knee" then
            return math.max(0, stride) * math.rad(10) * amplitude
        elseif kind == "Ankle" then
            return -stride * math.rad(4) * amplitude
        end
    end

    return 0
end

local function triggerAttack(side)
    if not skinIsEnabled() or not SkinState.Model or not SkinState.Model.Parent then
        return
    end

    local now = os.clock()
    -- Tool.Activated and MouseButton1 can fire for the same swing. Debounce them
    -- together, but still allow a new swing at a natural attack cadence.
    if now - (SkinState.Attack.LastTriggered or -10) < 0.14 then
        return
    end

    SkinState.Attack.LastTriggered = now
    SkinState.Attack.StartedAt = now
    SkinState.Attack.Side = (side == -1) and -1 or 1
end

local function getAttackEnvelope(elapsed)
    if elapsed < 0 or elapsed >= 0.42 then
        return 0
    elseif elapsed < 0.07 then
        return (elapsed / 0.07) * 0.28
    elseif elapsed < 0.14 then
        local alpha = (elapsed - 0.07) / 0.07
        return 0.28 + alpha * 0.72
    end

    local alpha = math.clamp((elapsed - 0.14) / 0.28, 0, 1)
    -- Smooth recovery, with no abrupt snap back to the idle pose.
    local smooth = alpha * alpha * (3 - 2 * alpha)
    return 1 - smooth
end

local function getAttackJointSwing(kind, side, attackSide, attackWeight)
    if side ~= attackSide or attackWeight <= 0 then
        return 0
    end

    if kind == "Shoulder" then
        return math.rad(-52) * attackWeight
    elseif kind == "Elbow" then
        return math.rad(34) * attackWeight
    elseif kind == "Wrist" then
        return math.rad(-7) * attackWeight
    end
    return 0
end

local function applyLimbAnimation(skin, skinPivot, root, humanoid, deltaTime)
    local animation = SkinState.LimbAnimation
    if not animation then return end

    local elapsed = os.clock() - animation.StartedAt
    local velocity = root.AssemblyLinearVelocity
    local horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
    local referenceSpeed = math.max(tonumber(humanoid.WalkSpeed) or 16, 8)
    local moveAmount = math.clamp(horizontalSpeed / referenceSpeed, 0, 1)
    if humanoid.MoveDirection.Magnitude > 0.05 then
        moveAmount = math.max(moveAmount, 0.22)
    end

    local airborne = isCharacterAirborne(root, humanoid)
    local frequency = 5.2 + math.clamp(horizontalSpeed, 0, 18) * 0.16
    local phase = elapsed * frequency
    local blend = 1 - math.exp(-math.clamp(deltaTime or (1 / 60), 1 / 240, 0.1) * 18)
    local attackElapsed = os.clock() - (SkinState.Attack.StartedAt or -10)
    local attackWeight = getAttackEnvelope(attackElapsed)
    local attackSide = SkinState.Attack.Side or 1

    local function targetFor(kind, side)
        if kind == "Hip" or kind == "Knee" or kind == "Ankle" then
            return getLegJointSwing(kind, side, phase, moveAmount, airborne, velocity.Y)
        elseif kind == "Shoulder" or kind == "Elbow" or kind == "Wrist" then
            -- Arms are deliberately still during idle, walking, jumping and falling.
            -- They move only while an attack input/animation is detected.
            return getAttackJointSwing(kind, side, attackSide, attackWeight)
        end
        return 0
    end

    for _, jointData in ipairs(animation.Motors) do
        local joint = jointData.Instance
        if joint and joint.Parent then
            local targetAngle = targetFor(jointData.Kind, jointData.Side)
            local previousAngle = animation.Angles[jointData.Key] or 0
            local angle = previousAngle + (targetAngle - previousAngle) * blend
            animation.Angles[jointData.Key] = angle
            pcall(function()
                joint.Transform = jointData.BaseTransform * CFrame.Angles(angle, 0, 0)
            end)
        end
    end

    for _, boneData in ipairs(animation.Bones) do
        local bone = boneData.Instance
        if bone and bone.Parent then
            local targetAngle = targetFor(boneData.Kind, boneData.Side)
            local previousAngle = animation.Angles[boneData.Key] or 0
            local angle = previousAngle + (targetAngle - previousAngle) * blend
            animation.Angles[boneData.Key] = angle
            pcall(function()
                bone.Transform = boneData.BaseTransform * CFrame.Angles(angle, 0, 0)
            end)
        end
    end
end

local function disconnectAttackWatch()
    for _, connection in ipairs(SkinState.AttackConnections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(SkinState.AttackConnections)
    SkinState.BoundTools = setmetatable({}, {__mode = "k"})
end

local function watchAttackInputs(character)
    disconnectAttackWatch()

    local function addConnection(signal, callback)
        local ok, connection = pcall(function()
            return signal:Connect(callback)
        end)
        if ok and connection then
            table.insert(SkinState.AttackConnections, connection)
        end
    end

    local function bindTool(tool)
        if not tool or not tool:IsA("Tool") or SkinState.BoundTools[tool] then
            return
        end
        SkinState.BoundTools[tool] = true
        local lowerName = string.lower(tool.Name or "")
        local attackSide = string.find(lowerName, "left", 1, true) and -1 or 1
        addConnection(tool.Activated, function()
            triggerAttack(attackSide)
        end)
    end

    if character then
        for _, child in ipairs(character:GetChildren()) do
            bindTool(child)
        end
        addConnection(character.ChildAdded, bindTool)
    end

    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, child in ipairs(backpack:GetChildren()) do
            bindTool(child)
        end
        addConnection(backpack.ChildAdded, bindTool)
    end

    -- Some games play a named attack animation without a Tool. Watch the real
    -- avatar's Animator as a secondary signal, while ignoring locomotion tracks.
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if animator then
        addConnection(animator.AnimationPlayed, function(track)
            local trackName = string.lower(tostring(track and track.Name or ""))
            local animationName = ""
            pcall(function()
                animationName = string.lower(tostring(track.Animation and track.Animation.Name or ""))
            end)
            local combined = trackName .. " " .. animationName
            if string.find(combined, "attack", 1, true)
                or string.find(combined, "punch", 1, true)
                or string.find(combined, "swing", 1, true)
                or string.find(combined, "melee", 1, true)
                or string.find(combined, "hit", 1, true) then
                triggerAttack(1)
            end
        end)
    end
    -- The main menu owns the skin toggle. Mouse1 remains an attack signal so
    -- the replacement arms animate when the player attacks.
    addConnection(UserInputService.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            triggerAttack(1)
        end
    end)
end

local function updateSkinPosition(deltaTime)
    local skin = SkinState.Model
    local character = SkinState.Character
    local boxOffset = SkinState.BoxOffset
    local boxSize = SkinState.BoxSize
    if not skinIsEnabled() or not skin or not skin.Parent or not character or not boxOffset or not boxSize then
        return
    end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not root:IsA("BasePart") or not humanoid then
        return
    end

    local floorY = getEstimatedFloorY(root, humanoid)
    -- Align the visual model's bounding-box bottom with the detected floor.
    -- The +0.06 prevents the toes from z-fighting or clipping into the ground.
    local boxCenter = Vector3.new(
        root.Position.X,
        floorY + (boxSize.Y * 0.5) + HEIGHT_OFFSET + 0.06,
        root.Position.Z
    )
    local targetBox = CFrame.new(boxCenter)
        * root.CFrame.Rotation
        * CFrame.Angles(0, math.rad(YAW_OFFSET_DEGREES), 0)

    local targetPivot = targetBox * boxOffset:Inverse()
    local moved = pcall(function()
        skin:PivotTo(targetPivot)
    end)
    if moved then
        applyLimbAnimation(skin, skin:GetPivot(), root, humanoid, deltaTime)
    end
end

local function startFollowing()
    pcall(function()
        RunService:UnbindFromRenderStep(FOLLOW_BIND_NAME)
    end)

    local character = SkinState.Character
    local skin = SkinState.Model
    if not character or not skin then
        return
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { character, skin }
    params.IgnoreWater = true
    params.RespectCanCollide = true
    SkinState.FloorRayParams = params

    -- Cache the model's bounding-box transform relative to its pivot. It stays
    -- constant, so every frame we can align the feet precisely without physics.
    local pivot = skin:GetPivot()
    local boxCFrame, boxSize = skin:GetBoundingBox()
    SkinState.BoxOffset = pivot:ToObjectSpace(boxCFrame)
    SkinState.BoxSize = boxSize
    prepareLimbAnimation(skin)

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if root and humanoid then
        -- Prime a stable HRP-to-floor offset. The probe is deliberately short:
        -- it must not discover a lower floor through a ledge or platform edge.
        SkinState.FloorRootOffset = getDefaultFloorRootOffset(root, humanoid)
        if not isCharacterAirborne(root, humanoid) then
            local origin = root.Position + Vector3.new(0, 0.25, 0)
            local probeLength = math.clamp(SkinState.FloorRootOffset + 0.65, 3.2, 5.25)
            local result = workspace:Raycast(origin, Vector3.new(0, -probeLength, 0), params)
            if result and result.Normal.Y > 0.55 then
                local candidateOffset = root.Position.Y - result.Position.Y
                if math.abs(candidateOffset - SkinState.FloorRootOffset) <= 0.45 then
                    SkinState.FloorRootOffset = candidateOffset
                end
            end
        end
    end

    updateSkinPosition()
    RunService:BindToRenderStep(FOLLOW_BIND_NAME, Enum.RenderPriority.Last.Value, updateSkinPosition)
end

-- Remove visual models left behind by the earlier weld-based versions.
-- Those old models contained an NPC rig attached to the player's physics root.
local LEGACY_SKIN_NAMES = {
    TungTungSahur_LocalSkin = true,
    RWEESNE_TungSahurSkin = true,
}

local function clearLegacySkin(character)
    if not character then
        return
    end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Model") and LEGACY_SKIN_NAMES[child.Name] then
            safeDestroy(child)
        end
    end
end

local MOBILITY_STATES = {
    Enum.HumanoidStateType.Jumping,
    Enum.HumanoidStateType.Climbing,
}

local function restoreCharacterMobility()
    local snapshot = SkinState.MobilitySnapshot
    SkinState.MobilitySnapshot = nil
    if not snapshot then
        return
    end

    local humanoid = snapshot.Humanoid
    if not humanoid or not humanoid.Parent then
        return
    end

    pcall(function()
        humanoid.UseJumpPower = snapshot.UseJumpPower
        humanoid.JumpPower = snapshot.JumpPower
        humanoid.JumpHeight = snapshot.JumpHeight
        humanoid.MaxSlopeAngle = snapshot.MaxSlopeAngle
        for state, wasEnabled in pairs(snapshot.States) do
            humanoid:SetStateEnabled(state, wasEnabled)
        end
    end)
end

local function ensureCharacterMobility(humanoid)
    if not humanoid or not humanoid.Parent then
        return
    end
    if SkinState.MobilitySnapshot and SkinState.MobilitySnapshot.Humanoid == humanoid then
        return
    end

    restoreCharacterMobility()

    local stateValues = {}
    for _, state in ipairs(MOBILITY_STATES) do
        local ok, value = pcall(function()
            return humanoid:GetStateEnabled(state)
        end)
        if ok then
            stateValues[state] = value
        end
    end

    SkinState.MobilitySnapshot = {
        Humanoid = humanoid,
        UseJumpPower = humanoid.UseJumpPower,
        JumpPower = humanoid.JumpPower,
        JumpHeight = humanoid.JumpHeight,
        MaxSlopeAngle = humanoid.MaxSlopeAngle,
        States = stateValues,
    }

    -- Do not change walk speed or crouch settings. Only restore jump/climb
    -- states if the previous NPC attachment left them disabled, and avoid a
    -- zero jump setting while this visual-only skin is active.
    pcall(function()
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, true)
        if humanoid.UseJumpPower then
            if humanoid.JumpPower <= 0 then
                humanoid.JumpPower = 50
            end
        elseif humanoid.JumpHeight <= 0 then
            humanoid.JumpHeight = 7.2
        end
        if humanoid.MaxSlopeAngle < 45 then
            humanoid.MaxSlopeAngle = 45
        end
    end)
end

local function detachSkin()
    stopFollowing()
    disconnectAttackWatch()
    SkinState.Attack.StartedAt = -10

    local oldModel = SkinState.Model
    SkinState.Model = nil
    SkinState.Character = nil
    State.Skin.Model = nil
    State.Skin.Character = nil

    safeDestroy(oldModel)
    restoreOriginalCharacter()
    restoreCharacterMobility()
end

local function attachSkin(character)
    if not skinIsEnabled() then
        return false
    end

    if not character or not character.Parent then
        return false
    end

    detachSkin()
    clearLegacySkin(character)

    local playerRoot = character:FindFirstChild("HumanoidRootPart")
        or character:WaitForChild("HumanoidRootPart", 10)
    local playerHumanoid = character:FindFirstChildOfClass("Humanoid")

    if not playerRoot or not playerRoot:IsA("BasePart") then
        warn("[TungSahurSkin] Character HumanoidRootPart was not found.")
        return false
    end
    if not playerHumanoid or playerHumanoid.Health <= 0 then
        warn("[TungSahurSkin] Character is not alive yet.")
        return false
    end
    if not skinIsEnabled() then
        return false
    end

    local ok, templateOrError = pcall(prepareTemplate)
    if not ok then
        warn("[TungSahurSkin] " .. tostring(templateOrError))
        return false
    end
    if not skinIsEnabled() then
        return false
    end

    local skin = templateOrError:Clone()
    skin.Name = "TungTungSahur_LocalSkin"

    local skinParts = collectBaseParts(skin)
    local skinRoot = findModelRoot(skin, skinParts)
    if not skinRoot then
        safeDestroy(skin)
        warn("[TungSahurSkin] Cloned model has no root part.")
        return false
    end
    skin.PrimaryPart = skinRoot

    -- Preserve the original Motor6D/Weld structure. Anchor one root per
    -- connected assembly only; all connected limbs remain free to articulate.
    -- This prevents both frozen knees and texture gaps caused by whole-part CFrame moves.
    local rigOk, rigParts, rigAnchors = pcall(configureVisualRig, skin, skinRoot)
    if not rigOk then
        for _, part in ipairs(skinParts) do
            pcall(function()
                part.LocalTransparencyModifier = 0
                part.Anchored = true
                part.Massless = true
                part.CanCollide = false
                part.CanTouch = false
                part.CanQuery = false
            end)
        end
        warn("[TungSahurSkin] Rig setup failed; using safe static visual mode: " .. tostring(rigParts))
    end

    -- Parent to Workspace, not inside the character. It is still client-local,
    -- but a second Humanoid or anchored NPC body can no longer confuse controls.
    skin.Parent = workspace

    -- Match the source model height to the avatar while preserving its shape.
    local sizeOk, modelSize = pcall(function()
        local _, size = skin:GetBoundingBox()
        return size
    end)
    if sizeOk and modelSize.Y > 0.05 then
        local characterHeight = character:GetExtentsSize().Y
        local targetHeight = math.max(characterHeight * HEIGHT_MULTIPLIER, 4)
        local factor = math.clamp(targetHeight / modelSize.Y, 0.2, 4)
        pcall(function()
            skin:ScaleTo(skin:GetScale() * factor)
        end)
    end

    -- A temporary pivot placement is enough here. startFollowing() will align
    -- the model's bounding-box bottom to the actual floor before it is shown.
    local alignOk, alignError = pcall(function()
        skin:PivotTo(CFrame.new(playerRoot.Position) * playerRoot.CFrame.Rotation)
    end)

    if not alignOk then
        safeDestroy(skin)
        warn("[TungSahurSkin] Could not position the model: " .. tostring(alignError))
        return false
    end

    SkinState.Model = skin
    SkinState.Character = character
    State.Skin.Model = skin
    State.Skin.Character = character

    -- Preserve the game's normal movement controller. These safeguards only
    -- re-enable Jumping/Climbing if disabled and repair a zero jump setting.
    ensureCharacterMobility(playerHumanoid)
    hideOriginalCharacter(character)
    startFollowing()
    watchAttackInputs(character)

    print("[TungSahurSkin] Skin enabled. Arms are still while moving and animate on Mouse1/Tool.Activated or named attack tracks. Knees use a subtle bend only on explicit knee joints. Toggle it from Visuals > Character Skin.")
    return true
end


    -- Main-client API: called from the existing Heartbeat loop and Unload().
    function State.Skin.clear()
        detachSkin()
        SkinState.Loading = false
        if SkinState.Template then
            safeDestroy(SkinState.Template)
            SkinState.Template = nil
        end
        State.Skin.Model = nil
        State.Skin.Character = nil
    end

    function State.Skin.update()
        if not State.Alive or not (Config.ESP and Config.ESP.TungSkin == true) then
            if SkinState.Model or SkinState.Character or next(SkinState.Hidden) ~= nil or SkinState.MobilitySnapshot then
                detachSkin()
            end
            return
        end

        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not character or not character.Parent or not humanoid or humanoid.Health <= 0 then
            if SkinState.Model or SkinState.Character then
                detachSkin()
            end
            return
        end

        if SkinState.Character ~= character or not SkinState.Model or not SkinState.Model.Parent then
            if SkinState.Loading then return end
            local now = os.clock()
            if now < (State.Skin.NextTry or 0) then return end

            State.Skin.NextTry = now + 1.25
            SkinState.Loading = true
            detachSkin()
            task.spawn(function()
                local ok, result = pcall(attachSkin, character)
                SkinState.Loading = false
                if not ok then
                    warn("[TungSahurSkin] " .. tostring(result))
                    detachSkin()
                elseif result ~= true then
                    detachSkin()
                end
            end)
        end
    end
end


end)();
