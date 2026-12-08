"""產生「開發進度」網頁 (一個自己就能打開的 HTML 檔)。

GitHub 上由 .github/workflows/dashboard.yml 在有人推送、開 PR、合併時執行，
把網頁存到 dashboard 分支。成員雙擊 看進度.command / 看進度.cmd 打開，
視窗開著時每分鐘再抓一次，網頁也每分鐘重新載入。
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

# GitHub 帳號 -> 網頁上顯示的名字
MEMBERS = {"jefferysha0627": "沙子軒", "j0908966609-cmd": "蔡凱昀"}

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


def how_opened(branch):
    """GitHub 只看得到分支。worktree 是在自己電腦多開一個資料夾來改某個分支,
    看名字分辨: Claude Code 開的 worktree 分支叫 worktree-..., 自己開的請用 wt/ 開頭。"""
    if branch.startswith(("worktree-", "worktree/", "wt/")):
        return "worktree"
    return "分支"


PERSON_COLORS = ["#1d5fa8", "#b4571a", "#6b4fa0", "#2f7d3b"]


def person_color(person):
    names = list(MEMBERS.values())
    return PERSON_COLORS[names.index(person) % len(PERSON_COLORS)] if person in names else "#6b645a"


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
    <dt>開法</dt><dd><b>{how_opened(w["branch"])}</b>　<code>{esc(w["branch"])}</code></dd>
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

    # ---- 時間線 (由左到右: 舊 -> 新 -> 還沒合併) ----
    W, MAIN_Y, BRANCH_Y, H = 250, 34, 84, 112  # 每欄寬、主線高度、分支高度、圖的高度
    cols = []  # (種類, 資料)
    older = data["total_merges"] - len(history)
    if older > 0:
        cols.append(("older", older))
    cols += [("merged", h) for h in reversed(history)]
    cols.append(("now", None))
    cols += [("open", w) for w in work]

    svg, cards = [], []
    now_x = 0
    for i, (kind, item) in enumerate(cols):
        cx = i * W + W / 2
        if kind == "now":
            now_x = cx
    for i, (kind, item) in enumerate(cols):
        cx = i * W + W / 2
        if kind == "older":
            svg.append(f'<line x1="0" y1="{MAIN_Y}" x2="{cx + W / 2}" y2="{MAIN_Y}" class="main-line dashed"/>')
            cards.append(f'<div class="col"><p class="muted older">更早還有 {item} 次合併</p></div>')
        elif kind == "merged":
            color = person_color(item["person"])
            x0, x1 = cx - W * 0.42, cx + W * 0.42
            svg.append(f'<path d="M{x0},{MAIN_Y} C{x0 + 30},{MAIN_Y} {cx - 70},{BRANCH_Y} {cx - 40},{BRANCH_Y} '
                       f'L{cx + 40},{BRANCH_Y} C{cx + 70},{BRANCH_Y} {x1 - 30},{MAIN_Y} {x1},{MAIN_Y}" '
                       f'stroke="{color}" class="branch"/>')
            svg.append(f'<circle cx="{cx}" cy="{BRANCH_Y}" r="7" fill="{color}"/>')
            svg.append(f'<circle cx="{x1}" cy="{MAIN_Y}" r="6" class="merge-dot"/>')
            svg.append(f'<line x1="{cx}" y1="{BRANCH_Y + 7}" x2="{cx}" y2="{H}" class="stem"/>')
            more = ""
            if item["body"]:
                more = f'<details><summary>說明</summary><div class="pr-body">{esc(item["body"][:800])}</div></details>'
            cards.append(f"""<div class="col"><article class="tl-card">
  <div class="tl-when">{when_text(item["when"])} 合併</div>
  <div class="tl-title"><a href="{esc(item["url"])}">#{item["number"]}</a> {esc(item["title"])}</div>
  <div class="tl-who" style="color:{color}">{esc(item["person"])}</div>
  <div>{chips(item["areas"])}</div>{more}{file_details(item["files"])}
</article></div>""")
        elif kind == "now":
            svg.append(f'<circle cx="{cx}" cy="{MAIN_Y}" r="13" class="now-dot"/>')
            cards.append(f'<div class="col now-col"><p><b>現在的 main</b><br>'
                         f'<span class="muted">共合併 {data["total_merges"]} 次<br>'
                         f'右邊是還沒合併的工作</span></p></div>')
        else:
            code, label, _ = status(item)
            color = {"ready": "var(--ok)", "draft": "var(--warn)", "wait": "var(--wait)"}.get(code, "var(--bad)")
            svg.append(f'<path d="M{now_x},{MAIN_Y} C{now_x + 60},{MAIN_Y} {cx - 60},{BRANCH_Y} {cx},{BRANCH_Y}" '
                       f'style="stroke:{color}" class="branch dashed"/>')
            svg.append(f'<circle cx="{cx}" cy="{BRANCH_Y}" r="8" style="stroke:{color}" class="open-dot"/>')
            svg.append(f'<line x1="{cx}" y1="{BRANCH_Y + 8}" x2="{cx}" y2="{H}" class="stem"/>')
            cards.append(f"""<div class="col"><article class="tl-card open {code}">
  <div class="tl-when"><span class="badge {code}">{label}</span> 還沒合併</div>
  <div class="tl-title"><a href="{esc(item["url"])}">{esc(name_of(item))}</a> {esc(item["title"])}</div>
  <div class="tl-who" style="color:{person_color(item["person"])}">{esc(item["person"])}</div>
  <div class="tl-how">開法：<b>{how_opened(item["branch"])}</b></div>
  <div>{chips(item["areas"])}</div>
</article></div>""")
    if not cols or cols[0][0] != "older":
        svg.insert(0, f'<line x1="{W * 0.08}" y1="{MAIN_Y}" x2="{now_x}" y2="{MAIN_Y}" class="main-line"/>')
    else:
        svg.insert(1, f'<line x1="{W}" y1="{MAIN_Y}" x2="{now_x}" y2="{MAIN_Y}" class="main-line"/>')
    width = len(cols) * W
    legend = "".join(f'<span class="legend"><i style="background:{person_color(p)}"></i>{esc(p)}</span>'
                     for p in MEMBERS.values())
    timeline = (f'<div class="track" id="track"><div class="lane" style="width:{width}px">'
                f'<svg width="{width}" height="{H}" viewBox="0 0 {width} {H}">{"".join(svg)}</svg>'
                f'<div class="cols" style="grid-template-columns:repeat({len(cols)},{W}px)">{"".join(cards)}</div>'
                f'</div></div>')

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
.timeline-intro {{ color:var(--sub); margin:-4px 0 8px; font-size:14px; }}
.legend {{ display:inline-flex; align-items:center; gap:5px; margin-right:14px; font-size:13px; color:var(--ink); }}
.legend i {{ width:22px; height:5px; display:inline-block; }}
.track {{ overflow-x:auto; background:var(--panel); border:1px solid var(--line); padding:12px 0 6px; margin-top:8px; }}
.lane {{ position:relative; }}
.lane svg {{ display:block; }}
.main-line {{ stroke:var(--main); stroke-width:6; stroke-linecap:round; }}
.main-line.dashed {{ stroke-dasharray:4 8; stroke-width:4; }}
.branch {{ fill:none; stroke-width:4; }}
.branch.dashed {{ stroke-dasharray:7 6; }}
.merge-dot {{ fill:var(--panel); stroke:var(--main); stroke-width:4; }}
.now-dot {{ fill:var(--main); }}
.open-dot {{ fill:var(--panel); stroke-width:4; }}
.stem {{ stroke:var(--line); stroke-width:2; }}
.cols {{ display:grid; align-items:start; }}
.col {{ padding:0 10px; }}
.tl-card {{ border:1px solid var(--line); border-top:3px solid var(--main); background:#fdfcfa; padding:8px 10px; font-size:14px; }}
.tl-card.open {{ border-top-style:dashed; }}
.tl-card.open.ready {{ border-top-color:var(--ok); }} .tl-card.open.draft {{ border-top-color:var(--warn); }}
.tl-card.open.wait {{ border-top-color:var(--wait); }}
.tl-card.open.conflict, .tl-card.open.fail, .tl-card.open.nopr {{ border-top-color:var(--bad); }}
.tl-when {{ color:var(--sub); font-size:13px; }}
.tl-title {{ font-weight:700; margin:2px 0; }}
.tl-who {{ font-weight:700; font-size:13px; }}
.tl-how {{ font-size:13px; }}
.now-col p {{ margin:0; text-align:center; font-size:14px; }}
.older {{ font-size:14px; margin:0; text-align:center; }}
.help {{ margin-top:40px; background:var(--panel); border:1px solid var(--line); padding:14px 18px; font-size:14px; }}
.help dl {{ grid-template-columns:110px 1fr; gap:6px 12px; }}
</style>
</head>
<body><div class="wrap">
<header><h1>巨獸背上｜開發進度</h1><span class="meta">資料時間 {when_text(data["generated"])}（台灣時間）・「看進度」的視窗開著時，這頁每分鐘自動更新</span></header>

<div class="headline {headline[0]}"><b>{esc(headline[1])}</b><p>{esc(headline[2])}</p>{warn_html}</div>

<div class="people">{columns}</div>

<h2>時間線</h2>
<p class="timeline-intro">粗黑線是 <b>main</b>（兩人共用、隨時能玩的版本），由左到右越來越新。每一次合併畫成一段「分出去再接回來」的彎線，顏色代表誰做的。最右邊虛線接出去的是還沒合併的工作。左右捲動可以看更早的紀錄。</p>
<div>{legend}</div>
{timeline}

<section class="help">
<h2>名詞</h2>
<dl>
<dt>main</dt><dd>大家共用的正式版本。只放測試過、能玩的東西。</dd>
<dt>PR</dt><dd>「我改好了，請合進 main」的申請單。編號像 #7，點進去可以看改了什麼、按合併。</dd>
<dt>還在做</dt><dd>草稿 PR。用來告訴對方「這件我在做」，避免兩人做同一件事。</dd>
<dt>可以合併</dt><dd>做完了，GitHub 也自動測試過沒問題。</dd>
<dt>有衝突</dt><dd>兩個人改到同一個地方，GitHub 不知道要留哪一邊，要做的人先處理。</dd>
<dt>動到</dt><dd>這次改動碰到遊戲的哪些部分。</dd>
<dt>分支</dt><dd>從 main 複製出來的一條支線，在上面改東西不會影響 main，改好再合併回去。</dd>
<dt>worktree</dt><dd>在自己電腦上多開一個資料夾來改某條分支，可以同時改好幾件事、不用來回切換。GitHub 上看起來一樣是分支，所以靠名字分辨：Claude Code 開的叫 <code>worktree-…</code>，自己開的請用 <code>wt/</code> 開頭。只在自己電腦、還沒推上 GitHub 的改動，這頁看不到。</dd>
</dl>
</section>
</div>
<script>
// 每分鐘重新載入 (看進度 的視窗會在背景把這個檔案換成最新版)。
// 重新載入後回到原本捲到的位置; 有展開的「說明」「檔案」時先不重載, 免得被收起來。
(function () {{
  var t = document.getElementById("track");
  var saved = JSON.parse(sessionStorage.getItem("progress-scroll") || "null");
  if (saved) {{
    window.scrollTo(0, saved.y);
    if (t) t.scrollLeft = saved.atEnd ? t.scrollWidth : saved.x;
  }} else if (t) {{
    t.scrollLeft = t.scrollWidth;
  }}
  setInterval(function () {{
    if (document.querySelector("details[open]")) return;
    var atEnd = t ? t.scrollLeft + t.clientWidth >= t.scrollWidth - 5 : true;
    sessionStorage.setItem("progress-scroll", JSON.stringify({{ y: window.scrollY, x: t ? t.scrollLeft : 0, atEnd: atEnd }}));
    location.reload();
  }}, 60000);
}})();
</script>
</body></html>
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
