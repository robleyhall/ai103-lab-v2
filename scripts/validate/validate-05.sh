#!/usr/bin/env bash
set -euo pipefail

# Validate Module 05 (Language, Speech & Translation) deployment against Azure.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOD_DIR="${SCRIPT_DIR}/../../modules/05-language-speech-translation"

RG=$(terraform -chdir="${MOD_DIR}" output -raw resource_group_name)
LANG=$(terraform -chdir="${MOD_DIR}" output -raw language_account_name)
SPEECH=$(terraform -chdir="${MOD_DIR}" output -raw speech_account_name)
TRANS=$(terraform -chdir="${MOD_DIR}" output -raw translator_account_name)

echo "=== Validating Module 05: Language, Speech & Translation (${RG}) ==="
az cognitiveservices account show -g "${RG}" -n "${LANG}" \
  --query "{name:name,kind:kind,sku:sku.name,location:location,state:properties.provisioningState}" -o table
az cognitiveservices account show -g "${RG}" -n "${SPEECH}" \
  --query "{name:name,kind:kind,sku:sku.name,location:location,state:properties.provisioningState}" -o table
az cognitiveservices account show -g "${RG}" -n "${TRANS}" \
  --query "{name:name,kind:kind,sku:sku.name,location:location,state:properties.provisioningState}" -o table
echo "[PASS] Module 05 validated."
