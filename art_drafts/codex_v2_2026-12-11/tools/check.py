"""Validate V2 generated originals and converted sprites against partner prompts."""
import argparse,hashlib,json,re,sys,tempfile,contextlib,io
from pathlib import Path
import numpy as np
from PIL import Image

ROOT=Path(__file__).resolve().parent.parent
REPO=ROOT.parents[1]
sys.path.insert(0,str(REPO/'art_drafts'))
import codex_convert as converter

def require(ok,message):
    if not ok: raise ValueError(message)

def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()

def validate(root=ROOT,reproduce=False,partial=False):
    manifest=json.loads((root/'manifest.json').read_text())
    items=manifest['items']
    source=(REPO/manifest['source']).read_text()
    require(hashlib.sha256(source.encode()).hexdigest()==manifest['source_sha256'],'V2 prompt source changed')
    require(sha(REPO/manifest['pipeline'])==manifest['converter_sha256'],'Partner converter changed')
    parsed={m[1]:m[3] for m in re.finditer(r'^(\w+)｜([^\n]+)\n```\n(.*?)\n```',source,re.M|re.S)}
    expected={j['name'] for j in items}
    require(len(items)==209 and len(expected)==209 and set(parsed)==expected,'Prompt inventory mismatch')
    require(all(parsed[j['name']]==j['prompt'] for j in items),'Manifest differs from source prompt')
    specs=converter.specs()
    colors=set(converter.palette_cols())
    actual={p.stem for p in (root/'sprites').glob('*.png')}
    require(not actual-expected,'Unknown sprites: '+str(actual-expected))
    originals={p.stem for p in (root/'raw').glob('*.png')}
    records={p.stem for p in (root/'provenance').glob('*.json')}
    require(not originals-expected and not records-expected,'Unknown originals or provenance records')
    if not partial:
        require(actual==expected,'Missing sprites: '+str(expected-actual))
        require(originals==records==expected,'Original/provenance inventory incomplete')
    else:
        actual={name for name in actual if (root/'raw'/(name+'.png')).exists()
                and (root/'provenance'/(name+'.json')).exists()}
    seen={}
    total_frames=0
    for job in items:
        name=job['name']
        if name not in actual: continue
        w,h,n=specs[name]
        path=root/'sprites'/(name+'.png')
        raw=root/'raw'/(name+'.png')
        metadata=root/'provenance'/(name+'.json')
        require(raw.exists() and metadata.exists(),name+': missing original or provenance')
        meta=json.loads(metadata.read_text())
        require(meta['name']==name and meta['prompt']==job['prompt'],name+': wrong provenance')
        require(meta['raw_sha256']==sha(raw) and meta['pixel_sha256']==sha(path),name+': SHA256 mismatch')
        with Image.open(raw) as original:
            raw_size=original.size
            original.verify()
        require(list(raw_size)==meta['original_size'],name+': raw size mismatch')
        require(max(raw_size)>max(w,h),name+': not a high-resolution generation')
        with Image.open(path) as image:
            require(image.format=='PNG' and image.mode=='RGBA',name+': not RGBA PNG')
            require(image.size==(w*n,h)==(job['width'],job['height']),name+': wrong output dimensions')
            a=np.asarray(image)
            converter.check(image,w,h,n,(name.startswith('ground_') or name in {'road_dirt','river_v'}),colors)
            require(np.count_nonzero(a[...,3])>0,name+': blank output')
            if name.startswith('ground_') or name in {'road_dirt','river_v'}:
                require((a[...,3]==255).all(),name+': terrain should fill the canvas')
            else:
                require((a[...,3]==0).any(),name+': background did not become transparent')
            frames=[]
            for i in range(n):
                frame=image.crop((i*w,0,(i+1)*w,h))
                require(frame.getbbox() is not None,name+': blank frame '+str(i))
                frames.append(frame.tobytes())
            if n>1: require(len(set(frames))==n,name+': duplicated frames')
            signature=(image.size,hashlib.sha256(image.tobytes()).hexdigest())
            require(signature not in seen,name+': duplicates '+seen.get(signature,''))
            seen[signature]=name
        total_frames+=n
    if reproduce:
        # Exercise the same entry point as the documented CLI, including terrain classification.
        with tempfile.TemporaryDirectory() as tmp:
            with contextlib.redirect_stdout(io.StringIO()):
                converter.main(root/'raw',tmp)
            for name in actual:
                with Image.open(Path(tmp)/(name+'.png')) as rebuilt, Image.open(root/'sprites'/(name+'.png')) as saved:
                    require(rebuilt.tobytes()==saved.tobytes(),name+': pixels differ from converter CLI')
    return len(actual),total_frames,len(colors)

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--root',type=Path,default=ROOT)
    p.add_argument('--reproduce',action='store_true')
    p.add_argument('--partial',action='store_true',help='Inspect completed subset during generation only')
    a=p.parse_args()
    count,frames,colors=validate(a.root,a.reproduce,a.partial)
    print(('PARTIAL' if a.partial else 'PASS'),f'{count}/209 files; {frames} frames; shared {colors}-color palette; dimensions, alpha, original hashes and provenance verified.'+(' Reproduction passed.' if a.reproduce else ''))
