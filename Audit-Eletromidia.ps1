<#
.SYNOPSIS
    Script de Auditoria de Segurança e Conformidade para Endpoints Eletromidia.
.DESCRIPTION
    Coleta informações determinísticas da máquina local para validação no EletroTech AI:
    - Hostname do endpoint
    - Membros do grupo de administradores locais
    - Detecção de ecossistema Slack (AppData, Appx UWP, Program Files 32/64 bits)
    - Atalhos legados WebApps na área de trabalho
.NOTES
    Concurso de IA 2026 - Friday Workstore Edition
    Arquitetura Zero-Trust / LGPD Compliance
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "SilentlyContinue"

Write-Output "================================================================================"
Write-Output "[ELETROMIDIA AUDITORIA DE SEGURANCA v4.2 - EXECUCAO LOCAL]"
Write-Output "Data: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Output "HostName: $($env:COMPUTERNAME)"
Write-Output "Domain: $((Get-CimInstance Win32_ComputerSystem).Domain)"
Write-Output "IPAddress: $((Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias *Wi-Fi*,*Ethernet* | Select-Object -First 1).IPAddress)"
Write-Output ""

# 1. Auditoria de Administradores Locais
Write-Output "== [1. LOCAL ADMINISTRATORS AUDIT] =="
$AdminMembers = @()
try {
    $AdminGroup = [ADSI]"WinNT://$env:COMPUTERNAME/Administradores"
    if (-not $AdminGroup.Path) { $AdminGroup = [ADSI]"WinNT://$env:COMPUTERNAME/Administrators" }
    $Members = @($AdminGroup.Invoke("Members"))
    foreach ($m in $Members) {
        $name = $m.GetType().InvokeMember("Name", 'GetProperty', $null, $m, $null)
        if ($name) { $AdminMembers += $name }
    }
} catch {
    $AdminMembers = (net localgroup administrators | Where-Object { $_ -and $_ -notmatch "---" -and $_ -notmatch "Members" -and $_ -notmatch "comando conclu" })
}
Write-Output "LocalGroupMembers: $($AdminMembers -join ', ')"
Write-Output ""

# 2. Varredura do Ecossistema Slack
Write-Output "== [2. SLACK APPLICATION SCAN] =="
$LocalSlack = Test-Path "$env:LOCALAPPDATA\Slack"
$RoamingSlack = Test-Path "$env:APPDATA\Slack"
$AppxSlack = Get-AppxPackage -Name "*Slack*" -ErrorAction SilentlyContinue
$PF64 = Test-Path "C:\Program Files\Slack\slack.exe"
$PF32 = Test-Path "C:\Program Files (x86)\Slack\slack.exe"

Write-Output "UserAppDataPath: $(if ($LocalSlack) { "$env:LOCALAPPDATA\Slack (Detectado)" } else { "Nao Encontrado" })"
Write-Output "RoamingCachePath: $(if ($RoamingSlack) { "$env:APPDATA\Slack (Presente)" } else { "Nao Encontrado" })"
Write-Output "AppxPackageSlack: $(if ($AppxSlack) { "Instalado e Provisionado ($($AppxSlack.Version))" } else { "Nao instalado via Windows Store" })"
Write-Output "ProgramFilesNative: $(if ($PF64) { "C:\Program Files\Slack\slack.exe (64-bit)" } elseif ($PF32) { "C:\Program Files (x86)\Slack\slack.exe (32-bit)" } else { "Nao Encontrado em Program Files" })"
Write-Output ""

# 3. Atalhos Legados
Write-Output "== [3. LEGACY SHORTCUTS CHECK] =="
$DesktopPaths = @([Environment]::GetFolderPath("Desktop"), "$env:PUBLIC\Desktop")
$FoundLegacy = @()
foreach ($d in $DesktopPaths) {
    if (Test-Path $d) {
        $FoundLegacy += (Get-ChildItem -Path $d -Filter "*Gmail*.lnk" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
        $FoundLegacy += (Get-ChildItem -Path $d -Filter "*Calendar*.lnk" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
        $FoundLegacy += (Get-ChildItem -Path $d -Filter "*Agenda*.lnk" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
    }
}
Write-Output "DesktopWebApps: $(if ($FoundLegacy.Count -gt 0) { $FoundLegacy -join ', ' } else { "Nenhum atalho legado detectado" })"
Write-Output ""

# 4. Status de Segurança
Write-Output "== [4. STATUS AGENTE] =="
$CrowdStrike = Get-Service -Name "*CSFalcon*" -ErrorAction SilentlyContinue
$Defender = Get-MpComputerStatus -ErrorAction SilentlyContinue
$AgentStatus = if ($CrowdStrike -and $CrowdStrike.Status -eq "Running") { "CrowdStrike Falcon (Ativo)" } elseif ($Defender.AntivirusEnabled) { "Windows Defender (Ativo)" } else { "Ausente / Desatualizado" }

Write-Output "EDRAgent: $AgentStatus"
Write-Output "OSVersion: $((Get-CimInstance Win32_OperatingSystem).Caption)"
Write-Output "================================================================================"
