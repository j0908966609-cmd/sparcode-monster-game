@echo off
chcp 65001 >nul
rem Windows 用: 雙擊就量效能 (遊戲自己跑大約半分鐘, 量完顯示結果表)
cd /d "%~dp0"
set "WINGET=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe"
if exist "%WINGET%" (
  "%WINGET%" --headless --path "%~dp0." --import >nul 2>nul
  start "" "%WINGET%" --path "%~dp0." -- perf
  exit /b
)
where godot >nul 2>nul
if %errorlevel%==0 (
  godot --headless --path "%~dp0." --import >nul 2>nul
  start "" godot --path "%~dp0." -- perf
  exit /b
)
echo 找不到 Godot 4.7.2。請先安裝：winget install -e --id GodotEngine.GodotEngine --version 4.7.2
pause
