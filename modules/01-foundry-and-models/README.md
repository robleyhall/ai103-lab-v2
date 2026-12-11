# Module 01: Microsoft Foundry & Models

Deploys:
- Dedicated resource group (`rg-certlab-01-foundry-<suffix>`)
- Microsoft Foundry resource (`kind = "AIServices"`, `sku_name = "S0"`, `project_management_enabled = true`)
- Default Foundry Project (`ai103-default-project`) with system-assigned managed identity
- Entra ID RBAC (`Azure AI User` and `Cognitive Services OpenAI User`) for the deploying user
- Primary serverless model deployment (`gpt-4o`, `GlobalStandard`, 10K TPM)
- Optional `model-router` deployment (`enable_model_router = true`)

## Prerequisites

Module `00-foundation` must be deployed first.

## Deploy

```bash
../../scripts/deploy-module.sh 01-foundry-and-models
```

## Companion Scripts

- `scripts/python/01_responses_vs_chat.py` — Compares stateful Responses API (`previous_response_id`) with stateless Chat Completions using Entra ID auth
- `scripts/python/01_foundry_sdk_and_router.py` — Uses `AIProjectClient`, lists project deployments, and optionally queries `model-router`
