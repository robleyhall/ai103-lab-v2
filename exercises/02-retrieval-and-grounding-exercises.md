# Exercises — Module 02: Retrieval, Grounding & Knowledge (RAG / Foundry IQ)

> **Exam Domain**: Implement generative AI and agentic solutions (30–35%)  
> **Video Reference**: `1:05:50` – `1:15:11` ([John Savill AI-103 Study Cram](https://www.youtube.com/watch?v=WK2BvjOYTCQ))

---

## 🟢 Guided Exercise: Build and Query a Hybrid + Semantic RAG Pipeline

**Objective**: Provision Azure AI Search + Blob Storage + `text-embedding-3-small`, index Contoso's policy document, and compare retrieval strategies.

1. Deploy and validate Module 02:
   ```bash
   ./scripts/deploy-module.sh 02-retrieval-and-grounding
   ./scripts/validate/validate-02.sh
   ```
2. Run the RAG script:
   ```bash
   python3 scripts/python/02_rag_hybrid_search.py
   ```
3. **Inspect the output**:
   - Compare top results and scores across **Lexical (BM25)**, **Pure Vector (HNSW)**, and **Hybrid + Semantic Reranking**.
   - Confirm that the final Foundry Responses API answer cites specific chunk IDs (`[chunk-...]`) drawn only from `contoso-ai-policy.md`.

---

## 🟡 Exploratory Exercise: Compare Context Optimization vs. Fine-Tuning

**Objective**: Test how retrieval quality and chunking affect hallucinations.

1. Ask a question NOT present in `contoso-ai-policy.md` (for example, *"What is Contoso's travel reimbursement limit?"*) by temporarily editing `question` in `scripts/python/02_rag_hybrid_search.py` and re-running.
2. Observe whether the strict grounding instructions force the model to refuse rather than fabricate an answer.
3. In the Azure Portal, open your Azure AI Search service (`srch-ai103-...`) → **Indexes → `contoso-ai-policy-idx`** → **Search Explorer** and inspect the stored document fields (`title`, `content`, `content_vector`).
4. Review the **Hill Climbing** decision tree from Savill's cram (`1:10:52`): when would you stay on prompt engineering + RAG vs. investing in supervised fine-tuning (SFT) or DPO?

---

## 🔴 Challenge Exercise: Query-Time Precision & Cost Control

**Scenario**: Your RAG pipeline answers exact part-number queries (`ERR-9042-EU`) poorly when using pure vector search, and your team also wants to stop paying ~$0.10/hr for AI Search between weekend study sessions without losing Module 01.

**Task**:
1. Explain why pure vector search struggles with exact codes like `ERR-9042-EU` and what search configuration fixes it.
2. Pause the recurring hourly cost using this lab's automation while keeping Module 01 live, then verify the estimated hourly cost drops to `$0.000/hr`.

<details>
<summary>Show Solution</summary>

1. Embedding models compress text into semantic similarity vectors, so arbitrary opaque identifiers (`ERR-9042-EU`) lack rich semantic neighborhoods. **Hybrid search** combines BM25 lexical matching (which finds exact keyword/code hits) with vector similarity (which finds conceptual paraphrases) via Reciprocal Rank Fusion (RRF), optionally followed by **Semantic Reranking** to promote the most relevant chunks to the top.
2. Run:
   ```bash
   ./scripts/pause-resources.sh
   ./scripts/estimate-cost.sh
   ```
   `pause-resources.sh` tears down only `02-retrieval-and-grounding` (removing Azure AI Search Basic), bringing idle hourly cost to `$0.000/hr` while leaving Module 01 intact. Re-deploy anytime with `./scripts/resume-resources.sh`.

</details>

---

## Scenario Exam Questions

1. **A legal assistant must cite the latest weekly compliance updates immediately after upload, with zero model retraining latency. Which optimization technique fits best?**
   <details>
   <summary>Answer</summary>
   **Context optimization via RAG (Foundry IQ / Azure AI Search)**—not fine-tuning. Fine-tuning teaches style, format, or specialized reasoning patterns, whereas RAG injects rapidly changing factual knowledge with verifiable citations and source-level access control.
   </details>

2. **Why does Azure AI Search Semantic Reranker improve RAG accuracy on top of hybrid search?**
   <details>
   <summary>Answer</summary>
   Lexical + vector RRF retrieves a strong candidate set (top ~50), and the **Semantic Reranker** applies a deeper cross-encoder language model over those candidates to reorder the top results by true contextual intent—putting the highest-signal chunks into the LLM's limited context window.
   </details>
