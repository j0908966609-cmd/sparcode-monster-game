"""把 Godot 匯出的網頁版（build/web）包成一個 HTML 檔，雙擊就能在瀏覽器玩。

Godot 網頁版原本要放在網頁伺服器上（瀏覽器不准 file:// 的網頁去讀旁邊的 .wasm、.pck）。
這裡把 .wasm、.pck 壓縮後直接嵌進 HTML，執行時攔下 Godot 讀檔的請求、從嵌入的資料拿，
所以不需要伺服器，也不用把遊戲放到網路上。匯出時要關掉多執行緒（export_presets.cfg 的
variant/thread_support=false），否則瀏覽器會要求伺服器送特別的標頭。

用法：
    python3 .github/scripts/bundle_play.py build/web 試玩.html "版本說明"
"""

import base64
import gzip
import html
import os
import sys


def read(path, mode="r"):
    with open(path, mode, **({} if "b" in mode else {"encoding": "utf-8"})) as f:
        return f.read()


def b64(data):
    return base64.b64encode(data).decode()


def script_safe(text):
    # 內嵌在 <script> 裡時，字串中的 "</script" 會提早結束標籤
    return text.replace("</script", "<\\/script")


def bundle(src, label):
    page = read(os.path.join(src, "index.html"))
    files = {}
    for name in sorted(os.listdir(src)):
        if name.endswith((".wasm", ".pck")):
            files[name] = b64(gzip.compress(read(os.path.join(src, name), "rb"), 9))
    worklets = {name: b64(read(os.path.join(src, name), "rb"))
                for name in sorted(os.listdir(src)) if name.endswith(".worklet.js")}

    loader = """
(function () {
  // 太舊的瀏覽器不能解壓縮: 記下來, 載入畫面 (web/shell.html) 會用中文說明
  if (typeof DecompressionStream === "undefined") window.BEAST_MISSING = ["DecompressionStream"];
  // 嵌入的遊戲檔：Godot 要讀 index.wasm、index.pck 時，改從這裡解壓縮給它
  const FILES = %s;
  const WORKLETS = %s;
  const realFetch = window.fetch.bind(window);
  window.fetch = function (input, init) {
    const url = typeof input === "string" ? input : input.url;
    const name = Object.keys(FILES).find((n) => url === n || url.endsWith("/" + n));
    if (!name) return realFetch(input, init);
    return realFetch("data:application/octet-stream;base64," + FILES[name]).then(function (r) {
      const body = r.body.pipeThrough(new DecompressionStream("gzip"));
      const type = name.endsWith(".wasm") ? "application/wasm" : "application/octet-stream";
      return new Response(body, { headers: { "Content-Type": type } });
    });
  };
  // 聲音用的 worklet 也是另外的檔案，換成內嵌的內容
  if (window.AudioWorklet) {
    const realAdd = AudioWorklet.prototype.addModule;
    AudioWorklet.prototype.addModule = function (url, options) {
      const name = Object.keys(WORKLETS).find((n) => String(url).endsWith(n));
      if (!name) return realAdd.call(this, url, options);
      // file:// 的網頁不能用 blob: 載入 worklet，改用 data: 網址
      return realAdd.call(this, "data:text/javascript;base64," + WORKLETS[name], options);
    };
  }
})();
""" % (script_safe(json_dumps(files)), script_safe(json_dumps(worklets)))

    engine = script_safe(read(os.path.join(src, "index.js")))
    tag = '<script src="index.js"></script>'
    if tag not in page:
        sys.exit("找不到 index.js 的 <script>，Godot 的匯出格式可能改了")
    page = page.replace(tag, f"<script>{loader}</script>\n<script>{engine}</script>")

    # 圖片（載入畫面、分頁圖示）也直接嵌進去
    for name in sorted(os.listdir(src)):
        if name.endswith(".png") and f'"{name}"' in page:
            page = page.replace(f'"{name}"', f'"data:image/png;base64,{b64(read(os.path.join(src, name), "rb"))}"')
    page = page.replace('<link rel="manifest" href="index.manifest.json">', "")

    # 載入畫面右下角也寫上是哪一版 (web/shell.html 留的位置)
    page = page.replace('<div id="build"></div>', f'<div id="build">版本 {html.escape(label)}</div>')

    title_start = page.index("<title>") + len("<title>")
    title_end = page.index("</title>")
    page = page[:title_start] + html.escape(f"巨獸背上 試玩｜{label}") + page[title_end:]
    return page


def json_dumps(obj):
    import json
    return json.dumps(obj, ensure_ascii=False)


if __name__ == "__main__":
    src, out = sys.argv[1], sys.argv[2]
    label = sys.argv[3] if len(sys.argv) > 3 else ""
    with open(out, "w", encoding="utf-8") as f:
        f.write(bundle(src, label))
    print(f"wrote {out} ({os.path.getsize(out) / 1e6:.1f} MB)")
