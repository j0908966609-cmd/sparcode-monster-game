"""Regression tests for actual V2 terrain and sprite-sheet conversion failures."""
from pathlib import Path
import contextlib,io,sys,tempfile,unittest
import numpy as np
from PIL import Image
sys.path.insert(0,str(Path(__file__).resolve().parents[2]))
import codex_convert as c

class ConversionTests(unittest.TestCase):
    def test_uneven_gutters_do_not_leak_neighbor_buildings(self):
        a=np.full((160,600,3),(255,0,255),dtype=np.uint8)
        colors=[(164,90,76),(82,100,71),(96,125,146)]
        a[40:121,20:131]=colors[0]
        a[20:121,170:341]=colors[1]
        a[10:121,390:581]=colors[2]
        with tempfile.TemporaryDirectory() as tmp:
            source=Path(tmp)/'levels.png';Image.fromarray(a).save(source)
            result=np.asarray(c.convert(source,32,32,3,False,c.palette_img()))
        for i,color in enumerate(colors):
            frame=result[:,i*32:(i+1)*32]
            used={tuple(p) for p in frame[frame[...,3]>0,:3]}
            self.assertEqual(used,{color},f'Level {i+1} contains a neighboring building')

    def test_cli_keeps_road_and_river_completely_opaque(self):
        with tempfile.TemporaryDirectory() as tmp:
            source=Path(tmp)/'raw';source.mkdir();out=Path(tmp)/'sprites'
            Image.new('RGB',(180,60),(82,100,71)).save(source/'road_dirt.png')
            Image.new('RGB',(60,180),(96,125,146)).save(source/'river_v.png')
            with contextlib.redirect_stdout(io.StringIO()):c.main(source,out)
            for name,size in [('road_dirt',(32,64)),('river_v',(96,32))]:
                with Image.open(out/(name+'.png')) as image:
                    self.assertEqual(image.size,size)
                    self.assertEqual(set(image.getchannel('A').get_flattened_data()),{255})

if __name__=='__main__':unittest.main()
