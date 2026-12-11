# Exercises — Module 03: Agents, Tools, Skills & Workflows

> **Exam Domain**: Implement generative AI and agentic solutions (30–35%)  
> **Video Reference**: `53:23` – `1:35:46` ([John Savill AI-103 Study Cram](https://www.youtube.com/watch?v=WK2BvjOYTCQ))

---

## 🟢 Guided Exercise: Execute a Tool-Calling Loop & Inspect Agents Project

**Objective**: Provision the dedicated Agents Foundry Project and execute a deterministic tool-calling loop with the Responses API.

1. Deploy and validate Module 03:
   ```bash
   ./scripts/deploy-module.sh 03-agents-and-tools
   ./scripts/validate/validate-03.sh
   ```
2. Run the tool-calling & agent-framework check script:
   ```bash
   python3 scripts/python/03_responses_tools_and_maf.py
   ```
3. **Verify**:
   - Watch the model decide to invoke `lookup_ai103_deployment_guidance(residency='EU', workload='predictable SLA')`.
   - Observe the `function_call_output` being chained back via `previous_response_id` to produce the grounded final answer.

---

## 🟡 Exploratory Exercise: Foundry Agent Service & Tool Types

**Objective**: Build a declarative Prompt Agent in the Foundry portal and compare Foundry's tool categories.

1. Open `https://ai.azure.com` → select `ai103-agents-project`.
2. Create a new **Prompt Agent** with instructions tailored for an Azure Cloud Architect.
3. Explore **Tools / Toolbox** (`https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/toolbox?pivots=python`) and note the differences between:
   - **Built-in OpenAI tools**: Code Interpreter, File Search, Web Search
   - **Foundry IQ / Work IQ / Fabric IQ**: managed grounding across AI Search, M365, and Microsoft Fabric
   - **OpenAPI & MCP (Model Context Protocol)**: standardized external tool discovery & invocation
   - **A2A (Agent-to-Agent)**: cross-agent delegation across trust boundaries
   - **Skills (`SKILL.md`)**: progressive disclosure of specialized instructions loaded only when relevant to save context tokens.
4. Optional (if you install `pip install --pre agent-framework`): run John Savill's multi-agent `GroupChatBuilder` pattern from `https://github.com/johnthebrit/RandomStuff/tree/master/AI` against your `agents_project_endpoint`.

---

## 🔴 Challenge Exercise: Choose the Right Multi-Agent Orchestration Pattern

**Scenario**: You are designing 4 distinct enterprise agent workloads in Microsoft Agent Framework. Match each workload to the right orchestration pattern (**Concurrent**, **Sequential**, **Group Chat**, **Handoff**, **Magentic**, or **Deterministic Workflow**):

1. A support triage bot transfers a billing dispute to a Billing Specialist agent, which may transfer to a Refund Approval agent.
2. Every loan application must pass through exact compliance steps (`KYC -> CreditScore -> HumanApproval -> Disbursement`) where the model must NOT skip or reorder steps.
3. Three specialist reviewers (Security, Cost, Reliability) independently critique an architecture spec at the same time, and a summarizer merges their feedback.
4. An open-ended research request where the steps aren't known upfront requires a manager agent to build and dynamically revise a task ledger while delegating to specialist agents.

<details>
<summary>Show Solution</summary>

1. **Handoff** — dynamic control transfer between specialist agents based on intent/context.
2. **Deterministic Workflow** (code-based executors + Human-in-the-Loop approval) — guarantees fixed execution order and auditability instead of relying on LLM judgment.
3. **Concurrent** — fan-out independent analysis in parallel, then aggregate results.
4. **Magentic** — dynamic task-ledger planning + iterative delegation for open-ended, multi-step problems.

*(Note: **Group Chat** fits collaborative debate/iteration—like Writer + Critic—coordinated by a chat manager; **Sequential** fits fixed linear agent pipelines like Draft → Review → Polish.)*

</details>

---

## Scenario Exam Questions

1. **When should you choose a Hosted Agent over a Prompt Agent in Foundry Agent Service?**
   <details>
   <summary>Answer</summary>
   Choose a **Hosted Agent** (packaged as a container image in Azure Container Registry) when you need custom runtime code, third-party frameworks (like Microsoft Agent Framework, LangGraph, or CrewAI), or complex local logic beyond declarative instructions + hosted tools. Use a **Prompt Agent** when declarative instructions, model selection, and managed Foundry tools are sufficient.
   </details>

2. **How do Agent Skills (`SKILL.md`) solve context-window bloat compared to pasting all instructions into the system prompt?**
   <details>
   <summary>Answer</summary>
   Skills use **progressive disclosure**: only lightweight skill names and descriptions are exposed initially, and the full `SKILL.md` instructions (and companion scripts/resources) are loaded on demand only when the agent determines that skill applies to the user's task.
   </details>
