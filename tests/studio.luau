-- Simulação opcional. Executa os comandos do repositório com instâncias do Lune.
-- Não abre o Studio, não reproduz a faixa e não escreve num place.
local r = require("@lune/roblox")
local luau = require("@lune/luau")
local fs = require("@lune/fs")
local cf = r.CFrame
local function new(kind, name, parent)
    local o = r.Instance.new(kind)
    o.Name, o.Parent = name, parent
    return o
end
local function command(name, root, waitForFrame)
    local run = { IsRunning=function() return false end }
    local env = {
        workspace=root,
        game={GetService=function(_,service)
            assert(service=="RunService")
            return run
        end},
        Instance=r.Instance, CFrame=cf, Vector2=r.Vector2, Enum=r.Enum,
        task={wait=waitForFrame}, print=function() end,
    }
    return luau.load(fs.readFile("demo/"..name..".txt"),{environment=env, injectGlobals=true})
end

local function rigTest(r15, attachments)
    local root = new("Folder","Teste")
    local rig = new("Model","RDB_Rig",root)
    local human = new("Humanoid","Humanoid",rig)
    human.RigType = if r15 then r.Enum.HumanoidRigType.R15 else r.Enum.HumanoidRigType.R6
    local hrp = new("Part","HumanoidRootPart",rig)
    local function child(p,name)
        local part = new("Part",name,rig)
        local axes = cf.Angles(0,math.pi/2,0)
        if attachments then
            local joint = new("AnimationConstraint","Junta",part)
            local a = new("Attachment","A",p)
            a.CFrame = axes
            joint.Attachment0, joint.Attachment1 = a,new("Attachment","B",part)
        else
            local motor = new("Motor6D","Junta",part)
            motor.Part0, motor.Part1, motor.C0 = p,part,axes
        end
        return part
    end
    local torso = if r15 then child(child(hrp,"LowerTorso"),"UpperTorso") else child(hrp,"Torso")
    if r15 then
        child(child(child(torso,"RightUpperArm"),"RightLowerArm"),"RightHand")
        child(child(torso,"LeftUpperArm"),"LeftLowerArm")
    else
        child(torso,"Right Arm")
        child(torso,"Left Arm")
    end
    local build = command("Gesto",root)
    assert(not pcall(build) and not root:FindFirstChild("RDB_Gesto"), "Rig incompleto aceito")
    child(torso,"Head")
    local size = #rig:GetDescendants()
    build()
    local clip = root.RDB_Gesto
    assert(clip.ClassName=="KeyframeSequence" and #clip:GetChildren()==8)
    local hits=0
    for _, item in ipairs(clip:GetDescendants()) do
        if item.ClassName=="KeyframeMarker" then
            assert(item.Name=="Contato" and math.abs(item.Parent.Time-.46)<1e-5)
            hits+=1
        end
    end
    local pose=clip.Contato.HumanoidRootPart
    local arm = if r15 then pose.LowerTorso.UpperTorso.RightUpperArm else pose.Torso["Right Arm"]
    local axes = cf.Angles(0,math.pi/2,0)
    local actual = axes * arm.CFrame * axes:Inverse()
    local want = cf.Angles(math.rad(if r15 then 97.12 else 98),math.rad(-12),math.rad(2))
    assert((actual.UpVector - want.UpVector).Magnitude<1e-4)
    assert(hits==1 and #rig:GetDescendants()==size)
    assert(not pcall(build) and #root:GetChildren()==2,"Duplicou o clipe")
    root:Destroy()
end
rigTest(false,false)
rigTest(true,false)
rigTest(true,true)
print("Lune OK | R6, R15 com motores e com attachments, recusa de rig incompleto e duplicata")

local root = new("Folder","Lab")
local panel = new("Part","RDB_Arco",root)
local image = new("ImageLabel","Disco",panel)
local light = new("PointLight","Luz",panel)
image.Rotation=0
image.ImageRectOffset=r.Vector2.zero
local frame = 0
local report = command("Inspecao",root,function()
    frame+=1
    panel.CFrame=cf.Angles(0,math.rad(5*frame),0)
    image.ImageRectOffset=r.Vector2.new(256*frame,0)
    light.Brightness=2+frame/100
end)()
print(report)
assert(frame==8 and report:find("40.00 graus",1,true) and report:find("recorte variou",1,true))
assert(report:find("brilho variou",1,true))
print("Lune OK | leitura do giro, troca de quadro e brilho")

-- Cliente simulado com tempo e confirmação de carga controlados.
-- Exercita os dois caminhos sem acesso à rede ou dependência de IDs reais.
root:Destroy()
root = r.Instance.new("DataModel"):GetService("Workspace")
r.implementMethod("Workspace","WaitForChild",function(self,name) return self:FindFirstChild(name) end)
local camera = new("Camera","Camera",root)
camera.CFrame = cf.new()
root.CurrentCamera = camera
local function panelTest(fallback)
    local frameCount, now, stopped = 0, 0, false
    local arch = new("MeshPart","RDB_Arco",root)
    arch.Anchored = true
    arch.Size = r.Vector3.new(12.8,11.2,4)
    arch.CFrame = cf.new(0,5.6,-15)
    arch:SetAttribute("RDB_Disco","1")
    arch:SetAttribute("RDB_Atlas","2")
    arch:SetAttribute("RDB_Fase",7)
    local function step(dt)
        now+=dt
        local focus = arch.RDB_Foco
        local img = focus.RDB_Sol.Energia
        frameCount+=1
        assert(frameCount<60,"Ensaio não terminou")
        img.IsLoaded = img.Image=="rbxassetid://1" or not fallback
        if dt < .1 then
            assert(not fallback)
            assert(img.ImageRectOffset.X==768 and img.ImageRectOffset.Y==256)
            assert(img.Rotation==0 and focus.Anchored and not focus.CanCollide)
            stopped=true
            focus.Parent=nil
        end
    end
    local pulse = require("../examples/portal/Pulse")
    local src = fs.readFile("examples/portal/Portal.client.luau")
    local exec = luau.load(src,{environment={
        workspace=root, Instance={new=function(kind)
            local obj = r.Instance.new(kind)
            if kind=="ImageLabel" then obj.IsLoaded=false end
            return obj
        end}, Vector3=r.Vector3, Color3=r.Color3,
        CFrame=cf, UDim2=r.UDim2, Vector2=r.Vector2, Enum=r.Enum,
        os={clock=function() return now end}, task={wait=step}, print=function() end,
        warn=function() end, script={Parent={WaitForChild=function() return pulse end}},
        require=function(t) return t end
    },injectGlobals=true})
    exec()
    if fallback then
        local static = arch.RDB_Foco.RDB_Sol.Energia
        assert(static.Image=="rbxassetid://1" and static.ImageRectSize==r.Vector2.zero)
    else
        assert(stopped)
    end
    arch:Destroy()
end
panelTest(false)
panelTest(true)
print("Lune OK | pausa no quadro 7 e fallback estático após tempo limite")
