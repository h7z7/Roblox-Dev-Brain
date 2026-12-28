-- LocalScript em StarterPlayerScripts ao lado de Runes. Demonstração local.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Gui = game:GetService("GuiService")
local Tween = game:GetService("TweenService")
local Runes = require(script.Parent:WaitForChild("Runes"))
local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
if pg:FindFirstChild("RunesDemo") then return end
local screen = Instance.new("ScreenGui")
screen.Name = "RunesDemo"
screen.ResetOnSpawn = false
screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.Parent = pg
local root = Instance.new("Frame")
root.Size = UDim2.fromScale(1,1)
root.BackgroundTransparency = 1
root.Parent = screen

local views,ready = {},{}
local full,charge = 0,68
local mode = ""
local noticeUntil = 0
local function caption(value)
    if mode=="pad" and not views.hint1 then return "△  "..value end
    return value
end
local function refresh()
    if not views.fill then return end
    local now = os.clock()
    for i,name in ipairs({"Brasa","Maré","Espinho","Raio"}) do
        local label = views["name"..i]
        local t = math.ceil((ready[i] or 0)-now)
        label.Text = t>0 and (t.."s") or name
    end
    if now < noticeUntil then return end
    views.charge.Text = caption(charge==100 and "ECLIPSE  •  PRONTA" or "ECLIPSE  "..charge.."%")
end
local function activate(i)
    local now = os.clock()
    if not views.fill or now < (ready[i] or 0) then return end
    local button = views["action"..i]
    button.BackgroundTransparency = .52
    Tween:Create(button,TweenInfo.new(.25),{BackgroundTransparency=1}):Play()
    if i==5 then
        if charge<100 then
            views.charge.Text = caption("FALTAM "..(100-charge).."%")
            noticeUntil = now + .7
            return
        end
        charge = 0
    else
        charge = math.min(100,charge+16)
        ready[i] = now+i+1
    end
    noticeUntil = 0
    local fill = views.fill
    Tween:Create(fill,TweenInfo.new(.2),{
        Size=UDim2.fromOffset(math.floor(full*charge/100),fill.Size.Y.Offset)
    }):Play()
    refresh()
end
local function rebuild()
    local s = root.AbsoluteSize
    if s.X<1 or s.Y<1 then return end
    mode = (UIS.PreferredInput==Enum.PreferredInput.Gamepad)
        and "pad" or UIS.PreferredInput==Enum.PreferredInput.Touch and "touch" or "pc"
    root:ClearAllChildren()
    views = {}
    for z,row in ipairs(Runes.draw(s.X,s.Y,mode)) do
        local id,x,y,w,h,hex,value,size = table.unpack(row)
        local action = tonumber(id:match("^action(%d)$"))
        local obj = Instance.new(action and "TextButton" or value~="" and "TextLabel" or "Frame")
        obj.Position = UDim2.fromOffset(x,y)
        obj.Size = UDim2.fromOffset(w,h)
        obj.BorderSizePixel = 0
        obj.ZIndex = z
        obj.BackgroundColor3 = Color3.fromHex(hex)
        if id~="" then
            views[id]=obj
            obj.Name=id
        end
        if action then
            obj.AutoButtonColor = false
            obj.Selectable = false
            obj.Text = ""
            obj.BackgroundTransparency = 1
            obj.Activated:Connect(function() activate(action) end)
        elseif value~="" then
            obj.BackgroundTransparency = 1
            obj.Font = Enum.Font.GothamBold
            obj.TextColor3 = Color3.fromHex(hex)
            obj.TextStrokeTransparency = .12
            obj.TextSize = size
            obj.Text = value
        elseif id=="fill" then
            full = w
            obj.Size = UDim2.fromOffset(math.floor(full*charge/100),h)
        end
        obj.Parent = root
    end
    refresh()
end
local keys = {
    [Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3,[Enum.KeyCode.Four]=4,
    [Enum.KeyCode.G]=5,[Enum.KeyCode.ButtonL1]=1,[Enum.KeyCode.ButtonR1]=2,
    [Enum.KeyCode.ButtonX]=3,[Enum.KeyCode.ButtonB]=4,[Enum.KeyCode.ButtonY]=5,
}
UIS.InputBegan:Connect(function(o,used)
    if used or UIS:GetFocusedTextBox() or Gui.MenuIsOpen or Gui.SelectedObject then return end
    if keys[o.KeyCode] then activate(keys[o.KeyCode]) end
end)
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(rebuild)
UIS:GetPropertyChangedSignal("PreferredInput"):Connect(rebuild)
rebuild()
while screen.Parent do
    task.wait(.2)
    refresh()
end
