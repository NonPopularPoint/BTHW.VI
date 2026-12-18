@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || exit /b 1
for /f "tokens=1 delims==" %%V in ('set LARP_ 2^>nul') do set "%%V="
set "VODKA_BATCH_DETILE="
set "VODKA_SCOPED_BARRIERS="
set "MODE=%~1"
set "FG=%~2"
set "UPS=%~3"
set "SCALE=%~4"
if not defined MODE goto usage
if not defined FG set "FG=off"
if /i "%MODE%"=="performance" set "SCALE=0.5"
if /i "%MODE%"=="quality" set "SCALE=0.6666666666666666"
if /i "%MODE%"=="native" set "SCALE=1.0"
if /i "%MODE%"=="custom" if not defined SCALE goto usage
if not defined SCALE goto usage
if not defined UPS set "UPS=dlss"
if /i "%UPS%"=="dlaa" set "UPS=dlss"
if /i "%UPS%"=="native" set "UPS=dlss"
if /i "%UPS%"=="dlss" goto upok
if /i "%UPS%"=="fsr" goto upok
if /i "%UPS%"=="xess" goto upok
if /i "%UPS%"=="off" goto upok
echo Unknown upscaler "%UPS%". Use dlss, fsr, xess or off.
exit /b 2
:upok
if /i "%FG%"=="off" goto fgok
if /i "%FG%"=="fsr2x" goto fgok
echo Unknown frame generation "%FG%". Use off or fsr2x.
exit /b 2
:fgok
set "GAME="
if defined BTHW_GAME_EXE set "GAME=%BTHW_GAME_EXE%"
if not defined GAME if defined VODKA_GAME_EXE set "GAME=%VODKA_GAME_EXE%"
if not defined GAME if exist "%~dp0profile\game-exe.txt" for /f "usebackq delims=" %%G in ("%~dp0profile\game-exe.txt") do set "GAME=%%G"
if not defined GAME if exist "%~dp0game\game_scarlett_master.exe" set "GAME=%~dp0game\game_scarlett_master.exe"
if not defined GAME if exist "%~dp0game\game\game_scarlett_master.exe" set "GAME=%~dp0game\game\game_scarlett_master.exe"
if not defined GAME for %%D in (E C D F G) do if not defined GAME if exist "%%D:\Games\Grand Theft Auto VI\game\game_scarlett_master.exe" set "GAME=%%D:\Games\Grand Theft Auto VI\game\game_scarlett_master.exe"
if not defined GAME goto nogame
if not exist "%GAME%" goto nogame
if not exist "%~dp0vodka.exe" goto noruntime
if not exist "%~dp0D3D12\D3D12Core.dll" goto nod3d
if not exist "%~dp0shader-replace\002e93a6cc2aa355.compute.dxil" goto noshader
if /i "%UPS%"=="dlss" if not exist "%~dp0dlss\nvngx_dlss.dll" goto nodlss
if /i "%UPS%"=="fsr" if not exist "%~dp0fsr\amd_fidelityfx_loader_dx12.dll" goto nofsr
if /i "%UPS%"=="xess" if not exist "%~dp0xess\libxess.dll" goto noxess
if /i "%FG%"=="fsr2x" if not exist "%~dp0fsr\amd_fidelityfx_framegeneration_dx12.dll" goto nofg
if /i "%FG%"=="fsr2x" if /i "%UPS%"=="off" goto fgneedsup
set "PROFILE=%~dp0profile"
set "LARP_CACHE_DIR=%PROFILE%\cache"
set "LARP_DATA_DIR=%PROFILE%\data"
set "LARP_SHADER_REPLACE=%~dp0shader-replace"
set "LARP_DLSS_PATH=%~dp0dlss"
set "LARP_FSR_PATH=%~dp0fsr"
set "LARP_XESS_PATH=%~dp0xess"
if exist "%~dp0streamline\sl.interposer.dll" set "LARP_STREAMLINE_DIR=%~dp0streamline"
if exist "%~dp0bindings.ini" set "LARP_MNK_BINDINGS=%~dp0bindings.ini"
set "LARP_LOG=info"
set "NO_COLOR=1"
set "LARP_RESOLUTION=1920x1080"
set "LARP_UPSCALER=%UPS%"
set "LARP_UPSCALER_SCALE=%SCALE%"
set "LARP_FRAME_RATE=60"
set "LARP_VSYNC=0"
set "LARP_ASYNC_COMPUTE=1"
set "LARP_SHARPENER=rcas"
set "LARP_SHARPENING=0.3"
if /i "%UPS%"=="dlss" set "LARP_DLSS_PRESET=K"
set "LARP_TEXTURE_DETAIL=full"
if /i "%MODE%"=="performance" goto perfenv
goto envdone
:perfenv
set "LARP_TEXTURE_DETAIL=1 level down"
set "LARP_MIP_BIAS=-0.5"
set "LARP_LAZY_PIPELINES=1"
set "LARP_LAZY_DRAWN_REPLAY=1"
set "LARP_PRELOAD_NO_DEPTH=drawn"
:envdone
if /i "%FG%"=="fsr2x" goto fgset
goto fgdone
:fgset
set "LARP_FRAME_GENERATION=2x"
set "LARP_FRAME_GENERATOR=fsr"
:fgdone
if defined BTHW_PRINT_ONLY goto printenv
%SystemRoot%\System32\tasklist.exe /FI "IMAGENAME eq vodka.exe" /NH | %SystemRoot%\System32\findstr.exe /I /B /C:"vodka.exe" >nul && goto alreadyrunning
if not exist "%PROFILE%\logs" mkdir "%PROFILE%\logs" >nul 2>&1 || exit /b 1
:chooseLog
set "LOG=%PROFILE%\logs\bthw-%MODE%-%FG%-%RANDOM%-%RANDOM%.log"
if exist "%LOG%" goto chooseLog
echo BTHW.VI v1.0.44  /  %MODE%  /  upscaler %UPS% scale %SCALE%  /  frame generation %FG%
if /i "%MODE%"=="native" echo Native requests 1:1 DLAA (DLSS). If the Series S render pools are unavailable the runtime warns and falls back to Quality.
if /i "%FG%"=="fsr2x" echo FSR 2x frame generation: base rendered FPS and presented FPS remain separate in the F9 panel.
echo Profile: "%PROFILE%"
echo Log: "%LOG%"
"%~dp0vodka.exe" run "%GAME%" --execute --console series-s --stream-budget 2400 -- -skipToIIS > "%LOG%" 2>&1
set "RC=%ERRORLEVEL%"
echo BTHW.VI runtime exited with code %RC%.
if not "%RC%"=="0" pause
exit /b %RC%
:printenv
echo MODE=%MODE% FG=%FG% UPSCALER=%UPS% SCALE=%SCALE%
echo GAME=%GAME%
set LARP_
exit /b 0
:usage
echo Usage: bthw-launch.cmd performance^|quality^|native^|custom [off^|fsr2x] [upscaler] [scale]
exit /b 2
:nogame
if defined GAME echo Game executable not found: "%GAME%"
if not defined GAME echo Game executable not found.
echo Run "%~dp0set-game.cmd" once to point BTHW.VI at your game_scarlett_master.exe, or set BTHW_GAME_EXE.
echo Game files are not included; you must supply your own installed copy of the game.
exit /b 2
:noruntime
echo Missing "%~dp0vodka.exe" in the BTHW.VI folder.
exit /b 3
:nod3d
echo Missing "%~dp0D3D12\D3D12Core.dll". Run "scripts\get-runtimes.ps1" in this folder.
exit /b 3
:noshader
echo Missing shader-replace files beside vodka.exe.
exit /b 3
:nodlss
echo Missing "%~dp0dlss\nvngx_dlss.dll". Run "scripts\get-runtimes.ps1" in this folder.
exit /b 3
:nofsr
echo Missing "%~dp0fsr\amd_fidelityfx_loader_dx12.dll". Run "scripts\get-runtimes.ps1" in this folder.
exit /b 3
:noxess
echo Missing "%~dp0xess\libxess.dll". Run "scripts\get-runtimes.ps1" in this folder.
exit /b 3
:nofg
echo Missing "%~dp0fsr\amd_fidelityfx_framegeneration_dx12.dll" for FSR 2x frame generation.
exit /b 3
:fgneedsup
echo Frame generation needs an upscaler. Choose DLSS, FSR or XeSS instead of off.
exit /b 2
:alreadyrunning
echo Another vodka.exe (BTHW.VI runtime) is already running. Close it first.
exit /b 4