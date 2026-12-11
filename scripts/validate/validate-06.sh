#!/usr/bin/env bash
set -euo pipefail

# Validate Module 06 (Multimodal Vision & Media) deployment against Azure.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOD_DIR="${SCRIPT_DIR}/../../modules/06-multimodal-vision-media"

RG=$(terraform -chdir="${MOD_DIR}" output -raw resource_group_name)
VISION=$(terraform -chdir="${MOD_DIR}" output -raw vision_account_name)
STG=$(terraform -chdir="${MOD_DIR}" output -raw media_storage_account_name)
IMG_MODEL=$(terraform -chdir="${MOD_DIR}" output -raw image_generation_deployment_name)

echo "=== Validating Module 06: Multimodal Vision & Media (${RG}) ==="
az cognitiveservices account show -g "${RG}" -n "${VISION}" \
  --query "{name:name,kind:kind,sku:sku.name,location:location,state:properties.provisioningState}" -o table
az storage account show -g "${RG}" -n "${STG}" \
  --query "{name:name,location:location,allowPublicBlob:allowBlobPublicAccess,state:provisioningState}" -o table
echo "Image Generation Deployment: ${IMG_MODEL:-disabled}"
echo "[PASS] Module 06 validated."
