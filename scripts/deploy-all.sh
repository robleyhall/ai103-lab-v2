#!/usr/bin/env bash
set -euo pipefail

# Sequentially deploy all AI-103 lab modules in dependency order.
# Pass -auto-approve only if you want non-interactive apply across all modules.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

MODULES=(
  "00-foundation"
  "01-foundry-and-models"
  "02-retrieval-and-grounding"
  "03-agents-and-tools"
  "04-guardrails-evals-observability"
  "05-language-speech-translation"
  "06-multimodal-vision-media"
  "07-content-understanding"
)

echo "=== Deploying all AI-103 lab modules (00 through 07) ==="
echo "Cost reminder: Module 02 provisions Azure AI Search Basic (~$0.10/hr)."
echo "Run ./scripts/pause-resources.sh or ./scripts/destroy-all.sh when finished studying."
echo ""

for mod in "${MODULES[@]}"; do
  "${SCRIPT_DIR}/deploy-module.sh" "${mod}" "$@"
done

echo "All 8 modules deployed."
