# Architecture — AI-103 Hands-On Lab (`ai103-lab-v2`)

This document describes the Azure resource topology, identity & RBAC architecture, Terraform state layout, and data flows across all 8 lab modules.

---

## High-Level Architecture

```mermaid
flowchart TB
    User["Learner / Python SDK / Foundry Portal (ai.azure.com)"]
    Entra["Microsoft Entra ID (DefaultAzureCredential + RBAC)"]

    User --> Entra

    subgraph M00["Module 00: Foundation (rg-ai103-00-foundation)"]
        LAW["Log Analytics Workspace"]
        APPI["Application Insights (OTel)"]
        KV["Key Vault (RBAC)"]
        BUD["Optional Budget Alert"]
    end

    subgraph M01["Module 01: Microsoft Foundry (rg-ai103-01-foundry)"]
        FOUNDRY["Microsoft Foundry Resource (AIServices, S0)"]
        PROJ1["Default Project (ai103-default-project)"]
        GPT["gpt-4o (GlobalStandard)"]
        ROUTER["Optional: model-router"]
        FOUNDRY --> PROJ1
        FOUNDRY --> GPT
        FOUNDRY --> ROUTER
    end

    subgraph M02["Module 02: Retrieval & Grounding (rg-ai103-02-rag)"]
        BLOB2["Blob Storage (rag-documents)"]
        SRCH["Azure AI Search (Basic + Free Semantic)"]
        EMB["text-embedding-3-small (on Foundry)"]
        BLOB2 --> SRCH
        EMB --> SRCH
    end

    subgraph M03["Module 03: Agents & Tools (rg-ai103-03-agents)"]
        PROJ3["Agents Project (ai103-agents-project)"]
        ACR["Optional: ACR Basic (Hosted Agents)"]
        FOUNDRY --> PROJ3
    end

    subgraph M04["Module 04: Guardrails & Observability"]
        RAI["Custom RAI Policy + Blocklist"]
        GUARDED["gpt-4o-guarded"]
        DIAG["Diagnostic Settings -> Log Analytics"]
        RAI --> GUARDED
        FOUNDRY --> DIAG
        DIAG --> LAW
    end

    subgraph M05["Module 05: Language, Speech & Translation (rg-ai103-05-textspeech)"]
        LANG["Azure AI Language (TextAnalytics, S)"]
        SPEECH["Azure AI Speech (S0)"]
        TRANS["Azure AI Translator (S1)"]
    end

    subgraph M06["Module 06: Multimodal Vision & Media (rg-ai103-06-vision)"]
        VISION["Azure AI Vision (ComputerVision, S1)"]
        BLOB6["Media Storage (vision-media)"]
        IMGGEN["dall-e-3 (Standard, default on)"]
    end

    subgraph M07["Module 07: Content Understanding (rg-ai103-07-extraction)"]
        BLOB7["Extraction Storage (raw + output)"]
        CU["Dedicated Content Understanding (AIServices, S0)"]
        BLOB7 --> CU
    end

    Entra --> FOUNDRY
    Entra --> SRCH
    Entra --> SPEECH
    Entra --> TRANS
    PROJ3 --> SRCH
    APPI --> LAW
```

Per-module diagrams are also stored as standalone `.mmd` files in `assets/section-maps/`.

---

## Core Design Principles (AI-103 Best Practices)

### 1. Keyless Authentication First (Microsoft Entra ID)
- Every Python lab script authenticates via `DefaultAzureCredential` (`az login` locally, Managed Identity in Azure).
- Storage containers disable public anonymous access (`allow_nested_items_to_be_public = false`) and use `storage_use_azuread = true` in the Terraform provider.
- Key Vault uses Azure RBAC (`rbac_authorization_enabled = true`) instead of legacy access policies.
- Module 01 includes `disable_local_auth` (`local_auth_enabled = false`) so learners can verify strict keyless-only enforcement in Exercise 01.

### 2. Unified Microsoft Foundry Architecture
- Module 01 provisions a single `azurerm_cognitive_account` (`kind = "AIServices"`, `project_management_enabled = true`) representing the modern Microsoft Foundry resource (successor to legacy Hub-based AI Studio).
- Multiple **Projects** (`ai103-default-project` in Module 01, `ai103-agents-project` in Module 03) act as logical workspaces under the Foundry resource, separating apps/agents while sharing base deployments and governance.
- Endpoints follow the two AI-103 conventions taught by John Savill:
  - **OpenAI v1 API**: `https://<subdomain>.services.ai.azure.com/openai/v1` (Token scope: `https://ai.azure.com/.default`)
  - **Foundry Project API**: `https://<subdomain>.services.ai.azure.com/api/projects/<project>` (Used by `AIProjectClient`)

### 3. RBAC Assignment Matrix

| Principal | Target Resource | Role Assigned | Module |
|---|---|---|---|
| Current Learner (`client_config.object_id`) | Key Vault | `Key Vault Secrets Officer` | `00` |
| Current Learner | Foundry Account | `Cognitive Services OpenAI User` + `Cognitive Services User` | `01` |
| Current Learner | RAG Blob Storage | `Storage Blob Data Contributor` | `02` |
| Current Learner | Azure AI Search | `Search Index Data Contributor` + `Search Service Contributor` | `02` |
| Azure AI Search Managed Identity | RAG Blob Storage | `Storage Blob Data Reader` | `02` |
| Foundry Managed Identity | Azure AI Search | `Search Index Data Reader` | `02` |
| Current Learner | Speech & Translator | `Cognitive Services User` | `05` |
| Current Learner | Vision & Extraction Storage | `Storage Blob Data Contributor` | `06`, `07` |

---

## Inter-Module Terraform State Design

To keep the lab lightweight and zero-cost to bootstrap (no remote backend storage account required), each module stores local state (`modules/<module>/terraform.tfstate`, ignored by `.gitignore`) and reads upstream outputs via `data "terraform_remote_state"`:

```text
00-foundation  <-- read by all downstream modules (suffix, location, LAW, App Insights)
      ▲
01-foundry-and-models  <-- read by 02, 03, 04, 06, 07 (Foundry account ID, endpoint, subdomain)
      ▲
   02..07  (independent leaf modules — can be deployed or destroyed individually)
```

Because `02` through `07` are independent leaves, you can pause/destroy Module 02 (`./scripts/pause-resources.sh`) to eliminate hourly AI Search billing without affecting Modules 00, 01, or 03–07.

---

## Naming & Tagging Convention

- **Resource Groups**: `rg-ai103-<module>-<name>` (e.g., `rg-ai103-01-foundry`)
- **Globally Unique Names**: Incorporate a 6-character random suffix generated once in Module 00 (`random_string.lab_suffix`) — e.g., `ai103fnd<suffix>`, `srch-ai103-<suffix>`, `stai103rag<suffix>`.
- **Mandatory Tags**: `Project = "ai103-lab-v2"`, `Exam = "AI-103"`, `ManagedBy = "Terraform"`, `Module = "<nn-name>"`, `Environment = "lab"`.
