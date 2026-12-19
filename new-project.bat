@echo off
setlocal
chcp 65001 >nul
set "ROOT=%~dp0"
set "PS="
where pwsh >nul 2>nul && set "PS=pwsh"
if not defined PS set "PS=powershell"
"%PS%" -NoProfile -ExecutionPolicy Bypass -File "%ROOT%scripts\new-project.ps1" %*
set "RC=%ERRORLEVEL%"
if "%~1"=="" pause
exit /b %RC%