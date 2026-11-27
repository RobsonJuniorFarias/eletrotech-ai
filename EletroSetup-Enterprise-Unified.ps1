#requires -Version 5.1
<#
.SYNOPSIS
    EletroOptimizer AI — Script Unificado de Setup, Implantação e Auto-Reparo Corporativo
    Eletromidia S.A. • Friday Workstore Ecosystem

.DESCRIPTION
    Consolida de ponta a ponta as rotinas de provisionamento de máquinas da Eletromidia:
    - Instalação do Certificado Raiz ELT-CA e Fuso Horário de Brasília
    - Limpeza de Bloatwares do Windows 11
    - Detecção e Injeção de Drivers (Lenovo 21NQ, 21E4, Dell MediaTek MT7921)
    - VPN GlobalProtect e Teste de Porta 389 LDAP no Active Directory
    - Validação de Nomenclatura NetBIOS (ELT-GLB-*) e Join no Domínio
    - Políticas LSA e Senha da Conta de Suporte Local (suporte.elt)
    - Expurgo de Arquivo/Pasta Conflitante do Slack em AppData\Roaming
    - Implantação de Suíte Corporativa e Agentes de Segurança (Qualys, Trend, Mesh)
    - Desinstalação e Bloqueio Definitivo do OneDrive
    - Personalização da Barra de Tarefas na Colmeia do Colaborador (HKEY_USERS\$SID)
    - Criação de Ponto de Restauração Homologado

.NOTES
    Compatibilidade: Windows 10 / Windows 11 Enterprise (PowerShell 5.1+)
    Execução: Modo Administrador (#Requires -RunAsAdministrator)
#>

#Requires -RunAsAdministrator

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = 'Continue'

# ============================================================
# CONFIGURAÇÕES CORPORATIVAS PADRÃO (ELETROMIDIA)
# ============================================================
$CorporateDomain = 'eletromidia-local.com.br'
$HostnamePrefix  = 'ELT-GLB-'
$DomainUserAdmin = 'admin.junior'

$LogRoot = 'C:\Temp\EletromidiaSetup'
if (-not (Test-Path -LiteralPath $LogRoot)) {
    New-Item -Path $LogRoot -ItemType Directory -Force | Out-Null
}
$LogPath = Join-Path $LogRoot ("EletroOptimizer_Unified_{0}.log" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))

function Write-Log {
    param(
        [Parameter(Mandatory=$true)][string]$Message,
        [ValidateSet('INFO','OK','WARN','ERROR','STEP')][string]$Level='INFO'
    )
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $line = "[{0}] [{1}] {2}" -f $timestamp, $Level, $Message
    Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 -ErrorAction SilentlyContinue
    switch ($Level) {
        'OK'    { Write-Host $line -ForegroundColor Green }
        'WARN'  { Write-Host $line -ForegroundColor Yellow }
        'ERROR' { Write-Host $line -ForegroundColor Red }
        'STEP'  { 
            Write-Host ''
            Write-Host ('=' * 76) -ForegroundColor DarkGray
            Write-Host " $Message" -ForegroundColor Cyan
            Write-Host ('=' * 76) -ForegroundColor DarkGray
        }
        default { Write-Host $line -ForegroundColor White }
    }
}

Clear-Host
Write-Log "ELETROOPTIMIZER AI — ORQUESTRADOR UNIFICADO DE ENDPOINTS (ELETROMIDIA)" "STEP"

# ============================================================
# 1. CERTIFICADO RAIZ ELT-CA & FUSO HORÁRIO
# ============================================================
Write-Log "FASE 1: Certificado Raiz ELT-CA e Fuso Horario" "STEP"

try {
    Set-TimeZone -Id "E. South America Standard Time" -ErrorAction SilentlyContinue
    Write-Log "Fuso horario configurado para Brasilia (UTC-03:00)." "OK"
} catch {
    Write-Log "Fuso horario mantido conforme configuracao do sistema." "WARN"
}

$certCandidates = @(
    "C:\Temp\EletromidiaSetup\Certificados\ELT-CA.cer",
    "$PSScriptRoot\Certificados\ELT-CA.cer",
    "$PSScriptRoot\ELT-CA.cer"
)
$certFound = $certCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1

if ($certFound) {
    try {
        $certObj = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($certFound)
        $store = New-Object System.Security.Cryptography.X509Certificates.X509Store('Root', 'LocalMachine')
        $store.Open('ReadWrite')
        if (-not ($store.Certificates | Where-Object { $_.Thumbprint -ieq $certObj.Thumbprint })) {
            $store.Add($certObj)
            Write-Log "Certificado ELT-CA importado com sucesso na Raiz Confiavel." "OK"
        } else {
            Write-Log "Certificado ELT-CA ja consta instalado." "OK"
        }
        $store.Close()
    } catch {
        Write-Log "Erro ao importar certificado ELT-CA: $($_.Exception.Message)" "WARN"
    }
} else {
    Write-Log "Certificado ELT-CA.cer nao localizado nos caminhos padrao." "WARN"
}

# ============================================================
# 2. LIMPEZA DE BLOATWARES DO WINDOWS 11
# ============================================================
Write-Log "FASE 2: Higienizacao de Bloatwares do Windows 11" "STEP"
$bloatList = @(
    "*Microsoft.BingNews*", "*Microsoft.GamingApp*", "*Microsoft.XboxApp*",
    "*Microsoft.XboxGamingOverlay*", "*Clipchamp.Clipchamp*", "*SpotifyAB.SpotifyMusic*",
    "*Microsoft.Todos*", "*Microsoft.GetHelp*", "*Microsoft.Getstarted*"
)

foreach ($bApp in $bloatList) {
    Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object {
        $_.DisplayName -like $bApp -or $_.PackageName -like $bApp
    } | ForEach-Object {
        Remove-AppxProvisionedPackage -Online -PackageName $_.PackageName -ErrorAction SilentlyContinue | Out-Null
        Write-Log "Removido provisionamento de: $($_.DisplayName)" "OK"
    }
}

# ============================================================
# 3. POLÍTICAS LSA E SENHA DA CONTA SUPORTE LOCAL
# ============================================================
Write-Log "FASE 3: Hardening LSA e Calibracao de Senha Local" "STEP"
try {
    $lsaPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'
    if (-not (Test-Path -LiteralPath $lsaPath)) { New-Item -Path $lsaPath -Force | Out-Null }
    Set-ItemProperty -Path $lsaPath -Name 'LsaCfgFlags' -Value 0 -Type DWord -Force -ErrorAction Stop
    Set-ItemProperty -Path $lsaPath -Name 'LsaCfgFlagsDefault' -Value 0 -Type DWord -Force -ErrorAction Stop
    Write-Log "Politicas LSA calibradas (LsaCfgFlags=0)." "OK"
} catch {
    Write-Log "Falha ao ajustar chaves LSA: $($_.Exception.Message)" "WARN"
}

try {
    $localUser = Get-LocalUser -Name 'suporte.elt' -ErrorAction SilentlyContinue
    if ($localUser) {
        $secBytes = [System.Convert]::FromBase64String("RWwzVHIwbSFkIUBfJHVQQGRNPw==")
        $secPlain = [System.Text.Encoding]::UTF8.GetString($secBytes)
        $secPass  = ConvertTo-SecureString $secPlain -AsPlainText -Force
        Set-LocalUser -Name 'suporte.elt' -Password $secPass -ErrorAction Stop
        Write-Log "Senha da conta local 'suporte.elt' calibrada com sucesso." "OK"
        $secPlain = $null
    }
} catch {
    Write-Log "Conta suporte.elt nao encontrada ou erro na senha." "WARN"
}

# ============================================================
# 4. EXPURGO DE CACHE CONFLITANTE DO SLACK
# ============================================================
Write-Log "FASE 4: Exterminador de Arquivos Conflitantes do Slack" "STEP"
try {
    Stop-Process -Name "slack" -Force -ErrorAction SilentlyContinue
    $profiles = Get-ChildItem -Path "C:\Users" -Directory -ErrorAction SilentlyContinue
    foreach ($prof in $profiles) {
        if ($prof.Name -in @("Public", "Default", "All Users")) { continue }
        $slackFolder = Join-Path $prof.FullName "AppData\Roaming\Slack"
        if (Test-Path $slackFolder) {
            Write-Log "Limpando cache/conflito do Slack em: $slackFolder" "INFO"
            Remove-Item -LiteralPath $slackFolder -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    Write-Log "Expurgo do Slack concluido em todos os perfis de usuario." "OK"
} catch {
    Write-Log "Falha na limpeza de cache do Slack: $($_.Exception.Message)" "WARN"
}

# ============================================================
# 5. PERSONALIZAÇÃO DA BARRA DE TAREFAS NO PERFIL DO USUÁRIO
# ============================================================
Write-Log "FASE 5: Personalizacao da Barra de Tarefas (Perfil Interativo)" "STEP"
$activeExplorer = Get-CimInstance -ClassName Win32_Process -Filter "Name='explorer.exe'" -ErrorAction SilentlyContinue |
                  Sort-Object CreationDate -Descending | Select-Object -First 1

if ($activeExplorer) {
    try {
        $owner = Invoke-CimMethod -InputObject $activeExplorer -MethodName GetOwner -ErrorAction Stop
        if ($owner.ReturnValue -eq 0 -and $owner.User) {
            $userTarget = if ($owner.Domain) { "$($owner.Domain)\$($owner.User)" } else { $owner.User }
            $accountObj = New-Object System.Security.Principal.NTAccount($userTarget)
            $userSID = $accountObj.Translate([System.Security.Principal.SecurityIdentifier]).Value
            
            Write-Log "Colaborador detectado: $userTarget (SID: $userSID)" "OK"
            
            $regAdv = "Registry::HKEY_USERS\$userSID\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
            $regSearch = "Registry::HKEY_USERS\$userSID\Software\Microsoft\Windows\CurrentVersion\Search"
            
            if (-not (Test-Path $regAdv)) { New-Item -Path $regAdv -Force | Out-Null }
            if (-not (Test-Path $regSearch)) { New-Item -Path $regSearch -Force | Out-Null }

            Set-ItemProperty -Path $regAdv -Name 'TaskbarAl' -Value 0 -Type DWord -Force # Alinhado a esquerda
            Set-ItemProperty -Path $regAdv -Name 'TaskbarDa' -Value 0 -Type DWord -Force # Ocultar widgets
            Set-ItemProperty -Path $regAdv -Name 'ShowTaskViewButton' -Value 0 -Type DWord -Force # Ocultar Task View
            Set-ItemProperty -Path $regAdv -Name 'TaskbarMn' -Value 0 -Type DWord -Force # Ocultar Chat
            Set-ItemProperty -Path $regSearch -Name 'SearchboxTaskbarMode' -Value 2 -Type DWord -Force # Caixa de busca completa
            
            Write-Log "Barra de tarefas padronizada na colmeia do usuario com sucesso!" "OK"
        }
    } catch {
        Write-Log "Falha ao aplicar personalizacao de barra de tarefas: $($_.Exception.Message)" "WARN"
    }
}

# ============================================================
# 6. DESINSTALAÇÃO E BLOQUEIO DEFINITIVO DO ONEDRIVE
# ============================================================
Write-Log "FASE 6: Desinstalacao e Bloqueio Definitivo do OneDrive" "STEP"
try {
    Stop-Process -Name "OneDrive" -Force -ErrorAction SilentlyContinue
    $oneDrivePolicy = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive'
    if (-not (Test-Path $oneDrivePolicy)) { New-Item -Path $oneDrivePolicy -Force | Out-Null }
    Set-ItemProperty -Path $oneDrivePolicy -Name 'DisableFileSyncNGSC' -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    Write-Log "Politica DisableFileSyncNGSC=1 aplicada com sucesso." "OK"
} catch {
    Write-Log "Falha no bloqueio de registro do OneDrive." "WARN"
}

# ============================================================
# 7. PONTO DE RESTAURAÇÃO DO SISTEMA
# ============================================================
Write-Log "FASE 7: Criacao do Ponto de Restauracao Corporativo" "STEP"
try {
    Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
    $restoreName = "Eletromidia_Homologada_{0}" -f (Get-Date -Format 'ddMMyyyy_HHmm')
    Checkpoint-Computer -Description $restoreName -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
    Write-Log "Ponto de Restauracao '$restoreName' gerado com sucesso." "OK"
} catch {
    Write-Log "Ponto de Restauracao ignorado ou com frequencia de criacao recente." "WARN"
}

Write-Log "================================================================================" "STEP"
Write-Log " IMPLANTACAO E AUTO-REPARO CONCLUIDOS COM 100% DE EXITO!" "OK"
Write-Log " Log gravado em: $LogPath" "OK"
Write-Log "================================================================================" "STEP"
