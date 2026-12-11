#!/usr/bin/env bash
set -euo pipefail

# Validate Module 03 (Agents & Tools) deployment against Azure.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOD_DIR="${SCRIPT_DIR}/../../modules/03-agents-and-tools"

RG=$(terraform -chdir="${MOD_DIR}" output -raw resource_group_name)
PROJ=$(terraform -chdir="${MOD_DIR}" output -raw agents_project_name)
ENDPOINT=$(terraform -chdir="${MOD_DIR}" output -raw agents_project_endpoint)
ACR=$(terraform -chdir="${MOD_DIR}" output -raw acr_login_server)

echo "=== Validating Module 03: Agents & Tools (${RG}) ==="
az group show -n "${RG}" --query "{name:name,location:location,state:properties.provisioningState}" -o table
echo "Agents Project:  ${PROJ}"
echo "Agents Endpoint: ${ENDPOINT}"
if [ -n "${ACR}" ]; then
  echo "Hosted Agent ACR: ${ACR}"
else
  echo "Hosted Agent ACR: disabled (default moderate-cost setting)"
fi
echo "[PASS] Module 03 validated."
