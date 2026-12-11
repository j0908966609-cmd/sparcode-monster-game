"""Regression tests for actual V2 terrain and sprite-sheet conversion failures."""
from pathlib import Path
import contextlib,io,json,subprocess,sys,tempfile,unittest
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

    def test_cli_custom_prompt_backdrop_and_extra_color(self):
        """An alternate-sized backdrop keeps magenta pixels opaque and new dusk hues."""
        dusk = (71,19,33)
        self.assertNotIn(dusk,c.palette_cols())
        with tempfile.TemporaryDirectory() as tmp:
            tmp=Path(tmp)
            source=tmp/'raw';source.mkdir();out=tmp/'pixel'
            prompts=tmp/'town.md'
            prompts.write_text('hub_backdrop｜王城背景｜轉成 8×4 像素｜2:1\n',encoding='utf-8')
            palette=tmp/'palette.json'
            palette.write_text(json.dumps({'colors':['#471321']}),encoding='utf-8')
            image=Image.new('RGB',(16,8),(255,0,255))
            image.paste(dusk,(8,0,16,8));image.save(source/'hub_backdrop.png')
            result=subprocess.run([sys.executable,str(Path(c.__file__).resolve()),str(source),str(out),
                '--prompts',str(prompts),'--extra-palette',str(palette)],capture_output=True,text=True)
            self.assertEqual(result.returncode,0,result.stderr)
            with Image.open(out/'hub_backdrop.png') as converted:
                self.assertEqual(converted.size,(8,4))
                self.assertEqual(set(converted.getchannel('A').get_flattened_data()),{255})
                self.assertEqual(converted.getpixel((6,2)),dusk+(255,))
                c.check(converted,8,4,1,True,set(c.palette_cols(palette)))

    def test_custom_specs_and_both_extra_palette_formats(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp=Path(tmp)
            prompts=tmp/'town.md'
            prompts.write_text('hub_master｜總圖｜不轉，只給人看｜16:10\n'
                'hub_wall_lv0｜城牆｜轉成 256×72 像素｜32:9\n'
                'test_levels｜等級｜轉成 30×12（3 格）像素｜5:2\n',encoding='utf-8')
            self.assertEqual(c.specs(prompts),{'hub_wall_lv0':(256,72,1),'test_levels':(10,12,3)})
            self.assertEqual(len(c.specs()),209)
            for shape in (['#471321','#ad5F36'],{'colors':['#471321','#ad5F36']}):
                palette=tmp/'palette.json'
                palette.write_text(json.dumps(shape),encoding='utf-8')
                self.assertEqual(c.extra_palette_cols(palette),[(71,19,33),(173,95,54)])
                self.assertEqual(set(c.palette_cols(palette)),set(c.palette_cols())|{(71,19,33),(173,95,54)})

    def test_rejects_invalid_extra_palettes(self):
        invalid=[{},'not a palette',{'colors':'#471321'},['#123'],['#12345678'],[42],
                 [f'#{n:06x}' for n in range(25)]]
        with tempfile.TemporaryDirectory() as tmp:
            palette=Path(tmp)/'palette.json'
            for value in invalid:
                with self.subTest(value=value):
                    palette.write_text(json.dumps(value),encoding='utf-8')
                    with self.assertRaises(ValueError):c.palette_img(palette)

if __name__=='__main__':unittest.main()
