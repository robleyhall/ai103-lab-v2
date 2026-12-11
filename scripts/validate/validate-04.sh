#!/usr/bin/env bash
set -euo pipefail

# Validate Module 04 (Guardrails, Evals & Observability) deployment against Azure.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOD_DIR="${SCRIPT_DIR}/../../modules/04-guardrails-evals-observability"
M01_DIR="${SCRIPT_DIR}/../../modules/01-foundry-and-models"

M01_ID=$(terraform -chdir="${M01_DIR}" output -raw foundry_account_id)
M01_RG=$(terraform -chdir="${M01_DIR}" output -raw resource_group_name)
M01_ACCT=$(terraform -chdir="${M01_DIR}" output -raw foundry_account_name)
RAI=$(terraform -chdir="${MOD_DIR}" output -raw rai_policy_name)
DIAG=$(terraform -chdir="${MOD_DIR}" output -raw diagnostic_setting_name)
GUARDED=$(terraform -chdir="${MOD_DIR}" output -raw guarded_deployment_name)

echo "=== Validating Module 04: Guardrails & Observability ==="
az monitor diagnostic-settings show --resource "${M01_ID}" --name "${DIAG}" \
  --query "{name:name,workspaceId:workspaceId}" -o table
if [ -n "${GUARDED}" ]; then
  az cognitiveservices account deployment show -g "${M01_RG}" -n "${M01_ACCT}" --deployment-name "${GUARDED}" \
    --query "{deployment:name,raiPolicy:properties.raiPolicyName,model:properties.model.name}" -o table
fi
echo "Custom RAI Policy: ${RAI}"
echo "[PASS] Module 04 validated."
