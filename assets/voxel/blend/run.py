# blender --background --factory-startup --python-exit-code 1 --python blend.py -- 輸出資料夾 名字:格 名字:格 …
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import things
a = sys.argv[sys.argv.index('--') + 1:]
for job in a[1:]:
    t = time.time(); name, k = job.split(':'); things.shot(name, int(k), os.path.abspath(f'{a[0]}/{name}_{k}')); print('拍好', job, round(time.time() - t, 1), flush=True)
