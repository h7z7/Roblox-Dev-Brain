from pathlib import Path
import unittest
import numpy as np
from PIL import Image
from tools.compare import compare, measure

ASSETS = Path(__file__).resolve().parents[1]/"assets/portal"


class Portal(unittest.TestCase):
    def test_region(self):
        a = measure(ASSETS/'Disco.png')
        b = measure(ASSETS/'Pulso.png', [0,0,256,256])
        self.assertFalse(compare(a,b)['proporcao_diverge'])
        self.assertTrue(compare(a,measure(ASSETS/'Pedra.png'))['proporcao_diverge'])
        self.assertAlmostEqual(a['p10_p50_p90'][1],b['p10_p50_p90'][1],delta=3)
        for region in [[0,0,1,1], [-1,0,1,1], [0,0,999,1]]:
            with self.assertRaises(ValueError):
                measure(ASSETS/'Disco.png',region)

    def test_pulse(self):
        with Image.open(ASSETS/'Pulso.png') as im:
            frames=np.asarray(im).reshape(4,256,4,256,4).transpose(0,2,1,3,4).reshape(16,256,256,4)
        self.assertEqual(len({a.tobytes() for a in frames}),16)
        self.assertFalse(frames[:,[0,-1],:,3].any())
        self.assertFalse(frames[:,:,[0,-1],3].any())
        y,x=np.mgrid[0:256,0:256]
        rim=np.hypot(y-127.5,x-127.5)>97
        self.assertTrue((frames[:,rim]==frames[0,rim]).all())
        self.assertTrue((frames[:,128,128,3]==255).all())
        delta=np.abs(np.diff(frames.astype(float),axis=0,append=frames[:1])).mean(axis=(1,2,3))
        self.assertGreater(delta.min(),1)
        self.assertLess(delta[-1],delta[:-1].max()*1.2)
