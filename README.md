# ⚡ EletroOptimizer AI — Friday Workstore (Eletromidia)

> **Plataforma Gráfica de Setup, Implantação de Infraestrutura e Auto-Reparo de Endpoints**  
> *Aplicação desenvolvida para o ecossistema Friday Workstore da Eletromidia S.A.*

[![Friday Workstore](https://img.shields.io/badge/Friday-Workstore_App-00FF66?style=for-the-badge&logo=electron&logoColor=black)](https://github.com/RobsonJuniorFarias/eletrotech-ai)
[![Security Architecture](https://img.shields.io/badge/Architecture-Zero--Trust_Local-0284c7?style=for-the-badge&logo=shield)](https://github.com/RobsonJuniorFarias/eletrotech-ai)
[![PowerShell 5.1+](https://img.shields.io/badge/Automation-PowerShell_5.1%2B-blue?style=for-the-badge&logo=powershell)](https://github.com/RobsonJuniorFarias/eletrotech-ai)
[![Status](https://img.shields.io/badge/Status-Production_Ready-emerald?style=for-the-badge)](https://github.com/RobsonJuniorFarias/eletrotech-ai)

---

## 📖 1. Visão Geral da Solução

O **EletroOptimizer AI** transforma o processo complexo e demorado de preparação de máquinas corporativas (que envolvia múltiplos scripts manuais, pendrives Ventoy e configurações manuais de pós-login) em uma **Central Gráfica Interativa e Inteligente**.

A aplicação entrega:
1. **Console Gráfico em Tempo Real:** Uma interface visual cinematográfica contida em um único arquivo ([`index.html`](file:///c:/Users/robson.junior/Documents/twtodos/eletrotech-ai/index.html)), que simula ou orquestra visualmente cada etapa da implantação com logs coloridos (`[INFO]`, `[OK]`, `[WARN]`), barra de progresso (0% a 100%) e indicadores dinâmicos por fase.
2. **Parâmetros Parametrizáveis:** Escolha de perfil de hardware (Lenovo ThinkBook 21NQ, ThinkPad 21E4 ou Dell Latitude), validação estrita de NetBIOS (`ELT-GLB-*` $\le$ 15 caracteres), domínio e credenciais.
3. **Pipeline Completo Unificado:** Geração imediata do script PowerShell compilado (`EletroSetup-Enterprise-Unified.ps1`) pronto para ser copiado ou baixado com 1 clique.

---

## 🧩 2. As 4 Fases Integradas no Orquestrador

```mermaid
flowchart LR
    A["Fase 1: Hardware & SO"] --> B["Fase 2: Conexão & AD"]
    B --> C["Fase 3: Softwares & Hardening"]
    C --> D["Fase 4: Perfil do Usuário"]
```

### 🔹 Fase 1: Preparação de Hardware & SO
- Importação do Certificado Raiz corporativo **ELT-CA** (`LocalMachine\Root`).
- Calibração de fuso horário oficial de Brasília (`E. South America Standard Time` / UTC-03:00).
- Expurgo automatizado de 9 bloatwares do Windows 11 (Xbox, BingNews, Spotify, Clipchamp, Todos, GetHelp).
- Injeção e atualização de drivers específicos de fabricante:
  - **Lenovo ThinkBook 14 G6 IRL (21NQ):** Pacote silencioso `oet10e7f...` e utilitário `portcoderev2.exe`.
  - **Lenovo ThinkPad E14 Gen 4 (21E4):** Drivers Intel Wi-Fi 6 AX201 (`r1siw16w.exe`) e Bluetooth.
  - **Dell Latitude:** Drivers de rede MediaTek MT7921/MT7922 e SupportAssist.

### 🔹 Fase 2: Conectividade & Domínio Corporativo
- Instalação e validação do cliente **GlobalProtect VPN** (v6.2.8).
- Diagnóstico tripartite de rede e teste do túnel LDAP na **porta 389** com o Domain Controller (`eletromidia-local.com.br`).
- Validação rígida de limites NetBIOS e nomenclatura oficial (`ELT-GLB-*` com no máximo 15 caracteres).
- Join automatizado no Active Directory via `Add-Computer`.

### 🔹 Fase 3: Suíte Corporativa & Segurança da Informação
- **Hardening LSA:** Configuração de chaves de proteção de credenciais (`LsaCfgFlags=0`).
- Sincronização segura de senha da conta local de contingência (`suporte.elt`).
- **Exterminador do Bug do Slack:** Limpeza recursiva de arquivos conflitantes em `AppData\Roaming\Slack` em todos os perfis de `C:\Users`.
- Implantação dos agentes de segurança: **Qualys Cloud Agent**, **Trend Micro Endpoint Basecamp** e **Mesh Agent**.
- Desinstalação completa e bloqueio permanente do OneDrive via registro (`DisableFileSyncNGSC=1`).
- Criação de Ponto de Restauração Homologado do Sistema (`Checkpoint-Computer`).

### 🔹 Fase 4: Experiência do Colaborador (UX) & Inventário
- Detecção dinâmica do colaborador logado na sessão gráfica interativa (`explorer.exe -> NTAccount -> SID`).
- Injeção direta de políticas na colmeia do colaborador (`HKEY_USERS\$userSID`):
  - Barra de tarefas alinhada à esquerda (`TaskbarAl=0`).
  - Ocultação de widgets/clima e visão de tarefas (`TaskbarDa=0`, `ShowTaskViewButton=0`).
  - Ocultação de Chat integrado e exibição da caixa de pesquisa completa (`SearchboxTaskbarMode=2`).
- Download e inicialização do **Agente de Inventário Central** (`http://10.241.1.88/inventario/instalar-agente.ps1`).

---

## 🎮 3. Recursos da Interface Gráfica (`index.html`)

- **Design System Friday & Eletromidia:** Tema dark (`#0B0F19`), acentos no verde neon do Friday (`#00FF66`) e azul corporativo (`#0284c7`).
- **Simulador Interativo de Logs:** Ao clicar em **"Executar Implantação Completa"**, o terminal reproduz os logs exatos em tempo real com tempos de resposta realistas e barra de progresso visual.
- **Execução Modular:** Cada fase possui botão individual para execução isolada (`Executar Fase 1`, `Fase 2`, etc.).
- **Visualizador de Código PowerShell Dinâmico:** Aba que exibe o código `.ps1` montado sob medida com base nos parâmetros preenchidos na tela.
- **Exportação Fácil:** Botões de 1 clique para copiar o script para a Área de Transferência ou baixar o arquivo `.ps1`.

---

## 🚀 4. Como Executar

### Opção A: Pela Interface Gráfica (Recomendado)
1. Dê um duplo clique no arquivo [`index.html`](file:///c:/Users/robson.junior/Documents/twtodos/eletrotech-ai/index.html) no seu navegador (Edge, Chrome).
2. Ajuste o sufixo do hostname (ex: `0123` $\rightarrow$ `ELT-GLB-0123`) e modelo da máquina.
3. Clique em **"Executar Implantação Completa"** para acompanhar a telemetria ao vivo.
4. Para aplicar fisicamente na máquina, clique em **"Copiar PowerShell"** ou **"Baixar Script .ps1"**.

### Opção B: Execução Direta no Terminal (PowerShell)
Execute no PowerShell aberto como Administrador:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process -Force
& "C:\Users\robson.junior\Documents\twtodos\eletrotech-ai\EletroSetup-Enterprise-Unified.ps1"
```

---

## 📂 5. Estrutura do Repositório

```plaintext
eletrotech-ai/
├── index.html                           # Central Gráfica SPA EletroOptimizer AI (Friday Ready)
├── EletroSetup-Enterprise-Unified.ps1   # Script Master Unificado de Setup e Auto-Reparo
├── EletroOptimizer-PosConfig.ps1        # Rotinas de Pós-Configuração Rápida
└── README.md                            # Documentação técnica e arquitetura
```

---

**Eletromidia S.A. • Friday Workstore Ecosystem • 2026**
