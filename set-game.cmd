@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem One-time helper: save the path of the user's game_scarlett_master.exe
rem into profile\game-exe.txt. BTHW.VI does not include game files.
cd /d "%~dp0" || exit /b 1
set "TARGET="
if not "%~1"=="" set "TARGET=%~1"
if not defined TARGET (
  echo BTHW.VI - locate your game executable
  echo Game files are NOT included with BTHW.VI. Buy/install the game yourself,
  echo then enter the full path of game_scarlett_master.exe below.
  echo.
  set /p "TARGET=Game executable path: "
)
set "TARGET=%TARGET:"=%"
if not defined TARGET goto bad
if exist "%TARGET%\game_scarlett_master.exe" set "TARGET=%TARGET%\game_scarlett_master.exe"
if exist "%TARGET%\game\game_scarlett_master.exe" set "TARGET=%TARGET%\game\game_scarlett_master.exe"
if not exist "%TARGET%" goto bad
if not exist "%TARGET%\" goto okfile
goto bad
:okfile
for %%F in ("%TARGET%") do set "NAME=%%~nxF"
if /i not "%NAME%"=="game_scarlett_master.exe" goto notexe
if defined BTHW_PRINT_ONLY goto preview
if not exist "%~dp0profile" mkdir "%~dp0profile" >nul 2>&1
if not exist "%~dp0profile\" exit /b 1
setlocal EnableDelayedExpansion
> "profile\game-exe.txt" echo(!TARGET!
if errorlevel 1 exit /b 1
echo Saved game path to profile\game-exe.txt:
echo   !TARGET!
echo Now run run-performance.cmd (or run-quality.cmd / run-native.cmd / run-custom.cmd).
exit /b 0
:preview
setlocal EnableDelayedExpansion
echo GAME=!TARGET!
exit /b 0
:notexe
echo Expected game_scarlett_master.exe but got: "%TARGET%"
goto bad
:bad
echo Invalid game path. Enter the full path to game_scarlett_master.exe.
exit /b 2
