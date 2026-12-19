@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not "%~1"=="" exit /b 2
call "%~dp0bthw-launch.cmd" prepare
set "RC=%ERRORLEVEL%"
if not defined BTHW_PRINT_ONLY pause
exit /b %RC%
