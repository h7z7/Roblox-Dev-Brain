-- LocalScript isolado de treino. Não depende da demo Runes.
local player = game:GetService("Players").LocalPlayer
local input = game:GetService("UserInputService")
local gui = game:GetService("GuiService")
local remote = game:GetService("ReplicatedStorage"):WaitForChild("RDB_Practice",10)
assert(remote,"Confira Practice e Combo no servidor")
local screen = Instance.new("ScreenGui")
screen.Name = "RDB_Practice"
screen.ResetOnSpawn = false
screen.Parent = player:WaitForChild("PlayerGui")
local function field(class,x,y,w,text)
    local obj = Instance.new(class)
    obj.AnchorPoint = Vector2.new(.5,0)
    obj.Position = UDim2.new(.5,x,0,y)
    obj.Size = UDim2.fromOffset(w,46)
    obj.BackgroundColor3 = Color3.fromHex("211E39")
    obj.TextColor3 = Color3.fromHex("FFE0A0")
    obj.TextSize = 17
    obj.Font = Enum.Font.GothamBold
    obj.Text = text
    obj.BorderSizePixel = 0
    obj.Parent = screen
    return obj
end
local status = field("TextLabel",0,6,278,"Treino  •  0%")
for i,key in ipairs({"M1","Eclipse"}) do
    local b = field("TextButton",i==1 and -71 or 71,56,136,i==1 and "M1 / R2" or "Eclipse G / △")
    b.Selectable = false
    b.Activated:Connect(function() remote:FireServer(key) end)
end
input.InputBegan:Connect(function(o,used)
    if used or input:GetFocusedTextBox() or gui.MenuIsOpen or gui.SelectedObject then return end
    if o.UserInputType==Enum.UserInputType.MouseButton1 or o.KeyCode==Enum.KeyCode.ButtonR2 then
        remote:FireServer("M1")
    elseif o.KeyCode==Enum.KeyCode.G or o.KeyCode==Enum.KeyCode.ButtonY then
        remote:FireServer("Eclipse")
    end
end)
player.CharacterAdded:Connect(function() status.Text="Treino  •  0%" end)
remote.OnClientEvent:Connect(function(msg,charge,pos)
    status.Text = msg.."  •  "..charge.."%"
    if not pos then return end
    local flash = Instance.new("Part")
    flash.Shape = Enum.PartType.Ball
    flash.Material = Enum.Material.Neon
    flash.Color = Color3.fromHex("FFA650")
    flash.Anchored = true
    flash.CanCollide,flash.CanTouch,flash.CanQuery = false,false,false
    flash.Size = Vector3.one
    flash.Position = pos
    flash.Parent = workspace
    game:GetService("TweenService"):Create(flash,TweenInfo.new(.24),{
        Size=Vector3.one*4,Transparency=1
    }):Play()
    game:GetService("Debris"):AddItem(flash,.3)
end)
