@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not "%~1"=="" exit /b 2
echo This one-time diagnostic has ended. The previous test cache is preserved.
echo Use run-performance.cmd for full startup and reuse on later launches.
exit /b 3
