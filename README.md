# ⚡ EletroTech AI — Eletromidia Friday Workstore

> **Plataforma Corporativa de Diagnóstico Inteligente, Auto-Reparo, Motor Forense SuperScanner Pro v8, Copiloto de Inventário e Higienização LGPD**  
> *Projeto desenvolvido para a Friday Workstore da Eletromidia — Concurso de IA 2026*

[![Friday Workstore](https://img.shields.io/badge/Friday-Workstore_Connected-00FF66?style=for-the-badge&logo=electron&logoColor=black)](https://github.com/RobsonJuniorFarias/eletrotech-ai)
[![Security Architecture](https://img.shields.io/badge/Architecture-Zero--Trust_Local-0066FF?style=for-the-badge&logo=shield)](https://github.com/RobsonJuniorFarias/eletrotech-ai)
[![SuperScanner Pro v8](https://img.shields.io/badge/Forensics-SuperScanner_Pro_v8-10B981?style=for-the-badge&logo=powershell)](https://github.com/RobsonJuniorFarias/eletrotech-ai)
[![Compliance](https://img.shields.io/badge/Compliance-LGPD_Lei_13.709%2F18-emerald?style=for-the-badge)](https://github.com/RobsonJuniorFarias/eletrotech-ai)

---

## 🏛️ Visão Geral e Arquitetura

O **EletroTech AI** é uma Single-Page Application (SPA) unificada, resiliente e de nível corporativo projetada para operar no ecossistema **Friday Workstore** da **Eletromidia**. A aplicação combina inteligência heurística client-side, automação via PowerShell, motor forense avançado contra falhas críticas (BSOD) e conformidade estrita com a **LGPD (Lei Geral de Proteção de Dados)** e políticas de Segurança da Informação.

### 🛡️ Princípios de Design & Segurança (Zero-Trust Local)
1. **Processamento 100% Client-Side:** Todo parsing de logs, higienização por RegEx, correlação forense e inferência semântica ocorrem no navegador do cliente, sem tráfego de dados confidenciais para servidores externos.
2. **Design System Friday & Eletromidia:** Interface moderna baseada em Tailwind CSS com tema escuro (`#0B0F19`), detalhes no azul corporativo da Eletromidia e acentos no verde característico do Friday (`#00FF66`).
3. **Resiliência e Determinismo:** Parser assíncrono (`async/await`) que mimetiza um modelo de IA/LLN, gerando artefatos reproduzíveis e determinísticos.

---

## 🚀 Módulos da Aplicação

### 1. 🛠️ Painel de Diagnóstico e Auto-Reparo (Log Parser)
Analisa logs brutos de auditoria gerados pelo script `Audit-Eletromidia.ps1` e valida as regras críticas da Eletromidia:
- **Regra de Hostname (`ENV:COMPUTERNAME`):** Validação estrita do prefixo corporativo `ELT-` (`/^ELT-/i`). Identifica desvios como `DESKTOP-*`, `LAPTOP-*` ou `EM-*`.
- **Regra de Administradores Locais (`LocalGroupMembers`):** Mapeia todas as contas com privilégios administrativos e exige estritamente o prefixo `admin*` (`/^admin/i`). Contas como `robson.junior` ou `suporte.ti` com privilégio de admin são sinalizadas como **"Risco de Privilégio Elevado"**.
- **Detecção do Ecossistema Slack:** Cobre instalações no AppData do usuário, pacotes Appx provisionados no Windows (UWP) e caminhos nativos no Program Files (32 e 64 bits), prevenindo falsos positivos.
- **Gerador de Pipeline de Pós-Configuração (`PosConfig-Eletromidia-Office.ps1`):** Compila sob medida o script corretivo com renomeação de hostname, revogação de admins não-autorizados, exterminador de cache do Slack e limpeza de atalhos legados.

---

### 2. 🔬 SuperScanner Pro v8: Motor Forense & Telemetria em 9 Domínios
Interpreta relatórios emitidos pelo script `SuperScanner-Enterprise-v8.ps1`, categorizando as evidências em **9 áreas funcionais**:

| Domínio | Parâmetros Inspecionados | Regras & Limiares de Alerta |
| :--- | :--- | :--- |
| **1. SISTEMA** | Hostname, Build do Windows, Uptime e WinSxS | Alerta se Uptime > 15 dias; Falha se WinSxS corrompido (`DISM /CheckHealth`); Validação `ELT-*`. |
| **2. HARDWARE** | Cores/Threads da CPU, RAM física total e Wear Level de bateria | Alerta se RAM < 8 GB; Bateria: Alerta se Wear Level >= 30%, Crítico se >= 45% com perda física. |
| **3. DISCO & S.M.A.R.T.** | Status operacional dos discos físicos e espaço livre em C: | Discos Healthy vs Unhealthy; Espaço livre em C:: Alerta se < 20%, Crítico se < 10%. |
| **4. DRIVERS** | Dispositivos Plug-and-Play (PnP) | Falha para qualquer dispositivo com `ConfigManagerErrorCode != 0`. |
| **5. REDE TRIPARTITE** | 1. Ping ao Gateway local<br>2. Conexão externa e resolução DNS (`8.8.8.8` vs `google.com`)<br>3. Sinal Wi-Fi via `netsh` | Alerta se intensidade Wi-Fi < 50%; Falha se Gateway inacessível ou falha de resolução DNS. |
| **6. VPN** | Adaptadores virtuais (Cisco, Fortinet, GlobalProtect, WireGuard) e LDAP porta 389 | Valida presença de adaptador e comunicação porta 389 com o Domain Controller via túnel. |
| **7. DOMÍNIO (AD)** | Canal Seguro do Active Directory (`Test-ComputerSecureChannel`) | Se quebrado ou `False`, registra quebra imediata de relação de confiança do domínio. |
| **8. SEGURANÇA** | BitLocker em C: (`ProtectionStatus = On`) e EDR (`SecurityCenter2`) | Falha se BitLocker estiver desligado ou antivírus ausente. |
| **9. PERFORMANCE** | Consumo de memória RAM em tempo real | Alerta se consumo >= 80%; Crítico se >= 90%. |

#### 🧠 Matriz de Correlação Forense & BugChecks de BSOD
Analisa os últimos 15 dias do Event Log (IDs 41, 1074, 6008, 1001) correlacionando códigos hexadecimais a ações de reparo automatizadas:
- `0x0000009f` (DRIVER_POWER_STATE_FAILURE): Transição de energia travada. **Ação:** Atualizar driver de chipset/energia e desativar Inicialização Rápida (*Fast Startup*).
- `0x000000d1` (DRIVER_IRQL_NOT_LESS_OR_EQUAL): Conflito de memória em drivers de rede/Wi-Fi. **Ação:** Reinstalação limpa dos drivers de rede.
- `0x0000001a` (MEMORY_MANAGEMENT): Falha física de RAM ou arquivo de paginação. **Ação:** Executar diagnóstico de memória do Windows (`mdsched.exe`) e checagem de integridade (`sfc /scannow`).
- `0x00000133` (DPC_WATCHDOG_VIOLATION): Timeout em controladora de SSD NVMe ou driver Wi-Fi. **Ação:** Atualização de firmware do SSD e driver de armazenamento AHCI/NVMe.
- `0x00000124` (WHEA_UNCORRECTABLE_ERROR): Erro de arquitetura de hardware relatado por processador/PCIe. **Ação:** Atualizar BIOS e inspecionar refrigeração.
- **Kernel-Power Event ID 41:** Se contagem >= 3 nos últimos 15 dias, classifica como Crítico, instruindo checagem de energia e desativação do Fast Startup (`powercfg /h off`).

#### ⚡ Geração do Script Corretivo Dinâmico (`Remediate-SuperScanner-v8.ps1`)
Sempre que identificado `[ FALHA]` ou `[ ATEN ]`, o módulo compila o PowerShell sob medida:
1. `Test-ComputerSecureChannel -Repair -Verbose` (Canal de Domínio quebrado)
2. `dism /online /cleanup-image /restorehealth` e `sfc /scannow` (WinSxS corrompido)
3. Padronização de hostname para `ELT-*` e remoção de privilégios de administradores não autorizados
4. Exterminador de cache do Slack (`C:\Users\*\AppData\Roaming\Slack`)
5. Ativação de BitLocker com proteção TPM (`Enable-BitLocker -MountPoint "C:" -EncryptionMethod XtsAes256 -UsedSpaceOnly -TpmProtector`)
6. Desativação de Fast Startup para mitigar BugChecks de energia

---

### 3. 💬 Copiloto de Inventário (NLP Storage & Query)
- **Base de Dados Embutida:** Dataset de 24+ endpoints do parque de máquinas da Eletromidia (fabricantes Dell, Lenovo e Arklok, domínios, departamentos e status do EDR CrowdStrike/Defender).
- **Consultas em Linguagem Natural:** Motor de PLN que interpreta intenções em português (contagens, filtros de fornecedor, máquinas fora do domínio, status de agente de segurança).
- **Visualizações Rápidas:** Gráficos em barras CSS puro e tabela dinâmica filtrável.

---

### 4. 🔐 Higienizador LGPD (Log Sanitizer)
Higienizador client-side baseado em expressões regulares otimizadas para conformidade com a Lei 13.709/2018:
- **Máscara de CPFs:** `\b\d{3}\.\d{3}\.\d{3}-\d{2}\b`
- **Ocultação de RGs:** `\b\d{1,2}\.\d{3}\.\d{3}-[\dXx]\b`
- **Sanitização de Celulares:** Padrão nacional brasileiro `(DDD) 9XXXX-XXXX`
- **Remoção de Senhas em Scripts:** Padrões `-Password "..."`, `-Secret "..."`, etc.
- **Anonimização de Tokens de API:** Bearer JWTs, GitHub Tokens (`ghp_*`) e chaves secretas.
- **Marca D'água Digital de Auditoria:** Hash único de verificação anexado aos metadados do log higienizado.

---

## 📂 Estrutura do Repositório

```plaintext
eletrotech-ai/
├── index.html                       # SPA completa unificada (Friday Workstore Ready)
├── SuperScanner-Enterprise-v8.ps1   # Motor de telemetria forense em 9 domínios + BSODs
├── Audit-Eletromidia.ps1           # Script PowerShell de auditoria no endpoint
├── PosConfig-Eletromidia-Office.ps1 # Template de auto-reparo e pós-configuração
└── README.md                       # Documentação técnica e arquitetura
```

---

## 💻 Como Executar

### Opção 1: Execução Direta no Navegador
Como o `index.html` foi projetado de forma autocontida para a **Friday Workstore**, basta abrir o arquivo no seu navegador:

```powershell
Start-Process .\index.html
```

### Opção 2: Auditoria Forense Completa via SuperScanner v8
No endpoint Windows que deseja auditar:

```powershell
# Executar a coleta forense completa dos 9 domínios
.\SuperScanner-Enterprise-v8.ps1

# Copie a saída e cole na aba "SuperScanner Pro v8" do EletroTech AI
```

---

## 👥 Autoria & Créditos
- **Autor / Arquiteto:** Robson Junior Farias
- **Projeto:** EletroTech AI — Eletromidia S.A.
- **Ecossistema:** Friday Workstore / Concurso de IA 2026
