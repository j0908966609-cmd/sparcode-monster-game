@echo off
rem 打開開發進度網頁 (Windows)：從 GitHub 抓最新的進度網頁, 用瀏覽器打開
chcp 65001 >nul
cd /d "%~dp0"
set "OUT=%TEMP%\sparcode-progress.html"
git fetch -q origin dashboard
if errorlevel 1 goto fail
git show origin/dashboard:index.html > "%OUT%"
if errorlevel 1 goto fail
start "" "%OUT%"
exit /b 0
:fail
echo 抓不到進度網頁。請確認有網路、這個資料夾是從 GitHub 下載的專案。
pause
