@echo off
rem 打開開發進度網頁 (Windows)：從 GitHub 抓最新的進度網頁, 用瀏覽器打開,
rem 之後每分鐘再抓一次 (網頁自己也每分鐘重新載入)。關掉這個視窗就停止更新。
chcp 65001 >nul
rem 換成 UTF-8 後要重新啟動自己一次：cmd 讀到一半才換字碼頁，後面的中文行會被切壞, 跑出亂碼錯誤
if not defined SPARCODE_UTF8 (set SPARCODE_UTF8=1& cmd /c "%~f0"& exit /b)
cd /d "%~dp0"
if defined SPARCODE_DIR cd /d "%SPARCODE_DIR%"
rem 永遠用 main 上最新版的「看進度」來跑：這個資料夾裡的檔案可能是舊的
rem (沒更新專案, 或正在別的分支上), 舊版可能少了新功能 (例如試玩版)。
if defined SPARCODE_LATEST goto start
git fetch -q origin main 2>nul || goto start
git cat-file --filters "origin/main:看進度.cmd" > "%TEMP%\sparcode-launcher.cmd" 2>nul || goto start
fc /b "%TEMP%\sparcode-launcher.cmd" "%~f0" >nul && goto start
set "SPARCODE_LATEST=1"
set "SPARCODE_DIR=%CD%"
"%TEMP%\sparcode-launcher.cmd"
exit /b
:start
set "OUT=%TEMP%\sparcode-progress.html"
rem 試玩版, 進度網頁上的「試玩最新版」會打開它
set "PLAY=%TEMP%\sparcode-play.html"
set "PLAYED="
call :fetch
if errorlevel 1 goto fail
start "" "%OUT%"
echo 進度網頁已打開。
echo 這個視窗開著時，每分鐘會自動抓最新的進度；不看了就關掉這個視窗。
:loop
timeout /t 60 /nobreak >nul
call :fetch
if errorlevel 1 (echo %time:~0,5% 這次沒抓到（網路？），一分鐘後再試) else (echo %time:~0,5% 已更新)
goto loop

:fetch
git fetch -q origin dashboard 2>nul || exit /b 1
git show origin/dashboard:index.html > "%OUT%.tmp" 2>nul || exit /b 1
move /y "%OUT%.tmp" "%OUT%" >nul || exit /b 1
rem 試玩版只有在 main 更新後才會變, 有變才重新存 (檔案比較大)
git fetch -q origin play 2>nul || exit /b 0
set "SHA="
for /f %%i in ('git rev-parse origin/play 2^>nul') do set "SHA=%%i"
if "%SHA%"=="%PLAYED%" if exist "%PLAY%" exit /b 0
git show origin/play:play.html > "%PLAY%.tmp" 2>nul || exit /b 0
move /y "%PLAY%.tmp" "%PLAY%" >nul && set "PLAYED=%SHA%"
exit /b 0

:fail
echo 抓不到進度網頁。請確認有網路、這個資料夾是從 GitHub 下載的專案。
pause
