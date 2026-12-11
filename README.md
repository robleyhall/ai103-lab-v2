# AI-103 Hands-On Certification Lab (`ai103-lab-v2`)

> **Certification**: Microsoft Certified: Azure AI Apps and Agents Developer Associate (**AI-103**)  
> **Primary Source**: [John Savill's AI-103 Study Cram](https://www.youtube.com/watch?v=WK2BvjOYTCQ) (45 chapters, 1h 57m) + [Official AI-103 Study Guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/ai-103)  
> **IaC Engine**: Terraform (`hashicorp/azurerm` v5.x + `azure/azapi` v2.x) | **Region**: `eastus` | **Cost Profile**: Moderate (~$2–$6 for a 1–2 day study run on Visual Studio / MSDN credits)

---

## What This Lab Builds

A modular, keyless (Microsoft Entra ID RBAC-first), hands-on Azure environment aligned to all **5 official AI-103 exam domains**:

| Module | Directory | AI-103 Focus | Deployable? | Idle Cost |
|---|---|---|---|---|
| **00** | `modules/00-foundation` | Resource Group, Log Analytics, App Insights, RBAC Key Vault, optional Budget Alert | Full | ~$0.002/hr |
| **01** | `modules/01-foundry-and-models` | Microsoft Foundry (`AIServices`, `project_management_enabled = true`), Default Project, RBAC, `gpt-4o`, optional `model-router` | Full | $0/hr (pay-per-token) |
| **02** | `modules/02-retrieval-and-grounding` | Blob Storage + sample Contoso policy docs, Azure AI Search (`basic` + `free` semantic ranker), `text-embedding-3-small` | Full | ~$0.10/hr (pauseable) |
| **03** | `modules/03-agents-and-tools` | Dedicated Agents Foundry Project, optional ACR (`Basic`) for Hosted Agents, Responses tool loop & Agent Framework patterns | Hybrid (Portal + Code) | $0/hr ($5/mo if ACR on) |
| **04** | `modules/04-guardrails-evals-observability` | Custom RAI Policy (`ai103-strict-guardrail`), Custom Blocklist (`ai103-lab-blocklist`), `gpt-4o-guarded`, Diagnostic Settings, LLM-as-a-Judge | Full + Studio UI | ~$0.001/hr |
| **05** | `modules/05-language-speech-translation` | Dedicated Azure AI Language (`TextAnalytics` S), Azure AI Speech (`S0`), Azure AI Translator (`S1`) | Full | $0/hr (pay-per-use) |
| **06** | `modules/06-multimodal-vision-media` | Dedicated Azure AI Vision (`ComputerVision` S1), Private Media Storage, Multimodal Vision (`gpt-4o`), `dall-e-3` image generation | Full (Video/Sora conceptual) | $0/hr (~$0.04/img) |
| **07** | `modules/07-content-understanding` | Dedicated Content Understanding `AIServices` (`S0`), Extraction Storage (`raw-documents` + `extracted-output`) with sample invoice | Full + Studio UI | $0/hr |

---

## Quick Start

### 1. Check Prerequisites
```bash
./prerequisites/check-prerequisites.sh
python3 -m venv .venv && source .venv/bin/activate
pip install -r prerequisites/requirements.txt
az login
```

### 2. Deploy Module by Module (Recommended)
```bash
./scripts/deploy-module.sh 00-foundation
./scripts/deploy-module.sh 01-foundry-and-models
./scripts/validate/validate-01.sh
python3 scripts/python/01_responses_vs_chat.py
```

Or deploy all 8 modules sequentially:
```bash
./scripts/deploy-all.sh
```

### 3. Follow the Complete Study Guide & Exercises
- **Start here**: [`LAB-GUIDE.md`](./LAB-GUIDE.md) — standalone study guide mapping all 45 Savill cram chapters + 5 exam domains + 15 practice questions.
- **Hands-on workbooks**: [`exercises/`](./exercises/) — Guided 🟢, Exploratory 🟡, and Challenge 🔴 labs for Modules 01–07.
- **Architecture**: [`ARCHITECTURE.md`](./ARCHITECTURE.md) — system diagrams, RBAC design, and state wiring.

### 4. Control Costs & Clean Up
```bash
./scripts/estimate-cost.sh      # Inspect deployed hourly/monthly estimate
./scripts/pause-resources.sh    # Tear down only Module 02 (Azure AI Search Basic) between sessions
./scripts/resume-resources.sh   # Re-create Module 02 when resuming RAG study
./scripts/destroy-all.sh        # Full reverse-order teardown (see CLEANUP.md for soft-delete purge)
```

---

## Project Layout

```text
ai103-lab-v2/
├── README.md
├── LAB-GUIDE.md                 # Complete standalone study guide + 15 practice questions
├── ARCHITECTURE.md              # Architecture overview, Mermaid diagrams & RBAC matrix
├── COST-ESTIMATE.md             # East US SKU pricing & Visual Studio credit strategy
├── CLEANUP.md                   # Reverse teardown & soft-delete purge checklist
├── prerequisites/               # Tool checker, macOS/Linux installer, Python requirements.txt
├── assets/
│   ├── architecture-overview.mmd
│   ├── section-maps/            # Per-module Mermaid diagrams (00..07)
│   └── sample-data/             # Contoso AI policy (RAG) & sample invoice (Content Understanding)
├── modules/                     # 8 modular Terraform stacks (local state, keyless Entra ID)
├── scripts/
│   ├── deploy-*.sh / destroy-*.sh / pause-resources.sh / resume-resources.sh / estimate-cost.sh
│   ├── validate/                # Post-deploy Azure CLI verification (validate-00..07.sh)
│   └── python/                  # Runnable Entra-authenticated Python SDK labs (01..07)
└── exercises/                   # Per-module Guided / Exploratory / Challenge workbooks
```

---

## Key Official Resources

- [AI-103 Official Study Guide (Microsoft Learn)](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/ai-103)
- [AI-103 Exam Page](https://learn.microsoft.com/en-us/credentials/certifications/exams/ai-103/)
- [AI-103 Practice Assessment](https://aka.ms/AI103-PA)
- [John Savill's AI-103 Study Cram (YouTube)](https://www.youtube.com/watch?v=WK2BvjOYTCQ)
- [John Savill's AI-103 Whiteboard PNG](https://github.com/johnthebrit/CertificationMaterials/raw/main/whiteboards/AI-103-Whiteboard.png)
- [John Savill's Python Demo Scripts (`RandomStuff/AI`)](https://github.com/johnthebrit/RandomStuff/tree/master/AI)
