import fs from "node:fs"
import { LuauState } from "luau-web"
const state=await LuauState.createAsync()
const check=process.argv.includes("--check")
const read=path=>fs.readFileSync("examples/"+path+".luau","utf8")
function emit(filename,code){
    const path="demo/"+filename+".txt"
    state.loadstring(code,path,true)
    if(check){
        if(!fs.existsSync(path) || fs.readFileSync(path,"utf8")!==code)
            throw Error(path+" desatualizado. Execute npm run bundle.")
    }else{
        fs.mkdirSync("demo",{recursive:true})
        fs.writeFileSync(path,code)
    }
}
const names=[
    ["client","ModuleScript","RDB_Pulse","portal/Pulse"],
    ["client","LocalScript","RDB_Portal","portal/Portal.client"],
    ["client","ModuleScript","Runes","hud/Runes"],
    ["client","LocalScript","RunesDemo","hud/RunesDemo.client"],
    ["server","ModuleScript","Figures","atelier/Figures"],
    ["server","Script","Atelier","atelier/Atelier.server"],
    ["server","ModuleScript","Combo","combat/Combo"],
    ["server","Script","Practice","combat/Practice.server"],
    ["client","LocalScript","PracticeUI","combat/Practice.client"]
]
for(const [folder,filename] of [["hud","Interface"],["atelier","Personagens"],["combat","Treino"],["portal","Portal"]]){
const lines=names.filter(row=>row[3].startsWith(folder+"/")).map(([where,kind,name,path])=>{
    const source=read(path)
    if(source.includes("]====]")) throw Error(path)
    return 'add('+where+',"'+kind+'","'+name+'",[====[\n'+source+']====])'
})
const installer=`-- Gerado por tools/bundle.mjs. Use em uma base de teste no modo de edição.
do
assert(not game:GetService("RunService"):IsRunning(),"Pare o Play primeiro")
local client=game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local server=game:GetService("ServerScriptService")
local staged={}
local function stage(parent,obj,name)
    assert(not parent:FindFirstChild(name),"Já existe "..name..". Nada foi instalado.")
    obj.Name=name
    table.insert(staged,{obj,parent})
end
local function add(parent,kind,name,source)
    local obj=Instance.new(kind)
    stage(parent,obj,name)
    obj.Source=source
end
${folder==="combat"?'assert(not game:GetService("ReplicatedStorage"):FindFirstChild("RDB_Practice"),"Remote ocupado")':""}
${folder==="atelier"?'assert(not workspace:FindFirstChild("RDB_Atelier"),"Galeria ocupada")':""}
${lines.join("\n")}
${folder==="combat"?`local target=Instance.new("Model")
stage(workspace,target,"RDB_Alvo")
local function cube(name,position,size,color)
    local p=Instance.new("Part")
    p.Name=name
    p.Size=size
    p.Position=position
    p.Anchored=true
    p.Color=Color3.fromHex(color)
    p.Parent=target
    return p
end
local root=cube("HumanoidRootPart",Vector3.new(0,3,10),Vector3.new(2,2,1),"332847")
root.Transparency=1
root.CanCollide=false
target.PrimaryPart=root
local torso=cube("Torso",root.Position,root.Size,"513765")
local head=cube("Head",Vector3.new(0,4.5,10),Vector3.new(2,1,1),"FFB347")
local neck=Instance.new("Motor6D")
neck.Name="Neck"
neck.Part0=torso
neck.Part1=head
neck.C0=CFrame.new(0,1.5,0)
neck.Parent=torso
cube("Base",Vector3.new(0,1,10),Vector3.new(1,2,1),"252341")
local h=Instance.new("Humanoid")
h.RequiresNeck=false
h.MaxHealth=1000
h.Health=1000
h.Parent=target
game:GetService("CollectionService"):AddTag(target,"RDB_Target")`:""}
local ok,err=pcall(function()
    for _,entry in ipairs(staged) do entry[1].Parent=entry[2] end
end)
if not ok then
    for _,entry in ipairs(staged) do entry[1]:Destroy() end
    error(err)
end
print("RDB ${filename} instalado. ${folder==="portal"?"Configure RDB_Arco antes do Play.":"Aperte Play."}")
end
`
emit(filename,installer)
}
// Estes dois comandos são executados na hora, sem instalar scripts no jogo.
emit("Inspecao",read("portal/Inspect"))
const build=read("gesture/Build")
const dependency="local Cast = require(script.Parent.Cast)"
if(!build.includes(dependency)) throw Error("Confira a dependência Cast no gerador")
emit("Gesto",`-- Gerado por tools/bundle.mjs. Use uma cópia de teste no modo de edição.
do
assert(not game:GetService("RunService"):IsRunning(), "Pare o Play")
local rig = workspace:FindFirstChild("RDB_Rig")
assert(rig and rig:IsA("Model"), "Use um rig de teste em Workspace/RDB_Rig")
assert(not workspace:FindFirstChild("RDB_Gesto"), "RDB_Gesto já existe")
local Cast = (function()
${read("gesture/Cast")}
end)()
local build = (function()
${build.replace(dependency, "")}
end)()
local clip = build(rig)
clip.Parent = workspace
print("[RDB] Sequência editável criada em Workspace/RDB_Gesto")
end
`)
state.destroy()
console.log(check ? "Comandos conferidos" : "Comandos gerados")
