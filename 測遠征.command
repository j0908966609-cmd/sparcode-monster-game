#!/bin/bash
# Mac 用: 雙擊就開「測遠征」: 遠征路線 (D-050 提議中) 已經選好, 不用先過關; 出城後按 F9 直接跳到天亮選路。存檔和「開始遊戲」分開, 不會動到正常遊玩的進度
cd "$(dirname "$0")" || exit 1
for app in "/Applications/Godot.app" "$HOME/Applications/Godot.app"; do
	if [ -x "$app/Contents/MacOS/Godot" ]; then
		echo "正在準備素材…"
		"$app/Contents/MacOS/Godot" --headless --path . --import >/dev/null 2>&1  # 先匯入素材: 剛下載、或拉到別人新加的圖和音樂時, 不匯入就開會整個變色塊 (已經是最新時大約 2 秒)
		exec "$app/Contents/MacOS/Godot" --path . -- route
	fi
done
if command -v godot >/dev/null 2>&1; then
	echo "正在準備素材…"
	godot --headless --path . --import >/dev/null 2>&1
	exec godot --path . -- route
fi
echo "找不到 Godot 4.7.2，要先安裝才能開遊戲。"
echo
echo "1. 到 https://godotengine.org/download/archive/4.7.2-stable/ 下載 macOS 版（要 4.7.2 這一版，不要裝更新的）"
echo "2. 把下載的 Godot 拖進「應用程式」資料夾"
echo "3. 再雙擊一次「測遠征」"
read -r -p "按 Enter 關閉"
