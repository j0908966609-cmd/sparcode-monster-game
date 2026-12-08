#!/bin/bash
# 打開開發進度網頁 (Mac)：從 GitHub 抓最新的進度網頁和試玩版, 用瀏覽器打開,
# 之後每分鐘再抓一次 (網頁自己也每分鐘重新載入)。關掉這個視窗就停止更新。
cd "${SPARCODE_DIR:-$(dirname "$0")}" || exit 1

# 永遠用 main 上最新版的「看進度」來跑：這個資料夾裡的檔案可能是舊的
# (沒更新專案, 或正在別的分支上), 舊版可能少了新功能 (例如試玩版)。
if [ -z "$SPARCODE_LATEST" ] && git fetch -q origin main 2>/dev/null; then
	latest="${TMPDIR:-/tmp}/sparcode-看進度.sh"
	if git show "origin/main:看進度.command" > "$latest" 2>/dev/null && ! cmp -s "$latest" "$0"; then
		SPARCODE_LATEST=1 SPARCODE_DIR="$PWD" exec bash "$latest"
	fi
fi

out="${TMPDIR:-/tmp}/sparcode-進度.html"
play="${TMPDIR:-/tmp}/sparcode-play.html"  # 試玩版, 進度網頁上的「試玩最新版」會打開它
played=""

fetch_page() {
	git fetch -q origin dashboard 2>/dev/null &&
		git show origin/dashboard:index.html > "$out.tmp" 2>/dev/null &&
		mv "$out.tmp" "$out" || return 1
	# 試玩版只有在 main 更新後才會變, 有變才重新存 (檔案比較大)
	if git fetch -q origin play 2>/dev/null; then
		sha="$(git rev-parse origin/play)"
		if [ "$sha" != "$played" ] || [ ! -f "$play" ]; then
			git show origin/play:play.html > "$play.tmp" 2>/dev/null && mv "$play.tmp" "$play" && played="$sha"
		fi
	fi
	return 0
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
