#!/usr/bin/env bash
set -euo pipefail

# Pause recurring-cost AI-103 lab resources between study sessions.
# Serverless pay-per-token Foundry models cost $0 when idle.
# Azure AI Search Basic (~$0.10/hr) cannot be stopped, so pausing tears down Module 02
# while preserving Modules 00, 01, 04, 05, 06, and 07.
#
# Usage: ./scripts/pause-resources.sh [--yes]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
AUTO_YES=false

if [ "${1:-}" = "--yes" ]; then
  AUTO_YES=true
fi

echo "=== AI-103 Lab Pause (Cost Saver) ==="
echo "Idle cost profile:"
echo "  - Module 01 (Foundry S0 + GlobalStandard models): \$0/hr idle (pay-per-token)"
echo "  - Module 05 (Speech S0 + Translator S1):          \$0/hr idle (pay-per-use)"
echo "  - Module 02 (Azure AI Search Basic):              ~\$0.10/hr idle (~\$2.45/day) -> WILL BE DESTROYED"
echo "  - Module 03 (Optional ACR Basic, if enabled):     ~\$0.17/day idle"
echo ""

if [ ! -f "${ROOT_DIR}/modules/02-retrieval-and-grounding/terraform.tfstate" ]; then
  echo "Module 02 is not currently deployed. No hourly AI Search billing is active from this lab."
  exit 0
fi

if [ "${AUTO_YES}" = true ]; then
  "${SCRIPT_DIR}/destroy-module.sh" "02-retrieval-and-grounding" -auto-approve
else
  "${SCRIPT_DIR}/destroy-module.sh" "02-retrieval-and-grounding"
fi

echo "Module 02 paused (destroyed). Re-create anytime with: ./scripts/resume-resources.sh"
