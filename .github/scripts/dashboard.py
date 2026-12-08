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
MERGES_IN_GRAPH = 8
MERGES_IN_TABLE = 20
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


def local_time(iso):
    t = datetime.fromisoformat(iso.replace("Z", "+00:00")).astimezone(TAIPEI)
    return t.strftime("%m/%d %H:%M")


def ago(iso):
    t = datetime.fromisoformat(iso.replace("Z", "+00:00"))
    minutes = int((datetime.now(timezone.utc) - t).total_seconds() // 60)
    if minutes < 60:
        return f"{max(minutes, 0)} 分鐘前"
    if minutes < 60 * 24:
        return f"{minutes // 60} 小時前"
    return f"{minutes // (60 * 24)} 天前"


def cell(text, limit=60):
    """表格裡的文字：去掉換行和直線符號，太長就截斷。"""
    text = " ".join(str(text).split()).replace("|", "／")
    return text if len(text) <= limit else text[: limit - 1] + "…"


def label(text, limit=18):
    """Mermaid 圖上的文字：只留安全的字元。"""
    text = re.sub(r'["\\\n\r#;:]', " ", str(text))
    text = " ".join(text.split())
    return text if len(text) <= limit else text[: limit - 1] + "…"


def files_summary(files, limit=6):
    names = [f["filename"] for f in files]
    shown = "、".join(f"`{n}`" for n in names[:limit])
    if len(names) > limit:
        shown += f" 等 {len(names)} 個檔案"
    return shown or "（無）"


def conflict_state(repo, number):
    """mergeable 是 GitHub 背景計算的，剛推完可能還是 null，等一下再問。"""
    pr = None
    for _ in range(5):
        pr = gh(f"repos/{repo}/pulls/{number}")
        if pr["mergeable"] is not None:
            break
        time.sleep(3)
    if pr["mergeable"] is None:
        return pr, "⏳ 計算中"
    if pr["mergeable"] is False or pr["mergeable_state"] == "dirty":
        return pr, "⚠️ **有衝突**"
    return pr, "✅ 無衝突"


def checks_state(repo, sha):
    runs = gh(f"repos/{repo}/commits/{sha}/check-runs?per_page=100").get("check_runs", [])
    tests = [r for r in runs if r["name"] == "test"]
    if not tests:
        return "—"
    run = tests[0]
    if run["status"] != "completed":
        return "⏳ 測試中"
    return "✅ 通過" if run["conclusion"] == "success" else "❌ 失敗"


def main_history(repo):
    """main 的第一父系歷史（最新在前）：每個合併提交對應一個 PR。"""
    git("fetch", "--quiet", "origin", "main")
    log = git("log", "--first-parent", "--format=%H%x1f%s%x1f%cI", "-n", "200", "origin/main")
    items = []
    for line in log.strip().splitlines():
        sha, subject, when = line.split("\x1f")
        m = re.match(r"Merge pull request #(\d+)", subject)
        items.append({"sha": sha, "subject": subject, "when": when, "pr": int(m.group(1)) if m else None})
    return items


def build(repo):
    history = main_history(repo)
    open_prs = gh(f"repos/{repo}/pulls?state=open&per_page=100")
    branches = [b["name"] for b in gh(f"repos/{repo}/branches?per_page=100")]

    # ---- 進行中 ----
    active = []
    pr_heads = set()
    for pr in sorted(open_prs, key=lambda p: p["number"]):
        pr_heads.add(pr["head"]["ref"])
        detail, conflict = conflict_state(repo, pr["number"])
        compare = gh(f"repos/{repo}/compare/main...{pr['head']['sha']}")
        files = gh(f"repos/{repo}/pulls/{pr['number']}/files?per_page=100")
        active.append({
            "key": f"PR{pr['number']}",
            "title": pr["title"],
            "line": f"[#{pr['number']}]({pr['html_url']}) {cell(pr['title'])}",
            "who": pr["user"]["login"],
            "status": "📝 草稿（認領中）" if pr["draft"] else "👀 等待合併",
            "conflict": conflict,
            "checks": checks_state(repo, pr["head"]["sha"]),
            "ahead": compare["ahead_by"],
            "behind": compare["behind_by"],
            "files": files_summary(files),
            "changes": f"+{detail['additions']} −{detail['deletions']}",
            "updated": pr["updated_at"],
        })

    loose = []
    for name in branches:
        if name == "main" or name in pr_heads:
            continue
        compare = gh(f"repos/{repo}/compare/main...{name}")
        if compare["ahead_by"] == 0:
            continue  # 已經全部合進 main 的舊分支
        last = compare["commits"][-1]
        loose.append({
            "key": f"b{len(loose) + 1}",
            "title": name,
            "line": f"`{cell(name)}`",
            "who": (last.get("author") or {}).get("login") or last["commit"]["author"]["name"],
            "ahead": compare["ahead_by"],
            "behind": compare["behind_by"],
            "files": files_summary(compare.get("files", [])),
            "message": cell(last["commit"]["message"].splitlines()[0]),
            "updated": last["commit"]["committer"]["date"],
        })

    # ---- 合併紀錄 ----
    merges = []
    for item in history:
        if item["pr"] is None:
            continue
        if len(merges) >= MERGES_IN_TABLE:
            break
        pr = gh(f"repos/{repo}/pulls/{item['pr']}")
        files = gh(f"repos/{repo}/pulls/{item['pr']}/files?per_page=100")
        merges.append({
            "number": item["pr"],
            "title": pr["title"],
            "url": pr["html_url"],
            "who": pr["user"]["login"],
            "when": item["when"],
            "changes": f"+{pr['additions']} −{pr['deletions']}",
            "files": files_summary(files, limit=4),
        })

    # ---- 圖 ----
    graph = ["```mermaid", "%%{init: {'gitGraph': {'mainBranchName': 'main', 'showCommitLabel': true}} }%%", "gitGraph"]
    shown = list(reversed(merges[:MERGES_IN_GRAPH]))
    graph.append(f'  commit id: "較早的紀錄"')
    for m in shown:
        name = f"PR{m['number']}"
        graph += [f"  branch {name}", f"  checkout {name}", f'  commit id: "#{m["number"]} {label(m["title"])}"',
                  "  checkout main", f'  merge {name} id: "合併 #{m["number"]}"']
    for a in active:
        graph += [f"  branch {a['key']}", f"  checkout {a['key']}", f'  commit id: "{label(a["title"])} ({a["ahead"]})"']
        if a.get("conflict", "").startswith("⚠️"):
            graph[-1] += ' type: REVERSE tag: "衝突"'
        else:
            graph[-1] += ' type: HIGHLIGHT tag: "進行中"'
        graph.append("  checkout main")
    for b in loose:
        graph += [f"  branch {b['key']}", f"  checkout {b['key']}", f'  commit id: "{label(b["title"])} ({b["ahead"]})" type: HIGHLIGHT tag: "沒有 PR"', "  checkout main"]
    graph.append("```")

    # ---- 組合 ----
    now = datetime.now(TAIPEI).strftime("%Y-%m-%d %H:%M")
    out = [MARKER, f"# {TITLE}", "",
           f"自動更新，最後更新：{now}（台灣時間）。有人推送、開 PR、合併時就會更新，通常一分鐘內。",
           "", "## 一眼看懂", "",
           "灰色主線是 `main`；往上分出去再接回來的是已合併的 PR；最後面還沒接回主線的是**正在進行**的工作。", ""]
    out += graph
    out += ["", "## 正在進行", ""]
    if not active and not loose:
        out.append("目前沒有人在改東西。開工前記得先開 Draft PR 認領（見 `docs/協作流程.md`）。")
    if active:
        out += ["| PR | 誰 | 狀態 | 衝突 | 自動測試 | 落後 main | 改動 | 改了哪些檔案 | 最後更新 |",
                "|---|---|---|---|---|---|---|---|---|"]
        for a in active:
            behind = f"{a['behind']} 個合併" if a["behind"] else "最新"
            out.append(f"| {a['line']} | {a['who']} | {a['status']} | {a['conflict']} | {a['checks']} | {behind} | {a['changes']} | {a['files']} | {ago(a['updated'])} |")
        out.append("")
    if loose:
        out += ["**還沒開 PR 的分支**（對方看不到在做什麼，請盡快開 Draft PR）：", "",
                "| 分支 | 誰 | 最後一個提交 | 落後 main | 改了哪些檔案 | 最後更新 |", "|---|---|---|---|---|---|"]
        for b in loose:
            behind = f"{b['behind']} 個提交" if b["behind"] else "最新"
            out.append(f"| {b['line']} | {b['who']} | {b['message']} | {behind} | {b['files']} | {ago(b['updated'])} |")
        out.append("")
    if any(a["conflict"].startswith("⚠️") for a in active):
        out += ["> ⚠️ 有衝突的 PR：在那個分支執行 `git fetch origin`、`git merge origin/main`，兩邊的改動都保留後再推上去。", ""]

    out += ["## 合併紀錄（最新在上）", "", "| PR | 合併時間 | 誰 | 內容 | 改動 | 改了哪些檔案 |", "|---|---|---|---|---|---|"]
    for m in merges:
        out.append(f"| [#{m['number']}]({m['url']}) | {local_time(m['when'])} | {m['who']} | {cell(m['title'])} | {m['changes']} | {m['files']} |")
    total = sum(1 for h in history if h["pr"] is not None)
    out += ["", f"main 上共 {total} 次 PR 合併。", "",
            "---", "這個議題由 `.github/workflows/dashboard.yml` 自動產生，手動修改會被蓋掉。想改格式請改 `.github/scripts/dashboard.py`。"]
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
