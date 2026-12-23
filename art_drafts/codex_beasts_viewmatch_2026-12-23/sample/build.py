"""Build/check the single static candidate; never generates more art.

python3 art_drafts/codex_beasts_viewmatch_2026-12-23/sample/build.py [--check]
"""
from pathlib import Path
import hashlib
import importlib.util
import json
import sys
import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
CHECK = '--check' in sys.argv
spec = importlib.util.spec_from_file_location('converter', HERE.parents[1]/'codex_convert.py')
cv = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cv)
raw = HERE/'source/beast_mammoth.png'
pixel = cv.convert(raw, 256, 192, 1, False, cv.palette_img())
cv.check(pixel, 256, 192, 1, False, set(cv.palette_cols()))
assert pixel.getbbox() is not None
zoom = pixel.resize((768, 576), Image.Resampling.NEAREST)
assert np.array_equal(np.asarray(zoom), np.repeat(np.repeat(np.asarray(pixel),3,0),3,1))
for p, image in [(HERE/'pixel/beast_mammoth.png',pixel),(HERE/'preview/beast_mammoth_3x.png',zoom)]:
    if CHECK:
        old = Image.open(p).convert('RGBA')
        assert old.size == image.size and old.tobytes() == image.tobytes(), f'Not reproducible: {p}'
    else:
        p.parent.mkdir(parents=True,exist_ok=True)
        image.save(p)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
report={'candidate_count':1,'frames':1,'native_size':[256,192],'zoom':3,
        'alpha_values':sorted(int(v) for v in np.unique(np.asarray(pixel)[:,:,3])),
        'source_sha256':sha(raw),'pixel_sha256':sha(HERE/'pixel/beast_mammoth.png'),
        'prompt_sha256':sha(HERE.parent/'prompts/mammoth_road_sample.txt'),
        'game_reference_sha256':sha(HERE.parent/'reference/game_road_guide.png'),
        'tool':'image_gen.imagegen','angle_acceptance':'pending_user_review',
        'animation':'blocked_until_angle_accepted','remaining_beasts':'blocked_until_angle_accepted',
        'game_integration':'not_started'}
text=json.dumps(report,ensure_ascii=False,indent=2)+'\n'
if CHECK:
    assert (HERE/'checks.json').read_text()==text
else:
    (HERE/'checks.json').write_text(text)
print('PASS: 1 static sample, 256x192, binary alpha, shared palette, exact 3x nearest enlargement, reproducible. Angle awaits user.')
