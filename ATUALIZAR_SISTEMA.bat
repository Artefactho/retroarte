@echo off
setlocal
cd /d "%~dp0"
title RETROARTE (ARTEFACTHO) - CENTRAL DE ATUALIZACOES
color 0b

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0atualizador.ps1"

echo.
echo Pressione qualquer tecla para retornar...
pause >nul
exit
