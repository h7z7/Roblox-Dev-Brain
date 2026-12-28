import { LuauState } from "luau-web"
import fs from "node:fs"
import assert from "node:assert/strict"
const state = await LuauState.createAsync()
const read = file => fs.readFileSync(file, "utf8")
const files = fs.readdirSync("examples",{recursive:true}).filter(s=>s.endsWith(".luau"))
for(const path of files) state.loadstring(read("examples/"+path),path,true)
console.log("Luau compilado:", files.length)
const wrap = path => "(function()\n"+read("examples/"+path+".luau")+"\nend)()"
async function run(code){
  const [result] = await state.loadstring(code,"test",true)()
  return result
}
async function list(code){
  const result=await run(code+`
    local rows={}
    for i,row in ipairs(data) do
        for j,v in ipairs(row) do row[j]=tostring(v) end
        rows[i]=table.concat(row,"|")
    end
    return table.concat(rows,"\\n")`)
  return result.split("\n").map(line=>line.split("|"))
}
const samples={}
const dims=[[844,390,"touch"],[1280,720,"pad"],[390,760,"touch"],[1366,700,"pc"],
  [568,260,"touch"],[320,480,"touch"],[1920,1080,"pad"],[1024,600,"pad"],
  [320,480,"pad"],[390,760,"pad"],[480,810,"pad"],[568,260,"pad"],
  [412,915,"touch"],[960,540,"pad"],[800,600,"pc"],[740,320,"touch"]]
const overlaps=([x,y,w,h],[a,b,c,d])=>x<a+c&&a<x+w&&y<b+d&&b<y+h
for (const [w,h,m] of dims){
  const rows=await list('local data='+wrap("hud/Runes")+'.draw('+w+','+h+',"'+m+'")')
  const actions=[]
  for (const [id,...r] of rows){
    const [x,y,width,height]=r.slice(0,4).map(Number)
    assert(x>=0&&y>=0&&width>0&&height>0&&x+width<=w&&y+height<=h,JSON.stringify([w,h,id,r]))
    if(id.startsWith("action")||id.startsWith("hint")){
      if(m==="touch") assert(Math.min(width,height)>=44)
      const rect=[x,y,width,height]
      assert(!actions.some(o=>overlaps(o,rect)))
      actions.push(rect)
    }
  }
  const compact=m==="pad" && (h>w || w===568)
  assert.equal(actions.length,m==="pad" && !compact ? 10 : 5, JSON.stringify({w,h,m}))
  if(compact) assert(rows.find(row=>row[0]==="charge")[6].includes("△"))
  const key = Object.hasOwn(samples,w) ? w+"-"+m : w
  samples[key]={w,h,m,rows}
}
const figures=[]
for(let i=1;i<=3;i++){
  const data=await list('local data='+wrap("atelier/Figures")+'.make('+i+')')
  assert(data.every(b=>+b[2]>0&&+b[3]>0&&+b[5]>0&&/^[A-F0-9]{6}$/.test(b[6])))
  figures.push(data)
}
console.log("Layouts:",dims.length,"| Volumes:",figures.map(f=>f.length))
fs.mkdirSync(".build",{recursive:true})
fs.writeFileSync(".build/data.json",JSON.stringify({samples,figures}))
for(const [test,source] of [["combo","combat/Combo"],["pulse","portal/Pulse"],["cast","gesture/Cast"]]){
  const code = "local test = (function()\n"+read("tests/"+test+".luau")+"\nend)()\nreturn test("+wrap(source)+")"
  console.log(await run(code))
}
state.destroy()
