# Module 02: Retrieval & Grounding (RAG / Foundry IQ)

Deploys:
- Dedicated resource group (`rg-certlab-02-retrieval-<suffix>`)
- Azure Storage Account + private `grounding-docs` container preloaded with `contoso-ai-policy.md` and `sample-invoice.txt`
- Azure AI Search (`basic` tier + `free` semantic ranker, SystemAssigned managed identity)
- Entra ID RBAC connecting Search -> Storage (`Storage Blob Data Reader`) and Student -> Search/Storage
- Embedding deployment (`text-embedding-3-small`, `GlobalStandard`) on Module 01's Foundry account

## Cost Note

Azure AI Search `basic` bills ~$0.10/hr (~$2.45/day) while provisioned and cannot be paused. Tear down Module 02 (`../../scripts/destroy-module.sh 02-retrieval-and-grounding`) once you finish the RAG exercises.

## Companion Script

- `scripts/python/02_rag_hybrid_search.py` — Creates a vector + semantic Azure AI Search index, embeds and uploads chunks, runs lexical vs vector vs hybrid queries, and produces cited RAG answers via Responses API.
