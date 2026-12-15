#!/bin/bash
# Mac 用: 雙擊就開「破解版」: 養成的資源用不完, 測畫面用。存檔和「開始遊戲」分開, 不會動到正常遊玩的進度
cd "$(dirname "$0")" || exit 1
for app in "/Applications/Godot.app" "$HOME/Applications/Godot.app"; do
	if [ -x "$app/Contents/MacOS/Godot" ]; then
		exec "$app/Contents/MacOS/Godot" --path . -- cheat
	fi
done
if command -v godot >/dev/null 2>&1; then
	exec godot --path . -- cheat
fi
echo "找不到 Godot 4.7.2，要先安裝才能開遊戲。"
echo
echo "1. 到 https://godotengine.org/download/macos/ 下載"
echo "2. 把下載的 Godot 拖進「應用程式」資料夾"
echo "3. 再雙擊一次「破解版」"
echo
echo "（有裝 Homebrew 的話也可以：brew install --cask godot）"
read -r -p "按 Enter 關閉"
