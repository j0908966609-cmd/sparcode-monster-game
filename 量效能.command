#!/bin/bash
# Mac 用: 雙擊就量效能 (遊戲自己跑大約半分鐘, 量完顯示結果表)
cd "$(dirname "$0")" || exit 1
for app in "/Applications/Godot.app" "$HOME/Applications/Godot.app"; do
	if [ -x "$app/Contents/MacOS/Godot" ]; then
		echo "正在準備素材…"
		"$app/Contents/MacOS/Godot" --headless --path . --import >/dev/null 2>&1  # 先匯入素材: 剛下載、或拉到別人新加的圖和音樂時, 不匯入就開會整個變色塊 (已經是最新時大約 2 秒)
		exec "$app/Contents/MacOS/Godot" --path . -- perf
	fi
done
if command -v godot >/dev/null 2>&1; then
	echo "正在準備素材…"
	godot --headless --path . --import >/dev/null 2>&1
	exec godot --path . -- perf
fi
echo "找不到 Godot 4.7.2。請到 https://godotengine.org/download/archive/4.7.2-stable/ 下載 macOS 版（要 4.7.2 這一版），拖進「應用程式」資料夾。"
read -r -p "按 Enter 關閉"
