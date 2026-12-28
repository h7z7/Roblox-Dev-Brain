"""Arco do Sol · Blender 4.x em CPU. Escreve somente em uma nova pasta de ensaio."""
import hashlib
import json
import math
from pathlib import Path
import sys
import tempfile

import bmesh
import bpy
import numpy as np
from mathutils import Vector

out = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
out.mkdir(exist_ok=False, parents=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
tau = math.tau
sin, cos = math.sin, math.cos


def png(name, values):
    # Valores de projeto em sRGB. A imagem de 8 bits usa o mesmo espaço.
    height, width = values.shape[:2]
    image = bpy.data.images.new(name, width, height, alpha=True)
    rgb = np.clip(values[..., :3], 0, 1)
    pixels = np.ones((height, width, 4), dtype=np.float32)
    pixels[..., :3] = rgb
    if values.shape[2] == 4:
        pixels[..., 3] = np.clip(values[..., 3], 0, 1)
    image.pixels.foreach_set(pixels.ravel())
    image.file_format = 'PNG'
    image.filepath_raw = str(out / name)
    image.save()
    bpy.data.images.remove(image)
    return bpy.data.images.load(str(out / name), check_existing=True)


def palette():
    # Atlas reutilizável. Em cada linha, quatro cores com veios e estratos.
    y, x = np.mgrid[0:128, 0:128] / 128
    line = 7*y + 1.2*x + .25*np.sin(17*x + np.sin(9*y)) + .05*np.sin(55*x)
    grain = np.sin(77*x + 34*y) * np.sin(44*x - 52*y)
    rng = np.random.default_rng(20)
    tile = (np.sin(line*3) * .065 + np.cos(line*6)*.028 + grain*.03
            + np.cos(3*x + 5*y)*.08 + rng.normal(0, .022, x.shape))
    vein = np.abs(line % 1 - .5) < .024
    colors = ['284254', '426173', '617D87', '172936', 'AB6430', 'E0AB59', 'FFE9A7', '2DA8A4']
    tiles = []
    for i, code in enumerate(colors):
        rgb = np.frombuffer(bytes.fromhex(code), dtype=np.uint8) / 255.
        t = tile + vein * (.12 if i < 4 else .04)
        v = t if i < 4 else t*.48 + .06*np.cos(10*x+8*y)
        tiles.append(rgb * (1 + v[..., None]))
    stone = png('Pedra.png', np.vstack([np.hstack(tiles[:4]), np.hstack(tiles[4:])]))
    y, x = np.mgrid[0:256, 0:512]
    uv = np.where(((x//16 + y//16) % 2)[..., None], [.16,.21,.26], [.87,.89,.95])
    uv[x % 128 < 4] = (1,.22,.1)
    uv[y % 128 < 4] = (0,.85,.86)
    png('GradeUV.png', uv)
    return stone


def sun(size, phase):
    # Correntes de plasma radiais. A fase nunca é somada ao ângulo do anel.
    y, x = (np.mgrid[0:size, 0:size] + .5) * (2 / size) - 1
    r, a = np.hypot(x,y), np.arctan2(y,x)
    def band(center, width):
        return np.exp(-((r-center)/width)**2)
    def tooth(freq, width):
        return np.clip(1-np.abs(np.sin(freq*a/2))/width,0,1)
    field = (r + .043*np.sin(5*a+7*r+.48*sin(phase))
             + .019*np.sin(11*a-14*r+.6*cos(phase))
             + .009*np.sin(17*a+41*r+sin(phase))
             + .006*np.cos(39*a-17*r))*np.minimum(1, r*12)
    energy = (.5+.5*np.cos(37*field+phase+.9*np.sin(13*field+phase)))**3
    edge = band(.67+.02*np.sin(a*7+sin(phase)),.047)
    flame = band(.51, .25) * (.12+.73*energy) + .75*edge + .1*band(.32,.18)
    halo = .34*band(.81,.07) + .2*band(.73,.12)
    bright = np.where(r < .745, flame, 0) + halo
    # Gravura imóvel de 12 pontas e quatro marcas cardeais em losango.
    diamond = np.abs(np.abs(np.sin(2*a))*.46 + np.abs(r-.876) - .086)
    rim = (1.4*band(.771,.01) + .73*band(.82,.005) + .91*band(.899,.006)
           + tooth(48,.34)*band(.865,.022) + tooth(12,.12)*band(.878,.072)
           + np.exp(-(diamond/.009)**2)*1.5)
    # A estrela de oito pontas ancora o olho mesmo no quadro mais brilhante.
    star = np.abs(r*(1+.68*np.abs(np.sin(4*a)))-.224)
    rim += 1.35*np.exp(-(star/.011)**2) + band(.065,.023)*1.6
    rgb = np.stack([.065+bright*1.50+rim*1.5, .092+bright**1.35*1.03+rim,
                    .15+bright**2*.38+rim*.46], axis=-1)
    opacity = np.where(r < .915, 1., np.minimum(1., 2*rim+halo))
    opacity *= np.clip((.984-r)*75,0,1)
    return np.dstack((rgb,opacity))


def sprites():
    frames = [sun(256, tau*i/16) for i in range(16)]
    # Blender começa embaixo. ImageRectOffset começa em cima à esquerda.
    atlas = np.vstack([np.hstack(frames[i:i+4]) for i in (12,8,4,0)])
    png('Pulso.png', atlas)
    return png('Disco.png', sun(512, 0))


stone = palette()
sprites()
# Coordenadas da frente em X e altura. O sinal da profundidade aponta para a câmera.
mesh = bmesh.new()
tile_id = mesh.faces.layers.int.new("paleta")


def carved(profile, back, front, tile, bevel=.035):
    rings = [[mesh.verts.new((x,-d,z)) for x,z in profile] for d in (back,front)]
    lo, hi = rings
    faces = [mesh.faces.new(list(reversed(lo))),mesh.faces.new(hi)]
    for i in range(len(lo)):
        faces.append(mesh.faces.new((lo[i-1],lo[i],hi[i],hi[i-1])))
    bmesh.ops.recalc_face_normals(mesh, faces=faces)
    for f in faces:
        f[tile_id] = tile
    if bevel:
        edges = list(dict.fromkeys(e for f in faces for e in f.edges))
        result = bmesh.ops.bevel(mesh, geom=edges, offset=bevel, segments=1,
                                 affect='EDGES', clamp_overlap=True)
        for f in result['faces']:
            f[tile_id] = {0:1,1:2,3:0,4:5,5:6}.get(tile,tile)


def slab(half_w, z0, z1, depth, tile, bevel):
    carved([(-half_w,z0),(half_w,z0),(half_w,z1),(-half_w,z1)],-depth,depth,tile,bevel)


def radial(angle, radius):
    return cos(angle)*radius, 5.6+sin(angle)*radius


def arc(a, b, inner, outer, back, front, tile, count=3, bevel=.016):
    angles = [a+(b-a)*i/count for i in range(count+1)]
    poly = [radial(t,outer) for t in angles] + [radial(t,inner) for t in reversed(angles)]
    carved(poly,back,front,tile,bevel)


slab(6.4,0,.34,2,0,.08)
slab(6.05,.34,.46,1.87,4,.03)
slab(5.93,.46,.81,1.77,1,.06)
slab(5.65,.81,1.05,1.59,0,.045)
for i in range(4):
    a = i*tau/4
    arc(a,a+tau/4,3.47,4.54,-.66,.03,3,22,0)
    arc(a,a+tau/4,3.48,3.62,.03,.73,5,22,.02)
    arc(a,a+tau/4,3.63,3.76,.04,.58,4,22,.02)

for i in range(24):
    a = (i+.5)*tau/24
    w = tau/48 - .007
    outer = (4.78,4.61,4.56,4.56,4.61,4.78)[i%6]
    d = (.63,.58,.53)[i%3]
    arc(a-w,a+w,3.77,outer,-.79,d,[1,0,1,2,1,0][i%6],4,.064)
    arc(a-w,a+w,outer-.18,outer-.11,d-.01,d+.033,4,4,0)
    arc(a-.017,a+.017,3.85,4.05,d,d+.032,5,1,0)
    if i%3 == 1:
        carved([radial(a,4.08),radial(a-.041,4.24),radial(a,4.41),
                radial(a+.041,4.24)],d,d+.064,5,.015)

for sign in (-1,1):
    def side(coords, *args):
        carved([(sign*x,z) for x,z in coords], *args)
    side([(3.44,.9),(5.48,.9),(5.19,2.02),(4.65,4.66),(3.9,3.77)],-.95,.79,0,.085)
    side([(4.42,1.13),(5.34,1.13),(5.02,1.94),(4.67,3.77),(4.48,3.29)],.79,.93,1,.035)
    side([(4.72,2.2),(4.88,2.18),(4.7,3.48),(4.57,3.24)],.93,.98,5,.017)
    # Aletas, com degraus de profundidade que também leem de lado.
    for j in range(3):
        x = 4.27 + .52*j
        height = 7.86-j*1.11
        side([(x-.3,2.06),(x+.3,1.35),(x+.66,height-.17),
              (x+.54,height),(x-.16,height-.91)],-.88,-.12,1 if j!=1 else 0,.07)
        side([(x+.04,height-1.2),(x+.52,height-.36),(x+.49,height-.79),
              (x+.08,height-1.65)],-.13,-.045,5,.013)
    side([(3.59,5.6),(4.36,4.84),(5.07,5.6),(4.36,6.36)],-.96,.87,4,.06)
    side([(3.84,5.6),(4.36,5.07),(4.88,5.6),(4.36,6.13)],.87,.98,3,.04)
    side([(4.09,5.6),(4.36,5.31),(4.63,5.6),(4.36,5.89)],.98,1.06,7,.024)
    side([(.47,9.67),(1.96,9.54),(2.72,10.56),(.85,10.08)],-.73,.42,4,.04)
    side([(1.27,1.1),(2.65,1.1),(3.09,1.72),(2.23,1.89)],-1,1.18,4,.04)

for half, z, dh, front, tile in [(1.05,10.05,1.15,.8,0),(.8,10.05,.91,.91,5),
                                  (.62,10.05,.72,1,3),(.32,10.05,.5,1.14,7)]:
    carved([(0,z-dh),(half,z),(.08,z+dh),(-.08,z+dh),(-half,z)],-.86 if front==.8 else front-.18,
           front,tile,.04)
for x in (-1,0,1):
    carved([(x-.16,1.04),(x+.16,1.04),(x+.24,1.56),(x,1.87),(x-.24,1.56)],
           -.72, .76, 4,.026)

# Projeção independente por face. Reuso intencional, com margem nas ilhas.
bmesh.ops.triangulate(mesh,faces=list(mesh.faces))
mesh.normal_update()
uv = mesh.loops.layers.uv.new('UVMap')
for face in mesh.faces:
    normal = face.normal
    axes = sorted(range(3),key=lambda i:abs(normal[i]))[:2]
    u, v = sorted(axes)
    tile = face[tile_id]
    for loop in face.loops:
        p = loop.vert.co
        loop[uv].uv = ((tile%4+.5+p[u]/14)/4, (tile//4+.5+(p[v]-(5.6 if v==2 else 0))/13)/2)
assert all(e.is_manifold and e.is_contiguous for e in mesh.edges)
assert min(f.calc_area() for f in mesh.faces)>1e-7
assert len(mesh.faces)<16000
data = bpy.data.meshes.new("ArcoSolar")
mesh.to_mesh(data)
mesh.free()
data.update()
triangles = len(data.polygons)
arch = bpy.data.objects.new("RDB_Arco",data)
scene.collection.objects.link(arch)
bpy.context.view_layer.objects.active = arch
arch.select_set(True)
mat=bpy.data.materials.new("Xisto")
mat.use_nodes=True
nodes=mat.node_tree.nodes
tex=nodes.new("ShaderNodeTexImage")
tex.image=stone
mat.node_tree.links.new(tex.outputs["Color"],nodes.get("Principled BSDF").inputs["Base Color"])
mat.node_tree.nodes.get("Principled BSDF").inputs["Roughness"].default_value=.72
arch.data.materials.append(mat)
bpy.context.view_layer.update()
sizes=[round(x,3) for x in arch.dimensions]
# O exportador grava o diretório absoluto de destino. Evite incluir o caminho do projeto.
with tempfile.TemporaryDirectory(prefix="rdb-", dir="/tmp") as tmp:
    file = Path(tmp) / 'Arco.fbx'
    bpy.ops.export_scene.fbx(filepath=str(file),use_selection=True,object_types={'MESH'},
        apply_scale_options='FBX_SCALE_UNITS', path_mode='COPY',embed_textures=True,
        add_leaf_bones=False,bake_anim=False,axis_forward='-Z',axis_up='Y')
    (out/'Arco.fbx').write_bytes(file.read_bytes())
print("ARCO",triangles,sizes)
# A cena a seguir usa o FBX que foi efetivamente reaberto. As outras peças
# (fundo, iluminação e disco) são locais à prévia e não entram na exportação.
assert sizes == [12.8,4.0,11.2], sizes
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
bpy.ops.import_scene.fbx(filepath=str(out/'Arco.fbx'),use_image_search=False)
objects=[o for o in scene.objects if o.type=='MESH']
assert len(objects)==1
arch=objects[0]
data=arch.data
data.calc_loop_triangles()
assert len(data.loop_triangles)==triangles
assert len(data.uv_layers)==1 and len(data.materials)==1
assert all(0<=v<=1 for loop in data.uv_layers.active.data for v in loop.uv)
images=[n.image for n in data.materials[0].node_tree.nodes if n.type=='TEX_IMAGE']
assert images and all(im and im.packed_file and im.size[:]==(512,256) for im in images)
assert (out/'Pedra.png').read_bytes() in (out/'Arco.fbx').read_bytes(), "PNG não incorporado"
assert all(abs(a-b)<.001 for a,b in zip(sizes,arch.dimensions))
verified = {
    "alvoStudsXYZ":[12.8,11.2,4], "centroDiscoY":5.6, "ladoDisco":7.2,
    "quadros":16,"ladoQuadro":256, "quadrosPorSegundo":12,
    "triangulos":triangles, "objetosMesh":len(objects),"uv":len(data.uv_layers),
    "verificado":"Reimportação Blender em CPU. Validação no Roblox pendente.",
    "sha256":{p.name:hashlib.sha256(p.read_bytes()).hexdigest()
              for p in sorted(out.iterdir()) if p.suffix in (".png",".fbx")}
}
(out/'manifesto.json').write_text(json.dumps(verified,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
print("REIMPORTADO",verified)
bpy.ops.mesh.primitive_plane_add(size=7.2,rotation=(math.pi/2,0,0),location=(0,-.18,5.6))
disc=bpy.context.object
mat=bpy.data.materials.new("Sol")
mat.use_nodes=True
nodes=mat.node_tree.nodes
nodes.clear()
tex=nodes.new("ShaderNodeTexImage")
tex.image=bpy.data.images.load(str(out/'Disco.png'))
emit=nodes.new("ShaderNodeEmission")
emit.inputs[1].default_value=2.5
mix=nodes.new('ShaderNodeMixShader')
links=mat.node_tree.links
links.new(tex.outputs[0],emit.inputs[0])
links.new(tex.outputs[1],mix.inputs[0])
links.new(nodes.new('ShaderNodeBsdfTransparent').outputs[0],mix.inputs[1])
links.new(emit.outputs[0],mix.inputs[2])
links.new(mix.outputs[0],nodes.new('ShaderNodeOutputMaterial').inputs[0])
disc.data.materials.append(mat)

# Fundo de estúdio curvo para manter a linha do horizonte fora da comparação.
profile = [(-40,-.035)] + [(6+5*sin(i*tau/96),4.965-5*cos(i*tau/96)) for i in range(25)] + [(11,40)]
backdrop = bpy.data.meshes.new('Fundo')
backdrop.from_pydata([(x,y,z) for y,z in profile for x in (-60,60)], [],
                     [(i,i+1,i+3,i+2) for i in range(0,2*len(profile)-2,2)])
for face in backdrop.polygons:
    face.use_smooth = True
floor=bpy.data.objects.new('Fundo',backdrop)
scene.collection.objects.link(floor)
rock=bpy.data.materials.new("Solo")
rock.diffuse_color=(.018,.042,.052,1)
floor.data.materials.append(rock)
def aim(ob,target):
    ob.rotation_euler=(Vector(target)-ob.location).to_track_quat('-Z','Y').to_euler()
def area(location,color,power,size,target=(0,0,5)):
    bpy.ops.object.light_add(type="AREA",location=location)
    light=bpy.context.object
    light.data.energy=power
    light.data.color=color
    light.data.size=size
    aim(light,target)
area((-6,-6,13),(.74,.89,1),1800,6)
area((8,-5,6),(1,.51,.23),950,7)
area((0,5,12),(.29,.77,1),2800,7)
area((-2,6,7),(.15,.57,.85),680,10,(0,11,6))
area((0,-3,5.6),(1,.42,.11),420,4)
area((0,-.9,4),(1,.32,.065),320,3,(0,-1,0))
scene.world=bpy.data.worlds.new("Noite")
scene.world.color=(.016,.037,.055)
bpy.ops.object.camera_add(location=(7.5,-32,10))
cam=bpy.context.object
cam.data.lens=57
scene.camera=cam
aim(cam,(0,0,5.3))
scene.render.engine='CYCLES'
scene.cycles.device='CPU'
scene.cycles.samples=64
scene.cycles.max_bounces=2
scene.cycles.use_denoising=False
scene.render.resolution_x,scene.render.resolution_y=1080,720
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='JPEG'
scene.render.image_settings.quality=95
scene.render.filepath=str(out/'portal.jpg')
bpy.ops.render.render(write_still=True)
