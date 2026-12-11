#!/usr/bin/env bash
set -euo pipefail

# Validate Module 02 (Retrieval & Grounding) deployment against Azure.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOD_DIR="${SCRIPT_DIR}/../../modules/02-retrieval-and-grounding"
M01_DIR="${SCRIPT_DIR}/../../modules/01-foundry-and-models"

RG=$(terraform -chdir="${MOD_DIR}" output -raw resource_group_name)
STG=$(terraform -chdir="${MOD_DIR}" output -raw storage_account_name)
CONT=$(terraform -chdir="${MOD_DIR}" output -raw storage_container_name)
SRCH=$(terraform -chdir="${MOD_DIR}" output -raw search_service_name)
M01_RG=$(terraform -chdir="${M01_DIR}" output -raw resource_group_name)
M01_ACCT=$(terraform -chdir="${M01_DIR}" output -raw foundry_account_name)

echo "=== Validating Module 02: Retrieval & Grounding (${RG}) ==="
az storage blob list --account-name "${STG}" --container-name "${CONT}" --auth-mode login \
  --query "[].{blob:name,bytes:properties.contentLength}" -o table
az search service show -g "${RG}" -n "${SRCH}" \
  --query "{name:name,sku:sku.name,semanticSearch:semanticSearch,status:status,identity:identity.type}" -o table
az cognitiveservices account deployment show -g "${M01_RG}" -n "${M01_ACCT}" --deployment-name "text-embedding-3-small" \
  --query "{deployment:name,model:properties.model.name,sku:sku.name}" -o table
echo "[PASS] Module 02 validated."
