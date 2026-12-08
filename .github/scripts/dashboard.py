"""產生「進度看板」議題的內容：main 主線、合併紀錄、進行中的分支和 PR。

由 .github/workflows/dashboard.yml 在每次推送、PR 變動時執行。
只用 Python 標準函式庫和 GitHub Actions 內建的 gh 指令。

本機試跑（只印出內容，不寫入 GitHub）：
    python3 .github/scripts/dashboard.py --print
"""

import json
import os
import re
import subprocess
import sys
import time
from urllib.parse import quote
from datetime import datetime, timedelta, timezone

TITLE = "📊 進度看板"
LABEL = "進度看板"
MARKER = "<!-- progress-dashboard -->"
MERGES_IN_GRAPH = 5  # 時間線上畫幾次合併
MERGES_SHOWN = 10  # 「最近合併」列幾筆
TAIPEI = timezone(timedelta(hours=8))


def gh(path, method="GET", fields=None):
    cmd = ["gh", "api", "-X", method, path]
    for key, value in (fields or {}).items():
        cmd += ["-f", f"{key}={value}"]
    done = subprocess.run(cmd, capture_output=True, text=True)
    if done.returncode != 0:
        sys.exit(f"gh api {method} {path} 失敗：{done.stderr.strip()}")
    out = done.stdout
    return json.loads(out) if out.strip() else None


def git(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True, text=True).stdout


def repo_name():
    if os.environ.get("GITHUB_REPOSITORY"):
        return os.environ["GITHUB_REPOSITORY"]
    url = git("remote", "get-url", "origin").strip()
    return re.search(r"([^/:]+/[^/]+?)(\.git)?/?$", url).group(1)


# GitHub 帳號 -> 看板上顯示的稱呼 (和 docs/立案/立案結論.md 一致)
MEMBERS = {"jefferysha0627": "成員一", "j0908966609-cmd": "成員二"}

# 檔案 -> 遊戲的哪個部分 (由上往下比對, 先符合的算)
AREAS = [
    ("logic/weapons", "武器"), ("logic/enemies", "敵人"), ("logic/towers", "塔"),
    ("logic/gather", "採集"), ("logic/levelup", "升級"), ("logic/hero", "英雄"),
    ("logic/", "遊戲邏輯"), ("sim.gd", "遊戲主流程"), ("data.gd", "數值"),
    ("view/", "畫面"), ("game.gd", "操作"), ("sfx.gd", "音效"),
    ("tests/", "測試"), ("docs/", "規劃文件"), (".github/", "自動化工具"),
    ("開始遊戲", "啟動檔"), ("README", "說明文件"), ("AGENTS", "說明文件"), ("CLAUDE", "說明文件"),
    ("reports/", "市場調研"), ("research_notes/", "市場調研"),
    ("project.godot", "專案設定"), ("main.tscn", "專案設定"), (".git", "專案設定"),
]
AREA_ORDER = []
for _, _name in AREAS:
    if _name not in AREA_ORDER:
        AREA_ORDER.append(_name)


def who(login):
    return MEMBERS.get(login, login)


def local_time(iso):
    t = datetime.fromisoformat(iso.replace("Z", "+00:00")).astimezone(TAIPEI)
    return t.strftime("%m/%d %H:%M")


def oneline(text, limit=40):
    text = " ".join(str(text).split()).replace("|", "／")
    return text if len(text) <= limit else text[: limit - 1] + "…"


def node_text(text, limit=14):
    """Mermaid 方塊裡的文字：拿掉會破壞語法的字元。"""
    text = re.sub(r'["\\<>\[\]{}()|#;]', " ", str(text))
    return oneline(text, limit)


def areas(paths):
    found = []
    for path in paths:
        if path.endswith(".uid"):
            continue
        name = next((a for prefix, a in AREAS if path.startswith(prefix)), "其他")
        if name not in found:
            found.append(name)
    found.sort(key=lambda a: AREA_ORDER.index(a) if a in AREA_ORDER else len(AREA_ORDER))
    return "、".join(found) or "（沒有改檔案）"


def file_list(paths, limit=8):
    paths = [p for p in paths if not p.endswith(".uid")]
    shown = "、".join(f"`{p}`" for p in paths[:limit])
    return shown + (f" 等 {len(paths)} 個" if len(paths) > limit else "")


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


def main_history(repo):
    """main 的第一父系歷史（最新在前）：每個合併提交對應一個 PR。"""
    git("fetch", "--quiet", "origin", "main")
    log = git("log", "--first-parent", "--format=%H%x1f%s%x1f%cI", "-n", "200", "origin/main")
    items = []
    for line in log.strip().splitlines():
        sha, subject, when = line.split("\x1f")
        m = re.match(r"Merge pull request #(\d+)", subject)
        items.append({"sha": sha, "when": when, "pr": int(m.group(1)) if m else None})
    return items


def build(repo):
    history = main_history(repo)
    open_prs = sorted(gh(f"repos/{repo}/pulls?state=open&per_page=100"), key=lambda p: p["number"])
    branches = [b["name"] for b in gh(f"repos/{repo}/branches?per_page=100")]

    # ---- 進行中的 PR ----
    work = []
    for pr in open_prs:
        detail, conflict = conflict_of(repo, pr["number"])
        files = [f["filename"] for f in gh(f"repos/{repo}/pulls/{pr['number']}/files?per_page=100")]
        behind = gh(f"repos/{repo}/compare/main...{pr['head']['sha']}")["behind_by"]
        tests = tests_of(repo, pr["head"]["sha"])
        person = who(pr["user"]["login"])
        if conflict:
            state, icon, next_step = "conflict", "⚠️", f"跟 main 有衝突。{person}要先把最新的 main 合進自己的分支、解決衝突，再推上來"
        elif tests == "fail":
            state, icon, next_step = "fail", "❌", f"自動測試沒過。{person}要先修好"
        elif pr["draft"]:
            state, icon, next_step = "draft", "🛠️", f"{person}還在做（草稿）。另一位請先不要動同樣的東西"
        elif tests == "running" or conflict is None:
            state, icon, next_step = "wait", "⏳", "自動檢查跑中，等一兩分鐘"
        else:
            state, icon, next_step = "ready", "✅", "做完了，可以合併：打開 PR，按 Merge pull request（選 Create a merge commit）"
        work.append({"pr": pr, "person": person, "files": files, "behind": behind, "state": state,
                     "icon": icon, "next": next_step, "detail": detail, "tests": tests})

    # ---- 沒開 PR 的分支 ----
    pr_heads = {p["head"]["ref"] for p in open_prs}
    loose = []
    for name in branches:
        if name == "main" or name in pr_heads:
            continue
        compare = gh(f"repos/{repo}/compare/main...{name}")
        if compare["ahead_by"] == 0:
            continue  # 已經全部合進 main 的舊分支
        last = compare["commits"][-1]
        login = (last.get("author") or {}).get("login")
        loose.append({"name": name, "person": who(login) if login else last["commit"]["author"]["name"],
                      "message": last["commit"]["message"].splitlines()[0],
                      "files": [f["filename"] for f in compare.get("files", [])],
                      "when": last["commit"]["committer"]["date"]})

    # ---- 合併紀錄 ----
    merges = []
    for item in history:
        if item["pr"] is None or len(merges) >= MERGES_SHOWN:
            continue
        pr = gh(f"repos/{repo}/pulls/{item['pr']}")
        files = [f["filename"] for f in gh(f"repos/{repo}/pulls/{item['pr']}/files?per_page=100")]
        merges.append({"pr": pr, "when": item["when"], "files": files, "person": who(pr["user"]["login"])})
    total_merges = sum(1 for h in history if h["pr"] is not None)

    # ---- 會不會互相衝突: 兩個進行中的工作改到同一個檔案 ----
    overlaps = []
    for i, a in enumerate(work):
        for b in work[i + 1:]:
            same = sorted(set(a["files"]) & set(b["files"]))
            if same:
                overlaps.append((a, b, same))

    # ================= 組合內容 =================
    now = datetime.now(TAIPEI).strftime("%m/%d %H:%M")
    out = [MARKER, f"# {TITLE}", "",
           f"> 最後更新：{now}（台灣時間）。有人推送、開 PR、合併時自動更新，重新整理頁面就能看到。", ""]

    # 1. 一句話總結 + 要處理的事
    todo = []
    for w in work:
        if w["state"] in ("conflict", "fail", "ready"):
            todo.append(f"{w['icon']} **#{w['pr']['number']} {oneline(w['pr']['title'], 30)}**：{w['next']}")
    for a, b, same in overlaps:
        todo.append(f"🔀 **#{a['pr']['number']}** 和 **#{b['pr']['number']}** 都改到 {file_list(same, 3)}。"
                    f"後合併的那個可能要處理衝突，建議兩人先講好")
    for l in loose:
        todo.append(f"👻 {l['person']}的分支 `{oneline(l['name'], 30)}` 還沒開 PR，對方看不到在做什麼。請開一個 Draft PR")

    out += ["## 現在的狀況", ""]
    if work:
        doing = "、".join(f"{w['person']}在做「{oneline(w['pr']['title'], 20)}」" for w in work)
        out.append(f"**{len(work)} 件工作進行中**：{doing}。")
    else:
        out.append("**目前沒有進行中的工作。** 開工前記得先開 Draft PR 認領。")
    out.append("")
    if todo:
        out += ["**需要處理：**", ""] + [f"- {t}" for t in todo]
    else:
        out.append("✅ 沒有衝突，也沒有需要處理的事。")
    out.append("")

    # 2. 時間線
    out += ["## 時間線", "", "直的這一串是 `main`（大家共用、隨時能玩的版本），由上往下越來越新；"
            "最下面用虛線接出去的是還沒合併的工作。", "", "```mermaid", "flowchart TB"]
    recent = list(reversed(merges[:MERGES_IN_GRAPH]))
    names = []
    if total_merges > len(recent):
        out.append('  older(["更早的 %d 次合併"]):::old' % (total_merges - len(recent)))
        names.append("older")
    for m in recent:
        key = f"m{m['pr']['number']}"
        out.append(f'  {key}["#{m["pr"]["number"]} {node_text(m["pr"]["title"])}<br/>{local_time(m["when"])}"]:::done')
        names.append(key)
    out.append('  now(("現在的 main")):::main')
    names.append("now")
    out.append("  " + " --> ".join(names))
    for w in work:
        key = f"w{w['pr']['number']}"
        label = {"conflict": "有衝突", "fail": "測試沒過", "draft": "還在做", "wait": "檢查中", "ready": "可以合併"}[w["state"]]
        out.append(f'  now -.- {key}["#{w["pr"]["number"]} {node_text(w["pr"]["title"])}<br/>{w["person"]}・{label}"]:::{w["state"]}')
    for i, l in enumerate(loose):
        out.append(f'  now -.- b{i}["{node_text(l["name"])}<br/>{l["person"]}・沒有 PR"]:::conflict')
    out += ["  classDef old fill:#f6f8fa,stroke:#d1d9e0,color:#59636e",
            "  classDef done fill:#ffffff,stroke:#8c959f,color:#1f2328",
            "  classDef main fill:#1f2328,stroke:#1f2328,color:#ffffff",
            "  classDef ready fill:#dafbe1,stroke:#1a7f37,color:#1f2328",
            "  classDef draft fill:#fff8c5,stroke:#9a6700,color:#1f2328",
            "  classDef wait fill:#ddf4ff,stroke:#0969da,color:#1f2328",
            "  classDef fail fill:#ffebe9,stroke:#cf222e,color:#1f2328",
            "  classDef conflict fill:#ffebe9,stroke:#cf222e,color:#1f2328",
            "```", ""]

    # 3. 進行中的工作 (一件一段, 手機也好讀)
    out += ["## 進行中的工作", ""]
    if not work and not loose:
        out += ["（沒有）", ""]
    for w in work:
        pr = w["pr"]
        out += [f"### {w['icon']} [#{pr['number']}]({pr['html_url']}) {oneline(pr['title'], 60)}", "",
                f"- **誰在做：** {w['person']}",
                f"- **動到遊戲的：** {areas(w['files'])}",
                f"- **下一步：** {w['next']}"]
        if w["behind"] and w["state"] != "conflict":
            out.append(f"- **提醒：** main 在這之後又合併了新東西，合併前最好先把 main 合進來再測一次")
        out.append("")
    for l in loose:
        out += [f"### 👻 `{oneline(l['name'], 50)}`（還沒開 PR）", "",
                f"- **誰在做：** {l['person']}",
                f"- **最後一次提交：** {oneline(l['message'], 60)}（{local_time(l['when'])}）",
                f"- **動到遊戲的：** {areas(l['files'])}", ""]

    # 4. 最近合併
    out += ["## 最近合併進 main 的東西", ""]
    for m in merges:
        pr = m["pr"]
        out.append(f"- **{local_time(m['when'])}**　[#{pr['number']}]({pr['html_url']}) {oneline(pr['title'], 50)}"
                   f"<br/>　{m['person']}・動到：{areas(m['files'])}")
    out += ["", f"main 上一共合併過 {total_merges} 次。", ""]

    # 5. 技術細節 (預設收起來)
    out += ["<details><summary>技術細節（檔案、行數）</summary>", ""]
    for w in work:
        d = w["detail"]
        tests = {"pass": "通過", "fail": "沒過", "running": "跑中"}[w["tests"]]
        out.append(f"- #{d['number']}：分支 `{d['head']['ref']}`，+{d['additions']} −{d['deletions']} 行，"
                   f"落後 main {w['behind']} 個提交，自動測試{tests}。檔案：{file_list(w['files'])}")
    for m in merges:
        pr = m["pr"]
        out.append(f"- #{pr['number']}（已合併）：+{pr['additions']} −{pr['deletions']} 行。檔案：{file_list(m['files'])}")
    out += ["", "</details>", "", "---",
            "<sub>由 `.github/workflows/dashboard.yml` 自動產生，手動修改會被蓋掉。想改格式請改 `.github/scripts/dashboard.py`。</sub>"]
    return "\n".join(out) + "\n"


def publish(repo, body):
    issues = gh(f"repos/{repo}/issues?state=all&labels={quote(LABEL)}&per_page=10") or []
    mine = [i for i in issues if MARKER in (i.get("body") or "")]
    if mine:
        issue = mine[0]
        fields = {"body": body}
        if issue["state"] != "open":
            fields["state"] = "open"
        gh(f"repos/{repo}/issues/{issue['number']}", "PATCH", fields)
        print(f"updated issue #{issue['number']}")
        return
    # 標籤不存在就先建立 (已存在時 GitHub 會回錯誤, 直接忽略)
    subprocess.run(["gh", "api", "-X", "POST", f"repos/{repo}/labels", "-f", f"name={LABEL}",
                    "-f", "color=e0a84e", "-f", "description=自動更新的進度看板"], capture_output=True)
    created = gh(f"repos/{repo}/issues", "POST", {"title": TITLE, "body": body, "labels[]": LABEL})
    print(f"created issue #{created['number']}")


if __name__ == "__main__":
    repo = repo_name()
    body = build(repo)
    if "--print" in sys.argv:
        print(body)
    else:
        publish(repo, body)
