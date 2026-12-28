-- Leitura pontual. Ajuste apenas o caminho para o objeto que contém o efeito.
local root = workspace:FindFirstChild("RDB_Arco")
assert(root, "Defina root para o modelo ou a peça do efeito")
local run = game:GetService("RunService")
local mode = if not run:IsRunning() then "editor" elseif run:IsClient() then "cliente" else "servidor"
local lines = {"[RDB] " .. mode .. " | " .. root:GetFullName()}
local watched = {}
local function watch(obj)
    if #watched >= 48 then return end
    if obj:IsA("BasePart") or obj:IsA("Attachment") or obj:IsA("GuiObject")
        or obj:IsA("UIGradient") or obj:IsA("Light") or obj:IsA("Texture")
        or obj:IsA("ParticleEmitter") or obj:IsA("Beam") then
        table.insert(watched, {obj = obj, angle = 0, distance = 0, changed = false})
    end
end
watch(root)
for _, obj in ipairs(root:GetDescendants()) do watch(obj) end

local function sample(w)
    local obj = w.obj
    if not obj.Parent then
        w.removed = true
        return
    end
    local cf, rotation, variable, detail
    if obj:IsA("BasePart") then
        cf = obj.CFrame
        if obj:IsA("MeshPart") then
            detail = "TextureID " .. (if obj.TextureID == "" then "vazio" else "presente")
            if obj:FindFirstChildOfClass("SurfaceAppearance") then detail ..= " + SurfaceAppearance" end
        end
    elseif obj:IsA("Attachment") then
        cf = obj.WorldCFrame
    elseif obj:IsA("Light") then
        variable = obj.Brightness
        detail = "brilho"
    elseif obj:IsA("Texture") then
        variable = Vector2.new(obj.OffsetStudsU, obj.OffsetStudsV)
        detail = "deslocamento UV"
    elseif obj:IsA("ParticleEmitter") then
        detail = "RotSpeed configurado " .. tostring(obj.RotSpeed)
    elseif obj:IsA("Beam") then
        detail = "TextureSpeed configurado " .. tostring(obj.TextureSpeed)
    else
        rotation = obj.Rotation
        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            variable = obj.ImageRectOffset
            detail = "recorte"
        elseif obj:IsA("UIGradient") then
            variable = obj.Offset
            detail = "gradiente"
        end
    end
    if cf then
        w.base = w.base or cf
        local _, radians = w.base:ToObjectSpace(cf):ToAxisAngle()
        w.angle = math.max(w.angle, math.deg(math.abs(radians)))
        w.distance = math.max(w.distance, (cf.Position - w.base.Position).Magnitude)
    elseif rotation then
        w.start = w.start or rotation
        w.angle = math.max(w.angle, math.abs((rotation - w.start + 180) % 360 - 180))
    end
    if variable ~= nil then
        if w.first == nil then w.first = variable end
        w.changed = w.changed or variable ~= w.first
    end
    w.detail = detail
end

local begin = os.clock()
for i=1,9 do
    for _, w in ipairs(watched) do
        if not w.err then
            local ok, err = pcall(sample, w)
            if not ok then w.err = tostring(err) end
        end
    end
    if i<9 then task.wait(.113) end
end
table.insert(lines, string.format("9 amostras em %.2f s | desvio máximo desde o início", os.clock()-begin))
if #watched == 48 then table.insert(lines, "Limite de 48 atingido. Restrinja root.") end
if #watched == 0 then table.insert(lines, "Sem objeto observável. Confira root e o contexto.") end
for _, w in ipairs(watched) do
    local detail = w.detail or ""
    if w.first ~= nil then detail ..= (if w.changed then " variou" else " constante") end
    local result = w.err or (if w.removed then "removido" else
        string.format("%.2f graus | %.3f stud | %s", w.angle, w.distance, detail))
    table.insert(lines, w.obj:GetFullName() .. " | " .. result)
end
local report = table.concat(lines,"\n")
print(report)
return report
