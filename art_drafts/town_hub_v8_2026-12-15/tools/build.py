"""Build or independently reproduce Part A's 23 pixel assets and composites.

python3 art_drafts/town_hub_v8_2026-12-15/tools/build.py [--check]
Only reads existing converter/specs/layout; never edits game or old art assets.
"""
from pathlib import Path
import hashlib
import importlib.util
import json
import sys

import numpy as np
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parents[1]
REPO=ROOT.parents[1]
OLD=REPO/'art_drafts/town_hub_2026-12-12'
spec=importlib.util.spec_from_file_location('converter',ROOT.parent/'codex_convert.py')
cv=importlib.util.module_from_spec(spec)
spec.loader.exec_module(cv)
CHECK='--check' in sys.argv
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
plan=json.loads((ROOT/'plan_A.json').read_text())
sizes=cv.specs(OLD/'codex_town_hub.md')
layout=json.loads((OLD/'layout.json').read_text())
palette=ROOT/'palette_hub.json'
pal=cv.palette_img(palette)
colors=set(cv.palette_cols(palette))
assert len(cv.extra_palette_cols(palette))<=24

def names(row):
    if row['prefix'].endswith('_lv'):
        return [row['prefix']+str(i) for i in range(row['levels'])]
    if row['id']=='收容所':
        return ['hub_shelter_shut','hub_shelter']
    return [row['prefix']]

expected=['hub_backdrop']+[n for row in layout for n in names(row)]
assert len(expected)==len(set(expected))==23
assert set(expected)==set(sizes)=={item['name'] for item in plan['items']}
records={}
images={}
for folder in ['pixel','review']:
    if not CHECK:
        (ROOT/folder).mkdir(exist_ok=True)
for item in plan['items']:
    name=item['name']
    src=ROOT/'source'/(name+'.png')
    if not src.exists():
        if CHECK:
            raise AssertionError('Missing source: '+name)
        continue
    meta=json.loads(src.with_suffix('.json').read_text())
    assert meta['prompt']==item['prompt'],name+': actual prompt mismatch'
    assert meta['source_sha256']==sha(src),name+': source changed'
    assert meta['reference_sha256']==sha(ROOT/plan['reference']),name+': master changed'
    for edit in meta.get('edits',[]):
        assert sha(ROOT/edit['reference'])==edit['reference_sha256'],name+': edit input changed'
        assert edit['prompt'].strip(),name+': missing edit prompt'
    w,h,n=sizes[name]
    assert (w,h,n)==(item['width'],item['height'],1)
    image=cv.convert(src,w,h,n,name=='hub_backdrop',pal)
    cv.check(image,w,h,n,name=='hub_backdrop',colors)
    assert image.getbbox(),name+': empty output'
    if name!='hub_backdrop':
        assert np.any(np.asarray(image)[:,:,3]==0),name+': no transparency'
    out=ROOT/'pixel'/(name+'.png')
    if CHECK:
        assert Image.open(out).convert('RGBA').tobytes()==image.tobytes(),name+': cannot reproduce'
    else:
        image.save(out)
    images[name]=image
    records[name]=dict(size=list(image.size),source_sha256=sha(src),pixel_sha256=sha(out),prompt_sha256=hashlib.sha256(item['prompt'].encode()).hexdigest())

complete=len(images)==23
overlaps={}
if complete:
    for kind in ['lv0','max']:
        canvas=images['hub_backdrop'].copy()
        layers=[]
        for row in layout:
            name=names(row)[0 if kind=='lv0' else -1]
            image=images[name]
            w,h=row['size'];x,y=row['pos']
            assert image.size==(w,h),name
            assert 0<=x-w//2 and y-h>=0 and x+w//2<=640 and y<=400,name+': outside canvas'
            canvas.alpha_composite(image,(x-w//2,y-h))
            mask=np.zeros((400,640),dtype=bool)
            mask[y-h:y,x-w//2:x-w//2+w]=np.asarray(image)[:,:,3]>0
            layers.append((name,mask))
        overlaps[kind]=[{"a":a,"b":b,"pixels":int(np.sum(ma&mb))} for i,(a,ma) in enumerate(layers) for b,mb in layers[i+1:] if np.any(ma&mb)]
        preview=canvas.resize((1280,800),Image.Resampling.NEAREST)
        path=ROOT/'pixel'/('preview_'+kind+'.png')
        if CHECK:
            assert Image.open(path).convert('RGBA').tobytes()==preview.tobytes(),'Composite mismatch: '+kind
        else:
            preview.save(path)

manifest=dict(count=len(images),complete=complete,scope='A only; no animations or game integration',
              reference_sha256=sha(ROOT/plan['reference']),converter_sha256=sha(ROOT.parent/'codex_convert.py'),
              old_specs_sha256=sha(OLD/'codex_town_hub.md'),layout_sha256=sha(OLD/'layout.json'),
              palette_sha256=sha(palette),plan_sha256=sha(ROOT/'plan_A.json'),assets=records,overlaps=overlaps)
if CHECK:
    assert complete
    assert manifest==json.loads((ROOT/'manifest_A.json').read_text()),'Manifest mismatch'
    # Confirm original V2 defaults still reproduce existing static assets.
    v2=ROOT.parent/'codex_v2_2026-12-11'
    defaults=cv.specs()
    for name in ['well','barrels']:
        image=cv.convert(v2/'raw'/(name+'.png'),*defaults[name],False,cv.palette_img())
        assert image.tobytes()==Image.open(v2/'sprites'/(name+'.png')).convert('RGBA').tobytes(),'V2 changed: '+name
    print('PASS 23 assets: exact reproduction, dimensions, palette, binary alpha, sources, fixed layout, both composites; V2 defaults unchanged')
else:
    (ROOT/'manifest_A.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
    overview=Image.new('RGB',(1200,((len(images)+4)//5)*230),'#30343f');d=ImageDraw.Draw(overview)
    for i,(name,image) in enumerate(images.items()):
        im=image.copy();im.thumbnail((220,190),Image.Resampling.NEAREST)
        x=i%5*240;y=i//5*230
        overview.paste(im,(x+(240-im.width)//2,y+(190-im.height)//2),im)
        d.text((x+6,y+194),name,fill='white')
        d.text((x+6,y+212),f'{image.width}x{image.height}',fill='#b8d6bd')
    overview.save(ROOT/'review/overview.png')
    cards=[]
    for item in plan['items']:
        name=item['name']
        if name in images:
            cards.append(f'<article><h2>{name}</h2><img src="../pixel/{name}.png" alt="{name}"><p>{item["width"]}×{item["height"]}</p><a href="../source/{name}.png">生成原圖</a> · <a href="../pixel/{name}.png">像素 PNG</a></article>')
    (ROOT/'review/index.html').write_text('''<!doctype html><html lang="zh-Hant"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>王城 A 拆圖</title><style>body{background:#30343f;color:#eee;font:16px system-ui;margin:24px}img{image-rendering:pixelated;max-width:100%;height:auto}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:20px}article{border:1px solid #666;padding:16px}article img{max-width:100%;width:auto;max-height:300px}a{color:#a4cbb7}</style><h1>王城 A：背景與22張建築</h1><p>保留夕陽退紅總圖；動畫與遊戲接線尚未開始。</p><h2>全滿級</h2><img src="../pixel/preview_max.png" alt="全滿級組合"><h2>全Lv0</h2><img src="../pixel/preview_lv0.png" alt="全Lv0組合"><main>'''+''.join(cards)+'</main>',encoding='utf-8')
    print(f'{len(images)}/23 converted; composites {"built" if complete else "waiting for sources"}')
