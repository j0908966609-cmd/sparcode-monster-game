"""產生「開發進度」網頁 (一個自己就能打開的 HTML 檔)。

GitHub 上由 .github/workflows/dashboard.yml 在有人推送、開 PR、合併時執行，
把網頁存到 dashboard 分支。成員雙擊 看進度.command / 看進度.cmd 打開。
只用 Python 標準函式庫和 GitHub Actions 內建的 gh 指令。

本機試跑：
    python3 .github/scripts/dashboard.py --out 進度.html
"""

import html
import json
import os
import re
import subprocess
import sys
import time
from datetime import datetime, timedelta, timezone

TAIPEI = timezone(timedelta(hours=8))
HISTORY_SHOWN = 30  # 時間線上列幾次合併

# GitHub 帳號 -> 網頁上顯示的稱呼 (和 docs/立案/立案結論.md 一致)
MEMBERS = {"jefferysha0627": "成員一", "j0908966609-cmd": "成員二"}

# 檔案 -> 遊戲的哪個部分 (由上往下比對, 先符合的算; 順序也是顯示順序)
AREAS = [
    ("logic/weapons", "武器"), ("logic/enemies", "敵人"), ("logic/towers", "塔"),
    ("logic/gather", "採集"), ("logic/levelup", "升級"), ("logic/hero", "英雄"),
    ("logic/", "遊戲規則"), ("sim.gd", "遊戲規則"), ("data.gd", "數值"),
    ("view/", "畫面"), ("game.gd", "操作"), ("sfx.gd", "音效"),
    ("tests/", "測試"), ("docs/", "規劃文件"), ("reports/", "市場調研"), ("research_notes/", "市場調研"),
    ("README", "說明"), ("AGENTS", "說明"), ("CLAUDE", "說明"), ("開始遊戲", "啟動檔"), ("看進度", "進度網頁"),
    (".github/", "自動化"), ("project.godot", "專案設定"), ("main.tscn", "專案設定"), (".git", "專案設定"),
]
AREA_ORDER = list(dict.fromkeys(name for _, name in AREAS))
IGNORED_BRANCHES = {"main", "dashboard"}


# ---------------- 抓資料 ----------------

def gh(path):
    done = subprocess.run(["gh", "api", path], capture_output=True, text=True)
    if done.returncode != 0:
        sys.exit(f"gh api {path} 失敗：{done.stderr.strip()}")
    return json.loads(done.stdout) if done.stdout.strip() else None


def git(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True, text=True).stdout


def repo_name():
    if os.environ.get("GITHUB_REPOSITORY"):
        return os.environ["GITHUB_REPOSITORY"]
    url = git("remote", "get-url", "origin").strip()
    return re.search(r"([^/:]+/[^/]+?)(\.git)?/?$", url).group(1)


def who(login):
    return MEMBERS.get(login, login or "不明")


def areas(paths):
    found = set()
    for path in paths:
        if not path.endswith(".uid"):
            found.add(next((name for prefix, name in AREAS if path.startswith(prefix)), "其他"))
    return sorted(found, key=lambda a: AREA_ORDER.index(a) if a in AREA_ORDER else 99)


def conflict_of(repo, number):
    """GitHub 在背景算有沒有衝突, 剛推完可能還沒算好, 等一下再問。"""
    pr = None
    for _ in range(5):
        pr = gh(f"repos/{repo}/pulls/{number}")
        if pr["mergeable"] is not None:
            break
        time.sleep(3)
    if pr["mergeable"] is None:
        return pr, None
    return pr, pr["mergeable"] is False or pr["mergeable_state"] == "dirty"


def tests_of(repo, sha):
    runs = gh(f"repos/{repo}/commits/{sha}/check-runs?per_page=100").get("check_runs", [])
    run = next((r for r in runs if r["name"] == "test"), None)
    if run is None or run["status"] != "completed":
        return "running"
    return "pass" if run["conclusion"] == "success" else "fail"


def collect(repo):
    git("fetch", "--quiet", "origin", "main")
    log = git("log", "--first-parent", "--format=%H%x1f%s%x1f%cI", "-n", "300", "origin/main")
    merged_numbers = []
    for line in log.strip().splitlines():
        _, subject, when = line.split("\x1f")
        m = re.match(r"Merge pull request #(\d+)", subject)
        if m:
            merged_numbers.append((int(m.group(1)), when))

    work = []
    for pr in sorted(gh(f"repos/{repo}/pulls?state=open&per_page=100"), key=lambda p: p["number"]):
        detail, conflict = conflict_of(repo, pr["number"])
        files = [f["filename"] for f in gh(f"repos/{repo}/pulls/{pr['number']}/files?per_page=100")]
        compare = gh(f"repos/{repo}/compare/main...{pr['head']['sha']}")
        work.append({
            "kind": "pr", "number": pr["number"], "title": pr["title"], "url": pr["html_url"],
            "person": who(pr["user"]["login"]), "draft": pr["draft"], "conflict": conflict,
            "tests": tests_of(repo, pr["head"]["sha"]), "files": files, "areas": areas(files),
            "behind": compare["behind_by"], "commits": compare["ahead_by"],
            "started": pr["created_at"], "updated": pr["updated_at"],
            "additions": detail["additions"], "deletions": detail["deletions"], "branch": pr["head"]["ref"],
        })

    pr_heads = {w["branch"] for w in work}
    for b in gh(f"repos/{repo}/branches?per_page=100"):
        name = b["name"]
        if name in IGNORED_BRANCHES or name in pr_heads:
            continue
        compare = gh(f"repos/{repo}/compare/main...{name}")
        if compare["ahead_by"] == 0:
            continue  # 已經全部合進 main 的舊分支
        last = compare["commits"][-1]
        files = [f["filename"] for f in compare.get("files", [])]
        work.append({
            "kind": "branch", "title": last["commit"]["message"].splitlines()[0], "branch": name,
            "url": f"https://github.com/{repo}/tree/{name}",
            "person": who((last.get("author") or {}).get("login")), "files": files, "areas": areas(files),
            "behind": compare["behind_by"], "commits": compare["ahead_by"],
            "started": compare["commits"][0]["commit"]["committer"]["date"],
            "updated": last["commit"]["committer"]["date"],
        })

    history = []
    for number, when in merged_numbers[:HISTORY_SHOWN]:
        pr = gh(f"repos/{repo}/pulls/{number}")
        files = [f["filename"] for f in gh(f"repos/{repo}/pulls/{number}/files?per_page=100")]
        history.append({"number": number, "title": pr["title"], "url": pr["html_url"], "when": when,
                        "person": who(pr["user"]["login"]), "files": files, "areas": areas(files),
                        "body": (pr["body"] or "").split("🤖")[0].strip()})

    return {"repo": repo, "generated": datetime.now(timezone.utc).isoformat(), "work": work,
            "history": history, "total_merges": len(merged_numbers)}


# ---------------- 判斷狀態 ----------------

def status(w):
    """回傳 (代號, 標籤, 給人看的下一步)。"""
    p = w["person"]
    if w["kind"] == "branch":
        return "nopr", "沒開 PR", f"{p}有改東西但還沒開 PR，另一位看不到在做什麼。請開一個 Draft PR。"
    if w["conflict"]:
        return "conflict", "有衝突", f"這份改動和 main 改到同一個地方。{p}要先把最新的 main 合進來、解決衝突。"
    if w["tests"] == "fail":
        return "fail", "測試沒過", f"自動測試發現問題，{p}要先修好才能合併。"
    if w["draft"]:
        return "draft", "還在做", f"{p}還在做。另一位先不要改同樣的東西。"
    if w["tests"] == "running" or w["conflict"] is None:
        return "wait", "檢查中", "GitHub 正在自動檢查，等一兩分鐘再重開這頁。"
    return "ready", "可以合併", "做完也檢查過了。到 PR 頁面按 Merge pull request（選 Create a merge commit）。"


def overlaps(work):
    found = []
    for i, a in enumerate(work):
        for b in work[i + 1:]:
            same = sorted(set(a["files"]) & set(b["files"]))
            if same:
                found.append((a, b, same))
    return found


# ---------------- 產生網頁 ----------------

def esc(text):
    return html.escape(str(text), quote=True)


def when_text(iso):
    t = datetime.fromisoformat(iso.replace("Z", "+00:00")).astimezone(TAIPEI)
    return f"{t.month}/{t.day} {t:%H:%M}"


def name_of(w):
    return f"#{w['number']}" if w["kind"] == "pr" else w["branch"]


def chips(names):
    return "".join(f'<span class="chip">{esc(n)}</span>' for n in names) or '<span class="muted">沒有改檔案</span>'


def file_details(files):
    files = [f for f in files if not f.endswith(".uid")]
    if not files:
        return ""
    items = "".join(f"<li><code>{esc(f)}</code></li>" for f in files)
    return f'<details><summary>改了哪些檔案（{len(files)}）</summary><ul class="files">{items}</ul></details>'


def card(w):
    code, label, step = status(w)
    link = f'<a href="{esc(w["url"])}">{esc(name_of(w))}</a>'
    extra = ""
    if w["behind"] and code not in ("conflict", "nopr"):
        extra = '<p class="note">main 在這之後又加了新東西，合併前最好先把 main 合進來再玩一次。</p>'
    return f"""
<article class="card {code}">
  <div class="card-top"><span class="badge {code}">{label}</span>{link}</div>
  <h3>{esc(w["title"])}</h3>
  <p class="step">{esc(step)}</p>{extra}
  <dl>
    <dt>動到</dt><dd>{chips(w["areas"])}</dd>
    <dt>開始</dt><dd>{when_text(w["started"])}　最後更新 {when_text(w["updated"])}</dd>
  </dl>
  {file_details(w["files"])}
</article>"""


def render(data):
    work, history = data["work"], data["history"]
    bad = [w for w in work if status(w)[0] in ("conflict", "fail", "nopr")]
    same_files = overlaps(work)
    ready = [w for w in work if status(w)[0] == "ready"]

    # ---- 最上面的一句話 ----
    if bad:
        headline = ("bad", f"有 {len(bad)} 件事要處理", "看下面紅色的卡片，上面寫了誰要做什麼。")
    elif same_files:
        headline = ("warn", "兩件工作改到同一個檔案", "後合併的那一件可能會有衝突，兩人先講好誰先合併。")
    elif ready:
        headline = ("ok", f"{len(ready)} 件做完了，等著合併", "到下面綠色卡片的 PR 頁面按合併就好。")
    elif work:
        headline = ("ok", "一切正常", f"有 {len(work)} 件工作正在進行，沒有衝突。")
    else:
        headline = ("ok", "一切正常，沒有人在改東西", "開工前記得先開一個 Draft PR 認領。")

    warn_html = ""
    for a, b, same in same_files:
        names = "、".join(f"<code>{esc(f)}</code>" for f in same[:4]) + (" 等" if len(same) > 4 else "")
        warn_html += (f'<p class="warn-line">⚠ {esc(name_of(a))}（{esc(a["person"])}）和 {esc(name_of(b))}'
                      f'（{esc(b["person"])}）都改到 {names}</p>')

    # ---- 依成員分欄 ----
    people = list(dict.fromkeys(list(MEMBERS.values()) + [w["person"] for w in work]))
    columns = ""
    for person in people:
        mine = [w for w in work if w["person"] == person]
        body = "".join(card(w) for w in mine) or '<p class="empty">目前沒有在做的東西</p>'
        columns += f'<section class="person"><h2>{esc(person)}正在做</h2>{body}</section>'

    # ---- 時間線 ----
    rows = ""
    for h in history:
        more = ""
        if h["body"]:
            more = f'<details><summary>說明</summary><div class="pr-body">{esc(h["body"][:800])}</div></details>'
        rows += f"""
<li class="event">
  <div class="dot"></div>
  <div class="when">{when_text(h["when"])}</div>
  <div class="what">
    <div class="line1"><a href="{esc(h["url"])}">#{h["number"]}</a> <strong>{esc(h["title"])}</strong></div>
    <div class="line2"><span class="who">{esc(h["person"])}</span>{chips(h["areas"])}</div>
    {more}{file_details(h["files"])}
  </div>
</li>"""
    pending = ""
    for w in work:
        code, label, _ = status(w)
        pending += (f'<li class="event pending {code}"><div class="dot"></div><div class="when">還沒合併</div>'
                    f'<div class="what"><div class="line1"><a href="{esc(w["url"])}">{esc(name_of(w))}</a> '
                    f'<strong>{esc(w["title"])}</strong></div><div class="line2"><span class="who">{esc(w["person"])}</span>'
                    f'<span class="badge {code}">{label}</span></div></div></li>')
    older = data["total_merges"] - len(history)
    older_html = (f'<li class="event older"><div class="dot"></div><div class="what muted">更早還有 {older} 次合併</div></li>'
                  if older > 0 else "")

    return f"""<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>巨獸背上｜開發進度</title>
<style>
:root {{ --ink:#1c1a17; --sub:#6b645a; --line:#dcd6cc; --bg:#f4f2ee; --panel:#ffffff;
  --ok:#2f7d3b; --ok-bg:#e6f3e7; --bad:#b3261e; --bad-bg:#fbe9e7; --warn:#946200; --warn-bg:#fff3d1;
  --wait:#1d5fa8; --wait-bg:#e3eefa; --main:#3a2f22; }}
* {{ box-sizing:border-box; }}
body {{ margin:0; background:var(--bg); color:var(--ink); line-height:1.6;
  font-family:-apple-system,BlinkMacSystemFont,"PingFang TC","Microsoft JhengHei","Noto Sans CJK TC",sans-serif; }}
a {{ color:var(--wait); text-decoration:none; font-weight:600; }}
a:hover {{ text-decoration:underline; }}
code {{ font-family:ui-monospace,Menlo,Consolas,monospace; font-size:.85em; }}
.wrap {{ max-width:1080px; margin:0 auto; padding:24px 20px 60px; }}
header {{ display:flex; justify-content:space-between; align-items:baseline; flex-wrap:wrap; gap:8px; }}
header h1 {{ font-size:22px; margin:0; }}
header .meta {{ color:var(--sub); font-size:14px; }}
.headline {{ margin:16px 0 28px; padding:16px 18px; border-left:6px solid; background:var(--panel); }}
.headline.ok {{ border-color:var(--ok); }} .headline.bad {{ border-color:var(--bad); }} .headline.warn {{ border-color:var(--warn); }}
.headline b {{ font-size:20px; display:block; }}
.headline p {{ margin:4px 0 0; color:var(--sub); }}
.warn-line {{ color:var(--warn) !important; }}
h2 {{ font-size:17px; margin:0 0 10px; }}
.people {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(320px,1fr)); gap:20px; margin-bottom:36px; }}
.empty {{ color:var(--sub); background:var(--panel); border:1px dashed var(--line); padding:14px; margin:0; }}
.card {{ background:var(--panel); border:1px solid var(--line); border-top:4px solid var(--line); padding:14px 16px; margin-bottom:12px; }}
.card.ready {{ border-top-color:var(--ok); }} .card.draft {{ border-top-color:var(--warn); }}
.card.wait {{ border-top-color:var(--wait); }} .card.conflict, .card.fail, .card.nopr {{ border-top-color:var(--bad); }}
.card-top {{ display:flex; gap:10px; align-items:center; font-size:14px; }}
.card h3 {{ font-size:16px; margin:6px 0; }}
.step {{ margin:0 0 8px; }}
.note {{ margin:0 0 8px; color:var(--warn); font-size:14px; }}
dl {{ display:grid; grid-template-columns:auto 1fr; gap:4px 12px; margin:0; font-size:14px; }}
dt {{ color:var(--sub); }} dd {{ margin:0; }}
.badge {{ font-size:13px; font-weight:700; padding:1px 8px; border-radius:3px; white-space:nowrap; }}
.badge.ready {{ background:var(--ok-bg); color:var(--ok); }} .badge.draft {{ background:var(--warn-bg); color:var(--warn); }}
.badge.wait {{ background:var(--wait-bg); color:var(--wait); }}
.badge.conflict, .badge.fail, .badge.nopr {{ background:var(--bad-bg); color:var(--bad); }}
.chip {{ display:inline-block; font-size:13px; padding:0 7px; margin:2px 4px 2px 0; border:1px solid var(--line); border-radius:3px; background:#faf9f7; }}
.muted {{ color:var(--sub); }}
details {{ margin-top:6px; font-size:14px; }}
summary {{ cursor:pointer; color:var(--sub); }}
.files {{ margin:4px 0 0; padding-left:20px; }}
.pr-body {{ white-space:pre-wrap; color:var(--sub); background:#faf9f7; padding:8px 10px; margin-top:4px; }}
.timeline-intro {{ color:var(--sub); margin:-4px 0 12px; font-size:14px; }}
.timeline {{ list-style:none; margin:0; padding:0; position:relative; }}
.timeline::before {{ content:""; position:absolute; left:7px; top:8px; bottom:8px; width:4px; background:var(--main); }}
.event {{ position:relative; display:grid; grid-template-columns:110px 1fr; gap:4px 12px; padding:10px 0 10px 32px; }}
.event .dot {{ position:absolute; left:0; top:15px; width:18px; height:18px; border-radius:50%; background:var(--panel); border:4px solid var(--main); }}
.event .when {{ color:var(--sub); font-size:14px; padding-top:1px; }}
.event .line2 {{ margin-top:2px; }}
.who {{ font-size:13px; font-weight:700; margin-right:6px; }}
.now {{ padding:6px 0 10px 32px; position:relative; font-weight:700; }}
.now .dot {{ position:absolute; left:-3px; top:6px; width:24px; height:24px; border-radius:50%; background:var(--main); }}
.event.pending {{ margin-left:28px; grid-template-columns:82px 1fr; }}
.event.pending::before {{ content:""; position:absolute; left:-21px; top:23px; width:22px; border-top:3px dashed var(--sub); }}
.event.pending .dot {{ border-style:dashed; border-color:var(--sub); }}
.event.pending.ready .dot {{ border-color:var(--ok); }}
.event.pending.conflict .dot, .event.pending.fail .dot, .event.pending.nopr .dot {{ border-color:var(--bad); }}
.event.older .what {{ grid-column:1 / -1; }}
.help {{ margin-top:40px; background:var(--panel); border:1px solid var(--line); padding:14px 18px; font-size:14px; }}
.help dl {{ grid-template-columns:110px 1fr; gap:6px 12px; }}
@media (max-width:600px) {{ .event {{ grid-template-columns:1fr; }} }}
</style>
</head>
<body><div class="wrap">
<header><h1>巨獸背上｜開發進度</h1><span class="meta">資料時間 {when_text(data["generated"])}（台灣時間）・重新雙擊「看進度」就會更新</span></header>

<div class="headline {headline[0]}"><b>{esc(headline[1])}</b><p>{esc(headline[2])}</p>{warn_html}</div>

<div class="people">{columns}</div>

<h2>時間線</h2>
<p class="timeline-intro">粗線是 <b>main</b>：兩人共用、隨時能玩的版本。最上面是現在，往下是過去每一次合併進來的東西。虛線接出去的是還沒合併的工作。</p>
<ul class="timeline">
  <li class="now"><div class="dot"></div>現在的 main（共合併 {data["total_merges"]} 次）</li>
  {pending}
  {rows}
  {older_html}
</ul>

<section class="help">
<h2>名詞</h2>
<dl>
<dt>main</dt><dd>大家共用的正式版本。只放測試過、能玩的東西。</dd>
<dt>PR</dt><dd>「我改好了，請合進 main」的申請單。編號像 #7，點進去可以看改了什麼、按合併。</dd>
<dt>還在做</dt><dd>草稿 PR。用來告訴對方「這件我在做」，避免兩人做同一件事。</dd>
<dt>可以合併</dt><dd>做完了，GitHub 也自動測試過沒問題。</dd>
<dt>有衝突</dt><dd>兩個人改到同一個地方，GitHub 不知道要留哪一邊，要做的人先處理。</dd>
<dt>動到</dt><dd>這次改動碰到遊戲的哪些部分。</dd>
</dl>
</section>
</div></body></html>
"""


if __name__ == "__main__":
    args = sys.argv[1:]
    out = args[args.index("--out") + 1] if "--out" in args else "index.html"
    if "--data" in args:  # 用存好的資料重畫, 改版面時比較快
        with open(args[args.index("--data") + 1], encoding="utf-8") as f:
            data = json.load(f)
    else:
        data = collect(repo_name())
        if "--save-data" in args:
            with open(args[args.index("--save-data") + 1], "w", encoding="utf-8") as f:
                json.dump(data, f, ensure_ascii=False)
    with open(out, "w", encoding="utf-8") as f:
        f.write(render(data))
    print(f"wrote {out}")
