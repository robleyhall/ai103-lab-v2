#!/usr/bin/env bash
set -euo pipefail

# Tear down all AI-103 lab modules in reverse dependency order (07 down to 00).
# Usage: ./scripts/destroy-all.sh [-auto-approve]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

MODULES=(
  "07-content-understanding"
  "06-multimodal-vision-media"
  "05-language-speech-translation"
  "04-guardrails-evals-observability"
  "03-agents-and-tools"
  "02-retrieval-and-grounding"
  "01-foundry-and-models"
  "00-foundation"
)

echo "=== Destroying all AI-103 lab modules in reverse dependency order ==="
for mod in "${MODULES[@]}"; do
  "${SCRIPT_DIR}/destroy-module.sh" "${mod}" "$@"
done

echo ""
echo "Teardown complete. Run the verification checks in CLEANUP.md to confirm no soft-deleted Key Vault or Cognitive Services accounts remain."
