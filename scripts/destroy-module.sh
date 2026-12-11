#!/usr/bin/env bash
set -euo pipefail

# Destroy a single AI-103 lab Terraform module.
# Usage: ./scripts/destroy-module.sh <module-name> [terraform-destroy-args...]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

if [ $# -lt 1 ]; then
  echo "Usage: $0 <module-dir-name> [terraform-destroy-args...]"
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

if [ ! -f "${MOD_DIR}/terraform.tfstate" ]; then
  echo "No local terraform.tfstate found for ${MODULE}; skipping."
  exit 0
fi

if [ -z "${TF_VAR_subscription_id:-}" ] && command -v az >/dev/null 2>&1; then
  if az account show >/dev/null 2>&1; then
    export TF_VAR_subscription_id
    TF_VAR_subscription_id="$(az account show --query id -o tsv)"
  fi
fi

echo "=== Destroying module: ${MODULE} ==="
terraform -chdir="${MOD_DIR}" init
terraform -chdir="${MOD_DIR}" destroy "$@"
