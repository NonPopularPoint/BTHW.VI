@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not "%~1"=="" exit /b 2
call "%~dp0bthw-launch.cmd" performance
exit /b %errorlevel%
