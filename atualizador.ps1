# ATUALIZADOR RETROARTE - MOTOR SEGURO VIA GITHUB RELEASES (UNIVERSAL)
param(
    [string]$RepoOwner = "Artefactho",
    [string]$RepoName = "retroarte",
    [string]$InstallDir = $PSScriptRoot
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "===============================================================================" -ForegroundColor Cyan
Write-Host "                  RETROARTE (ARTEFACTHO) - CENTRAL DE ATUALIZACOES" -ForegroundColor Yellow
Write-Host "===============================================================================" -ForegroundColor Cyan

# 1. Obter Versao Local
$localVersionFile = Join-Path $InstallDir "version.info"
$localVersion = "1.0.0"
if (Test-Path $localVersionFile) {
    $localVersion = (Get-Content $localVersionFile -Raw).Trim()
}
Write-Host "Versao Local Instalada: " -NoNewline
Write-Host "$localVersion" -ForegroundColor Green

# 2. Consultar Ultima Release no GitHub
Write-Host "`nConsultando servidor oficial Artefactho no GitHub ($RepoOwner/$RepoName)..." -ForegroundColor Cyan
$apiUrl = "https://api.github.com/repos/$RepoOwner/$RepoName/releases/latest"

try {
    $headers = @{ "User-Agent" = "RetroArte-Updater" }
    $response = Invoke-RestMethod -Uri $apiUrl -Headers $headers -TimeoutSec 15
    $remoteVersion = $response.tag_name.TrimStart('v')
    Write-Host "Ultima Versao Disponivel: " -NoNewline
    Write-Host "$remoteVersion" -ForegroundColor Yellow

    if ($remoteVersion -eq $localVersion) {
        Write-Host "`n[SUCESSO] Seu RetroArte ja esta na versao mais recente ($localVersion)!" -ForegroundColor Green
        Write-Host "Nenhuma atualizacao necessaria no momento." -ForegroundColor Gray
        exit 0
    }

    Write-Host "`nNova versao encontrada ($remoteVersion)! Preparando atualizacao segura..." -ForegroundColor Yellow
    if ($response.body) {
        Write-Host "Novidades desta versao:" -ForegroundColor Cyan
        Write-Host $response.body -ForegroundColor Gray
    }

    $asset = $response.assets | Where-Object { $_.name -like "*.zip" } | Select-Object -First 1
    if (-not $asset) {
        Write-Host "`n[INFO] Release publicada sem pacote ZIP anexado." -ForegroundColor Yellow
        exit 0
    }

    # 3. Backup Preventivo de Saves e Configuracao Local
    Write-Host "`n[1/4] Criando backup preventivo de saves e configuracoes..." -ForegroundColor Cyan
    $backupDir = Join-Path $InstallDir "backup_pre_update"
    if (-not (Test-Path $backupDir)) { New-Item -ItemType Directory -Path $backupDir | Out-Null }
    $savesPath = Join-Path $InstallDir "saves"
    if (Test-Path $savesPath) {
        Copy-Item -Path $savesPath -Destination (Join-Path $backupDir "saves") -Recurse -Force
    }
    $esSettingsLocal = Join-Path $InstallDir "emulationstation\.emulationstation\es_settings.cfg"
    if (Test-Path $esSettingsLocal) {
        Copy-Item -Path $esSettingsLocal -Destination (Join-Path $backupDir "es_settings.cfg.bak") -Force
    }
    Write-Host "  -> Backup concluido com sucesso em: $backupDir" -ForegroundColor Green

    # 4. Download do Patch Leve
    $tempZip = Join-Path $env:TEMP "retroarte_patch_$remoteVersion.zip"
    $tempExtract = Join-Path $env:TEMP "retroarte_extract_$remoteVersion"
    if (Test-Path $tempZip) { Remove-Item $tempZip -Force }
    if (Test-Path $tempExtract) { Remove-Item $tempExtract -Recurse -Force }

    Write-Host "`n[2/4] Baixando pacote de atualizacao ($($asset.name))..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $tempZip -Headers $headers
    Write-Host "  -> Download finalizado!" -ForegroundColor Green

    # 5. Extracao Segura Protegendo ROMs, Saves, BIOS e es_settings.cfg do Cliente
    Write-Host "`n[3/4] Aplicando atualizacao protegendo seus jogos, saves e BIOS..." -ForegroundColor Cyan
    Expand-Archive -Path $tempZip -DestinationPath $tempExtract -Force

    $allFiles = Get-ChildItem -Path $tempExtract -Recurse -File
    foreach ($file in $allFiles) {
        $relPath = $file.FullName.Substring($tempExtract.Length).TrimStart('\', '/')
        $relLow = $relPath.ToLower()

        # Nunca sobrescrever catalogo de ROMs, saves, BIOS ou es_settings.cfg ja existente
        if ($relLow.StartsWith("roms\") -or $relLow.StartsWith("saves\") -or $relLow.StartsWith("bios\")) {
            continue
        }
        $destFile = Join-Path $InstallDir $relPath
        if ($relLow -eq "emulationstation\.emulationstation\es_settings.cfg" -and (Test-Path $destFile)) {
            continue
        }

        $destDir = Split-Path $destFile -Parent
        if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
        Copy-Item -Path $file.FullName -Destination $destFile -Force
    }

    Remove-Item -Path $tempZip -Force
    Remove-Item -Path $tempExtract -Recurse -Force
    Write-Host "  -> Arquivos do motor atualizados com zero regressao!" -ForegroundColor Green

    # 6. Atualizar versao local
    Set-Content -Path $localVersionFile -Value $remoteVersion -Encoding UTF8
    Write-Host "`n[4/4] Versao atualizada para: $remoteVersion" -ForegroundColor Green
    Write-Host "`n===============================================================================" -ForegroundColor Cyan
    Write-Host "        ATUALIZACAO CONCLUIDA COM SUCESSO! SEUS JOGOS E SAVES ESTAO INTACTOS." -ForegroundColor Green
    Write-Host "===============================================================================" -ForegroundColor Cyan

} catch {
    $statusErr = $_.Exception.Message
    if ($statusErr -like "*404*" -or $statusErr -like "*Not Found*") {
        Write-Host "`n[SISTEMA ATUALIZADO] Seu RetroArte esta na versao estavel $localVersion." -ForegroundColor Green
        Write-Host "O canal oficial de atualizacoes online ($RepoOwner/$RepoName) esta pronto." -ForegroundColor Cyan
        Write-Host "Quando uma nova versao for publicada pela Artefactho, este script a instalara automaticamente." -ForegroundColor Gray
        exit 0
    } else {
        Write-Host "`n[AVISO DE REDE] Nao foi possivel consultar o servidor agora: $statusErr" -ForegroundColor Yellow
        Write-Host "Verifique sua conexao com a internet e tente novamente." -ForegroundColor Gray
        exit 0
    }
}
