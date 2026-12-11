#!/usr/bin/env bash
set -euo pipefail

# Validate Module 07 (Azure Content Understanding) deployment against Azure.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOD_DIR="${SCRIPT_DIR}/../../modules/07-content-understanding"

RG=$(terraform -chdir="${MOD_DIR}" output -raw resource_group_name)
STG=$(terraform -chdir="${MOD_DIR}" output -raw storage_account_name)
RAW=$(terraform -chdir="${MOD_DIR}" output -raw raw_container_name)
EP=$(terraform -chdir="${MOD_DIR}" output -raw content_understanding_endpoint)

echo "=== Validating Module 07: Content Understanding (${RG}) ==="
az storage blob list --account-name "${STG}" --container-name "${RAW}" --auth-mode login \
  --query "[].{blob:name,bytes:properties.contentLength}" -o table
echo "Content Understanding Endpoint: ${EP}"
echo "[PASS] Module 07 validated."
