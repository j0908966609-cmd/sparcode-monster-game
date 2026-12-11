"""Build an offline searchable gallery and contact sheets from V2 pixel sprites."""
from pathlib import Path
import html,json,math
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parent.parent
items=json.loads((ROOT/'manifest.json').read_text())['items']
review=ROOT/'review';review.mkdir(exist_ok=True)
ready=[j for j in items if (ROOT/'sprites'/(j['name']+'.png')).exists()]
cards=[]
for j in ready:
    n=j['name'];fw=j['width']//j['frames'];h=j['height'];z=2 if fw<=80 and h<=96 else 1
    animation=''
    if j['frames']>1 and not n.startswith(('town_','ground_')):
        start=fw if n.startswith('hero_') else 0
        animation=f'<div class="animated" style="width:{fw*z}px;height:{h*z}px;background-image:url(../sprites/{n}.png);background-size:{j["width"]*z}px {h*z}px;--start:{-start*z}px;--end:{-(start+4*fw)*z}px"></div>'
    cards.append(f'<article><h2>{html.escape(n)}</h2><p>{html.escape(j["description"])}</p><div class="strip"><img loading="lazy" src="../sprites/{n}.png" width="{j["width"]*z}" height="{h*z}" alt="{n}"></div>{animation}<a href="../raw/{n}.png">生成原圖</a> · <a href="../sprites/{n}.png">像素 PNG</a></article>')
page='''<!doctype html><html lang="zh-Hant"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Codex V2 素材</title><style>
body{font:14px system-ui;margin:24px;background:#25242c;color:#e0d2b1}header{max-width:900px}input{padding:12px;width:min(90%,520px);margin:16px 0}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(330px,1fr));gap:16px}article{border:1px solid #5e5367;padding:16px;min-width:0}h2{font-size:16px}p{overflow-wrap:anywhere;color:#bdb499}.strip{overflow:auto;padding:12px;background:#35373f}img,.animated{image-rendering:pixelated}.animated{margin:16px 0;animation:walk .7s steps(4) infinite}a{color:#86baa6}@keyframes walk{from{background-position-x:var(--start)}to{background-position-x:var(--end)}}
</style><header><h1>Codex V2：一般插圖 → 專案轉像素</h1><p>使用夥伴的 V2 提示詞和原版 codex_convert.py。每種物件按指定尺寸轉換，共用 95 色、二值透明度。點「生成原圖」可看洋紅背景插圖，並與縮圖比較。人物下方為動作播放；王城橫排為三個等級。</p><p>素材包與遊戲接線是兩個步驟；此頁展示生成與轉換結果，不表示已替換遊戲畫面。</p><input id="q" type="search" placeholder="搜尋名稱或描述" aria-label="搜尋素材"><p id="count">'''+str(len(ready))+''' / 209</p></header><main>'''+''.join(cards)+'''</main><script>const cards=[...document.querySelectorAll('article')];document.querySelector('#q').addEventListener('input',e=>{const q=e.target.value.toLowerCase();let n=0;cards.forEach(c=>{c.hidden=!c.textContent.toLowerCase().includes(q);if(!c.hidden)n++});document.querySelector('#count').textContent=`${n} / 209`})</script></html>'''
(review/'index.html').write_text(page)
for offset in range(0,len(ready),30):
    batch=ready[offset:offset+30];image=Image.new('RGB',(1200,math.ceil(len(batch)/6)*210),'#35373f');d=ImageDraw.Draw(image)
    for i,j in enumerate(batch):
        fw=j['width']//j['frames'];h=j['height'];im=Image.open(ROOT/'sprites'/(j['name']+'.png')).crop((0,0,fw,h))
        if fw<=64 and h<=64:im=im.resize((fw*2,h*2),Image.Resampling.NEAREST)
        x,y=i%6*200,i//6*210
        image.paste(im,(x+(200-im.width)//2,y+5),im)
        d.text((x+5,y+162),j['name'],fill='#e0d2b1')
        d.text((x+5,y+179),f'{j["width"]}x{h} / {j["frames"]} frame(s)',fill='#86baa6')
    image.save(review/f'contact_{offset//30+1:02d}.png')
print('Review:',len(ready),'of 209; gallery and contact sheets written')
