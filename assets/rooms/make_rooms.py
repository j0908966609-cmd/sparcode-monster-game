"""王城每間屋子的室內圖和音樂: 把生成的原檔做成遊戲用的檔案。

用法: python make_rooms.py 圖的資料夾 音樂的資料夾
圖: <資料夾>/<名字>/out.png -> assets/rooms/<名字>.png (640x400、96 色)
音樂: <資料夾>/<名字>.mp3 -> assets/music/room_<名字>.ogg (尾巴和開頭交叉淡接, 音量調成一樣)
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf
from PIL import Image

HERE = Path(__file__).parent
NAMES = ["tavern", "smith", "shelter", "gate", "workshop", "wall", "lumber", "quarry"]
LAP = 2.5  # 頭尾重疊幾秒
QUIET = {"shelter": 0.75, "wall": 0.8}  # 收容所、城牆本來就是安靜的曲子
LOUD = 0.12  # 平均音量 (RMS)


def picture(src, name):
    im = Image.open(src / name / "out.png").convert("RGB")
    w = min(im.width, im.height * 8 // 5)
    im = im.crop(((im.width - w) // 2, 0, (im.width - w) // 2 + w, w * 5 // 8))
    im = im.resize((640, 400), Image.BOX).quantize(96, dither=Image.Dither.NONE)
    im.save(HERE / f"{name}.png", optimize=True)


def song(src, name):
    y, rate = sf.read(src / f"{name}.mp3")
    step = rate // 10
    level = np.array([np.sqrt((y[i:i + step] ** 2).mean()) for i in range(0, len(y) - step, step)])
    on = np.where(level > np.median(level) * 0.4)[0]  # 開頭的空白、結尾淡掉的部分不要
    y = y[on[0] * step:(on[-1] + 1) * step]
    n = int(LAP * rate)
    turn = np.linspace(0, np.pi / 2, n)[:, None]
    lap = y[-n:] * np.cos(turn) + y[:n] * np.sin(turn)
    y = np.concatenate([lap, y[n:-n]])
    y *= LOUD * QUIET.get(name, 1.0) / np.sqrt((y ** 2).mean())
    y = np.tanh(y / 0.9) * 0.9  # 太大聲的尖峰壓圓
    with sf.SoundFile(HERE.parent / "music" / f"room_{name}.ogg", "w", rate, 2, format="OGG", subtype="VORBIS") as f:
        for i in range(0, len(y), rate):  # 一次寫太長 libsndfile 會當掉
            f.write(y[i:i + rate])
    print(name, "%.1f 秒" % (len(y) / rate), "最大 %.2f" % np.abs(y).max())


for name in NAMES:
    picture(Path(sys.argv[1]), name)
    song(Path(sys.argv[2]), name)
