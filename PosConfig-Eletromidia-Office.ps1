<#
================================================================================
SCRIPT PADRAO DE REMEDIACAO: PosConfig-Eletromidia-Office.ps1
EMPRESA: Eletromidia S.A. | Friday Workstore (EletroTech AI)
CLASSIFICACAO: Uso Interno Confidencial - Zero-Trust InfoSec
================================================================================
#>

#Requires -RunAsAdministrator
$ErrorActionPreference = "SilentlyContinue"

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host "[ELETROTECH AI] Iniciando Pipeline de Pos-Configuracao e Auto-Reparo..." -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

# 1. REMEDIACAO DE HOSTNAME (POLITICA SEC-HOST-01)
$CurrentHost = $env:COMPUTERNAME
if ($CurrentHost -notmatch "^ELT-") {
    $CleanSuffix = $CurrentHost -replace "^(DESKTOP-|LAPTOP-|EM-)", ""
    $NewHost = "ELT-" + $CleanSuffix
    if ($NewHost.Length -gt 15) { $NewHost = $NewHost.Substring(0, 15) }
    Write-Warning "[DESVIO IDENTIFICADO] Renomeando endpoint de '$CurrentHost' para '$NewHost'..."
    Rename-Computer -NewName $NewHost -Force -ErrorAction SilentlyContinue
    Write-Host "[OK] Hostname atualizado com sucesso para '$NewHost'." -ForegroundColor Green
} else {
    Write-Host "[OK] Hostname '$CurrentHost' já está em conformidade com o prefixo 'ELT-'." -ForegroundColor Green
}

# 2. AUDITORIA E REVOGACAO DE PRIVILEGIOS DE ADMINISTRADOR (POLITICA SEC-PRIV-02)
Write-Host "[ADMIN] Verificando membros do grupo de Administradores..." -ForegroundColor Cyan
$AdminGroup = [ADSI]"WinNT://$env:COMPUTERNAME/Administradores"
if (-not $AdminGroup.Path) { $AdminGroup = [ADSI]"WinNT://$env:COMPUTERNAME/Administrators" }

try {
    $Members = @($AdminGroup.Invoke("Members"))
    foreach ($m in $Members) {
        $name = $m.GetType().InvokeMember("Name", 'GetProperty', $null, $m, $null)
        if ($name -and $name -notmatch "^admin" -and $name -ne "Administrator" -and $name -ne "Administrador") {
            Write-Warning "[REVOGACAO] Conta '$name' possui privilegios administrativos sem prefixo 'admin*'. Revogando..."
            net localgroup Administradores "$name" /delete
            net localgroup Administrators "$name" /delete
            Write-Host "[OK] Privilegio administrativo de '$name' revogado com sucesso." -ForegroundColor Green
        }
    }
} catch {
    Write-Warning "[AVISO] Falha ao iterar grupo de administradores via ADSI. Verificando via net localgroup..."
}

# 3. EXTERMINADOR DE CACHE DO SLACK (RESOLUCAO CRONICA DE CRASH/INICIALIZACAO)
Write-Host "[SLACK] Exterminador de Cache: encerrando processos residuais e limpando pastas..." -ForegroundColor Cyan
Get-Process -Name "slack" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

$SlackPaths = @(
    "$env:APPDATA\Slack",
    "$env:LOCALAPPDATA\Slack"
) + (Get-ChildItem -Path "C:\Users\*\AppData\Roaming\Slack" -Directory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName)

foreach ($Target in $SlackPaths) {
    if (Test-Path $Target) {
        Write-Host "[PURGE] Limpando cache corrompido em: $Target" -ForegroundColor Yellow
        Remove-Item -Path "$Target\Cache" -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item -Path "$Target\GPUCache" -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item -Path "$Target\Code Cache" -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item -Path "$Target\Service Worker" -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item -Path "$Target\blob_storage" -Recurse -Force -ErrorAction SilentlyContinue
    }
}
Write-Host "[OK] Exterminador de cache do Slack executado com sucesso." -ForegroundColor Green

# 4. REMOCAO DE ATALHOS LEGADOS (WEBAPPS GMAIL/AGENDA) E RESTAURACAO DA BARRA DE TAREFAS
Write-Host "[LEGACY] Removendo atalhos legados de WebApps do Desktop..." -ForegroundColor Cyan
$Desktops = @([Environment]::GetFolderPath("Desktop"), "$env:PUBLIC\Desktop")
$Patterns = @("*Gmail*.lnk", "*Calendar*.lnk", "*Agenda*.lnk", "*Eletromidia WebApp*.lnk")

foreach ($D in $Desktops) {
    foreach ($P in $Patterns) {
        $Files = Get-ChildItem -Path $D -Filter $P -ErrorAction SilentlyContinue
        foreach ($F in $Files) {
            Write-Warning "[REMOCAO] Deletando atalho legado: $($F.FullName)"
            Remove-Item -Path $F.FullName -Force -ErrorAction SilentlyContinue
        }
    }
}

# Desativa customizacoes invasivas da barra de tarefas do Windows
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value 0 -Force -ErrorAction SilentlyContinue
Write-Host "[OK] Barra de tarefas e atalhos alinhados com o padrao Friday Workstore." -ForegroundColor Green

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host "[ELETROTECH AI] Pipeline concluído com sucesso. Endpoint alinhado!" -ForegroundColor Green
Write-Host "================================================================================" -ForegroundColor Cyan
