# Exercises — Module 04: Guardrails, Evaluations & Observability

> **Exam Domain**: Plan and manage an Azure AI solution (25–30%)  
> **Video Reference**: `02:59` – `06:55`, `38:19` – `41:22`, `1:15:11` – `1:17:45`, `1:52:47` ([John Savill AI-103 Study Cram](https://www.youtube.com/watch?v=WK2BvjOYTCQ))

---

## 🟢 Guided Exercise: Validate Custom Guardrails, Blocklists & LLM-as-a-Judge

**Objective**: Deploy a custom RAI policy, blocklist, diagnostic settings to Log Analytics, and run automated evaluation checks.

1. Deploy and validate Module 04:
   ```bash
   ./scripts/deploy-module.sh 04-guardrails-evals-observability
   ./scripts/validate/validate-04.sh
   ```
2. Run the guardrails & evaluation script:
   ```bash
   python3 scripts/python/04_evals_and_tracing.py
   ```
3. **Verify**:
   - Confirm the safe prompt succeeds on `gpt-4o-guarded`.
   - Confirm the LLM-as-a-judge rubric scores `eval-1` high (grounded) and `eval-2` low (ungrounded/contradictory).

---

## 🟡 Exploratory Exercise: Inspect Prompt Shields, Evaluations & KQL Diagnostics

**Objective**: Connect Terraform-managed guardrails with Foundry portal safety tools and Log Analytics telemetry.

1. Open `https://ai.azure.com` → **Operate / Guardrails + controls** → inspect `ai103-strict-guardrail` and `ai103-lab-blocklist`.
2. Add `"project-titan-secret-key"` to `ai103-lab-blocklist`, attach it to `ai103-strict-guardrail`, and re-run `python3 scripts/python/04_evals_and_tracing.py` to observe a live `400 content_filter` block.
3. Explore **Prompt Shields** in the portal—distinguish between:
   - **User Prompt Attack (direct jailbreak)**: malicious instructions typed by the end user.
   - **Document/Indirect Prompt Injection (XPIA)**: hidden malicious instructions embedded inside retrieved RAG documents, web pages, or emails.
4. Wait 5–10 minutes after running lab scripts, then open your Log Analytics Workspace (`log-ai103-...`) → **Logs** and run:
   ```kql
   AzureDiagnostics
   | where TimeGenerated > ago(1h)
   | where ResourceProvider == "MICROSOFT.COGNITIVESERVICES"
   | summarize Calls = count() by OperationName, ResultSignature, bin(TimeGenerated, 5m)
   | order by TimeGenerated desc
   ```

---

## 🔴 Challenge Exercise: Design a Continuous Evaluation & Red-Teaming Gate

**Scenario**: A customer-facing insurance agent recently regressed after a prompt tweak—it started fabricating policy limits when retrieval returned empty results, and a penetration test slipped an indirect prompt injection inside an uploaded PDF.

**Task**: Design a 3-layer defense + CI/CD quality gate using AI-103 Foundry capabilities. Specify the exact metrics/evaluators and safety controls you would enable before promoting a new prompt or model version to production.

<details>
<summary>Show Solution</summary>

1. **Runtime Guardrails**:
   - Enable **Prompt Shields for Indirect Attacks (XPIA)** on `ai103-lab-rai-policy` to strip/block hidden instructions inside uploaded PDFs or RAG chunks.
   - Enable **Groundedness Detection** (and **Protected Material / PII** checks where applicable) to flag or block unsupported claims at response time.
2. **Pre-Release Automated Evaluations (CI/CD Gate)**:
   - Maintain a golden evaluation dataset (including "unanswerable / empty-retrieval" negative test cases).
   - Run Foundry **AI-assisted (LLM-as-a-Judge) evaluators**: **Groundedness**, **Relevance**, **Coherence**, **Fluency**, and **Tool Call Accuracy** (for agents). Block promotion if Groundedness drops below threshold (e.g., `< 4.5 / 5.0`).
   - Run **AI Red Teaming Agent** (PyRIT-backed adversarial probing) across harm categories and jailbreak strategies.
3. **Production Observability**:
   - Emit **OpenTelemetry** traces (prompts, retrieved chunks, tool calls, latency, token usage) to Application Insights + Foundry **Operate / Tracing**, and configure Azure Monitor alerts on content-filter spike rates and latency regressions.

</details>

---

## Scenario Exam Questions

1. **Why must LLM evaluations account for non-determinism rather than relying solely on exact-string unit tests?**
   <details>
   <summary>Answer</summary>
   Generative models can express the same correct meaning in multiple valid phrasings (and vary slightly across runs even at low temperature). **LLM-as-a-judge** evaluators (groundedness, relevance, coherence, rubric-based grading) score semantic quality rather than brittle exact string equality, and running evaluations across a representative dataset surfaces statistical regressions.
   </details>

2. **Which Microsoft Responsible AI principle is directly supported by publishing model transparency notes, system limitations, and confidence/citation indicators to end users?**
   <details>
   <summary>Answer</summary>
   **Transparency** (one of the 6 Microsoft Responsible AI principles: Fairness, Reliability & Safety, Privacy & Security, Inclusiveness, Transparency, and Accountability).
   </details>
