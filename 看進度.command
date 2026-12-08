#!/bin/bash
# 打開開發進度網頁 (Mac)：從 GitHub 抓最新的進度網頁, 用瀏覽器打開
cd "$(dirname "$0")" || exit 1
out="${TMPDIR:-/tmp}/sparcode-進度.html"
if git fetch -q origin dashboard && git show origin/dashboard:index.html > "$out"; then
	open "$out"
else
	echo "抓不到進度網頁。請確認有網路、這個資料夾是從 GitHub 下載的專案。"
	read -r -p "按 Enter 關閉"
fi
