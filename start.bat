@echo off
chcp 65001 >nul
title KantanSD Launcher
rem ============================================================
rem  KantanSD launcher: starts Forge-Neo and the UI server,
rem  then opens the UI in the browser.
rem  Forge-Neo no basho ha jido kensaku shimasu.
rem  Mitsukaranai toki ha, tsugi no FORGE_MANUAL ni
rem  jibun no Forge-Neo folder wo kaitte kudasai.
rem  Rei: set "FORGE_MANUAL=E:\myforge\sd-webui-forge-neo"
rem ============================================================
set "FORGE_MANUAL="
set "FORGE_DIR="
if defined FORGE_MANUAL set "FORGE_DIR=%FORGE_MANUAL%"
if not defined FORGE_DIR if exist "%~dp0..\sd-webui-forge-neo\webui-user.bat" set "FORGE_DIR=%~dp0..\sd-webui-forge-neo"
if not defined FORGE_DIR if exist "%USERPROFILE%\sd-webui-forge-neo\webui-user.bat" set "FORGE_DIR=%USERPROFILE%\sd-webui-forge-neo"
if not defined FORGE_DIR if exist "C:\sd-webui-forge-neo\webui-user.bat" set "FORGE_DIR=C:\sd-webui-forge-neo"
if not defined FORGE_DIR if exist "D:\sd-webui-forge-neo\webui-user.bat" set "FORGE_DIR=D:\sd-webui-forge-neo"
if not defined FORGE_DIR goto noforge
set "UI_DIR=%~dp0"
set "PY=%FORGE_DIR%\venv\Scripts\python.exe"
if not exist "%PY%" set "PY=python"

echo.
echo  KantanSD wo kido shimasu...
echo  Forge: %FORGE_DIR%
echo.

rem ---- Forge-Neo port 7860 ----
powershell -NoProfile -Command "if (Get-NetTCPConnection -LocalPort 7860 -State Listen -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }" >nul 2>&1
if %errorlevel%==0 goto forge_ok
echo  Forge-Neo wo kido shimasu - 1-2 fun hodo kakarimasu -
start "Forge-Neo" /min cmd /c "cd /d ""%FORGE_DIR%"" && call webui-user.bat"
set /a WAIT=0
:waitforge
timeout /t 5 /nobreak >nul
set /a WAIT+=5
powershell -NoProfile -Command "try { (Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:7860/sdapi/v1/sd-models' -TimeoutSec 3) | Out-Null; exit 0 } catch { exit 1 }" >nul 2>&1
if %errorlevel%==0 goto forge_ok
if %WAIT% GEQ 240 goto forge_fail
goto waitforge
:forge_fail
echo  [NG] Forge-Neo ga kido shimasen deshita. Forge no window de error wo kakunin shite kudasai.
pause
exit /b 1
:forge_ok
echo  [OK] Forge-Neo kido kanryo.

rem ---- UI server port 8080 ----
powershell -NoProfile -Command "if (Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }" >nul 2>&1
if %errorlevel%==0 goto ui_ok
echo  UI server wo kido shimasu...
start "KantanSD UI" /min cmd /c "cd /d ""%UI_DIR%"" && ""%PY%"" server.py 8080"
timeout /t 3 /nobreak >nul
:ui_ok
echo  [OK] UI server kido kanryo.
echo.
echo  === Tsukaimasu ===
echo  PC no browser:  http://127.0.0.1:8080/
for /f "delims=" %%i in ('powershell -NoProfile -Command "(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -like '100.*' } | Select-Object -First 1).IPAddress"') do echo  Sumaho - Tailscale: http://%%i:8080/
for /f "delims=" %%i in ('powershell -NoProfile -Command "(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -like '192.168.*' } | Select-Object -First 1).IPAddress"') do echo  Sumaho - ie no Wi-Fi: http://%%i:8080/
echo.
start "" "http://127.0.0.1:8080/"
echo  Kono window ha tojite daijoubu desu. Forge to UI no window ha sono mama ni shite kudasai.
echo.
pause
exit /b 0
:noforge
echo  [NG] Forge-Neo ga mitsukarimasen deshita.
echo  KantanSD wo tsukau ni ha, saki ni Forge-Neo hontai ga hitsuyou desu.
echo.
set /p "ANS=Forge-Neo no install page wo hirakimasu ka? - Y / N: "
if /i "%ANS%"=="Y" goto openinstall
echo.
echo  Ato de ireru baai ha, GitHub de tsugi wo mite kudasai:
echo  Haoming02/sd-webui-forge-classic - neo branch
echo  Ireta ato, mou ichido start.bat wo hiraite kudasai.
echo  Irete aru no ni dete konai toki ha, start.bat no FORGE_MANUAL ni
echo  jibun no sd-webui-forge-neo folder no basho wo kaitte kudasai.
echo.
pause
exit /b 1
:openinstall
start "" "https://github.com/Haoming02/sd-webui-forge-classic/tree/neo"
echo.
echo  Browser de install page wo hirakimashita.
echo  Page no Installation no junban dori ni irete kudasai.
echo  Ireta ato, mou ichido start.bat wo hiraite kudasai.
echo.
pause
exit /b 1
