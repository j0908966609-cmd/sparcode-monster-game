"""Build/check the visual review from the actual fixed-position pixel layers."""
import hashlib
import html
import json
import numpy as np
from PIL import Image, ImageDraw


def variants(row):
    if row['prefix'].endswith('_lv'):
        return [row['prefix'] + str(i) for i in range(row['levels'])]
    if row['id'] == '收容所':
        return ['hub_shelter_shut', 'hub_shelter']
    return [row['prefix']]


def compose(images, layout, selected=None):
    selected = selected or {}
    canvas = images['hub_backdrop'].copy()
    for row in layout:
        name = selected.get(row['id'], variants(row)[-1])
        x, y = row['pos']; w, h = row['size']
        canvas.alpha_composite(images[name], (x - w // 2, y - h))
    return canvas


def create_review(images, layout, root, check):
    folder = root / 'review'
    artifacts = {}

    def save(name, value):
        path = folder / name
        if isinstance(value, Image.Image):
            if check:
                actual = Image.open(path).convert(value.mode)
                assert actual.size == value.size and actual.tobytes() == value.tobytes(), 'Review mismatch: ' + name
            else:
                value.save(path)
        elif check:
            assert path.read_text() == value, 'Review mismatch: ' + name
        else:
            path.write_text(value, encoding='utf-8')
        artifacts[name] = hashlib.sha256(path.read_bytes()).hexdigest()

    # A whole-scene composite for EVERY upgrade state, with other buildings maxed.
    # Also retain the local fixed-coordinate crop: isolated sprites hide overlaps.
    visibility = {}
    for row in layout:
        states = variants(row)
        w, h = row['size']; x, y = row['pos']
        bounds = (max(0, x-w//2-12), max(0, y-h-12), min(640, x+w//2+12), min(400, y+12))
        sheet = Image.new('RGB', (len(states)*360, 330), '#30343f')
        draw = ImageDraw.Draw(sheet)
        for i, name in enumerate(states):
            scene = compose(images, layout, {row['id']: name})
            save(name + '_scene.png', scene.resize((1280, 800), Image.Resampling.NEAREST))
            crop = scene.crop(bounds)
            scale = min(336 / crop.width, 282 / crop.height)
            crop = crop.resize((round(crop.width*scale), round(crop.height*scale)), Image.Resampling.NEAREST)
            sheet.paste(crop, (i*360+(360-crop.width)//2, 32))
            draw.text((i*360+12, 10), name, fill='white')
            draw.text((i*360+12, 312), 'Same position; other buildings at max', fill='#c8d4c8')

            mask = np.zeros((400, 640), dtype=bool)
            mask[y-h:y, x-w//2:x-w//2+w] = np.asarray(images[name])[:, :, 3] > 0
            total = int(mask.sum())
            for front in layout[layout.index(row)+1:]:
                fx, fy = front['pos']; fw, fh = front['size']
                mask[fy-fh:fy, fx-fw//2:fx-fw//2+fw] &= np.asarray(images[variants(front)[-1]])[:, :, 3] == 0
            visible = int(mask.sum())
            assert visible >= 20, name + ': not visible/clickable in the composed scene'
            visibility[name] = {'opaque_pixels': total, 'visible_pixels': visible, 'visible_percent': round(visible/total*100, 2)}
        if len(states) > 1:
            save(row['prefix'] + '_levels.png', sheet)

    # Shared roof/chimney anchor: opening the shelter must not move the building.
    roofs = []
    for name in ['hub_shelter_shut', 'hub_shelter']:
        a = np.asarray(images[name])[:, :, 3] > 0
        yy, xx = np.where(a)
        top = int(yy.min())
        roofs.append((top, int(np.where(a[top])[0].min()), int(np.where(a[top])[0].max())))
    assert roofs[0] == roofs[1], 'Shelter roof/chimney jumps on opening'
    visibility['shelter_roof_anchor'] = list(roofs[0])
    save('visibility_A.json', json.dumps(visibility, ensure_ascii=False, indent=2)+'\n')

    # Context around BOTH bridge crossings and the gate exit, at actual pixel scale.
    crops = [('gate', (15, 204, 155, 334)), ('bridges', (414, 238, 514, 389))]
    detail = Image.new('RGB', (1120, 690), '#30343f')
    d = ImageDraw.Draw(detail)
    for i, (label, box) in enumerate(crops):
        for j, kind in enumerate(['lv0', 'max']):
            choices = {r['id']: variants(r)[0] for r in layout} if kind == 'lv0' else {}
            crop = compose(images, layout, choices).crop(box).resize(((box[2]-box[0])*2, (box[3]-box[1])*2), Image.Resampling.NEAREST)
            px = j*560+i*285
            detail.paste(crop, (px+10, 48))
            d.text((px+10, 22), label+' / '+kind, fill='white')
    save('crossings.png', detail.crop((0, 0, 1120, 365)))

    overview = Image.new('RGB', (1200, ((len(images)+4)//5)*230), '#30343f')
    d = ImageDraw.Draw(overview)
    for i, (name, image) in enumerate(images.items()):
        im = image.copy(); im.thumbnail((220, 190), Image.Resampling.NEAREST)
        x = i%5*240; y = i//5*230
        overview.paste(im, (x+(240-im.width)//2, y+(190-im.height)//2), im)
        d.text((x+6, y+194), name, fill='white')
        d.text((x+6, y+212), f'{image.width}x{image.height}', fill='#b8d6bd')
    save('overview.png', overview)

    options = []
    panels = []
    for row in layout:
        states = variants(row)
        options.append('<label>'+row['id']+'<select data-id="'+row['id']+'">'+''.join(
            '<option value="'+name+'"'+(' selected' if name==states[-1] else '')+'>'+('未開放' if name.endswith('_shut') else '開放' if name=='hub_shelter' else 'Lv'+str(i) if len(states)>1 else row['id'])+'</option>'
            for i, name in enumerate(states))+'</select></label>')
        if len(states)>1:
            panels.append('<section><h2>'+row['id']+'：逐級同位置比較</h2><div class="wide"><img src="'+row['prefix']+'_levels.png" alt="'+row['id']+'全部等級組合"></div><p>'+''.join('<a href="'+name+'_scene.png">'+('未開放' if name.endswith('_shut') else '開放' if name=='hub_shelter' else 'Lv'+str(i))+' 全景</a> ' for i, name in enumerate(states))+'</p></section>')
    cards = ''.join('<article><h3>'+html.escape(name)+'</h3><img src="../pixel/'+name+'.png" alt="'+name+'"><p><a href="../source/'+name+'.png">生成原圖</a> · <a href="../pixel/'+name+'.png">像素 PNG</a></p></article>' for name in images)
    data = json.dumps(layout, ensure_ascii=False)
    page = '''<!doctype html>
<html lang="zh-Hant"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>王城 A 拆圖驗收</title>
<style>
*{box-sizing:border-box}body{background:#252a33;color:#e9ebef;font:16px/1.6 system-ui;margin:0}main{max-width:1328px;margin:auto;padding:24px}h1{font-size:28px}h2{font-size:21px;margin-top:32px}h3{font-size:16px;overflow-wrap:anywhere}a{color:#bbd9ca;margin-right:10px}img,canvas{image-rendering:pixelated;max-width:100%;height:auto}canvas{display:block;width:100%;background:#30343f}button,select{font:inherit;min-height:44px;background:#343e4b;color:#fff;border:1px solid #79828d;border-radius:3px;padding:6px 10px}button{cursor:pointer;margin:0 8px 8px 0}.controls{display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:10px;margin:16px 0}label{display:flex;flex-direction:column;gap:4px}select{width:100%}.wide{overflow:auto}.wide img{max-width:none;height:330px}.gallery{display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:16px}article{padding:12px;border:1px solid #59616d}article img{display:block;max-height:220px;margin:auto}footer{color:#929ba7;margin-top:32px;font-size:13px}details{margin:24px 0}summary{cursor:pointer;min-height:44px}@media(max-width:500px){main{padding:14px}h1{font-size:23px}.wide img{height:250px}}
</style></head><body><main>
<h1>王城 A：背景與建築拆圖驗收</h1><p>保留退紅夕陽與原位置表。A 素材待兩位成員驗收；B 動畫尚未開始，尚未換進遊戲。</p>
<p><a href="../pixel/preview_max.png">滿級 PNG</a><a href="../pixel/preview_lv0.png">全 Lv0 PNG</a><a href="驗收清單.md">驗收清單</a><a href="../source/hub_master_sunset.png">選定總圖</a></p>
<h2>切換等級看組合</h2><p>切換一棟建築時，其他建築維持目前選擇。請看屋頂是否跳動、岩壁是否消失，以及門口、道路和橋是否接得上。</p>
<button type="button" data-preset="max">全部滿級</button><button type="button" data-preset="lv0">全部 Lv0</button>
<div class="controls">'''+''.join(options)+'''</div><canvas id="scene" width="640" height="400" aria-label="固定位置王城組合"></canvas><p id="status" role="status">正在載入 23 張素材…</p>
<noscript><img src="../pixel/preview_max.png" alt="全滿級組合"></noscript>
<details><summary>完善前後比較</summary><p>上一輪交付（保留原檔）：</p><img src="../attempts/polish_A_before/preview_max.png" alt="完善前王城"><p>本輪修正版：</p><img src="../pixel/preview_max.png" alt="完善後王城"></details>
'''+''.join(panels)+'''<h2>城門出口與兩座橋</h2><p>左半是全 Lv0，右半是滿級。木橋保留在背景；東側橋頭有採石場的前景遮擋，請連同溪流和入口一起判斷。</p><img src="crossings.png" alt="城門和橋路銜接對照">
<h2>全部 23 張素材</h2><div class="gallery">'''+cards+'''</div><footer>Site by JeffreySha · 本頁只供美術驗收。</footer></main>
<script>
const layout='''+data+''';
const variants=r=>r.prefix.endsWith('_lv')?Array.from({length:r.levels},(_,i)=>r.prefix+i):r.id==='收容所'?['hub_shelter_shut','hub_shelter']:[r.prefix];
const files=['hub_backdrop',...layout.flatMap(variants)],images={},canvas=document.querySelector('canvas'),ctx=canvas.getContext('2d'),status=document.querySelector('#status');
ctx.imageSmoothingEnabled=false;
function draw(){ctx.clearRect(0,0,640,400);ctx.drawImage(images.hub_backdrop,0,0);for(const r of layout){const name=document.querySelector('select[data-id="'+r.id+'"]').value;ctx.drawImage(images[name],r.pos[0]-r.size[0]/2,r.pos[1]-r.size[1]);}status.textContent='23 張素材已載入；此為拆圖組合預覽，仍待成員驗收。';}
Promise.all(files.map(name=>new Promise((resolve,reject)=>{const im=new Image();im.onload=()=>{images[name]=im;resolve();};im.onerror=()=>reject(new Error(name));im.src='../pixel/'+name+'.png';}))).then(()=>{draw();document.querySelectorAll('select').forEach(e=>e.addEventListener('change',draw));document.querySelectorAll('[data-preset]').forEach(e=>e.addEventListener('click',()=>{for(const r of layout){const v=variants(r);document.querySelector('select[data-id="'+r.id+'"]').value=v[e.dataset.preset==='lv0'?0:v.length-1];}draw();}));}).catch(error=>{status.textContent='素材載入失敗：'+error.message;});
</script></body></html>
'''
    save('index.html', page)
    return artifacts
