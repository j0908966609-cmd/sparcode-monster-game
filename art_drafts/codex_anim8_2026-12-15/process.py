"""Convert saved image_gen originals with the unmodified project converter.

Run from repo root: .venv-art/bin/python art_drafts/codex_anim8_2026-12-15/process.py
Use --check to validate and reproduce without writing deliverables.
"""
from pathlib import Path
import hashlib
import html
import importlib.util
import json
import shutil
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
spec = importlib.util.spec_from_file_location('converter', HERE.parent / 'codex_convert.py')
cv = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cv)
CHECK = '--check' in sys.argv
plan = json.loads((HERE / 'plan.json').read_text())
receipts = json.loads((HERE / 'generation.json').read_text())
sizes = cv.specs(REPO / plan['source'])
pal, colors = cv.palette_img(), set(cv.palette_cols())
sha = lambda path: hashlib.sha256(Path(path).read_bytes()).hexdigest()
items = []
cards = []
for folder in ['source', 'aligned', 'pixel', 'preview', 'prompts', 'provenance']:
    (HERE / folder).mkdir(exist_ok=True)

def align_hero(source, count):
    """Separate whole silhouettes before slicing; wide prone feet can cross columns.

    Preserve generated pixels and pose order, only pad/reposition complete figures.
    Never synthesize poses or interpolate frames.
    """
    rgb = np.asarray(Image.open(source).convert('RGB'))
    fg = ~cv.magenta(rgb.astype(int))
    labels, _ = ndimage.label(fg)
    areas = np.bincount(labels.ravel()); areas[0] = 0
    anchors = list(np.argsort(areas)[-count:])
    assert min(areas[anchors]) > np.median(areas[anchors])*.25, 'Could not isolate full hero poses'
    bounds = ndimage.find_objects(labels)
    centers = {i:(bounds[i-1][1].start+bounds[i-1][1].stop)/2 for i in anchors}
    anchors.sort(key=lambda i:centers[i])
    groups = {i:[i] for i in anchors}
    for i in np.flatnonzero(areas):
        if i in groups:
            continue
        b=bounds[i-1]
        x=(b[1].start+b[1].stop)/2
        groups[min(anchors,key=lambda anchor:abs(centers[anchor]-x))].append(i)
    figures=[]
    for anchor in anchors:
        mask=np.isin(labels,groups[anchor]);ys,xs=np.where(mask)
        x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1
        figure=np.full((y1-y0,x1-x0,3),(255,0,255),dtype=np.uint8)
        mask=mask[y0:y1,x0:x1]
        figure[mask]=rgb[y0:y1,x0:x1][mask]
        figures.append(figure)
    width=max(f.shape[1] for f in figures)+24
    height=max(f.shape[0] for f in figures)+24
    sheet=np.full((height,width*count,3),(255,0,255),dtype=np.uint8)
    for i,f in enumerate(figures):
        x=i*width+(width-f.shape[1])//2;y=height-12-f.shape[0]
        sheet[y:y+f.shape[0],x:x+f.shape[1]]=f
    return Image.fromarray(sheet)

for item in plan['items']:
    name = item['name']
    if name not in receipts:
        if CHECK:
            raise AssertionError('Missing generation: ' + name)
        continue
    receipt = receipts[name]
    assert item['prompt'] in receipt['actual_prompt'], name + ': source prompt missing'
    source = HERE / 'source' / (name + '.png')
    if not CHECK and not source.exists():
        shutil.copy2(receipt['tool_path'], source)
    fw, fh, count = sizes[name]
    convert_source=source
    if name.startswith('hero_'):
        aligned=align_hero(source,count)
        convert_source=HERE/'aligned'/(name+'.png')
        if CHECK:
            assert Image.open(convert_source).tobytes()==aligned.tobytes(), name+': alignment reproduction failed'
        else:
            aligned.save(convert_source)
    image = cv.convert(convert_source, fw, fh, count, False, pal)
    cv.check(image, fw, fh, count, False, colors)
    frames = [image.crop((i*fw, 0, (i+1)*fw, fh)) for i in range(count)]
    assert all(f.getbbox() for f in frames), name + ': empty frame'
    assert len({f.tobytes() for f in frames}) == count, name + ': duplicated frame'
    dest = HERE / 'pixel' / (name + '.png')
    if CHECK:
        assert Image.open(dest).convert('RGBA').tobytes() == image.tobytes(), name + ': reproduction failed'
    else:
        image.save(dest)
        (HERE / 'prompts' / (name + '.txt')).write_text(receipt['actual_prompt'], encoding='utf-8')
    a = np.asarray(image)
    spans = [list(f.getbbox()) for f in frames]
    walk = frames[1:9] if name.startswith('hero_') else frames
    diffs = [int(np.any(np.asarray(walk[i]) != np.asarray(walk[(i+1)%len(walk)]), axis=2).sum()) for i in range(len(walk))]
    record = dict(name=name, width=fw*count, height=fh, frames=count,
                  source_sha256=sha(source), pixel_sha256=sha(dest),
                  source_size=list(Image.open(source).size), frame_bounds=spans,
                  cycle_changed_pixels=diffs, tool='OpenAI image_gen',
                  actual_prompt=receipt['actual_prompt'], tool_path=receipt['tool_path'],
                  reference=receipt.get('reference'))
    if receipt.get('reference'):
        record['reference_sha256'] = sha(REPO / receipt['reference'])
    if CHECK:
        assert json.loads((HERE/'provenance'/(name+'.json')).read_text())==record, name+': provenance mismatch'
        assert (HERE/'prompts'/(name+'.txt')).read_text()==receipt['actual_prompt'], name+': prompt mismatch'
    items.append(record)
    if not CHECK:
        (HERE / 'provenance' / (name + '.json')).write_text(json.dumps(record, ensure_ascii=False, indent=2)+'\n')
        z = 4 if fh <= 64 else 3
        previews = []
        for frame in walk:
            bg = Image.new('RGBA', frame.size, '#30343f')
            bg.alpha_composite(frame)
            previews.append(bg.convert('RGB').resize((fw*z,fh*z),Image.Resampling.NEAREST))
        previews[0].save(HERE/'preview'/(name+'.gif'), save_all=True, append_images=previews[1:], duration=100 if name.startswith(('hero_', 'npc_')) else 120, loop=0, disposal=2)
        strip=image.resize((image.width*3,image.height*3),Image.Resampling.NEAREST)
        strip.save(HERE/'preview'/(name+'_sheet.png'))
        cards.append(f'<article><h2>{html.escape(name)}</h2><p>{html.escape(item["label"])}</p><img src="{name}.gif" alt="循環動畫"><div><img src="{name}_sheet.png" alt="全部幀"></div><a href="../source/{name}.png">生成原圖</a> · <a href="../pixel/{name}.png">像素 PNG</a></article>')

manifest = dict(source=plan['source'], source_sha256=sha(REPO/plan['source']),
                converter_sha256=sha(HERE.parent/'codex_convert.py'),
                item_count=len(items), total_frames=sum(i['frames'] for i in items), items=items)
if CHECK:
    saved=json.loads((HERE/'manifest.json').read_text())
    assert manifest == saved, 'manifest mismatch'
    assert len(items)==29 and manifest['total_frames']==236
else:
    (HERE/'manifest.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2)+'\n')
    (HERE/'preview/index.html').write_text('''<!doctype html><html lang="zh-Hant"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>八格動作與油燈</title><style>body{background:#252932;color:#eee;font:16px system-ui;margin:24px}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(360px,1fr));gap:24px}article{border:1px solid #555;padding:16px;min-width:0}article div{overflow:auto}img{image-rendering:pixelated}a{color:#a4d7c1}p{color:#bbb}</style><h1>八格動作與油燈</h1><p>英雄：站、走8格、倒地；其他角色與敵人8格；油燈4格。此包尚未接進遊戲。每張上方播放走路循環，下方是完整圖條。</p><main>'''+''.join(cards)+'</main>',encoding='utf-8')
    overview=Image.new('RGB',(1200,((len(items)+5)//6)*210),'#30343f');d=ImageDraw.Draw(overview)
    for index,item in enumerate(items):
        im=Image.open(HERE/'pixel'/(item['name']+'.png'));fw=im.width//item['frames']
        im=im.crop((0,0,fw,im.height)); z=max(1,min(4,160//max(im.size)))
        im=im.resize((im.width*z,im.height*z),Image.Resampling.NEAREST)
        x=index%6*200;y=index//6*210
        overview.paste(im,(x+(200-im.width)//2,y+(170-im.height)//2),im)
        d.text((x+8,y+175),item['name'],fill='white')
        d.text((x+8,y+192),str(item['frames'])+' frames',fill='#9dcdb9')
    overview.save(HERE/'preview/overview.png')
print(f'{len(items)}/29 assets; {manifest["total_frames"]}/236 frames; dimensions, palette, binary alpha, nonempty/distinct frames and '+('exact reproduction PASS' if CHECK else 'previews built'))
