#!/usr/bin/env bash
set -euo pipefail

# Deploy a single AI-103 lab Terraform module.
# Usage: ./scripts/deploy-module.sh <module-name> [extra terraform apply flags]
# Example: ./scripts/deploy-module.sh 00-foundation

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

if [ $# -lt 1 ]; then
  echo "Usage: $0 <module-dir-name> [terraform-apply-args...]"
  echo "Available modules:"
  ls -1 "${ROOT_DIR}/modules"
  exit 1
fi

MODULE="$1"
shift
MOD_DIR="${ROOT_DIR}/modules/${MODULE}"

if [ ! -d "${MOD_DIR}" ]; then
  echo "Error: module directory not found: ${MOD_DIR}"
  exit 1
fi

if [ -z "${TF_VAR_subscription_id:-}" ] && command -v az >/dev/null 2>&1; then
  if az account show >/dev/null 2>&1; then
    export TF_VAR_subscription_id
    TF_VAR_subscription_id="$(az account show --query id -o tsv)"
    echo "Using active Azure CLI subscription: ${TF_VAR_subscription_id}"
  fi
fi

echo "=== Deploying module: ${MODULE} ==="
terraform -chdir="${MOD_DIR}" init -upgrade
terraform -chdir="${MOD_DIR}" validate
terraform -chdir="${MOD_DIR}" plan -out=tfplan
terraform -chdir="${MOD_DIR}" apply "$@" tfplan
rm -f "${MOD_DIR}/tfplan"

echo ""
echo "=== Outputs for ${MODULE} ==="
terraform -chdir="${MOD_DIR}" output
