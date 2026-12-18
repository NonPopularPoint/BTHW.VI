@echo off
setlocal EnableExtensions DisableDelayedExpansion
echo BTHW.VI v1.0.44 - custom launch
echo.
set "A1="
:ask_up
set /p "A1=Upscaler - 1 DLSS, 2 FSR, 3 XeSS, 4 Native DLAA [default 1]: "
if not defined A1 set "A1=1"
if "%A1%"=="1" set "UPS=dlss" & goto ask_scale
if "%A1%"=="2" set "UPS=fsr" & goto ask_scale
if "%A1%"=="3" set "UPS=xess" & goto ask_scale
if "%A1%"=="4" set "UPS=dlss" & set "SCALE=1.0" & goto ask_fg
echo Enter 1, 2, 3 or 4.
goto ask_up
:ask_scale
set "A2="
set /p "A2=Render scale - 1 Performance 0.50, 2 Quality 0.67, 3 Balanced 0.58 [default 1]: "
if not defined A2 set "A2=1"
if "%A2%"=="1" set "SCALE=0.5" & goto ask_fg
if "%A2%"=="2" set "SCALE=0.6666666666666666" & goto ask_fg
if "%A2%"=="3" set "SCALE=0.58" & goto ask_fg
echo Enter 1, 2 or 3.
goto ask_scale
:ask_fg
set "A3="
set /p "A3=Frame generation 2x (FSR, one generated frame per title frame)? Y/N [default N]: "
if not defined A3 set "A3=N"
if /i "%A3%"=="Y" set "FG=fsr2x" & goto launch
if /i "%A3%"=="N" set "FG=off" & goto launch
echo Enter Y or N.
goto ask_fg
:launch
echo.
call "%~dp0bthw-launch.cmd" custom "%FG%" "%UPS%" "%SCALE%"
exit /b %errorlevel%
