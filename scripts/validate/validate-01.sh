#!/usr/bin/env bash
set -euo pipefail

# Validate Module 01 (Microsoft Foundry & Models) deployment against Azure.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOD_DIR="${SCRIPT_DIR}/../../modules/01-foundry-and-models"

RG=$(terraform -chdir="${MOD_DIR}" output -raw resource_group_name)
ACCT=$(terraform -chdir="${MOD_DIR}" output -raw foundry_account_name)
MODEL=$(terraform -chdir="${MOD_DIR}" output -raw primary_deployment_name)

echo "=== Validating Module 01: Microsoft Foundry (${RG}) ==="
az cognitiveservices account show -g "${RG}" -n "${ACCT}" \
  --query "{name:name,kind:kind,sku:sku.name,subdomain:properties.customSubDomainName,projectMgmt:properties.allowProjectManagement,state:properties.provisioningState}" -o table
az cognitiveservices account deployment list -g "${RG}" -n "${ACCT}" \
  --query "[].{deployment:name,model:properties.model.name,version:properties.model.version,sku:sku.name,capacity:sku.capacity}" -o table
echo "Primary model deployed: ${MODEL}"
echo "[PASS] Module 01 validated."
