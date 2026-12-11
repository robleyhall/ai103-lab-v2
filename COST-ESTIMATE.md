# Cost Estimate — AI-103 Hands-On Lab (`ai103-lab-v2`)

> **Target Region**: East US (`eastus`)  
> **Target Profile**: Moderate Cost on Visual Studio / MSDN Monthly Azure Credits ($50–$150/mo)  
> **Prices**: Indicative East US Pay-As-You-Go USD estimates. Always verify current rates in the [Azure Pricing Calculator](https://azure.microsoft.com/pricing/calculator/).

---

## Summary by Study Schedule

| Scenario | What's Running | Estimated Cost |
|---|---|---|
| **Focused 4-Hour Cram Session** | All 8 modules deployed (`gpt-4o`, `dall-e-3`, Vision S1, Language S, Speech S0, Translator S1, Search Basic), then `./scripts/destroy-all.sh` | **~$1.50 – $4.00** |
| **Weekend Study Sprint (2 Days)** | Modules 00–07 active for ~16 study hours, Module 02 paused overnight | **~$3.50 – $8.00** |
| **1-Week Self-Paced Study (Smart Pause)** | Modules 00, 01, 04–07 left up ($0 idle); Module 02 only up ~8 hrs total | **~$3.00 – $7.00** |
| **Left Running 24/7 for 30 Days (Not Recommended)** | Module 02 AI Search Basic running continuously (~730 hrs) + normal lab usage | **~$80 – $90/month** |

---

## Resource-by-Resource Breakdown

| Module | Resource | SKU / Tier | Idle Cost | Active Study Usage Cost | Cost Behavior |
|---|---|---|---|---|---|
| **00** | Log Analytics Workspace | `PerGB2018` (30d retention) | ~$0.00/hr | ~$0.20 – $1.00 | Pay per GB ingested (~$2.76/GB; first 5 GB/mo often covered in EA/free grants) |
| **00** | Application Insights | Workspace-based | $0.00/hr | Included in LAW | Billed via linked Log Analytics ingestion |
| **00** | Key Vault | `Standard` (RBAC) | $0.00/hr | <$0.05 | ~$0.03 per 10,000 operations |
| **01** | Microsoft Foundry (`AIServices`) | `S0` | **$0.00/hr** | Pay-per-token | No base hourly fee for serverless models |
| **01** | `gpt-4o` | `GlobalStandard` (10K TPM) | **$0.00/hr** | ~$0.50 – $3.00 | ~$2.50 / 1M input tokens, ~$10.00 / 1M output tokens |
| **01** | `model-router` *(optional)* | `GlobalStandard` | **$0.00/hr** | ~$0.25 – $1.00 | Billed at underlying routed model token rates |
| **02** | **Azure AI Search** *(main cost driver)* | **`Basic`** + Free Semantic | **~$0.102/hr (~$2.45/day)** | ~$73.00/mo if left 24/7 | **Billed hourly continuously — pause when idle!** *(Can switch to `free` SKU for $0 if no other Free Search exists in subscription)* |
| **02** | Blob Storage (`Standard_LRS`) | LRS | ~$0.00/hr | <$0.05 | ~$0.018/GB/month (sample data is <10 KB) |
| **02** | `text-embedding-3-small` | `GlobalStandard` | **$0.00/hr** | <$0.01 | ~$0.02 / 1M tokens |
| **03** | Agents Foundry Project | Project on Foundry `S0` | **$0.00/hr** | Token usage only | No per-project base fee |
| **03** | ACR *(optional, disabled by default)* | `Basic` | ~$0.167/day | ~$5.00/mo if enabled | Only enable when testing containerized Hosted Agents |
| **04** | RAI Policy, Blocklist, `gpt-4o-guarded`, Diagnostics | Foundry + LAW | **$0.00/hr** | <$1.00 | Diagnostics billed via LAW ingestion + token usage |
| **05** | Azure AI Language (`TextAnalytics`) | `S` | **$0.00/hr** | <$0.25 | ~$1–$2 per 1,000 text records |
| **05** | Azure AI Speech | `S0` | **$0.00/hr** | <$0.25 | Neural TTS ~$16/1M chars; STT ~$1/audio hr |
| **05** | Azure AI Translator | `S1` | **$0.00/hr** | <$0.15 | ~$10/1M chars (lab scripts send <500 chars) |
| **06** | Azure AI Vision (`ComputerVision`) | `S1` | **$0.00/hr** | <$0.25 | ~$1 per 1,000 Image Analysis transactions |
| **06** | Media Storage + `dall-e-3` (default on) | LRS + `Standard` | **$0.00/hr** | ~$0.04 – $0.08 / image | Only charged when you invoke image generation |
| **07** | Dedicated Content Understanding (`AIServices`) + Storage | `S0` + LRS | **$0.00/hr** | <$0.50 | Pay per page / minute analyzed ($0 idle) |

---

## High-Cost Features Intentionally Excluded (Covered Conceptually)

To protect your Visual Studio / MSDN monthly credits, the following exam topics are **NOT** provisioned by default (each is thoroughly covered in `LAB-GUIDE.md` and `exercises/`):

- **Provisioned Throughput Units (PTUs)**: Hundreds to thousands of dollars/month minimum reservation.
- **Managed Compute / Dedicated GPU Endpoints** (e.g., `Standard_NC24ads_A100_v4`): ~$3.67+/hr even when idle.
- **Fine-Tuning Hosting**: Hourly hosting fee per deployed custom fine-tuned model (~$1.70+/hr).
- **Sora 2 Video Generation**: Per-second video rendering cost + preview region limits.

---

## Cost-Control Commands

1. **Check live cost of deployed modules**:
   ```bash
   ./scripts/estimate-cost.sh
   ```
2. **Pause hourly costs overnight (destroys only Module 02 Search Basic)**:
   ```bash
   ./scripts/pause-resources.sh
   ```
3. **Resume Module 02 before your next study session**:
   ```bash
   ./scripts/resume-resources.sh
   ```
4. **Enable an Azure Budget Alert** in `modules/00-foundation/terraform.tfvars`:
   ```hcl
   enable_budget_alert = true
   budget_amount_usd   = 25
   budget_alert_email  = "you@example.com"
   ```
5. **Full teardown when finished**:
   ```bash
   ./scripts/destroy-all.sh
   ```
