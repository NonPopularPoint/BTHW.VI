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
if not "%~5"=="" goto usage
if not defined MODE goto usage
if /i not "%MODE%"=="custom" if defined FG goto usage
if /i not "%MODE%"=="custom" if defined UPS goto usage
if /i not "%MODE%"=="custom" if defined SCALE goto usage
set "GAME="
if defined BTHW_GAME_EXE set "GAME=%BTHW_GAME_EXE%"
if not defined GAME if defined VODKA_GAME_EXE set "GAME=%VODKA_GAME_EXE%"
if not defined GAME if exist "%~dp0profile\game-exe.txt" for /f "usebackq delims=" %%G in ("%~dp0profile\game-exe.txt") do set "GAME=%%G"
if not defined GAME if exist "%~dp0game\game_scarlett_master.exe" set "GAME=%~dp0game\game_scarlett_master.exe"
if not defined GAME if exist "%~dp0game\game\game_scarlett_master.exe" set "GAME=%~dp0game\game\game_scarlett_master.exe"
if not defined GAME for %%D in (E C D F G) do if not defined GAME if exist "%%D:\Games\Grand Theft Auto VI\game\game_scarlett_master.exe" set "GAME=%%D:\Games\Grand Theft Auto VI\game\game_scarlett_master.exe"
if not defined GAME goto nogame
if not exist "%GAME%" goto nogame
if exist "%GAME%\" goto nogame
for %%G in ("%GAME%") do set "GAME_DIR=%%~dpG."
if not exist "%~dp0vodka.exe" goto noruntime
if not exist "%~dp0D3D12\D3D12Core.dll" goto nod3d
if not exist "%~dp0shader-replace\002e93a6cc2aa355.compute.dxil" goto noshader
set "PROFILE=%~dp0profile"
set "LARP_CACHE_DIR=%PROFILE%\cache"
if "%BTHW_COLD_TEST%"=="1" goto coldused
set "LARP_DATA_DIR=%PROFILE%\data"
set "LARP_SHADER_REPLACE=%~dp0shader-replace"
set "LARP_DLSS_PATH=%~dp0dlss"
set "LARP_FSR_PATH=%~dp0fsr"
set "LARP_XESS_PATH=%~dp0xess"
if exist "%~dp0streamline\sl.interposer.dll" set "LARP_STREAMLINE_DIR=%~dp0streamline"
if exist "%~dp0bindings.ini" set "LARP_MNK_BINDINGS=%~dp0bindings.ini"
if defined BTHW_GENERIC goto generic
for %%F in (093c64546c55554e 0a2ea81ca59d6510 18bbb989c875c8fb 29f7805ffefc2e63 38ad582f523fd7cf 818a9a0ec6a53abb ef5409053e14aa82 fd08d25a8c755b78) do if not exist "%~dp0tuned\%%F.dxil" goto generic
set "LARP_GLIDE_DIR=%~dp0tuned"
:generic
set "LARP_LOG=info"
set "NO_COLOR=1"
set "LARP_RESOLUTION=1920x1080"
set "LARP_PERF_OVERLAY=1"
rem The same picture settings apply to every scale, including offline preparation.
set "LARP_UPSCALER=dlss"
set "LARP_TEXTURE_DETAIL=1 level down"
set "LARP_DRAW_SCALE=60%%"
set "LARP_CROWD_DENSITY=65%%"
set "LARP_TRAFFIC_DENSITY=50%%"
set "LARP_REFLEX=boost"
set "LARP_RR=off"
set "LARP_DEPTH_OF_FIELD=off"
set "LARP_VIGNETTE=off"
set "LARP_AIM_VIGNETTE=off"
set "LARP_DARK_EDGES=off"
set "LARP_HEAT_HAZE=off"
set "LARP_FRAME_RATE=60"
set "LARP_VSYNC=0"
set "LARP_ASYNC_COMPUTE=1"
set "LARP_SUBRENDER_WORKERS=5"
set "LARP_C6_DELTA=control"
if defined BTHW_C6_DELTA (
  if /i not "%BTHW_C6_DELTA%"=="control" if /i not "%BTHW_C6_DELTA%"=="overlap" if /i not "%BTHW_C6_DELTA%"=="full" if /i not "%BTHW_C6_DELTA%"=="off" goto usage
  for %%V in (control overlap full off) do if /i "%BTHW_C6_DELTA%"=="%%V" set "LARP_C6_DELTA=%%V"
)
rem Full list replay. Auto adds depth-only shadows to hot PSOs subject to
rem the runtime's RAM, commit and VRAM floors; never request blanket retention.
set "LARP_WAIT_PIPELINES=1"
rem Keep base geometry synchronous. Only non-lasting mask variants can use
rem the available base while the specialized variant finishes in a worker.
set "LARP_QUAD_VARIANT_WAIT=0"
if "%BTHW_STRICT_QUADS%"=="1" set "LARP_QUAD_VARIANT_WAIT=1"
set "LARP_LAZY_PIPELINES=0"
set "LARP_LAZY_DRAWN_REPLAY=0"
set "LARP_WARM_MANIFEST=1"
set "LARP_PRELOAD_NO_DEPTH=auto"
set "LARP_MIP_BIAS=-0.5"
set "LARP_FRAME_GENERATION=off"
set "LARP_FRAME_GENERATOR=dlss"
set "LARP_SHARPENER=rcas"
set "LARP_SHARPENING=0.3"
set "LARP_SHARPEN_RCAS_TILE=0"
set "LARP_KEEP_COMPUTE_PSO=1"
set "LARP_PSO_VRAM_FLOOR_MB=384"
set "LARP_DSTORAGE_CACHE_GB=4"
set "LARP_COMPACT_TEXTURES=0"
set "LARP_RT_COMPACT_PREBUILT=0"
set "LARP_MEM_LOG=1"
set "LARP_HITCH_MS=100"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -File "%~dp0scripts\launch.ps1"
set "RC=%ERRORLEVEL%"
if not defined BTHW_PRINT_ONLY if /i not "%MODE%"=="prepare" if not "%RC%"=="0" pause
exit /b %RC%
:coldused
echo Cold testing is retired. Use run-performance.cmd for persistent full startup.
exit /b 3
:usage
echo Usage: bthw-launch.cmd performance^|quality^|native^|prepare or custom [off^|fsr2x upscaler scale]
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
