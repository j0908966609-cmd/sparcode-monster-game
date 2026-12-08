#!/bin/bash
# Mac 用: 雙擊就開遊戲
cd "$(dirname "$0")" || exit 1
for app in "/Applications/Godot.app" "$HOME/Applications/Godot.app"; do
	if [ -x "$app/Contents/MacOS/Godot" ]; then
		exec "$app/Contents/MacOS/Godot" --path .
	fi
done
if command -v godot >/dev/null 2>&1; then
	exec godot --path .
fi
echo "找不到 Godot。請先安裝：brew install --cask godot"
echo "或到 https://godotengine.org/download/macos/ 下載，拖進「應用程式」資料夾。"
read -r -p "按 Enter 關閉"
