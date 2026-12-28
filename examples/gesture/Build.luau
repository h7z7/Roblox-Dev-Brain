-- ModuleScript ao lado de Cast. Não modifica o rig nem toca a animação.
local Cast = require(script.Parent.Cast)

local function build(rig)
    local human = assert(rig:FindFirstChildOfClass("Humanoid"), "Falta Humanoid")
    local frames = Cast.frames(human.RigType.Name)
    local joints = rig:GetDescendants()
    local basis = {}
    for _, t in ipairs(frames[1].tracks) do
        local parent, part = rig:FindFirstChild(t.parent), rig:FindFirstChild(t.part)
        assert(parent and part and parent:IsA("BasePart") and part:IsA("BasePart"),
            "Peça ausente para " .. t.part)
        local function add(cf)
            assert(not basis[t.part], "Junta ambígua para " .. t.part)
            basis[t.part] = cf.Rotation
        end
        for _, joint in ipairs(joints) do
            if joint:IsA("Motor6D") and joint.Part0 == parent and joint.Part1 == part then
                add(joint.C0)
            elseif joint.ClassName == "AnimationConstraint" then
                local a, b = joint.Attachment0, joint.Attachment1
                if a and b and a.Parent == parent and b.Parent == part then add(a.CFrame) end
            end
        end
        assert(basis[t.part], "Confira a junta e a direção " .. t.parent .. " -> " .. t.part)
    end

    local clip = Instance.new("KeyframeSequence")
    clip.Name = "RDB_Gesto"
    clip.Loop = false
    clip.Priority = Enum.AnimationPriority.Action
    for _, frame in ipairs(frames) do
        local key = Instance.new("Keyframe")
        key.Name, key.Time = frame.name, frame.time
        local base = Instance.new("Pose")
        base.Name = "HumanoidRootPart"
        base.Parent = key
        local poses = {HumanoidRootPart=base}
        for _, t in ipairs(frame.tracks) do
            local pose = Instance.new("Pose")
            pose.Name = t.part
            local axes = basis[t.part]
            local delta = CFrame.Angles(math.rad(t.x), math.rad(t.y), math.rad(t.z))
            pose.CFrame = axes:Inverse() * delta * axes
            pose.Parent = assert(poses[t.parent], t.parent)
            poses[t.part] = pose
        end
        if frame.name == "Contato" then
            local marker = Instance.new("KeyframeMarker")
            marker.Name = "Contato"
            marker.Parent = key
        end
        key.Parent = clip
    end
    return clip
end

return build
