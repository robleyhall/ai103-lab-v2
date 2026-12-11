# Module 07: Azure Content Understanding & Extraction

Deploys:
- Dedicated resource group (`rg-certlab-07-extraction-<suffix>`)
- Independent storage account (`stai103c<suffix>`) with `raw-documents` (preloaded with `sample-invoice.txt`) and `extracted-json-md` containers using Entra RBAC
- Dedicated Content Understanding account (`AIServices`, `S0`, `use_dedicated_cu_account = true` by default in `eastus`; set to `false` to reuse Module 01's Foundry endpoint)

## Companion Script

- `scripts/python/07_content_understanding.py` — Calls Azure Content Understanding REST analyzer (or structured JSON/Markdown schema extraction via Foundry when running in regions without a preconfigured analyzer), writes clean Markdown + JSON artifacts, and prepares chunks for downstream RAG/agent grounding.
