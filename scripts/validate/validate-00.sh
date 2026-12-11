#!/usr/bin/env bash
set -euo pipefail

# Validate Module 00 (Foundation) deployment against Azure.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOD_DIR="${SCRIPT_DIR}/../../modules/00-foundation"

RG=$(terraform -chdir="${MOD_DIR}" output -raw resource_group_name)
LAW=$(terraform -chdir="${MOD_DIR}" output -raw log_analytics_workspace_name)
APPI=$(terraform -chdir="${MOD_DIR}" output -raw application_insights_name)
KV=$(terraform -chdir="${MOD_DIR}" output -raw key_vault_name)

echo "=== Validating Module 00: Foundation (${RG}) ==="
az group show -n "${RG}" --query "{name:name,location:location,state:properties.provisioningState}" -o table
az monitor log-analytics workspace show -g "${RG}" -n "${LAW}" --query "{name:name,sku:sku.name,retentionDays:retentionInDays}" -o table
az monitor app-insights component show -g "${RG}" --app "${APPI}" --query "{name:name,ingestionMode:ingestionMode}" -o table
az keyvault show -g "${RG}" -n "${KV}" --query "{name:name,rbacEnabled:properties.enableRbacAuthorization,softDeleteDays:properties.softDeleteRetentionInDays}" -o table
echo "[PASS] Module 00 validated."
