"""產生「開發進度」網頁：給兩位成員看的，用白話寫，不放技術細節。

GitHub 上由 .github/workflows/dashboard.yml 在有人推送、開 PR、合併時執行，
把網頁存到 dashboard 分支。成員雙擊 看進度.command / 看進度.cmd 打開，
視窗開著時每分鐘再抓一次，網頁也每分鐘重新載入。
只用 Python 標準函式庫和 GitHub Actions 內建的 gh 指令。

每次更新的白話內容取自 PR 說明的「## 白話說明」段落（規則寫在 AGENTS.md）。

本機試跑：
    python3 .github/scripts/dashboard.py --out 進度.html
"""

import base64
import html
import json
import os
import re
import subprocess
import sys
import time
from datetime import datetime, timedelta, timezone

from icons import CONTENT_ICON, line, sprite

TAIPEI = timezone(timedelta(hours=8))
HISTORY_SHOWN = 30  # 時間線上列幾次更新

# GitHub 帳號 -> 網頁上顯示的名字
MEMBERS = {"jefferysha0627": "沙子軒", "j0908966609-cmd": "蔡凱昀"}
# 顏色取自 Sparcode 設計系統：Navy 500、Gold 700（白底上都夠清楚）
PERSON_COLORS = ["#456581", "#8B6B28", "#41464D", "#14713F"]
IGNORED_BRANCHES = {"main", "dashboard", "play"}

# 內容目標，抄自 docs/立案/立案結論.md §4（那邊改了這裡也要改）
MILESTONES = [
    ("3 月垂直切片", {"英雄": 1, "武器": 4, "被動技能": 3, "塔": 2, "敵人": 4, "頭目": 0, "局外解鎖": 0}),
    ("6 月試玩版", {"英雄": 2, "武器": 8, "被動技能": 6, "塔": 4, "敵人": 8, "頭目": 1, "局外解鎖": 5}),
]

# 規劃的階段，抄自 docs/立案/立案結論.md §8（那邊改了這裡也要改）。at = 這個階段結束的日子，用來排在時間軸上
STAGES = [
    {"at": "2027-01-31", "when": "1 月底", "phase": "原型", "title": "原型完成，5 人試玩",
     "tasks": ["用素材包做出能玩的一局：倖存者戰鬥＋巨獸白天前進＋晚上在格子蓋塔", "PixelLab 實測美術", "量效能",
               "申請 Steamworks"],
     "check": "5 人試玩，至少 3 人主動想再玩一局。沒過就先改玩法，不往下做"},
    {"at": "2027-02-28", "when": "2 月", "phase": "垂直切片", "title": "垂直切片",
     "tasks": ["內容做到垂直切片的量，畫面接近成品", "主視覺圖、截圖、預告片", "月底送審商店頁（至少預留 7 個工作天）"],
     "check": "美術混合截圖給 5 人盲測"},
    {"at": "2027-03-15", "when": "3 月中", "phase": "商店頁", "title": "Steam 商店頁上線",
     "tasks": ["商店頁公開，開始累積願望清單"],
     "check": "上線兩週後願望清單 ≥ 200，沒到就換主視覺圖和預告片"},
    {"at": "2027-04-30", "when": "3 月中–4 月", "phase": "試玩版", "title": "試玩版",
     "tasks": ["內容做到試玩版的量", "4 月下旬報名 Next Fest（日期待核對）"],
     "check": "報名前願望清單 ≥ 1,000"},
    {"at": "2027-05-31", "when": "5 月", "phase": "內容量產", "title": "內容全部做完",
     "tasks": ["補到發售的內容量", "5 月中送審試玩版"],
     "check": "畢業前內容全部做完"},
    {"at": "2027-06-21", "when": "6/14–6/21", "phase": "Next Fest", "title": "Steam Next Fest",
     "tasks": ["公開試玩版", "聯絡實況主", "（Valve 的目標日期，還沒保證）"],
     "check": "看大家玩多久、願望清單怎麼變"},
    {"at": "2027-07-15", "when": "6 月底–7 月", "phase": "發售準備", "title": "發售準備",
     "tasks": ["修 bug、打磨", "設定發售日、送審正式版", "避開 Steam 夏季特賣"],
     "check": "正式版通過審核"},
    {"at": "2027-08-31", "when": "7 月底–8 月", "phase": "發售", "title": "正式發售",
     "tasks": ["發售後第一個月修 bug、回評論"],
     "check": "發售一年後：實際入帳 ≥ 新台幣 50 萬算成功"},
]

# 「## 白話說明」規則出現之前的 PR，用這裡的白話說明
OLD_SUMMARIES = {
    2: "回到立案階段：把太早做的舊原型收起來，只留市場調研，重新從規劃開始。",
    3: "寫好立案結論：遊戲要做成什麼樣、要做多少內容、兩人怎麼分工、預算和時程。",
    4: "第一個能玩的版本：巨獸白天往前走，英雄打怪、敲晶簇收集養分，在巨獸背上的格子蓋塔，晚上守住巨獸。美術先用色塊代替。",
    5: "整理程式，讓兩個人同時改也不容易互相打架；每次改動都會自動檢查遊戲有沒有壞掉。玩法沒有變。",
    7: "做了這個進度網頁；提議「自動檢查通過就自己合併，不用等對方」。",
    9: "白天的怪改成散在巨獸前方的路上，靠近才會醒來攻擊；砲塔爆炸範圍變大。遊戲變簡單了，之後要再調難度。",
    10: "正式決定：自動檢查通過就自己合併，不用等對方；改到玩法要跟對方說一聲。",
    11: "進度網頁改成顯示名字，時間線改成由左到右。",
    12: "新武器「長矛」：朝最近的怪刺出，一直線上的怪都會被打到。升級時有機會選到。",
    13: "進度網頁每分鐘自動更新，不用再重新打開。",
}

CATEGORIES = {
    "game": ("遊戲", "玩起來會不一樣"),
    "tool": ("工具", "開發用的工具或流程，玩起來不會變"),
    "plan": ("規劃", "規劃文件或決定"),
}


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


def category(files):
    """這次改動是遊戲本身、開發工具，還是規劃文件。"""
    game = ("logic/", "sim.gd", "data.gd", "view/", "game.gd", "sfx.gd", "main.tscn", "project.godot", "art/", "assets/")
    tool = (".github/", "看進度", "開始遊戲", "tests/", ".git")
    files = [f for f in files if not f.endswith(".uid")]
    if any(f.startswith(game) for f in files):
        return "game"
    if any(f.startswith(tool) for f in files):
        return "tool"
    return "plan"


def plain_summary(number, title, body):
    body = re.split(r"🤖|\n---", body or "")[0]  # 去掉最後的署名
    m = re.search(r"##\s*白話說明\s*\n+(.*?)(?=\n#|\Z)", body, re.S)
    if m:
        text = re.sub(r"[`*_>]", "", m.group(1)).strip()
        text = re.sub(r"^\s*[-•]\s*", "", text, flags=re.M)
        text = " ".join(line.strip() for line in text.splitlines() if line.strip() and line.strip() != "（進行中）")
        if text:
            return text[:200]
    return OLD_SUMMARIES.get(number, title)


def conflict_of(repo, number):
    """GitHub 在背景算有沒有衝突, 剛推完可能還沒算好, 等一下再問。"""
    pr = None
    for _ in range(5):
        pr = gh(f"repos/{repo}/pulls/{number}")
        if pr["mergeable"] is not None:
            break
        time.sleep(3)
    if pr["mergeable"] is None:
        return None
    return pr["mergeable"] is False or pr["mergeable_state"] == "dirty"


def tests_of(repo, sha):
    runs = gh(f"repos/{repo}/commits/{sha}/check-runs?per_page=100").get("check_runs", [])
    run = next((r for r in runs if r["name"] == "test"), None)
    if run is None or run["status"] != "completed":
        return "running"
    return "pass" if run["conclusion"] == "success" else "fail"


def collect(repo):
    git("fetch", "--quiet", "origin", "main")
    log = git("log", "--first-parent", "--format=%H%x1f%s%x1f%cI", "-n", "300", "origin/main")
    merged = []
    for line in log.strip().splitlines():
        _, subject, when = line.split("\x1f")
        m = re.match(r"Merge pull request #(\d+)", subject)
        if m:
            merged.append((int(m.group(1)), when))

    work = []
    for pr in sorted(gh(f"repos/{repo}/pulls?state=open&per_page=100"), key=lambda p: p["number"]):
        files = [f["filename"] for f in gh(f"repos/{repo}/pulls/{pr['number']}/files?per_page=100")]
        work.append({
            "kind": "pr", "number": pr["number"], "url": pr["html_url"], "branch": pr["head"]["ref"],
            "person": who(pr["user"]["login"]), "draft": pr["draft"],
            "conflict": conflict_of(repo, pr["number"]), "tests": tests_of(repo, pr["head"]["sha"]),
            "summary": plain_summary(pr["number"], pr["title"], pr["body"]), "category": category(files),
            "files": files, "started": pr["created_at"],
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
            "kind": "branch", "url": f"https://github.com/{repo}/tree/{name}", "branch": name,
            "person": who((last.get("author") or {}).get("login")),
            "summary": last["commit"]["message"].splitlines()[0], "category": category(files),
            "files": files, "started": compare["commits"][0]["commit"]["committer"]["date"],
        })

    history = []
    for number, when in merged[:HISTORY_SHOWN]:
        pr = gh(f"repos/{repo}/pulls/{number}")
        files = [f["filename"] for f in gh(f"repos/{repo}/pulls/{number}/files?per_page=100")]
        history.append({"number": number, "url": pr["html_url"], "when": when, "person": who(pr["user"]["login"]),
                        "summary": plain_summary(number, pr["title"], pr["body"]), "category": category(files)})

    return {"generated": datetime.now(timezone.utc).isoformat(), "repo": repo, "work": work, "history": history,
            "total_merges": len(merged), "data_gd": git("show", "origin/main:data.gd"), "play": play_info(),
            "main_sha": git("rev-parse", "origin/main").strip()}


def play_info():
    """試玩版（.github/workflows/play.yml 存在 play 分支）是用 main 的哪一版做的。"""
    try:
        return json.loads(git("show", "origin/play:info.json"))
    except (subprocess.CalledProcessError, json.JSONDecodeError):
        return None


# ---------------- 遊戲內容 (從 main 的 data.gd 讀) ----------------

def dict_block(text, name):
    m = re.search(rf"const {name}\s*:?=\s*\{{(.*?)\n\}}", text, re.S) or \
        re.search(rf"const {name}\s*:?=\s*\{{(.*?)\}}\s*$", text, re.S | re.M)
    return m.group(1) if m else ""


def entries(text, name):
    """回傳 [(名字, 內容)]，內容是字串說明或數值字典的原文。"""
    block = dict_block(text, name)
    found = []
    for m in re.finditer(r'"([^"]+)"\s*:\s*("([^"]*)"|\{[^}]*\})', block):
        found.append((m.group(1), m.group(3) if m.group(3) is not None else m.group(2)))
    return found


def number(text, key, default=0.0):
    m = re.search(rf'"{key}"\s*:\s*(-?[\d.]+)', text)
    return float(m.group(1)) if m else default


def const(text, name, default=0.0):
    m = re.search(rf"const {name}\s*:?=\s*(-?[\d.]+)", text)
    return float(m.group(1)) if m else default


# 數值看不出來的特殊行為
ENEMY_HINTS = {"吐酸者": "從遠處吐酸液"}


def enemy_note(stats, name=""):
    notes = [ENEMY_HINTS[name]] if name in ENEMY_HINTS else []
    if number(stats, "speed") >= 100:
        notes.append("跑很快")
    elif number(stats, "speed") <= 45:
        notes.append("走很慢")
    if number(stats, "hp") >= 50:
        notes.append("很耐打")
    if '"chase": false' in stats:
        notes.append("只衝巨獸、不理英雄")
    if '"boss": true' in stats:
        notes.append("頭目")
    return "、".join(notes) or "普通的怪"


def tower_note(stats):
    kind = "爆炸打一片" if number(stats, "splash") > 0 else "一次打一隻、射得快"
    return f"{kind}，蓋一座要 {int(number(stats, 'cost'))} 養分"


def slot_count(text):
    m = re.search(r"const SLOTS[^=]*=\s*\[(.*?)\]\s*$", text, re.M)
    return len(re.findall(r"Vector2\(", m.group(1))) if m else 0


def game_content(text):
    weapons = entries(text, "WEAPONS")
    passives = entries(text, "PASSIVES")
    towers = entries(text, "TOWERS")
    enemies = entries(text, "ENEMIES")
    heroes = entries(text, "HEROES")
    unlocks = entries(text, "UNLOCKS")
    counts = {
        "英雄": len(heroes) or 1,  # 還沒有英雄清單時就是 1 個
        "武器": len(weapons), "被動技能": len(passives), "塔": len(towers),
        "敵人": len([e for e in enemies if '"boss": true' not in e[1]]),
        "頭目": len([e for e in enemies if '"boss": true' in e[1]]),
        "局外解鎖": len(unlocks),
    }
    lists = [
        ("武器", [(n, d) for n, d in weapons]),
        ("被動技能", [(n, d) for n, d in passives]),
        ("塔", [(n, tower_note(d)) for n, d in towers]),
        ("敵人", [(n, enemy_note(d, n)) for n, d in enemies]),
    ]
    facts = [
        ("sun", f"{int(const(text, 'DAY_LEN'))} 秒", "白天：巨獸往前走，英雄出去打怪、收集養分"),
        ("moon", f"{int(const(text, 'NIGHT_LEN'))} 秒", "晚上：巨獸停下來被怪圍攻"),
        ("flag", f"{int(const(text, 'NIGHTS_TO_WIN'))} 夜", "撐過這麼多個夜晚就贏"),
        ("slot", f"{slot_count(text)} 格", "巨獸背上可以蓋塔的位置"),
        ("sword", f"{int(const(text, 'WEAPON_SLOTS'))} 種", "英雄最多同時帶的武器"),
    ]
    rules = (f"一局要撐過 {int(const(text, 'NIGHTS_TO_WIN'))} 個夜晚。白天 {int(const(text, 'DAY_LEN'))} 秒，"
             f"巨獸往前走，英雄出去打怪、收集養分；晚上 {int(const(text, 'NIGHT_LEN'))} 秒，巨獸停下來被怪圍攻。"
             f"巨獸背上有 {slot_count(text)} 個蓋塔的位置，"
             f"英雄最多同時帶 {int(const(text, 'WEAPON_SLOTS'))} 種武器。")
    return counts, lists, rules, facts


# ---------------- 判斷狀態 ----------------

def status(w):
    """回傳 (代號, 標籤, 白話的下一步)。"""
    p = w["person"]
    if w["kind"] == "branch":
        return "nopr", "沒有公開", f"{p}有改東西，但還沒開 PR，所以對方看不到。請 {p} 的 Claude 開一個 PR。"
    if w["conflict"]:
        return "conflict", "卡住了", f"跟別人的改動撞在一起。請 {p} 的 Claude 先處理衝突。"
    if w["tests"] == "fail":
        return "fail", "卡住了", f"自動檢查發現遊戲有地方壞掉。請 {p} 的 Claude 修好。"
    if w["draft"]:
        return "draft", "還在做", f"{p}還在做，另一位先不要改同樣的東西。"
    if w["tests"] == "running" or w["conflict"] is None:
        return "wait", "檢查中", "做好了，GitHub 正在自動檢查，等一兩分鐘。"
    return "ready", "可以合併", f"做好也檢查過了，{p} 可以按合併。"


def overlaps(work):
    found = []
    for i, a in enumerate(work):
        for b in work[i + 1:]:
            if set(a["files"]) & set(b["files"]) and a["person"] != b["person"]:
                found.append((a, b))
    return found


# ---------------- 產生網頁 ----------------

def esc(text):
    return html.escape(str(text), quote=True)


# Sparcode 設計系統的圖形（Motif），路徑抄自設計系統的元件程式
SPARK = "M12 1C12.6 7.4 16.6 11.4 23 12C16.6 12.6 12.6 16.6 12 23C11.4 16.6 7.4 12.6 1 12C7.4 11.4 11.4 7.4 12 1Z"
FORWARD = "M6 2L22 12L6 22V17C6 14.6 8 12.6 11 12C8 11.4 6 9.4 6 7Z"


ICON_OK = ('<svg class="icon" viewBox="0 0 24 24" aria-hidden="true">'
           '<path d="M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18z M8.2 12.3l2.6 2.6 5-5.2"/></svg>')
ICON_BAD = ('<svg class="icon" viewBox="0 0 24 24" aria-hidden="true">'
            '<path d="M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18z M12 7.5v5.5 M12 16.4v.1"/></svg>')
ICON_WARN = ('<svg class="icon" viewBox="0 0 24 24" aria-hidden="true"><path d="M10.3 4.3L2.9 17.2a2 2 0 0 0 1.7 3h14.8'
             'a2 2 0 0 0 1.7-3L13.7 4.3a2 2 0 0 0-3.4 0z M12 9.5v4 M12 16.9v.1"/></svg>')


def logo_src():
    """Sparcode Logo（簡化版，正式檔縮小），直接嵌進網頁，離線也看得到。"""
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "sparcode-logo.png")
    try:
        with open(path, "rb") as f:
            return "data:image/png;base64," + base64.b64encode(f.read()).decode()
    except OSError:
        return ""


def eyebrow(index, label):
    return (f'<p class="eyebrow"><svg width="10" height="10" viewBox="0 0 24 24" aria-hidden="true">'
            f'<path d="{FORWARD}"/></svg>{index} — {label}</p>')


def when_text(iso):
    t = datetime.fromisoformat(iso.replace("Z", "+00:00")).astimezone(TAIPEI)
    return f"{t.month}/{t.day} {t:%H:%M}"


def person_color(person):
    names = list(MEMBERS.values())
    return PERSON_COLORS[names.index(person) % len(PERSON_COLORS)] if person in names else "#6B7280"


def is_worktree(branch):
    return branch.startswith(("worktree-", "worktree/", "wt/"))


def cat_tag(code):
    name, hint = CATEGORIES[code]
    return f'<span class="cat {code}" title="{esc(hint)}">{line(code, 13)}{name}</span>'


STATUS_ICON = {"ready": "check-circle", "conflict": "alert-circle", "fail": "alert-circle",
               "nopr": "eye-off", "draft": "edit", "wait": "clock"}


def badge(code, label):
    icon = line(STATUS_ICON[code], 13) if code in STATUS_ICON else ""
    return f'<span class="badge {code}">{icon}{esc(label)}</span>'


def card(w):
    code, label, step = status(w)
    worktree = '<span class="soft">・在 worktree 上做</span>' if is_worktree(w["branch"]) else ""
    return f"""
<article class="card {code}">
  <div class="card-top">{badge(code, label)}{cat_tag(w["category"])}
    <span class="soft">{when_text(w["started"])} 開始{worktree}</span></div>
  <p class="summary">{esc(w["summary"])}</p>
  <p class="step">{esc(step)}</p>
  <a class="more" href="{esc(w["url"])}">看詳細・留言</a>
</article>"""


def content_section(text):
    counts, lists, rules, facts = game_content(text)
    head = "".join(f"<th>{esc(name)}</th>" for name, _ in MILESTONES)
    rows = ""
    for item, have in counts.items():
        cells = ""
        for _, goal in MILESTONES:
            need = goal.get(item, 0)
            if need == 0:
                cells += '<td class="soft">—</td>'
                continue
            ratio = min(have / need, 1.0)
            done = "done" if have >= need else ""
            cells += (f'<td><div class="bar {done}"><i style="width:{ratio * 100:.0f}%"></i></div>'
                      f'<span class="{done}">{have} / {need}</span></td>')
        rows += (f"<tr><th><span class='row-name'>{line(CONTENT_ICON.get(item, 'enemy'), 18)}{esc(item)}</span></th>"
                 f"<td class='have'>{have}</td>{cells}</tr>")
    fact_tiles = "".join(f'<li>{line(icon, 28)}<b>{esc(big)}</b><span>{esc(small)}</span></li>'
                         for icon, big, small in facts)
    groups = ""
    for title, items in lists:
        lis = "".join(f"<li>{sprite(n)}<span><b>{esc(n)}</b><br>{esc(d)}</span></li>" for n, d in items)
        groups += (f'<div class="group"><h3>{line(CONTENT_ICON.get(title, "enemy"), 18)}{esc(title)}'
                   f'<span class="count">{len(items)}</span></h3><ul class="things">{lis}</ul></div>')
    return f"""
<ul class="facts" aria-label="{esc(rules)}">{fact_tiles}</ul>
<table class="goals"><thead><tr><th></th><th>現在</th>{head}</tr></thead><tbody>{rows}</tbody></table>
<p class="soft small">目標來自立案結論的內容量表。綠色代表已經達到。下面的小圖照遊戲裡現在的樣子畫（還是暫代的色塊）。</p>
<div class="groups">{groups}</div>"""


PLAY_FILE = "sparcode-play.html"  # 看進度.command / .cmd 把試玩版存在進度網頁旁邊，用這個檔名


def play_section(data):
    info = data.get("play")
    if not info:
        return ('<div class="play off">' + line("clock", 28) +
                '<div><b>試玩版還沒做好</b><p>main 有更新後，GitHub 會自動打包，大約 5 分鐘後這裡會出現試玩按鈕。</p></div></div>')
    m = re.match(r"Merge pull request #(\d+)", info.get("subject", ""))
    latest = next((h for h in data["history"] if m and h["number"] == int(m.group(1))), None)
    has = f"最後一次更新：{latest['summary']}" if latest else ""
    stale = ('<p class="note">' + line("clock", 14) + 'main 剛有新的更新，新的試玩版正在打包，幾分鐘後換成最新。</p>'
             if data.get("main_sha") and info.get("commit") != data["main_sha"] else "")
    return f"""<div class="play">
  <a class="play-btn" href="{PLAY_FILE}" target="_blank" rel="noopener">
    <svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true"><path d="M7 4.5v15l12-7.5z"/></svg>試玩最新版</a>
  <div><b>main 在 {esc(info.get("built", ""))} 的版本</b>
  <p>{esc(fold_text(has, 60))}</p>
  <p class="soft">在瀏覽器的新分頁打開，第一次要等幾秒載入。點一下畫面再用鍵盤操作，有聲音。打不開（找不到檔案）時，把「看進度」的視窗關掉，再雙擊「看進度」重開一次。</p>{stale}</div>
</div>"""


def fold_text(text, limit):
    text = str(text)
    return text if len(text) <= limit else text[:limit] + "…"


def fold(text, limit=46):
    """太長的文字先顯示開頭，點一下展開。"""
    text = str(text)
    if len(text) <= limit:
        return f'<p class="summary">{esc(text)}</p>'
    return (f'<details class="fold"><summary><span class="short">{esc(text[:limit])}…</span>'
            f'<span class="toggle">展開</span></summary><p class="summary">{esc(text)}</p></details>')


def parse_day(text):
    return datetime.fromisoformat(text).replace(tzinfo=TAIPEI)


def timeline(data):
    """main 當作整個專案的時間軸：上面是規劃的階段，下面是實際的更新，依日期由左到右。"""
    work, history = data["work"], data["history"]
    now = datetime.fromisoformat(data["generated"].replace("Z", "+00:00"))
    W, MAIN_Y, BRANCH_Y, H = 250, 30, 74, 104

    dated = [(datetime.fromisoformat(h["when"].replace("Z", "+00:00")), "merged", h) for h in history]
    dated += [(parse_day(s["at"]), "stage", s) for s in STAGES]
    dated.sort(key=lambda x: x[0])
    past = [d for d in dated if d[0] <= now]
    future = [d for d in dated if d[0] > now]

    cols = []
    older = data["total_merges"] - len(history)
    if older > 0:
        cols.append(("older", older))
    cols += [(kind, item) for _, kind, item in past]
    cols.append(("now", None))
    cols += [("open", w) for w in work]
    next_stage = next((item for _, kind, item in future if kind == "stage"), None)
    cols += [(kind, item) for _, kind, item in future]

    now_i = next(i for i, c in enumerate(cols) if c[0] == "now")
    now_x = now_i * W + W / 2
    last_x = (len(cols) - 1) * W + W / 2
    start_x = W if older > 0 else W * 0.08
    svg = [f'<line x1="{start_x}" y1="{MAIN_Y}" x2="{now_x}" y2="{MAIN_Y}" class="main-line"/>',
           f'<line x1="{now_x}" y1="{MAIN_Y}" x2="{last_x + W * 0.3}" y2="{MAIN_Y}" class="main-line future"/>']
    top, bottom = [], []
    for i, (kind, item) in enumerate(cols):
        cx = i * W + W / 2
        up, down = "", ""
        if kind == "older":
            svg.append(f'<line x1="0" y1="{MAIN_Y}" x2="{W}" y2="{MAIN_Y}" class="main-line dashed"/>')
            down = f'<p class="soft center">更早還有 {item} 次更新</p>'
        elif kind == "merged":
            color = person_color(item["person"])
            x0, x1 = cx - W * 0.42, cx + W * 0.42
            svg.append(f'<path d="M{x0},{MAIN_Y} C{x0 + 30},{MAIN_Y} {cx - 70},{BRANCH_Y} {cx - 40},{BRANCH_Y} '
                       f'L{cx + 40},{BRANCH_Y} C{cx + 70},{BRANCH_Y} {x1 - 30},{MAIN_Y} {x1},{MAIN_Y}" '
                       f'stroke="{color}" class="branch"/>')
            svg.append(f'<circle cx="{cx}" cy="{BRANCH_Y}" r="7" fill="{color}"/>')
            svg.append(f'<circle cx="{x1}" cy="{MAIN_Y}" r="6" class="merge-dot"/>')
            svg.append(f'<line x1="{cx}" y1="{BRANCH_Y + 7}" x2="{cx}" y2="{H}" class="stem"/>')
            down = f"""<article class="tl-card">
  <div class="tl-top"><span class="tl-who" style="color:{color}">{esc(item["person"])}</span>{cat_tag(item["category"])}
    <span class="soft">{when_text(item["when"])}</span></div>
  {fold(item["summary"])}
  <a class="more" href="{esc(item["url"])}">看詳細・留言</a>
</article>"""
        elif kind == "stage":
            passed = parse_day(item["at"]) <= now
            state = "passed" if passed else ("next" if item is next_stage else "later")
            label = {"passed": "已過", "next": "下一站", "later": "之後"}[state]
            svg.append(f'<line x1="{cx}" y1="0" x2="{cx}" y2="{MAIN_Y - 10}" class="stem"/>')
            if state == "next":  # Sparcode 的 Spark：只標下一站
                svg.append(f'<path d="{SPARK}" transform="translate({cx - 15},{MAIN_Y - 15}) scale(1.25)" class="spark"/>')
            else:
                svg.append(f'<rect x="{cx - 8}" y="{MAIN_Y - 8}" width="16" height="16" '
                           f'transform="rotate(45 {cx} {MAIN_Y})" class="stage-mark {state}"/>')
            tasks = "".join(f"<li>{esc(t)}</li>" for t in item["tasks"])
            up = f"""<article class="stage-card {state}">
  <div class="tl-top"><span class="stage-when">{esc(item["when"])}</span><span class="badge {state}">{label}</span></div>
  <div class="stage-title">{esc(item["title"])}</div>
  <details class="fold list"><summary><span class="short">要做的事</span><span class="toggle">展開</span></summary><ul>{tasks}</ul></details>
  <div class="check"><b>檢查</b>{fold(item["check"], 22)}</div>
</article>"""
        elif kind == "now":
            svg.append(f'<circle cx="{cx}" cy="{MAIN_Y}" r="14" class="now-dot"/>')
            svg.append(f'<line x1="{cx}" y1="0" x2="{cx}" y2="{MAIN_Y - 14}" class="stem now"/>')
            phase = next((s for s in STAGES if parse_day(s["at"]) > now), None)
            where = f"目前在「{phase['phase']}」階段" if phase else ""
            up = (f'<div class="now-card"><b>今天 {now.astimezone(TAIPEI).month}/{now.astimezone(TAIPEI).day}</b>'
                  f'<br><span class="soft">{esc(where)}</span></div>')
            down = '<p class="soft center">左邊是做過的事<br>右邊是接下來的事</p>' if not work else ""
        else:
            code, label, _ = status(item)
            color = {"ready": "var(--ok)", "draft": "var(--warn)", "wait": "var(--wait)"}.get(code, "var(--bad)")
            svg.append(f'<path d="M{now_x},{MAIN_Y} C{now_x + 60},{MAIN_Y} {cx - 60},{BRANCH_Y} {cx},{BRANCH_Y}" '
                       f'style="stroke:{color}" class="branch dashed"/>')
            svg.append(f'<circle cx="{cx}" cy="{BRANCH_Y}" r="8" style="stroke:{color}" class="open-dot"/>')
            svg.append(f'<line x1="{cx}" y1="{BRANCH_Y + 8}" x2="{cx}" y2="{H}" class="stem"/>')
            down = f"""<article class="tl-card open {code}">
  <div class="tl-top"><span class="tl-who" style="color:{person_color(item["person"])}">{esc(item["person"])}</span>
    {badge(code, label)}</div>
  {fold(item["summary"])}
</article>"""
        top.append(f"<div>{up}</div>")
        bottom.append(f"<div>{down}</div>")
    width = len(cols) * W
    grid = f'style="grid-template-columns:repeat({len(cols)},{W}px)"'
    return (f'<div class="track" id="track" data-now="{now_x}"><div style="width:{width}px">'
            f'<div class="cols top" {grid}>{"".join(top)}</div>'
            f'<svg width="{width}" height="{H}" viewBox="0 0 {width} {H}">{"".join(svg)}</svg>'
            f'<div class="cols" {grid}>{"".join(bottom)}</div>'
            f'</div></div>')


def render(data):
    work = data["work"]
    stuck = [w for w in work if status(w)[0] in ("conflict", "fail", "nopr")]
    ready = [w for w in work if status(w)[0] == "ready"]
    same = overlaps(work)
    if stuck:
        headline = ("bad", f"有 {len(stuck)} 件卡住了", "看下面紅色的卡片，上面寫了要請誰處理。")
    elif same:
        a, b = same[0]
        headline = ("warn", f"{a['person']}和{b['person']}正在改同一個地方",
                    "後合併的那一位可能會遇到衝突，兩人先講好誰先合併。")
    elif ready:
        headline = ("ok", f"{len(ready)} 件做好了，等著合併", "沒有問題，按合併就好。")
    elif work:
        headline = ("ok", "一切正常", f"有 {len(work)} 件正在做，沒有衝突。")
    else:
        headline = ("ok", "一切正常，目前沒有人在改東西", "要開始做新東西時，讓 Claude 先開一個 PR 認領。")

    people = list(dict.fromkeys(list(MEMBERS.values()) + [w["person"] for w in work]))
    columns = ""
    for person in people:
        mine = [w for w in work if w["person"] == person]
        body = "".join(card(w) for w in mine) or '<p class="empty">目前沒有在做的東西</p>'
        columns += (f'<section><h3 class="who-head"><span class="avatar" style="background:{person_color(person)}">'
                    f'{esc(person[:1])}</span>{esc(person)}<span class="count">{len(mine)} 件</span></h3>{body}</section>')

    legend = "".join(f'<span class="legend"><i style="background:{person_color(p)}"></i>{esc(p)}</span>'
                     for p in MEMBERS.values())
    cats = "".join(f'<span class="legend">{cat_tag(c)} {esc(h)}</span>' for c, (_, h) in CATEGORIES.items())

    src = logo_src()
    logo = f'<img src="{src}" alt="Sparcode" width="92" height="28">' if src else '<b>Sparcode</b>'
    small_logo = f'<img src="{src}" alt="" width="66" height="20">' if src else ""
    icon = {"ok": ICON_OK, "bad": ICON_BAD, "warn": ICON_WARN}[headline[0]]

    return f"""<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>巨獸背上｜開發進度</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Mono:wght@500&family=Manrope:wght@400;600;700&family=Noto+Sans+TC:wght@400;500;700&display=swap" rel="stylesheet">
<style>
/* 顏色、字體、圓角取自 Sparcode 設計系統（Navy 負責結構、Carbon 負責閱讀、Gold 只標重點） */
:root {{ --fg:#212528; --fg2:#41464D; --muted:#6B7280; --line:#D8DBDF; --line-strong:#858D96;
  --bg:#FFFFFF; --subtle:#F5F6F7; --elevated:#EEF1F4;
  --navy:#203A59; --navy-50:#F2F6FA; --navy-200:#BFCFDE; --gold:#C7AA62; --gold-text:#8B6B28; --gold-50:#FBF8F0; --gold-200:#EADBB6;
  --ok:#14713F; --ok-line:#18864B; --ok-bg:#E8F5EE; --bad:#B0302A; --bad-line:#C7392F; --bad-bg:#FDECEA;
  --warn:#8A5300; --warn-line:#A46300; --warn-bg:#FFF4E0;
  --sans:Manrope,"Noto Sans TC","PingFang TC","Microsoft JhengHei",Arial,sans-serif;
  --mono:"IBM Plex Mono",ui-monospace,Menlo,Consolas,monospace; }}
* {{ box-sizing:border-box; }}
body {{ margin:0; background:var(--bg); color:var(--fg); font-family:var(--sans); font-size:16px; line-height:26px;
  -webkit-font-smoothing:antialiased; line-break:strict; text-wrap:pretty; }}
a {{ color:var(--navy); text-decoration:underline; text-underline-offset:3px; }}
a:hover {{ color:#15283E; }}
a:focus-visible, summary:focus-visible {{ outline:2px solid #34506B; outline-offset:2px; }}
.topnav {{ height:64px; border-bottom:1px solid var(--line); background:var(--bg); position:sticky; top:0; z-index:5; }}
.topnav .in {{ max-width:1280px; height:100%; margin:0 auto; padding:0 32px; display:flex; align-items:center; gap:16px; }}
.topnav img {{ height:28px; width:auto; display:block; }}
.topnav .sep {{ width:1px; height:24px; background:var(--line); }}
.product {{ font-weight:700; font-size:16px; }}
.product span {{ color:var(--fg2); font-weight:500; margin-left:6px; }}
.topnav .meta {{ margin-left:auto; font-family:var(--mono); font-size:12px; line-height:18px; letter-spacing:.04em; color:var(--muted); text-align:right; }}
.wrap {{ max-width:1280px; margin:0 auto; padding:32px 32px 64px; }}
section.block {{ padding-top:40px; margin-top:40px; border-top:1px solid var(--line); }}
.eyebrow {{ display:flex; align-items:center; gap:8px; margin:0 0 8px; font-family:var(--mono); font-weight:500;
  font-size:12px; line-height:18px; letter-spacing:.04em; text-transform:uppercase; color:var(--navy); }}
.eyebrow svg {{ fill:var(--gold); }}
h1, h2, h3 {{ margin:0; text-wrap:balance; }}
h2 {{ font-size:28px; line-height:36px; font-weight:700; margin-bottom:20px; }}
h3 {{ font-size:16px; line-height:24px; font-weight:600; margin-bottom:8px; }}
.soft {{ color:var(--muted); font-size:14px; line-height:22px; }}
.small {{ font-size:14px; line-height:22px; }}
.center {{ text-align:center; margin:0; font-size:14px; }}
.headline {{ display:flex; gap:14px; align-items:flex-start; padding:16px 20px; border:1px solid; border-radius:8px; }}
.headline.ok {{ background:var(--ok-bg); border-color:#B9DEC8; }} .headline.bad {{ background:var(--bad-bg); border-color:#F2C2BD; }}
.headline.warn {{ background:var(--warn-bg); border-color:#F0D3A3; }}
.headline .icon {{ flex:none; width:24px; height:24px; margin-top:2px; fill:none; stroke-width:1.75; stroke-linecap:round; stroke-linejoin:round; }}
.headline.ok .icon {{ stroke:var(--ok); }} .headline.bad .icon {{ stroke:var(--bad); }} .headline.warn .icon {{ stroke:var(--warn); }}
.headline b {{ font-size:20px; line-height:28px; display:block; }}
.headline p {{ margin:2px 0 0; color:var(--fg2); text-wrap:balance; }}
.people {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(320px,1fr)); gap:24px; }}
.who-head {{ font-size:18px; }}
.empty {{ color:var(--fg2); background:var(--subtle); border:1px dashed var(--line); border-radius:8px; padding:14px 16px; margin:0; font-size:15px; }}
.card {{ background:var(--bg); border:1px solid var(--line); border-left:4px solid var(--line); border-radius:8px; padding:14px 16px; margin-bottom:12px; }}
.card.ready {{ border-left-color:var(--ok-line); }} .card.draft {{ border-left-color:var(--warn-line); }}
.card.wait {{ border-left-color:var(--navy); }} .card.conflict, .card.fail, .card.nopr {{ border-left-color:var(--bad-line); }}
.card-top, .tl-top {{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; }}
.summary {{ margin:8px 0 6px; }}
.step {{ margin:0 0 6px; color:var(--fg2); font-size:15px; }}
.more {{ font-size:14px; }}
.badge {{ font-size:12px; line-height:20px; font-weight:600; padding:0 10px; border-radius:999px; white-space:nowrap; }}
.badge.ready {{ background:var(--ok-bg); color:var(--ok); }} .badge.draft {{ background:var(--warn-bg); color:var(--warn); }}
.badge.wait {{ background:var(--navy-50); color:var(--navy); }}
.badge.conflict, .badge.fail, .badge.nopr {{ background:var(--bad-bg); color:var(--bad); }}
.cat {{ font-size:12px; line-height:18px; padding:0 6px; border-radius:4px; border:1px solid; white-space:nowrap; }}
.cat.game {{ color:var(--gold-text); border-color:var(--gold-200); background:var(--gold-50); }}
.cat.tool {{ color:var(--fg2); border-color:var(--line); background:var(--subtle); }}
.cat.plan {{ color:var(--navy); border-color:var(--navy-200); background:var(--navy-50); }}
.rules {{ background:var(--subtle); border:1px solid var(--line); border-radius:8px; padding:12px 16px; margin:0 0 16px; color:var(--fg2); }}
.goals {{ border-collapse:collapse; width:100%; font-size:15px; border:1px solid var(--line); }}
.goals th, .goals td {{ border-bottom:1px solid var(--line); padding:8px 14px; text-align:left; }}
.goals thead th {{ background:var(--subtle); font-size:13px; color:var(--fg2); font-weight:600; }}
.goals td.have {{ font-weight:700; font-family:Manrope,var(--sans); }}
.bar {{ display:inline-block; width:90px; height:6px; border-radius:999px; background:var(--elevated); margin-right:8px; vertical-align:middle; overflow:hidden; }}
.bar i {{ display:block; height:100%; background:var(--navy); }}
.bar.done i {{ background:var(--ok-line); }}
span.done {{ color:var(--ok); font-weight:700; }}
.groups {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(240px,1fr)); gap:0; margin-top:24px; border-top:1px solid var(--line); }}
.group {{ padding:16px 20px 16px 0; border-bottom:1px solid var(--line); }}
.group ul {{ margin:0; padding-left:18px; font-size:15px; }}
.legend {{ display:inline-flex; align-items:center; gap:6px; margin-right:16px; font-size:14px; color:var(--fg2); }}
.legend i {{ width:22px; height:4px; border-radius:2px; display:inline-block; }}
.cols.top {{ align-items:end; }}
.cols.top > div {{ padding-bottom:0; }}
.stage-card {{ border:1px solid var(--line); border-radius:8px; background:var(--bg); padding:10px 12px; font-size:14px; line-height:22px; }}
.stage-card.passed {{ background:var(--subtle); color:var(--fg2); }}
.stage-card.next {{ border-color:var(--gold); box-shadow:inset 0 3px 0 var(--gold); }}
.stage-when {{ font-weight:700; }}
.stage-title {{ font-weight:700; font-size:15px; margin:2px 0; }}
.stage-card ul {{ margin:4px 0 0; padding-left:18px; }}
.check {{ margin:6px 0 0; color:var(--fg2); display:flex; gap:6px; align-items:baseline; }}
.check > b {{ white-space:nowrap; }}
.check .summary, .check details.fold .short {{ margin:0; color:var(--fg2); }}
.badge.passed {{ background:var(--elevated); color:var(--fg2); }} .badge.next {{ background:var(--gold-50); color:var(--gold-text); box-shadow:inset 0 0 0 1px var(--gold-200); }}
.badge.later {{ background:var(--subtle); color:var(--muted); box-shadow:inset 0 0 0 1px var(--line); }}
.stage-mark {{ fill:var(--bg); stroke:var(--navy); stroke-width:3; }}
.stage-mark.passed {{ fill:var(--navy); }}
.spark {{ fill:var(--gold); }}
.main-line.future {{ stroke:var(--navy-200); stroke-dasharray:2 10; stroke-width:6; }}
.stem.now {{ stroke:var(--navy); stroke-width:2; }}
.now-card {{ text-align:center; background:var(--navy); color:#fff; padding:8px 10px; font-size:15px; border-radius:6px; }}
.now-card .soft {{ color:var(--navy-200); }}
details.fold summary {{ list-style:none; cursor:pointer; }}
details.fold summary::-webkit-details-marker {{ display:none; }}
details.fold .short {{ color:var(--fg); }}
details.fold .toggle {{ margin-left:6px; font-size:12px; color:var(--navy); text-decoration:underline; text-underline-offset:3px; }}
details.fold[open] .short {{ display:none; }}
details.fold[open] .toggle::before {{ content:"收起"; }}
details.fold[open] .toggle {{ font-size:0; }}
details.fold[open] .toggle::before {{ font-size:12px; }}
details.fold.list[open] .short {{ display:inline; }}
.tl-card details.fold {{ margin:6px 0 4px; }}
.tl-card details.fold .summary {{ margin:4px 0 0; }}
.track {{ overflow-x:auto; background:var(--subtle); border:1px solid var(--line); border-radius:8px; padding:16px 0 12px; margin-top:12px; }}
.track svg {{ display:block; }}
.main-line {{ stroke:var(--navy); stroke-width:6; stroke-linecap:round; }}
.main-line.dashed {{ stroke-dasharray:4 8; stroke-width:4; }}
.branch {{ fill:none; stroke-width:3; }}
.branch.dashed {{ stroke-dasharray:7 6; }}
.merge-dot {{ fill:var(--bg); stroke:var(--navy); stroke-width:3; }}
.now-dot {{ fill:var(--navy); stroke:var(--bg); stroke-width:4; }}
.open-dot {{ fill:var(--bg); stroke-width:3; }}
.stem {{ stroke:var(--line-strong); stroke-width:1; }}
.cols {{ display:grid; align-items:start; }}
.cols > div {{ padding:0 10px; }}
.tl-card {{ border:1px solid var(--line); border-radius:8px; background:var(--bg); padding:10px 12px; font-size:15px; }}
.tl-card .summary {{ margin:6px 0 4px; }}
.tl-card.open {{ border-style:dashed; border-top:3px dashed var(--line); }}
.tl-card.open.ready {{ border-top-color:var(--ok-line); }} .tl-card.open.draft {{ border-top-color:var(--warn-line); }}
.tl-card.open.wait {{ border-top-color:var(--navy); }}
.tl-card.open.conflict, .tl-card.open.fail, .tl-card.open.nopr {{ border-top-color:var(--bad-line); }}
.tl-who {{ font-weight:700; font-size:14px; }}
footer {{ border-top:1px solid var(--line); margin-top:64px; }}
footer .in {{ max-width:1280px; margin:0 auto; padding:20px 32px 32px; display:flex; align-items:center; gap:12px; flex-wrap:wrap; color:var(--muted); font-size:14px; }}
footer img {{ height:20px; width:auto; }}
.ic {{ fill:none; stroke:currentColor; stroke-width:1.75; stroke-linecap:round; stroke-linejoin:round; flex:none; }}
.badge, .cat {{ display:inline-flex; align-items:center; gap:4px; }}
.cat .ic {{ stroke-width:2; }}
.avatar {{ display:inline-grid; place-items:center; width:28px; height:28px; border-radius:999px; color:#fff;
  font-size:14px; font-weight:700; margin-right:10px; vertical-align:middle; }}
.who-head {{ display:flex; align-items:center; border:0; padding:0; }}
.count {{ margin-left:8px; font-size:13px; font-weight:500; color:var(--muted); font-family:var(--mono); }}
.play {{ display:flex; gap:24px; align-items:center; flex-wrap:wrap; padding:20px 24px; border:1px solid var(--line);
  border-radius:8px; background:var(--subtle); }}
.play b {{ font-size:17px; }}
.play p {{ margin:4px 0 0; }}
.play.off {{ gap:14px; color:var(--fg2); }}
.play.off .ic {{ color:var(--muted); }}
.play-btn {{ display:inline-flex; align-items:center; gap:10px; height:52px; padding:0 26px; border-radius:6px;
  background:var(--navy); color:#fff; font-size:18px; font-weight:700; text-decoration:none; white-space:nowrap; }}
.play-btn:hover {{ background:#192F49; color:#fff; }}
.play-btn svg {{ fill:var(--gold); }}
.play .note {{ display:flex; align-items:center; gap:6px; color:var(--warn); font-size:14px; }}
.facts {{ list-style:none; padding:0; margin:0 0 20px; display:grid; grid-template-columns:repeat(auto-fit,minmax(200px,1fr));
  border:1px solid var(--line); border-radius:8px; }}
.facts li {{ padding:14px 16px; display:grid; grid-template-columns:auto 1fr; column-gap:12px; align-items:center;
  border-right:1px solid var(--line); }}
.facts li:last-child {{ border-right:0; }}
.facts .ic {{ grid-row:span 2; color:var(--navy); }}
.facts b {{ font-family:Manrope,var(--sans); font-size:22px; line-height:28px; }}
.facts span {{ font-size:13px; line-height:19px; color:var(--fg2); }}
.row-name {{ display:inline-flex; align-items:center; gap:8px; }}
.row-name .ic {{ color:var(--navy); }}
.group h3 {{ display:flex; align-items:center; gap:8px; }}
.group h3 .ic {{ color:var(--navy); }}
ul.things {{ list-style:none; padding:0; margin:0; display:grid; gap:10px; }}
ul.things li {{ display:flex; gap:10px; align-items:flex-start; font-size:14px; line-height:20px; }}
.sprite {{ flex:none; background:#4f6b3a; border-radius:6px; padding:3px; box-sizing:content-box; }}
@media (max-width:599px) {{
  .facts li {{ border-right:0; border-bottom:1px solid var(--line); }}
  .play-btn {{ width:100%; justify-content:center; }}
  .topnav .in, .wrap, footer .in {{ padding-left:16px; padding-right:16px; }}
  .topnav .meta, .topnav .sep {{ display:none; }}
  h2 {{ font-size:22px; line-height:30px; }}
  .people {{ grid-template-columns:1fr; }}
}}
</style>
</head>
<body>
<header class="topnav"><div class="in">
  {logo}<span class="sep"></span>
  <span class="product">巨獸背上<span>開發進度</span></span>
  <span class="meta">資料時間 {when_text(data["generated"])}<br>視窗開著時每分鐘自動更新</span>
</div></header>
<main class="wrap">
<div class="headline {headline[0]}">{icon}<div><b>{esc(headline[1])}</b><p>{esc(headline[2])}</p></div></div>

<section class="block">
{eyebrow("01", "PLAY")}
<h2>玩玩看現在的遊戲</h2>
{play_section(data)}
</section>

<section class="block">
{eyebrow("02", "PEOPLE")}
<h2>誰正在做什麼</h2>
<div class="people">{columns}</div>
<p class="soft small" style="margin-top:12px">想對某件事留言：點卡片上的「看詳細・留言」，在 GitHub 頁面最下面的留言框寫。對方和對方的 Claude 都看得到。</p>
</section>

<section class="block">
{eyebrow("03", "TIMELINE")}
<h2>時間軸</h2>
<div>{legend}{cats}</div>
{timeline(data)}
<p class="soft small">深藍粗線是整個專案的時間軸，打開時「今天」在中間：左邊是做過的事，右邊是接下來的計畫。<b>線的上面</b>是規劃好的階段，金色星號是下一站；<b>線的下面</b>是實際做的更新：每一段彎線是一次更新，顏色代表誰做的；從「今天」用虛線接出去的是還在做的。</p>
</section>

<section class="block">
{eyebrow("04", "CONTENT")}
<h2>遊戲現在有什麼</h2>
{content_section(data["data_gd"])}
</section>
</main>
<footer><div class="in">{small_logo}<span>Sparcode 內部工具・只給兩位成員看</span>
<a href="https://github.com/{esc(data.get("repo", "j0908966609-cmd/sparcode-monster-game"))}/pulls" style="margin-left:auto">GitHub 上所有進行中的工作</a></div></footer>
<script>
// 每分鐘重新載入 (看進度 的視窗會在背景把這個檔案換成最新版), 重新載入後回到原本的位置。
(function () {{
  var t = document.getElementById("track");
  var saved = JSON.parse(sessionStorage.getItem("progress-scroll") || "null");
  function center() {{ if (t) t.scrollLeft = Number(t.dataset.now) - t.clientWidth / 2; }}
  if (saved) {{
    window.scrollTo(0, saved.y);
    if (saved.centered) center(); else if (t) t.scrollLeft = saved.x;
  }} else {{
    center();
  }}
  setInterval(function () {{
    if (document.querySelector("details[open]")) return;  // 正在看展開的內容, 先不重載
    var centered = t ? Math.abs(t.scrollLeft - (Number(t.dataset.now) - t.clientWidth / 2)) < 5 : true;
    sessionStorage.setItem("progress-scroll", JSON.stringify({{ y: window.scrollY, x: t ? t.scrollLeft : 0, centered: centered }}));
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
