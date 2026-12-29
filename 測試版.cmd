@echo off
chcp 65001 >nul
rem Windows 用: 雙擊就開「測試版」: 按 T 開測試面板, 自己選從第幾天開始、帶什麼招式、數值多少。存檔和「開始遊戲」分開
cd /d "%~dp0"
set "WINGET=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe"
if exist "%WINGET%" (
  "%WINGET%" --headless --path "%~dp0." --import >nul 2>nul
  start "" "%WINGET%" --path "%~dp0." -- lab
  exit /b
)
where godot >nul 2>nul
if %errorlevel%==0 (
  godot --headless --path "%~dp0." --import >nul 2>nul
  start "" godot --path "%~dp0." -- lab
  exit /b
)
echo 找不到 Godot 4.7.2，要先安裝才能開遊戲。
echo.
echo 1. 按開始功能表，搜尋「終端機」或「命令提示字元」並打開
echo 2. 貼上這行後按 Enter：winget install -e --id GodotEngine.GodotEngine --version 4.7.2
echo 3. 裝好後再雙擊一次「測試版」
pause
