#!/bin/bash
# 打開開發進度網頁 (Mac)：從 GitHub 抓最新的進度網頁, 用瀏覽器打開,
# 之後每分鐘再抓一次 (網頁自己也每分鐘重新載入)。關掉這個視窗就停止更新。
cd "$(dirname "$0")" || exit 1
out="${TMPDIR:-/tmp}/sparcode-進度.html"

fetch_page() {
	git fetch -q origin dashboard 2>/dev/null &&
		git show origin/dashboard:index.html > "$out.tmp" 2>/dev/null &&
		mv "$out.tmp" "$out"
}

if ! fetch_page; then
	echo "抓不到進度網頁。請確認有網路、這個資料夾是從 GitHub 下載的專案。"
	read -r -p "按 Enter 關閉"
	exit 1
fi
open "$out"
echo "進度網頁已打開。"
echo "這個視窗開著時，每分鐘會自動抓最新的進度；不看了就關掉這個視窗。"
while true; do
	sleep 60
	if fetch_page; then
		echo "$(date '+%H:%M') 已更新"
	else
		echo "$(date '+%H:%M') 這次沒抓到（網路？），一分鐘後再試"
	fi
done
