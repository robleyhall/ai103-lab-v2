# Module 03: Agents, Tools & Multi-Agent Workflows

Deploys:
- Dedicated resource group (`rg-certlab-03-agents-<suffix>`)
- Secondary Foundry project (`ai103-agents-project`) showing multi-project workspace isolation inside one Foundry account
- Optional Azure Container Registry (`Basic`, `enable_hosted_agent_acr = false` by default) with keyless `AcrPull` RBAC for Hosted Agents

## Companion Script

- `scripts/python/03_responses_tools_and_maf.py` — Demonstrates:
  1. Responses API built-in `code_interpreter` tool (math verification)
  2. Custom JSON function-calling tool loop with explicit tool schema
  3. Bounded multi-agent Creator/Critic collaboration (Microsoft Agent Framework `GroupChatBuilder` when `agent-framework` is installed, with a pure Responses API fallback)
  4. Deterministic workflow with an explicit Human-in-the-Loop (HITL) approval gate
