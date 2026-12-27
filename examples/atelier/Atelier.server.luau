-- Script em ServerScriptService. Apenas exposição local do Studio.
if not game:GetService("RunService"):IsStudio() then return end
local Figures = require(script.Parent:WaitForChild("Figures"))
if workspace:FindFirstChild("RDB_Atelier") then return end
local gallery = Instance.new("Folder")
gallery.Name = "RDB_Atelier"
local origin = CFrame.new(0,0,-12)
for i,name in ipairs(Figures.names) do
    local model = Instance.new("Model")
    model.Name = name
    for _,b in ipairs(Figures.make(i)) do
        local x,y,w,h,front,depth,color,group = table.unpack(b)
        local part = Instance.new("Part")
        part.Name = group
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.Material = Enum.Material.SmoothPlastic
        part.Color = Color3.fromHex(color)
        part.Size = Vector3.new(w,h,depth)/8
        part.CFrame = origin*CFrame.new((i-2)*7+(x+w/2)/8,(48-y-h/2)/8,(front-depth/2)/8)
        part.Parent = model
    end
    model.Parent = gallery
end
gallery.Parent = workspace
