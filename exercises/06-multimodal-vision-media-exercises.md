# Exercises — Module 06: Multimodal Vision & Media

> **Exam Domain**: Implement computer vision solutions (10–15%)  
> **Video Reference**: `1:46:11` – `1:52:47` ([John Savill AI-103 Study Cram](https://www.youtube.com/watch?v=WK2BvjOYTCQ))

---

## 🟢 Guided Exercise: Inspect Images with a Multimodal Model via Responses API

**Objective**: Deploy Module 06 (`ComputerVision` S1, media storage, and `dall-e-3`) and analyze/generate images via the Foundry Responses & Images APIs.

1. Deploy and validate Module 06:
   ```bash
   ./scripts/deploy-module.sh 06-multimodal-vision-media
   ./scripts/validate/validate-06.sh
   ```
2. Run the multimodal vision & image generation script:
   ```bash
   python3 scripts/python/06_multimodal_vision.py
   ```
3. **Verify**: Confirm `gpt-4o` accurately identifies the two horizontal color blocks (Azure blue top half, gold bottom half) from the base64 `data:image/png;base64,...` payload, and inspect `/tmp/ai103-generated-image.png` created by `dall-e-3`.

---

## 🟡 Exploratory Exercise: Structured Visual Inspection & Generative Media

**Objective**: Explore multimodal reasoning on a real diagram or photo, and compare Azure AI Vision vs. generative media models.

1. Point `06_multimodal_vision.py` (or the Foundry Chat Playground with image attachment) at a local screenshot, whiteboard diagram, or photo (for example, John Savill's AI-103 whiteboard!).
2. Prompt the model to return **strict JSON** listing every component and arrow relationship visible in the architecture diagram.
3. Optional: switch `image_model_name = "gpt-image-1"`, `image_model_version = "2025-04-15"`, `image_model_sku = "GlobalStandard"` in `modules/06-multimodal-vision-media/terraform.tfvars` (if registered) or set `enable_image_generation = false` to skip image generation.
4. Review Foundry's generative media catalog (`dall-e-3`, `gpt-image-1`, FLUX for images; Sora 2 for video) and note that **content credentials / C2PA watermarking** and **Responsible AI image filters** apply automatically on Foundry endpoints.

---

## 🔴 Challenge Exercise: Choose Between Vision Models, Azure AI Vision & Content Understanding

**Scenario**: A retail company has three computer vision requirements:
1. Analyze product shelf photos to answer free-form merchandiser questions (*"Is the promotional end-cap display missing price tags or blocking the aisle?"*).
2. Run sub-50ms high-volume OCR + image embeddings across 2 million catalog thumbnails for visual similarity search.
3. Extract structured fields (vendor, line items, tax, totals) from scanned supplier receipts and multi-page shipping manifests into an ERP database.

**Task**: Recommend the right Azure AI service for each requirement and justify why it outperforms the other two options.

<details>
<summary>Show Solution</summary>

1. **Multimodal Generative AI Model (`gpt-4o` / `gpt-4o-mini` via Foundry Responses API)** — excels at open-ended visual reasoning, spatial comprehension, and natural-language Q&A without custom model training.
2. **Azure AI Vision (Image Analysis 4.0 / Multimodal Embeddings)** — specialized, predictable, lower per-image cost and ultra-low latency for high-throughput OCR, tagging, and image-to-vector search at million-image scale.
3. **Azure Content Understanding** (Module 07) — purpose-built schema-driven extraction pipeline for documents, receipts, invoices, audio, and video that outputs consistent typed JSON + RAG-ready Markdown with confidence scores and field grounding.

</details>

---

## Scenario Exam Questions

1. **How does AI-103 shift computer vision compared to the older AI-102 exam?**
   <details>
   <summary>Answer</summary>
   AI-103 reflects the modern Foundry shift toward **multimodal generative models** (sending images directly to chat/responses models for reasoning, captioning, and visual Q&A), **generative image/video creation** (`gpt-image`, FLUX, Sora), and **Azure Content Understanding** for structured media extraction—reducing reliance on legacy custom-trained image classifiers unless specialized edge/high-throughput scenarios require them.
   </details>

2. **When passing a private image stored in Azure Blob Storage to a Foundry multimodal model, what are the two safest ways to supply it?**
   <details>
   <summary>Answer</summary>
   Either (1) download the blob in your app using Managed Identity and send it inline as a **base64 `data:image/...` URI**, or (2) generate a **short-lived, read-only User Delegation SAS URL** (backed by Entra ID rather than storage account keys) if the model endpoint fetches by URL. Never make the storage container publicly anonymous (`allowBlobPublicAccess` stays `false`).
   </details>
