# Contoso Cloud AI Governance Policy (Lab Sample Document)

Document ID: POL-AI-2026-04
Effective Date: 2026-04-16
Owner: Cloud Architecture & Responsible AI Review Board

## 1. Authentication & Identity
- All production applications calling Microsoft Foundry endpoints must authenticate using Microsoft Entra ID managed identities or workload identities.
- API keys are permitted only for short-lived sandbox testing and must be stored in Azure Key Vault when used.
- Foundry projects must assign least-privilege RBAC roles (`Foundry User` for inference consumers, `Foundry Project Manager` for project operators, `Foundry Account Owner` for platform admins).

## 2. Data Residency & Model Deployment
- Workloads subject to US data residency must deploy models using `DataZoneStandard` (US Data Zone) or regional `Standard` deployments rather than `GlobalStandard`.
- High-volume asynchronous document processing should use `DataZoneBatch` or `GlobalBatch` deployments to reduce inference costs by up to 50%.
- Mission-critical apps requiring guaranteed latency must use Provisioned Throughput Units (PTUs) with `spillover_deployment_name` pointing to a pay-as-you-go deployment.

## 3. Responsible AI & Guardrails
- Every production model deployment must attach a custom RAI policy blocking hate, sexual, self-harm, and violence categories at Medium or stricter thresholds.
- Agents consuming external documents or web content must enable Prompt Shields for indirect prompt injection.
- Automated evaluations (groundedness, relevance, coherence, tool-call accuracy, and safety) must run in CI/CD before model upgrades and on sampled production traces in Application Insights.

## 4. Agent Governance
- Deterministic business workflows (approvals, compliance gates, financial payouts) must be implemented as code-based workflows with explicit Human-in-the-Loop (HITL) approval steps rather than unconstrained autonomous prompts.
- Published agents targeting employees must receive dedicated agent identities and explicit tool-access constraints.
