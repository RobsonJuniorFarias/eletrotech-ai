# ⚡ EletroTech AI — Eletromidia Friday Workstore

> **Plataforma Corporativa de Diagnóstico Inteligente, Auto-Reparo, Copiloto de Inventário e Higienização LGPD**  
> *Projeto desenvolvido para a Friday Workstore da Eletromidia — Concurso de IA 2026*

[![Friday Workstore](https://img.shields.io/badge/Friday-Workstore_Connected-00FF66?style=for-the-badge&logo=electron&logoColor=black)](https://github.com/RobsonJuniorFarias/eletrotech-ai)
[![Security Architecture](https://img.shields.io/badge/Architecture-Zero--Trust_Local-0066FF?style=for-the-badge&logo=shield)](https://github.com/RobsonJuniorFarias/eletrotech-ai)
[![Compliance](https://img.shields.io/badge/Compliance-LGPD_Lei_13.709%2F18-emerald?style=for-the-badge)](https://github.com/RobsonJuniorFarias/eletrotech-ai)

---

## 🏛️ Visão Geral e Arquitetura

O **EletroTech AI** é uma Single-Page Application (SPA) unificada, resiliente e de nível corporativo projetada para operar no ecossistema **Friday Workstore** da **Eletromidia**. A aplicação combina inteligência heurística client-side, automação via PowerShell e conformidade estrita com a **LGPD (Lei Geral de Proteção de Dados)** e políticas de Segurança da Informação.

### 🛡️ Princípios de Design & Segurança (Zero-Trust Local)
1. **Processamento 100% Client-Side:** Todo parsing de logs, higienização por RegEx e inferência semântica ocorrem no navegador do cliente, sem tráfego de dados confidenciais para servidores externos.
2. **Design System Friday & Eletromidia:** Interface moderna baseada em Tailwind CSS com tema escuro (`#0B0F19`), detalhes no azul corporativo da Eletromidia e acentos no verde característico do Friday (`#00FF66`).
3. **Resiliência e Determinismo:** Parser assíncrono (`async/await`) que mimetiza um modelo de IA/LLN, gerando artefatos reproduzíveis e determinísticos.

---

## 🚀 Módulos da Aplicação

### 1. 🛠️ Painel de Diagnóstico e Auto-Reparo (Log Parser)
Analisa logs brutos de auditoria gerados pelo script `Audit-Eletromidia.ps1` e valida as regras críticas da Eletromidia:
- **Regra de Hostname (`ENV:COMPUTERNAME`):** Validação estrita do prefixo corporativo `ELT-` (`/^ELT-/i`). Identifica desvios como `DESKTOP-*`, `LAPTOP-*` ou `EM-*`.
- **Regra de Administradores Locais (`LocalGroupMembers`):** Mapeia todas as contas com privilégios administrativos e exige estritamente o prefixo `admin*` (`/^admin/i`). Contas como `robson.junior` ou `suporte.ti` com privilégio de admin são sinalizadas como **"Risco de Privilégio Elevado"**.
- **Detecção do Ecossistema Slack:** Cobre instalações no AppData do usuário, pacotes Appx provisionados no Windows (UWP) e caminhos nativos no Program Files (32 e 64 bits), prevenindo falsos positivos.
- **Gerador de Pipeline de Pós-Configuração (`PosConfig-Eletromidia-Office.ps1`):** Compila sob medida o script corretivo com:
  - Renomeação automática do endpoint para conformidade com `ELT-`.
  - Revogação de contas não autorizadas no grupo de Administradores.
  - **Exterminador do Cache do Slack:** Purga pastas conflitantes em `$env:APPDATA\Slack` e em todos os perfis `C:\Users\*\AppData\Roaming\Slack`, resolvendo o problema crônico em que o Slack corporativo não abre após a instalação.
  - **Remoção de Legados:** Deleta atalhos obsoletos de WebApps do Gmail e Google Agenda do Desktop e desativa customizações invasivas da barra de tarefas do Windows.

### 2. 💬 Copiloto de Inventário (NLP Storage & Query)
- **Base de Dados Embutida:** Dataset realista de 24+ endpoints do parque de máquinas da Eletromidia (fabricantes Dell, Lenovo e Arklok, domínios, departamentos e status do EDR CrowdStrike/Defender).
- **Consultas em Linguagem Natural:** O motor de PLN identifica intenções do usuário (perguntas sobre contagem, filtros por fabricante, máquinas fora do domínio, status de agente de segurança).
- **Visualizações Rápidas:** Métricas de adesão, gráficos em barras estilizados em CSS puro e tabela dinâmica filtrável.

### 3. 🔐 Higienizador LGPD (Log Sanitizer)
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
├── Audit-Eletromidia.ps1           # Script PowerShell de auditoria no endpoint
├── PosConfig-Eletromidia-Office.ps1 # Template de auto-reparo e pós-configuração
└── README.md                       # Documentação técnica e arquitetura
```

---

## 💻 Como Executar

### Opção 1: Execução Direta no Navegador
Como o `index.html` foi projetado de forma autocontida para a **Friday Workstore**, basta dar um duplo clique no arquivo `index.html` ou executá-lo com qualquer servidor estático local:

```bash
# Via PowerShell / Navegador Padrão
Start-Process .\index.html

# Ou via npx serve
npx serve .
```

### Opção 2: Auditoria Local via PowerShell
Para extrair os dados reais de um endpoint Windows e testar no EletroTech AI:

```powershell
# Execute a auditoria no endpoint
.\Audit-Eletromidia.ps1

# Copie a saída gerada e cole no módulo "Diagnóstico & Auto-Reparo" do EletroTech AI
```

---

## 👥 Autoria & Créditos
- **Autor / Arquiteto:** Robson Junior Farias
- **Projeto:** EletroTech AI — Eletromidia S.A.
- **Ecossistema:** Friday Workstore / Concurso de IA 2026
