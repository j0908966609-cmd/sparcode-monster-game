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
from PIL import Image
from review import create_review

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
placement=json.loads((ROOT/'placement_A.json').read_text())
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
assert set(placement)<=set(expected)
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
        for ref in edit.get('references',[]):
            assert sha(ROOT/ref['reference'])==ref['reference_sha256'],name+': supporting edit input changed'
    w,h,n=sizes[name]
    assert (w,h,n)==(item['width'],item['height'],1)
    content_size=placement.get(name,{}).get('content_size',[w,h])
    assert 0<content_size[0]<=w and 0<content_size[1]<=h,name+': invalid content size'
    image=cv.convert(src,*content_size,n,name=='hub_backdrop',pal)
    if name in placement:
        dx,dy=placement[name]['offset']
        shifted=Image.new('RGBA',(w,h))
        shifted.alpha_composite(image,(dx,dy))
        assert np.count_nonzero(np.asarray(shifted)[:,:,3])==np.count_nonzero(np.asarray(image)[:,:,3]),name+': placement cropped opaque pixels'
        image=shifted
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
    records[name]=dict(size=list(image.size),source_sha256=sha(src),pixel_sha256=sha(out),prompt_sha256=hashlib.sha256(item['prompt'].encode()).hexdigest(),provenance_sha256=sha(src.with_suffix('.json')))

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
manifest['placement_sha256']=sha(ROOT/'placement_A.json')
if complete:
    manifest['review']=create_review(images,layout,ROOT,CHECK)
if CHECK:
    assert complete
    assert manifest==json.loads((ROOT/'manifest_A.json').read_text()),'Manifest mismatch'
    # Confirm original V2 defaults still reproduce existing static assets.
    v2=ROOT.parent/'codex_v2_2026-12-11'
    defaults=cv.specs()
    for name in ['well','barrels']:
        image=cv.convert(v2/'raw'/(name+'.png'),*defaults[name],False,cv.palette_img())
        assert image.tobytes()==Image.open(v2/'sprites'/(name+'.png')).convert('RGBA').tobytes(),'V2 changed: '+name
    print('PASS 23 assets: exact reproduction, dimensions, palette, binary alpha, all edit references, lossless placement, fixed layout, both composites, 22 state previews and visibility, shelter anchor; V2 defaults unchanged')
else:
    (ROOT/'manifest_A.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
    print(f'{len(images)}/23 converted; composites {"built" if complete else "waiting for sources"}')
