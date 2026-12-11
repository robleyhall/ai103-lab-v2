# Exercises — Module 07: Azure Content Understanding

> **Exam Domain**: Implement information extraction solutions (10–15%)  
> **Video Reference**: `1:53:34` – `1:56:09` ([John Savill AI-103 Study Cram](https://www.youtube.com/watch?v=WK2BvjOYTCQ))

---

## 🟢 Guided Exercise: Extract Dual Outputs (Structured JSON + RAG Markdown)

**Objective**: Provision the Content Understanding storage pipeline with the sample Contoso invoice and test dual-output extraction.

1. Deploy and validate Module 07:
   ```bash
   ./scripts/deploy-module.sh 07-content-understanding
   ./scripts/validate/validate-07.sh
   ```
2. Confirm `sample-invoice.txt` is uploaded into the `raw-documents` container (via RBAC login—no storage keys).
3. Run the extraction script:
   ```bash
   python3 scripts/python/07_content_understanding.py
   ```
4. **Verify**: Inspect the output JSON containing `vendor`, `invoice_number`, `line_items`, `total_amount`, AND the `markdown_summary` table ready for Module 02 RAG ingestion.

---

## 🟡 Exploratory Exercise: Explore Content Understanding Analyzers in Foundry Studio

**Objective**: Understand how Content Understanding unifies extraction across documents, images, audio, and video.

1. Open `https://ai.azure.com` → **Content Understanding** (Module 07 provisions a dedicated `AIServices` account in `eastus` by default; if your subscription requires a different preview region, set `cu_location = "westus"` in `modules/07-content-understanding/terraform.tfvars`).
2. Inspect the prebuilt analyzers:
   - `prebuilt-documentSearch` / `prebuilt-layout` (RAG-ready Markdown preserving tables, figures, headings)
   - `prebuilt-invoice` / `prebuilt-receipt` (typed financial fields)
   - `prebuilt-callCenter` / `prebuilt-videoSearch` (transcripts, speaker diarization, keyframes, scene descriptions).
3. Design a custom analyzer schema with three custom fields:
   - `extract` method: literal value pulled verbatim from source (e.g., `po_number`)
   - `classify` method: choose from fixed enum values (e.g., `urgency: ["low", "medium", "high"]`)
   - `generate` method: synthesized value inferred from the document (e.g., `executive_summary`).

---

## 🔴 Challenge Exercise: Design a Multi-Modal Ingestion Pipeline (Content Understanding → Foundry IQ)

**Scenario**: Contoso's Legal & Operations team receives 500 mixed assets per week: scanned multi-page PDFs with complex nested tables, recorded Zoom call MP4s, and whiteboard photos. They want ONE unified pipeline that:
1. Populates a SQL reporting database with structured metadata (`contract_id`, `renewal_date`, `risk_tier`).
2. Makes every table, spoken quote, and diagram searchable by a Foundry Agent with grounded citations.

**Task**: Sketch the end-to-end Azure architecture connecting Modules 07, 02, 03, and 04, and explain why naive PDF text scraping (`pypdf`) fails on this workload.

<details>
<summary>Show Solution</summary>

1. **Ingestion (`raw-documents` Blob Storage)**: New files trigger an Event Grid / Azure Function or batch job.
2. **Azure Content Understanding (Module 07)**:
   - Routes PDFs, MP4s, and images through custom/prebuilt **Analyzers**.
   - Outputs **structured JSON fields** (`contract_id`, `renewal_date`, `risk_tier`) with confidence scores → written directly to the SQL reporting database (low-confidence fields routed to human review).
   - Outputs **clean Markdown** (preserving multi-page table structure, figure descriptions, and time-stamped audio transcripts) → written to `extracted-output` container.
3. **Chunking, Embeddings & Indexing (Module 02)**: Markdown is chunked along structural headings/tables, embedded with `text-embedding-3-small`, and indexed into **Azure AI Search** (hybrid + semantic reranking).
4. **Agent & Guardrails (Modules 03 & 04)**: A Foundry Agent queries the index via **Foundry IQ**, enforces **Prompt Shields (XPIA)** against malicious text hidden inside external vendor PDFs, and returns cited answers.

*Why naive `pypdf` fails*: Plain text extraction destroys multi-column tables, misses scanned image text/handwriting, cannot describe embedded charts/diagrams, and cannot process audio/video at all.

</details>

---

## Scenario Exam Questions

1. **What are the two primary output formats produced by an Azure Content Understanding analyzer, and what downstream use case does each serve?**
   <details>
   <summary>Answer</summary>
   (1) **Structured JSON fields** (typed, schema-validated key/value pairs & tables with confidence scores) for databases, ERPs, and automated business workflows; and (2) **Structured Markdown** (preserving headings, tables, and visual/audio descriptions) for high-quality chunking and **RAG / Foundry IQ** search indexing.
   </details>

2. **In a custom Content Understanding field schema, when should you set a field's method to `extract` vs. `classify` vs. `generate`?**
   <details>
   <summary>Answer</summary>
   Use **`extract`** when the exact value appears verbatim in the source (e.g., invoice number, date); **`classify`** when mapping content into a predefined closed set of categories/enums (e.g., sentiment or document type); and **`generate`** when the model must synthesize or infer a new value not literally printed (e.g., a 2-sentence executive summary or risk assessment).
   </details>
