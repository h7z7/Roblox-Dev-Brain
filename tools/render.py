"""Prévia frontal de dados Luau. Não emula o motor Roblox."""
from PIL import Image, ImageDraw, ImageFont
import math, json, random, os
from pathlib import Path
data=json.loads(Path(".build/data.json").read_text())
out=Path("previews")
out.mkdir(exist_ok=True)
fontpath=os.getenv("RDB_FONT","DejaVuSans-Bold.ttf")
def font(s):
    return ImageFont.truetype(fontpath,s)
def block(draw,x,y,w,h,c):
    draw.rectangle((x,y,x+w-1,y+h-1),fill=c)
def scene(w,h):
    rng=random.Random(47)
    a,b=w//3,h//3
    im=Image.new("RGB",(a,b))
    d=ImageDraw.Draw(im)
    for y in range(b):
        t=min(1,y/b*1.6)
        d.line((0,y,a,y),tuple(int(x*(1-t)+z*t) for x,z in zip((35,27,74),(245,127,112))))
    for _ in range(125):
        x,y=rng.randrange(a),rng.randrange(b//3)
        d.point((x,y),"#ECC6A5")
    cx,cy=a//2,int(b*.42)
    for r,c in [(b//6,"#FFAC71"),(b//6-3,"#FFE1A4"),(b//6-5,"#512D59")]:
        d.ellipse((cx-r,cy-r,cx+r,cy+r),c)
    for _ in range(40):
        x,y=rng.randrange(a),rng.randrange(b//3,b//2)
        block(d,x,y,rng.randrange(2,32),1,"#FFAC86")
    for i,c in enumerate(["#8F4B71","#593861","#342952","#1D1B39"]):
        for x in range(a):
            height=.5+i*.09+.06*math.sin(x*.058+i*8)+.025*math.sin(x*.17)+.10*math.sin(x*.022+i)
            y=int(b*height)+rng.randrange(3)
            d.line((x,y,x,b),c)
            if i>0 and rng.random()<.09:
                k=rng.randint(6,22)
                for j in range(k):
                    d.line((x-j//5,y-k+j,x+j//5,y-k+j),c)
    return im.resize((w,h),Image.Resampling.NEAREST)
def figure(im,index,cx,base,k,mask=False):
    d=ImageDraw.Draw(im)
    # Os blocos com a face mais próxima aparecem por último.
    for r in sorted(data["figures"][index],key=lambda r:float(r[4])):
        x,y,w,h=map(float,r[:4])
        x,y,w,h=map(round,(cx+k*x,base+k*(y-48),k*w,k*h))
        col="#151428" if mask else "#"+r[6]
        block(d,x,y,w,h,col)
        if not mask and min(w,h)>k*1.4:
            rgb=bytes.fromhex(r[6])
            block(d,x,y,w,max(1,k//3),tuple(min(255,v+22) for v in rgb))
            block(d,x,y+h-max(1,k//2),w,max(1,k//2),tuple(int(v*.74) for v in rgb))
def gallery():
    im=Image.new("RGB",(1200,570),"#121126")
    d=ImageDraw.Draw(im)
    for i,(name,title,col) in enumerate([("NARA","CARTÓGRAFA","#50E3E1"),("TORV","FERREIRO","#FF9455"),("SURI","MENSAGEIRA","#C6F97D")]):
        x=20+395*i
        block(d,x,20,370,530,"#252241")
        block(d,x,20,370,5,col)
        for j in range(32,340,16):
            block(d,x+12,j,346,1,"#302B4B")
        block(d,x+97,338,176,8,"#100F22")
        figure(im,i,x+185,340,6)
        d.text((x+25,370),name,font=font(29),fill=col)
        d.text((x+25,412),title,font=font(15),fill="#F8DFBF")
        block(d,x+217,364,139,170,"#DECDB8")
        figure(im,i,x+278,521,3,True)
        d.text((x+25,494),f"0{i+1}   /   VOLUME",font=font(14),fill="#B6A7D8")
    im.save(out/"atelier.png")
def hud(key,name):
    sample=data["samples"][str(key)]
    w,h=sample["w"],sample["h"]
    im=scene(w,h)
    d=ImageDraw.Draw(im)
    for id,x,y,b,a,c,s,size in sample["rows"]:
        x,y,b,a,size=map(int,[x,y,b,a,size])
        if id.startswith("action"): continue
        if s:
            f=font(size)
            if d.textlength(s,font=f)>b:
                raise ValueError(("texto excede",key,id,s,size,b))
            d.text((x+b//2,y+a//2),s,fill="#"+c,font=f,anchor="mm",
                   stroke_width=max(1,size//14),stroke_fill="#100F22")
        else:
            block(d,x,y,round(b*.68) if id=="fill" else b,a,"#"+c)
    if name: im.save(out/(name+".png"))
# Falha se a geometria frontal for só uma recoloração.
masks=[]
for i in range(3):
    mask=Image.new("RGB",(64,64),"white")
    figure(mask,i,32,58,1,True)
    masks.append(mask.tobytes())
assert len(set(masks))==3, "Silhuetas repetidas"
gallery()
for key in data["samples"]:
    hud(key,{"844":"mobile","1280":"ps4","390":"portrait","390-pad":"controle-vertical"}.get(key))
