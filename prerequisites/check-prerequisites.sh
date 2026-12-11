#!/usr/bin/env bash
set -euo pipefail

# AI-103 Lab Prerequisites Checker
# Verifies required CLI tools, Azure authentication, Visual Studio/MSDN subscription access,
# resource providers, and region quota visibility before deploying any modules.

REGION="${LAB_REGION:-eastus}"
PASS=0
WARN=0
FAIL=0

pass() { printf "[PASS] %s\n" "$1"; PASS=$((PASS + 1)); }
warn() { printf "[WARN] %s\n" "$1"; WARN=$((WARN + 1)); }
fail() { printf "[FAIL] %s\n" "$1"; FAIL=$((FAIL + 1)); }

echo "=== AI-103 Lab Prerequisites Check (Region: ${REGION}) ==="
echo ""

# 1. Terraform
if command -v terraform >/dev/null 2>&1; then
  TF_VER=$(terraform version -json 2>/dev/null | python3 -c 'import sys,json; print(json.load(sys.stdin)["terraform_version"])' 2>/dev/null || terraform version | head -n1)
  pass "Terraform installed (${TF_VER})"
else
  fail "Terraform not found. Run ./prerequisites/install-tools.sh"
fi

# 2. Azure CLI
if command -v az >/dev/null 2>&1; then
  AZ_VER=$(az version --query '"azure-cli"' -o tsv 2>/dev/null || echo "unknown")
  pass "Azure CLI installed (${AZ_VER})"
else
  fail "Azure CLI (az) not found. Run ./prerequisites/install-tools.sh"
fi

# 3. Python 3
if command -v python3 >/dev/null 2>&1; then
  PY_VER=$(python3 --version 2>&1)
  pass "Python installed (${PY_VER})"
else
  fail "python3 not found. Required for AI-103 SDK exercises."
fi

# 4. jq and curl
for tool in jq curl; do
  if command -v "$tool" >/dev/null 2>&1; then
    pass "${tool} installed"
  else
    warn "${tool} not found (recommended for validation scripts)"
  fi
done

# 5. Azure login and subscription check
if command -v az >/dev/null 2>&1; then
  if az account show >/dev/null 2>&1; then
    SUB_NAME=$(az account show --query name -o tsv)
    SUB_ID=$(az account show --query id -o tsv)
    SUB_STATE=$(az account show --query state -o tsv)
    TENANT_ID=$(az account show --query tenantId -o tsv)
    pass "Azure CLI authenticated: ${SUB_NAME} (${SUB_ID}, state=${SUB_STATE})"
    echo "       Tenant ID: ${TENANT_ID}"
    echo "       Tip: Export TF_VAR_subscription_id=\"${SUB_ID}\" before running terraform directly."
  else
    fail "Not logged into Azure CLI. Run: az login"
  fi

  # 6. Check required Azure Resource Providers
  if az account show >/dev/null 2>&1; then
    echo ""
    echo "--- Checking Azure Resource Providers ---"
    for rp in \
      Microsoft.CognitiveServices \
      Microsoft.Search \
      Microsoft.Storage \
      Microsoft.KeyVault \
      Microsoft.OperationalInsights \
      Microsoft.Insights \
      Microsoft.ContainerRegistry \
      Microsoft.Consumption; do
      STATE=$(az provider show --namespace "$rp" --query registrationState -o tsv 2>/dev/null || echo "Unknown")
      if [ "$STATE" = "Registered" ]; then
        pass "Provider ${rp} is Registered"
      else
        warn "Provider ${rp} state is '${STATE}'. Register with: az provider register --namespace ${rp}"
      fi
    done

    echo ""
    echo "--- Checking Model Availability in ${REGION} ---"
    if az cognitiveservices model list --location "${REGION}" --query "[?model.name=='gpt-4o-mini'] | length(@)" -o tsv >/dev/null 2>&1; then
      COUNT=$(az cognitiveservices model list --location "${REGION}" --query "[?model.name=='gpt-4o-mini'] | length(@)" -o tsv 2>/dev/null || echo "0")
      if [ "${COUNT:-0}" -gt 0 ]; then
        pass "Foundry/OpenAI model catalog reachable in ${REGION} (gpt-4o-mini listed)"
      else
        warn "gpt-4o-mini not listed in ${REGION}; set model_location (e.g., eastus2 or swedencentral) if needed."
      fi
    else
      warn "Could not query Cognitive Services model catalog in ${REGION}. Check RBAC permissions."
    fi

    echo ""
    echo "--- Checking Soft-Deleted Cognitive Services Accounts ---"
    SOFT_DEL=$(az cognitiveservices account list-deleted --query "length(@)" -o tsv 2>/dev/null || echo "0")
    if [ "${SOFT_DEL:-0}" -gt 0 ]; then
      warn "Found ${SOFT_DEL} soft-deleted Cognitive Services account(s). Soft-deleted names block re-creation until purged."
    else
      pass "No soft-deleted Cognitive Services accounts found"
    fi
  fi
fi

echo ""
echo "=== Summary: ${PASS} passed, ${WARN} warnings, ${FAIL} failed ==="
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
