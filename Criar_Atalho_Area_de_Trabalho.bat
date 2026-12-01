@echo off
setlocal
cd /d "%~dp0"

echo ============================================================
echo   ARTEFACTHO RETRO - CRIADOR DE ATALHO PARA AREA DE TRABALHO
echo ============================================================
echo.

set TARGET_EXE=%~dp0RetroArte.exe
set TARGET_ICON=%~dp0icon.ico
set SHORTCUT_NAME=RetroArte.lnk

powershell -NoProfile -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut([System.IO.Path]::Combine([Environment]::GetFolderPath('Desktop'), '%SHORTCUT_NAME%')); $s.TargetPath = '%TARGET_EXE%'; $s.WorkingDirectory = '%~dp0'; $s.IconLocation = '%TARGET_ICON%'; $s.Description = 'RetroArte - Frontend de Emulacao Artefactho'; $s.Save()"

if %ERRORLEVEL% EQU 0 (
    echo [OK] Atalho 'RetroArte' criado com sucesso na Area de Trabalho!
) else (
    echo [FALHA] Nao foi possivel criar o atalho automaticamente.
)
echo.
timeout /t 3 >nul
exit /b %ERRORLEVEL%
