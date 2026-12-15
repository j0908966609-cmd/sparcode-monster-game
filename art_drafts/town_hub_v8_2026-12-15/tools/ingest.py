"""Record a completed native image_gen tool result without altering its pixels."""
from pathlib import Path
import hashlib
import json
import shutil
import sys
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
plan=json.loads((ROOT/'plan_A.json').read_text())
items={i['name']:i for i in plan['items']}
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
for name,tool_path in zip(sys.argv[1::2],sys.argv[2::2]):
    item=items[name]
    dest=ROOT/'source'/(name+'.png')
    if dest.exists() and sha(dest)!=sha(tool_path):
        raise ValueError('Preserve previous attempt before replacement: '+name)
    shutil.copy2(tool_path,dest)
    record=dict(name=name,tool='OpenAI image_gen (built-in)',tool_path=tool_path,
                prompt=item['prompt'],reference=plan['reference'],
                reference_sha256=sha(ROOT/plan['reference']),
                source_sha256=sha(dest),source_size=list(Image.open(dest).size),
                target_size=[item['width'],item['height']],part='A')
    dest.with_suffix('.json').write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n')
    print('Recorded',name)
