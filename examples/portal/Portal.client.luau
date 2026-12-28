-- LocalScript ao lado de RDB_Pulse. Apenas no ensaio, com arco fixo.
local Pulse = require(script.Parent:WaitForChild("RDB_Pulse", 8))
local arch = workspace:WaitForChild("RDB_Arco", 10)
assert(arch and arch:IsA("MeshPart") and arch.Anchored, "Use um MeshPart ancorado em Workspace/RDB_Arco")
assert(not arch:FindFirstChild("RDB_Foco"), "RDB_Foco ocupado")
local scale = arch.Size.X / 12.8
assert(math.abs(arch.Size.Y / scale - 11.2) < .15 and math.abs(arch.Size.Z / scale - 4) < .15,
    "Confira os eixos locais e as proporções X/Y/Z do arco (12.8 / 11.2 / 4)")

local function id(key)
    local value = arch:GetAttribute(key)
    if value == nil or value == "" then return nil end
    assert(type(value) == "string" and string.match(value, "^[1-9]%d*$"), key .. " precisa do ID de Image como texto")
    return "rbxassetid://" .. value
end

local atlas, still = id("RDB_Atlas"), id("RDB_Disco")
assert(atlas or still, "Defina RDB_Disco ou RDB_Atlas no MeshPart antes do Play")
local panel = Instance.new("Part")
panel.Name = "RDB_Foco"
panel.Anchored = true
panel.CanCollide, panel.CanTouch, panel.CanQuery = false, false, false
panel.CastShadow = false
panel.Transparency = 1
panel.Size = Vector3.new(7.2*scale, 7.2*scale, .02)
panel.CFrame = arch.CFrame * CFrame.new(0, 0, .18*scale)

local gui = Instance.new("SurfaceGui")
gui.Name = "RDB_Sol"
gui.Face = Enum.NormalId.Back -- frente do arquivo voltada para +Z local
gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
gui.CanvasSize = Vector2.new(512, 512)
gui.AlwaysOnTop = false
gui.LightInfluence = 0
gui.Parent = panel
local image = Instance.new("ImageLabel")
image.Name = "Energia"
image.BackgroundTransparency = 1
image.Size = UDim2.fromScale(1, 1)
image.Image = atlas or still
if atlas then image.ImageRectSize = Vector2.new(256, 256) end
image.Parent = gui

local light = Instance.new("PointLight")
light.Color = Color3.fromRGB(255, 178, 82)
light.Range = math.clamp(8*scale, 1, 24)
light.Shadows = false
light.Brightness = .82
light.Parent = panel
panel.Parent = arch

local function loaded()
    local untilTime = os.clock() + 5
    repeat
        if not panel.Parent then return false end
        if image.IsLoaded then return true end
        task.wait(.12)
    until os.clock() >= untilTime
    return false
end
if not loaded() then
    if not panel.Parent then return end
    if not atlas or not still then
        warn("[RDB] Imagem sem confirmação em 5 s. Confira permissão, ID e rede.")
    else
        warn("[RDB] Atlas sem confirmação. Tentando o disco estático.")
        atlas = nil
        image.ImageRectSize = Vector2.zero
        image.Image = still
        if not loaded() then warn("[RDB] Disco sem confirmação de carga.") end
    end
end
if not panel.Parent then return end
print("[RDB] Cliente", if atlas then "atlas" else "disco", "IsLoaded", image.IsLoaded)
if not atlas then return end
local start, last = os.clock(), nil
while panel:IsDescendantOf(workspace) and image.Parent and light.Parent do
    local cam = workspace.CurrentCamera
    if cam and (cam.CFrame.Position - panel.CFrame.Position).Magnitude <= 80*scale then
        local freeze = arch:GetAttribute("RDB_Fase")
        local x, y, glow = Pulse.sample(os.clock() - start, if type(freeze) == "number" then freeze else nil)
        local offset = Vector2.new(x, y)
        if offset ~= last then
            image.ImageRectOffset = offset
            light.Brightness = glow
            last = offset
        end
        task.wait(1/30)
    else
        task.wait(.4)
    end
end
panel:Destroy()
