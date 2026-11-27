# ⚡ EletroOptimizer AI — Friday Workstore (Eletromidia)

> **Plataforma Gráfica de Otimização, Configuração e Auto-Reparo de Endpoints**  
> *Aplicação desenvolvida para o ecossistema Friday Workstore da Eletromidia S.A.*

[![Friday Workstore](https://img.shields.io/badge/Friday-Workstore_App-00FF66?style=for-the-badge&logo=electron&logoColor=black)](https://github.com/RobsonJuniorFarias/eletrotech-ai)
[![Security Architecture](https://img.shields.io/badge/Architecture-Zero--Trust_Local-0284c7?style=for-the-badge&logo=shield)](https://github.com/RobsonJuniorFarias/eletrotech-ai)
[![PowerShell 5.1+](https://img.shields.io/badge/Automation-PowerShell_5.1%2B-blue?style=for-the-badge&logo=powershell)](https://github.com/RobsonJuniorFarias/eletrotech-ai)
[![Status](https://img.shields.io/badge/Status-Production_Ready-emerald?style=for-the-badge)](https://github.com/RobsonJuniorFarias/eletrotech-ai)

---

## 📖 1. A Grande História de Negócio (O "Storytelling" Vencedor)

> *"Na Eletromidia, cada novo computador entregue a um colaborador ou cada máquina que começa a travar com o tempo exige horas de intervenção manual da TI. Existem dezenas de detalhes invisíveis: atalhos antigos que poluem a tela, falhas crônicas de cache corporativo do Slack que impedem a comunicação interna, máquinas fora da nomenclatura oficial (`ELT-*`) que bagunçam o inventário, e contas de suporte sem padrão que violam regras de segurança.*
>
> *Para acabar com esse gargalo e dar autonomia total à ponta, criamos o **EletroOptimizer AI**: uma aplicação gráfica moderna no Friday Workstore que transforma horas de manutenção técnica em um clique automático. O colaborador ou técnico escolhe a rotina em uma tela linda, e a IA orquestra os scripts de pós-configuração, expurga arquivos corrompidos, padroniza as permissões e entrega um endpoint 100% pronto para o trabalho corporativo."*

---

## 🏆 2. O Que a Ferramenta "Livra" e Automatiza (Benefícios Mensuráveis)

* 🟢 **Livra o colaborador do "Bug Crônico do Slack":** Executa a rotina profunda em `$env:APPDATA\Slack` e em todos os perfis locais em `C:\Users\*\AppData\Roaming\Slack`, acabando com o erro em que o Slack recusa-se a abrir após a instalação ou atualizações de cache.
* 🟢 **Livra a Área de Trabalho de Legados:** Remove atalhos antigos de WebApp (Gmail, Agenda, Calendário) e padronizações obsoletas da barra de tarefas, mantendo o Windows limpo, leve e sem poluição visual.
* 🟢 **Livra o Inventário de Inconsistências:** Audita instantaneamente o hostname e exige a regra estrita do prefixo `ELT-*` (ex.: `ELT-MZ-123`), evitando máquinas perdidas ou despadronizadas no parque de TI da Eletromidia.
* 🟢 **Livra a TI de Riscos de Segurança (Privilégios Elevados):** Audita o grupo de administradores locais para garantir que somente contas padronizadas iniciadas com `admin.` (ex.: `admin.junior`) possuam credenciais de administrador no endpoint.
* 🟢 **Totalmente Automático:** O usuário não precisa abrir terminal ou entender de código. Uma interface gráfica elegante com botões interativos gera e executa o comando empacotado pronto para ação imediata.

---

## 🧩 3. As 5 Rotinas Integradas no EletroOptimizer AI

| # | Rotina | Ação Executada no Endpoint | O Que Livra |
| :--- | :--- | :--- | :--- |
| **1** | **Auto-Reparo de Cache do Slack** | Varredura recursiva em perfis de `C:\Users` e `$env:APPDATA\Slack` purgando `Cache`, `Code Cache`, `GPUCache`, `IndexedDB` e `Service Worker`. | Elimina travamentos de abertura do Slack corporativo. |
| **2** | **Higienização de Desktop & Legados** | Expurga atalhos `.lnk` legados (`*Gmail*`, `*Agenda*`, `*Webapp*`) no Desktop do usuário e no `C:\Users\Public\Desktop`. | Despolui a área de trabalho corporativa. |
| **3** | **Validação de Nomenclatura (`ELT-*`)** | Checagem por Regex (`/^ELT-/i`), cálculo de desvio de inventário e geração imediata do comando `Rename-Computer`. | Impede máquinas fora do inventário corporativo. |
| **4** | **Auditoria de Privilégios Administrativos** | Varredura de contas no grupo local `Administradores`, validando a regra estrita do prefixo `admin.*`. | Mitiga ataques de privilégio elevado e contas clandestinas. |
| **5** | **Otimização de Disco & Rede** | Limpeza não destrutiva de `$env:TEMP\*` e execução de `Clear-DnsClientCache`. | Libera espaço em disco e resolve falhas de resolução de nomes. |

---

## 💻 4. Interface Gráfica e Recursos do Aplicativo (`index.html`)

A aplicação foi desenvolvida em formato **Single-Page Application (SPA)** autossuficiente contida em um único arquivo estruturado:
1. **Identidade Visual Friday & Eletromidia:** Tema escuro ultra-moderno (`#0B0F19`), detalhes no verde neon do Friday (`#00FF66`) e azul corporativo (`#0284c7`).
2. **Terminal Interativo Integrado:** Exibe em tempo real o código PowerShell correspondente a cada rotina selecionada ou ao script mestre unificado.
3. **Simulador Interativo de Hostname:** Permite ao técnico ou usuário digitar o nome da máquina e receber diagnóstico instantâneo (Verde para `ELT-*`, Vermelho para desvios com botão de 1 clique para gerar o novo nome sugerido).
4. **Exportação e Execução:** Botões para **Copiar Script**, **Baixar `.ps1`** e **Simular Execução** diretamente na tela com logs animados.
5. **Arquitetura Zero-Trust Local:** Nenhuma telemetria ou dado confidencial é enviado para servidores externos; todo o processamento ocorre no navegador do cliente.

---

## 🚀 5. Como Utilizar

### Modo 1: Execução da Interface Gráfica (Recomendado)
1. Dê um duplo clique no arquivo `index.html` para abrir diretamente no seu navegador padrão (Chrome, Edge).
2. Clique no botão de destaque:
   **`⚡ OTIMIZAR MÁQUINA COMPLETA (Pós-Configuração Unificada)`**
3. Clique em **"Copiar PowerShell Automatizado"** ou **"Baixar Script .ps1"**.
4. No Windows, abra o PowerShell como Administrador e execute o script gerado.

### Modo 2: Execução Direta via Terminal (PowerShell)
Você pode executar diretamente o script unificado empacotado no repositório:
```powershell
# Abra o PowerShell como Administrador
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process -Force
.\EletroOptimizer-PosConfig.ps1
```

---

## 📂 6. Estrutura do Repositório

```plaintext
eletrotech-ai/
├── index.html                   # SPA completa do EletroOptimizer AI (Friday Workstore Ready)
├── EletroOptimizer-PosConfig.ps1 # Script Master unificado com as 5 rotinas em PowerShell
└── README.md                    # Documentação técnica e storytelling executivo
```

---

## 🔒 7. Conformidade e Segurança da Informação
- **Privacidade & LGPD:** Zero dependência de telemetria externa. Conformidade integral com a LGPD (Lei 13.709/18).
- **Controle de Acesso:** Exigência de privilégio administrativo consciente (`#Requires -RunAsAdministrator`).
- **Resiliência:** Tratamento de erros com `-ErrorAction SilentlyContinue` e tolerância a arquivos bloqueados em uso pelo sistema operacional.

---

**Eletromidia S.A. • Friday Workstore Ecosystem • 2026**
