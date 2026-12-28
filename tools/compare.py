"""Descreve duas regiões de captura sem enviar, alterar ou redimensionar as imagens."""
import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image


def measure(file, rect=None):
    with Image.open(file) as img:
        width, height = img.size
        x,y,w,h = rect or (0,0,width,height)
        if min(x,y)<0 or min(w,h)<=0 or x+w>width or y+h>height:
            raise ValueError(f"Área fora da captura {width}×{height}")
        # Imagens transparentes só contam onde alfa >= 50%.
        region = np.asarray(img.convert('RGBA'))[y:y+h,x:x+w]
        rgb = region[region[:,:,3]>=128, :3].astype(np.float32)
    if len(rgb)==0:
        raise ValueError("Área inteiramente transparente")
    r,g,b = rgb.T
    # Aproximação Y' em valores de exibição (8 bits), não mede luz física.
    brightness = .2126*r+.7152*g+.0722*b
    return {
        "tela":[width,height], "area":[x,y,w,h], "pixels":len(rgb),
        "p10_p50_p90":[round(float(v),1) for v in np.percentile(brightness,[10,50,90])],
        "vermelho_dominante_pct":round(100*float(np.mean((r>=110)&(r>=1.5*g)&(r>=1.5*b))),2),
        "altas_luzes_pct":round(100*float(np.mean(brightness>=245)),2),
    }


def compare(a,b):
    _,_,w,h = a["area"]
    _,_,u,v = b["area"]
    ratio = max(w*v,h*u) / min(w*v,h*u)
    return {"a":a,"b":b,"proporcao_diverge":ratio>1.05,
            "aviso":"Confirme câmera, área equivalente, pose e fase. Sem nota automática."}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    for key in ("a","b"):
        p.add_argument(key, type=Path)
        p.add_argument("--area-"+key, type=int, nargs=4, metavar=("X","Y","L","A"))
    args = p.parse_args()
    try:
        report = compare(measure(args.a,args.area_a),measure(args.b,args.area_b))
        print(json.dumps(report,ensure_ascii=False,indent=2))
    except (ValueError, OSError) as exc:
        p.error(str(exc))


if __name__=="__main__":
    main()
