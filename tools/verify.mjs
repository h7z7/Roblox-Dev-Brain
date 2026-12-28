// Verificações locais de integridade. Não consulta a rede e não grava nos assets.
import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFileSync, readdirSync, statSync} from "node:fs"
import {resolve, relative, dirname} from "node:path"
const read = p => readFileSync(p, "utf8")
const json = p => JSON.parse(read(p))
const checkPath = path => {
  assert(!relative(".",path).startsWith(".."), "Caminho externo: "+path)
  statSync(path)
}
const routes = json("references/indice.json")
assert.equal(new Set(routes.map(r=>r.id)).size,routes.length)
for (const route of routes) {
  assert(route.tags && route.pergunta && route.arquivos.length)
  for (const path of route.arquivos) checkPath(path)
}
let links=0
for (const dir of [".","references","luna"]) {
  for (const name of readdirSync(dir).filter(p=>p.endsWith(".md"))) {
    const path = resolve(dir,name)
    for (const [,url] of read(path).matchAll(/\]\(([^)]+)\)/g)) {
      if (/^https?:|^#/.test(url)) continue
      checkPath(resolve(dirname(path),decodeURI(url.split("#")[0])))
      links++
    }
  }
}
const folder="assets/portal/"
const manifest=json(folder+"manifesto.json")
const files=["Arco.fbx","Pedra.png","Disco.png","Pulso.png","GradeUV.png"]
assert.deepEqual(Object.keys(manifest.sha256).sort(),files.sort())
for(const name of files){
  const bytes=readFileSync(folder+name)
  assert.equal(createHash("sha256").update(bytes).digest("hex"),manifest.sha256[name],name)
}
const fbx=readFileSync(folder+"Arco.fbx")
assert(fbx.subarray(0,18).toString()==="Kaydara FBX Binary")
assert(fbx.includes(readFileSync(folder+"Pedra.png")), "FBX sem cor embutida")
const atlas=readFileSync(folder+"Pulso.png")
const side=manifest.ladoQuadro*Math.sqrt(manifest.quadros)
assert.equal(atlas.readUInt32BE(16),side)
assert.equal(atlas.readUInt32BE(20),side)
console.log("Integridade OK |",routes.length,"rotas,",links,"links locais,",files.length,"assets")
