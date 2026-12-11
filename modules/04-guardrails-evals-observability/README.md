# Module 04: Guardrails, Evaluations & Observability

Deploys:
- Custom Responsible AI policy (`ai103-strict-guardrail`, extending `Microsoft.DefaultV2`)
- Custom RAI blocklist (`ai103-lab-blocklist`)
- Guarded model deployment (`gpt-4o-guarded`) bound to `ai103-strict-guardrail`
- Azure Monitor diagnostic setting routing Foundry logs and metrics into Module 00's Log Analytics Workspace

## Companion Script

- `scripts/python/04_evals_and_tracing.py` — Runs an automated LLM-as-judge evaluation rubric (groundedness, relevance, coherence, safety) against test cases and emits OpenTelemetry spans (with token and latency attributes) to Application Insights.
