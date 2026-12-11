#!/usr/bin/env bash
set -euo pipefail

# Resume paused AI-103 lab resources by re-deploying Module 02 (Azure AI Search + Blob docs + Embedding model).
# Usage: ./scripts/resume-resources.sh [-auto-approve]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

if [ ! -f "${ROOT_DIR}/modules/01-foundry-and-models/terraform.tfstate" ]; then
  echo "Error: Module 01 (01-foundry-and-models) must be deployed before resuming Module 02."
  exit 1
fi

echo "=== Resuming Module 02 (Retrieval & Grounding) ==="
"${SCRIPT_DIR}/deploy-module.sh" "02-retrieval-and-grounding" "$@"
echo "Module 02 resumed. Re-run scripts/python/02_rag_hybrid_search.py to repopulate the vector index."
