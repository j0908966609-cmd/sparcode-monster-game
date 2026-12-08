"""產生「開發進度」網頁：給兩位成員看的，用白話寫，不放技術細節。

GitHub 上由 .github/workflows/dashboard.yml 在有人推送、開 PR、合併時執行，
把網頁存到 dashboard 分支。成員雙擊 看進度.command / 看進度.cmd 打開，
視窗開著時每分鐘再抓一次，網頁也每分鐘重新載入。
只用 Python 標準函式庫和 GitHub Actions 內建的 gh 指令。

每次更新的白話內容取自 PR 說明的「## 白話說明」段落（規則寫在 AGENTS.md）。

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
HISTORY_SHOWN = 30  # 時間線上列幾次更新

# GitHub 帳號 -> 網頁上顯示的名字
MEMBERS = {"jefferysha0627": "沙子軒", "j0908966609-cmd": "蔡凱昀"}
PERSON_COLORS = ["#1d5fa8", "#b4571a", "#6b4fa0", "#2f7d3b"]
IGNORED_BRANCHES = {"main", "dashboard"}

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

    return {"generated": datetime.now(timezone.utc).isoformat(), "work": work, "history": history,
            "total_merges": len(merged), "data_gd": git("show", "origin/main:data.gd")}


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
    rules = (f"一局要撐過 {int(const(text, 'NIGHTS_TO_WIN'))} 個夜晚。白天 {int(const(text, 'DAY_LEN'))} 秒，"
             f"巨獸往前走，英雄出去打怪、收集養分；晚上 {int(const(text, 'NIGHT_LEN'))} 秒，巨獸停下來被怪圍攻。"
             f"巨獸背上有 {slot_count(text)} 個蓋塔的位置，"
             f"英雄最多同時帶 {int(const(text, 'WEAPON_SLOTS'))} 種武器。")
    return counts, lists, rules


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


def when_text(iso):
    t = datetime.fromisoformat(iso.replace("Z", "+00:00")).astimezone(TAIPEI)
    return f"{t.month}/{t.day} {t:%H:%M}"


def person_color(person):
    names = list(MEMBERS.values())
    return PERSON_COLORS[names.index(person) % len(PERSON_COLORS)] if person in names else "#6b645a"


def is_worktree(branch):
    return branch.startswith(("worktree-", "worktree/", "wt/"))


def cat_tag(code):
    name, hint = CATEGORIES[code]
    return f'<span class="cat {code}" title="{esc(hint)}">{name}</span>'


def card(w):
    code, label, step = status(w)
    worktree = '<span class="soft">・在 worktree 上做</span>' if is_worktree(w["branch"]) else ""
    return f"""
<article class="card {code}">
  <div class="card-top"><span class="badge {code}">{label}</span>{cat_tag(w["category"])}
    <span class="soft">{when_text(w["started"])} 開始{worktree}</span></div>
  <p class="summary">{esc(w["summary"])}</p>
  <p class="step">{esc(step)}</p>
  <a class="more" href="{esc(w["url"])}">在 GitHub 上看</a>
</article>"""


def content_section(text):
    counts, lists, rules = game_content(text)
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
        rows += f"<tr><th>{esc(item)}</th><td class='have'>{have}</td>{cells}</tr>"
    groups = ""
    for title, items in lists:
        lis = "".join(f"<li><b>{esc(n)}</b>　{esc(d)}</li>" for n, d in items)
        groups += f'<div class="group"><h3>{esc(title)}（{len(items)}）</h3><ul>{lis}</ul></div>'
    return f"""
<p class="rules">{esc(rules)}</p>
<table class="goals"><thead><tr><th></th><th>現在</th>{head}</tr></thead><tbody>{rows}</tbody></table>
<p class="soft small">目標來自立案結論的內容量表。綠色代表已經達到。</p>
<div class="groups">{groups}</div>"""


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
  <a class="more" href="{esc(item["url"])}">詳細</a>
</article>"""
        elif kind == "stage":
            passed = parse_day(item["at"]) <= now
            state = "passed" if passed else ("next" if item is next_stage else "later")
            label = {"passed": "已過", "next": "下一站", "later": "之後"}[state]
            svg.append(f'<line x1="{cx}" y1="0" x2="{cx}" y2="{MAIN_Y - 10}" class="stem"/>')
            svg.append(f'<rect x="{cx - 9}" y="{MAIN_Y - 9}" width="18" height="18" transform="rotate(45 {cx} {MAIN_Y})" '
                       f'class="stage-mark {state}"/>')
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
    <span class="badge {code}">{label}</span></div>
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
        columns += (f'<section><h3 class="who-head" style="border-color:{person_color(person)}">'
                    f'{esc(person)}</h3>{body}</section>')

    legend = "".join(f'<span class="legend"><i style="background:{person_color(p)}"></i>{esc(p)}</span>'
                     for p in MEMBERS.values())
    cats = "".join(f'<span class="legend">{cat_tag(c)} {esc(h)}</span>' for c, (_, h) in CATEGORIES.items())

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
body {{ margin:0; background:var(--bg); color:var(--ink); line-height:1.65; font-size:16px;
  font-family:-apple-system,BlinkMacSystemFont,"PingFang TC","Microsoft JhengHei","Noto Sans CJK TC",sans-serif; }}
a {{ color:var(--wait); text-decoration:none; }}
a:hover {{ text-decoration:underline; }}
.wrap {{ max-width:1100px; margin:0 auto; padding:28px 24px 60px; }}
header {{ display:flex; justify-content:space-between; align-items:baseline; flex-wrap:wrap; gap:8px; }}
h1 {{ font-size:24px; margin:0; }}
h2 {{ font-size:19px; margin:40px 0 12px; padding-bottom:6px; border-bottom:2px solid var(--line); }}
h3 {{ font-size:16px; margin:0 0 8px; }}
.soft {{ color:var(--sub); font-size:14px; }}
.small {{ font-size:13px; }}
.center {{ text-align:center; margin:0; font-size:14px; }}
.headline {{ margin:18px 0 0; padding:18px 20px; border-left:6px solid; background:var(--panel); }}
.headline.ok {{ border-color:var(--ok); }} .headline.bad {{ border-color:var(--bad); }} .headline.warn {{ border-color:var(--warn); }}
.headline b {{ font-size:21px; display:block; }}
.headline p {{ margin:4px 0 0; color:var(--sub); }}
.people {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(320px,1fr)); gap:24px; }}
.who-head {{ border-left:5px solid; padding-left:8px; font-size:17px; }}
.empty {{ color:var(--sub); background:var(--panel); border:1px dashed var(--line); padding:14px; margin:0; }}
.card {{ background:var(--panel); border:1px solid var(--line); border-left:5px solid var(--line); padding:14px 16px; margin-bottom:12px; }}
.card.ready {{ border-left-color:var(--ok); }} .card.draft {{ border-left-color:var(--warn); }}
.card.wait {{ border-left-color:var(--wait); }} .card.conflict, .card.fail, .card.nopr {{ border-left-color:var(--bad); }}
.card-top, .tl-top {{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; }}
.summary {{ margin:8px 0 6px; }}
.step {{ margin:0 0 6px; color:var(--sub); font-size:15px; }}
.more {{ font-size:13px; }}
.badge {{ font-size:13px; font-weight:700; padding:1px 8px; border-radius:3px; white-space:nowrap; }}
.badge.ready {{ background:var(--ok-bg); color:var(--ok); }} .badge.draft {{ background:var(--warn-bg); color:var(--warn); }}
.badge.wait {{ background:var(--wait-bg); color:var(--wait); }}
.badge.conflict, .badge.fail, .badge.nopr {{ background:var(--bad-bg); color:var(--bad); }}
.cat {{ font-size:12px; padding:0 6px; border-radius:3px; border:1px solid; white-space:nowrap; }}
.cat.game {{ color:#7a3e00; border-color:#e0b27a; background:#fff4e5; }}
.cat.tool {{ color:#4a5560; border-color:#c3cad1; background:#f1f3f5; }}
.cat.plan {{ color:#4b3f73; border-color:#c8bfe3; background:#f3f0fa; }}
.rules {{ background:var(--panel); border:1px solid var(--line); padding:12px 16px; margin:0 0 14px; }}
.goals {{ border-collapse:collapse; background:var(--panel); width:100%; font-size:15px; }}
.goals th, .goals td {{ border-bottom:1px solid var(--line); padding:7px 12px; text-align:left; }}
.goals thead th {{ font-size:14px; color:var(--sub); font-weight:600; }}
.goals td.have {{ font-weight:700; }}
.bar {{ display:inline-block; width:90px; height:8px; background:#ece8e1; margin-right:8px; vertical-align:middle; }}
.bar i {{ display:block; height:100%; background:var(--warn); }}
.bar.done i {{ background:var(--ok); }}
span.done {{ color:var(--ok); font-weight:700; }}
.groups {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(240px,1fr)); gap:14px; margin-top:16px; }}
.group {{ background:var(--panel); border:1px solid var(--line); padding:12px 16px; }}
.group ul {{ margin:0; padding-left:18px; font-size:15px; }}
.legend {{ display:inline-flex; align-items:center; gap:5px; margin-right:16px; font-size:13px; color:var(--sub); }}
.legend i {{ width:22px; height:5px; display:inline-block; }}
.cols.top {{ align-items:end; }}
.cols.top > div {{ padding-bottom:0; }}
.stage-card {{ border:1px solid var(--line); border-bottom:3px solid #8a7a5c; background:#fbf8f2; padding:8px 12px; font-size:14px; }}
.stage-card.passed {{ opacity:.6; }}
.stage-card.next {{ border-bottom-color:var(--warn); background:#fffaf0; }}
.stage-when {{ font-weight:700; }}
.stage-title {{ font-weight:700; font-size:15px; margin:2px 0; }}
.stage-card ul {{ margin:4px 0 0; padding-left:18px; }}
.check {{ margin:6px 0 0; color:var(--sub); display:flex; gap:6px; align-items:baseline; }}
.check > b {{ white-space:nowrap; }}
.check .summary, .check details.fold .short {{ margin:0; color:var(--sub); }}
.badge.passed {{ background:#ece8e1; color:var(--sub); }} .badge.next {{ background:var(--warn-bg); color:var(--warn); }}
.badge.later {{ background:#f1efe9; color:var(--sub); }}
.stage-mark {{ fill:#fbf8f2; stroke:#8a7a5c; stroke-width:3; }}
.stage-mark.next {{ fill:var(--warn); stroke:var(--warn); }}
.stage-mark.passed {{ fill:#8a7a5c; }}
.main-line.future {{ stroke:#b9ad99; stroke-dasharray:2 10; stroke-width:6; }}
.stem.now {{ stroke:var(--main); stroke-width:3; }}
.now-card {{ text-align:center; background:var(--main); color:#fff; padding:8px 10px; font-size:15px; }}
.now-card .soft {{ color:#e8e1d4; }}
details.fold summary {{ list-style:none; cursor:pointer; }}
details.fold summary::-webkit-details-marker {{ display:none; }}
details.fold .short {{ color:var(--ink); }}
details.fold .toggle {{ margin-left:6px; font-size:12px; color:var(--wait); }}
details.fold[open] .short {{ display:none; }}
details.fold[open] .toggle::before {{ content:"收起"; }}
details.fold[open] .toggle {{ font-size:0; }}
details.fold[open] .toggle::before {{ font-size:12px; }}
details.fold.list[open] .short {{ display:inline; }}
.tl-card details.fold {{ margin:6px 0 4px; }}
.tl-card details.fold .summary {{ margin:4px 0 0; }}
.track {{ overflow-x:auto; background:var(--panel); border:1px solid var(--line); padding:14px 0 10px; margin-top:8px; }}
.track svg {{ display:block; }}
.main-line {{ stroke:var(--main); stroke-width:6; stroke-linecap:round; }}
.main-line.dashed {{ stroke-dasharray:4 8; stroke-width:4; }}
.branch {{ fill:none; stroke-width:4; }}
.branch.dashed {{ stroke-dasharray:7 6; }}
.merge-dot {{ fill:var(--panel); stroke:var(--main); stroke-width:4; }}
.now-dot {{ fill:var(--main); }}
.open-dot {{ fill:var(--panel); stroke-width:4; }}
.stem {{ stroke:var(--line); stroke-width:2; }}
.cols {{ display:grid; align-items:start; }}
.cols > div {{ padding:0 10px; }}
.tl-card {{ border:1px solid var(--line); border-top:3px solid var(--main); background:#fdfcfa; padding:10px 12px; font-size:15px; }}
.tl-card .summary {{ margin:6px 0 4px; }}
.tl-card.open {{ border-top-style:dashed; }}
.tl-card.open.ready {{ border-top-color:var(--ok); }} .tl-card.open.draft {{ border-top-color:var(--warn); }}
.tl-card.open.wait {{ border-top-color:var(--wait); }}
.tl-card.open.conflict, .tl-card.open.fail, .tl-card.open.nopr {{ border-top-color:var(--bad); }}
.tl-who {{ font-weight:700; font-size:14px; }}
</style>
</head>
<body><div class="wrap">
<header><h1>巨獸背上｜開發進度</h1>
<span class="soft">資料時間 {when_text(data["generated"])}・「看進度」的視窗開著時，每分鐘自動更新</span></header>

<div class="headline {headline[0]}"><b>{esc(headline[1])}</b><p>{esc(headline[2])}</p></div>

<h2>誰正在做什麼</h2>
<div class="people">{columns}</div>

<h2>時間軸</h2>
<div>{legend}{cats}</div>
{timeline(data)}
<p class="soft small">黑色粗線是整個專案的時間軸，打開時「今天」在中間：左邊是做過的事，右邊是接下來的計畫。<b>線的上面</b>是規劃好的階段（◆），<b>線的下面</b>是實際做的更新：每一段彎線是一次更新，顏色代表誰做的；從「今天」用虛線接出去的是還在做的。</p>

<h2>遊戲現在有什麼</h2>
{content_section(data["data_gd"])}
</div>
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
