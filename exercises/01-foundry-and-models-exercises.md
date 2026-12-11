# Exercises — Module 01: Microsoft Foundry, Models, APIs & SDKs

> **Exam Domain**: Plan and manage an Azure AI solution (25–30%) & Implement generative AI and agentic solutions (30–35%)  
> **Video Reference**: `06:55` – `53:23` ([John Savill AI-103 Study Cram](https://www.youtube.com/watch?v=WK2BvjOYTCQ))

---

## 🟢 Guided Exercise: Stateful Responses API vs. Stateless Chat Completions

**Objective**: Deploy Module 01, verify keyless Microsoft Entra ID authentication, and observe how `previous_response_id` eliminates manual message-history resending.

1. Deploy the foundation and Foundry modules:
   ```bash
   ./scripts/deploy-module.sh 00-foundation
   ./scripts/deploy-module.sh 01-foundry-and-models
   ./scripts/validate/validate-01.sh
   ```
2. Run the API comparison script:
   ```bash
   python3 scripts/python/01_responses_vs_chat.py
   ```
3. Run the Foundry SDK script:
   ```bash
   python3 scripts/python/01_foundry_sdk_and_router.py
   ```
4. **Verify**: Confirm that both scripts authenticate via `DefaultAzureCredential` (zero API keys in code or environment) and return `r1.id` chained into turn 2 of the Responses API.

---

## 🟡 Exploratory Exercise: Compare Deployment SKUs & Model Router

**Objective**: Explore the Microsoft Foundry portal (`https://ai.azure.com`) and test dynamic model routing.

1. Open the Foundry portal and navigate to your `ai103-default-project`.
2. Inspect **Discover → Models** and filter by **Model Leaderboard** (quality vs. cost vs. latency) and **Serverless API vs. Managed Compute**.
3. Open **Build → Playgrounds** and test the same prompt against `gpt-4o` while toggling temperature (`0.0` vs. `1.0`) and system instructions.
4. Enable Model Router in `modules/01-foundry-and-models/terraform.tfvars`:
   ```hcl
   enable_model_router = true
   ```
   Re-apply Module 01, then re-run `python3 scripts/python/01_foundry_sdk_and_router.py`. Observe which underlying model `routed.model` reports for the simple math prompt vs. the architectural comparison prompt.

---

## 🔴 Challenge Exercise: Enforce Keyless-Only Authentication & Regional Data Residency

**Scenario**: Contoso's European compliance team requires:
1. All static API keys disabled on the Microsoft Foundry resource (`local_auth_enabled = false`).
2. A second model deployment restricted strictly to EU data processing boundaries without pinning to a single datacenter.

**Task**: Modify `modules/01-foundry-and-models` (or test via `terraform.tfvars` and a new deployment block) to satisfy both requirements, validate with `terraform plan`, and explain what happens to any legacy app still sending an `api-key` header.

<details>
<summary>Show Solution</summary>

1. In `modules/01-foundry-and-models/terraform.tfvars`, set:
   ```hcl
   local_auth_enabled = false
   ```
   This disables key authentication on `azurerm_cognitive_account.foundry`. Any client sending an `api-key` header immediately receives `403 Forbidden / AuthenticationTypeDisabled`, while Entra ID (`DefaultAzureCredential` + `Foundry User` / `Cognitive Services OpenAI User` RBAC) continues working.
2. For EU data residency with multi-region resiliency, deploy the model with `sku { name = "DataZoneStandard" }` inside an EU Foundry resource (such as `swedencentral` or `westeurope`). `DataZoneStandard` guarantees data processing remains within the EU data zone while providing higher quota and load balancing than single-region `Standard`.

</details>

---

## Scenario Exam Questions

1. **A team has steady baseline traffic of 800 RPM with predictable latency SLAs, plus occasional 2x spikes at month-end. What deployment pattern minimizes cost while protecting latency?**
   <details>
   <summary>Answer</summary>
   Use **Provisioned Throughput Units (PTUs)** sized for the baseline 800 RPM, paired with **Spillover** configured to a pay-as-you-go Standard deployment (`spillover_deployment_name`) to absorb the month-end bursts without returning `429 Too Many Requests`.
   </details>

2. **When should you choose `AIProjectClient` (Foundry SDK) over the plain `OpenAI` SDK?**
   <details>
   <summary>Answer</summary>
   Choose `AIProjectClient` when your application needs Foundry project-scoped capabilities beyond raw model inference—such as Foundry Agent Service, connected tools/knowledge bases, project-level evaluations, or retrieving a pre-configured OpenAI client via `project_client.get_openai_client()`. Use the plain OpenAI SDK when you want portable model inference against `/openai/v1`.
   </details>
