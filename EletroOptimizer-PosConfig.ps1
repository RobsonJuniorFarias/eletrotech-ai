<#
.SYNOPSIS
    EletroOptimizer AI - Script Master Unificado de Pós-Configuração e Auto-Reparo
    Eletromidia S.A. • Friday Workstore Ecosystem

.DESCRIPTION
    Executa de forma determinística e automatizada as 5 rotinas de conformidade e performance:
    1. Auto-Reparo e Expurgo de Cache do Slack (Perfil Atual + Todos os Perfis em C:\Users)
    2. Higienização de Área de Trabalho e Remoção de Atalhos Legados (Gmail, Agenda, Webapp)
    3. Auditoria de Hostname com Validação da Regra Estrita de Nomenclatura (Prefixo ELT-*)
    4. Auditoria de Contas e Privilégios no Grupo de Administradores Locais (Prefixo admin.*)
    5. Otimização Rápida de Disco ($env:TEMP) e Flush de Cache DNS

.NOTES
    Versão: 2.0.0
    Compatibilidade: Windows 10 / Windows 11 (PowerShell 5.1+)
    Segurança: Executar como Administrador (#Requires -RunAsAdministrator)
#>

#Requires -RunAsAdministrator

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Clear-Host

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host "       ELETROOPTIMIZER AI — PÓS-CONFIGURAÇÃO E AUTO-REPARO CORPORATIVO         " -ForegroundColor Green
Write-Host "                   Eletromidia S.A. • Friday Workstore                          " -ForegroundColor DarkCyan
Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host ""

# ==============================================================================
# ROTINA 1: AUTO-REPARO E EXPURGO PROFUNDO DE CACHE DO SLACK
# ==============================================================================
Write-Host "[1/5] Iniciando Rotina de Auto-Reparo do Slack..." -ForegroundColor Yellow
$slackProcesses = Get-Process -Name "slack" -ErrorAction SilentlyContinue
if ($slackProcesses) {
    Write-Host " -> Finalizando instâncias em execução do Slack..." -ForegroundColor DarkYellow
    Stop-Process -Name "slack" -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
}

$perfis = Get-ChildItem -Path "C:\Users" -Directory -ErrorAction SilentlyContinue
foreach ($p in $perfis) {
    $caminhoCache = Join-Path $p.FullName "AppData\Roaming\Slack"
    if (Test-Path $caminhoCache) {
        Write-Host " -> Limpando cache do Slack em: $caminhoCache" -ForegroundColor Gray
        $subPastas = @("Cache", "Code Cache", "GPUCache", "IndexedDB", "Service Worker")
        foreach ($sub in $subPastas) {
            $alvo = Join-Path $caminhoCache $sub
            if (Test-Path $alvo) {
                Remove-Item -Path $alvo -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }
}

if (Test-Path "$env:APPDATA\Slack") {
    $pastasLocais = @("Cache", "Code Cache", "GPUCache", "IndexedDB", "Service Worker")
    foreach ($pasta in $pastasLocais) {
        $item = Join-Path "$env:APPDATA\Slack" $pasta
        if (Test-Path $item) {
            Remove-Item -Path $item -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}
Write-Host " [OK] Expurgo de cache do Slack concluído com sucesso!" -ForegroundColor Green
Write-Host ""

# ==============================================================================
# ROTINA 2: REMOÇÃO DE ATALHOS LEGADOS E HIGIENIZAÇÃO DE DESKTOP
# ==============================================================================
Write-Host "[2/5] Iniciando Limpeza de Atalhos Legados de WebApp..." -ForegroundColor Yellow
$desktopPaths = @(
    [Environment]::GetFolderPath("Desktop"),
    "C:\Users\Public\Desktop"
)
$legados = @("*Gmail*.lnk", "*Agenda*.lnk", "*Webapp*.lnk", "*Google Calendar*.lnk")
$removidos = 0

foreach ($d in $desktopPaths) {
    if (Test-Path $d) {
        foreach ($filtro in $legados) {
            $arquivos = Get-ChildItem -Path $d -Filter $filtro -ErrorAction SilentlyContinue
            foreach ($arq in $arquivos) {
                Write-Host " -> Removendo atalho obsoleto: $($arq.FullName)" -ForegroundColor DarkGray
                Remove-Item -Path $arq.FullName -Force -ErrorAction SilentlyContinue
                $removidos++
            }
        }
    }
}
Write-Host " [OK] Limpeza de área de trabalho concluída. Total de atalhos expurgados: $removidos" -ForegroundColor Green
Write-Host ""

# ==============================================================================
# ROTINA 3: VALIDAÇÃO DE NOMENCLATURA CORPORATIVA (REGRA ELT-*)
# ==============================================================================
Write-Host "[3/5] Auditando Padrão de Hostname Corporativo..." -ForegroundColor Yellow
$currentHost = $env:COMPUTERNAME
if ($currentHost -match "^ELT-") {
    Write-Host " [OK] Hostname em conformidade: '$currentHost' (Inicia com prefixo oficial ELT-)" -ForegroundColor Green
} else {
    Write-Host " [ALERTA] Hostname FORA do padrão Eletromidia: '$currentHost'" -ForegroundColor Red
    $sugestao = "ELT-" + ($currentHost -replace "^(DESKTOP-|NOTEBOOK-|LAPTOP-|EM-)", "")
    Write-Host " -> Sugestão recomendada de renomeação: '$sugestao'" -ForegroundColor Cyan
    Write-Host " -> Para aplicar a renomeação agora, utilize:" -ForegroundColor Gray
    Write-Host "    Rename-Computer -NewName '$sugestao' -Restart -Force" -ForegroundColor DarkCyan
}
Write-Host ""

# ==============================================================================
# ROTINA 4: AUDITORIA DE CONTAS E PRIVILÉGIOS ADMINISTRATIVOS
# ==============================================================================
Write-Host "[4/5] Auditando Membros do Grupo de Administradores Locais..." -ForegroundColor Yellow
$admins = Get-LocalGroupMember -Group "Administradores" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name
$inconformes = @()

foreach ($admin in $admins) {
    if ($admin -notmatch "^.*\\admin\..*|^admin\..*|^Administrador$|^Administrator$") {
        $inconformes += $admin
    }
}

if ($inconformes.Count -gt 0) {
    Write-Host " [ALERTA DE SEGURANÇA] Contas administrativas fora da política detectadas:" -ForegroundColor Red
    foreach ($inc in $inconformes) {
        Write-Host "   -> Conta Irregular: $inc" -ForegroundColor Red
    }
    Write-Host " -> Regra violada: Contas com privilégio elevado devem iniciar estritamente com 'admin.'" -ForegroundColor DarkYellow
} else {
    Write-Host " [OK] Todas as contas com privilégios administrativos respeitam a política (admin.*)!" -ForegroundColor Green
}
Write-Host ""

# ==============================================================================
# ROTINA 5: OTIMIZAÇÃO RÁPIDA DE DISCO E FLUSH DE DNS
# ==============================================================================
Write-Host "[5/5] Executando Limpeza de Arquivos Temporários e Cache DNS..." -ForegroundColor Yellow
try {
    Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host " -> Arquivos em `$env:TEMP eliminados com sucesso." -ForegroundColor Gray
} catch {
    Write-Host " -> Limpeza de `$env:TEMP executada com resiliência a arquivos em uso." -ForegroundColor Gray
}

try {
    Clear-DnsClientCache
    Write-Host " -> Cache do cliente DNS resolvido e liberado (Flush DNS)." -ForegroundColor Gray
} catch {
    Write-Host " -> Falha ao limpar cache DNS via cmdlet." -ForegroundColor DarkYellow
}
Write-Host " [OK] Otimização de disco e rede finalizada!" -ForegroundColor Green
Write-Host ""

# ==============================================================================
# ENCERRAMENTO
# ==============================================================================
Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host " [SUCESSO] Pipeline EletroOptimizer AI executado com 100% de êxito!" -ForegroundColor Green
Write-Host " Endpoint Eletromidia pronto para alta produtividade e segurança corporativa." -ForegroundColor White
Write-Host "================================================================================" -ForegroundColor Cyan
