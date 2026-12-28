-- Script ao lado de Combo. Treino isolado com NPCs marcados RDB_Target.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Tags = game:GetService("CollectionService")
local Combo = require(script.Parent:WaitForChild("Combo"))
assert(not RS:FindFirstChild("RDB_Practice"), "Já existe RDB_Practice")
local remote = Instance.new("RemoteEvent")
remote.Name = "RDB_Practice"
local states = {}
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
local function alive(model)
    if not model or not model:IsDescendantOf(workspace) then return end
    local root = model:FindFirstChild("HumanoidRootPart")
    local h = model:FindFirstChildOfClass("Humanoid")
    if root and root:IsA("BasePart") and h and h.Health>0 then return root,h end
    return nil, nil
end
local function nearest(character,root,attack)
    local ray = RaycastParams.new()
    ray.FilterType = Enum.RaycastFilterType.Exclude
    ray.FilterDescendantsInstances = {character}
    ray.RespectCanCollide = true
    local best,position
    local limit=attack.range
    for _,model in ipairs(Tags:GetTagged("RDB_Target")) do
        if not model:IsA("Model") or Players:GetPlayerFromCharacter(model) then continue end
        local b,h = alive(model)
        if not b then continue end
        local v = b.Position-root.Position
        if v.Magnitude>limit or v.Magnitude<.01 then continue end
        if root.CFrame.LookVector:Dot(v.Unit)<.4 then continue end
        local wall = workspace:Raycast(root.Position,v,ray)
        if wall and not wall.Instance:IsDescendantOf(model) then continue end
        limit,best,position = v.Magnitude,h,b.Position
    end
    return best,position
end
remote.OnServerEvent:Connect(function(p,action)
    local now = os.clock()
    local char = p.Character
    if not char then return end
    local state = states[p]
    if not state or state.char~=char then
        state = Combo.new()
        state.char = char
        states[p] = state
    end
    if now<(state.limit or 0) then return end
    state.limit = now+.05
    local root,h = alive(char)
    if not root or h.Sit or h.PlatformStand then return end
    local attack,reason = Combo.try(state,now,action)
    if not attack then
        if reason=="carga" then remote:FireClient(p,"Falta carga",state.charge) end
        return
    end
    local start = root.Position
    remote:FireClient(p,attack.step==5 and "Eclipse" or "M1 × "..attack.step,state.charge)
    task.delay(attack.wind,function()
        if states[p]~=state or p.Character~=char or alive(char)~=root then return end
        if h.Sit or h.PlatformStand or (root.Position-start).Magnitude>attack.range then return end
        local target,pos = nearest(char,root,attack)
        if not target then
            remote:FireClient(p,"Errou",state.charge)
            return
        end
        local old = target.Health
        target:TakeDamage(attack.damage)
        if target.Health>=old then
            remote:FireClient(p,"Protegido",state.charge)
            return
        end
        Combo.confirm(state,attack)
        remote:FireClient(p,"Acerto −"..math.ceil(old-target.Health),state.charge,pos)
    end)
end)
remote.Parent = RS
